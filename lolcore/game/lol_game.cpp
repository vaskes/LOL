/*
 * lolcore — the game base class.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "game/lol_game.h"

namespace lol {

Game::Game(lol::Host *host, const GameFlags &flags) : _flags(flags), _host(host) {
	_eventMan = host ? host->eventManager() : nullptr;
	_mixer = host ? host->mixer() : nullptr;

	// The name of the target of the game: the save files carry it, and
	// without it the list of the saves is empty.
	_targetName = (flags.gameID == lol::kGameLol) ? "lol" : "game";
}

void Game::pushEvent(const Event &evt) {
	if (_host)
		_host->pushEvent(evt);
}

bool Game::pollEvent(Event &evt) {
	if (!_host)
		return false;
	return _host->pollEvent(evt);
}

bool Game::shouldQuit() const {
	return _eventMan ? _eventMan->shouldQuit() : false;
}

void Game::quitGame() {
	if (_eventMan)
		_eventMan->quitGame();
}

void Game::pauseEngineIntern(bool pause) {
	if (pause) {
		++_pauseLevel;
	} else {
		if (_pauseLevel > 0)
			--_pauseLevel;
	}
}

void Game::syncSoundSettings() {
	if (!_host)
		return;

	// The volumes live in the settings; the host applies them.
	std::string value;
	if (_host->getSetting("sfx_volume", value))
		_host->setVolume(0, atoi(value.c_str()));
	if (_host->getSetting("music_volume", value))
		_host->setVolume(1, atoi(value.c_str()));
	if (_host->getSetting("speech_volume", value))
		_host->setVolume(2, atoi(value.c_str()));
}

} // namespace lol
