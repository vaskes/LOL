/*
 * lolcore — the game base class.
 *
 * ScummVM's Engine is the framework's base class: it holds the system
 * pointer, the mixer, the event manager, the save file manager and the
 * main menu dialog, and it owns the pause logic, the engine features and
 * the save-state plumbing.
 *
 * The game needs a much smaller thing: the host, the settings, the clock,
 * the input, the debugger, and the flags that describe which game and which
 * platform is running. That is this class.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_GAME_H
#define LOLCORE_GAME_H

#include "data/lol_settings.h"
#include "host/lol_host.h"
#include "platform/lol_base_types.h"
#include "platform/lol_container.h"
#include "platform/lol_string.h"
#include "platform/lol_text.h"
#include "platform/lol_types.h"

namespace Kyra {

/** The debugger of the game. */
class Debugger;

} // namespace Kyra

namespace lol {

/**
 * The base class of the game.
 *
 * It holds the host and the settings, and it provides the few services the
 * engine base needs: the clock, the input queue, the debugger.
 */
class Game {
public:
	Game(lol::Host *host, const GameFlags &flags);
	virtual ~Game() = default;

	/** Run the game. Returns when the game is over. */
	virtual Error run() = 0;

	/** The flags of the running game. */
	const GameFlags &gameFlags() const { return _flags; }

	/** The name of the game, for save files and for the log. */
	virtual const char *targetName() const = 0;

	/** The host the game runs on. */
	Host *host() const { return _host; }

	/** The debugger of the game, or null. */
	virtual class Kyra::Debugger *getDebugger() const { return _debugger; }

	/** The debugger of the game. The game owns it. */
	virtual void setDebugger(class Kyra::Debugger *debugger) { _debugger = debugger; }

	/** True when the game supports the given feature. */
	virtual bool hasFeature(int feature) const { return false; }

	/**
	 * The features a game can have.
	 *
	 * The framework's EngineFeature enum had a dozen entries for the
	 * launcher's benefit. The game uses two of them.
	 */
	enum EngineFeature {
		kSupportsSubtitleOptions = 0,
		kSupportsReturnToLauncher
	};

	/**
	 * True when the game may load a savegame now.
	 *
	 * @param msg  receives the reason when it may not
	 */
	virtual bool canLoadGameStateCurrently(U32String *msg = nullptr) { return true; }

	/**
	 * True when the game may save a game now.
	 *
	 * @param msg  receives the reason when it may not
	 */
	virtual bool canSaveGameStateCurrently(U32String *msg = nullptr) { return true; }

	/** The save slot the automatic savegame goes to. */
	virtual int getAutosaveSlot() const { return 999; }

	/** Load the savegame in the given slot. */
	virtual Error loadGameState(int slot) = 0;

	/** Save the game into the given slot. */
	virtual Error saveGameState(int slot, const String &desc, bool isAutosave = false) = 0;

	/** Push an event into the input queue. */
	void pushEvent(const Event &evt);

	/** Take the next pending event. */
	bool pollEvent(Event &evt);

	/** The input queue of the host. */
	EventManager *eventManager() const { return _eventMan; }

	/**
	 * True when the game has been asked to stop.
	 *
	 * The game asks this in its loops, and the host asks it when the
	 * player closes the window.
	 */
	bool shouldQuit() const;

	/** Ask the game to stop. */
	void quitGame();

	/** Pause the game. The nesting is counted, as upstream did. */
	virtual void pauseEngineIntern(bool pause);

	/** Apply the sound settings to the host. */
	virtual void syncSoundSettings();

	/** The number of times the game has been paused. */
	int pauseLevel() const { return _pauseLevel; }

protected:
	/** The flags of the running game. */
	GameFlags _flags;

	/** The host the game runs on. */
	Host *_host = nullptr;

	/** The debugger of the game, or null. */
	class Kyra::Debugger *_debugger = nullptr;

	/** The input queue of the host. */
	EventManager *_eventMan = nullptr;

	/** The mixer of the host. */
	AudioMixer *_mixer = nullptr;

	/** The name of the game, for save files and for the log. */
	String _targetName;

	/** The pause level: 0 means running. */
	int _pauseLevel = 0;

	/** The time the game was started. */
	uint32_t _engineStartTime = 0;
};

} // namespace lol

#endif // LOLCORE_GAME_H
