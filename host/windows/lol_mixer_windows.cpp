/*
 * lolcore — the Windows mixer.
 *
 * The channel table and the virtual-clock timeline of the Linux mixer
 * without the audio device: the game plays its sounds on the channels,
 * asks how long a voice has been talking, and the answers are the ones
 * the Linux host gives on the clock of the game. Nothing is written to a
 * device and nothing is dumped: the device (WASAPI or winmm) and
 * --dump-audio are C011, and the mixing thread that walks the timeline
 * with the _frameIndex / _frameRemainder pacing comes with it.
 *
 * THE CLOCK OF THE MIXER IS THE CLOCK OF THE HOST.  On the wall clock the
 * sound of the game is mixed as it is played.  On the virtual clock the
 * host counts the time of the game in the ticks of the game, and the
 * mixer follows it: the game waits for the voice with the clock of the
 * host as well, so the tempo of the dialogue is the tempo of the game and
 * not the speed of the machine.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "lol_host_windows.h"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <mutex>
#include <string>
#include <utility>
#include <vector>

namespace lol {

// The rate of the mixer: the rate of the output of the sound.  It is read
// once, when the mixer is made, and the frames of the timeline of the sound
// are counted in it.
static uint32_t mixerRate();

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
	// There is no thread: the mixing of C011 is not here yet.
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
	// the call, and it is the volume the sound is heard at.
	channel.volume = volume < 0 ? kMaxMixerVolume : (volume > kMaxMixerVolume ? kMaxMixerVolume : volume);

	// The samples are kept: the mixer of C011 writes them when their time
	// comes, and the answers of this card are given without them.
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
	// has no hole in it.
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
	// The headless host of C009 has no device and no mixing thread: the
	// answers to the game are given from the channel table alone, on the
	// timeline of the game.  C011 brings the device and the thread that
	// walks the timeline with the _frameIndex / _frameRemainder pacing.
}

} // namespace lol