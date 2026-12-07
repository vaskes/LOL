/*
 * graphics/sha256.h
 *
 * The digest of the palette of a scene.
 *
 * The pack of the PNGs is keyed by the palette of the scene in which a
 * member is drawn, and the manifest of the pack names every key with the
 * digest of the 768 byte palette of the scene (the form the host gets).
 * The runtime has the palette of the screen, so it computes the digest of
 * it and finds the key of the scene in the pack.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef KYRA_SHA256_H
#define KYRA_SHA256_H

#include "platform/lol_types.h"

#include <string>

namespace Kyra {

/**
 * The SHA-256 digest of a buffer, as the hex string the manifest uses.
 *
 * @param data  the bytes
 * @param size  the number of the bytes
 * @return the 64 characters of the digest, or an empty string on error
 */
std::string sha256Hex(const uint8 *data, uint32 size);

} // namespace Kyra

#endif // KYRA_SHA256_H
