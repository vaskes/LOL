/*
 * lolcore — the MD5 digest.
 *
 * The container of the game carries a digest of its own bytes in its
 * last sixteen bytes, so the game can tell whether the container is the
 * one it expects.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_MD5_H
#define LOLCORE_MD5_H

#include "platform/lol_stream.h"

namespace lol {

/**
 * The MD5 digest of the first bytes of a stream.
 *
 * The digest is computed over the given number of bytes, from the first
 * byte of the stream.
 *
 * @param stream  the bytes to digest
 * @param digest  receives the sixteen bytes of the digest
 * @param length  the number of bytes to digest
 * @return true when the digest was computed
 */
bool computeStreamMD5(ReadStream &stream, uint8_t digest[16], uint32_t length);

} // namespace lol

#endif // LOLCORE_MD5_H
