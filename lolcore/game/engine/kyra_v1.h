/*
 * kyra_v1.h
 *
 * Extracted from the ScummVM Kyra engine into lolcore, our own project on
 * the LoL-specific code.
 *
 * The game code is the game's own: the LoL engine, its opcode interpreter,
 * its scenes, its resources, its scripts, its sequences, its sound and its
 * text. The framework it used to sit on is gone: the calls that reached
 * into ScummVM's common/, graphics/, audio/ and gui/ now reach our own
 * platform layer and our host interface.
 *
 * Original: ScummVM, engines/kyra/kyra_v1.h
 * Licence:  GPLv3, as ScummVM. See the ScummVM COPYRIGHT file.
 */
/* ScummVM - Graphic Adventure Engine
 *
 * ScummVM is the legal property of its developers, whose names
 * are too numerous to list here. Please refer to the COPYRIGHT
 * file distributed with this source distribution.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

#ifndef KYRA_KYRA_V1_H
#define KYRA_KYRA_V1_H

#include "game/lol_game.h"

#include "platform/lol_container.h"
#include "platform/lol_types.h"
#include "host/lol_host.h"
#include "platform/lol_container.h"
#include "platform/lol_types.h"
#include "platform/lol_types.h"

#include "host/lol_host.h"

#include "game/script/script.h"
#include "game/engine/item.h"

class KyraMetaEngine;

/**
 * This is the namespace of the Kyra engine.
 *
 * Status of this engine:
 *
 * The KYRA engine supports the following games by Westwood:
 * - Eye of the Beholder (fully supported)
 * - Eye of the Beholder II - The Legend of Darkmoon (fully supported)
 * - The Legend of Kyrandia (fully supported)
 * - The Legend of Kyrandia 2: Hand of Fate (fully supported)
 * - Lands of Lore: The Throne of Chaos (fully supported)
 * - The Legend of Kyrandia 3: Malcolm's Revenge (fully supported)
 *
 * There are various platform ports of the different games, almost all of
 * them are fully supported. We also offer legacy graphics modes like CGA
 * and EGA for games that originally supported this and also try to offer
 * all sound drivers that the originals had.
 * Some execeptions:
 * - The PC-98 version of Eye of the Beholder II is not yet supported.
 * - We don't support NES or Game Boy versions of Eye of the Beholder.
 *
 * The official translations of the games of which we are aware are mostly
 * supported. Some of the more rare versions (of which we don't even know
 * whether they are official or fan-translated) are missing. Unfortunately,
 * adding new languages is more complicated than just adding a detection
 * entry. It usually requires extra resources in the data of the engine and
 * sometimes even adjustments to the code. So it is almost impossible to
 * support translations without owning them.
 *
 * Apart from the official translations we also support an increasing number
 * of fan translations. If there is a request for a new fan translation we
 * might demand that the requesting person supplies the necessary resource
 * files of the engine.
 *
 */
#include "game/lol_compat.h"

namespace Kyra {

struct KeyCodeHash : public std::unary_function<lol::KeyCode, uint> {
	uint operator()(lol::KeyCode val) const { return (uint)val; }
};

// TODO: this is just the start of makeing the debug output of the kyra engine a bit more useable
// in the future we maybe merge some flags  and/or create new ones
enum DebugLevels {
	kDebugLevelScriptFuncs = 1, ///< debug level for o#_* functions
	kDebugLevelScript,			///< debug level for "EMCInterpreter" functions
	kDebugLevelSprites,			///< debug level for "Sprites" functions
	kDebugLevelScreen,			///< debug level for "Screen" functions
	kDebugLevelSound,			///< debug level for "Sound" functions
	kDebugLevelAnimator,		///< debug level for "ScreenAnimator" functions
	kDebugLevelMain,		 	///< debug level for common "KyraEngine(_v#)" functions && "TextDisplayer" functions
	kDebugLevelGUI,				///< debug level for "KyraEngine*" gui functions
	kDebugLevelSequence,		///< debug level for "SeqPlayer" functions
	kDebugLevelMovie,			///< debug level for movie specific funtions
	kDebugLevelTimer,			///< debug level for "TimerManager" functions
};

enum AudioResourceSet {
	kMusicIntro = 0,
	kMusicIngame,
	kMusicFinale
};

class Screen;
class Resource;
class Sound;
class TextDisplayer;
class StaticResource;
class TimerManager;
class Debugger;
class GUI;

struct Button;

class KyraEngine_v1 : public lol::Game {
public:
	// port shim (era form): public entry wrapper for the headless port main.
	lol::Error runGame() { return run(); }

friend class Debugger;
friend class ::KyraMetaEngine;
friend class GUI;
friend class GUI_v1;
friend class GUI_EoB;
friend class GUI_EoB_SegaCD;
friend class SoundMidiPC;		// For _eventMan
friend class TransferPartyWiz;	// For save state API
public:
	KyraEngine_v1(lol::Host *host, const lol::GameFlags &flags);
	~KyraEngine_v1() override;

	uint8 game() const { return _flags.gameID; }
	const lol::GameFlags &gameFlags() const { return _flags; }

	// access to Kyra specific functionallity
	Resource *resource() { return _res; }
	virtual Screen *screen() = 0;
	virtual TextDisplayer *text() { return _text; }
	virtual GUI *gui() const { return 0; }

	/**
	 * The composite of the scene of a movie: the pack of the PNGs holds the
	 * picture of the background of the scene with the frames of the movie
	 * over it.  The engine of the game of 1994 does not know it: the method
	 * is empty there.
	 */
	virtual void bindSceneComposite(int animIndex) { (void)animIndex; }

	/**
	 * The background of the scene: the bitmap of the game that the script of
	 * the scene loaded last.  The cinematics of the game load the background
	 * of the scene themselves (the opcode 0x02 of the TIM), and the engine of
	 * 1994 does not know it: the method is empty there.
	 *
	 * @param name  the name of the bitmap of the background
	 */
	virtual void setSceneBackground(const char *name) { (void)name; }

	/**
	 * The background of the scene of the level or of the cinematic that
	 * the engine knows at the moment: the empty string when there is none.
	 */
	virtual const char *sceneBackground() const { return ""; }
	Sound *sound() { return _sound; }
	StaticResource *staticres() { return _staticres; }
	TimerManager *timer() { return _timer; }

	uint32 tickLength() const { return _tickLength; }

	/**
	 * True when the game waits for the player.
	 *
	 * The runtime of the scripts in Lua stops a script that makes too many
	 * calls of the engine.  A script that waits for the player (the buttons
	 * of a dialogue) must not be stopped by that cap.
	 */
	bool waitingForInput() const { return _waitingForInput; }

	lol::Random _rnd;

	// input
	void setMousePos(int x, int y);
	lol::Point getMousePos();

	// config specific
	bool speechEnabled();
	bool textEnabled();

	enum kVolumeEntry {
		kVolumeMusic = 0,
		kVolumeSfx = 1,
		kVolumeSpeech = 2
	};

	// volume reaches per default from 2 to 97
	void setVolume(kVolumeEntry vol, uint8 value);
	uint8 getVolume(kVolumeEntry vol);

	void syncSoundSettings() override;

	// game flag handling
	int setGameFlag(int flag);
	int queryGameFlag(int flag) const;
	int resetGameFlag(int flag);

	// sound
	virtual void snd_playTheme(int file, int track);
	virtual void snd_playSoundEffect(int id, int volume=0xFF);
	virtual void snd_playWanderScoreViaMap(int command, int restart);
	virtual void snd_playVoiceFile(int id) = 0;
	virtual bool snd_voiceIsPlaying();
	virtual void snd_stopVoice();

	// delay functionallity
	virtual void delayUntil(uint32 timestamp, bool updateGameTimers = false, bool update = false, bool isMainLoop = false);
	virtual void delay(uint32 millis, bool update = false, bool isMainLoop = false);
	virtual void delayWithTicks(int ticks);

	/** Run the game: set it up, then let it run. */
	lol::Error run() override {
		lol::Error err;
		registerDefaultSettings();
		err = init();
		if (err.getCode() != lol::kNoError)
			return err;
		return go();
	}

protected:
	// Engine APIs
	virtual lol::Error init();
	virtual lol::Error go() = 0;

	bool hasFeature(int f) const override;
	void pauseEngineIntern(bool pause) override;

	// intern
	Resource *_res;
	Sound *_sound;

	/** The save files of the game. Owned by the host. */
	lol::SaveFileManager *_saveFileMan = nullptr;
	TextDisplayer *_text;
	StaticResource *_staticres;
	TimerManager *_timer;
	EMCInterpreter *_emc;

	// input
	void setupKeyMap();
	virtual void updateInput();
	/**
	 * A click on the frame of the wide field (wave W42.56): the stone band
	 * above and below the field of the game and the panel of the atlas on
	 * the right of it are not the screen of the game, and the click on them
	 * does not reach the game.  The panel of the atlas takes the click of
	 * its own button here (the button of the inventory and the map itself);
	 * the engine without such a panel does nothing.
	 */
	virtual void frameClicked(int x, int y, bool down) { (void)x; (void)y; (void)down; }
	/**
	 * A click of the field of the game (wave W42.57): the cells (0,0)-(319,199)
	 * of the wide field are the field of the game, and the click on them goes
	 * to the buttons of the game.  The engine of the panel of the backpack
	 * takes its own click here before the buttons see it: the click the
	 * method takes is consumed together with its release; the engine without
	 * such a panel does nothing.
	 */
	virtual bool interceptMouseDown(int x, int y, bool rightButton) { (void)x; (void)y; (void)rightButton; return false; }
	int checkInput(Button *buttonList, bool mainLoop = false, int eventFlag = 0x8000, bool updateEvents = true);
	void removeInputTop();

	int _mouseX, _mouseY;
	// The click of the field the engine of the panel of the backpack has taken
	// (wave W42.57): the release of the button is taken with it.
	bool _swallowLButtonUp;
	bool _swallowRButtonUp;

	// This is a somewhat hacky but probably least invasive way to move
	// the whole ingame screen output down a couple of lines for EOB SegaCD.
	void transposeScreenOutputY(int yAdd);
	int _transOffsY;

	struct Event {
		lol::Event event;
		bool causedSkip;

		Event() : event(), causedSkip(false) {}
		Event(lol::Event e) : event(std::move(e)), causedSkip(false) {}
		Event(lol::Event e, bool skip) : event(std::move(e)), causedSkip(skip) {}

		operator lol::Event() const { return event; }
	};
	lol::List<Event> _eventList;
	typedef lol::HashMap<lol::KeyCode, int16, KeyCodeHash> KeyMap;
	KeyMap _keyMap;
	bool _asciiCodeEvents;
	bool _kbEventSkip;

	// config specific
	virtual void registerDefaultSettings();
	virtual void readSettings();
	virtual void writeSettings();

	uint8 _configWalkspeed;

	int _configMusic;
	bool _configSounds;
	uint8 _configVoice;
	bool _configNullSound;

	lol::RenderMode _configRenderMode;

	// game speed
	virtual bool skipFlag() const;
	virtual void resetSkipFlag(bool removeEvent = true);

	uint16 _tickLength;
	uint16 _gameSpeed;

	// the game waits for the player
	bool _waitingForInput;
	void setWaitingForInput(bool waiting) { _waitingForInput = waiting; }

	// run
	int8 _deathHandler;

	// timer
	virtual void setupTimers() = 0;

	virtual void setWalkspeed(uint8 speed) = 0;

	// detection
	lol::GameFlags _flags;

	// opcode
	virtual void setupOpcodeTable() = 0;
	lol::Array<const Opcode *> _opcodes;

	int o1_queryGameFlag(EMCState *script);
	int o1_setGameFlag(EMCState *script);
	int o1_resetGameFlag(EMCState *script);
	int o1_getRand(EMCState *script);
	int o1_hideMouse(EMCState *script);
	int o1_showMouse(EMCState *script);
	int o1_setMousePos(EMCState *script);
	int o1_setHandItem(EMCState *script);
	int o1_removeHandItem(EMCState *script);
	int o1_getMouseState(EMCState *script);
	int o1_setDeathHandler(EMCState *script);
	int o1_playWanderScoreViaMap(EMCState *script);
	int o1_fillRect(EMCState *script);
	int o1_blockInWalkableRegion(EMCState *script);
	int o1_blockOutWalkableRegion(EMCState *script);
	int o1_playSoundEffect(EMCState *script);

	// script debug
#ifndef RELEASE_BUILD
	int16 emcSafeReadStack(EMCState *s, int x, int line, const char *file) {
		if (s->sp+x > EMCState::kStackLastEntry) {
			//assert(sp+x < kStackSize);
			warning("Invalid EMC stack read attempt from: '%s', line %d", file, line);
			return 0;
		}
		return s->stack[s->sp+x];
	}
#endif

	// items
	int _mouseState;

	virtual void setHandItem(Item item) = 0;
	virtual void removeHandItem() = 0;

	// game flags
	uint8 _flagsTable[100]; // TODO: check this value

	// sound
	lol::SoundHandle _speechHandle;

	int _curMusicTheme;
	int _curSfxFile;
	int16 _lastMusicCommand;

	const int8 *_trackMap;
	int _trackMapSize;

	bool _preventScriptSfx;

	virtual int convertVolumeToMixer(int value);
	virtual int convertVolumeFromMixer(int value);

	// pathfinder
	virtual int findWay(int x, int y, int toX, int toY, int *moveTable, int moveTableSize);
	int findSubPath(int x, int y, int toX, int toY, int *moveTable, int start, int end);
	int getFacingFromPointToPoint(int x, int y, int toX, int toY);
	int getOppositeFacingDirection(int dir);
	void changePosTowardsFacing(int &x, int &y, int facing);
	int getMoveTableSize(int *moveTable);
	virtual bool lineIsPassable(int x, int y) = 0;

	static const int8 _addXPosTable[];
	static const int8 _addYPosTable[];

	// Character

	static const int8 _charAddXPosTable[];
	static const int8 _charAddYPosTable[];

	// save/load
	int _gameToLoad;

	bool _isSaveAllowed;


	const char *getSavegameFilename(int num);
	lol::String _savegameFilename;
	static lol::String getSavegameFilename(const lol::String &target, int num);
	bool saveFileLoadable(int slot);

	struct SaveHeader {
		lol::String description;
		uint32 version;
		byte gameID;
		uint32 flags;

		bool originalSave;  // savegame from original interpreter
		bool oldHeader;     // old scummvm save header
		bool jsonSave;      // savegame of the port: a JSON document

		lol::Surface *thumbnail;

		TimeDate timeDate;
		uint32 totalPlaySecs;
	};

	enum ReadSaveHeaderError {
		kRSHENoError = 0,
		kRSHEInvalidType = 1,
		kRSHEInvalidVersion = 2,
		kRSHEIoError = 3
	};

	WARN_UNUSED_RESULT static ReadSaveHeaderError readSaveHeader(lol::ReadStream *file, SaveHeader &header, bool skipThumbnail = true);

	void loadGameStateCheck(int slot);
	lol::Error loadGameState(int slot) override = 0;
	lol::Error saveGameState(int slot, const lol::String &desc, bool isAutosave = false) override {
		return saveGameStateIntern(slot, desc.c_str(), 0);
	}
	virtual lol::Error saveGameStateIntern(int slot, const char *saveName, const lol::Surface *thumbnail) = 0;

	lol::ReadStream *openSaveForReading(const char *filename, SaveHeader &header, bool checkID = true);
	lol::OutSaveFile *openSaveForWriting(const char *filename, const char *saveName, const lol::Surface *thumbnail) const;

	// TODO: Consider moving this to Screen
	virtual lol::Surface *generateSaveThumbnail() const { return 0; }

	// Officially used in EOB SegaCD (appears in the final stats), but we also use this for the savegame metadata for all games.
	void updatePlayTimer();
	void restartPlayTimerAt(uint32 totalPlaySecs);
	void pausePlayTimer(bool pause);

	uint32 _lastSecTick;
	uint32 _lastSecTickAtPauseStart;
	uint32 _totalPlaySecs;
};

} // End of namespace Kyra

#endif
