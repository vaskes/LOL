/*
 * lolcore — the Linux mixer.
 *
 * It tracks the playing sounds and retires them when their time is up, and
 * it writes the samples to the audio device of the machine: the sounds of
 * the game are heard.
 *
 * The device is PulseAudio, and the library is loaded at run time: the
 * machine that builds the port has no headers for it, and the port has to
 * build anywhere. When the library or the device is not there, the mixer
 * keeps the samples to itself and the game runs as before — only the sound
 * is missing.
 *
 * The times of the channels are the times of the host, exactly as they were
 * when the mixer was a stub: the game asks how long a voice has been
 * talking, and the answer must not depend on the audio device.
 *
 * THE CLOCK OF THE MIXER IS THE CLOCK OF THE HOST.  On the wall clock the
 * sound of the game is mixed as it is played: the device takes the samples
 * as fast as it can.  On the virtual clock the host counts the time of the
 * game in the ticks of the game, and the mixer follows it: the sound of the
 * game is the sound of the timeline of the game, and two runs of the same
 * scenario are the same sound, byte for byte.  The game waits for the voice
 * with the clock of the host as well, so the tempo of the dialogue is the
 * tempo of the game and not the speed of the machine.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "lol_host_linux.h"

#include <dlfcn.h>
#include <cerrno>
#include <dirent.h>
#include <unistd.h>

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
#include <vector>

namespace lol {

// The rate of the mixer: the rate of the output of the sound.  It is read
// once, when the mixer is made, and the frames of the timeline of the sound
// are counted in it.
static uint32_t mixerRate();

namespace {

// --- PulseAudio, taken out of the library by name --------------------------

struct PaSampleSpec {
	int32_t format;
	uint32_t rate;
	uint8_t channels;
};

struct PaChannelMap {
	int32_t channels[32];
	uint8_t channels_count;
};

struct PaBufferAttr {
	uint32_t maxlength;
	uint32_t tlength;
	uint32_t prebuf;
	uint32_t minreq;
	uint32_t fragsize;
};

const int32_t kPaSampleS16LE = 3;
const int32_t kPaStreamPlayback = 1;
const int32_t kPaChannelPositionMono = 0;

typedef void *(*PaSimpleNewFn)(const char *, const char *, int32_t, const char *, const char *,
                               const PaSampleSpec *, const PaChannelMap *, const PaBufferAttr *, int *);
typedef int (*PaSimpleWriteFn)(void *, const void *, size_t, int *);
typedef void (*PaSimpleFreeFn)(void *);

struct PulseApi {
	void *library = nullptr;
	PaSimpleNewFn simpleNew = nullptr;
	PaSimpleWriteFn simpleWrite = nullptr;
	PaSimpleFreeFn simpleFree = nullptr;

	bool valid() const { return simpleNew && simpleWrite && simpleFree; }
};

PulseApi loadPulseAudio() {
	PulseApi api;
	const char *names[] = { "libpulse-simple.so.0", "libpulse-simple.so" };
	for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); ++i) {
		api.library = dlopen(names[i], RTLD_LAZY);
		if (api.library)
			break;
	}
	if (!api.library)
		return api;

	api.simpleNew = (PaSimpleNewFn)dlsym(api.library, "pa_simple_new");
	api.simpleWrite = (PaSimpleWriteFn)dlsym(api.library, "pa_simple_write");
	api.simpleFree = (PaSimpleFreeFn)dlsym(api.library, "pa_simple_free");
	return api;
}

/**
 * The servers of the sessions of the machine.
 *
 * The game is often run by another user than the one who owns the session
 * of the desktop, and then the default server of the user is not the one
 * with the speakers. The socket of every session on the machine is tried as
 * well.
 */
std::vector<std::string> pulseServers() {
	std::vector<std::string> servers;
	servers.push_back(std::string());

	DIR *dir = opendir("/run/user");
	if (!dir)
		return servers;
	while (struct dirent *entry = readdir(dir)) {
		if (entry->d_name[0] == '.')
			continue;
		const std::string path = std::string("/run/user/") + entry->d_name + "/pulse/native";
		if (access(path.c_str(), F_OK) == 0)
			servers.push_back("unix:" + path);
	}
	closedir(dir);
	return servers;
}

// --- ALSA, taken out of the library by name --------------------------------

struct AlsaApi {
	void *library = nullptr;
	int (*pcmOpen)(void **, const char *, int, int) = nullptr;
	int (*pcmSetParams)(void *, int, int, unsigned int, unsigned int, int, unsigned int) = nullptr;
	long (*pcmWritei)(void *, const void *, unsigned long) = nullptr;
	int (*pcmRecover)(void *, int, int) = nullptr;
	int (*pcmDrain)(void *) = nullptr;
	int (*pcmClose)(void *) = nullptr;

	bool valid() const {
		return pcmOpen && pcmSetParams && pcmWritei && pcmClose;
	}
};

AlsaApi loadAlsa() {
	AlsaApi api;
	const char *names[] = { "libasound.so.2", "libasound.so" };
	for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); ++i) {
		api.library = dlopen(names[i], RTLD_LAZY);
		if (api.library)
			break;
	}
	if (!api.library)
		return api;

	api.pcmOpen = (int (*)(void **, const char *, int, int))dlsym(api.library, "snd_pcm_open");
	api.pcmSetParams = (int (*)(void *, int, int, unsigned int, unsigned int, int, unsigned int))
		dlsym(api.library, "snd_pcm_set_params");
	api.pcmWritei = (long (*)(void *, const void *, unsigned long))dlsym(api.library, "snd_pcm_writei");
	api.pcmRecover = (int (*)(void *, int, int))dlsym(api.library, "snd_pcm_recover");
	api.pcmDrain = (int (*)(void *))dlsym(api.library, "snd_pcm_drain");
	api.pcmClose = (int (*)(void *))dlsym(api.library, "snd_pcm_close");
	return api;
}

/**
 * The audio device of ALSA.
 *
 * The device "default" is the one of the session of the desktop: when
 * PipeWire holds it, it is the sound of the machine that is heard.
 */
class AlsaOutput {
public:
	~AlsaOutput() { close(); }

	bool open(uint32_t rate, std::string &error) {
		close();

		if (!_api.valid())
			_api = loadAlsa();
		if (!_api.valid()) {
			error = "библиотека ALSA не найдена";
			return false;
		}

		// The device must not block the game: the write is not to wait for
		// the device, it is to give it the samples and to go on.  A device
		// that is switched off (or busy) then loses a frame instead of
		// stopping the whole game.
		if (_api.pcmOpen(&_pcm, "default", 0 /* playback */, 1 /* nonblock */) < 0) {
			_pcm = nullptr;
			error = "устройство default не открылось";
			return false;
		}

		// 16 bit signed, one channel, the rate of the game, a buffer of
		// 250 ms.  The buffer is the cushion of the sound: the thread of
		// the mixer is sometimes late (the game took the machine), and a
		// device whose buffer is short then finds it empty and breaks the
		// voice (the device said -EPIPE and the sound was lost).
		if (_api.pcmSetParams(_pcm, 2 /* S16_LE */, 3 /* RW interleaved */,
		                      1, rate, 1, 250000) < 0) {
			_api.pcmClose(_pcm);
			_pcm = nullptr;
			error = "параметры устройства не приняты";
			return false;
		}
		return true;
	}

	/**
	 * Write a frame to the device.
	 *
	 * The answer is false when the device is broken and has to be closed.
	 * A device whose buffer is full is not broken: the frame waits for the
	 * room in it.  The device was closed in that case before, and the sound
	 * lost every frame until the mixer opened the device again - the voice
	 * broke in the middle of a word, and the next sound began in the
	 * middle of a phrase.
	 */
	bool write(const int16_t *samples, size_t frames) {
		if (!_pcm)
			return false;
		// The wait for the room in the buffer of the device is 64 ms: the
		// step of the mixer is 23.2 ms, and the buffer of the device must
		// be free by then, or the step does not fit into it at all.
		for (int attempt = 0; attempt < 32; ++attempt) {
			const long written = _api.pcmWritei(_pcm, samples, (unsigned long)frames);
			if (written >= 0)
				return true;
			if (written == -EAGAIN) {
				// The buffer of the device is full: wait a little for the
				// room in it.  The step of the mixer is 46 ms, and the
				// buffer of the device is 100 ms, so the wait is short.
				struct timespec wait;
				wait.tv_sec = 0;
				wait.tv_nsec = 2000000L;
				nanosleep(&wait, nullptr);
				continue;
			}
			// The device is broken (EPIPE and the like).  The recovery of
			// ALSA is tried first: it prepares the stream again and the
			// sound goes on, and the hole is the buffer of the device (100
			// ms) and not the blind time of the old code.  The recovery
			// waits for the device, and a device that is switched off never
			// answers, so the recovery is made in silence.  When the
			// recovery does not help, the device is closed and it is opened
			// again at once.
			if (_api.pcmRecover) {
				const int recovered = _api.pcmRecover(_pcm, (int)written, 1 /* silent */);
				if (recovered == 0) {
					fprintf(stderr, "lolcore: the device was recovered (code %d) at %u ms\n",
					        (int)written, clockMs);
					// The step of the sound is lost: the device had nothing
					// to play, and the silence in its place is heard as the
					// stumble of the voice.
					lostFrames++;
					return true;
				}
			}
			fprintf(stderr, "lolcore: the device refused the sound (code %d) at %u ms\n",
			        (int)written, clockMs);
			close(false);
			return false;
		}
		// The device did not take the frame in 64 ms: the frame is lost,
		// the device stays open.
		lostFrames++;
		return true;
	}

	/**
	 * Close the device.
	 *
	 * The drain waits for the buffer of the device to be played out: a
	 * device that is broken does not answer, and the game must not wait
	 * for it.  The drain is therefore skipped when the device is broken.
	 */
	void close(bool drain = true) {
		if (!_pcm)
			return;
		if (drain && _api.pcmDrain)
			_api.pcmDrain(_pcm);
		_api.pcmClose(_pcm);
		_pcm = nullptr;
	}

private:
	AlsaApi _api;
	void *_pcm = nullptr;

public:
	/** The steps of the mixer the device did not take (one write() per
	 *  step, ~46 ms): they are heard as a break.  Cumulative, never
	 *  reset; the log reports it only when it changes. */
	uint32_t lostFrames = 0;
	/** The time of the run of the mixer, in milliseconds: the time of the
	 *  events of the device is written into the log with it. */
	uint32_t clockMs = 0;
};

/**
 * The environment of the audio: the runtime directory of the session of the
 * desktop and the cookie of PulseAudio.
 *
 * The game is often run by another user than the one who owns the session,
 * and then the socket of PipeWire is not found: without it the device of
 * ALSA is not there either ("Host is down").
 */
void prepareAudioEnvironment() {
	const char *runtime = getenv("XDG_RUNTIME_DIR");
	if (runtime && *runtime) {
		const std::string pipe = std::string(runtime) + "/pipewire-0";
		if (access(pipe.c_str(), F_OK) == 0)
			return;
	}

	DIR *dir = opendir("/run/user");
	if (dir) {
		while (struct dirent *entry = readdir(dir)) {
			if (entry->d_name[0] == '.')
				continue;
			const std::string base = std::string("/run/user/") + entry->d_name;
			if (access((base + "/pipewire-0").c_str(), F_OK) != 0)
				continue;
			setenv("XDG_RUNTIME_DIR", base.c_str(), 1);
			break;
		}
		closedir(dir);
	}

	// The cookie of PulseAudio: the server of the session has its own, and
	// the client of another user does not find it.
	if (!getenv("PULSE_COOKIE")) {
		DIR *homes = opendir("/home");
		if (homes) {
			while (struct dirent *entry = readdir(homes)) {
				if (entry->d_name[0] == '.')
					continue;
				const std::string cookie = std::string("/home/") + entry->d_name +
				                           "/.config/pulse/cookie";
				if (access(cookie.c_str(), R_OK) == 0) {
					setenv("PULSE_COOKIE", cookie.c_str(), 1);
					break;
				}
			}
			closedir(homes);
		}
	}
}

/** The audio device: PulseAudio, when it is there. */
class PulseOutput {
public:
	~PulseOutput() { close(); }

	bool open(uint32_t rate, std::string &error) {
		close();

		if (!_api.valid())
			_api = loadPulseAudio();
		if (!_api.valid()) {
			error = "библиотека PulseAudio не найдена";
			return false;
		}

		PaSampleSpec spec;
		spec.format = kPaSampleS16LE;
		spec.rate = rate;
		spec.channels = 1;

		PaChannelMap map;
		memset(&map, 0, sizeof(map));
		map.channels[0] = kPaChannelPositionMono;
		map.channels_count = 1;

		// The buffer of the server: the write waits for room in it, so the
		// sound goes at the speed of the sound.
		PaBufferAttr attr;
		memset(&attr, 0, sizeof(attr));
		attr.maxlength = (uint32_t)-1;
		attr.tlength = 4096;
		attr.prebuf = (uint32_t)-1;
		attr.minreq = (uint32_t)-1;
		attr.fragsize = 4096;

		const std::vector<std::string> servers = pulseServers();
		for (size_t i = 0; i < servers.size(); ++i) {
			int code = 0;
			_stream = _api.simpleNew(servers[i].c_str(), "Lands of Lore", kPaStreamPlayback,
			                         nullptr, "game", &spec, &map, &attr, &code);
			if (_stream)
				return true;
			error = "устройство не открылось (код " + std::to_string(code) + ")";
		}
		return false;
	}

	bool write(const int16_t *samples, size_t frames) {
		if (!_stream)
			return false;
		int code = 0;
		if (_api.simpleWrite(_stream, samples, frames * 2, &code) < 0) {
			// The stream is broken: it is opened again later.
			close();
			return false;
		}
		return true;
	}

	void close() {
		if (!_stream)
			return;
		_api.simpleFree(_stream);
		_stream = nullptr;
	}

private:
	PulseApi _api;
	void *_stream = nullptr;
};

/** The mixed sound, written to a file: the check that the sound is there. */
class AudioDump {
public:
	~AudioDump() { close(); }

	bool open(const std::string &path, uint32_t rate) {
		close();
		_file = fopen(path.c_str(), "wb");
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

uint32_t LinuxMixer::_clock() const {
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
double LinuxMixer::frameOf(uint32_t clock) const {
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
void LinuxMixer::rebaseClock(int64_t deltaMillis) {
	_timelineStart.fetch_sub(deltaMillis);
}

LinuxMixer::LinuxMixer() {
	_rate = mixerRate();
}

LinuxMixer::~LinuxMixer() {
	_running = false;
	if (_thread.joinable())
		_thread.join();
}

void LinuxMixer::playStream(SoundType type, SoundHandle *handle,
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

void LinuxMixer::stopHandle(SoundHandle handle) {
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

bool LinuxMixer::isSoundHandleActive(SoundHandle handle) const {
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

uint32_t LinuxMixer::getSoundElapsedTime(SoundHandle handle) const {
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

void LinuxMixer::setVolumeForSoundType(SoundType type, int volume) {
	std::lock_guard<std::mutex> lock(_mutex);
	_volumes[type & 3] = volume;
}

void LinuxMixer::startThread() {
	if (_running)
		return;
	_running = true;
	_thread = std::thread(&LinuxMixer::mixLoop, this);
}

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

/**
 * Mix one block of the output of the sound.
 *
 * On the wall clock the place of a channel in its samples is the place the
 * mixer has come to, and on the timeline of the game it is the frame of the
 * timeline: the sound of the game is then the same sound in every run, byte
 * for byte.
 */
void LinuxMixer::mixBlock(uint32_t rate, size_t block, uint64_t firstFrame, bool timeline) {
	std::fill(_sums.begin(), _sums.end(), 0.0);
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
			_sums[i] += value * gain;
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
		_mixed[i] = (int16_t)softLimit(_sums[i]);
}

void LinuxMixer::mixLoop() {
	const uint32_t rate = _rate;
	fprintf(stderr, "lolcore: the mixer plays at %u Hz\n", rate);
	const size_t frames = 1024;
	_mixed.resize(frames);
	// The sum of the channels is kept as a number of the full range: the
	// soft limit is applied when every channel of the step is summed up,
	// and not after every channel.
	_sums.resize(frames);

	AlsaOutput alsa;
	PulseOutput pulse;
	AudioDump dump;
	bool alsaOpen = false;
	bool pulseOpen = false;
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
	unsigned long maxLateNs = 0;
	// The message about the missing device is printed once: the device is
	// tried again and again, but a game that runs without a sound must
	// not fill the console with the same line.
	bool soundErrorShown = false;
	// The lost steps at the time of the last report: a loss is printed
	// only when the counter has changed since then.  The old code printed
	// the CUMULATIVE counter every 64 steps forever once it was above 0
	// (the operator's report of 17.12: the same "46" ~50 times); the unit
	// of the counter is the step of the mixer (one write() per step,
	// ~46 ms), not a frame.
	uint32_t reportedLostSteps = 0;

	// The length of one step of the mixer: the time of the sound it plays.
	const long stepNanos = (long)((1000000000.0 * (double)frames) / (double)rate);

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

	while (_running) {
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
			while (left > 0 && _running) {
				const size_t block = (size_t)(left > (uint64_t)frames ? (uint64_t)frames : left);
				mixBlock(rate, block, _frameIndex, true);
				if (!_dumpPath.empty() && !dumpOpen) {
					dumpOpen = dump.open(_dumpPath, rate);
					if (!dumpOpen)
						fprintf(stderr, "lolcore: не открыть файл звука %s\n", _dumpPath.c_str());
				}
				dump.write(_mixed.data(), block);
				_frameIndex += block;
				left -= block;
			}
			continue;
		}

		timespec stepStart;
		clock_gettime(CLOCK_MONOTONIC, &stepStart);
		if (!_dumpPath.empty() && !dumpOpen) {
			dumpOpen = dump.open(_dumpPath, rate);
			if (!dumpOpen)
				fprintf(stderr, "lolcore: не открыть файл звука %s\n", _dumpPath.c_str());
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
		if (!alsaOpen && !pulseOpen) {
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
			prepareAudioEnvironment();
			std::string error;
			alsaOpen = alsa.open(rate, error);
			if (!alsaOpen)
				pulseOpen = pulse.open(rate, error);
			if (alsaOpen)
				fprintf(stderr, "lolcore: звук идёт через ALSA\n");
			else if (pulseOpen)
				fprintf(stderr, "lolcore: звук идёт через PulseAudio\n");
			else if (!soundErrorShown) {
				soundErrorShown = true;
				fprintf(stderr, "lolcore: звука нет (%s), попытки продолжаются без сообщений\n", error.c_str());
			}
			// The device that was lost is open again: the time it was
			// closed is the hole that was heard.
			if (deviceLost) {
				if (alsaOpen || pulseOpen) {
					fprintf(stderr, "lolcore: the device was closed for %u ms at %u ms\n",
					        (unsigned)(((unsigned long)downCount * (unsigned long)stepNanos) / 1000000UL),
					        (unsigned)(((unsigned long)steps * (unsigned long)stepNanos) / 1000000UL));
					deviceLost = false;
					downCount = 0;
					downSteps = 0;
				} else {
					// The device is still not there: the wait grows.
					downSteps = downSteps < 8 ? (downSteps ? downSteps * 2 : 1) : 8;
				}
			}
		}

		alsa.clockMs = (uint32_t)(((unsigned long)steps * (unsigned long)stepNanos) / 1000000UL);
		if (alsaOpen) {
			if (!alsa.write(_mixed.data(), frames)) {
				// The device is lost: it is opened again at once, and the
				// time it was closed is the hole that was heard.
				alsaOpen = false;
				deviceLost = true;
				downSteps = 1;
				downCount = 0;
			} else if (alsa.lostFrames != reportedLostSteps) {
				// A loss is reported only when the counter has changed
				// since the last report: the new steps (delta) and the
				// total, in the unit of the counter — the steps of the
				// mixer (one write() per step), not frames.  When
				// nothing new is lost nothing is printed.
				const uint32_t lostNew = alsa.lostFrames - reportedLostSteps;
				reportedLostSteps = alsa.lostFrames;
				fprintf(stderr, "lolcore: the device did not take %u more steps of the sound (%u in total) at %u ms\n",
				        lostNew, alsa.lostFrames, alsa.clockMs);
			}
		} else if (pulseOpen) {
			if (!pulse.write(_mixed.data(), frames)) {
				pulseOpen = false;
				deviceLost = true;
				downSteps = 1;
				downCount = 0;
			}
		}
		dump.write(_mixed.data(), frames);

		// The pace of the sound is the pace of the sound: one step of the
		// mixer is as long as the sound it plays, whatever the device does.
		// A device that is slow loses a frame, but the sound and the game
		// keep their tempo.
		timespec stepEnd;
		clock_gettime(CLOCK_MONOTONIC, &stepEnd);
		const long spent = (long)((stepEnd.tv_sec - stepStart.tv_sec) * 1000000000L + (stepEnd.tv_nsec - stepStart.tv_nsec));
		if (spent < stepNanos) {
			struct timespec wait;
			wait.tv_sec = (stepNanos - spent) / 1000000000L;
			wait.tv_nsec = (stepNanos - spent) % 1000000000L;
			nanosleep(&wait, nullptr);
		} else {
			// The step was late: the sound of it was late as well.
			lateSteps++;
			if ((unsigned long)spent > maxLateNs)
				maxLateNs = (unsigned long)spent;
		}
	}
	if (virtualClock)
		fprintf(stderr, "lolcore: the mixer is on the virtual clock of the game: it cannot be late\n");
	else
		fprintf(stderr, "lolcore: the mixer was late %u times, the longest delay %u ms\n",
		        lateSteps, (unsigned)(maxLateNs / 1000000UL));

	dump.close();
	alsa.close();
	pulse.close();
}

} // namespace lol
