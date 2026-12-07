/*
 * lolcore — the reader of the PNGs of the pack.
 *
 * The graphics of the port are not decoded from the SHP and the WSA of the
 * original game any more: the runtime reads the PNGs of the pack, which are
 * true colour (colour type 6, RGBA8).  The pack carries no palette and no
 * plane of the indices, so the pixels of a figure are the colours of the
 * palette of the scene in which it is drawn.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_PNG_H
#define LOLCORE_PNG_H

#include "platform/lol_stream.h"
#include "platform/lol_types.h"

#include <vector>

namespace lol {

/**
 * A picture of the pack.
 *
 * The pixels are always RGBA, four bytes per pixel, row by row from the top
 * left.  A picture that was read from a PNG of colour type 2 (RGB) has an
 * alpha of 255 everywhere.
 */
struct PngImage {
	int width = 0;
	int height = 0;

	/** The colour type of the PNG that was read: 2 (RGB) or 6 (RGBA). */
	int sourceColourType = 0;

	/** The pixels: width * height * 4 bytes. */
	std::vector<uint8> pixels;
};

/**
 * Read a PNG of the pack.
 *
 * Only the pictures that the pack holds are read: 8 bit, colour type 6
 * (RGBA) or colour type 2 (RGB), not interlaced.  The pixels of a picture
 * with a filter are unfiltered here.
 *
 * @param stream  the bytes of the PNG
 * @param image   the picture that was read
 * @return true when the PNG was read
 */
bool decodePngRGBA(ReadStream &stream, PngImage &image);

/**
 * The same, for a picture that is already in memory.
 */
bool decodePngRGBA(const uint8 *data, uint32 size, PngImage &image);

} // namespace lol

#endif // LOLCORE_PNG_H
