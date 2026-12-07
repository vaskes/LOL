/*
 * lolcore — our own endian helpers.
 *
 * The game reads its binary assets with explicit byte orders. The framework
 * offered a set of macros over a byte buffer; these are the same idea over
 * a plain pointer, written for this project.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_ENDIAN_H
#define LOLCORE_ENDIAN_H

#include <cstdint>

namespace lol {

/** Read a 16-bit little endian value. */
inline uint16_t readUint16LE(const uint8_t *p) {
	return (uint16_t)(p[0] | (p[1] << 8));
}

/** Read a 16-bit big endian value. */
inline uint16_t readUint16BE(const uint8_t *p) {
	return (uint16_t)((p[0] << 8) | p[1]);
}

/** Read a 32-bit little endian value. */
inline uint32_t readUint32LE(const uint8_t *p) {
	return (uint32_t)p[0] | ((uint32_t)p[1] << 8) |
	       ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}

/** Read a 32-bit big endian value. */
inline uint32_t readUint32BE(const uint8_t *p) {
	return ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) |
	       ((uint32_t)p[2] << 8) | (uint32_t)p[3];
}

/** Write a 16-bit little endian value. */
inline void writeUint16LE(uint8_t *p, uint16_t v) {
	p[0] = (uint8_t)v;
	p[1] = (uint8_t)(v >> 8);
}

/** Write a 16-bit big endian value. */
inline void writeUint16BE(uint8_t *p, uint16_t v) {
	p[0] = (uint8_t)(v >> 8);
	p[1] = (uint8_t)v;
}

/** Write a 32-bit little endian value. */
inline void writeUint32LE(uint8_t *p, uint32_t v) {
	p[0] = (uint8_t)v;
	p[1] = (uint8_t)(v >> 8);
	p[2] = (uint8_t)(v >> 16);
	p[3] = (uint8_t)(v >> 24);
}

/** Write a 32-bit big endian value. */
inline void writeUint32BE(uint8_t *p, uint32_t v) {
	p[0] = (uint8_t)(v >> 24);
	p[1] = (uint8_t)(v >> 16);
	p[2] = (uint8_t)(v >> 8);
	p[3] = (uint8_t)v;
}

/**
 * Read a 16-bit little endian value from a byte pointer.
 *
 * The game reads its binary assets with these.
 */
#define READ_LE_UINT16(a) (lol::readUint16LE(reinterpret_cast<const uint8_t *>(a)))

/** Read a 16-bit big endian value from a byte pointer. */
#define READ_BE_UINT16(a) (lol::readUint16BE(reinterpret_cast<const uint8_t *>(a)))

/** Read a 32-bit little endian value from a byte pointer. */
#define READ_LE_UINT32(a) (lol::readUint32LE(reinterpret_cast<const uint8_t *>(a)))

/** Read a 32-bit big endian value from a byte pointer. */
#define READ_BE_UINT32(a) (lol::readUint32BE(reinterpret_cast<const uint8_t *>(a)))

/** Write a 16-bit little endian value into a byte pointer. */
#define WRITE_LE_UINT16(a, v) (lol::writeUint16LE(reinterpret_cast<uint8_t *>(a), (v)))

/** Write a 16-bit big endian value into a byte pointer. */
#define WRITE_BE_UINT16(a, v) (lol::writeUint16BE(reinterpret_cast<uint8_t *>(a), (v)))

/** Write a 32-bit little endian value into a byte pointer. */
#define WRITE_LE_UINT32(a, v) (lol::writeUint32LE(reinterpret_cast<uint8_t *>(a), (v)))

/** Write a 32-bit big endian value into a byte pointer. */
#define WRITE_BE_UINT32(a, v) (lol::writeUint32BE(reinterpret_cast<uint8_t *>(a), (v)))

} // namespace lol

#endif // LOLCORE_ENDIAN_H
