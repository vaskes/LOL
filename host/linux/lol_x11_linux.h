/*
 * lolcore — the X11 window of the Linux host.
 *
 * The window is the place where the frame of the game is shown and
 * where the mouse and the keyboard come from. It knows nothing of the
 * game: it shows a surface and it hands the events of the window to the
 * host, which fills the queue of the game.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_HOST_LINUX_X11_H
#define LOLCORE_HOST_LINUX_X11_H

#include "host/lol_host.h"

#include <string>

namespace lol {

class LinuxHost;

/**
 * The window of the game on X11.
 *
 * The window is opened only when the host is asked for it (--interactive).
 * Without it the host stays headless and the frame of the game is only
 * written to a file, byte for byte the same as before.
 */
class X11Window {
public:
	/** The state of the window: the X11 handles, hidden from the game. */
	struct State;

	X11Window();
	~X11Window();

	/** Open the window. False when there is no X11 to talk to. */
	bool open(int width, int height, const std::string &title, std::string &error);

	/** True when the window is open. */
	bool isOpen() const;

	/** The size of the window on the screen. */
	int windowWidth() const;
	int windowHeight() const;

	/** The position of the window on the root window. */
	int windowX() const;
	int windowY() const;

	/** The scale of the frame of the game in the window: 1 = as is. */
	int scale() const;

	/** Show a frame: the pixels of the game, resolved through the palette.
	 *
	 *  Only the rows that changed since the last present are sent; the
	 *  frame that did not change sends nothing at all. The force flag
	 *  (the Expose, the resize) sends the whole window whatever changed.
	 */
	void present(const Surface &screen, const Palette &palette, bool force = false);

	/**
	 * The cursor of the game: an image in the palette of the game, with
	 * one transparent colour.
	 */
	void setCursor(const uint8_t *image, int width, int height, int hotX, int hotY,
	               uint8_t keyColor, const Palette &palette);

private:
	/** Make the cursor of the game at the scale of the frame. */
	void applyCursor();

	/**
	 * The buffer of the pixels of the window (the card C021).
	 *
	 * It is the shared memory of MIT-SHM when the server allows the
	 * extension and the library is there, and the vector of the state
	 * otherwise. The image of the X server is made for it. False when
	 * neither can be made.
	 */
	bool allocFrame(int width, int height);
	/** Let the buffer of the pixels of the window go. */
	void freeFrame();

public:
	/** Read the events of the window and hand them to the host. */
	void pump(LinuxHost &host);

	/** Close the window. */
	void close();

private:
	State *_state;
};

} // namespace lol

#endif // LOLCORE_HOST_LINUX_X11_H
