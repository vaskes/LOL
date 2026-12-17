/*
 * lolcore — the Win32 window of the Windows host.
 *
 * The window is the place where the frame of the game is shown and
 * where the mouse and the keyboard come from. It knows nothing of the
 * game: it shows a surface and it hands the events of the window to the
 * host, which fills the queue of the game. It is the port of the X11
 * window of the Linux host (host/linux/lol_x11_linux.cpp): the same
 * rule of the picture, the same key table, the same mouse coordinates.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_HOST_WINDOWS_WIN32_H
#define LOLCORE_HOST_WINDOWS_WIN32_H

#include "host/lol_host.h"

#include <string>

namespace lol {

class WindowsHost;

/**
 * The window of the game on Win32.
 *
 * The window is opened only when the host is asked for it (--interactive).
 * Without it the host stays headless and the frame of the game is only
 * written to a file, byte for byte the same as before.
 */
class Win32Window {
public:
	/** The state of the window: the Win32 handles, hidden from the game. */
	struct State;

	Win32Window();
	~Win32Window();

	/** Open the window. False when the window cannot be created. */
	bool open(int width, int height, const std::string &title, std::string &error);

	/** True when the window is open. */
	bool isOpen() const;

	/** The size of the client area of the window, in pixels. */
	int windowWidth() const;
	int windowHeight() const;

	/** The scale of the frame of the game in the window: 1 = as is. */
	int scale() const;

	/** Show a frame: the pixels of the game, resolved through the palette. */
	void present(const Surface &screen, const Palette &palette);

	/**
	 * The cursor of the game: an image in the palette of the game, with
	 * one transparent colour.
	 */
	void setCursor(const uint8_t *image, int width, int height, int hotX, int hotY,
	               uint8_t keyColor, const Palette &palette);

	/** Read the events of the window and hand them to the host. */
	void pump(WindowsHost &host);

	/** Close the window. */
	void close();

private:
	/** Make the cursor of the game at the scale of the frame. */
	void applyCursor();

	State *_state;
};

} // namespace lol

#endif // LOLCORE_HOST_WINDOWS_WIN32_H