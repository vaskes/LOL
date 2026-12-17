/*
 * port shim: standalone port file, not part of upstream ScummVM.
 */

#define FORBIDDEN_SYMBOL_ALLOW_ALL

#include "port/system.h"

#include "common/archive.h"
#include <sys/stat.h>
#include "common/str.h"
#include "common/util.h"
#include "common/textconsole.h"

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include "backends/fs/windows/windows-fs-factory.h"
#else
#include "backends/fs/posix/posix-fs-factory.h"
#endif
#include "backends/mutex/null/null-mutex.h"
#include "backends/fs/stdiostream.h"
#include "backends/timer/default/default-timer.h"

#ifdef _WIN32
// The monotonic clock of the port: the performance counter of Windows. The
// oracle runs on the virtual clock (the frames do not depend on it), but the
// wall-clock path must work too, so it is the same millisecond clock as the
// POSIX one below.
static uint64 portQueryPerfCounter() {
	LARGE_INTEGER li;
	QueryPerformanceCounter(&li);
	return (uint64)li.QuadPart;
}

static uint64 portQueryPerfFrequency() {
	// R013: the frequency of the performance counter does not change
	// during a run: query it once, not on every getMillis() call.
	static uint64 freq = 0;
	if (!freq) {
		LARGE_INTEGER li;
		QueryPerformanceFrequency(&li);
		freq = (uint64)li.QuadPart;
	}
	return freq;
}
#endif

void PortEventSource::pushKey(uint16 kc) {
	Common::Event ev;
	ev.type = Common::EVENT_KEYUP;
	ev.kbd.keycode = (Common::KeyCode)kc;
	_queue.push(ev);
}

void PortEventSource::framePresented() {
	// The clock of the game starts with the first frame the game shows:
	// the waits of the startup are not the waits of the game.
	if (_virtualClock && _frames == 0)
		_virtualTicks = 0;
	++_frames;
	// The clock of the game moves on the waits of the game, not on the
	// frames: the frames are counted by the stand, the time by the game.
	if (_frameLimit && _frames >= _frameLimit)
		_quit = true;
}

bool PortEventSource::pollEvent(Common::Event &event) {
	if (!_queue.empty()) {
		event = _queue.front();
		_queue.pop();
		return true;
	}
	// The quit event must be delivered exactly once: the event dispatcher
	// keeps polling this source in a loop, so re-signalling it here would
	// flood the event manager's queue (and exhaust memory).
	if (_quit && !_quitSent) {
		_quitSent = true;
		event.type = Common::EVENT_QUIT;
		return true;
	}
	return false;
}

Common::InSaveFile *PortSaveFileManager::openForLoading(const Common::String &name) {
	return StdioStream::makeFromPath(_dir + "/" + name, StdioStream::WriteMode_Read);
}

Common::OutSaveFile *PortSaveFileManager::openForSaving(const Common::String &name, bool compress) {
	(void)compress;
	// port shim (era form): compact chain OutSaveFile wraps the write stream.
	return new Common::OutSaveFile(StdioStream::makeFromPath(_dir + "/" + name, StdioStream::WriteMode_Write));
}

Common::InSaveFile *PortSaveFileManager::openRawFile(const Common::String &name) {
	return StdioStream::makeFromPath(_dir + "/" + name, StdioStream::WriteMode_Read);
}

bool PortSaveFileManager::removeSavefile(const Common::String &name) {
	return ::remove((_dir + "/" + name).c_str()) == 0;
}

Common::StringArray PortSaveFileManager::listSavefiles(const Common::String &pattern) {
	(void)pattern;
	return Common::StringArray();
}

bool PortSaveFileManager::exists(const Common::String &name) {
	struct stat st;
	return ::stat((_dir + "/" + name).c_str(), &st) == 0;
}

void PortSaveFileManager::updateSavefilesList(Common::StringArray &lockedFiles) {
	(void)lockedFiles;
}

PortOSystem::PortOSystem(PortEventSource *events, PortMixerManager *mixerManager) :
	_events(events), _portMixer(mixerManager), _portScreen(nullptr), _keymapper(nullptr), _timeReady(false) {
}

PortOSystem::~PortOSystem() {

	// The graphics manager is the port screen: the backend classes do not
	// own it, so it is deleted here and the backend pointer is cleared to
	// keep the backend from deleting it a second time.
	//
	// The mixer manager on the other hand belongs to the caller of the
	// port system, so the backend must not delete it.
	delete _portScreen;
	_portScreen = nullptr;
	_graphicsManager = nullptr;
	_mixerManager = nullptr;
}

Common::MutexInternal *PortOSystem::createMutex() {
	return new NullMutexInternal();
}

void PortOSystem::initTime() {
#ifdef _WIN32
	_startTime = portQueryPerfCounter();
#else
	clock_gettime(CLOCK_MONOTONIC, &_startTime);
#endif
	_timeReady = true;
}

void PortOSystem::initBackend() {
	initTime();
	// port shim (era form): compact chain wiring - keymapper on the event
	// source first: GraphicsManager's ctor drains events (asserts on a set
	// event manager), so the event manager must exist before PortScreen.
	if (!_eventManager) {
		DefaultEventManager *em = new DefaultEventManager(_events);
		_keymapper = em->getKeymapper();
		_eventManager = em;
	}
	if (!_graphicsManager)
		_graphicsManager = _portScreen = new PortScreen(_events);
	if (!_timerManager)
		_timerManager = new DefaultTimerManager();
	if (!_fsFactory)
#ifdef _WIN32
		_fsFactory = new WindowsFilesystemFactory();
#else
		_fsFactory = new POSIXFilesystemFactory();
#endif
	if (!_savefileManager)
#ifdef _WIN32
	{
		// The saves of the port live under the temp directory of Windows,
		// the same plain-directory form as the POSIX one below.
		char tmp[MAX_PATH + 1];
		const DWORD len = GetTempPathA(sizeof(tmp) - 1, tmp);
		Common::String dir = len > 0 ? Common::String(tmp) : Common::String(".\\");
		if (!dir.empty()) {
			const char last = dir[dir.size() - 1];
			if (last == '\\' || last == '/')
				dir.erase(dir.size() - 1);
		}
		_savefileManager = new PortSaveFileManager(dir + "\\lolport-saves");
	}
#else
		_savefileManager = new PortSaveFileManager(Common::String("/tmp/lolport-saves"));
#endif
	if (!_mixerManager)
		_mixerManager = _portMixer;
	_mixerManager->init();

	ModularGraphicsBackend::initBackend();
}

bool PortOSystem::pollEvent(Common::Event &event) {
	((DefaultTimerManager *)_timerManager)->checkTimers();
	if (_events->virtualClock()) {
		// On the virtual clock the mixer consumes the audio of the time
		// that the virtual clock has brought, so that a sound ends after
		// the same number of ticks of the game as it does in the game.
		uint32 now = _events->virtualMillis();
		uint32 elapsed = now > _lastVirtualMix ? now - _lastVirtualMix : 0;
		_lastVirtualMix = now;
		_portMixer->updateVirtual(elapsed);
	} else {
		_portMixer->update(1);
	}
	return _eventManager->pollEvent(event);
}

uint32 PortOSystem::getMillis(bool skipRecord) {
	(void)skipRecord;
	if (_events->virtualClock())
		return _events->virtualMillis();
	if (!_timeReady)
		initTime();
#ifdef _WIN32
	const uint64 now = portQueryPerfCounter();
	const uint64 freq = portQueryPerfFrequency();
	return (uint32)((now - _startTime) * 1000 / (freq ? freq : 1));
#else
	timespec now;
	clock_gettime(CLOCK_MONOTONIC, &now);
	return (uint32)((now.tv_sec - _startTime.tv_sec) * 1000 +
		(now.tv_nsec - _startTime.tv_nsec) / 1000000);
#endif
}

void PortOSystem::delayMillis(uint msecs) {
	if (!msecs)
		return;
	// A delay on the virtual clock is a step of the ticks, not a wait: the
	// time the game asked for is given to it at once.
	if (_events->virtualClock()) {
		_events->advanceVirtualTime(msecs);
		return;
	}
#ifdef _WIN32
	Sleep(msecs);
#else
	timespec ts;
	ts.tv_sec = msecs / 1000;
	ts.tv_nsec = (msecs % 1000) * 1000000L;
	nanosleep(&ts, nullptr);
#endif
}

void PortOSystem::getTimeAndDate(TimeDate &td, bool skipRecord) const {
	(void)skipRecord;
	time_t t = time(nullptr);
#ifdef _WIN32
	// The wall clock of Windows: the C runtime localtime (the _s form is
	// not guaranteed by the MinGW headers; -w hides the deprecation note).
	// R013: the zero-init of the struct sits inside the _WIN32 branch, so
	// the Linux path below is the pre-C013 one byte for byte.
	struct tm lt = {};
	struct tm *ltPtr = localtime(&t);
	if (ltPtr)
		lt = *ltPtr;
#else
	struct tm lt;
	localtime_r(&t, &lt);
#endif
	td.tm_sec = lt.tm_sec;
	td.tm_min = lt.tm_min;
	td.tm_hour = lt.tm_hour;
	td.tm_mday = lt.tm_mday;
	td.tm_mon = lt.tm_mon;
	td.tm_wday = lt.tm_wday;
}

void PortOSystem::quit() {
	_events->requestQuit();
}

void PortOSystem::logMessage(LogMessageType::Type type, const char *message) {
	const char *prefix = "";
	switch (type) {
	case LogMessageType::kDebug: prefix = "DEBUG: "; break;
	case LogMessageType::kWarning: prefix = "WARNING: "; break;
	case LogMessageType::kError: prefix = "ERROR: "; break;
	default: break;
	}
	fputs(prefix, stdout);
	fputs(message, stdout);
	fputs("\n", stdout);
	fflush(stdout);
}

