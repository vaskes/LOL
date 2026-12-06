/*
 * port shim: standalone port file, not part of upstream ScummVM.
 *
 * Headless framebuffer: the LoL engine draws CLUT8 pages via
 * copyRectToScreen; this manager owns the 320x200 8bpp surface and the
 * raw VGA palette. updateScreen() advances the frame counter that drives
 * the headless auto-quit; dumpBmp() serializes the visible buffer.
 */

#ifndef PORT_SCREEN_H
#define PORT_SCREEN_H

#include "common/list.h"
#include "common/palettedefines.h"
#include "backends/graphics/graphics.h"
#include "graphics/surface.h"
#include "engines/kyra/graphics/screen.h"

class PortEventSource;

class PortScreen : public GraphicsManager {
public:
	explicit PortScreen(PortEventSource *events) : _events(events), _changeId(0) {
		_active.create(320, 200, Graphics::PixelFormat::createFormatCLUT8());
		_overlaySurface.create(320, 200, Graphics::PixelFormat::createFormatCLUT8());
		memset(_palette, 0, sizeof(_palette));
	}
	~PortScreen() override { _active.free(); _overlaySurface.free(); }

	// GraphicsManager API (headless semantics: drawing = memory blits)
	bool hasFeature(OSystem::Feature f) const override;
	void setFeatureState(OSystem::Feature f, bool enable) override { (void)f; (void)enable; }
	bool getFeatureState(OSystem::Feature f) const override { (void)f; return false; }

	Graphics::PixelFormat getScreenFormat() const override {
		return Graphics::PixelFormat::createFormatCLUT8();
	}
	Common::List<Graphics::PixelFormat> getSupportedFormats() const override;

	void initSize(uint width, uint height, const Graphics::PixelFormat *format = nullptr) override;
	int getScreenChangeID() const override { return _changeId; }
	void beginGFXTransaction() override {}
	OSystem::TransactionError endGFXTransaction() override { return OSystem::kTransactionSuccess; }

	int16 getHeight() const override { return _active.h; }
	int16 getWidth() const override { return _active.w; }

	void copyRectToScreen(const void *buf, int pitch, int x, int y, int w, int h) override;
	Graphics::Surface *lockScreen() override { return &_active; }
	void unlockScreen() override {}
	void fillScreen(uint32 col) override;
	void fillScreen(const Common::Rect &r, uint32 col) override;
	void updateScreen() override;

	void setShakePos(int shakeXOffset, int shakeYOffset) override { (void)shakeXOffset; (void)shakeYOffset; }
	void setFocusRectangle(const Common::Rect &rect) override { (void)rect; }
	void clearFocusRectangle() override {}

	void showOverlay(bool inGUI) override { (void)inGUI; _overlayVisible = true; }
	void hideOverlay() override { _overlayVisible = false; }
	bool isOverlayVisible() const override { return _overlayVisible; }
	Graphics::PixelFormat getOverlayFormat() const override {
		return Graphics::PixelFormat::createFormatCLUT8();
	}
	void clearOverlay() override;
	void grabOverlay(Graphics::Surface &surface) const override;
	void copyRectToOverlay(const void *buf, int pitch, int x, int y, int w, int h) override;
	int16 getOverlayHeight() const override { return _overlaySurface.h; }
	int16 getOverlayWidth() const override { return _overlaySurface.w; }

	bool showMouse(bool visible) override { (void)visible; return false; }
	void warpMouse(int x, int y) override { (void)x; (void)y; }
	void setMouseCursor(const void *buf, uint w, uint h, int hotspotX, int hotspotY,
		uint32 keycolor, const Graphics::PixelFormat *format, const byte *mask,
		frac_t scaleX, frac_t scaleY) override {
		(void)buf; (void)w; (void)h; (void)hotspotX; (void)hotspotY;
		(void)keycolor; (void)format; (void)mask; (void)scaleX; (void)scaleY;
	}
	void setCursorPalette(const byte *colors, uint start, uint num) override {
		(void)colors; (void)start; (void)num;
	}

	// Common::PaletteManager API
	void setPalette(const uint8 *colors, uint start, uint num) override;
	void grabPalette(uint8 *colors, uint start, uint num) const override;

	// port-specific
	/**
	 * The file the screenshot is written to. The screen dumps itself when
	 * the frame limit is reached: the engine fades the screen out on the way
	 * out, so a dump after the engine returned would only ever show black.
	 */
	void setScreenshotPath(const Common::Path &path) { _screenshotPath = path; }
	bool screenshotTaken() const { return _screenshotTaken; }
	void dumpBmp(const char *path);

private:
	Graphics::Surface _active;
	Graphics::Surface _overlaySurface;
	uint8 _palette[256 * 3]; // raw VGA (6-bit) RGB triples
	bool _overlayVisible = false;
	int _changeId;
	PortEventSource *_events;
	Common::Path _screenshotPath;
	bool _screenshotTaken = false;
};

#endif
