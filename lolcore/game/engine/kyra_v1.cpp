/*
 * engine/kyra_v1.cpp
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
 * Original: ScummVM, engines/kyra/engine/kyra_v1.cpp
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

#include "game/engine/kyra_v1.h"
#include "game/graphics/screen.h"
#include "game/resource/resource.h"
#include "game/engine/timer.h"
#include "game/gui/debugger.h"
#include "game/sound/sound_driver.h"

#include "data/lol_settings.h"
#include "platform/lol_types.h"
#include "host/lol_host.h"

namespace Kyra {

KyraEngine_v1::KyraEngine_v1(lol::Host *host, const GameFlags &flags)
	: lol::Game(host, flags), _flags(flags), _rnd("kyra") {
	_res = nullptr;
	_sound = nullptr;
	_saveFileMan = _host ? _host->saveFileManager() : nullptr;
	_text = nullptr;
	_staticres = nullptr;
	_timer = nullptr;
	_emc = nullptr;

	_configRenderMode = lol::kRenderDefault;
	_configNullSound = false;

	if (_flags.platform == lol::kPlatformAmiga)
		_gameSpeed = 50;
	else
		_gameSpeed = 60;
	_tickLength = (uint8)(1000.0 / _gameSpeed);
	_waitingForInput = false;

	_trackMap = nullptr;
	_trackMapSize = 0;
	_lastMusicCommand = -1;
	_curSfxFile = _curMusicTheme = -1;
	_preventScriptSfx = false;

	_gameToLoad = -1;

	_mouseState = -1;
	_deathHandler = -1;

	memset(_flagsTable, 0, sizeof(_flagsTable));

	_isSaveAllowed = false;
	_totalPlaySecs = _lastSecTick = _lastSecTickAtPauseStart = 0;

	_mouseX = _mouseY = 0;
	_transOffsY = 0;
	_swallowLButtonUp = _swallowRButtonUp = false;
	_asciiCodeEvents = _kbEventSkip = false;

	_configMusic = 0;
	_configSounds = false;
	_configVoice = _configWalkspeed = 0;
}

bool KyraEngine_v1::hasFeature(int f) const {
	// The features the game has: it may be left at any time, and the
	// subtitles are a setting of the game.
	return f == kSupportsReturnToLauncher || f == kSupportsSubtitleOptions;
}

void KyraEngine_v1::pauseEngineIntern(bool pause) {
	lol::Game::pauseEngineIntern(pause);
	if (_sound)
		_sound->pause(pause);
	if (_timer)
		_timer->pause(pause);
	pausePlayTimer(pause);
}

lol::Error KyraEngine_v1::init() {
	// Setup mixer
	syncSoundSettings();

	if (!_flags.useDigSound) {
		// The framework picked a driver per platform and per sound card.
		// This project plays one game on one platform, and it plays its
		// sounds through the mixer of the host, so one driver is enough.
		_sound = new SoundDriver(this, _mixer);
	}

	if (_sound)
		_sound->updateVolumeSettings();

	if (lol::Settings::hasKey("render_mode"))
		_configRenderMode = lol::parseRenderMode(lol::Settings::get("render_mode"));

	_res = new Resource(this);
	assert(_res);
	_res->reset();

	_staticres = new StaticResource(this);
	assert(_staticres);
	if (!_staticres->init()) {
		// The tables of the engine are not there.  The run stops here:
		// the engine goes on without them and dies on the first null
		// pointer, far away from the reason.
		error("_staticres->init() failed");
		return lol::Error(lol::kFileNotFound,
		                  "the file of the tables of the engine is missing");
	}
	assert(screen());
	if (!screen()->init())
		error("screen()->init() failed");
	_timer = new TimerManager(this, _host);
	assert(_timer);
	setupTimers();
	_emc = new EMCInterpreter(this);
	assert(_emc);

	setupOpcodeTable();
	readSettings();

	if (lol::Settings::hasKey("save_slot")) {
		_gameToLoad = lol::Settings::getInt("save_slot");
		if (!saveFileLoadable(_gameToLoad))
			_gameToLoad = -1;
	}

	setupKeyMap();

	return lol::kNoError;
}

KyraEngine_v1::~KyraEngine_v1() {
	for (lol::Array<const Opcode *>::iterator i = _opcodes.begin(); i != _opcodes.end(); ++i)
		delete *i;
	_opcodes.clear();
	_keyMap.clear();

	delete _res;
	delete _staticres;
	delete _sound;
	delete _text;
	delete _timer;
	delete _emc;
}

lol::Point KyraEngine_v1::getMousePos() {
	lol::Point mouse = eventManager()->getMousePos();
	mouse.y -= -_transOffsY;

	if (_flags.useHiRes) {
		mouse.x >>= 1;
		mouse.y >>= 1;
	}

	// The wide field (wave W42.55): the panel of the atlas on the right of
	// the field of the game and the stone band above and below it are not
	// the screen of the game.  The mouse of the game stays at the edge of
	// the field of the game while the mouse of the player is on the frame.
	if (screen()->isOutOfGame(mouse.x, mouse.y)) {
		if (mouse.x < 0)
			mouse.x = 0;
		else if (mouse.x >= Screen::SCREEN_W)
			mouse.x = Screen::SCREEN_W - 1;
		if (mouse.y < 0)
			mouse.y = 0;
		else if (mouse.y >= screen()->gameHeight())
			mouse.y = screen()->gameHeight() - 1;
	}

	return mouse;
}

void KyraEngine_v1::setMousePos(int x, int y) {
	if (_flags.useHiRes) {
		x <<= 1;
		y <<= 1;
	}
	_host->warpMouse(x, y);

	// Feed the event manager an artficial mouse move event, since warpMouse() won't generate one.
	// From the warpMouse comments I gather that this behavior is intentional due to requirements of
	// the SCUMM engine. In KYRA we need to get the same coordinates from _eventMan->getMousePos()
	// that we send via warpMouse(). We have script situations in Kyra (like the Alchemists' crystals
	// scene) where a new mouse cursor position is set and then immediately read. This function would
	// then get wrong coordinates.
	lol::Event event;
	event.type = lol::kEventMouseMove;
	event.mouse.x = x;
	event.mouse.y = y;
	eventManager()->pushEvent(event);
	updateInput();
}

int KyraEngine_v1::checkInput(Button *buttonList, bool mainLoop, int eventFlag, bool updateEvents) {
	_isSaveAllowed = mainLoop;
	if (updateEvents)
		updateInput();
	_isSaveAllowed = false;

	int keys = 0;
	int8 mouseWheel = 0;

	while (!_eventList.empty()) {
		lol::Event event = *_eventList.begin();
		bool breakLoop = false;

		switch (event.type) {
		case lol::kEventKeyDown:
			if (event.kbd.keycode >= lol::kKey1 && event.kbd.keycode <= lol::kKey9 &&
			        (event.kbd.hasFlags(lol::kKeyCtrl) || event.kbd.hasFlags(lol::kKeyAlt)) && mainLoop) {
				int saveLoadSlot = 9 - (event.kbd.keycode - lol::kKey0) + 990;

				if (event.kbd.hasFlags(lol::kKeyCtrl)) {
					if (saveFileLoadable(saveLoadSlot))
						loadGameStateCheck(saveLoadSlot);
					_eventList.clear();
					breakLoop = true;
				} else {
					char savegameName[14];
					lol::sprintf_s(savegameName, sizeof(savegameName), "Quicksave %d", event.kbd.keycode - lol::kKey0);
					saveGameStateIntern(saveLoadSlot, savegameName, nullptr);
				}
			} else if (event.kbd.hasFlags(lol::kKeyCtrl)) {
				if (event.kbd.keycode == lol::kKeyQ) {
					quitGame();
				}
			} else {
				KeyMap::const_iterator keycode = _keyMap.find(event.kbd.keycode);
				if (_asciiCodeEvents) {
					keys = event.kbd.ascii;
				} else if (keycode != _keyMap.end()) {
					keys = keycode->second;
					if (event.kbd.flags & lol::kKeyShift)
						keys |= 0x100;
				} else {
					keys = 0;
				}

				// When we got a keypress, which we might need to handle,
				// break the event loop and pass it to GUI code.
				if (keys)
					breakLoop = true;
			}
			break;

		case lol::kEventMouseDown:
		case lol::kEventMouseUp: {
			_mouseX = event.mouse.x;
			_mouseY = event.mouse.y - _transOffsY;
			if (_flags.useHiRes) {
				_mouseX >>= 1;
				_mouseY >>= 1;
			}
			keys = (event.type == lol::kEventMouseDown ? 199 : (200 | 0x800));
			breakLoop = true;
			} break;

		case lol::kEventRightMouseDown:
		case lol::kEventRightMouseUp: {
			_mouseX = event.mouse.x;
			_mouseY = event.mouse.y - _transOffsY;
			if (_flags.useHiRes) {
				_mouseX >>= 1;
				_mouseY >>= 1;
			}
			keys = (event.type == lol::kEventRightMouseDown ? 201 : (202 | 0x800));
			breakLoop = true;
			} break;

		case lol::kEventMiddleMouseDown:
		case lol::kEventMiddleMouseUp:
			// The middle button of the mouse is not a button of the game of
			// 1994: the game does not know it, and it does nothing.
			break;

		case lol::kEventWheelUp:
			mouseWheel = -1;
			break;

		case lol::kEventWheelDown:
			mouseWheel = 1;
			break;

		default:
			break;
		}

		if (breakLoop)
			break;

		_eventList.erase(_eventList.begin());
	}

	GUI *guiInstance = gui();
	if (guiInstance) {
		if (keys)
			return guiInstance->processButtonList(buttonList, keys | eventFlag, mouseWheel);
		else
			return guiInstance->processButtonList(buttonList, 0, mouseWheel);
	} else {
		return keys;
	}
}

void KyraEngine_v1::setupKeyMap() {
	struct KeyCodeMapEntry {
		lol::KeyCode kcKey;
		int16 kcDOS;
		int16 kcPC98;
		int16 kcFMTowns;
	};

#define UNKNOWN_KEYCODE -1
	static const KeyCodeMapEntry keys[] = {
		{ lol::kKeySpace, 61, 53, 32 },
		{ lol::kKeyReturn, 43, 29, 13 },
		{ lol::kKeyUp, 96, 68, 30 },
		{ lol::kKeyKp8, 96, 68, 30 },
		{ lol::kKeyRight, 102, 73, 28 },
		{ lol::kKeyKp6, 102, 73, 28 },
		{ lol::kKeyDown, 98, 76, 31 },
		{ lol::kKeyKp2, 98, 76, 31 },
		{ lol::kKeyKp5, 97, 72, UNKNOWN_KEYCODE },
		{ lol::kKeyLeft, 92, 71, 29 },
		{ lol::kKeyKp4, 92, 71, 29 },
		{ lol::kKeyHome, 91, 67, 127 },
		{ lol::kKeyKp7, 91, 67, 127 },
		{ lol::kKeyPageUp, 101, 69, 18 },
		{ lol::kKeyKp9, 101, 69, 18 },
		{ lol::kKeyEnd, 93, UNKNOWN_KEYCODE, UNKNOWN_KEYCODE },
		{ lol::kKeyKp1, 93, UNKNOWN_KEYCODE, UNKNOWN_KEYCODE },
		{ lol::kKeyPageDown, 103, UNKNOWN_KEYCODE, UNKNOWN_KEYCODE },
		{ lol::kKeyKp3, 103, UNKNOWN_KEYCODE, UNKNOWN_KEYCODE },
		{ lol::kKeyF1, 112, 99, 93 },
		{ lol::kKeyF2, 113, 100, 94 },
		{ lol::kKeyF3, 114, 101, 95 },
		{ lol::kKeyF4, 115, 102, 96 },
		{ lol::kKeyF5, 116, 103, 97 },
		{ lol::kKeyF6, 117, 104, 98 },
		{ lol::kKeyTab, 16, 16, 16 },
		{ lol::kKeyA, 31, 31, UNKNOWN_KEYCODE },
		{ lol::kKeyB, 50, 50, 66 },
		{ lol::kKeyC, 48, 48, 67 },
		{ lol::kKeyD, 33, 33, 68 },
		{ lol::kKeyE, 19, 19, UNKNOWN_KEYCODE },
		{ lol::kKeyF, 34, 34, 70 },
		{ lol::kKeyI, 24, 24, 24 },
		{ lol::kKeyK, 38, 38, 75 },
		{ lol::kKeyM, 52, 52, 77 },
		{ lol::kKeyN, 51, 51, UNKNOWN_KEYCODE },
		{ lol::kKeyO, 25, 25, 79 },
		{ lol::kKeyP, 26, 26, 80 },
		{ lol::kKeyR, 20, 20, 82 },
		{ lol::kKeyS, 32, 32, UNKNOWN_KEYCODE },
		{ lol::kKeyW, 18, 18, UNKNOWN_KEYCODE },
		{ lol::kKeyY, 22, 22, UNKNOWN_KEYCODE },
		{ lol::kKeyZ, 46, 46, UNKNOWN_KEYCODE },
		{ lol::kKey0, UNKNOWN_KEYCODE, UNKNOWN_KEYCODE, 48 },
		{ lol::kKey1, 2, UNKNOWN_KEYCODE, 49 },
		{ lol::kKey2, 3, UNKNOWN_KEYCODE, 50 },
		{ lol::kKey3, 4, UNKNOWN_KEYCODE, 51 },
		{ lol::kKey4, 5, UNKNOWN_KEYCODE, 52 },
		{ lol::kKey5, 6, UNKNOWN_KEYCODE, 53 },
		{ lol::kKey6, 7, UNKNOWN_KEYCODE, 54 },
		{ lol::kKey7, 8, UNKNOWN_KEYCODE, 55 },
		{ lol::kKeySlash, 55, 55, 47 },
		{ lol::kKeyEscape, 110, 1, 27 },
		{ lol::kKeyMinus, 12, UNKNOWN_KEYCODE, 45 },
		{ lol::kKeyKpMinus, 105, UNKNOWN_KEYCODE, 45 },
		{ lol::kKeyPlus, 13, UNKNOWN_KEYCODE, 43 },
		{ lol::kKeyKpPlus, 106, UNKNOWN_KEYCODE, 43 },

		// Multiple mappings for the keys to the right of the 'M' key,
		// since these are different for QWERTZ, QWERTY and AZERTY keyboards.
		// QWERTZ
		{ lol::kKeyComma, 53, UNKNOWN_KEYCODE, 60 },
		{ lol::kKeyPeriod, 54, UNKNOWN_KEYCODE, 62 },
		// AZERTY
		{ lol::kKeySemicolon, 53, UNKNOWN_KEYCODE, 60 },
		{ lol::kKeyColon, 54, UNKNOWN_KEYCODE, 62 },
		// QWERTY
		{ lol::kKeyLess, 53, UNKNOWN_KEYCODE, 60 },
		{ lol::kKeyGreater, 54, UNKNOWN_KEYCODE, 62 }
	};
#undef UNKNOWN_KEYCODE

	_keyMap.clear();

	// If we have an engine that wants ASCII codes instead of key codes, we can skip the setup of the key map.
	// In that case we simply return the ASCII codes from the event manager. At least until I know better I
	// trust that the ASCII codes we get from our event manager are the same identical codes. If that assumption
	// turns out to be wrong I can still implement the original conversion method...
	if (_asciiCodeEvents)
		return;

	for (int i = 0; i < ARRAYSIZE(keys); i++)
		_keyMap[keys[i].kcKey] = (_flags.gameID != lol::kGameEob1 && _flags.gameID != lol::kGameEob2 && _flags.platform == lol::kPlatformPC98) ? keys[i].kcPC98 : ((_flags.platform == lol::kPlatformFMTowns) ? keys[i].kcFMTowns : keys[i].kcDOS);
}

void KyraEngine_v1::updateInput() {
	lol::Event event;

	bool updateScreen = false;

	while (eventManager()->pollEvent(event)) {
		switch (event.type) {
		case lol::kEventKeyDown:
			if (event.kbd.keycode == lol::kKeyPeriod || event.kbd.keycode == lol::kKeyEscape ||
			        event.kbd.keycode == lol::kKeySpace || event.kbd.keycode == lol::kKeyReturn ||
			        event.kbd.keycode == lol::kKeyUp || event.kbd.keycode == lol::kKeyRight ||
			        event.kbd.keycode == lol::kKeyDown || event.kbd.keycode == lol::kKeyLeft)
				_eventList.push_back(Event(event, true));
			else if (event.kbd.keycode == lol::kKeyQ && event.kbd.hasFlags(lol::kKeyCtrl))
				quitGame();
			else
				_eventList.push_back(Event(event, _kbEventSkip));
			break;

		case lol::kEventMouseDown:
		case lol::kEventRightMouseDown:
		case lol::kEventMiddleMouseDown:
			// The wide field (wave W42.55): the frame of the field (the
			// panel of the atlas and the stone band) is not the screen of
			// the game, and the click on it does not reach the game.  The
			// panel of the atlas takes the click of its own button itself
			// (wave W42.56).
			if (screen()->isOutOfGame(event.mouse.x, event.mouse.y)) {
				if (event.type == lol::kEventMouseDown)
					frameClicked(event.mouse.x, event.mouse.y, true);
				break;
			}
			// The field of the game (wave W42.57): the panel of the backpack of
			// the frame takes its own click before the buttons of the game see
			// it, and the release of the button is taken with it.
			if (event.type == lol::kEventMouseDown || event.type == lol::kEventRightMouseDown) {
				const bool right = (event.type == lol::kEventRightMouseDown);
				if (interceptMouseDown(event.mouse.x, event.mouse.y - _transOffsY, right)) {
					if (right)
						_swallowRButtonUp = true;
					else
						_swallowLButtonUp = true;
					break;
				}
			}
			_eventList.push_back(Event(event, true));
			break;

		case lol::kEventMouseMove:
			if (screen()->isMouseVisible())
				updateScreen = true;
			break;

		case lol::kEventMouseUp:
		case lol::kEventRightMouseUp:
		case lol::kEventMiddleMouseUp:
			// The release of the click the panel of the backpack has taken
			// (wave W42.57) is taken with it.
			if (event.type == lol::kEventMouseUp && _swallowLButtonUp) {
				_swallowLButtonUp = false;
				break;
			}
			if (event.type == lol::kEventRightMouseUp && _swallowRButtonUp) {
				_swallowRButtonUp = false;
				break;
			}
			// The wide field (wave W42.55): the release of the button on
			// the frame does not reach the game either.  The panel of the
			// atlas sees the release of its own button (wave W42.56).
			if (screen()->isOutOfGame(event.mouse.x, event.mouse.y)) {
				if (event.type == lol::kEventMouseUp)
					frameClicked(event.mouse.x, event.mouse.y, false);
				break;
			}
			_eventList.push_back(event);
			break;

		case lol::kEventWheelUp:
		case lol::kEventWheelDown:
			_eventList.push_back(event);
			break;

		default:
			break;
		}
	}

	screen()->updateBackendScreen(updateScreen);
}

void KyraEngine_v1::removeInputTop() {
	if (!_eventList.empty())
		_eventList.erase(_eventList.begin());
}

void KyraEngine_v1::transposeScreenOutputY(int yAdd) {
	_transOffsY = yAdd;
	screen()->transposeScreenOutputY(yAdd);
}

bool KyraEngine_v1::skipFlag() const {
	for (lol::List<Event>::const_iterator i = _eventList.begin(); i != _eventList.end(); ++i) {
		if (i->causedSkip)
			return true;
	}
	return false;
}

void KyraEngine_v1::resetSkipFlag(bool removeEvent) {
	for (lol::List<Event>::iterator i = _eventList.begin(); i != _eventList.end(); ++i) {
		if (i->causedSkip) {
			if (removeEvent)
				_eventList.erase(i);
			else
				i->causedSkip = false;
			return;
		}
	}
}

int KyraEngine_v1::setGameFlag(int flag) {
	assert((flag >> 3) >= 0 && (flag >> 3) <= ARRAYSIZE(_flagsTable));
	_flagsTable[flag >> 3] |= (1 << (flag & 7));
	return 1;
}

int KyraEngine_v1::queryGameFlag(int flag) const {
	assert((flag >> 3) >= 0 && (flag >> 3) <= ARRAYSIZE(_flagsTable));
	return ((_flagsTable[flag >> 3] >> (flag & 7)) & 1);
}

int KyraEngine_v1::resetGameFlag(int flag) {
	assert((flag >> 3) >= 0 && (flag >> 3) <= ARRAYSIZE(_flagsTable));
	_flagsTable[flag >> 3] &= ~(1 << (flag & 7));
	return 0;
}

void KyraEngine_v1::delayUntil(uint32 timestamp, bool updateTimers, bool update, bool isMainLoop) {
	const uint32 curTime = _host->getMillis();
	if (curTime > timestamp)
		return;

	uint32 del = timestamp - curTime;
	while (del && !shouldQuit()) {
		uint32 step = MIN<uint32>(del, _tickLength);
		delay(step, update, isMainLoop);
		del -= step;
	}
}

void KyraEngine_v1::delay(uint32 amount, bool update, bool isMainLoop) {
	_host->delayMillis(amount);
}

void KyraEngine_v1::delayWithTicks(int ticks) {
	delay(ticks * _tickLength);
}

void KyraEngine_v1::registerDefaultSettings() {
	if (_flags.platform == lol::kPlatformFMTowns)
		lol::Settings::registerDefault("cdaudio", true);
	else if (_flags.platform == lol::kPlatformMacintosh)
		lol::Settings::registerDefault("hqmusic", true);
	// The talkie edition speaks its lines out loud and shows them as
	// subtitles at the same time. A host that does not set the option
	// itself gets the subtitles of the game.
	if (_flags.isTalkie)
		lol::Settings::registerDefault("subtitles", true);
	if (_flags.fanLang != lol::kLanguageInvalid) {
		// HACK/WORKAROUND: Since we can't use registerDefault here to overwrite
		// the global subtitles settings, we're using this hack to enable subtitles
		// for fan translations
		if (!lol::Settings::hasKey("subtitles"))
			lol::Settings::setBool("subtitles", true);
	}
}

void KyraEngine_v1::readSettings() {
	_configWalkspeed = lol::Settings::getInt("walkspeed");
	_configMusic = 0;

	if (!lol::Settings::getBool("music_mute")) {
		if (_flags.platform == lol::kPlatformFMTowns)
			_configMusic = lol::Settings::getBool("cdaudio") ? 2 : 1;
		else if (_flags.platform == lol::kPlatformMacintosh)
			_configMusic = lol::Settings::getBool("hqmusic") ? 1 : 2;
		else
			_configMusic = 1;
	}
	_configSounds = lol::Settings::getBool("sfx_mute") ? 0 : 1;

	if (_sound) {
		_sound->enableMusic(_configNullSound ? false : _configMusic);
		_sound->enableSFX(_configNullSound ? false : _configSounds);
	}

	bool speechMute = lol::Settings::getBool("speech_mute");
	bool subtitles = lol::Settings::getBool("subtitles");

	if (!_configNullSound && !speechMute && subtitles)
		_configVoice = 2;   // Voice & Text
	else if (!_configNullSound && !speechMute && !subtitles)
		_configVoice = 1;   // Voice only
	else
		_configVoice = 0;   // Text only

	setWalkspeed(_configWalkspeed);
}

void KyraEngine_v1::writeSettings() {
	bool speechMute, subtitles;

	lol::Settings::setInt("walkspeed", _configWalkspeed);
	lol::Settings::setBool("music_mute", _configMusic == 0);
	if (_flags.platform == lol::kPlatformFMTowns)
		lol::Settings::setBool("cdaudio", _configMusic == 2);
	else if (_flags.platform == lol::kPlatformMacintosh)
		lol::Settings::setBool("hqmusic", _configMusic == 1);
	lol::Settings::setBool("sfx_mute", _configSounds == 0);

	switch (_configVoice) {
	case 0:     // Text only
		speechMute = true;
		subtitles = true;
		break;
	case 1:     // Voice only
		speechMute = false;
		subtitles = false;
		break;
	default:    // Voice & Text
		speechMute = false;
		subtitles = true;
	}

	if (_sound) {
		if (!_configMusic)
			_sound->beginFadeOut();
		_sound->enableMusic(_configNullSound ? false : _configMusic);
		_sound->enableSFX(_configNullSound ? false : _configSounds);
	}

	lol::Settings::setBool("speech_mute", speechMute);
	lol::Settings::setBool("subtitles", subtitles);

	lol::Settings::flushToDisk();
}

bool KyraEngine_v1::speechEnabled() {
	return _flags.isTalkie && (_configVoice == 1 || _configVoice == 2);
}

bool KyraEngine_v1::textEnabled() {
	return !_flags.isTalkie || (_configVoice == 0 || _configVoice == 2);
}

int KyraEngine_v1::convertVolumeToMixer(int value) {
	value -= 2;
	return (value * lol::AudioMixer::kMaxMixerVolume) / 95;
}

int KyraEngine_v1::convertVolumeFromMixer(int value) {
	return (value * 95) / lol::AudioMixer::kMaxMixerVolume + 2;
}

void KyraEngine_v1::setVolume(kVolumeEntry vol, uint8 value) {
	switch (vol) {
	case kVolumeMusic:
		lol::Settings::setInt("music_volume", convertVolumeToMixer(value));
		break;

	case kVolumeSfx:
		lol::Settings::setInt("sfx_volume", convertVolumeToMixer(value));
		break;

	case kVolumeSpeech:
		lol::Settings::setInt("speech_volume", convertVolumeToMixer(value));
		break;

	default:
		break;
	}

	// Resetup mixer
	_mixer->setVolumeForSoundType(lol::AudioMixer::kSFXSoundType, lol::Settings::getInt("sfx_volume"));
	_mixer->setVolumeForSoundType(lol::AudioMixer::kMusicSoundType, lol::Settings::getInt("music_volume"));
	_mixer->setVolumeForSoundType(lol::AudioMixer::kSpeechSoundType, lol::Settings::getInt("speech_volume"));
	if (_sound)
		_sound->updateVolumeSettings();
}

uint8 KyraEngine_v1::getVolume(kVolumeEntry vol) {
	switch (vol) {
	case kVolumeMusic:
		return convertVolumeFromMixer(lol::Settings::getInt("music_volume"));

	case kVolumeSfx:
		return convertVolumeFromMixer(lol::Settings::getInt("sfx_volume"));

	case kVolumeSpeech:
		if (speechEnabled())
			return convertVolumeFromMixer(lol::Settings::getInt("speech_volume"));
		else
			return 2;
		break;

	default:
		break;
	}

	return 2;
}

void KyraEngine_v1::syncSoundSettings() {
	lol::Game::syncSoundSettings();

	// We need to use this here to allow the subtitle options to be changed
	// through the GMM's options dialog.
	readSettings();

	if (_sound)
		_sound->updateVolumeSettings();
}

void KyraEngine_v1::updatePlayTimer() {
	uint32 curTime = _host->getMillis();
	while (_lastSecTick + 1000 <= curTime) {
		_lastSecTick += 1000;
		_totalPlaySecs++;
	}
}

void KyraEngine_v1::restartPlayTimerAt(uint32 totalPlaySecs) {
	_lastSecTick = _host->getMillis();
	_totalPlaySecs = totalPlaySecs;
}

void KyraEngine_v1::pausePlayTimer(bool pause) {
	if (pause)
		_lastSecTickAtPauseStart = _lastSecTick;
	else
		_lastSecTick += (_host->getMillis() - _lastSecTickAtPauseStart);
}

} // End of namespace Kyra
