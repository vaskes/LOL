/*
 * lolcore — the Win32 window of the Windows host.
 *
 * The window is opened only when the host is asked for it (--interactive).
 * The frame of the game is copied into the window as it is presented,
 * nearest neighbour, without any smoothing, and the events of the window
 * become the events of the game. The port of the X11 window of the Linux
 * host (host/linux/lol_x11_linux.cpp): the window shows a 32bpp DIB built
 * from the surface, the key table maps the virtual keys to the KeyCode
 * values of the game, the mouse of the window is given the coordinates of
 * the cells of the game, and the pump runs from the pollEvent of the host.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "lol_win32_windows.h"
#include "lol_host_windows.h"

#define NOMINMAX
#include <windows.h>
#include <windowsx.h>

// The winsock of the Windows headers carries the BSD compatibility macros
// of inaddr.h; the window keeps no name of them, but the macros are taken
// away the way the host does it.
#undef s_host
#undef s_addr
#undef s_net
#undef s_imp
#undef s_impno
#undef s_len

#include <cstdio>
#include <cstring>
#include <vector>

namespace lol {

struct Win32Window::State {
	HWND window = nullptr;

	/** The host the events of the window are handed to (set by pump). */
	WindowsHost *host = nullptr;

	/** The picture of the window: 32bpp BGRA, one entry per pixel. */
	std::vector<uint32_t> pixels;

	/** The cursor of the game: the shape it handed over last. */
	HCURSOR cursor = nullptr;

	/** The picture of that cursor, kept: the scale of the cursor follows
	 *  the scale of the frame, and the frame changes its scale when the
	 *  window is resized — so the cursor has to be made again. */
	std::vector<uint8_t> cursorImage;
	uint8_t cursorPalette[256 * 3] = {};
	int cursorWidth = 0;
	int cursorHeight = 0;
	int cursorHotX = 0;
	int cursorHotY = 0;
	uint8_t cursorKey = 0;
	/** The scale the cursor was made for. */
	int cursorScale = 0;

	/** The size of the frame of the game. */
	int gameWidth = 0;
	int gameHeight = 0;

	/** The number of the pixels of the frame that one cell of the game
	 *  takes: 1 (the game of 1994) or 4 (the scale of the content of 4). */
	int cellScale = 1;

	/** The row of the frame that holds the row 0 of the field of the game. */
	int gameOriginY = 0;

	/** The column of the frame that holds the column 0 of the field of the
	 *  game (the frame of the cinematic, the wave W42.75). */
	int gameOriginX = 0;

	/** The size of the client area of the window, in pixels. */
	int windowWidth = 0;
	int windowHeight = 0;

	/** True when the window was closed by the window manager. */
	bool quit = false;
};

/** The class of the window of the game. */
static const wchar_t *kWindowClass = L"lolcore";

/**
 * The key of the game behind a key of Win32.
 *
 * The game binds its keys by the code of the character: the letters and
 * the digits keep their code whatever the shift does, and the characters
 * that only the shift can make ('+' and ':') have their own code. The
 * table is the one of the X11 window (mapXKey), key by key: the virtual
 * key codes stand where the keysyms stood.
 */
static KeyCode mapWinKey(WPARAM vk, bool shift) {
	switch (vk) {
	case VK_BACK: return kKeyBackspace;
	case VK_TAB: return kKeyTab;
	case VK_RETURN: return kKeyReturn;
	case VK_ESCAPE: return kKeyEscape;
	case VK_SPACE: return kKeySpace;
	case VK_OEM_PERIOD: return shift ? kKeyGreater : kKeyPeriod;
	case VK_OEM_COMMA: return shift ? kKeyLess : kKeyComma;
	case VK_OEM_2: return kKeySlash;
	case VK_OEM_MINUS: return kKeyMinus;
	// The game binds '+' and not '='.
	case VK_OEM_PLUS: return kKeyPlus;
	case VK_OEM_1: return shift ? kKeyColon : kKeySemicolon;
	// The digit and letter keys carry the code of their character: the
	// VK of '0' is 0x30 and the VK of 'A' is 0x41 (there is no VK_0).
	case '0': case '1': case '2': case '3': case '4':
	case '5': case '6': case '7': case '8': case '9':
		return (KeyCode)(kKey0 + (vk - '0'));
	case 'A': case 'B': case 'C': case 'D': case 'E':
	case 'F': case 'G': case 'H': case 'I': case 'J':
	case 'K': case 'L': case 'M': case 'N': case 'O':
	case 'P': case 'Q': case 'R': case 'S': case 'T':
	case 'U': case 'V': case 'W': case 'X': case 'Y':
	case 'Z':
		return (KeyCode)(kKeyA + (vk - 'A'));
	case VK_LEFT: return kKeyLeft;
	case VK_UP: return kKeyUp;
	case VK_RIGHT: return kKeyRight;
	case VK_DOWN: return kKeyDown;
	case VK_HOME: return kKeyHome;
	case VK_END: return kKeyEnd;
	case VK_PRIOR: return kKeyPageUp;
	case VK_NEXT: return kKeyPageDown;
	case VK_F1: case VK_F2: case VK_F3: case VK_F4: case VK_F5: case VK_F6:
	case VK_F7: case VK_F8: case VK_F9: case VK_F10: case VK_F11: case VK_F12:
		return (KeyCode)(kKeyF1 + (vk - VK_F1));
	case VK_NUMPAD0: case VK_NUMPAD1: case VK_NUMPAD2: case VK_NUMPAD3:
	case VK_NUMPAD4: case VK_NUMPAD5: case VK_NUMPAD6: case VK_NUMPAD7:
	case VK_NUMPAD8: case VK_NUMPAD9:
		return (KeyCode)(kKeyKp0 + (vk - VK_NUMPAD0));
	case VK_ADD: return kKeyKpPlus;
	case VK_SUBTRACT: return kKeyKpMinus;
	// The numeric pad in the navigation mode (Num Lock is off) sends the
	// codes of the cursor keys, and not the digits — the very codes of
	// the arrows above, the Win32 does not tell the two pads apart. The
	// game knows both forms (kKeyKp4, kKeyKp8, kKeyKp7 and kKeyKp9), so
	// the pad is translated here where it can be told apart: with the
	// Num Lock on the pad sends the VK_NUMPAD codes above, and with the
	// Num Lock off the arrows of the pad are the arrows of the game.
	case VK_DECIMAL: return kKeyPeriod;
	case VK_SEPARATOR: return kKeyComma;
	default:
		return kKeyNone;
	}
}

/** The modifiers that were held down with the key. */
static uint32_t mapWinModifiers() {
	uint32_t flags = 0;
	if (GetKeyState(VK_SHIFT) & 0x8000)
		flags |= kKeyShift;
	if (GetKeyState(VK_CONTROL) & 0x8000)
		flags |= kKeyCtrl;
	if (GetKeyState(VK_MENU) & 0x8000)
		flags |= kKeyAlt;
	if ((GetKeyState(VK_LWIN) & 0x8000) || (GetKeyState(VK_RWIN) & 0x8000))
		flags |= kKeyMeta;
	return flags;
}

/**
 * The place of a point of the window in the cells of the game.
 *
 * The mouse is given the coordinates of the cells of the game: the frame
 * of the game is as big as the scale of the content asks, and the cell is
 * a block of the frame (the rule of the X11 window, key for key).
 */
static void gamePoint(const Win32Window::State &st, int x, int y, int &gx, int &gy) {
	gx = (int)((int64_t)x * st.gameWidth / st.windowWidth) / st.cellScale;
	gy = (int)((int64_t)y * st.gameHeight / st.windowHeight) / st.cellScale;
	// The wide field (wave W42.55): the field of the game starts at the
	// row gameOriginY of the frame, and the cinematic centres the field
	// at the column gameOriginX (wave W42.75).
	gy -= st.gameOriginY;
	gx -= st.gameOriginX;
}

/** Show the picture of the window on a device context. */
static void blit(const Win32Window::State &st, HDC dc) {
	if (!st.window || !dc || st.pixels.empty())
		return;

	// The picture is a 32bpp DIB: the pixels are BGRA, the layout of a
	// DIB of 32 bits with BI_RGB (the byte order of the memory is
	// little endian: B, G, R, A).
	BITMAPINFOHEADER header;
	ZeroMemory(&header, sizeof(header));
	header.biSize = sizeof(header);
	header.biWidth = st.windowWidth;
	header.biHeight = -st.windowHeight; // top-down: the rows of the game
	header.biPlanes = 1;                // are the rows of the window
	header.biBitCount = 32;
	header.biCompression = BI_RGB;

	// Nearest neighbour: the frame is stretched into the client area
	// without any smoothing (the picture is already the scaled one).
	StretchDIBits(dc,
	              0, 0, st.windowWidth, st.windowHeight,
	              0, 0, st.windowWidth, st.windowHeight,
	              st.pixels.data(), (BITMAPINFO *)&header, DIB_RGB_COLORS, SRCCOPY);
}

/** The window procedure: the events of the window become the events of the game. */
static LRESULT CALLBACK win32WndProc(HWND hwnd, UINT msg, WPARAM wParam, LPARAM lParam) {
	Win32Window::State *st = (Win32Window::State *)GetWindowLongPtrW(hwnd, GWLP_USERDATA);
	if (!st)
		return DefWindowProcW(hwnd, msg, wParam, lParam);

	switch (msg) {
	case WM_ERASEBKGND:
		// The background is the picture: no erase, no flicker.
		return 1;

	case WM_PAINT: {
		// The window was uncovered: show the frame again.
		PAINTSTRUCT ps;
		HDC dc = BeginPaint(hwnd, &ps);
		blit(*st, dc);
		EndPaint(hwnd, &ps);
		return 0;
	}

	case WM_SETCURSOR: {
		// The cursor of the game is the cursor of the window.
		if (LOWORD(lParam) == HTCLIENT && st->cursor) {
			SetCursor((HCURSOR)st->cursor);
			return TRUE;
		}
		break;
	}

	case WM_SIZE: {
		// The window was resized: the frame is scaled into the new
		// client area, and the events of the window are scaled back
		// into the game (the rule of the ConfigureNotify of X11).
		const int w = LOWORD(lParam);
		const int h = HIWORD(lParam);
		if (w > 0 && h > 0 && (w != st->windowWidth || h != st->windowHeight)) {
			st->windowWidth = w;
			st->windowHeight = h;
			st->pixels.assign((size_t)w * h, 0);
			if (st->host)
				st->host->presentToWindow(true);
		}
		return 0;
	}

	case WM_KEYDOWN:
	case WM_KEYUP: {
		// The repeat flag of the lParam is not told apart: the X11
		// window does not tell the auto-repeat of a press apart either
		// (the server sends a KeyPress for every repeat).
		const bool shift = (GetKeyState(VK_SHIFT) & 0x8000) != 0;
		const KeyCode code = mapWinKey(wParam, shift);
		if (code == kKeyNone)
			break;
		Event evt;
		evt.type = (msg == WM_KEYDOWN) ? kEventKeyDown : kEventKeyUp;
		evt.kbd.keycode = code;
		evt.kbd.ascii = (code < 128) ? (uint16_t)code : 0;
		evt.kbd.flags = mapWinModifiers();
		if (!st->host)
			break;
		if (evt.type == kEventKeyDown)
			st->host->pushKeyEvent(evt);
		else
			st->host->pushEvent(evt);
		return 0;
	}

	case WM_MOUSEMOVE:
	case WM_LBUTTONDOWN:
	case WM_LBUTTONUP:
	case WM_RBUTTONDOWN:
	case WM_RBUTTONUP:
	case WM_MBUTTONDOWN:
	case WM_MBUTTONUP: {
		Event evt;
		switch (msg) {
		case WM_MOUSEMOVE: evt.type = kEventMouseMove; break;
		case WM_LBUTTONDOWN: evt.type = kEventMouseDown; break;
		case WM_LBUTTONUP: evt.type = kEventMouseUp; break;
		case WM_RBUTTONDOWN: evt.type = kEventRightMouseDown; break;
		case WM_RBUTTONUP: evt.type = kEventRightMouseUp; break;
		case WM_MBUTTONDOWN: evt.type = kEventMiddleMouseDown; break;
		case WM_MBUTTONUP: evt.type = kEventMiddleMouseUp; break;
		default: break;
		}
		const int px = (int)(short)LOWORD(lParam);
		const int py = (int)(short)HIWORD(lParam);
		gamePoint(*st, px, py, evt.mouse.x, evt.mouse.y);
		if (!st->host)
			break;
		st->host->warpMouse(evt.mouse.x, evt.mouse.y);
		st->host->pushEvent(evt);
		return 0;
	}

	case WM_MOUSEWHEEL: {
		// The wheel of the mouse: the X11 window has no wheel, the
		// game knows the events of the wheel (kEventWheelUp/Down).
		const int delta = GET_WHEEL_DELTA_WPARAM(wParam);
		if (delta == 0)
			break;
		Event evt;
		evt.type = (delta > 0) ? kEventWheelUp : kEventWheelDown;
		const int px = GET_X_LPARAM(lParam);
		const int py = GET_Y_LPARAM(lParam);
		gamePoint(*st, px, py, evt.mouse.x, evt.mouse.y);
		if (!st->host)
			break;
		st->host->pushEvent(evt);
		return 0;
	}

	case WM_CLOSE: {
		// The window manager asks the window to close: the game is
		// asked to stop (the WM_DELETE_WINDOW of X11).
		st->quit = true;
		if (st->host) {
			Event evt;
			evt.type = kEventQuit;
			st->host->pushEvent(evt);
			st->host->eventManager()->quitGame();
		}
		DestroyWindow(hwnd);
		return 0;
	}

	default:
		break;
	}
	return DefWindowProcW(hwnd, msg, wParam, lParam);
}

Win32Window::Win32Window() : _state(new State()) {
}

Win32Window::~Win32Window() {
	close();
	delete _state;
}

bool Win32Window::open(int width, int height, const std::string &title, std::string &error) {
	if (!width || !height) {
		error = "the window has no size";
		return false;
	}

	State *st = _state;
	HINSTANCE instance = GetModuleHandleW(nullptr);
	if (!instance) {
		error = "no instance of the program";
		return false;
	}

	WNDCLASSEXW wc;
	ZeroMemory(&wc, sizeof(wc));
	wc.cbSize = sizeof(wc);
	wc.style = CS_HREDRAW | CS_VREDRAW;
	wc.lpfnWndProc = win32WndProc;
	wc.hInstance = instance;
	// The arrow of the system: IDC_ARROW is a resource name, and the W
	// call takes it as a wide string (the cast is the documented form).
	wc.hCursor = LoadCursorW(nullptr, (LPCWSTR)IDC_ARROW);
	wc.lpszClassName = kWindowClass;
	// The class may already be registered (a second open in the same
	// process): the registration is not an error then.
	RegisterClassExW(&wc);

	// The client area of the window is the size of --window; the frame
	// of the window is added around it (the X11 window has no frame, the
	// Win32 one has the frame of the window manager).
	RECT rect = { 0, 0, (LONG)width, (LONG)height };
	AdjustWindowRectEx(&rect, WS_OVERLAPPEDWINDOW, FALSE, 0);
	const int ww = (int)(rect.right - rect.left);
	const int wh = (int)(rect.bottom - rect.top);

	// The size of the frame of the game is not known yet: the host
	// learns it from the first frame the game presents (the game is
	// 320x200, the window can be of any size).
	st->windowWidth = width;
	st->windowHeight = height;
	st->gameWidth = 0;
	st->gameHeight = 0;

	HWND hwnd = CreateWindowExW(0, kWindowClass, utf8ToWide(title).c_str(),
	                            WS_OVERLAPPEDWINDOW,
	                            CW_USEDEFAULT, CW_USEDEFAULT, ww, wh,
	                            nullptr, nullptr, instance, nullptr);
	if (!hwnd) {
		error = "the window of Windows was not created";
		return false;
	}
	SetWindowLongPtrW(hwnd, GWLP_USERDATA, (LONG_PTR)st);
	st->window = hwnd;
	st->pixels.assign((size_t)width * height, 0);

	ShowWindow(hwnd, SW_SHOW);
	// The keyboard goes to this window: without a window manager there
	// is nobody who would give it the focus, and the first click would
	// only give it.
	SetForegroundWindow(hwnd);
	UpdateWindow(hwnd);
	return true;
}

bool Win32Window::isOpen() const {
	return _state && _state->window;
}

int Win32Window::windowWidth() const {
	return _state ? _state->windowWidth : 0;
}

int Win32Window::windowHeight() const {
	return _state ? _state->windowHeight : 0;
}

int Win32Window::scale() const {
	if (!_state || !_state->gameWidth || !_state->gameHeight)
		return 1;
	const int x = _state->windowWidth / _state->gameWidth;
	const int y = _state->windowHeight / _state->gameHeight;
	return (x < y ? x : y) ? (x < y ? x : y) : 1;
}

void Win32Window::present(const Surface &screen, const Palette &palette) {
	State *st = _state;
	if (!st->window)
		return;

	// The frame of the game is the surface the game hands over; the window
	// can be of any size, and the frame is scaled into it.
	if (st->gameWidth != screen.width || st->gameHeight != screen.height) {
		st->gameWidth = screen.width;
		st->gameHeight = screen.height;
	}

	// The scale of the content: the mouse of the player is given the
	// coordinates of the cells of the game, and not the coordinates of the
	// pixels of the frame.
	st->cellScale = screen.cellScale > 0 ? screen.cellScale : 1;
	st->gameOriginY = screen.gameOriginY;
	st->gameOriginX = screen.gameOriginX;

	// The scale of the frame is known now, so the cursor can be made at the
	// size it has on the screen.
	applyCursor();

	const int gw = st->gameWidth;
	const int gh = st->gameHeight;
	const int ww = st->windowWidth;
	const int wh = st->windowHeight;
	if (gw <= 0 || gh <= 0 || ww <= 0 || wh <= 0)
		return;
	if (st->pixels.size() != (size_t)ww * wh)
		st->pixels.assign((size_t)ww * wh, 0);

	// The colours of the frame, resolved through the palette of the
	// game: the DIB of the window is 32bpp BGRA, and a pixel of it is
	// 0xAARRGGBB in the little endian order of the memory (B, G, R, A).
	uint32_t colours[256];
	for (int i = 0; i < 256; ++i) {
		const uint8_t r = palette.rgb[i * 3 + 0];
		const uint8_t g = palette.rgb[i * 3 + 1];
		const uint8_t b = palette.rgb[i * 3 + 2];
		colours[i] = 0xFF000000u | ((uint32_t)r << 16) | ((uint32_t)g << 8) | (uint32_t)b;
	}

	// Nearest neighbour: every pixel of the game takes its own rectangle
	// of the window, without any smoothing (the rule of the X11 window).
	for (int y = 0; y < gh; ++y) {
		const uint8_t *row = screen.row(y);
		const int y0 = (int)((int64_t)y * wh / gh);
		const int y1 = (int)((int64_t)(y + 1) * wh / gh);
		for (int x = 0; x < gw; ++x) {
			// A true colour frame carries its colours already: the
			// palette is not used for it.
			const uint32_t colour = screen.isTrueColour()
				? (0xFF000000u | ((uint32_t)row[x * 4 + 0] << 16) |
				   ((uint32_t)row[x * 4 + 1] << 8) | (uint32_t)row[x * 4 + 2])
				: colours[row[x]];
			const int x0 = (int)((int64_t)x * ww / gw);
			const int x1 = (int)((int64_t)(x + 1) * ww / gw);
			for (int sy = y0; sy < y1; ++sy) {
				uint32_t *dst = &st->pixels[(size_t)sy * ww];
				for (int sx = x0; sx < x1; ++sx)
					dst[sx] = colour;
			}
		}
	}

	// The trace of the palette: the colours the window shows.
	{
		static int traced = 0;
		if (traced < 4) {
			traced++;
			fprintf(stderr, "PAL: the window shows %08X %08X %08X %08X %08X %08X\n",
			        colours[0], colours[1], colours[2], colours[3], colours[4], colours[5]);
		}
	}

	// The picture is shown at once, the way the X11 window puts its
	// image into the window; WM_PAINT shows it again when the window
	// was uncovered.
	HDC dc = GetDC(st->window);
	blit(*st, dc);
	ReleaseDC(st->window, dc);
}

void Win32Window::setCursor(const uint8_t *image, int width, int height, int hotX, int hotY,
                            uint8_t keyColor, const Palette &palette) {
	State *st = _state;
	if (!st->window || !image || width <= 0 || height <= 0)
		return;

	// The picture of the cursor is kept: the cursor follows the scale of
	// the frame, and the frame changes its scale when the window is
	// resized — so the cursor has to be made again.
	st->cursorImage.assign(image, image + (size_t)width * height);
	memcpy(st->cursorPalette, palette.rgb, sizeof(st->cursorPalette));
	st->cursorWidth = width;
	st->cursorHeight = height;
	st->cursorHotX = hotX;
	st->cursorHotY = hotY;
	st->cursorKey = keyColor;
	st->cursorScale = 0;

	applyCursor();
}

void Win32Window::applyCursor() {
	State *st = _state;
	if (!st->window || st->cursorImage.empty())
		return;

	// The cursor of the game is a shape of the cells of the game: the
	// scale of the frame of the window is multiplied by the scale of the
	// content, so that the cursor is as big as the cells of the game are
	// (the rule of the X11 window).
	const int scale = this->scale() * st->cellScale;
	if (scale <= 0 || (scale == st->cursorScale && st->cursor))
		return;

	const int w = st->cursorWidth * scale;
	const int h = st->cursorHeight * scale;
	if (w <= 0 || h <= 0)
		return;

	HDC dc = GetDC(st->window);

	// The cursor of a colour icon is made of two pictures: the colour of
	// the shape (a DIB of 32bpp, BGRA) and its mask (a DIB of 1bpp, the
	// bit 1 means transparent). The colour of the game is kept — unlike
	// X11 on this display, the Win32 shows the colours of the cursor.
	BITMAPINFOHEADER colorHeader;
	ZeroMemory(&colorHeader, sizeof(colorHeader));
	colorHeader.biSize = sizeof(colorHeader);
	colorHeader.biWidth = w;
	colorHeader.biHeight = -h; // top-down
	colorHeader.biPlanes = 1;
	colorHeader.biBitCount = 32;
	colorHeader.biCompression = BI_RGB;
	void *colorBits = nullptr;
	HBITMAP colorBmp = CreateDIBSection(dc, (BITMAPINFO *)&colorHeader, DIB_RGB_COLORS,
	                                    &colorBits, nullptr, 0);

	const int maskStride = ((w + 31) / 32) * 4;
	BITMAPINFOHEADER maskHeader;
	ZeroMemory(&maskHeader, sizeof(maskHeader));
	maskHeader.biSize = sizeof(maskHeader);
	maskHeader.biWidth = w;
	maskHeader.biHeight = -h; // top-down
	maskHeader.biPlanes = 1;
	maskHeader.biBitCount = 1;
	maskHeader.biCompression = BI_RGB;
	maskHeader.biSizeImage = (DWORD)maskStride * h;
	void *maskBits = nullptr;
	HBITMAP maskBmp = CreateDIBSection(dc, (BITMAPINFO *)&maskHeader, DIB_RGB_COLORS,
	                                   &maskBits, nullptr, 0);
	ReleaseDC(st->window, dc);

	if (!colorBmp || !maskBits || !maskBmp) {
		if (colorBmp)
			DeleteObject(colorBmp);
		if (maskBmp)
			DeleteObject(maskBmp);
		return;
	}

	uint32_t *dst = (uint32_t *)colorBits;
	unsigned char *mask = (unsigned char *)maskBits;
	// The mask of a colour icon: the bit 1 is the transparent pixel.
	ZeroMemory(mask, (size_t)maskStride * h);

	for (int y = 0; y < h; ++y) {
		unsigned char *mrow = mask + (size_t)y * maskStride;
		const uint8_t *src = st->cursorImage.data() + (size_t)(y / scale) * st->cursorWidth;
		uint32_t *drow = dst + (size_t)y * w;
		for (int x = 0; x < w; ++x) {
			const uint8_t c = src[x / scale];
			if (c == st->cursorKey) {
				// The transparent colour of the game: the pixel
				// shows what is under the cursor.
				drow[x] = 0;
				mrow[x / 8] |= (unsigned char)(1 << (x % 8));
			} else {
				const uint32_t colour = 0xFF000000u |
					((uint32_t)st->cursorPalette[c * 3 + 0] << 16) |
					((uint32_t)st->cursorPalette[c * 3 + 1] << 8) |
					(uint32_t)st->cursorPalette[c * 3 + 2];
				drow[x] = colour;
			}
		}
	}

	ICONINFO iconInfo;
	ZeroMemory(&iconInfo, sizeof(iconInfo));
	iconInfo.fIcon = TRUE;
	// The hot spot is in the pixels of the game; on the screen it is as big
	// as the frame, so it grows with the scale.
	iconInfo.xHotspot = st->cursorHotX * scale;
	iconInfo.yHotspot = st->cursorHotY * scale;
	iconInfo.hbmColor = colorBmp;
	iconInfo.hbmMask = maskBmp;
	HCURSOR cursor = CreateIconIndirect(&iconInfo);

	// The icon keeps its own copy of the pictures: the DIBs are not
	// needed any more.
	DeleteObject(colorBmp);
	DeleteObject(maskBmp);

	if (!cursor)
		return;

	if (st->cursor)
		DestroyIcon((HICON)st->cursor);
	st->cursor = cursor;
	st->cursorScale = scale;
}

void Win32Window::pump(WindowsHost &host) {
	State *st = _state;
	if (!st->window)
		return;

	// The host the events are handed to: the window procedure needs it
	// (the pump is the only place the host is known here).
	st->host = &host;

	MSG msg;
	while (PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE)) {
		if (host.traceInputEnabled())
			fprintf(stderr, "win32: t=%ums event=0x%04X\n",
			        WindowsHost::monotonicMillis(), (unsigned)msg.message);
		TranslateMessage(&msg);
		DispatchMessageW(&msg);
	}
}

void Win32Window::close() {
	State *st = _state;
	if (!st)
		return;
	if (st->cursor) {
		DestroyIcon((HICON)st->cursor);
		st->cursor = nullptr;
	}
	if (st->window) {
		// The host is not needed for the close: the window procedure
		// must not push events into a host that is going away.
		st->host = nullptr;
		HWND window = st->window;
		st->window = nullptr;
		DestroyWindow(window);
	}
}

} // namespace lol