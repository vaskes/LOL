/*
 * lolcore — the Windows host implementation.
 *
 * The mirror of the Linux host without X11: the headless framebuffer, the
 * virtual clock, the input script, the files and the screenshot writer.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "lol_host_windows.h"
#include "lol_script_windows.h"
#include "lol_progress_windows.h"
#include "lol_win32_windows.h"

#include "platform/lol_util.h"

#define NOMINMAX
#include <windows.h>

// The winsock of the Windows headers carries the BSD compatibility macros
// of inaddr.h: s_host is one of them (S_un.S_un_b.s_b2).  The host keeps
// its own name, so the macro of the framework is taken away.
#undef s_host

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

namespace lol {

namespace {
	/** The host the core is running on. Set once, before the game starts. */
	Host *s_host = nullptr;

	/** The host that watches the log of the game. */
	WindowsHost *s_progressHost = nullptr;

	/** The sink of the log of the game. */
	void onGameLogLine(const char *line) {
		if (s_progressHost)
			s_progressHost->onGameLog(line);
	}
}

void setHost(Host *host) {
	s_host = host;
}

Host *getHost() {
	return s_host;
}

bool hostOpenFile(const Path &path, std::vector<uint8_t> &out) {
	if (!s_host)
		return false;
	return s_host->openFile(path.toString().c_str(), out);
}

// ---------------------------------------------------------------------------
// Palette
// ---------------------------------------------------------------------------

void Palette::set(uint8_t index, uint8_t r, uint8_t g, uint8_t b) {
	rgb[index * 3 + 0] = r;
	rgb[index * 3 + 1] = g;
	rgb[index * 3 + 2] = b;
}

void Palette::grab(uint8_t *dst, int start, int count) const {
	for (int i = 0; i < count; ++i) {
		const int idx = start + i;
		if (idx < 0 || idx > 255)
			continue;
		dst[i * 3 + 0] = rgb[idx * 3 + 0];
		dst[i * 3 + 1] = rgb[idx * 3 + 1];
		dst[i * 3 + 2] = rgb[idx * 3 + 2];
	}
}

void Palette::setRange(const uint8_t *src, int start, int count) {
	for (int i = 0; i < count; ++i) {
		const int idx = start + i;
		if (idx < 0 || idx > 255)
			continue;
		rgb[idx * 3 + 0] = src[i * 3 + 0];
		rgb[idx * 3 + 1] = src[i * 3 + 1];
		rgb[idx * 3 + 2] = src[i * 3 + 2];
	}
}

// ---------------------------------------------------------------------------
// The file of the settings of the player
// ---------------------------------------------------------------------------

namespace {

/**
 * The file the settings of the player live in.
 *
 * The directory of the settings of the user is the roaming directory of
 * the machine (%APPDATA%), and the name of the game is the name of the
 * file: the settings of Lands of Lore are the settings of the player and
 * not the settings of the machine.
 */
std::string settingsFilePath() {
	const char *appdata = getenv("APPDATA");
	if (appdata && *appdata)
		return std::string(appdata) + "\\lolcore\\lolcore.cfg";

	return std::string();
}

/** Create the directory of the settings and the directories above it. */
void makeDirectory(const std::string &path) {
	// The Win32 call makes one level at a time: the directories of the
	// path are made one by one, the way the Linux host makes them.
	std::string made;
	size_t pos = 0;
	while (pos < path.size()) {
		const size_t sep = path.find_first_of("/\\", pos);
		if (sep == std::string::npos)
			break;

		made = path.substr(0, sep);
		if (!made.empty())
			CreateDirectoryW(utf8ToWide(made).c_str(), nullptr);
		pos = sep + 1;
	}

	CreateDirectoryW(utf8ToWide(path).c_str(), nullptr);
}

} // end of anonymous namespace

// ---------------------------------------------------------------------------
// WindowsHost
// ---------------------------------------------------------------------------

WindowsHost::WindowsHost() {
	// The settings of the player: they live in a file of the user, and
	// they are read before the game asks for them.
	_settingsPath = settingsFilePath();
	readSettingsFile();

	// The volumes of the sounds: the engine passes them to the mixer as
	// they are, and a setting that is not there is a setting of zero.
	if (!_settings.count("sfx_volume"))
		_settings["sfx_volume"] = "256";
	if (!_settings.count("music_volume"))
		_settings["music_volume"] = "256";
	if (!_settings.count("speech_volume"))
		_settings["speech_volume"] = "256";

	_screen.create(320, 200);
	_eventManager = new WindowsEventManager(this);
	_startMillis = getMillis();

	// The host watches the log of the game: that is the journal of the
	// playthrough.
	s_progressHost = this;
	setLogSink(onGameLogLine);
}

WindowsHost::~WindowsHost() {
	// The settings of the player are written out at the end of the run:
	// the game may have changed them and has not left the menu of the
	// game since.
	flushSettings();

	setLogSink(nullptr);
	s_progressHost = nullptr;
	if (_window)
		fprintf(stderr, "lolcore: the window was shown %u times for %u frames\n",
		        _presents, _frames);
	delete _window;
	_window = nullptr;
	delete _eventManager;
}

void WindowsHost::onGameLog(const char *line) {
	const uint32_t before = _progress.flags();
	_progress.onGameLine(line, _iterations, _frames);
	if (_progress.flags() != before)
		fprintf(stderr, "progress: %s\n", _progress.journal().c_str());
	// The trace of the log of the game: the iteration and the frame say
	// where the game stood when it said this.
	if (_traceInput && line)
		fprintf(stderr, "log: iteration %u frame %u: %s\n", _iterations, _frames, line);
}

void WindowsHost::copyRectToScreen(const void *src, int pitch, int x, int y, int w, int h) {
	// The pixels are of the format of the surface: one byte, a palette
	// index, or four bytes of true colour with the alpha.
	copyPixelsToSurface(_screen, src, pitch, x, y, w, h);

	// The window is not shown here.  The game copies many rectangles into
	// one frame (every sprite, every letter), and to show the window for
	// every one of them costs the whole window: the scaled picture and
	// the blit of the DIB.  That was several blits in one frame (four in
	// the intro, more in the scenes with many sprites), and it took the
	// machine from the answer to the mouse.  The window is shown once in
	// a frame now, at the end of it (see updateScreen).
}

void WindowsHost::updateScreen() {
	// The window of the game shows the frame as it is presented.  The
	// window is shown once in 16 ms at most (see presentToWindow), so the
	// frame of the game is not shown twice in the same moment.
	if (_window)
		presentToWindow();
	if (_traceInput)
		fprintf(stderr, "present: t=%ums frames=%u\n", monotonicMillis(), _frames);

	// The clock of the game starts with the first frame the game shows:
	// the waits of the startup are not the waits of the game.  The base of
	// the clock moves with it, and the clock of the game does not go
	// backwards: the mixer of the sound counts the time of the game on this
	// clock, and a clock that goes backwards would make the sound of the
	// game jump.
	if (_virtualClock && _frames == 0) {
		const uint32_t ticks = _virtualTicks.load();
		_virtualBase.store(ticks);
		_mixer.rebaseClock((int64_t)ticks * kVirtualTickLength);
	}
	++_frames;

	// The clock of the game moves on the waits of the game, not on the
	// frames: the frames are counted by the host, the time by the game.

	// The screenshot is the last frame that was presented. The engine fades
	// the screen out while it shuts down, so a dump after the engine
	// returned would only ever show a black screen.
	if (!_screenshotPath.empty() && !_screenshotTaken && frameLimitReached()) {
		_screenshotTaken = true;
		writeScreenshot(_screenshotPath);
	}

	// The palette of the host, as the game handed it over.
	if (!_paletteDumpPath.empty() && !_paletteDumped && frameLimitReached()) {
		_paletteDumped = true;
		writePaletteDump(_paletteDumpPath);
	}

	// The game is asked to stop when the frame limit is reached. The event
	// goes into the queue for the game's own event loop, and the event
	// manager is told right away, so that a game which is busy inside a
	// script stops at its next look at the quit flag.
	if (frameLimitReached() && !_quitSent) {
		_quitSent = true;
		Event evt;
		evt.type = kEventQuit;
		pushEvent(evt);
		_eventManager->quitGame();
	}
}

void WindowsHost::setPalette(const uint8_t *colors, int start, int count) {
	// The trace of the palette: the colours the game hands over.  The game
	// hands over one colour at a time (the copy of the colour of the text
	// of the dialogue), and the trace must not read past the colours it
	// was given.
	fprintf(stderr, "PAL: the host got %d colours at %d:", count, start);
	for (int i = 0; i < count * 3 && i < 6; i++)
		fprintf(stderr, " %02X", colors[i]);
	fprintf(stderr, "\n");
	palette().setRange(colors, start, count);

	// The dump of every publication, so that the palette of the screen
	// can be compared with the file it came from.
	if (!_paletteDumpPath.empty()) {
		char name[1024];
		snprintf(name, sizeof(name), "%s.%03d", _paletteDumpPath.c_str(), _paletteDumps++);
		writePaletteDump(name);
	}
}

bool WindowsHost::writePaletteDump(const std::string &path) const {
	// The dump is a file of bytes: it is opened in binary mode, so that
	// no translation of the bytes happens on the way to the file.
	FILE *f = _wfopen(utf8ToWide(path).c_str(), L"wb");
	if (!f)
		return false;
	fwrite(_palette.rgb, 1, sizeof(_palette.rgb), f);
	fclose(f);
	return true;
}

bool WindowsHost::setInputScript(const std::string &path, std::string &error) {
	InputScript *script = new InputScript();
	if (!script->load(path, error)) {
		delete script;
		return false;
	}
	delete _script;
	_script = script;
	return true;
}

uint32_t WindowsHost::playSound(AudioBuffer *buffer, int volume) {
	// The Windows host has no audio device yet (C011): the game runs
	// headless. The handle is real so that the game's stop/isPlaying
	// logic runs exactly as it would with a device.
	(void)buffer;
	(void)volume;
	return _nextSoundHandle++;
}

void WindowsHost::stopSound(uint32_t handle) {
	(void)handle;
}

bool WindowsHost::isSoundPlaying(uint32_t handle) {
	(void)handle;
	return false;
}

bool WindowsHost::pollEvent(Event &out) {
	// The script of the playthrough: the events of this iteration go
	// into the queue of the game before it asks for them.
	if (_script)
		_script->advance(_iterations, *this);
	// The colours of the game can change without a new picture (a fade
	// of the palette), and the window has to show them: the window is
	// shown again every time the game asks for its events.
	if (_window)
		presentToWindow();
	if (_eventPos >= _events.size() && _window) {
		// The window has the events of the keyboard and of the mouse:
		// they go into the queue of the game.
		_window->pump(*this);
	}
	if (_eventPos < _events.size()) {
		out = _events[_eventPos++];
		if (_traceInput)
			traceEvent(out);
		return true;
	}

	// The engine asked for input and there was nothing: one iteration of
	// the engine is over. The game runs on; the counter of the frames
	// does not move, because the game may not have drawn anything.
	++_iterations;

	// The clock of the game on the virtual clock moves with the iterations of
	// the engine: the engine asks for the input in a loop, and every
	// iteration that gets no input is a tick of the clock of the game.
	if (_virtualClock)
		_virtualTicks += 1;

	// The key picture of a playthrough: the picture of this iteration.
	// The game does not draw while it waits for the player, so the
	// counter of the frames stands still and the iteration is what tells
	// the pictures apart. The picture is the one that is on the screen.
	if (!_screenshotPath.empty() && !_screenshotTaken && _screenshotIteration != 0 &&
	    _iterations >= _screenshotIteration) {
		_screenshotTaken = true;
		writeScreenshot(_screenshotPath);
	}

	// The game is asked to stop when the iteration limit is reached. The
	// counter of the frames is the parity with the oracle and stays
	// untouched: this limit is a second way to end a run.
	if (iterationLimitReached() && !_quitSent) {
		_quitSent = true;
		Event evt;
		evt.type = kEventQuit;
		pushEvent(evt);
		_eventManager->quitGame();
	}
	return false;
}

void WindowsHost::traceEvent(const Event &evt) {
	switch (evt.type) {
	case kEventKeyDown:
	case kEventKeyUp:
		fprintf(stderr, "input: t=%ums iteration %u frame %u: key %s code=%u flags=0x%02X ascii=%u\n",
		        monotonicMillis(), _iterations, _frames,
		        evt.type == kEventKeyDown ? "down" : "up",
		        (unsigned)evt.kbd.keycode, evt.kbd.flags, (unsigned)evt.kbd.ascii);
		break;
	case kEventMouseDown:
	case kEventMouseUp:
	case kEventRightMouseDown:
	case kEventRightMouseUp:
	case kEventMiddleMouseDown:
	case kEventMiddleMouseUp:
		fprintf(stderr, "input: t=%ums iteration %u frame %u: mouse %s at %d,%d\n",
		        monotonicMillis(), _iterations, _frames,
		        (evt.type == kEventMouseDown || evt.type == kEventRightMouseDown ||
		         evt.type == kEventMiddleMouseDown) ? "down" : "up",
		        evt.mouse.x, evt.mouse.y);
		break;
	case kEventMouseMove:
		fprintf(stderr, "input: t=%ums iteration %u frame %u: mouse move to %d,%d\n",
		        monotonicMillis(), _iterations, _frames, evt.mouse.x, evt.mouse.y);
		break;
	case kEventQuit:
		fprintf(stderr, "input: quit\n");
		break;
	default:
		break;
	}
}

EventManager *WindowsHost::eventManager() {
	return _eventManager;
}

void WindowsHost::pushEvent(const Event &evt) {
	_events.push_back(evt);
}

void WindowsHost::registerKeyCallback(KeyCode code, KeyCallback cb) {
	if (code < 256) {
		_keyCallbacks[code] = cb;
		_keyCallbackSet[code] = true;
	}
}

void WindowsHost::pushKeyEvent(const Event &evt) {
	_events.push_back(evt);
	if (_keyCallbacksEnabled && evt.type == kEventKeyDown &&
	    evt.kbd.keycode < 256 && _keyCallbackSet[evt.kbd.keycode] && _keyCallbacks[evt.kbd.keycode])
		_keyCallbacks[evt.kbd.keycode](evt.kbd);
}

bool WindowsHost::getSetting(const char *name, std::string &out) const {
	auto it = _settings.find(name);
	if (it == _settings.end())
		return false;
	out = it->second;
	return true;
}

void WindowsHost::setSetting(const char *name, const std::string &value) {
	_settings[name] = value;
	_persistentSettings[name] = value;
}

void WindowsHost::setRuntimeSetting(const char *name, const std::string &value) {
	// A setting of this run only: it is not written out.
	_settings[name] = value;
}

bool WindowsHost::hasSetting(const char *name) const {
	return _settings.find(name) != _settings.end();
}

void WindowsHost::flushSettings() {
	if (_persistentSettings.empty() || _settingsPath.empty())
		return;

	const size_t slash = _settingsPath.find_last_of("/\\");
	if (slash != std::string::npos)
		makeDirectory(_settingsPath.substr(0, slash));

	FILE *f = _wfopen(utf8ToWide(_settingsPath).c_str(), L"w");
	if (!f) {
		fprintf(stderr, "lolcore: the settings of the game cannot be written: %s\n", _settingsPath.c_str());
		return;
	}

	fprintf(f, "# the settings of Lands of Lore: the game writes them out\n");
	for (const auto &entry : _persistentSettings)
		fprintf(f, "%s=%s\n", entry.first.c_str(), entry.second.c_str());

	fclose(f);
}

void WindowsHost::readSettingsFile() {
	if (_settingsPath.empty())
		return;

	FILE *f = _wfopen(utf8ToWide(_settingsPath).c_str(), L"r");
	if (!f)
		return;

	char line[1024];
	while (fgets(line, sizeof(line), f)) {
		char *text = line;
		while (*text == ' ' || *text == '\t')
			++text;

		if (*text == '#' || *text == '\n' || *text == '\0')
			continue;

		char *eq = strchr(text, '=');
		if (!eq)
			continue;

		*eq = 0;
		std::string name(text);
		std::string value(eq + 1);
		while (!value.empty() && (value.back() == '\n' || value.back() == '\r'))
			value.pop_back();

		_settings[name] = value;
		_persistentSettings[name] = value;
	}

	fclose(f);
}

uint32_t WindowsHost::monotonicMillis() {
	// The clock of the machine: the performance counter, in milliseconds
	// since the first call of the run.
	static const LARGE_INTEGER base = [] {
		LARGE_INTEGER b;
		QueryPerformanceCounter(&b);
		return b;
	}();
	static const LARGE_INTEGER freq = [] {
		LARGE_INTEGER f;
		QueryPerformanceFrequency(&f);
		return f;
	}();

	LARGE_INTEGER now;
	QueryPerformanceCounter(&now);
	const int64_t delta = now.QuadPart - base.QuadPart;
	return (uint32_t)((delta * 1000) / freq.QuadPart);
}

uint32_t WindowsHost::getMillis() {
	// On the virtual clock the time of the game is the number of its
	// ticks, and it does not move inside a tick.  The base of the clock is
	// the tick of the first frame: the clock of the game starts there, and
	// it does not go backwards.
	if (_virtualClock)
		return (_virtualTicks.load() - _virtualBase.load()) * kVirtualTickLength;

	return monotonicMillis();
}

void WindowsHost::delayMillis(uint32_t millis) {
	if (!millis)
		return;

	// A delay on the virtual clock is a step of the ticks, not a wait: the
	// time the game asked for is given to it at once.
	if (_virtualClock) {
		_virtualTicks += (millis + kVirtualTickLength - 1) / kVirtualTickLength;
		return;
	}

	// The game waits: the wait is a wait of the wall clock. The events
	// of the keyboard and of the mouse are read during the wait, the way
	// the Linux host does it: a click that arrives during a wait of the
	// game must not be lost.
	const uint32_t deadline = monotonicMillis() + millis;
	for (;;) {
		const uint32_t now = monotonicMillis();
		if (now >= deadline)
			break;
		if (_window)
			_window->pump(*this);
		const uint32_t left = deadline - now;
		Sleep(left > 4 ? 4 : left);
	}
}

void WindowsHost::getTimeAndDate(TimeDate &t) {
	SYSTEMTIME st;
	GetLocalTime(&st);
	t.tm_sec = st.wSecond;
	t.tm_min = st.wMinute;
	t.tm_hour = st.wHour;
	t.tm_mday = st.wDay;
	t.tm_mon = st.wMonth - 1;
	t.tm_year = st.wYear - 1900;
	t.tm_wday = st.wDayOfWeek;
}

void WindowsHost::initGraphics(int width, int height, const PixelFormat *format) {
	// The game tells the host the size of the screen it draws on, and the
	// host must have a screen of that size: a frame that does not fit is
	// cut off at the right, and the picture comes out half a pixel wide.
	if (width <= 0 || height <= 0)
		return;

	const PixelFormat wanted = format ? *format : PixelFormat::createFormatCLUT8();
	// The format is part of the size of the surface: a screen that keeps
	// its size but changes its format has to be made again, otherwise the
	// pixels of the game would be written into a surface of another
	// format.
	if (_screen.width == width && _screen.height == height &&
	    _screen.bytesPerPixel == wanted.bytesPerPixel)
		return;

	_screen.release();
	_screen.create(width, height, wanted);
	_screenFormat = wanted;

	// The window of the game shows the frame as it is presented.
	if (_window)
		presentToWindow();
}

void WindowsHost::showMouse(bool visible) {
	// The mouse of the player: the flag is the answer of the host, and
	// the window shows or hides the pointer when it is open.
	_mouseVisible = visible;
	if (_window && _window->isOpen())
		ShowCursor(visible ? TRUE : FALSE);
}

void WindowsHost::replaceCursor(const uint8_t *image, uint width, uint height, int hotX, int hotY, uint8_t keyColor) {
	// The cursor of the game: the shape it hands over, with one
	// transparent colour. The window shows it as the cursor of the mouse.
	if (_window)
		_window->setCursor(image, (int)width, (int)height, hotX, hotY, keyColor, _palette);
}

// ---------------------------------------------------------------------------
// The window of the game (the port of the X11 window of the Linux host)
// ---------------------------------------------------------------------------

/** The window of the game is shown once in this many milliseconds at most. */
static const uint32_t kPresentIntervalMs = 16;

bool WindowsHost::openWindow(int width, int height, const std::string &title, std::string &error) {
	if (_window)
		return true;
	_window = new Win32Window();
	if (!_window->open(width, height, title, error)) {
		delete _window;
		_window = nullptr;
		return false;
	}
	return true;
}

bool WindowsHost::windowOpen() const {
	return _window && _window->isOpen();
}

void WindowsHost::presentToWindow(bool force) {
	if (!_window)
		return;
	// The window is shown once in 16 ms at most.  The game copies many
	// rectangles into one frame, and every copy of them would cost the
	// whole window: the scaled picture and the blit of the DIB.  A window
	// that has to be shown at once (it was uncovered or resized) is shown
	// with the force.
	const uint32_t now = monotonicMillis();
	if (!force && _presentedOnce && now - _lastPresentMs < kPresentIntervalMs)
		return;
	_lastPresentMs = now;
	_presentedOnce = true;
	++_presents;
	_window->present(_screen, _palette);
	memcpy(_presentedPalette, _palette.rgb, sizeof(_presentedPalette));
	_palettePresented = true;
}

bool WindowsHost::paletteChanged() const {
	return !_palettePresented ||
	       memcmp(_presentedPalette, _palette.rgb, sizeof(_presentedPalette)) != 0;
}

SaveFileManager *WindowsHost::saveFileManager() {
	return createWindowsSaveFileManager();
}

bool WindowsHost::openFile(const std::string &path, std::vector<uint8_t> &out) {
	// The path is a UTF-8 string of the game; the Win32 file calls take
	// wide characters. The mode is binary: the files of the game are read
	// as the bytes they are.
	FILE *f = _wfopen(utf8ToWide(path).c_str(), L"rb");
	if (!f)
		return false;
	fseek(f, 0, SEEK_END);
	const long size = ftell(f);
	fseek(f, 0, SEEK_SET);
	if (size < 0) {
		fclose(f);
		return false;
	}
	out.resize((size_t)size);
	const size_t got = size > 0 ? fread(out.data(), 1, (size_t)size, f) : 0;
	fclose(f);
	out.resize(got);
	return true;
}

bool WindowsHost::pathExists(const std::string &path) {
	return GetFileAttributesW(utf8ToWide(path).c_str()) != INVALID_FILE_ATTRIBUTES;
}

bool WindowsHost::pathIsDirectory(const std::string &path) {
	const DWORD attr = GetFileAttributesW(utf8ToWide(path).c_str());
	if (attr == INVALID_FILE_ATTRIBUTES)
		return false;

	return (attr & FILE_ATTRIBUTE_DIRECTORY) != 0;
}

void WindowsHost::listDirectory(const std::string &path, std::vector<std::string> &names) {
	const std::wstring dir = utf8ToWide(path);
	const std::wstring pattern = dir.empty()
		? std::wstring(L"*")
		: (dir.back() == L'/' || dir.back() == L'\\' ? dir + L"*" : dir + L"\\*");

	WIN32_FIND_DATAW data;
	const HANDLE find = FindFirstFileW(pattern.c_str(), &data);
	if (find == INVALID_HANDLE_VALUE)
		return;

	do {
		const std::string name = wideToUtf8(data.cFileName);
		if (name == "." || name == "..")
			continue;

		names.push_back(name);
	} while (FindNextFileW(find, &data));

	FindClose(find);
}

bool WindowsHost::writeFile(const std::string &path, const uint8_t *data, uint32_t size) {
	// The file is written as the bytes it is: binary mode, no translation.
	FILE *f = _wfopen(utf8ToWide(path).c_str(), L"wb");
	if (!f)
		return false;
	const size_t written = size > 0 ? fwrite(data, 1, size, f) : 0;
	fclose(f);
	return written == size;
}

std::string WindowsHost::decodeText(const char *data, uint32_t size) {
	// The game's text is 8-bit CP437 in the English build. Bytes below
	// 0x80 map to themselves; the upper half is the CP437 graphic set.
	std::string out;
	out.reserve(size);
	for (uint32_t i = 0; i < size; ++i) {
		const uint8_t c = (uint8_t)data[i];
		if (c < 0x80) {
			out.push_back((char)c);
			continue;
		}
		switch (c) {
		case 0x9B: out += "c"; break;  // cent
		case 0x9C: out += "\xC2\xA3"; break; // pound
		case 0x9E: out += "\xC2\xA7"; break; // section
		case 0x9F: out += "\xC2\xB5"; break; // bullet
		case 0xE1: out += "\xC3\x84"; break; // A umlaut
		case 0xE4: out += "\xC3\x84"; break; // a umlaut
		case 0xF1: out += "\xC3\x9F"; break; // eszett
		default: out.push_back((char)c); break;
		}
	}
	return out;
}

// ---------------------------------------------------------------------------
// The screenshot
// ---------------------------------------------------------------------------

bool WindowsHost::writeScreenshot(const std::string &path) {
	writeBmp(path);
	return true;
}

void WindowsHost::writeBmp(const std::string &path) {
	const int w = _screen.width;
	const int h = _screen.height;

	const uint32_t rowSize = (w * 3 + 3) & ~3u;
	const uint32_t imageSize = rowSize * h;
	const uint32_t fileSize = 14 + 40 + imageSize;

	uint8_t hdr[54];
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

	// The BMP is a file of bytes: it is opened in binary mode, so that
	// the frame of the Windows host is the frame of the Linux host byte
	// for byte (no translation of the bytes on the way to the file).
	FILE *f = _wfopen(utf8ToWide(path).c_str(), L"wb");
	if (!f)
		return;
	fwrite(hdr, 1, 54, f);

	std::vector<uint8_t> row(rowSize);
	for (int y = h - 1; y >= 0; --y) {
		const uint8_t *src = _screen.row(y);
		uint8_t *dst = row.data();
		for (int x = 0; x < w; ++x) {
			if (_screen.isTrueColour()) {
				// The true colour of the frame is written out as it
				// is: the colours are already the ones of the screen.
				*dst++ = src[x * 4 + 2]; // B
				*dst++ = src[x * 4 + 1]; // G
				*dst++ = src[x * 4 + 0]; // R
				continue;
			}
			const uint8_t c = src[x];
			// The game hands the colours over in the 8 bit form the
			// screen of the host uses (red, green, blue). They are
			// written out as they are: a second conversion would make
			// them four times too bright.
			*dst++ = _palette.rgb[c * 3 + 2]; // B
			*dst++ = _palette.rgb[c * 3 + 1]; // G
			*dst++ = _palette.rgb[c * 3 + 0]; // R
		}
		for (uint32_t i = (uint32_t)w * 3; i < rowSize; ++i)
			dst[i] = 0;
		fwrite(row.data(), 1, rowSize, f);
	}
	fclose(f);
}

} // namespace lol