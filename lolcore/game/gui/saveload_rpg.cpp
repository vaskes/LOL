/*
 * lolcore — the temporary data of the level of the RPG layer.
 *
 * The layer this game inherits keeps the state of the level it is
 * in, so the game can be saved and loaded. Those bodies were left
 * out of this project when the layer was cut down; they are back
 * here, in the shape of this project.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#if defined(ENABLE_EOB) || defined(ENABLE_LOL)

#include "game/resource/resource.h"
#include "game/engine/kyra_rpg.h"

#include "host/lol_host.h"
#include "platform/lol_endian.h"

#include <cassert>
#include <cstring>

namespace Kyra {



void KyraRpgEngine::generateTempData() {
	int l = _currentLevel - 1;
	if (_lvlTempData[l]) {
		delete[] _lvlTempData[l]->wallsXorData;
		delete[] _lvlTempData[l]->flags;
		releaseMonsterTempData(_lvlTempData[l]);
		releaseFlyingObjectTempData(_lvlTempData[l]);
		releaseWallOfForceTempData(_lvlTempData[l]);
		releaseAutoMapTempData(_lvlTempData[l]);
		delete _lvlTempData[l];
	}

	_lvlTempData[l] = new LevelTempData;

	const uint8 *p = getBlockFileData(_currentLevel);
	uint16 len = READ_LE_UINT16(p + 4);
	p += 6;

	uint8 *d = new uint8[4096]();
	_lvlTempData[l]->wallsXorData = d;
	uint16 *df = new uint16[1024]();
	_lvlTempData[l]->flags = df;

	for (int i = 0; i < 1024; i++) {
		for (int ii = 0; ii < 4; ii++)
			*d++ = p[i * len + ii] ^ _levelBlockProperties[i].walls[ii];
		*df++ = _levelBlockProperties[i].flags;
	}

	_lvlTempData[l]->monsters = generateMonsterTempData(_lvlTempData[l]->monsterDifficulty);
	_lvlTempData[l]->flyingObjects = generateFlyingObjectTempData();
	_lvlTempData[l]->wallsOfForce = generateWallOfForceTempData();
	_lvlTempData[l]->automapExploreState = generateAutoMapTempData();

	_hasTempDataFlags |= (1 << l);
}

void KyraRpgEngine::restoreBlockTempData(int levelIndex) {
	int l = levelIndex - 1;
	const uint8 *p = getBlockFileData(levelIndex);
	uint16 len = READ_LE_UINT16(p + 4);
	p += 6;

	memset(_levelBlockProperties, 0, 1024 * sizeof(LevelBlockProperty));

	const uint8 *t = _lvlTempData[l]->wallsXorData;
	const uint16 *t2 = _lvlTempData[l]->flags;

	for (int i = 0; i < 1024; i++) {
		for (int ii = 0; ii < 4; ii++)
			_levelBlockProperties[i].walls[ii] = p[i * len + ii] ^ *t++;
		_levelBlockProperties[i].flags = *t2++;
	}

	restoreMonsterTempData(_lvlTempData[l]);
	restoreFlyingObjectTempData(_lvlTempData[l]);
	restoreWallOfForceTempData(_lvlTempData[l]);
	restoreAutoMapTempData(_lvlTempData[l]);
}

void KyraRpgEngine::releaseTempData() {
	for (int i = 0; i < 29; i++) {
		if (_lvlTempData[i]) {
			delete[] _lvlTempData[i]->wallsXorData;
			delete[] _lvlTempData[i]->flags;
			releaseMonsterTempData(_lvlTempData[i]);
			releaseFlyingObjectTempData(_lvlTempData[i]);
			releaseWallOfForceTempData(_lvlTempData[i]);
			releaseAutoMapTempData(_lvlTempData[i]);
			delete _lvlTempData[i];
			_lvlTempData[i] = 0;
		}
	}
}

const void *KyraRpgEngine::generateFlyingObjectTempData() const {
	assert(_flyingObjectStructSize == sizeof(EoBFlyingObject));
	EoBFlyingObject *f = new EoBFlyingObject[_numFlyingObjects];
	memcpy(f, _flyingObjectsPtr,  sizeof(EoBFlyingObject) * _numFlyingObjects);
	return f;
}

void KyraRpgEngine::restoreFlyingObjectTempData(LevelTempData *tmp) {
	assert(_flyingObjectStructSize == sizeof(EoBFlyingObject));
	memcpy(_flyingObjectsPtr, tmp->flyingObjects, sizeof(EoBFlyingObject) * _numFlyingObjects);
}

void KyraRpgEngine::releaseFlyingObjectTempData(LevelTempData *tmp) {
	delete[] reinterpret_cast<const EoBFlyingObject*>(tmp->flyingObjects);
}

}

#endif // ENABLE_EOB || ENABLE_LOL
