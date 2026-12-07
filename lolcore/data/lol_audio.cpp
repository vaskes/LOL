/*
 * lolcore — the audio.
 *
 * The game's sound files are Creative Voice Files. The game decodes them
 * itself, so the decoder belongs here, next to the mixer that plays the
 * result.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_audio.h"

#include "platform/lol_endian.h"
#include "platform/lol_stream.h"

#include <cstring>
#include <vector>

namespace lol {

namespace {

/**
 * A decoded sound: the samples and the rate they were recorded at.
 */
class DecodedBuffer : public AudioBuffer {
public:
	DecodedBuffer(std::vector<int16_t> samples, uint32_t rate)
		: _samples(std::move(samples)), _rate(rate) {}

	const uint8_t *data() const override { return (const uint8_t *)_samples.data(); }
	uint32_t size() const override { return (uint32_t)_samples.size() * 2; }
	uint32_t rate() const override { return _rate; }

	uint32_t lengthMsec() const override {
		if (_rate == 0)
			return 0;
		return (uint32_t)((uint64_t)_samples.size() * 1000 / _rate);
	}

	uint32_t read(void *out, uint32_t count) override {
		const uint32_t avail = (_pos < _samples.size()) ?
			(uint32_t)(_samples.size() - _pos) * 2 : 0;
		const uint32_t n = count < avail ? count : avail;
		if (n && out)
			memcpy(out, _samples.data() + _pos, n);
		_pos += n / 2;
		return n;
	}

	uint32_t seek(int64_t offset, int whence = 0) override {
		int64_t base = 0;
		switch (whence) {
		case 0: base = 0; break;       // SEEK_SET
		case 1: base = _pos; break;    // SEEK_CUR
		case 2: base = _samples.size(); break; // SEEK_END
		default: break;
		}
		int64_t target = base + offset;
		if (target < 0)
			target = 0;
		if (target > (int64_t)_samples.size())
			target = (int64_t)_samples.size();
		_pos = (uint32_t)target;
		return _pos;
	}

	uint32_t pos() const override { return _pos; }

private:
	std::vector<int16_t> _samples;
	uint32_t _rate = 22050;
	uint32_t _pos = 0;
};

/**
 * The Creative Voice File format.
 *
 * The file starts with a 26 byte header, then a series of blocks. A block
 * of type 1 carries 8-bit unsigned samples at the rate the block header
 * gives; a type 2 continues the samples of the previous block; a type 9
 * starts a new sample block with a new rate.
 *
 * The game ships this format: all 593 voice files of the tree are type 1
 * blocks of 8-bit samples.
 */
} // end of anonymous namespace

AudioBuffer *makeVOCStream(ReadStream *stream) {
	if (!stream)
		return nullptr;

	// The header: 20 bytes of description, then the offset of the first
	// block, the version and the checksum.
	uint8 header[26];
	if (stream->read(header, sizeof(header)) != sizeof(header))
		return nullptr;

	const uint16_t dataOffset = readUint16LE(header + 20);
	if (dataOffset < 26)
		return nullptr;

	stream->seek(dataOffset);

	std::vector<int16_t> samples;
	uint32_t rate = 22050;

	while (true) {
		uint8 blockHeader[6];
		if (stream->read(blockHeader, sizeof(blockHeader)) != sizeof(blockHeader))
			break;

		const uint8 type = blockHeader[0];
		const uint32_t size = (uint32_t)blockHeader[1] |
		                      ((uint32_t)blockHeader[2] << 8) |
		                      ((uint32_t)blockHeader[3] << 16);
		const uint8 sr = blockHeader[4];
		const uint8 pack = blockHeader[5];

		if (type == 0)
			break; // the terminator

		if (type == 1 || type == 2 || type == 9) {
			// A sample block. The fourth byte of the header is the time
			// constant of the block: the rate of the samples follows from
			// it. Two of the constants mean the two rates of the sound card
			// the game was recorded with, the rest are counted.
			if (sr != 0) {
				switch (sr) {
				case 0xa5:
				case 0xa6:
					rate = 11025;
					break;
				case 0xd2:
				case 0xd3:
					rate = 22050;
					break;
				default:
					rate = 1000000u / (256u - sr);
					break;
				}
			}

			if (pack == 0) {
				// 8-bit unsigned samples. The framework of the mixer wants
				// 16-bit signed ones, so the samples are widened here: the
				// middle of the range of the byte is the middle of the
				// signal.
				const uint32_t offset = (uint32_t)samples.size();
				samples.resize(offset + size);
				std::vector<uint8_t> block(size);
				if (size && stream->read(block.data(), size) != size)
					break;
				for (uint32_t i = 0; i < size; ++i)
					samples[offset + i] = (int16_t)(((int)block[i] - 128) << 8);
			} else {
				// A compressed block. The game does not ship one; skip it.
				stream->skip(size);
			}
			continue;
		}

		// Any other block carries no samples.
		stream->skip(size);
	}

	if (samples.empty())
		return nullptr;

	return new DecodedBuffer(std::move(samples), rate);
}

AudioBuffer *makeMP3Stream(ReadStream *stream) {
	// The game ships no MP3.
	(void)stream;
	return nullptr;
}

AudioBuffer *makeVorbisStream(ReadStream *stream) {
	// The game ships no Ogg Vorbis.
	(void)stream;
	return nullptr;
}

AudioBuffer *makeFLACStream(ReadStream *stream) {
	// The game ships no FLAC.
	(void)stream;
	return nullptr;
}


/**
 * The RIFF/WAVE format.
 *
 * The game does not ship this format: the sounds of the game are
 * converted into it before the game is run, so that the runtime does not
 * have to decode the sounds of 1994. The file is a RIFF container with a
 * "fmt " chunk that gives the format of the samples and a "data" chunk
 * that carries them.
 *
 * The rate is taken from the header of the file and not guessed: the
 * mixer plays every channel at its own rate, and a wrong rate is a
 * voice that speaks twice as fast or twice as slow.
 *
 * A file of two channels is folded into one, because the mixer of the
 * game is a mono one.  The music of the MT-32 (the renderer MUNT) is a
 * stereo one: the synthesizer is a mono one, but the reverb of it is
 * spread over the two channels.  The fold is their mean.
 */
AudioBuffer *makeWAVStream(ReadStream *stream) {
	if (!stream)
		return nullptr;

	uint8 header[12];
	if (stream->read(header, sizeof(header)) != sizeof(header))
		return nullptr;
	if (memcmp(header, "RIFF", 4) != 0 || memcmp(header + 8, "WAVE", 4) != 0)
		return nullptr;

	uint16_t format = 0;
	uint16_t channels = 0;
	uint16_t bits = 0;
	uint32_t rate = 0;
	bool haveFormat = false;
	std::vector<uint8> data;

	while (true) {
		uint8 chunk[8];
		if (stream->read(chunk, sizeof(chunk)) != sizeof(chunk))
			break;

		const uint32_t size = readUint32LE(chunk + 4);

		if (memcmp(chunk, "fmt ", 4) == 0) {
			if (size < 16)
				return nullptr;
			std::vector<uint8> fmt(size);
			if (stream->read(fmt.data(), size) != size)
				return nullptr;
			format = readUint16LE(fmt.data());
			channels = readUint16LE(fmt.data() + 2);
			rate = readUint32LE(fmt.data() + 4);
			bits = readUint16LE(fmt.data() + 14);
			// The extensible format keeps the real one in its sub format
			// GUID, whose first two bytes are the format again.
			if (format == 0xfffe && fmt.size() >= 40)
				format = readUint16LE(fmt.data() + 24);
			haveFormat = true;
		} else if (memcmp(chunk, "data", 4) == 0) {
			data.resize(size);
			const uint32_t got = size ? stream->read(data.data(), size) : 0;
			data.resize(got);
			break;
		} else {
			stream->skip(size);
		}

		// The chunks of a RIFF file are aligned on a word.
		if (size & 1)
			stream->skip(1);
	}

	if (!haveFormat || rate == 0 || channels == 0)
		return nullptr;
	if (format != 1)
		return nullptr;
	if (bits != 8 && bits != 16)
		return nullptr;

	const uint32_t frameBytes = (uint32_t)channels * (bits / 8);
	if (frameBytes == 0)
		return nullptr;

	const uint32_t frames = (uint32_t)(data.size() / frameBytes);
	std::vector<int16_t> samples(frames);
	for (uint32_t i = 0; i < frames; ++i) {
		const uint8 *p = data.data() + (size_t)i * frameBytes;
		if (bits == 16) {
			// A file of two channels is folded into one: the mixer of the
			// game is a mono one.  The two channels of the music of the
			// MT-32 are the same sound with the reverb of it spread over
			// them (the correlation of the channels is 0.92), so their mean
			// keeps the level of the sound, while taking one channel of
			// the two throws a part of it away.
			int32_t value = (int16_t)(uint16_t)readUint16LE(p);
			for (uint16_t c = 1; c < channels; ++c)
				value += (int16_t)(uint16_t)readUint16LE(p + c * 2);
			samples[i] = (int16_t)(value / channels);
		} else {
			int32_t value = (int)p[0] - 128;
			for (uint16_t c = 1; c < channels; ++c)
				value += (int)p[c] - 128;
			samples[i] = (int16_t)((value / channels) << 8);
		}
	}

	if (samples.empty())
		return nullptr;

	return new DecodedBuffer(std::move(samples), rate);
}

} // namespace lol
