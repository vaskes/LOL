/*
 * port shim: standalone port file, not part of upstream ScummVM.
 */

#include "port/screen.h"
#include "port/system.h"

#include "common/rect.h"

bool PortScreen::hasFeature(OSystem::Feature f) const {
	// port shim (era form): headless framebuffer supports no runtime features.
	(void)f;
	return false;
}

Common::List<Graphics::PixelFormat> PortScreen::getSupportedFormats() const {
	Common::List<Graphics::PixelFormat> list;
	list.push_back(Graphics::PixelFormat::createFormatCLUT8());
	return list;
}

void PortScreen::initSize(uint width, uint height, const Graphics::PixelFormat *format) {
	(void)format;
	if (width <= 0 || height <= 0)
		return;
	if (width == _active.w && height == _active.h)
		return;
	_active.free();
	_active.create(width, height, Graphics::PixelFormat::createFormatCLUT8());
	++_changeId;
}

void PortScreen::copyRectToScreen(const void *buf, int pitch, int x, int y, int w, int h) {
	if (!buf || w <= 0 || h <= 0)
		return;
	const uint8 *src = static_cast<const uint8 *>(buf);
	for (int row = 0; row < h; ++row) {
		const int dy = y + row;
		if (dy < 0 || dy >= _active.h)
			continue;
		for (int col = 0; col < w; ++col) {
			const int dx = x + col;
			if (dx < 0 || dx >= _active.w)
				continue;
			((byte *)_active.getBasePtr(dx, dy))[0] = src[(size_t)row * pitch + col];
		}
	}
}

void PortScreen::fillScreen(uint32 col) {
	fillScreen(Common::Rect(_active.w, _active.h), col);
}

void PortScreen::fillScreen(const Common::Rect &r, uint32 col) {
	const uint8 c = (uint8)col;
	for (int y = r.top; y < r.bottom; ++y)
		for (int x = r.left; x < r.right; ++x)
			((byte *)_active.getBasePtr(x, y))[0] = c;
	++_changeId;
}

void PortScreen::updateScreen() {
	++_changeId;
	_events->framePresented();

	// The screenshot is the last frame that was presented. The engine fades
	// the screen out while it shuts down, so dumping it after the engine
	// returned would only ever show a black screen.
	if (!_screenshotPath.empty() && !_screenshotTaken && _events->frameLimitReached()) {
		_screenshotTaken = true;
		dumpBmp(_screenshotPath.toString().c_str());
	}
}

void PortScreen::clearOverlay() {
	memset((byte *)_overlaySurface.getPixels(), 0,
		(size_t)_overlaySurface.pitch * _overlaySurface.h);
}

void PortScreen::grabOverlay(Graphics::Surface &surface) const {
	surface.setPixels((byte *)_overlaySurface.getPixels());
	surface.w = _overlaySurface.w;
	surface.h = _overlaySurface.h;
	surface.pitch = _overlaySurface.pitch;
	surface.format = _overlaySurface.format;
}

void PortScreen::copyRectToOverlay(const void *buf, int pitch, int x, int y, int w, int h) {
	if (!buf)
		return;
	const uint8 *src = static_cast<const uint8 *>(buf);
	for (int row = 0; row < h; ++row) {
		const int dy = y + row;
		if (dy < 0 || dy >= _overlaySurface.h)
			continue;
		for (int col = 0; col < w; ++col) {
			const int dx = x + col;
			if (dx < 0 || dx >= _overlaySurface.w)
				continue;
			((byte *)_overlaySurface.getBasePtr(dx, dy))[0] = src[(size_t)row * pitch + col];
		}
	}
}

void PortScreen::setPalette(const uint8 *colors, uint start, uint num) {
	for (uint i = 0; i < num && (start + i) < 256; ++i) {
		_palette[(start + i) * 3 + 0] = colors[i * 3 + 0];
		_palette[(start + i) * 3 + 1] = colors[i * 3 + 1];
		_palette[(start + i) * 3 + 2] = colors[i * 3 + 2];
	}
}

void PortScreen::grabPalette(uint8 *colors, uint start, uint num) const {
	for (uint i = 0; i < num && (start + i) < 256; ++i) {
		colors[i * 3 + 0] = _palette[(start + i) * 3 + 0];
		colors[i * 3 + 1] = _palette[(start + i) * 3 + 1];
		colors[i * 3 + 2] = _palette[(start + i) * 3 + 2];
	}
}

void PortScreen::dumpBmp(const char *path) {
	const int w = _active.w;
	const int h = _active.h;

	const uint32 rowSize = (w * 3 + 3) & ~3u;
	const uint32 imageSize = rowSize * h;
	const uint32 fileSize = 14 + 40 + imageSize;

	uint8 hdr[54];
	memset(hdr, 0, sizeof(hdr));
	hdr[0] = 'B'; hdr[1] = 'M';
	hdr[2] = fileSize; hdr[3] = fileSize >> 8; hdr[4] = fileSize >> 16; hdr[5] = fileSize >> 24;
	hdr[10] = 54;
	hdr[14] = 40;
	hdr[18] = w; hdr[19] = w >> 8;
	hdr[22] = h; hdr[23] = h >> 8;
	hdr[26] = 1;
	hdr[28] = 24;
	hdr[34] = imageSize; hdr[35] = imageSize >> 8; hdr[36] = imageSize >> 16; hdr[37] = imageSize >> 24;
	hdr[38] = 0; hdr[39] = 1; hdr[40] = 0; hdr[41] = 1;

	FILE *f = fopen(path, "wb");
	if (!f)
		return;
	fwrite(hdr, 1, 54, f);

	Common::Array<uint8> row;
	row.resize(rowSize);
	for (int y = h - 1; y >= 0; --y) {
		const uint8 *src = (const uint8 *)_active.getPixels() + (size_t)y * _active.pitch;
		uint8 *dst = row.data();
		for (int x = 0; x < w; ++x) {
			const uint8 c = src[x];
			// The game hands the colours over in the 8 bit form the
			// screen of the stand uses (red, green, blue). They are
			// written out as they are: a second conversion would make
			// them four times too bright.
			*dst++ = _palette[c * 3 + 2]; // B
			*dst++ = _palette[c * 3 + 1]; // G
			*dst++ = _palette[c * 3 + 0]; // R
		}
		for (uint32 i = w * 3; i < rowSize; ++i)
			dst[i - (size_t)w * 3] = 0;
		fwrite(row.data(), 1, rowSize, f);
	}
	fclose(f);
}
