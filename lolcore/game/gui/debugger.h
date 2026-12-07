/*
 * gui/debugger.h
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
 * Original: ScummVM, engines/kyra/gui/debugger.h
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

#ifndef KYRA_DEBUGGER_H
#define KYRA_DEBUGGER_H

#include "host/lol_debugger.h"

#include "game/lol_compat.h"

namespace Kyra {

class KyraEngine_v1;

class Debugger : public ::lol::Debugger {
public:
	Debugger(KyraEngine_v1 *vm);

	virtual void initialize();

protected:
	KyraEngine_v1 *_vm;

	bool cmdExit(int argc, const char **argv);
	bool cmdSetScreenDebug(int argc, const char **argv);
	bool cmdLoadPalette(int argc, const char **argv);
	bool cmdShowFacings(int argc, const char **argv);
	bool cmdGameSpeed(int argc, const char **argv);
	bool cmdListFlags(int argc, const char **argv);
	bool cmdToggleFlag(int argc, const char **argv);
	bool cmdQueryFlag(int argc, const char **argv);
	bool cmdListTimers(int argc, const char **argv);
	bool cmdSetTimerCountdown(int argc, const char **argv);
};


#ifdef ENABLE_LOL
class LoLEngine;

class Debugger_LoL : public Debugger {
public:
	Debugger_LoL(LoLEngine *vm);

protected:
	LoLEngine *_vm;
};
#endif // ENABLE_LOL



} // End of namespace Kyra

#endif
