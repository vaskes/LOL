/*
 * lolcore — the surface of the screen of the host.
 *
 * The surface holds the pixels of the screen in the format of the screen:
 * one byte, a palette index (the layout of the game of 1994), or four
 * bytes, the colours and the alpha of the true colour layout (the layout
 * of the pack of the PNGs).
 *
 * The file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "host/lol_host.h"

#include <cstring>

namespace lol {

Surface::Surface(int w, int h) {
	create(w, h);
}

void Surface::create(int w, int h, const PixelFormat &format) {
	width = w;
	height = h;
	this->format = format;
	bytesPerPixel = format.bytesPerPixel > 0 ? format.bytesPerPixel : 1;
	pitch = w * bytesPerPixel;
	pixels.assign((size_t)pitch * h, 0);
}

void Surface::release() {
	width = 0;
	height = 0;
	pitch = 0;
	bytesPerPixel = 1;
	format = PixelFormat::createFormatCLUT8();
	pixels.clear();
}

uint8_t *Surface::getBasePtr(int x, int y) {
	if (x < 0 || y < 0 || x >= width || y >= height)
		return nullptr;
	return &pixels[(size_t)y * pitch + (size_t)x * bytesPerPixel];
}

const uint8_t *Surface::getBasePtr(int x, int y) const {
	if (x < 0 || y < 0 || x >= width || y >= height)
		return nullptr;
	return &pixels[(size_t)y * pitch + (size_t)x * bytesPerPixel];
}

void Surface::copyRect(const Surface &src, int x, int y, int w, int h) {
	for (int row = 0; row < h; ++row) {
		const uint8_t *s = src.getBasePtr(0, row);
		uint8_t *d = getBasePtr(x, y + row);
		if (!s || !d)
			continue;
		const int n = (w < src.width) ? w : src.width;
		memcpy(d, s, (size_t)n * src.bytesPerPixel);
	}
}

void Surface::fillRect(int x, int y, int w, int h, uint8_t color) {
	for (int row = 0; row < h; ++row) {
		uint8_t *d = getBasePtr(x, y + row);
		if (!d)
			continue;
		const int n = (x + w <= width) ? w : (width - x);
		if (n > 0)
			memset(d, color, (size_t)n * bytesPerPixel);
	}
}

void Surface::fillRectRGBA(int x, int y, int w, int h, uint8_t r, uint8_t g, uint8_t b, uint8_t a) {
	if (bytesPerPixel < 4)
		return;
	for (int row = 0; row < h; ++row) {
		uint8_t *d = getBasePtr(x, y + row);
		if (!d)
			continue;
		const int n = (x + w <= width) ? w : (width - x);
		for (int i = 0; i < n; i++) {
			d[i * 4 + 0] = r;
			d[i * 4 + 1] = g;
			d[i * 4 + 2] = b;
			d[i * 4 + 3] = a;
		}
	}
}

void copyPixelsToSurface(Surface &dst, const void *src, int srcPitch, int x, int y, int w, int h) {
	if (!src || w <= 0 || h <= 0)
		return;
	const uint8_t *s = static_cast<const uint8_t *>(src);
	const int bpp = dst.bytesPerPixel;
	for (int row = 0; row < h; ++row) {
		uint8_t *d = dst.getBasePtr(x, y + row);
		if (!d)
			continue;
		const int n = (x + w <= dst.width) ? w : (dst.width - x);
		if (n > 0)
			memcpy(d, s + (size_t)row * srcPitch, (size_t)n * bpp);
	}
}

} // namespace lol
