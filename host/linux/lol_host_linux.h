/*
 * lolcore — the Linux host.
 *
 * A working implementation of the host interface, so the core can be run
 * and verified outside the engine. It is the reference implementation of
 * the interface, not the target: in UE 5.8 the same interface is served
 * by the engine.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_HOST_LINUX_H
#define LOLCORE_HOST_LINUX_H

#include "host/lol_host.h"

#include "lol_progress_linux.h"

#include <atomic>
#include <map>
#include <mutex>
#include <string>
#include <thread>
#include <vector>

namespace lol {

class LinuxHost;
class LinuxEventManager;
class X11Window;
class InputScript;
class ProgressTracker;

/**
 * A keymap: the game's named set of key bindings.
 *
 * The bindings are stored in the order the game registered them, so the
 * host can report them the same way the framework's keymap did.
 */
class LinuxKeymap : public Keymap {
public:
	LinuxKeymap(const char *name, const char *description) : _name(name), _description(description) {}

	const char *name() const override { return _name.c_str(); }
	const char *description() const { return _description.c_str(); }

	void mapKey(const char *actionId, const char *desc, KeyCode key) override {
		for (auto &b : _bindings) {
			if (b.actionId == actionId) {
				b.key = key;
				return;
			}
		}
		Binding b;
		b.actionId = actionId;
		b.description = desc ? desc : "";
		b.key = key;
		_bindings.push_back(b);
	}

	KeyCode getActionKey(const char *actionId) const override {
		for (const auto &b : _bindings) {
			if (b.actionId == actionId)
				return b.key;
		}
		return kKeyNone;
	}

	void setEnabled(bool enabled) override { _enabled = enabled; }
	bool isEnabled() const override { return _enabled; }

	/** The action joins the keymap's set of bindings. */
	void addAction(Action *action) override { _actions.push_back(action); }

private:
	struct Binding {
		std::string actionId;
		std::string description;
		KeyCode key = kKeyNone;
	};

	std::string _name;
	std::string _description;
	std::vector<Binding> _bindings;
	std::vector<Action *> _actions;
	bool _enabled = true;
};

/** The keymap registry of the Linux host. */
class LinuxKeymapper : public Keymapper {
public:
	LinuxKeymap *createKeymap(const char *name, const char *description) {
		LinuxKeymap *km = new LinuxKeymap(name, description);
		_keymaps[name] = km;
		return km;
	}

	Keymap *getKeymap(const char *name) override {
		auto it = _keymaps.find(name);
		if (it != _keymaps.end())
			return it->second;
		LinuxKeymap *km = new LinuxKeymap(name, name);
		_keymaps[name] = km;
		return km;
	}

private:
	std::map<std::string, LinuxKeymap *> _keymaps;
};

/**
 * The mixer of the Linux host.
 *
 * It tracks the playing sounds and retires them when their time is up, and
 * it writes the samples to the audio device of the machine: the sounds of
 * the game are heard. When there is no device, the mixer keeps the samples
 * to itself and the game runs as before — only the sound is missing.
 */
class LinuxMixer : public AudioMixer {
public:
	LinuxMixer();
	~LinuxMixer() override;

	void playStream(SoundType type, SoundHandle *handle,
	                AudioBuffer *buffer, int id, int volume,
	                uint8_t balance) override;
	void stopHandle(SoundHandle handle) override;
	bool isSoundHandleActive(SoundHandle handle) const override;
	uint32_t getSoundElapsedTime(SoundHandle handle) const override;
	void setVolumeForSoundType(SoundType type, int volume) override;

	/** Write the mixed sound to a WAV file as well: the check of the sound. */
	void setDumpPath(const std::string &path) { _dumpPath = path; }

	/**
	 * The clock of the host has gone back by deltaMillis.
	 *
	 * The clock of the game starts with the first frame the game shows, and
	 * the waits of the startup are not the waits of the game.  The timeline
	 * of the sound moves with the clock, and the channels that are playing
	 * keep their place in it: the sound of the game does not jump when the
	 * clock of the game starts.
	 */
	void rebaseClock(int64_t deltaMillis);

private:
	uint32_t _clock() const;
	/** The frame of the timeline of the sound at the clock of the host. */
	double frameOf(uint32_t clock) const;
	void startThread();
	void mixLoop();
	/**
	 * Mix one block of the output.
	 *
	 * On the wall clock the place of a channel in its samples is the place
	 * the mixer has come to, and on the timeline of the game it is the frame
	 * of the timeline: the sound of the game is the same sound in every run.
	 */
	void mixBlock(uint32_t rate, size_t block, uint64_t firstFrame, bool timeline);

	struct Channel {
		SoundHandle handle;
		/**
		 * The frame of the timeline of the sound where the sound starts.
		 *
		 * The times of the channels are the times of the game: on the
		 * virtual clock the time of the game is the time of its ticks, and
		 * the sound of two runs of the same scenario is the same sound.
		 */
		double startFrame = 0.0;
		/** The frame of the timeline where the sound is over. */
		double endFrame = 0.0;
		/** The place in the samples where the sound was stopped (0: not stopped). */
		double stopPosition = 0.0;
		/** True when the sound was stopped before its time was up. */
		bool stopped = false;
		/** The samples of the sound. */
		std::vector<int16_t> samples;
		/** The rate of the samples. */
		uint32_t rate = 22050;
		/** The place of the mixer in the samples, in frames of the output. */
		double position = 0.0;
		/** False when the sound is over or was stopped. */
		bool playing = false;
		/** The category of the sound: the volume of the category is used. */
		SoundType type = kMusicSoundType;
		/** The volume of the sound itself, 0..kMaxMixerVolume. */
		int volume = kMaxMixerVolume;
		/** True when the sound repeats itself: the music of the game does. */
		bool loop = false;
		/** The first sample of the region that is repeated. */
		size_t loopStart = 0;
		/** The sample after the last one of the region that is repeated. */
		size_t loopEnd = 0;
	};

	mutable std::mutex _mutex;
	std::vector<Channel> _channels;
	uint32_t _nextHandle = 1;
	int _volumes[4] = { 100, 100, 100, 100 };

	/** The rate of the mixer: the rate of the output of the sound. */
	uint32_t _rate = 44100;
	/** The clock of the host at the frame 0 of the timeline of the sound. */
	std::atomic<int64_t> _timelineStart{0};
	/** The mixed samples of the last block: the output of the sound. */
	std::vector<int16_t> _mixed;
	/** The sum of the channels of the last block. */
	std::vector<double> _sums;
	/** The number of the frames of the output since the mixer started. */
	uint64_t _frameIndex = 0;
	/** The rest of a millisecond of the timeline: the frames are exact. */
	uint64_t _frameRemainder = 0;

	std::thread _thread;
	std::atomic<bool> _running{false};
	std::string _dumpPath;
};

/** The save files of the game, on disk. */
SaveFileManager *createLinuxSaveFileManager();

class LinuxHost;

/**
 * The Linux host: a headless framebuffer, a null audio device, a key queue,
 * the wall clock and the filesystem.
 *
 * The screen is a 320x200 8-bit indexed surface with a VGA palette. The
 * screenshot writer produces the same 24-bit BMP the previous wave's port
 * produced, so the frame can be compared byte for byte.
 */
class LinuxHost : public Host {
public:
	LinuxHost();
	~LinuxHost() override;

	// -- graphics ----------------------------------------------------------
	Surface &screen() override { return _screen; }

	/** The layout of the screen of the host. */
	PixelFormat screenFormat() const override { return _screenFormat; }
	Palette &palette() override { return _palette; }
	void copyRectToScreen(const void *src, int pitch, int x, int y, int w, int h) override;
	void updateScreen() override;
	void setShakePos(int x, int y) override { _shakeX = x; _shakeY = y; }
	void initGraphics(int width, int height, const PixelFormat *format = nullptr) override;
	void replaceCursor(const uint8_t *image, uint width, uint height, int hotX, int hotY, uint8_t keyColor) override;
	void getMousePos(int &x, int &y) override { x = _mouseX; y = _mouseY; }
	void warpMouse(int x, int y) override { _mouseX = x; _mouseY = y; }
	void showMouse(bool visible) override { _mouseVisible = visible; }
	bool writeScreenshot(const std::string &path) override;

	// -- input script -------------------------------------------------------

	/**
	 * Play a recorded input.
	 *
	 * The script is a text file with one event per line; its events go
	 * into the queue of the game at the iteration they belong to.
	 *
	 * @param path   the file of the script
	 * @param error  the reason when the script cannot be read
	 */
	bool setInputScript(const std::string &path, std::string &error);

	/** The script that is being played, or null. */
	const InputScript *inputScript() const { return _script; }

	// -- progress -----------------------------------------------------------

	/**
	 * The journal of the playthrough.
	 *
	 * The game says in its log what it is doing: which flags it sets,
	 * which items it gives, which level it loads. The host keeps that
	 * in a journal.
	 */
	ProgressTracker &progress() { return _progress; }

	/** Write the journal of the playthrough to a file. */
	void setProgressDumpPath(const std::string &path) { _progressDumpPath = path; }

	/** A line of the log of the game came in. */
	void onGameLog(const char *line);

	// -- palette ------------------------------------------------------------

	/**
	 * Take the colours of the game.
	 *
	 * The game hands the colours over already in the 8 bit form the
	 * screen of the host uses: three bytes per colour, red, green,
	 * blue. The host does not convert them again.
	 */
	void setPalette(const uint8_t *colors, int start, int count) override;

	/** Write the palette of the host to a file (256 colours x 3 bytes). */
	bool writePaletteDump(const std::string &path) const;

	/** Write the palette of the host to this file at the frame limit. */
	void setPaletteDumpPath(const std::string &path) { _paletteDumpPath = path; }

	// -- window ------------------------------------------------------------

	/**
	 * Open the window of the game on X11.
	 *
	 * The headless host has no window at all; this is the one the player
	 * sees. The frame of the game is copied into it as it is presented.
	 *
	 * @param width   the width of the window in pixels
	 * @param height  the height of the window in pixels
	 * @param title   the title of the window
	 * @param error   the reason when the window cannot be opened
	 */
	bool openWindow(int width, int height, const std::string &title, std::string &error);

	/** True when the window of the game is open. */
	bool windowOpen() const;

	/**
	 * Show the frame of the game in the window again.
	 *
	 * The window is shown once in kPresentIntervalMs at most: the game
	 * copies many rectangles into one frame, and every copy of them
	 * would cost the whole window (the scaled picture and the round
	 * trip to the server of X).
	 *
	 * @param force show the window at once (it was uncovered or resized)
	 */
	void presentToWindow(bool force = false);

	/** Read the file of the settings of the player. */
	void readSettingsFile();

	/**
	 * True when the colours of the game changed since the window was
	 * shown.
	 *
	 * The game fades its palette in and out without touching the pixels
	 * of the screen, and the window has to show the new colours even
	 * when the game did not draw a new picture.
	 */
	bool paletteChanged() const;

	// -- save files --------------------------------------------------------
	SaveFileManager *saveFileManager() override;

	// -- audio -------------------------------------------------------------
	uint32_t playSound(AudioBuffer *buffer, int volume) override;
	void stopSound(uint32_t handle) override;
	bool isSoundPlaying(uint32_t handle) override;
	void setVolume(int category, int volume) override { _volume[category & 3] = volume; }
	AudioMixer *mixer() override { return &_mixer; }

	/** Write the mixed sound to a WAV file: the check of the sound. */
	void setAudioDumpPath(const std::string &path) { _mixer.setDumpPath(path); }

	// -- input -------------------------------------------------------------
	bool pollEvent(Event &out) override;
	void pushEvent(const Event &evt) override;
	EventManager *eventManager() override;
	void registerKeyCallback(KeyCode code, KeyCallback cb) override;
	void setKeyCallbacksEnabled(bool enabled) override { _keyCallbacksEnabled = enabled; }
	Keymapper *keymapper() override { return &_keymapper; }

	// -- settings ----------------------------------------------------------
	bool getSetting(const char *name, std::string &out) const override;
	void setSetting(const char *name, const std::string &value) override;
	void setRuntimeSetting(const char *name, const std::string &value) override;
	void flushSettings() override;
	bool hasSetting(const char *name) const override;

	/** The file the settings of the player live in. */
	const std::string &settingsPath() const { return _settingsPath; }

	// -- time --------------------------------------------------------------
	uint32_t getMillis() override;
	void delayMillis(uint32_t millis) override;
	void getTimeAndDate(TimeDate &t) override;

	// -- files -------------------------------------------------------------
	bool openFile(const std::string &path, std::vector<uint8_t> &out) override;
	bool pathExists(const std::string &path) override;
	bool pathIsDirectory(const std::string &path) override;
	void listDirectory(const std::string &path, std::vector<std::string> &names) override;
	bool writeFile(const std::string &path, const uint8_t *data, uint32_t size) override;

	// -- text --------------------------------------------------------------
	std::string decodeText(const char *data, uint32_t size) override;

	// -- test hooks --------------------------------------------------------

	/** Queue a key event, as the CLI's --key= does. */
	void pushKeyEvent(const Event &evt);

	/** The number of frames presented so far. */
	uint32_t framesPresented() const { return _frames; }

	/** Set the path of the screenshot the host writes on the next frame. */
	void setScreenshotPath(const std::string &path) { _screenshotPath = path; }

	/** Take the screenshot at this frame number, once. */
	void setScreenshotAtFrame(uint32_t frame) { _screenshotFrame = frame; _screenshotTaken = false; }

	/** Stop the run after this many presented frames. 0 = never. */
	void setFrameLimit(uint32_t frames) { _frameLimit = frames; }

	/**
	 * Write every event that reaches the game to the error output.
	 *
	 * This is the trace of the input: it shows that the key of the
	 * keyboard and the click of the mouse arrived at the game.
	 */
	void setTraceInput(bool on) { _traceInput = on; }

	/** True when the events of the input are traced. */
	bool traceInputEnabled() const { return _traceInput; }

	/**
	 * The real time of the host, in milliseconds. Unlike getMillis() it
	 * does not follow the virtual clock of a scripted run.
	 */
	static uint32_t monotonicMillis();

	/** True when the frame limit has been reached. */
	bool frameLimitReached() const { return _frameLimit != 0 && _frames >= _frameLimit; }

	/**
	 * Stop the run after this many iterations of the engine. 0 = never.
	 *
	 * The counter of the frames is the parity with the oracle and is not
	 * touched. The counter of the iterations is the timeline of a script
	 * of input: a run that waits for the player can be stopped with it.
	 */
	void setIterationLimit(uint32_t iterations) { _iterationLimit = iterations; }

	/** True when the iteration limit has been reached. */
	bool iterationLimitReached() const { return _iterationLimit != 0 && _iterations >= _iterationLimit; }

	/**
	 * The iteration of the playfield at which the instrument of the
	 * savegame runs (0: never).  The instrument writes the savegame, reads
	 * it back and writes it again.
	 */
	void setSaveRoundtripIteration(uint32_t iteration) { _saveRoundtripIteration = iteration; }

	/** The iteration of the playfield the instrument of the savegame waits for. */
	uint32_t saveRoundtripIteration() const override { return _saveRoundtripIteration; }

	/**
	 * Take the screenshot at this iteration of the engine, once.
	 *
	 * The picture of a run that waits for the player does not change, so
	 * the counter of the frames does not move: the key pictures of a
	 * playthrough are taken by the iteration.
	 */
	void setScreenshotAtIteration(uint32_t iteration) { _screenshotIteration = iteration; _screenshotTaken = false; }

	/**
	 * The number of the iterations of the engine.
	 *
	 * One iteration is one turn of the engine that asks the host for
	 * input and gets nothing: the engine runs on, the game does not
	 * wait for the player. While the game waits for the player it draws
	 * nothing, so the counter of the frames stands still -- the counter
	 * of the iterations does not. The timeline of a script of input
	 * runs on this counter.
	 *
	 * The counter of the frames is a different thing and is not touched
	 * here: on it rests the parity with the oracle.
	 */
	uint32_t iterations() const override { return _iterations; }

	/**
	 * The tick of the game, in milliseconds.
	 *
	 * The game counts its time in ticks of 1000/60 ms, and so does the
	 * virtual clock.
	 */
	static constexpr uint32_t kVirtualTickLength = 16;

	/**
	 * Run the clock of the host on the ticks of the game instead of on the
	 * wall clock.
	 *
	 * The game asks the host how late it is, and it advances its scripts
	 * on that answer. On the wall clock the answer depends on how fast the
	 * machine happens to be, so two runs of the same build can show
	 * different frames. On the virtual clock the answer is the number of
	 * the tick of the game, and the frame of a run is a function of the
	 * frames it showed and of nothing else.
	 */
	void setVirtualClock(bool on) { _virtualClock = on; }

	/** True when the clock of the host is the clock of the ticks. */
	bool virtualClock() const override { return _virtualClock; }

private:
	void writeBmp(const std::string &path);
	void traceEvent(const Event &evt);

	Surface _screen;
	PixelFormat _screenFormat = PixelFormat::createFormatCLUT8();
	Palette _palette;

	int _shakeX = 0;
	int _shakeY = 0;
	int _mouseX = 0;
	int _mouseY = 0;
	bool _mouseVisible = true;

	uint32_t _frames = 0;
	uint32_t _iterations = 0;
	uint32_t _frameLimit = 0;
	uint32_t _iterationLimit = 0;
	/** The iteration of the instrument of the savegame (0: never). */
	uint32_t _saveRoundtripIteration = 0;
	bool _quitSent = false;
	bool _virtualClock = false;
	/** The ticks of the game: the clock of the game is their number. */
	std::atomic<uint32_t> _virtualTicks{0};
	/** The ticks at the first frame of the game: the clock starts with it. */
	std::atomic<uint32_t> _virtualBase{0};
	std::string _screenshotPath;
	std::string _paletteDumpPath;
	bool _paletteDumped = false;
	uint32_t _paletteDumps = 0;
	uint32_t _screenshotFrame = 0;
	uint32_t _screenshotIteration = 0;
	bool _screenshotTaken = false;

	std::vector<Event> _events;
	size_t _eventPos = 0;
	X11Window *_window = nullptr;
	InputScript *_script = nullptr;
	ProgressTracker _progress;
	std::string _progressDumpPath;
	uint8_t _presentedPalette[256 * 3] = {};
	bool _palettePresented = false;
	// The window of the game: when it was shown the last time, and how
	// many times it was shown (the measure of the cost of the window).
	uint32_t _lastPresentMs = 0;
	bool _presentedOnce = false;
	uint32_t _presents = 0;
	bool _traceInput = false;
	LinuxEventManager *_eventManager = nullptr;
	bool _keyCallbacksEnabled = true;
	KeyCallback _keyCallbacks[256];
	bool _keyCallbackSet[256];
	LinuxKeymapper _keymapper;

	std::map<std::string, std::string> _settings;
	/** The settings of the player: the file of the settings holds them. */
	std::map<std::string, std::string> _persistentSettings;
	/** The file the settings of the player live in. */
	std::string _settingsPath;

	LinuxMixer _mixer;

	int _volume[4] = { 100, 100, 100, 100 };
	uint32_t _nextSoundHandle = 1;

	uint32_t _startMillis = 0;
};

/**
 * The input queue of the Linux host.
 *
 * The game pulls its events from here; the host fills it.
 */
class LinuxEventManager : public EventManager {
public:
	explicit LinuxEventManager(LinuxHost *host) : _host(host) {}

	bool pollEvent(Event &out) override {
		if (!_host->pollEvent(out))
			return false;
		// A quit event that comes out of the queue ends the game, the
		// same way the host's own quit flag does.
		if (out.type == kEventQuit)
			_quit = true;
		return true;
	}
	void pushEvent(const Event &evt) override { _host->pushEvent(evt); }
	Point getMousePos() override {
		int x = 0, y = 0;
		_host->getMousePos(x, y);
		return Point(x, y);
	}

	Keymapper *getKeymapper() override { return _host->keymapper(); }

	bool shouldQuit() const override { return _quit; }
	void quitGame() override { _quit = true; }

private:
	LinuxHost *_host;
	bool _quit = false;
};

} // namespace lol

#endif // LOLCORE_HOST_LINUX_H
