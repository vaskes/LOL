/*
 * lolcore — the Windows mixer.
 *
 * The real mixer of the Windows host: the channel table, the virtual-clock
 * timeline, the mixing and the dump of the Linux mixer, and a Win32 device
 * on the wall clock — winmm waveOut at the rate of the mixer (16 bit, two
 * channels, WAVE_MAPPER).  waveOut and not WASAPI: one system library
 * (-lwinmm), no COM plumbing, no event loop, and a device that is not
 * there fails once at waveOutOpen and the mixer keeps its tempo — the
 * behaviour of the Linux mixer without a device.
 *
 * THE CLOCK OF THE MIXER IS THE CLOCK OF THE HOST.  On the wall clock the
 * sound of the game is mixed as it is played.  On the virtual clock the
 * host counts the time of the game in the ticks of the game, and the
 * mixer follows it: the frames of the output are the frames of the clock
 * of the game, two runs of the same scenario are the same sound byte for
 * byte, and the device is not opened at all — the sound of a test run is
 * a file (--dump-audio), not a sound.
 *
 * The mixing state that the class declaration of the host does not carry
 * (the thread, the running flag, the block buffers) lives in the statics
 * of this file: the host owns exactly one mixer, so the file state is the
 * state of that one mixer.  The mixing loop is the lambda of
 * startThread(): inside the member function it reaches the private
 * members of the mixer the way the Linux mixLoop reaches them.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "lol_host_windows.h"

#include <mmsystem.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <mutex>
#include <string>
#include <thread>
#include <utility>
#include <vector>

namespace lol {

// The rate of the mixer: the rate of the output of the sound.  It is read
// once, when the mixer is made, and the frames of the timeline of the sound
// are counted in it.
static uint32_t mixerRate();

namespace {

// --- The mixing state of the file ------------------------------------------

/** True while the mixing thread runs: the loop of the mixer checks it. */
std::atomic<bool> g_mixRunning{false};
/** The mixing thread: the destructor of the mixer joins it. */
std::thread g_mixThread;
/** The sum of the channels of the last block (the Linux _sums). */
std::vector<double> g_sums;
/** The mixed samples of the last block (the Linux _mixed). */
std::vector<int16_t> g_mixed;

// --- The device: winmm waveOut ---------------------------------------------

/** The number of the buffers of the device and the frames of one buffer. */
const int kWaveBuffers = 16;
const size_t kWaveBufferFrames = 1024;

/**
 * The audio device: the waveOut of winmm at the rate of the mixer.
 *
 * The write is not to wait for the device: the samples go into a buffer
 * of the ring and the thread goes on.  A device whose ring is full loses
 * the step instead of stopping the whole game — the behaviour of the ALSA
 * output of the Linux mixer with its non-blocking write.
 */
class WaveOutOutput {
public:
	~WaveOutOutput() { close(); }

	bool open(uint32_t rate, std::string &error) {
		close();

		WAVEFORMATEX wfx;
		memset(&wfx, 0, sizeof(wfx));
		wfx.wFormatTag = WAVE_FORMAT_PCM;
		wfx.nChannels = 2;
		wfx.nSamplesPerSec = rate;
		wfx.wBitsPerSample = 16;
		wfx.nBlockAlign = (WORD)(wfx.nChannels * wfx.wBitsPerSample / 8);
		wfx.nAvgBytesPerSec = rate * (uint32_t)wfx.nBlockAlign;
		wfx.cbSize = 0;

		const MMRESULT opened = waveOutOpen(&_handle, WAVE_MAPPER, &wfx, 0, 0, CALLBACK_NULL);
		if (opened != MMSYSERR_NOERROR) {
			error = "waveOut device failed to open (code " + std::to_string((int)opened) + ")";
			return false;
		}

		for (int i = 0; i < kWaveBuffers; ++i) {
			_buffers[i].resize(kWaveBufferFrames * 4);
			WAVEHDR *header = &_headers[i];
			memset(header, 0, sizeof(*header));
			header->lpData = _buffers[i].data();
			header->dwBufferLength = (DWORD)_buffers[i].size();
			if (waveOutPrepareHeader(_handle, header, sizeof(*header)) != MMSYSERR_NOERROR) {
				// The ring is not whole: close what is open and report.
				for (int j = 0; j < i; ++j)
					waveOutUnprepareHeader(_handle, &_headers[j], sizeof(WAVEHDR));
				waveOutClose(_handle);
				_handle = nullptr;
				error = "device buffers not accepted";
				return false;
			}
			_prepared[i] = true;
		}
		return true;
	}

	/**
	 * Write a block to the device.
	 *
	 * The answer is false when the device is broken and has to be closed.
	 * A device whose ring is full is not broken: the step is lost and the
	 * device keeps playing what it has.
	 */
	bool write(const int16_t *samples, size_t frames) {
		if (!_handle)
			return false;

		// The wait for a free buffer is the wait of the Linux write: the
		// step of the mixer is 23.2 ms and the ring has to be free by
		// then, or the step does not fit into it at all.
		int slot = -1;
		for (int attempt = 0; attempt < 32 && slot < 0; ++attempt) {
			for (int i = 0; i < kWaveBuffers; ++i) {
				if (_prepared[i] && !(_headers[i].dwFlags & WHDR_DONE))
					continue;
				slot = i;
				break;
			}
			if (slot < 0)
				std::this_thread::sleep_for(std::chrono::milliseconds(2));
		}
		if (slot < 0) {
			// The ring did not free a buffer in 64 ms: the step is
			// lost, the device stays open.
			lostFrames++;
			return true;
		}

		WAVEHDR *header = &_headers[slot];
		char *out = (char *)header->lpData;
		const size_t count = frames < kWaveBufferFrames ? frames : kWaveBufferFrames;
		// The mix is mono (the same mix the dump writes); the device
		// takes it on both channels.
		for (size_t i = 0; i < count; ++i) {
			const uint16_t sample = (uint16_t)samples[i];
			out[i * 4 + 0] = (char)(sample & 0xff);
			out[i * 4 + 1] = (char)(sample >> 8);
			out[i * 4 + 2] = out[i * 4 + 0];
			out[i * 4 + 3] = out[i * 4 + 1];
		}
		header->dwFlags = 0;
		if (waveOutWrite(_handle, header, sizeof(*header)) != MMSYSERR_NOERROR) {
			// The device is broken: it is closed and opened again.
			return false;
		}
		return true;
	}

	void close() {
		if (!_handle)
			return;
		// The reset makes the queued buffers done, so that every
		// prepared header can be taken back.
		waveOutReset(_handle);
		for (int i = 0; i < kWaveBuffers; ++i) {
			if (_prepared[i]) {
				waveOutUnprepareHeader(_handle, &_headers[i], sizeof(WAVEHDR));
				_prepared[i] = false;
			}
			_buffers[i].clear();
		}
		waveOutClose(_handle);
		_handle = nullptr;
	}

public:
	/** The frames the device did not take: they are heard as a break. */
	uint32_t lostFrames = 0;

private:
	HWAVEOUT _handle = nullptr;
	WAVEHDR _headers[kWaveBuffers];
	bool _prepared[kWaveBuffers] = {};
	std::vector<char> _buffers[kWaveBuffers];
};

/** The mixed sound, written to a file: the check that the sound is there. */
class AudioDump {
public:
	~AudioDump() { close(); }

	bool open(const std::string &path, uint32_t rate) {
		close();
		// The binary mode: the bytes of the file are the bytes of the
		// mix, and the same bytes as the dump of the Linux host.
		_file = _wfopen(utf8ToWide(path).c_str(), L"wb");
		if (!_file)
			return false;
		_rate = rate;
		_bytes = 0;
		writeHeader();
		return true;
	}

	void write(const int16_t *samples, size_t frames) {
		if (!_file)
			return;
		fwrite(samples, 2, frames, _file);
		_bytes += (uint32_t)(frames * 2);
	}

	void close() {
		if (!_file)
			return;
		// The sizes of the file are only known at the end.
		fseek(_file, 4, SEEK_SET);
		const uint32_t riffSize = 36 + _bytes;
		fwrite(&riffSize, 4, 1, _file);
		fseek(_file, 40, SEEK_SET);
		fwrite(&_bytes, 4, 1, _file);
		fclose(_file);
		_file = nullptr;
	}

private:
	void writeHeader() {
		const uint16_t channels = 1;
		const uint16_t bits = 16;
		const uint16_t format = 1;
		const uint32_t byteRate = _rate * channels * bits / 8;
		const uint16_t blockAlign = channels * bits / 8;
		const uint32_t riffSize = 36 + _bytes;
		const uint32_t dataSize = _bytes;

		fwrite("RIFF", 1, 4, _file);
		fwrite(&riffSize, 4, 1, _file);
		fwrite("WAVE", 1, 4, _file);
		fwrite("fmt ", 1, 4, _file);
		const uint32_t fmtSize = 16;
		fwrite(&fmtSize, 4, 1, _file);
		fwrite(&format, 2, 1, _file);
		fwrite(&channels, 2, 1, _file);
		fwrite(&_rate, 4, 1, _file);
		fwrite(&byteRate, 4, 1, _file);
		fwrite(&blockAlign, 2, 1, _file);
		fwrite(&bits, 2, 1, _file);
		fwrite("data", 1, 4, _file);
		fwrite(&dataSize, 4, 1, _file);
	}

	FILE *_file = nullptr;
	uint32_t _rate = 22050;
	uint32_t _bytes = 0;
};

} // end of anonymous namespace

/**
 * The soft limit of a sample of the mixer.
 *
 * The sum of the channels does not fit into a sample of 16 bits: the music
 * and the voice together are louder than the sample.  A hard limit cuts the
 * top of the sum off, and the cut is heard as a click in the speech (the
 * sum goes up to the limit and stays there for a few samples, and then it
 * goes down again).  The soft limit rounds the top off instead: the sum
 * below the knee is not touched at all, and the sum above the knee is
 * pressed to the bound smoothly, so there is no corner and no click.
 *
 * The result is always below the bound: the sum of the channels never
 * reaches the limit of the int16_t and never wraps around.  The knee is
 * 6% of the range, so only the loudest peaks of the game reach it.
 */
static double softLimit(double sample) {
	const double limit = 32767.0;
	const double floor = -32768.0;
	const double knee = 2048.0;

	if (sample > limit - knee) {
		const double over = (sample - (limit - knee)) / knee;
		return limit - knee + knee * (over / (1.0 + over));
	}

	if (sample < floor + knee) {
		const double over = ((floor + knee) - sample) / knee;
		return floor + knee - knee * (over / (1.0 + over));
	}

	return sample;
}

/**
 * The rate of the mixer.
 *
 * The mixer plays every channel at the rate of the samples of that
 * channel, so the rate of the mixer is the rate of the sounds of the
 * game.  The music of the pack is at 44100 Hz and the voices of 1994 are
 * at 22050 Hz; the mixer plays at 44100 Hz, so the music goes to the
 * device as it is and the voices are interpolated (the decision of the
 * operator of 02.12.2026, A4: at 22050 Hz the music was read every second
 * sample and the band above 11 kHz was folded down into it).
 *
 * The environment can ask for another rate: the corpus of the acceptance
 * of the earlier waves was taken at 22050 Hz.
 */
static uint32_t mixerRate() {
	const char *env = getenv("LOL_MIXER_RATE");
	if (env && *env) {
		const unsigned long value = strtoul(env, nullptr, 10);
		if (value >= 8000 && value <= 96000)
			return (uint32_t)value;
	}
	return 44100;
}

/**
 * The bound of the dump of the sound on the virtual clock, in seconds.
 *
 * The game runs faster than the wall clock, and the timeline of its sound
 * is hours long: the dump is a measurement, and a measurement has a size.
 * The environment can ask for another bound.
 */
static double dumpSeconds() {
	const char *env = getenv("LOL_MIXER_DUMP_SECONDS");
	if (env && *env) {
		const double value = atof(env);
		if (value > 0.0)
			return value;
	}
	return 120.0;
}

uint32_t WindowsMixer::_clock() const {
	Host *host = getHost();
	return host ? host->getMillis() : 0;
}

/**
 * The frame of the timeline of the sound at the clock of the host.
 *
 * The timeline of the sound is counted in the frames of the output of the
 * mixer, and the clock of the host is the clock of the game on the virtual
 * clock: the sound of the game is then a function of the clock of the game
 * and of nothing else.
 */
double WindowsMixer::frameOf(uint32_t clock) const {
	const int64_t since = (int64_t)clock - _timelineStart.load();
	if (since <= 0)
		return 0.0;
	return (double)since * (double)_rate / 1000.0;
}

/**
 * The clock of the host has gone back by deltaMillis.
 *
 * The clock of the game starts with the first frame the game shows.  The
 * timeline of the sound moves with the clock, and the channels that are
 * playing keep their place in it (their frames do not move): the sound of
 * the game does not jump when the clock of the game starts.
 */
void WindowsMixer::rebaseClock(int64_t deltaMillis) {
	_timelineStart.fetch_sub(deltaMillis);
}

WindowsMixer::WindowsMixer() {
	_rate = mixerRate();
}

WindowsMixer::~WindowsMixer() {
	// The mixing thread stops with the mixer: the host owns it.
	g_mixRunning = false;
	if (g_mixThread.joinable())
		g_mixThread.join();
}

void WindowsMixer::playStream(SoundType type, SoundHandle *handle,
                            AudioBuffer *buffer, int id, int volume,
                            uint8_t balance) {
	// The id is the identifier of the stream: the framework plays a stream
	// with the same id only once.  The game does not use it.
	(void)id;
	// The balance is the panning of the framework.  The device of the host
	// is mono, and the panning is left alone.
	(void)balance;
	if (!buffer)
		return;

	Channel channel;
	channel.handle.value = _nextHandle++;
	channel.rate = buffer->rate() ? buffer->rate() : 22050;
	// The times of the sound are the times of the game: the frame of the
	// timeline where the sound starts, and the frame where it is over.
	channel.startFrame = frameOf(_clock());
	channel.endFrame = channel.startFrame +
                   (double)buffer->lengthMsec() * (double)_rate / 1000.0;
	channel.type = type;
	// The music of the game repeats until another theme is played: the file
	// of the pack is one pass of the theme, and the theme of the original
	// game never ends on its own.  The voice and the effects are not
	// repeated.
	channel.loop = (type == kMusicSoundType);
	// The volume of the sound itself: the game gives it as the volume of
	// the call, and it is the volume the sound is heard at.  Without it the
	// voice and the music were played at the full scale both, and their sum
	// did not fit into the samples of the mixer.
	channel.volume = volume < 0 ? kMaxMixerVolume : (volume > kMaxMixerVolume ? kMaxMixerVolume : volume);

	// The samples are kept: the mixer writes them when their time comes.
	const uint8_t *data = buffer->data();
	const uint32_t size = buffer->size();
	const uint32_t count = size / 2;
	channel.samples.resize(count);
	for (uint32_t i = 0; i < count; ++i)
		channel.samples[i] = (int16_t)((uint16_t)data[i * 2] | ((uint16_t)data[i * 2 + 1] << 8));
	channel.playing = count > 0;

	// The music repeats, and the repeat is of the sound of the theme.
	// The file of the pack is one pass of the theme, and the silence at
	// the ends of the file is the padding of the file, not the music: the
	// theme of the original game never ends on its own, and its repeat
	// has no hole in it.  The hole of the padding was heard: the music
	// stopped for the length of the padding and began again from the
	// start of the theme.
	if (channel.loop && count > 0) {
		const int16_t threshold = 8;
		size_t first = 0;
		while (first < count && channel.samples[first] > -threshold && channel.samples[first] < threshold)
			first++;
		size_t last = count;
		while (last > first && channel.samples[last - 1] > -threshold && channel.samples[last - 1] < threshold)
			last--;
		if (first >= last) {
			channel.playing = false;
		} else {
			channel.loopStart = first;
			channel.loopEnd = last + 1 < count ? last + 1 : count;
		}
	}

	const SoundHandle soundHandle = channel.handle;
	{
		std::lock_guard<std::mutex> lock(_mutex);
		_channels.push_back(std::move(channel));
	}

	if (handle)
		*handle = soundHandle;

	delete buffer;

	startThread();
}

void WindowsMixer::stopHandle(SoundHandle handle) {
	// The sound is stopped at the place of its samples where the game
	// stopped it: the tail of the sound that was not mixed yet is heard,
	// and the sound of the game does not depend on the order of the
	// threads.  The channel itself is gone after the mixer has come to
	// that place: the game asks after the stop whether the sound is still
	// playing, and the answer has to be the same as it has always been.
	Host *host = getHost();
	const bool timeline = host && host->virtualClock();
	const double now = frameOf(_clock());
	std::lock_guard<std::mutex> lock(_mutex);
	for (auto &c : _channels) {
		if (c.handle == handle && !c.stopped) {
			c.stopped = true;
			c.stopPosition = timeline
				? (now - c.startFrame) * (double)c.rate / (double)_rate
				: c.position;
			if (c.stopPosition < 0.0)
				c.stopPosition = 0.0;
			return;
		}
	}
}

bool WindowsMixer::isSoundHandleActive(SoundHandle handle) const {
	// The end of a channel is the end of its stream, and not the end of the
	// time of the game: upstream ScummVM keeps a sound in the mixer while
	// its stream plays, and the mixer forgets it when the stream is over
	// (Audio::MixerImpl::isSoundHandleActive).
	//
	// The time of the sound is the time of the host, and on the virtual
	// clock it is the time of the game: the voice is over after its own
	// length in the ticks of the game, and the game waits for it exactly
	// that long.  The tempo of the dialogue is then the tempo of the game
	// and not the speed of the machine.
	const double now = frameOf(_clock());
	std::lock_guard<std::mutex> lock(_mutex);
	for (const auto &c : _channels) {
		if (c.handle == handle) {
			if (c.stopped)
				return false;
			// The music of the game repeats until another theme is played.
			if (c.loop)
				return true;
			return now < c.endFrame;
		}
	}
	return false;
}

uint32_t WindowsMixer::getSoundElapsedTime(SoundHandle handle) const {
	// The time the sound has been playing, not the time it has left: the
	// game asks how long a voice has been talking.  The time is the time of
	// the host, and on the virtual clock it is the time of the game.
	const double now = frameOf(_clock());
	std::lock_guard<std::mutex> lock(_mutex);
	for (const auto &c : _channels) {
		if (c.handle == handle) {
			const double elapsed = (now - c.startFrame) * 1000.0 / (double)_rate;
			return elapsed > 0.0 ? (uint32_t)elapsed : 0;
		}
	}
	return 0;
}

void WindowsMixer::setVolumeForSoundType(SoundType type, int volume) {
	std::lock_guard<std::mutex> lock(_mutex);
	_volumes[type & 3] = volume;
}

void WindowsMixer::startThread() {
	if (g_mixRunning.exchange(true))
		return;
	g_mixThread = std::thread([this] {
		/**
		 * Mix one block of the output of the sound.
		 *
		 * On the wall clock the place of a channel in its samples is the
		 * place the mixer has come to, and on the timeline of the game it
		 * is the frame of the timeline: the sound of the game is then the
		 * same sound in every run, byte for byte.  The arithmetic order
		 * is the one of the Linux mixer, sample for sample, so the dump
		 * of the two hosts is the same file.
		 */
		auto mixBlock = [this](uint32_t rate, size_t block, uint64_t firstFrame, bool timeline) {
			std::fill(g_sums.begin(), g_sums.end(), 0.0);
			std::lock_guard<std::mutex> lock(_mutex);

			for (auto &c : _channels) {
				if (!c.playing || c.samples.empty())
					continue;

				const int volume = _volumes[c.type & 3];
				if (volume <= 0)
					continue;

				const double step = (double)c.rate / (double)rate;
				// The region of the samples that is played: for the music it
				// is the sound of the theme, without the padding of the file.
				const size_t regionStart = c.loop ? c.loopStart : 0;
				const size_t regionEnd = c.loop ? c.loopEnd : c.samples.size();
				// The volume of the category and the volume of the sound
				// itself: the sound is heard at the product of them.
				const double gain = ((double)volume / 256.0) *
				                    ((double)c.volume / 256.0);
				// The place of the channel in its samples at the first frame of the
				// block.
				double start = c.position;
				if (timeline) {
					start = ((double)firstFrame - c.startFrame) * step;
					// The music repeats: the place of the channel in the theme is
					// a place inside the region of the samples.
					if (c.loop && start >= (double)regionEnd)
						start = (double)regionStart +
						        fmod(start - (double)regionEnd, (double)(regionEnd - regionStart));
				}
				for (size_t i = 0; i < block; ++i) {
					double position = start + (double)i * step;
					// The sound has not started yet.
					if (position < 0.0)
						continue;
					// The game stopped the sound.
					if (c.stopped && position >= c.stopPosition)
						break;
					size_t index = (size_t)position;
					if (index + 1 >= regionEnd) {
						if (!c.loop) {
							c.playing = false;
							break;
						}
						// The music starts again: the theme of the game
						// repeats until another one is played.
						position = (double)regionStart + (position - (double)regionEnd);
						index = regionStart;
					}
					const double part = position - (double)index;
					const double value = (double)c.samples[index] * (1.0 - part) +
					                    (double)c.samples[index + 1] * part;
					// The sum of the channels is not limited here: the
					// limit is soft, and it is applied when every channel
					// of the step is summed up (a hard limit cuts the top
					// of the sum off, and the cut is heard as a click).
					g_sums[i] += value * gain;
				}
				c.position = start + (double)block * step;
				if (!timeline) {
					if (c.position + 1.0 >= (double)regionEnd) {
						if (c.loop)
							c.position = (double)regionStart;
						else
							c.playing = false;
					}
				}
			}

			// The channels that were stopped and that the mixer has come to are
			// gone: the game asks after the stop whether the sound is still
			// playing, and the answer is the same as it has always been.
			for (auto it = _channels.begin(); it != _channels.end();) {
				if (it->stopped && it->position >= it->stopPosition)
					it = _channels.erase(it);
				else
					++it;
			}

			for (size_t i = 0; i < block; ++i)
				g_mixed[i] = (int16_t)softLimit(g_sums[i]);
		};

		const uint32_t rate = _rate;
		fprintf(stderr, "lolcore: the mixer plays at %u Hz\n", rate);
		const size_t frames = 1024;
		g_mixed.resize(frames);
		// The sum of the channels is kept as a number of the full range: the
		// soft limit is applied when every channel of the step is summed up,
		// and not after every channel.
		g_sums.resize(frames);

		WaveOutOutput wave;
		AudioDump dump;
		bool waveOpen = false;
		bool dumpOpen = false;
		uint32_t tries = 0;
		uint32_t steps = 0;
		// The device that was lost in the middle of the game is opened again
		// at once: the blind time of the old code was 64 steps of the mixer
		// (about three seconds), and the sound of the game was broken for
		// that time.  The wait grows when the device keeps refusing, so that
		// a device that is gone does not cost the game a step every 46 ms.
		uint32_t downSteps = 0;
		uint32_t downCount = 0;
		bool deviceLost = false;
		// The instrument: the steps of the mixer that were late.  A late step
		// is a step whose sound the device did not get in time, and it is the
		// cause of the underrun of the device.
		uint32_t lateSteps = 0;
		unsigned long long maxLateNs = 0;
		// The message about the missing device is printed once: the device is
		// tried again and again, but a game that runs without a sound must
		// not fill the console with the same line.
		bool soundErrorShown = false;

		// The length of one step of the mixer: the time of the sound it plays.
		const long long stepNanos = (long long)((1000000000.0 * (double)frames) / (double)rate);

		// THE CLOCK OF THE MIXER IS THE CLOCK OF THE HOST.  On the virtual
		// clock the host counts the time of the game in the ticks of the game,
		// and the mixer follows it: the frames of the output are the frames of
		// the clock of the game, and two runs of the same scenario are the same
		// sound, byte for byte.
		Host *host = getHost();
		const bool virtualClock = host && host->virtualClock();

		// The bound of the dump on the virtual clock: the game runs faster than
		// the wall clock, and the timeline of its sound is hours long.  The
		// sound of the game is a file, and the file has a size.
		uint64_t maxFrames = 0;
		if (virtualClock)
			maxFrames = (uint64_t)(dumpSeconds() * (double)rate);

		while (g_mixRunning.load()) {
			if (virtualClock) {
				// THE TIMELINE OF THE GAME: the frames of the output are the
				// frames of the clock of the host.  The device is not opened:
				// the sound of a test run is a file, not a sound.
				const uint32_t now = _clock();
				const int64_t since = (int64_t)now - _timelineStart.load();
				const uint64_t exact = (uint64_t)(since > 0 ? since : 0) *
				                       (uint64_t)rate + _frameRemainder;
				const uint64_t target = exact / 1000;
				_frameRemainder = exact % 1000;
				if (target <= _frameIndex) {
					// The game is ahead of the sound: there is nothing to mix.
					std::this_thread::sleep_for(std::chrono::milliseconds(1));
					continue;
				}
				uint64_t left = target - _frameIndex;
				if (maxFrames) {
					if (_frameIndex >= maxFrames)
						left = 0;
					else if (_frameIndex + left > maxFrames)
						left = maxFrames - _frameIndex;
				}
				while (left > 0 && g_mixRunning.load()) {
					const size_t block = (size_t)(left > (uint64_t)frames ? (uint64_t)frames : left);
					mixBlock(rate, block, _frameIndex, true);
					if (!_dumpPath.empty() && !dumpOpen) {
						dumpOpen = dump.open(_dumpPath, rate);
						if (!dumpOpen)
							fprintf(stderr, "lolcore: failed to open sound file %s\n", _dumpPath.c_str());
					}
					dump.write(g_mixed.data(), block);
					_frameIndex += block;
					left -= block;
				}
				continue;
			}

			const auto stepStart = std::chrono::steady_clock::now();
			if (!_dumpPath.empty() && !dumpOpen) {
				dumpOpen = dump.open(_dumpPath, rate);
				if (!dumpOpen)
					fprintf(stderr, "lolcore: failed to open sound file %s\n", _dumpPath.c_str());
			}
			mixBlock(rate, frames, _frameIndex, false);

			// The device is opened when the first sound comes: a game that is
			// run without a sound must not wait for it.
			steps++;
			// The device that was lost in the middle of the game is opened
			// again at once: the blind time of the old code was 64 steps of
			// the mixer (about three seconds), and the sound of the game was
			// broken for that time.
			bool tryDevice = false;
			if (!waveOpen) {
				if (deviceLost) {
					if (downSteps > 0) {
						downSteps--;
						downCount++;
					} else {
						tryDevice = true;
					}
				} else if ((++tries % 64) == 1) {
					tryDevice = true;
				}
			}
			if (tryDevice) {
				std::string error;
				waveOpen = wave.open(rate, error);
				if (waveOpen)
					fprintf(stderr, "lolcore: sound goes through waveOut\n");
				else if (!soundErrorShown) {
					soundErrorShown = true;
					fprintf(stderr, "lolcore: no sound (%s), retries continue without messages\n", error.c_str());
				}
				// The device that was lost is open again: the time it was
				// closed is the hole that was heard.
				if (deviceLost) {
					if (waveOpen) {
						fprintf(stderr, "lolcore: the device was closed for %u ms at %u ms\n",
						        (unsigned)(((unsigned long long)downCount * (unsigned long long)stepNanos) / 1000000ULL),
						        (unsigned)(((unsigned long long)steps * (unsigned long long)stepNanos) / 1000000ULL));
						deviceLost = false;
						downCount = 0;
						downSteps = 0;
					} else {
						// The device is still not there: the wait grows.
						downSteps = downSteps < 8 ? (downSteps ? downSteps * 2 : 1) : 8;
					}
				}
			}

			if (waveOpen) {
				if (!wave.write(g_mixed.data(), frames)) {
					// The device is lost: it is opened again at once, and the
					// time it was closed is the hole that was heard.
					waveOpen = false;
					deviceLost = true;
					downSteps = 1;
					downCount = 0;
				} else if (wave.lostFrames > 0 && (steps % 64) == 0)
					fprintf(stderr, "lolcore: the device did not take %u frames of the sound\n",
					        wave.lostFrames);
			}
			dump.write(g_mixed.data(), frames);

			// The pace of the sound is the pace of the sound: one step of the
			// mixer is as long as the sound it plays, whatever the device does.
			// A device that is slow loses a frame, but the sound and the game
			// keep their tempo.
			const auto stepEnd = std::chrono::steady_clock::now();
			const long long spent = std::chrono::duration_cast<std::chrono::nanoseconds>(
				stepEnd - stepStart).count();
			if (spent < stepNanos) {
				std::this_thread::sleep_for(std::chrono::nanoseconds(stepNanos - spent));
			} else {
				// The step was late: the sound of it was late as well.
				lateSteps++;
				if ((unsigned long long)spent > maxLateNs)
					maxLateNs = (unsigned long long)spent;
			}
		}
		if (virtualClock)
			fprintf(stderr, "lolcore: the mixer is on the virtual clock of the game: it cannot be late\n");
		else
			fprintf(stderr, "lolcore: the mixer was late %u times, the longest delay %u ms\n",
			        lateSteps, (unsigned)(maxLateNs / 1000000ULL));

		dump.close();
		wave.close();
	});
}

} // namespace lol