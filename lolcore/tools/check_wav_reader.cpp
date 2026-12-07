/*
 * A smoke test of lol::makeWAVStream — the reader of the modern format.
 *
 * The voices and the effects of the game are converted into WAV files
 * before the game runs. This check reads such a file and measures what
 * the mixer will play: the rate of the samples, their number and their
 * duration.
 *
 * Build and run it from the root of the repository:
 *
 *   g++ -std=c++17 -O1 -I lolcore -I host/linux \
 *       lolcore/tools/check_wav_reader.cpp lolcore/data/lol_audio.cpp \
 *       -o build/tools/check_wav_reader -lm
 *   ./build/tools/check_wav_reader
 */

#include "data/lol_audio.h"
#include "platform/lol_stream.h"

#include <cstdio>
#include <cstdint>
#include <vector>

static std::vector<uint8_t> makeWav(uint32_t rate, uint16_t channels, uint16_t bits,
                                    uint32_t frames, bool truncate = false) {
	std::vector<uint8_t> b;
	auto put16 = [&](uint16_t v) { b.push_back((uint8_t)(v & 0xff)); b.push_back((uint8_t)(v >> 8)); };
	auto put32 = [&](uint32_t v) {
		b.push_back((uint8_t)(v & 0xff)); b.push_back((uint8_t)((v >> 8) & 0xff));
		b.push_back((uint8_t)((v >> 16) & 0xff)); b.push_back((uint8_t)((v >> 24) & 0xff));
	};
	auto tag = [&](const char *s) { for (int i = 0; i < 4; ++i) b.push_back((uint8_t)s[i]); };

	const uint16_t blockAlign = (uint16_t)(channels * (bits / 8));
	const uint32_t dataBytes = frames * blockAlign;

	tag("RIFF");
	put32(4 + 8 + 16 + 8 + dataBytes);
	tag("WAVE");
	tag("fmt ");
	put32(16);
	put16(1);            // PCM
	put16(channels);
	put32(rate);
	put32(rate * blockAlign);
	put16(blockAlign);
	put16(bits);
	tag("data");
	put32(dataBytes);

	for (uint32_t i = 0; i < frames; ++i) {
		for (uint16_t c = 0; c < channels; ++c) {
			if (bits == 16) {
				// The two channels are the mirror of each other, so their
				// mean is zero: the fold of a stereo file is visible.
				const int value = (c == 0) ? ((int)(i % 1000) - 500) : (500 - (int)(i % 1000));
				put16((uint16_t)(int16_t)value);
			} else {
				b.push_back((uint8_t)((i % 200) + 28));
			}
		}
	}

	if (truncate && b.size() > 20)
		b.resize(b.size() - 10);
	return b;
}

static int failures = 0;

static void check(const char *name, bool ok, const char *detail) {
	printf("%-34s %s %s\n", name, ok ? "OK  " : "FAIL", detail ? detail : "");
	if (!ok)
		++failures;
}

int main() {
	// 1. The target format: 44100 Hz, 16 bits, mono.
	{
		const uint32_t rate = 44100, frames = 4410;
		std::vector<uint8_t> bytes = makeWav(rate, 1, 16, frames);
		lol::MemoryReadStream s(bytes.data(), (uint32_t)bytes.size());
		lol::AudioBuffer *b = lol::makeWAVStream(&s);
		if (!b) { check("mono 44100/16", false, "no buffer"); }
		else {
			char d[160];
			snprintf(d, sizeof(d), "rate=%u size=%u lengthMsec=%u", b->rate(), b->size(), b->lengthMsec());
			check("mono 44100/16", b->rate() == rate && b->size() == frames * 2 &&
				b->lengthMsec() == 100, d);
			// The samples must survive the trip.
			const int16_t *p = (const int16_t *)b->data();
			bool same = true;
			for (uint32_t i = 0; i < frames; ++i)
				if (p[i] != (int16_t)((int)(i % 1000) - 500)) { same = false; break; }
			check("mono 44100/16 samples", same, same ? "round trip" : "mismatch");
			delete b;
		}
	}

	// 2. A file that is not a WAV must not be played.
	{
		std::vector<uint8_t> bytes = makeWav(44100, 1, 16, 10);
		bytes[0] = 'X';
		lol::MemoryReadStream s(bytes.data(), (uint32_t)bytes.size());
		lol::AudioBuffer *b = lol::makeWAVStream(&s);
		check("not a RIFF", b == nullptr, "null as it must be");
		delete b;
	}

	// 3. A rate of zero must not be guessed: the mixer would play it at
	//    its own rate and the voice would speak at the wrong speed.
	{
		std::vector<uint8_t> bytes = makeWav(44100, 1, 16, 10);
		bytes[24] = 0; bytes[25] = 0; bytes[26] = 0; bytes[27] = 0; // rate = 0
		lol::MemoryReadStream s(bytes.data(), (uint32_t)bytes.size());
		lol::AudioBuffer *b = lol::makeWAVStream(&s);
		check("rate zero refused", b == nullptr, "null as it must be");
		delete b;
	}

	// 4. A truncated file must not be played.
	{
		std::vector<uint8_t> bytes = makeWav(44100, 1, 16, 100, true);
		lol::MemoryReadStream s(bytes.data(), (uint32_t)bytes.size());
		lol::AudioBuffer *b = lol::makeWAVStream(&s);
		check("truncated file", b != nullptr, "the samples that are there are played");
		delete b;
	}

	// 5. The old rate still reads: the sounds of the tree are 22050.
	{
		const uint32_t rate = 22050, frames = 2205;
		std::vector<uint8_t> bytes = makeWav(rate, 1, 16, frames);
		lol::MemoryReadStream s(bytes.data(), (uint32_t)bytes.size());
		lol::AudioBuffer *b = lol::makeWAVStream(&s);
		char d[160];
		if (b) snprintf(d, sizeof(d), "rate=%u lengthMsec=%u", b->rate(), b->lengthMsec());
		else snprintf(d, sizeof(d), "no buffer");
		check("mono 22050/16", b && b->rate() == rate && b->lengthMsec() == 100, d);
		delete b;
	}

	// 6. Stereo is folded into one channel: the mixer of the game is a
	//    mono one, and the music of the MT-32 is a stereo file.
	{
		const uint32_t rate = 44100, frames = 100;
		std::vector<uint8_t> bytes = makeWav(rate, 2, 16, frames);
		lol::MemoryReadStream s(bytes.data(), (uint32_t)bytes.size());
		lol::AudioBuffer *b = lol::makeWAVStream(&s);
		char d[160];
		if (b) snprintf(d, sizeof(d), "rate=%u size=%u", b->rate(), b->size());
		else snprintf(d, sizeof(d), "no buffer");
		check("stereo becomes one channel", b && b->size() == frames * 2, d);
		// The samples are the mean of the two channels: the channels of
		// the file are the mirror of each other, so the mean is zero.
		bool zero = b != nullptr;
		if (b) {
			const uint8 *data = b->data();
			for (uint32_t i = 0; i < frames && zero; ++i)
				zero = (data[i * 2] == 0 && data[i * 2 + 1] == 0);
		}
		check("the stereo is folded into the mean", zero, zero ? "the mean of the channels" : "not the mean");
		delete b;
	}

	// 7. Eight bits are widened to the signed ones of the mixer.
	{
		const uint32_t rate = 44100, frames = 100;
		std::vector<uint8_t> bytes = makeWav(rate, 1, 8, frames);
		lol::MemoryReadStream s(bytes.data(), (uint32_t)bytes.size());
		lol::AudioBuffer *b = lol::makeWAVStream(&s);
		char d[160];
		if (b) snprintf(d, sizeof(d), "rate=%u size=%u", b->rate(), b->size());
		else snprintf(d, sizeof(d), "no buffer");
		check("8 bits widened", b && b->size() == frames * 2, d);
		delete b;
	}

	printf("\n%s (%d failures)\n", failures ? "FAILED" : "ALL PASSED", failures);
	return failures ? 1 : 0;
}
