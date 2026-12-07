/*
 * engine/timer.h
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
 * Original: ScummVM, engines/kyra/engine/timer.h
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

#ifndef KYRA_TIMER_H
#define KYRA_TIMER_H

#include "game/engine/kyra_v1.h"

#include "platform/lol_container.h"
#include "platform/lol_stream.h"
#include "platform/lol_util.h"

#include "game/lol_compat.h"

namespace Kyra {

typedef lol::Functor1<int, void> TimerFunc;

struct TimerEntry {
	uint8 id;
	int32 countdown;
	int8 enabled;

	int32 lastUpdate;
	uint32 nextRun;

	TimerFunc *func;

	uint32 pauseStartTime;
};

class TimerManager {
public:
	TimerManager(KyraEngine_v1 *vm, lol::Host *sys) : _vm(vm), _host(sys), _timers(), _nextRun(0), _isPaused(0), _pauseStart(0) {}
	~TimerManager() { reset(); }

	void pause(bool p);

	void reset();

	void addTimer(uint8 id, TimerFunc *func, int countdown, bool enabled);

	int count() const { return _timers.size(); }

	void update();

	void resetNextRun();

	void setCountdown(uint8 id, int32 countdown);
	void setDelay(uint8 id, int32 countdown);
	int32 getDelay(uint8 id) const;
	void setNextRun(uint8 id, uint32 nextRun);
	uint32 getNextRun(uint8 id) const;

	void pauseSingleTimer(uint8 id, bool p);

	bool isEnabled(uint8 id) const;
	void enable(uint8 id);
	void disable(uint8 id);

	void loadDataFromFile(lol::ReadStream &file, int version);
	void saveDataToFile(lol::WriteStream &file) const;

private:
	void resync();

	KyraEngine_v1 *_vm;
	lol::Host *_host;
	lol::List<TimerEntry> _timers;
	uint32 _nextRun;

	uint _isPaused;
	uint32 _pauseStart;

	typedef lol::List<TimerEntry>::iterator Iterator;
	typedef lol::List<TimerEntry>::const_iterator CIterator;
};

class PauseTimer {
public:
	PauseTimer(TimerManager &timer) : _timer(timer) { _timer.pause(true); }
	~PauseTimer() { _timer.pause(false); }
private:
	TimerManager &_timer;
};

} // End of namespace Kyra

#endif
