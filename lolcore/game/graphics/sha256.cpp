/*
 * graphics/sha256.cpp
 *
 * The SHA-256 digest (FIPS 180-4), so that the runtime can name the
 * palette of the screen the way the manifest of the pack names it.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "game/graphics/sha256.h"

#include <cstring>

namespace Kyra {

namespace {

const uint32 kRoundConstants[64] = {
	0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
	0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
	0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
	0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
	0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
	0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
	0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
	0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
	0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
	0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
	0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2
};

inline uint32 rotr(uint32 value, uint32 bits) {
	return (value >> bits) | (value << (32 - bits));
}

void transform(uint32 state[8], const uint8 block[64]) {
	uint32 w[64];
	for (int i = 0; i < 16; i++)
		w[i] = ((uint32)block[i * 4] << 24) | ((uint32)block[i * 4 + 1] << 16) |
		       ((uint32)block[i * 4 + 2] << 8) | (uint32)block[i * 4 + 3];
	for (int i = 16; i < 64; i++) {
		const uint32 s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
		const uint32 s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
		w[i] = w[i - 16] + s0 + w[i - 7] + s1;
	}

	uint32 a = state[0], b = state[1], c = state[2], d = state[3];
	uint32 e = state[4], f = state[5], g = state[6], h = state[7];

	for (int i = 0; i < 64; i++) {
		const uint32 s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
		const uint32 ch = (e & f) ^ ((~e) & g);
		const uint32 temp1 = h + s1 + ch + kRoundConstants[i] + w[i];
		const uint32 s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
		const uint32 maj = (a & b) ^ (a & c) ^ (b & c);
		const uint32 temp2 = s0 + maj;

		h = g; g = f; f = e; e = d + temp1;
		d = c; c = b; b = a; a = temp1 + temp2;
	}

	state[0] += a; state[1] += b; state[2] += c; state[3] += d;
	state[4] += e; state[5] += f; state[6] += g; state[7] += h;
}

} // namespace

std::string sha256Hex(const uint8 *data, uint32 size) {
	uint32 state[8] = {
		0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
		0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19
	};

	if (!data && size != 0)
		return std::string();

	uint32 at = 0;
	while (size - at >= 64) {
		transform(state, data + at);
		at += 64;
	}

	// the rest of the message, the marker and the length
	uint8 tail[128];
	uint32 rest = size - at;
	memcpy(tail, data + at, rest);
	tail[rest++] = 0x80;

	const uint32 tailSize = (rest <= 56) ? 64 : 128;
	memset(tail + rest, 0, tailSize - rest - 8);
	const uint64 bits = (uint64)size * 8;
	for (int i = 0; i < 8; i++)
		tail[tailSize - 1 - i] = (uint8)((bits >> (8 * i)) & 0xFF);

	transform(state, tail);
	if (tailSize == 128)
		transform(state, tail + 64);

	static const char *digits = "0123456789abcdef";
	std::string out;
	out.reserve(64);
	for (int i = 0; i < 8; i++)
		for (int b = 3; b >= 0; b--) {
			const uint8 byte = (uint8)((state[i] >> (8 * b)) & 0xFF);
			out += digits[byte >> 4];
			out += digits[byte & 0x0F];
		}
	return out;
}

} // namespace Kyra
