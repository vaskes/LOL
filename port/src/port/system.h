/*
 * port shim: standalone port file, not part of upstream ScummVM.
 *
 * The port's own OSystem: headless (screen = PortScreen memory framebuffer,
 * mixer = PortMixerManager null device), real DefaultEventManager fed by a
 * scripted PortEventSource (key queue + frame-limit auto-quit), the platform
 * filesystem (POSIX on Linux, Win32 on Windows), saves under a plain
 * directory.
 */
#ifndef PORT_SYSTEM_H
#define PORT_SYSTEM_H

#include <ctime>

#include "backends/events/default/default-events.h"
#include "backends/keymapper/keymapper.h"
#include "backends/modular-backend.h"
#include "common/events.h"
#include "common/savefile.h"
#include "common/system.h"

#include "port/screen.h"
#include "port/sound.h"

/**
 * Headless event source: delivers scripted key presses and drives the
 * frame-limit auto-quit (keycode 27 = ESC semantics not needed; raw codes).
 */
class PortEventSource : public Common::EventSource {
public:
	PortEventSource() : _quit(false), _quitSent(false), _frameLimit(0), _frames(0) {}

	void pushKey(uint16 kc);
	void requestQuit() { _quit = true; }
	void setFrameLimit(uint32 n) { _frameLimit = n; }
	void framePresented();

	/** True once the frame limit has been reached. */
	bool frameLimitReached() const { return _frameLimit != 0 && _frames >= _frameLimit; }

	/**
	 * The tick of the game, in milliseconds: the game counts its time in
	 * ticks of 1000/60 ms, and so does the virtual clock.
	 */
	static const uint32 kVirtualTickLength = 16;

	/**
	 * Run the clock of the stand on the ticks of the game instead of on the
	 * wall clock. The game advances its scripts on the answer of the clock,
	 * so on the wall clock the frame of a run depends on how fast the
	 * machine is; on the virtual clock it depends on the frames shown and
	 * on nothing else.
	 */
	void setVirtualClock(bool on) { _virtualClock = on; }
	bool virtualClock() const { return _virtualClock; }

	/** The time of the game, in milliseconds, on the virtual clock. */
	uint32 virtualMillis() const { return _virtualTicks * kVirtualTickLength; }

	/** Give the game the time it asked to wait for. */
	void advanceVirtualTime(uint32 millis) {
		if (millis)
			_virtualTicks += (millis + kVirtualTickLength - 1) / kVirtualTickLength;
	}

	bool pollEvent(Common::Event &event) override;

private:
	Common::Queue<Common::Event> _queue;
	bool _quit;
	bool _quitSent;
	uint32 _frameLimit;
	uint32 _frames;
	bool _virtualClock = false;
	uint32 _virtualTicks = 0;
};

class PortSaveFileManager : public Common::SaveFileManager {
public:
	explicit PortSaveFileManager(const Common::String &dir) : _dir(dir) {}

	Common::InSaveFile *openForLoading(const Common::String &name) override;
	Common::OutSaveFile *openForSaving(const Common::String &name, bool compress = true) override;
	Common::InSaveFile *openRawFile(const Common::String &name) override;
	bool removeSavefile(const Common::String &name) override;
	Common::StringArray listSavefiles(const Common::String &pattern) override;
	bool exists(const Common::String &name) override;
	void updateSavefilesList(Common::StringArray &lockedFiles) override;

private:
	Common::String _dir;
};

class PortOSystem : public ModularMixerBackend, public ModularGraphicsBackend {
public:
	PortOSystem(PortEventSource *events, PortMixerManager *mixerManager);
	~PortOSystem() override;

	void initBackend() override;
	Common::MutexInternal *createMutex() override;

	bool pollEvent(Common::Event &event);
	void quit() override;
	uint32 getMillis(bool skipRecord = false) override;
	void delayMillis(uint msecs) override;
	void getTimeAndDate(TimeDate &td, bool skipRecord = false) const override;
	void logMessage(LogMessageType::Type type, const char *message) override;

	PortScreen *screen() { return _portScreen; }

	Common::EventSource *eventSource() { return _events; }
	Common::EventManager *eventManager() { return _eventManager; }
	Common::Keymapper *getKeymapper() { return _keymapper; }

private:
	void initTime();

	PortEventSource *_events;
	PortMixerManager *_portMixer;
	PortScreen *_portScreen;
	Common::Keymapper *_keymapper;
	// No _eventManager shadow member: the body/accessors use OSystem's real
	// _eventManager (shadowing it left the base subobject's member null and
	// tripped the reference-chain initBackend() manager validation).
#ifdef _WIN32
	// The monotonic clock of Windows: QueryPerformanceCounter counts.
	uint64 _startTime;
#else
	timespec _startTime;
#endif
	bool _timeReady;
	uint32 _lastVirtualMix = 0;
};

#endif
