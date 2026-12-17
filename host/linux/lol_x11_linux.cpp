/*
 * lolcore — the X11 window of the Linux host.
 *
 * The window is opened only when the host is asked for it (--interactive).
 * The frame of the game is copied into the window as it is presented,
 * nearest neighbour, without any smoothing, and the events of the window
 * become the events of the game.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "lol_x11_linux.h"
#include "lol_host_linux.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <vector>

#if LOLCORE_HAVE_X11
#include <dlfcn.h>
#include <sys/ipc.h>
#include <sys/shm.h>
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <X11/keysym.h>
#endif

namespace lol {

#if LOLCORE_HAVE_X11

/**
 * The measure of the window (the card C021).
 *
 * LOL_X11_STATS=1 prints one line per present: the number of the
 * present, the milliseconds since the first one, the bytes the present
 * sent to the server, the rows it sent and the microseconds it took.
 * At the exit the summary prints: the totals and the longest present.
 * The measure is of the window only: the game does not run differently
 * with it on or off.
 */
namespace {

struct X11PresentStats {
	bool enabled = false;
	uint64_t presents = 0;
	uint64_t bytes = 0;
	uint64_t maxUs = 0;
	uint64_t sumUs = 0;
	uint64_t firstMs = 0;
	uint64_t lastMs = 0;
	bool haveFirst = false;
};

uint64_t x11MonoUs() {
	timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (uint64_t)ts.tv_sec * 1000000ull + (uint64_t)ts.tv_nsec / 1000ull;
}

X11PresentStats &x11Stats() {
	static X11PresentStats s;
	return s;
}

void x11StatsSummary() {
	X11PresentStats &s = x11Stats();
	const uint64_t spanMs = s.lastMs - s.firstMs;
	fprintf(stderr, "X11STATS-SUMMARY: presents=%llu bytes=%llu avgUs=%.1f maxUs=%llu spanMs=%llu presentsPerSec=%.1f\n",
	        (unsigned long long)s.presents, (unsigned long long)s.bytes,
	        s.presents ? (double)s.sumUs / (double)s.presents : 0.0,
	        (unsigned long long)s.maxUs, (unsigned long long)spanMs,
	        spanMs ? (double)s.presents * 1000.0 / (double)spanMs : 0.0);
}

void x11StatsInit() {
	x11Stats().enabled = getenv("LOL_X11_STATS") != nullptr;
	if (x11Stats().enabled)
		atexit(x11StatsSummary);
}

/**
 * The MIT-SHM of the X server, loaded at run time (the card C021).
 *
 * The library of the extension (libXext) is not a build dependency of
 * the host: the window is loaded from it when the server allows the
 * extension, and the XPutImage path stays when it does not. The layout
 * of the XShmSegmentInfo below was verified against the header of
 * X.Org libXext 1.3.4 on the kit of 17.12.2026: sizeof 32, the offsets
 * of the fields 0, 8, 16, 24 on x86_64 — the layout is the one of the
 * X11R4 and it does not change.
 */
struct LolShmSegmentInfo {
	unsigned long shmseg;
	int shmid;
	char *shmaddr;
	int readOnly;
};

struct LolShmApi {
	bool loaded = false;
	void *handle = nullptr;
	Bool (*queryVersion)(Display *, int *, int *, Bool *) = nullptr;
	Bool (*attach)(Display *, LolShmSegmentInfo *) = nullptr;
	Bool (*detach)(Display *, LolShmSegmentInfo *) = nullptr;
	XImage *(*createImage)(Display *, Visual *, unsigned int, int, char *,
	                       LolShmSegmentInfo *, unsigned int, unsigned int) = nullptr;
	Bool (*putImage)(Display *, Drawable, GC, XImage *, int, int, int, int,
	                 unsigned int, unsigned int, Bool) = nullptr;
};

LolShmApi &shmApi() {
	static LolShmApi api;
	return api;
}

/** Load the symbols of the MIT-SHM from libXext. False when they are
 *  not there: the window then stays on the XPutImage path. */
bool shmApiLoad() {
	LolShmApi &api = shmApi();
	if (api.loaded)
		return true;
	api.handle = dlopen("libXext.so.6", RTLD_LAZY | RTLD_LOCAL);
	if (!api.handle)
		return false;
	api.queryVersion = (Bool (*)(Display *, int *, int *, Bool *))dlsym(api.handle, "XShmQueryVersion");
	api.attach = (Bool (*)(Display *, LolShmSegmentInfo *))dlsym(api.handle, "XShmAttach");
	api.detach = (Bool (*)(Display *, LolShmSegmentInfo *))dlsym(api.handle, "XShmDetach");
	api.createImage = (XImage *(*)(Display *, Visual *, unsigned int, int, char *,
	                               LolShmSegmentInfo *, unsigned int, unsigned int))dlsym(api.handle, "XShmCreateImage");
	api.putImage = (Bool (*)(Display *, Drawable, GC, XImage *, int, int, int, int,
	                         unsigned int, unsigned int, Bool))dlsym(api.handle, "XShmPutImage");
	if (!api.queryVersion || !api.attach || !api.detach || !api.createImage || !api.putImage) {
		dlclose(api.handle);
		api.handle = nullptr;
		return false;
	}
	api.loaded = true;
	return true;
}

/** True when the server allows the MIT-SHM and the library is loaded. */
bool shmProbe(Display *display) {
	if (!shmApiLoad())
		return false;
	int major = 0, minor = 0;
	Bool pixmaps = False;
	if (!shmApi().queryVersion(display, &major, &minor, &pixmaps))
		return false;
	return major >= 1;
}

} // namespace

struct X11Window::State {
	Display *display = nullptr;
	int screen = 0;
	Window window = 0;
	GC gc = nullptr;
	XImage *image = nullptr;
	/** The pixels of the window: the shared memory when the server
	 *  allows it, the vector below otherwise. */
	uint32_t *pixels = nullptr;
	std::vector<uint32_t> pixelsOwned;
	bool pixelsShm = false;

	/** The MIT-SHM of the frame (the card C021). */
	bool shmAvail = false;
	LolShmSegmentInfo shmInfo = {};
	bool shmActive = false;
	/** The bytes of one row of the image: the image can pad the rows. */
	int rowBytes = 0;

	/** The buffer of the last present: the rows that are equal to it
	 *  are not sent again (the card C021). */
	std::vector<uint32_t> lastPixels;
	bool haveLast = false;

	/** The cursor of the game: the shape it handed over last. */
	Cursor cursor = 0;
	Pixmap cursorPixmap = 0;
	Pixmap cursorMask = 0;

	/** The picture of that cursor, kept: the scale of the cursor follows
	 *  the scale of the frame, and the frame changes its scale when the
	 *  window is resized — so the cursor has to be made again. */
	std::vector<uint8_t> cursorImage;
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

	/** The size of the window on the screen. */
	int windowWidth = 0;
	int windowHeight = 0;

	/** The size of the frame of the game in the window, in game pixels. */

	/** The place of the window on the root window. */
	int rootX = 0;
	int rootY = 0;

	/** The masks of the visual: where the channels are in a pixel. */
	uint32_t redMask = 0;
	uint32_t greenMask = 0;
	uint32_t blueMask = 0;
	int redShift = 0;
	int greenShift = 0;
	int blueShift = 0;
	int redBits = 0;
	int greenBits = 0;
	int blueBits = 0;

	/** True when the window was closed by the window manager. */
	bool quit = false;
	/** The quit of a destroyed window was handed to the game (once). */
	bool quitHanded = false;

	/** The visual of the screen and its depth: the image of the window is
	 *  made for them, and it is made again when the window changes size. */
	Visual *visual = nullptr;
	int depth = 0;
};

void X11Window::freeFrame() {
	State *st = _state;
	if (st->image) {
		st->image->data = nullptr;
		XDestroyImage(st->image);
		st->image = nullptr;
	}
	if (st->shmActive) {
		shmApi().detach(st->display, &st->shmInfo);
		shmdt(st->shmInfo.shmaddr);
		shmctl(st->shmInfo.shmid, IPC_RMID, nullptr);
		st->shmActive = false;
	}
	st->pixelsOwned.clear();
	st->pixelsOwned.shrink_to_fit();
	st->pixels = nullptr;
	st->pixelsShm = false;
	st->rowBytes = 0;
	// The buffer of the last present does not match a new window.
	st->lastPixels.clear();
	st->haveLast = false;
}

bool X11Window::allocFrame(int width, int height) {
	State *st = _state;
	freeFrame();
	const size_t bytes = (size_t)width * height * sizeof(uint32_t);

	// The shared memory first: the server keeps the picture, and the
	// present does not copy the pixels through the socket of X.
	if (st->shmAvail) {
		// The image keeps the pointer to its segment info (its obdata): the
		// segment lives in the state of the window, not on the stack of
		// this call (the card C021 fix: the pointer to the local info was
		// dangling after the return, and XShmPutImage read a dead shmseg).
		memset(&st->shmInfo, 0, sizeof(st->shmInfo));
		XImage *img = shmApi().createImage(st->display, st->visual, (unsigned)st->depth,
		                                   ZPixmap, nullptr, &st->shmInfo,
		                                   (unsigned)width, (unsigned)height);
		if (img) {
			st->shmInfo.shmid = shmget(IPC_PRIVATE, bytes, IPC_CREAT | 0600);
			char *addr = st->shmInfo.shmid != -1 ? (char *)shmat(st->shmInfo.shmid, nullptr, 0) : nullptr;
			if (addr && addr != (char *)-1) {
				img->data = addr;
				st->shmInfo.shmaddr = addr;
				st->shmInfo.readOnly = False;
				if (shmApi().attach(st->display, &st->shmInfo)) {
					st->pixels = (uint32_t *)addr;
					st->pixelsShm = true;
					st->shmActive = true;
					st->image = img;
					st->rowBytes = img->bytes_per_line;
					// The buffer of the last present has the stride of
					// the image: a row of it is a row of the window.
					st->lastPixels.assign((size_t)height * (img->bytes_per_line / sizeof(uint32_t)), 0);
					return true;
				}
				shmdt(addr);
			}
			if (st->shmInfo.shmid != -1)
				shmctl(st->shmInfo.shmid, IPC_RMID, nullptr);
			st->shmInfo.shmid = -1;
			st->shmInfo.shmaddr = nullptr;
			st->shmInfo.shmseg = 0;
			img->data = nullptr;
			XDestroyImage(img);
		}
		// The server refused the shared memory: the path of XPutImage
		// below is the one that stays for this window.
	}

	st->pixelsOwned.assign((size_t)width * height, 0);
	st->pixels = st->pixelsOwned.data();
	st->image = XCreateImage(st->display, st->visual, (unsigned)st->depth, ZPixmap, 0,
	                         (char *)st->pixels, (unsigned)width, (unsigned)height, 32, 0);
	if (!st->image)
		return false;
	st->rowBytes = st->image->bytes_per_line;
	st->lastPixels.assign((size_t)height * (st->rowBytes / sizeof(uint32_t)), 0);
	return true;
}

/** The number of bits a mask holds, and where its lowest bit stands. */
static void maskInfo(uint32_t mask, int &bits, int &shift) {
	bits = 0;
	shift = 0;
	if (!mask)
		return;
	while (!(mask & 1)) {
		mask >>= 1;
		++shift;
	}
	while (mask & 1) {
		mask >>= 1;
		++bits;
	}
}

/** The colour of one pixel of the window, in the layout of the visual. */
static inline uint32_t packPixel(const X11Window::State &st, uint8_t r, uint8_t g, uint8_t b) {
	const uint32_t rr = (uint32_t)((r * ((1u << st.redBits) - 1u)) / 255u) << st.redShift;
	const uint32_t gg = (uint32_t)((g * ((1u << st.greenBits) - 1u)) / 255u) << st.greenShift;
	const uint32_t bb = (uint32_t)((b * ((1u << st.blueBits) - 1u)) / 255u) << st.blueShift;
	return rr | gg | bb;
}

/**
 * The key of the game behind a key of X11.
 *
 * The game binds its keys by the code of the character: the letters and
 * the digits keep their code whatever the shift does, and the characters
 * that only the shift can make ('+' and ':') have their own code.
 */
static KeyCode mapXKey(unsigned int sym, bool shift) {
	switch (sym) {
	case XK_BackSpace: return kKeyBackspace;
	case XK_Tab: return kKeyTab;
	case XK_Return: return kKeyReturn;
	case XK_Escape: return kKeyEscape;
	case XK_space: return kKeySpace;
	case XK_period: return shift ? kKeyGreater : kKeyPeriod;
	case XK_comma: return shift ? kKeyLess : kKeyComma;
	case XK_slash: return kKeySlash;
	case XK_minus: return kKeyMinus;
	// The game binds '+' and not '='.
	case XK_equal: return kKeyPlus;
	case XK_semicolon: return shift ? kKeyColon : kKeySemicolon;
	case XK_0: case XK_1: case XK_2: case XK_3: case XK_4:
	case XK_5: case XK_6: case XK_7: case XK_8: case XK_9:
		return (KeyCode)(kKey0 + (sym - XK_0));
	case XK_a: case XK_b: case XK_c: case XK_d: case XK_e:
	case XK_f: case XK_g: case XK_h: case XK_i: case XK_j:
	case XK_k: case XK_l: case XK_m: case XK_n: case XK_o:
	case XK_p: case XK_q: case XK_r: case XK_s: case XK_t:
	case XK_u: case XK_v: case XK_w: case XK_x: case XK_y:
	case XK_z:
		return (KeyCode)(kKeyA + (sym - XK_a));
	case XK_Left: return kKeyLeft;
	case XK_Up: return kKeyUp;
	case XK_Right: return kKeyRight;
	case XK_Down: return kKeyDown;
	case XK_Home: return kKeyHome;
	case XK_End: return kKeyEnd;
	case XK_Page_Up: return kKeyPageUp;
	case XK_Page_Down: return kKeyPageDown;
	case XK_F1: case XK_F2: case XK_F3: case XK_F4: case XK_F5: case XK_F6:
	case XK_F7: case XK_F8: case XK_F9: case XK_F10: case XK_F11: case XK_F12:
		return (KeyCode)(kKeyF1 + (sym - XK_F1));
	case XK_KP_0: case XK_KP_1: case XK_KP_2: case XK_KP_3: case XK_KP_4:
	case XK_KP_5: case XK_KP_6: case XK_KP_7: case XK_KP_8: case XK_KP_9:
		return (KeyCode)(kKeyKp0 + (sym - XK_KP_0));
	case XK_KP_Subtract: return kKeyKpMinus;
	case XK_KP_Add: return kKeyKpPlus;
	// The numeric pad in the navigation mode (Num Lock is off): the X server
	// gives the cursor keys of the pad, and not the digits. The game knows
	// both forms — the key table of the game has kKeyKp4, kKeyKp8, kKeyKp7
	// and kKeyKp9 — so the pad is translated here. Without it the arrows,
	// Home and Page Up of the pad do nothing at all.
	case XK_KP_Left: return kKeyKp4;
	case XK_KP_Right: return kKeyKp6;
	case XK_KP_Up: return kKeyKp8;
	case XK_KP_Down: return kKeyKp2;
	case XK_KP_Home: return kKeyKp7;
	case XK_KP_Prior: return kKeyKp9;
	case XK_KP_Next: return kKeyKp3;
	case XK_KP_End: return kKeyKp1;
	case XK_KP_Begin: return kKeyKp5;
	case XK_KP_Decimal: return kKeyPeriod;
	case XK_KP_Separator: return kKeyComma;
	default:
		return kKeyNone;
	}
}

/** The modifiers that were held down with the key. */
static uint32_t mapModifiers(unsigned int state) {
	uint32_t flags = 0;
	if (state & ShiftMask)
		flags |= kKeyShift;
	if (state & ControlMask)
		flags |= kKeyCtrl;
	if (state & Mod1Mask)
		flags |= kKeyAlt;
	if (state & Mod4Mask)
		flags |= kKeyMeta;
	return flags;
}

/**
 * The X server error that the host lets pass (the card C021).
 *
 * The host installs this handler for the whole life of the connection
 * (open): the errors of the server must not end the game — the ask of
 * the focus and the making of the cursor are not followed by XSync any
 * more, and an error that comes late would find the default handler of
 * Xlib, which ends the process.
 *
 * One error is not dropped but acted on: the window was destroyed under
 * the game (the close of the window by the window manager, or by
 * xdotool windowclose, which destroys the window). The requests to the
 * destroyed window answer BadWindow or BadDrawable; the game learns of
 * it here, it sets the quit flag, and the pump hands the quit to the
 * game in the iteration that follows — the window that is gone ends the
 * game instead of keeping it alive with no window at all.
 */
static X11Window::State *s_errorWindow = nullptr;

static int ignoreXError(Display *, XErrorEvent *e) {
	if (s_errorWindow && e && s_errorWindow->window &&
	    (e->error_code == BadDrawable || e->error_code == BadWindow) &&
	    e->resourceid == (unsigned long)s_errorWindow->window)
		s_errorWindow->quit = true;
	return 0;
}

/**
 * Ask the X server for the focus of the window.
 *
 * The focus is a convenience and not a requirement: the first click of
 * the player gives it anyway. The ask must not end the game, so the
 * error of the server is caught by the handler of the host — the host
 * installs it for the whole life of the connection (open), so the ask
 * below needs no handler of its own and no round trip of XSync: a
 * BadMatch of a window that is not viewable yet is delivered when the
 * server answers it, and the handler drops it.
 *
 * The focus can only go to a window that is on the screen, so the ask
 * is made only when the window is viewable. On a rootless server the
 * window becomes viewable later, and the host asks again when the
 * window is mapped.
 */
static void requestFocus(Display *display, Window window) {
	// The state of the window is asked from the server: the answer may
	// be an error too, and the handler of the host drops it.
	XWindowAttributes attributes;
	if (XGetWindowAttributes(display, window, &attributes) &&
	    attributes.map_state == IsViewable) {
		XSetInputFocus(display, window, RevertToParent, CurrentTime);
	}
	XFlush(display);
}

#endif // LOLCORE_HAVE_X11

X11Window::X11Window() : _state(nullptr) {
#if LOLCORE_HAVE_X11
	_state = new State();
#endif
}

X11Window::~X11Window() {
	close();
#if LOLCORE_HAVE_X11
	delete _state;
#endif
}

bool X11Window::open(int width, int height, const std::string &title, std::string &error) {
#if LOLCORE_HAVE_X11
	if (!width || !height) {
		error = "the window has no size";
		return false;
	}

	State *st = _state;
	Display *display = XOpenDisplay(nullptr);
	if (!display) {
		error = "no X display (is DISPLAY set?)";
		return false;
	}
	x11StatsInit();
	// The errors of the server do not end the game: they are dropped for
	// the whole life of the connection (the card C021). The handler used
	// to stand only around the asks that were followed by XSync; the
	// cursor and the focus are made without a round trip now, and an
	// error that comes late would find the default handler of Xlib,
	// which ends the process.
	XSetErrorHandler(ignoreXError);
	s_errorWindow = st;
	st->display = display;
	st->screen = DefaultScreen(display);

	Window root = RootWindow(display, st->screen);
	XVisualInfo visualTemplate;
	visualTemplate.screen = st->screen;
	int visualCount = 0;
	XVisualInfo *visualInfo = XGetVisualInfo(display, VisualScreenMask, &visualTemplate, &visualCount);
	if (!visualInfo || visualCount < 1) {
		error = "the X server has no visual";
		if (visualInfo)
			XFree(visualInfo);
		XCloseDisplay(display);
		st->display = nullptr;
		return false;
	}
	Visual *visual = visualInfo->visual;
	st->visual = visual;
	st->depth = visualInfo->depth;

	st->redMask = visualInfo->red_mask;
	st->greenMask = visualInfo->green_mask;
	st->blueMask = visualInfo->blue_mask;
	maskInfo(st->redMask, st->redBits, st->redShift);
	maskInfo(st->greenMask, st->greenBits, st->greenShift);
	maskInfo(st->blueMask, st->blueBits, st->blueShift);

	// The size of the window on the screen. The size of the frame of the
	// game is not known yet: the host learns it from the first frame the
	// game presents (the game is 320x200, the window can be of any size).
	st->windowWidth = width;
	st->windowHeight = height;
	st->gameWidth = 0;
	st->gameHeight = 0;

	st->window = XCreateSimpleWindow(display, root, 0, 0,
	                                  (unsigned)st->windowWidth, (unsigned)st->windowHeight,
	                                  0, BlackPixel(display, st->screen),
	                                  BlackPixel(display, st->screen));
	if (!st->window) {
		error = "the X server gave no window";
		XCloseDisplay(display);
		st->display = nullptr;
		return false;
	}

	XStoreName(display, st->window, title.c_str());
	if (title.empty()) {
		XClassHint hint;
		char cls[] = "lolcore";
		char name[] = "Lands of Lore";
		hint.res_name = name;
		hint.res_class = cls;
		XSetClassHint(display, st->window, &hint);
	}

	XSelectInput(display, st->window,
	             ExposureMask | KeyPressMask | KeyReleaseMask |
	             ButtonPressMask | ButtonReleaseMask | PointerMotionMask |
	             StructureNotifyMask);

	// The window manager has to ask before it closes the window.
	Atom wmProtocols = XInternAtom(display, "WM_PROTOCOLS", False);
	Atom wmDeleteWindow = XInternAtom(display, "WM_DELETE_WINDOW", False);
	XSetWMProtocols(display, st->window, &wmDeleteWindow, 1);
	(void)wmProtocols;

	st->gc = XCreateGC(display, st->window, 0, nullptr);

	// The MIT-SHM: when the server allows the extension and the library
	// of it is there, the pixels of the window live in the shared memory
	// and the present does not copy them through the socket of X (the
	// card C021). When it is not, the path of XPutImage stays.
	st->shmAvail = shmProbe(display);
	if (!allocFrame(st->windowWidth, st->windowHeight)) {
		error = "the X server gave no image";
		XFree(visualInfo);
		XDestroyWindow(display, st->window);
		XCloseDisplay(display);
		st->display = nullptr;
		st->window = 0;
		return false;
	}

	XFree(visualInfo);

	XMapWindow(display, st->window);

	// The keyboard goes to this window: without a window manager there
	// is nobody who would give it the focus, and the first click would
	// only give it. The ask of the focus must not end the game: on a
	// rootless server the window is not viewable yet, and the server
	// answers BadMatch.
	requestFocus(display, st->window);

	// Where the window stands on the root window: the screenshot of the
	// display has to be cut at this place.
	Window rootReturn = 0;
	int x = 0, y = 0;
	unsigned int w = 0, h = 0, border = 0, depth = 0;
	if (XGetGeometry(display, st->window, &rootReturn, &x, &y, &w, &h, &border, &depth)) {
		int rx = 0, ry = 0;
		Window child = 0;
		XTranslateCoordinates(display, st->window, root, 0, 0, &rx, &ry, &child);
		st->rootX = rx;
		st->rootY = ry;
	}
	return true;
#else
	(void)width;
	(void)height;
	(void)title;
	error = "this build has no X11 (pkg-config x11 found nothing)";
	return false;
#endif
}

bool X11Window::isOpen() const {
#if LOLCORE_HAVE_X11
	return _state && _state->display && _state->window;
#else
	return false;
#endif
}

int X11Window::windowWidth() const {
#if LOLCORE_HAVE_X11
	return _state ? _state->windowWidth : 0;
#else
	return 0;
#endif
}

int X11Window::windowHeight() const {
#if LOLCORE_HAVE_X11
	return _state ? _state->windowHeight : 0;
#else
	return 0;
#endif
}

int X11Window::windowX() const {
#if LOLCORE_HAVE_X11
	return _state ? _state->rootX : 0;
#else
	return 0;
#endif
}

int X11Window::windowY() const {
#if LOLCORE_HAVE_X11
	return _state ? _state->rootY : 0;
#else
	return 0;
#endif
}

int X11Window::scale() const {
#if LOLCORE_HAVE_X11
	if (!_state || !_state->gameWidth || !_state->gameHeight)
		return 1;
	const int x = _state->windowWidth / _state->gameWidth;
	const int y = _state->windowHeight / _state->gameHeight;
	return (x < y ? x : y) ? (x < y ? x : y) : 1;
#else
	return 1;
#endif
}

void X11Window::present(const Surface &screen, const Palette &palette, bool force) {
#if LOLCORE_HAVE_X11
	State *st = _state;
	if (!st->display || !st->window || !st->image)
		return;
	// The window is gone (the card C021): the error handler saw the
	// request to the destroyed window and set the quit flag; the game
	// ends in the pump that follows, and there is nothing to show.
	if (st->quit)
		return;

	// The measure of the window: the whole present is timed.
	const bool doStats = x11Stats().enabled;
	const uint64_t t0Us = doStats ? x11MonoUs() : 0;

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

	// The colours of the frame, resolved through the palette of the
	// game. The game hands them over in the 8 bit form the window
	// wants: they are used as they are.
	uint32_t colours[256];
	for (int i = 0; i < 256; ++i) {
		const uint8_t r = palette.rgb[i * 3 + 0];
		const uint8_t g = palette.rgb[i * 3 + 1];
		const uint8_t b = palette.rgb[i * 3 + 2];
		colours[i] = packPixel(*st, r, g, b);
	}

	// Nearest neighbour: every pixel of the game takes its own rectangle
	// of the window, without any smoothing.
	for (int y = 0; y < gh; ++y) {
		const uint8_t *row = screen.row(y);
		const int y0 = (int)((int64_t)y * wh / gh);
		const int y1 = (int)((int64_t)(y + 1) * wh / gh);
		for (int x = 0; x < gw; ++x) {
			// A true colour frame carries its colours already: the
			// palette is not used for it.
			const uint32_t colour = screen.isTrueColour()
				? packPixel(*st, row[x * 4 + 0], row[x * 4 + 1], row[x * 4 + 2])
				: colours[row[x]];
			const int x0 = (int)((int64_t)x * ww / gw);
			const int x1 = (int)((int64_t)(x + 1) * ww / gw);
			for (int sy = y0; sy < y1; ++sy) {
				// The pixels of the window are written at the place of the
				// window they belong to. The pointer is not moved by x0:
				// the index of the pixel is the place in the window.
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
			fprintf(stderr, "PAL: the window shows %02X %02X %02X %02X %02X %02X\n",
			        colours[0], colours[1], colours[2], colours[3], colours[4], colours[5]);
		}
	}

	// The rows that changed since the last present (the card C021):
	// the field that does not move sends nothing at all, the field that
	// moves sends the band of the rows that moved. The forced present
	// (the Expose, the resize) sends the whole window whatever changed.
	int firstRow = 0;
	int lastRow = wh - 1;
	bool send = true;
	if (!force && st->haveLast) {
		firstRow = -1;
		lastRow = -1;
		const size_t stridePx = (size_t)(st->rowBytes / sizeof(uint32_t));
		for (int y = 0; y < wh; ++y) {
			const uint32_t *now = st->pixels + (size_t)y * stridePx;
			const uint32_t *last = st->lastPixels.data() + (size_t)y * stridePx;
			if (memcmp(now, last, (size_t)st->rowBytes) != 0) {
				if (firstRow < 0)
					firstRow = y;
				lastRow = y;
			}
		}
		if (firstRow < 0)
			send = false;
	}

	uint64_t sentBytes = 0;
	int sentRows = 0;
	if (send) {
		const int rows = lastRow - firstRow + 1;
		sentRows = rows;
		sentBytes = (uint64_t)rows * (uint64_t)st->rowBytes;
		if (st->pixelsShm) {
			// The pixels are in the shared memory: the request carries
			// the place of the segment, not the pixels (the card C021).
			shmApi().putImage(st->display, st->window, st->gc, st->image,
			                  0, firstRow, 0, firstRow,
			                  (unsigned)st->windowWidth, (unsigned)rows, False);
		} else {
			XPutImage(st->display, st->window, st->gc, st->image,
			          0, firstRow, 0, firstRow,
			          (unsigned)st->windowWidth, (unsigned)rows);
		}
		XFlush(st->display);

		// Keep the presented buffer: the rows that were sent are the
		// rows that may differ from it now.
		const size_t stridePx = (size_t)(st->rowBytes / sizeof(uint32_t));
		for (int y = firstRow; y <= lastRow; ++y)
			memcpy(st->lastPixels.data() + (size_t)y * stridePx,
			       st->pixels + (size_t)y * stridePx, (size_t)st->rowBytes);
		st->haveLast = true;
	}

	if (doStats) {
		X11PresentStats &s = x11Stats();
		const uint64_t tUs = x11MonoUs();
		const uint64_t durUs = tUs - t0Us;
		const uint64_t nowMs = tUs / 1000;
		if (!s.haveFirst) {
			s.firstMs = nowMs;
			s.haveFirst = true;
		}
		s.lastMs = nowMs;
		++s.presents;
		s.bytes += sentBytes;
		s.sumUs += durUs;
		if (durUs > s.maxUs)
			s.maxUs = durUs;
		fprintf(stderr, "X11STATS: n=%llu t=%llu ms sent=%llu rows=%d us=%llu shm=%d\n",
		        (unsigned long long)s.presents, (unsigned long long)nowMs,
		        (unsigned long long)sentBytes, sentRows,
		        (unsigned long long)durUs, (int)st->pixelsShm);
	}
#else
	(void)screen;
	(void)palette;
	(void)force;
#endif
}

void X11Window::setCursor(const uint8_t *image, int width, int height, int hotX, int hotY,
                           uint8_t keyColor, const Palette &palette) {
#if LOLCORE_HAVE_X11
	State *st = _state;
	if (!st->display || !st->window || !image || width <= 0 || height <= 0)
		return;

	// The picture of the cursor is kept: the cursor follows the scale of
	// the frame, and the frame changes its scale when the window is
	// resized — so the cursor has to be made again.
	st->cursorImage.assign(image, image + (size_t)width * height);
	st->cursorWidth = width;
	st->cursorHeight = height;
	st->cursorHotX = hotX;
	st->cursorHotY = hotY;
	st->cursorKey = keyColor;
	st->cursorScale = 0;

	// The cursor is NOT made here (the card C021): this call comes from
	// the path of the input (a click that takes an item), and the making
	// of the cursor of X was a round trip to the server (XSync) that
	// blocked the game until the server answered. The shape is kept and
	// the cursor is made at the next present, with the frame it shows.
#else
	(void)image;
	(void)width;
	(void)height;
	(void)hotX;
	(void)hotY;
	(void)keyColor;
	(void)palette;
#endif
}

void X11Window::applyCursor() {
#if LOLCORE_HAVE_X11
	State *st = _state;
	if (!st->display || !st->window || st->cursorImage.empty())
		return;

	// The cursor of the game is a shape of the cells of the game: the
	// scale of the frame of the window is multiplied by the scale of the
	// content, so that the cursor is as big as the cells of the game are.
	const int scale = this->scale() * st->cellScale;
	if (scale == st->cursorScale && st->cursor)
		return;

	// The cursor of X is made of two colours, and the server takes only a
	// one-bit picture for it: XCreateCursor answers BadMatch on a picture
	// of 24 bits (measured on this display, with and without a mask), and a
	// picture of 32 bits needs a visual of 32 bits, which the screen does
	// not have. So the shape of the cursor is kept — it is the silhouette of
	// the item — but the colours of the sprite are not: X11 on this display
	// cannot show them.
	//
	// The picture is packed with the rows one after another, each of them
	// as many bytes as its pixels take: the rows are NOT padded to four
	// bytes. Measured on this display with four packings of the same
	// picture — only this one gives the silhouette of the game back pixel
	// by pixel, a row padded to four bytes smears the picture into
	// diagonal stripes.
	const int w = st->cursorWidth * scale;
	const int h = st->cursorHeight * scale;
	const int mbpl = (w + 7) / 8;
	char *shape = (char *)calloc((size_t)mbpl * h, 1);
	if (!shape)
		return;
	for (int y = 0; y < h; ++y) {
		unsigned char *row = (unsigned char *)shape + (size_t)y * mbpl;
		const uint8_t *src = st->cursorImage.data() + (size_t)(y / scale) * st->cursorWidth;
		for (int x = 0; x < w; ++x) {
			if (src[x / scale] != st->cursorKey)
				row[x / 8] |= (unsigned char)(1 << (x % 8));
		}
	}

	// The picture of the cursor and its mask are the same shape. The bits
	// of a bitmap of X go from the least significant one, and the server
	// copies the bits into the pixmap — so the buffer is ours to free.
	Pixmap pixmap = XCreateBitmapFromData(st->display, st->window, shape,
	                                       (unsigned)w, (unsigned)h);
	Pixmap maskPixmap = XCreateBitmapFromData(st->display, st->window, shape,
	                                          (unsigned)w, (unsigned)h);
	free(shape);
	if (!pixmap || !maskPixmap) {
		if (pixmap)
			XFreePixmap(st->display, pixmap);
		if (maskPixmap)
			XFreePixmap(st->display, maskPixmap);
		return;
	}

	// The colours of the cursor: the shape is white, the rest is black —
	// the two colours a cursor of X is made of.
	XColor fore, back;
	memset(&fore, 0, sizeof(fore));
	memset(&back, 0, sizeof(back));
	fore.red = fore.green = fore.blue = 0xffff;
	back.red = back.green = back.blue = 0;

	// A refusal of the server must not take the game down: the handler
	// of the host ignores the errors for the whole life of the
	// connection (open), so the ask below needs no handler of its own
	// and no round trip of XSync (the card C021): the requests go with
	// the XFlush of the present, and the error of the ask, if any, is
	// delivered when the server answers it and the handler drops it.
	// The hot spot is in the pixels of the game; on the screen it is as
	// big as the frame, so it grows with the scale.
	Cursor cursor = XCreatePixmapCursor(st->display, pixmap, maskPixmap, &fore, &back,
	                                    (unsigned)(st->cursorHotX * scale),
	                                    (unsigned)(st->cursorHotY * scale));

	if (cursor) {
		XDefineCursor(st->display, st->window, cursor);
		XFlush(st->display);
	}

	// The old cursor is not needed any more.
	if (st->cursor)
		XFreeCursor(st->display, st->cursor);
	if (st->cursorPixmap)
		XFreePixmap(st->display, st->cursorPixmap);
	if (st->cursorMask)
		XFreePixmap(st->display, st->cursorMask);
	st->cursor = cursor;
	st->cursorPixmap = cursor ? pixmap : None;
	st->cursorMask = cursor ? maskPixmap : None;
	st->cursorScale = scale;
	if (!cursor) {
		XFreePixmap(st->display, pixmap);
		XFreePixmap(st->display, maskPixmap);
	}
#endif
}

void X11Window::pump(LinuxHost &host) {
#if LOLCORE_HAVE_X11
	State *st = _state;
	if (!st->display)
		return;

	while (XPending(st->display)) {
		XEvent xevent;
		XNextEvent(st->display, &xevent);
		if (host.traceInputEnabled())
			fprintf(stderr, "x11: t=%ums event=%d\n",
			        LinuxHost::monotonicMillis(), (int)xevent.type);

		switch (xevent.type) {
		case Expose: {
			// The window was uncovered: show the frame again.
			host.presentToWindow(true);
		} break;

		case ConfigureNotify: {
			// The window manager resized the window. The game keeps its
			// own size, the frame is scaled into the window, and the
			// events of the window are scaled back into the game.
			const int w = xevent.xconfigure.width;
			const int h = xevent.xconfigure.height;
			if (w > 0 && h > 0 && (w != st->windowWidth || h != st->windowHeight)) {
				st->windowWidth = w;
				st->windowHeight = h;
				// The buffer of the pixels is made for the new size:
				// the shared memory when the server allows it, the
				// vector otherwise (the card C021). The whole window
				// goes to the server with the forced present below.
				allocFrame(w, h);
				host.presentToWindow(true);
			}
		} break;

		case MapNotify: {
			// The window is on the screen now: it can take the keyboard.
			requestFocus(st->display, st->window);
		} break;

		case KeyPress:
		case KeyRelease: {
			const bool shift = (xevent.xkey.state & ShiftMask) != 0;
			const KeyCode code = mapXKey((unsigned int)XLookupKeysym(&xevent.xkey, shift ? 1 : 0), shift);
			if (code == kKeyNone)
				break;
			Event evt;
			evt.type = (xevent.type == KeyPress) ? kEventKeyDown : kEventKeyUp;
			evt.kbd.keycode = code;
			evt.kbd.ascii = (code < 128) ? (uint16_t)code : 0;
			evt.kbd.flags = mapModifiers(xevent.xkey.state);
			if (evt.type == kEventKeyDown)
				host.pushKeyEvent(evt);
			else
				host.pushEvent(evt);
		} break;

		case ButtonPress:
		case ButtonRelease: {
			Event evt;
			const bool down = (xevent.type == ButtonPress);
			switch (xevent.xbutton.button) {
			case Button1:
				evt.type = down ? kEventMouseDown : kEventMouseUp;
				break;
			case Button2:
				evt.type = down ? kEventMiddleMouseDown : kEventMiddleMouseUp;
				break;
			case Button3:
				evt.type = down ? kEventRightMouseDown : kEventRightMouseUp;
				break;
			default:
				continue;
			}
			// The mouse is given the coordinates of the cells of the game:
			// the frame of the game is as big as the scale of the content
			// asks, and the cell is a block of the frame.
			evt.mouse.x = (int)((int64_t)xevent.xbutton.x * st->gameWidth / st->windowWidth) / st->cellScale;
			evt.mouse.y = (int)((int64_t)xevent.xbutton.y * st->gameHeight / st->windowHeight) / st->cellScale;
			// The wide field (wave W42.55): the field of the game starts
			// at the row gameOriginY of the frame.
			evt.mouse.y -= st->gameOriginY;
			evt.mouse.x -= st->gameOriginX;
			host.warpMouse(evt.mouse.x, evt.mouse.y);
			host.pushEvent(evt);
		} break;

		case MotionNotify: {
			Event evt;
			evt.type = kEventMouseMove;
			// The mouse is given the coordinates of the cells of the game:
			// the frame of the game is as big as the scale of the content
			// asks, and the cell is a block of the frame.
			evt.mouse.x = (int)((int64_t)xevent.xmotion.x * st->gameWidth / st->windowWidth) / st->cellScale;
			evt.mouse.y = (int)((int64_t)xevent.xmotion.y * st->gameHeight / st->windowHeight) / st->cellScale;
			// The wide field (wave W42.55): the field of the game starts
			// at the row gameOriginY of the frame.
			evt.mouse.y -= st->gameOriginY;
			evt.mouse.x -= st->gameOriginX;
			host.warpMouse(evt.mouse.x, evt.mouse.y);
			host.pushEvent(evt);
		} break;

		case ClientMessage: {
			// The window manager asks the window to close.
			Event evt;
			evt.type = kEventQuit;
			host.pushEvent(evt);
			host.eventManager()->quitGame();
		} break;

		default:
			break;
		}
	}

	// The window was destroyed under the game (the card C021): the error
	// handler of the host set the quit flag on the BadWindow/BadDrawable
	// of the last request. The quit goes to the game in this iteration:
	// the window that is gone ends the game, the way the close message
	// of the window manager ends it.
	if (st->quit && !st->quitHanded) {
		st->quitHanded = true;
		Event evt;
		evt.type = kEventQuit;
		host.pushEvent(evt);
		host.eventManager()->quitGame();
	}
#else
	(void)host;
#endif
}

void X11Window::close() {
#if LOLCORE_HAVE_X11
	State *st = _state;
	if (!st || !st->display)
		return;
	// The error handler serves no window any more: the requests of the
	// close below are on purpose, and they are not the quit of the game.
	s_errorWindow = nullptr;
	// The buffer of the pixels goes first: the shared memory of the
	// frame is detached and removed with it (the card C021).
	freeFrame();
	if (st->gc) {
		XFreeGC(st->display, st->gc);
		st->gc = nullptr;
	}
	if (st->window) {
		XDestroyWindow(st->display, st->window);
		st->window = 0;
	}
	XCloseDisplay(st->display);
	st->display = nullptr;
#endif
}

} // namespace lol
