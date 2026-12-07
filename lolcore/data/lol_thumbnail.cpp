/*
 * lolcore — the thumbnail of a savegame.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_thumbnail.h"

#include <cstring>

namespace lol {

namespace {

/** The marker of a savegame that carries no picture. */
const uint8_t kNoThumbnail = 0;

/** The marker of a savegame that carries a picture. */
const uint8_t kHasThumbnail = 1;

} // end of anonymous namespace

void saveThumbnail(WriteStream &out) {
	out.writeByte(kNoThumbnail);
}

void saveThumbnail(WriteStream &out, const Surface &thumbnail) {
	if (thumbnail.empty()) {
		out.writeByte(kNoThumbnail);
		return;
	}

	out.writeByte(kHasThumbnail);
	out.writeUint16BE((uint16_t)thumbnail.width);
	out.writeUint16BE((uint16_t)thumbnail.height);
	out.write(thumbnail.pixels.data(), (uint32_t)thumbnail.pixels.size());
}

bool loadThumbnail(ReadStream &in, Surface *thumbnail, bool skipThumbnail) {
	const uint8_t marker = in.readByte();
	if (marker != kHasThumbnail)
		return false;

	const uint16_t width = in.readUint16BE();
	const uint16_t height = in.readUint16BE();
	const uint32_t size = (uint32_t)width * height;

	if (!skipThumbnail && thumbnail) {
		thumbnail->create(width, height);
		if (!thumbnail->pixels.empty())
			in.read(thumbnail->pixels.data(), size);
		else
			in.skip(size);
	} else {
		in.skip(size);
	}

	return true;
}

void createThumbnail(Surface *dst, const uint8_t *src, int w, int h, const uint8_t *pal) {
	if (!dst || !src || w <= 0 || h <= 0)
		return;

	// The palette is the palette of the screen the picture was taken
	// from. The picture keeps the indices of the screen, so the palette
	// itself is not stored with it.
	(void)pal;

	dst->create(w, h);
	if (dst->pixels.size() != (size_t)w * h)
		return;

	std::memcpy(dst->pixels.data(), src, (size_t)w * h);
}

} // namespace lol
