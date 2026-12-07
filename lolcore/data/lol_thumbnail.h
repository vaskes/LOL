/*
 * lolcore — the thumbnail of a savegame.
 *
 * A savegame carries a small picture of the screen the game was on when
 * it was saved, so the save list can show what is in each slot.
 *
 * Ours is the same idea with a format of our own: a marker byte, the
 * size of the picture, and the picture itself. The picture keeps the
 * palette indices the screen used, so it stays a small byte per pixel.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_THUMBNAIL_H
#define LOLCORE_THUMBNAIL_H

#include "host/lol_host.h"
#include "platform/lol_stream.h"

namespace lol {

/**
 * Write the marker of a savegame that has no picture into the stream.
 */
void saveThumbnail(WriteStream &out);

/**
 * Write the picture of a savegame into the stream.
 *
 * The picture is the screen the game was on, at the size it has there.
 */
void saveThumbnail(WriteStream &out, const Surface &thumbnail);

/**
 * Read the picture of a savegame from the stream.
 *
 * The stream is left after the picture whether the picture was read or
 * only skipped, so the state that follows it can be read.
 *
 * @param thumbnail  receives the picture; may be null
 * @param skipThumbnail  read past the picture without keeping it
 *
 * @return true when a picture was there
 */
bool loadThumbnail(ReadStream &in, Surface *thumbnail, bool skipThumbnail);

/**
 * Make the picture of a screen.
 *
 * The screen holds one palette index per pixel and the palette it was
 * drawn with; the picture takes the pixels as they are.
 *
 * @param dst   receives the picture
 * @param src   the pixels of the screen
 * @param pal   the palette of the screen
 */
void createThumbnail(Surface *dst, const uint8_t *src, int w, int h, const uint8_t *pal);

} // namespace lol

#endif // LOLCORE_THUMBNAIL_H
