/*
 * lolcore — the MD5 digest.
 *
 * The container of the game carries a digest of its own bytes in its
 * last sixteen bytes, so the game can tell whether the container is the
 * one it expects.
 *
 * This is the MD5 of RFC 1321, written here so the project does not
 * carry a dependency for sixteen lines of use.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_md5.h"

#include "platform/lol_stream.h"

#include <cstring>

namespace lol {

namespace {

/** The per-round shift of the algorithm. */
const uint32_t kShifts[64] = {
	7, 12, 17, 22,  7, 12, 17, 22,  7, 12, 17, 22,  7, 12, 17, 22,
	5,  9, 14, 20,  5,  9, 14, 20,  5,  9, 14, 20,  5,  9, 14, 20,
	4, 11, 16, 23,  4, 11, 16, 23,  4, 11, 16, 23,  4, 11, 16, 23,
	6, 10, 15, 21,  6, 10, 15, 21,  6, 10, 15, 21,  6, 10, 15, 21
};

/** The sine-based constant of each round. */
const uint32_t kSines[64] = {
	0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee,
	0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501,
	0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be,
	0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821,
	0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa,
	0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8,
	0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed,
	0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a,
	0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c,
	0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70,
	0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05,
	0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665,
	0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039,
	0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1,
	0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1,
	0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391
};

inline uint32_t rotateLeft(uint32_t value, uint32_t count) {
	return (value << count) | (value >> (32 - count));
}

/** The state of the algorithm. */
struct State {
	uint32_t a = 0x67452301;
	uint32_t b = 0xefcdab89;
	uint32_t c = 0x98badcfe;
	uint32_t d = 0x10325476;
};

/** Run the 64 rounds of the algorithm over one block of 64 bytes. */
void processBlock(State &state, const uint8_t block[64]) {
	uint32_t words[16];
	for (uint32_t i = 0; i < 16; ++i) {
		words[i] = (uint32_t)block[i * 4 + 0] |
		           ((uint32_t)block[i * 4 + 1] << 8) |
		           ((uint32_t)block[i * 4 + 2] << 16) |
		           ((uint32_t)block[i * 4 + 3] << 24);
	}

	uint32_t a = state.a, b = state.b, c = state.c, d = state.d;

	for (uint32_t i = 0; i < 64; ++i) {
		uint32_t f = 0;
		uint32_t g = 0;

		if (i < 16) {
			f = (b & c) | (~b & d);
			g = i;
		} else if (i < 32) {
			f = (d & b) | (~d & c);
			g = (5 * i + 1) % 16;
		} else if (i < 48) {
			f = b ^ c ^ d;
			g = (3 * i + 5) % 16;
		} else {
			f = c ^ (b | ~d);
			g = (7 * i) % 16;
		}

		const uint32_t tmp = d;
		d = c;
		c = b;
		b = b + rotateLeft(a + f + kSines[i] + words[g], kShifts[i]);
		a = tmp;
	}

	state.a += a;
	state.b += b;
	state.c += c;
	state.d += d;
}

} // end of anonymous namespace

bool computeStreamMD5(ReadStream &stream, uint8_t digest[16], uint32_t length) {
	if (!digest)
		return false;

	const uint64_t streamSize = length;
	State state;

	stream.seek(0, SEEK_SET);

	// The message is read block by block.
	uint8_t block[64];
	uint64_t remaining = streamSize;

	while (remaining >= 64) {
		if (stream.read(block, 64) != 64)
			return false;
		remaining -= 64;
		processBlock(state, block);
	}

	// The last block holds the rest of the message, the marker and the
	// length of the message. When the rest is too long for one block,
	// the length goes into a second one.
	uint8_t last[128];
	memset(last, 0, sizeof(last));

	if (remaining > 0 && stream.read(last, (uint32_t)remaining) != (uint32_t)remaining)
		return false;

	last[remaining] = 0x80;

	const uint64_t messageBits = streamSize * 8;
	const uint32_t lengthBlock = (remaining < 56) ? 0 : 64;

	for (uint32_t i = 0; i < 8; ++i)
		last[lengthBlock + 56 + i] = (uint8_t)((messageBits >> (8 * i)) & 0xFF);

	processBlock(state, last);
	if (lengthBlock == 64)
		processBlock(state, last + 64);

	// The digest is the state, little endian.
	const uint32_t words[4] = { state.a, state.b, state.c, state.d };
	for (uint32_t i = 0; i < 4; ++i) {
		digest[i * 4 + 0] = (uint8_t)(words[i] & 0xFF);
		digest[i * 4 + 1] = (uint8_t)((words[i] >> 8) & 0xFF);
		digest[i * 4 + 2] = (uint8_t)((words[i] >> 16) & 0xFF);
		digest[i * 4 + 3] = (uint8_t)((words[i] >> 24) & 0xFF);
	}

	return true;
}

} // namespace lol
