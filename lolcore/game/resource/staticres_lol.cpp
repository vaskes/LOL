/*
 * resource/staticres_lol.cpp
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
 * Original: ScummVM, engines/kyra/resource/staticres_lol.cpp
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

#include "game/resource/resource.h"
#include "game/resource/staticres_json.h"
#include "game/sound/sound.h"
#include "game/engine/lol.h"
#include "game/graphics/screen_lol.h"
#include "game/gui/gui_lol.h"

#ifdef ENABLE_LOL

namespace Kyra {

namespace {

/**
 * The reader of the fields of a record of a table.
 *
 * The names of the fields are the names of the file of the tables: the wave
 * W7d gave the fields of the tables their real names (the proof of every
 * name is in docs/port/notes/TABLE-NAMES.md).  The file of the tables that
 * is in the tree now carries the names before the wave, so the old name of
 * a field is read as well.
 */
class RecordReader {
public:
	explicit RecordReader(const StaticTableRecord &record) : _record(record) {}

	/** The value of the field: a number. */
	template <typename T> bool get(const char *name, T &out) const {
		long long value = 0;
		if (!_record.number(name, value))
			return false;
		out = (T)value;
		return true;
	}

	/** The value of the field: a number; the old name is read as well. */
	template <typename T> bool get(const char *name, const char *legacy, T &out) const {
		long long value = 0;
		if (!_record.number(name, value) && !_record.number(legacy, value))
			return false;
		out = (T)value;
		return true;
	}

	/** The values of the field: a list of numbers. */
	template <typename T> bool getArray(const char *name, T *out, int count) const {
		std::vector<long long> values;
		if (!_record.numbers(name, values) || (int)values.size() != count)
			return false;
		for (int i = 0; i < count; i++)
			out[i] = (T)values[i];
		return true;
	}

	/** The value of the field: a text. */
	bool getText(const char *name, std::string &out) const {
		return _record.text(name, out);
	}

	/** True when the record has a field of this name. */
	bool has(const char *name) const {
		return _record.has(name);
	}

private:
	const StaticTableRecord &_record;
};

} // end of anonymous namespace

const LoLCharacter *StaticResource::loadCharData(int id, int &entries) {
	return (const LoLCharacter *)getData(id, kLoLCharData, entries);
}

const SpellProperty *StaticResource::loadSpellData(int id, int &entries) {
	return (const SpellProperty *)getData(id, kLoLSpellData, entries);
}

const CompassDef *StaticResource::loadCompassData(int id, int &entries) {
	return (const CompassDef *)getData(id, kLoLCompassData, entries);
}

const FlyingObjectShape *StaticResource::loadFlyingObjectData(int id, int &entries) {
	return (const FlyingObjectShape *)getData(id, kLoLFlightShpData, entries);
}

const LoLButtonDef *StaticResource::loadButtonDefs(int id, int &entries) {
	return (const LoLButtonDef *)getData(id, kLoLButtonData, entries);
}

bool StaticResource::loadCharData(int id, void *&ptr, int &size) {
	const int count = _tables.tableRecordCount(id);
	if (count < 0)
		return false;

	LoLCharacter *charData = new LoLCharacter[count];

	for (int i = 0; i < count; i++) {
		LoLCharacter *t = &charData[i];

		StaticTableRecord record;
		if (!_tables.tableRecord(id, i, record)) {
			delete[] charData;
			return false;
		}
		const RecordReader reader(record);

		std::string name;
		long long defaultModifiers = 0;

		if (!reader.get("stateFlags", "flags", t->flags) ||
		!reader.getText("name", name) ||
		    !reader.get("raceClassSex", t->raceClassSex) ||
		    !reader.get("characterId", "id", t->id) ||
		    !reader.get("curFaceFrame", t->curFaceFrame) ||
		    !reader.get("tempFaceFrame", t->tempFaceFrame) ||
		    !reader.get("screamSfx", t->screamSfx) ||
		    !reader.get("defaultModifiers", defaultModifiers) ||
		    !reader.getArray("itemsMight", t->itemsMight, 8) ||
		    !reader.getArray("protectionAgainstItems", t->protectionAgainstItems, 8) ||
		    !reader.get("itemProtection", t->itemProtection) ||
		    !reader.get("hitPointsCur", t->hitPointsCur) ||
		    !reader.get("hitPointsMax", t->hitPointsMax) ||
		    !reader.get("magicPointsCur", t->magicPointsCur) ||
		    !reader.get("magicPointsMax", t->magicPointsMax) ||
		    !reader.get("field_41", t->field_41) ||
		    !reader.get("damageSuffered", t->damageSuffered) ||
		    !reader.get("weaponHit", t->weaponHit) ||
		    !reader.get("totalMightModifier", t->totalMightModifier) ||
		    !reader.get("totalProtectionModifier", t->totalProtectionModifier) ||
		    !reader.get("might", t->might) ||
		    !reader.get("protection", t->protection) ||
		    !reader.get("nextAnimUpdateCountdown", t->nextAnimUpdateCountdown) ||
		    !reader.getArray("items", t->items, 11) ||
		    !reader.getArray("skillLevels", t->skillLevels, 3) ||
		    !reader.getArray("skillModifiers", t->skillModifiers, 3) ||
		    !reader.getArray("experiencePts", t->experiencePts, 3) ||
		    !reader.getArray("characterUpdateEvents", t->characterUpdateEvents, 5) ||
		    !reader.getArray("characterUpdateDelay", t->characterUpdateDelay, 5)) {
			delete[] charData;
			return false;
		}

		// the name of the hero is a string of eleven bytes: the rest of the
		// field is the zeros of the archive
		memset(t->name, 0, sizeof(t->name));
		for (size_t j = 0; j < name.size() && j < sizeof(t->name); j++)
			t->name[j] = name[j];
	}

	ptr = charData;
	size = count;
	return true;
}

bool StaticResource::loadSpellData(int id, void *&ptr, int &size) {
	const int count = _tables.tableRecordCount(id);
	if (count < 0)
		return false;

	SpellProperty *spellData = new SpellProperty[count];

	for (int i = 0; i < count; i++) {
		SpellProperty *t = &spellData[i];

		StaticTableRecord record;
		if (!_tables.tableRecord(id, i, record)) {
			delete[] spellData;
			return false;
		}
		const RecordReader reader(record);

		if (!reader.get("spellNameCode", t->spellNameCode) ||
		    !reader.getArray("mpRequired", t->mpRequired, 4) ||
		    !reader.get("field_a", t->field_a) ||
		    !reader.get("field_c", t->field_c) ||
		    !reader.getArray("hpRequired", t->hpRequired, 4) ||
		    !reader.get("field_16", t->field_16) ||
		    !reader.get("field_18", t->field_18) ||
		    !reader.get("spellFlags", "flags", t->flags)) {
			delete[] spellData;
			return false;
		}
	}

	ptr = spellData;
	size = count;
	return true;
}

bool StaticResource::loadCompassData(int id, void *&ptr, int &size) {
	const int count = _tables.tableRecordCount(id);
	if (count < 0)
		return false;

	CompassDef *defs = new CompassDef[count];

	for (int i = 0; i < count; i++) {
		CompassDef *t = &defs[i];

		StaticTableRecord record;
		if (!_tables.tableRecord(id, i, record)) {
			delete[] defs;
			return false;
		}
		const RecordReader reader(record);

		if (!reader.get("shapeIndex", t->shapeIndex) ||
		    !reader.get("x", t->x) ||
		    !reader.get("y", t->y) ||
		    !reader.get("drawFlags", "flags", t->flags)) {
			delete[] defs;
			return false;
		}
	}

	ptr = defs;
	size = count;
	return true;
}

bool StaticResource::loadFlyingObjectData(int id, void *&ptr, int &size) {
	const int count = _tables.tableRecordCount(id);
	if (count < 0)
		return false;

	FlyingObjectShape *defs = new FlyingObjectShape[count];

	for (int i = 0; i < count; i++) {
		FlyingObjectShape *t = &defs[i];

		StaticTableRecord record;
		if (!_tables.tableRecord(id, i, record)) {
			delete[] defs;
			return false;
		}
		const RecordReader reader(record);

		if (!reader.get("shapeFront", t->shapeFront) ||
		    !reader.get("shapeBack", t->shapeBack) ||
		    !reader.get("shapeLeft", t->shapeLeft) ||
		    !reader.get("drawFlags", t->drawFlags) ||
		    !reader.get("flipFlags", t->flipFlags)) {
			delete[] defs;
			return false;
		}
	}

	ptr = defs;
	size = count;
	return true;
}

bool StaticResource::loadButtonDefs(int id, void *&ptr, int &size) {
	const int count = _tables.tableRecordCount(id);
	if (count < 0)
		return false;

	LoLButtonDef *r = new LoLButtonDef[count];

	for (int i = 0; i < count; i++) {
		StaticTableRecord record;
		if (!_tables.tableRecord(id, i, record)) {
			delete[] r;
			return false;
		}
		const RecordReader reader(record);

		if (!reader.get("buttonflags", r[i].buttonflags) ||
		    !reader.get("keyCode", r[i].keyCode) ||
		    !reader.get("keyCode2", r[i].keyCode2) ||
		    !reader.get("x", r[i].x) ||
		    !reader.get("y", r[i].y) ||
		    !reader.get("w", r[i].w) ||
		    !reader.get("h", r[i].h) ||
		    !reader.get("arg", "index", r[i].index) ||
		    !reader.get("screenDim", r[i].screenDim)) {
			delete[] r;
			return false;
		}
	}

	ptr = r;
	size = count;
	return true;
}

void StaticResource::freeCharData(void *&ptr, int &size) {
	LoLCharacter *d = (LoLCharacter *)ptr;
	delete[] d;
	ptr = 0;
	size = 0;
}

void StaticResource::freeSpellData(void *&ptr, int &size) {
	SpellProperty *d = (SpellProperty *)ptr;
	delete[] d;
	ptr = 0;
	size = 0;
}

void StaticResource::freeCompassData(void *&ptr, int &size) {
	CompassDef *d = (CompassDef *)ptr;
	delete[] d;
	ptr = 0;
	size = 0;
}

void StaticResource::freeFlyingObjectData(void *&ptr, int &size) {
	FlyingObjectShape *d = (FlyingObjectShape *)ptr;
	delete[] d;
	ptr = 0;
	size = 0;
}

void StaticResource::freeButtonDefs(void *&ptr, int &size) {
	LoLButtonDef *d = (LoLButtonDef *)ptr;
	delete[] d;
	ptr = 0;
	size = 0;
}

void LoLEngine::initStaticResource() {
	// assign music resource data.
	if (_flags.platform == lol::kPlatformDos) {
		if (_flags.isDemo) {
			static const char *const file[] = { "LOREDEMO" };
			SoundResourceInfo_PC resInfoDemo(file, ARRAYSIZE(file));
			_sound->initAudioResourceInfo(kMusicIntro, &resInfoDemo);
		} else {
			static const char *const intro[] = { "LOREINTR" };
			static const char *const finale[] = { "LOREFINL" };
			SoundResourceInfo_PC resInfoIntro(intro, ARRAYSIZE(intro));
			SoundResourceInfo_PC resInfoFinale(finale, ARRAYSIZE(finale));
			_sound->initAudioResourceInfo(kMusicIntro, &resInfoIntro);
			// In game music file handling is different, thus does not need a file list.
			_sound->initAudioResourceInfo(kMusicFinale, &resInfoFinale);
		}
	} else if (_flags.platform == lol::kPlatformPC98) {
		static const char *const fileListIntro[] = { 0, "lore84.86", "lore82.86", 0, 0, 0, "lore83.86", "lore81.86" };
		static const char *const fileListFinale[] = { 0, 0, "lore85.86", "lore86.86", "lore87.86" };
		SoundResourceInfo_TownsPC98V2 resInfoIntro(fileListIntro, ARRAYSIZE(fileListIntro), 0, 0, 0);
		SoundResourceInfo_TownsPC98V2 resInfoIngame(0, 0, "lore%02d.86", 0, 0);
		SoundResourceInfo_TownsPC98V2 resInfoFinale(fileListFinale, ARRAYSIZE(fileListFinale), 0, 0, 0);
		_sound->initAudioResourceInfo(kMusicIntro, &resInfoIntro);
		_sound->initAudioResourceInfo(kMusicIngame, &resInfoIngame);
		_sound->initAudioResourceInfo(kMusicFinale, &resInfoFinale);
	} else if (_flags.platform == lol::kPlatformFMTowns) {
		static const char *const fileListIntro[] = { 0, "lore84.twn", "lore82.twn", 0, 0, 0, "lore83.twn", "lore81.twn" };
		static const char *const fileListFinale[] = { 0, 0, "lore85.twn", "lore86.twn", "lore87.twn" };
		SoundResourceInfo_TownsPC98V2 resInfoIntro(fileListIntro, ARRAYSIZE(fileListIntro), 0, 0, 0);
		SoundResourceInfo_TownsPC98V2 resInfoIngame(0, 0, "lore%02d.twn", 0, 0);
		SoundResourceInfo_TownsPC98V2 resInfoFinale(fileListFinale, ARRAYSIZE(fileListFinale), 0, 0, 0);
		_sound->initAudioResourceInfo(kMusicIntro, &resInfoIntro);
		_sound->initAudioResourceInfo(kMusicIngame, &resInfoIngame);
		_sound->initAudioResourceInfo(kMusicFinale, &resInfoFinale);
	}

	if (_flags.isDemo && !_flags.isTalkie)
		return;

	int tempSize;
	_pakFileList = _staticres->loadStrings(kLoLIngamePakFiles, _pakFileListSize);
	_charDefaults = _staticres->loadCharData(kLoLCharacterDefs, _charDefaultsSize);
	_ingameSoundIndex = (const int16 *)_staticres->loadRawDataBe16(kLoLIngameSfxIndex, _ingameSoundIndexSize);
	_musicTrackMap = _staticres->loadRawData(kLoLMusicTrackMap, tempSize);
	_ingameGMSoundIndex = _staticres->loadRawData(kLoLIngameGMSfxIndex, _ingameGMSoundIndexSize);
	_ingameMT32SoundIndex = _staticres->loadRawData(kLoLIngameMT32SfxIndex, _ingameMT32SoundIndexSize);
	_ingamePCSpeakerSoundIndex = _staticres->loadRawData(kLoLIngamePcSpkSfxIndex, _ingamePCSpeakerSoundIndexSize);
	_spellProperties = _staticres->loadSpellData(kLoLSpellProperties, tempSize);
	_gameShapeMap = (const int8 *)_staticres->loadRawData(kLoLGameShapeMap, tempSize);
	_sceneItemOffs = (const int8 *)_staticres->loadRawData(kLoLSceneItemOffs, tempSize);
	_charInvIndex = _staticres->loadRawData(kLoLCharInvIndex, tempSize);

	// The places of the slots of the inventories of the heroes: the table
	// gives them by the names of its fields (the place to the right, the
	// place down).
	const int invSlotCount = _staticres->tableRecordCount(kLoLCharInvDefs);
	for (int i = 0; i < invSlotCount && i < 4 * 11; i++) {
		StaticTableRecord record;
		if (!_staticres->tableRecord(kLoLCharInvDefs, i, record))
			break;
		const RecordReader reader(record);
		if (!reader.get("x", _charInvSlots[i / 11][i % 11].x) ||
		    !reader.get("y", _charInvSlots[i / 11][i % 11].y)) {
			error("the table kLoLCharInvDefs has no field x or no field y");
			break;
		}
	}
	_charDefsMan = _staticres->loadRawDataBe16(kLoLCharDefsMan, tempSize);
	_charDefsWoman = _staticres->loadRawDataBe16(kLoLCharDefsWoman, tempSize);
	_charDefsKieran = _staticres->loadRawDataBe16(kLoLCharDefsKieran, tempSize);
	_charDefsAkshel = _staticres->loadRawDataBe16(kLoLCharDefsAkshel, tempSize);
	_expRequirements = (const int32 *)_staticres->loadRawDataBe32(kLoLExpRequirements, tempSize);
	_monsterModifiers1 = _staticres->loadRawDataBe16(kLoLMonsterModifiers1, tempSize);
	_monsterModifiers2 = _staticres->loadRawDataBe16(kLoLMonsterModifiers2, tempSize);
	_monsterModifiers3 = _staticres->loadRawDataBe16(kLoLMonsterModifiers3, tempSize);
	_monsterModifiers4 = _staticres->loadRawDataBe16(kLoLMonsterModifiers4, tempSize);
	_monsterShiftOffs = (const int8 *)_staticres->loadRawData(kLoLMonsterShiftOffsets, tempSize);
	_monsterDirFlags = _staticres->loadRawData(kLoLMonsterDirFlags, tempSize);
	_monsterScaleX = _staticres->loadRawData(kLoLMonsterScaleX, tempSize);
	_monsterScaleY = _staticres->loadRawData(kLoLMonsterScaleY, tempSize);
	_monsterScaleWH = _staticres->loadRawDataBe16(kLoLMonsterScaleWH, tempSize);
	_inventorySlotDesc = _staticres->loadRawDataBe16(kLoLInventoryDesc, tempSize);
	_levelShpList = _staticres->loadStrings(kLoLLevelShpList, tempSize);
	_levelDatList = _staticres->loadStrings(kLoLLevelDatList, tempSize);
	_compassDefs = _staticres->loadCompassData(kLoLCompassDefs, tempSize);
	_flyingItemShapes = _staticres->loadFlyingObjectData(kLoLFlyingObjectShp, tempSize);
	_itemCost = _staticres->loadRawDataBe16(kLoLItemPrices, tempSize);
	_stashSetupData = _staticres->loadRawData(kLoLStashSetup, tempSize);

	_dscWalls = (const int8 *)_staticres->loadRawData(kLoLDscWalls, tempSize);

	_dscOvlMap = _staticres->loadRawData(kLoLDscOvlMap, tempSize);
	_dscShapeOvlIndex = _staticres->loadRawData(kLoLDscOvlIndex, tempSize);
	_dscShapeScaleW = _staticres->loadRawDataBe16(kLoLDscScaleWidthData, tempSize);
	_dscShapeScaleH = _staticres->loadRawDataBe16(kLoLDscScaleHeightData, tempSize);
	_dscShapeY = (const int8 *)_staticres->loadRawData(kLoLBaseDscY, tempSize);

	_dscDoorMonsterScaleTable = _staticres->loadRawDataBe16(kLoLDscDoorScale, tempSize);
	_dscDoor4 = _staticres->loadRawDataBe16(kLoLDscDoor4, tempSize);
	_dscDoorMonsterX = (const int16 *)_staticres->loadRawDataBe16(kLoLDscDoorX, tempSize);
	_dscDoorMonsterY = (const int16 *)_staticres->loadRawDataBe16(kLoLDscDoorY, tempSize);

	_scrollXTop = _staticres->loadRawData(kLoLScrollXTop, tempSize);
	_scrollYTop = _staticres->loadRawData(kLoLScrollYTop, tempSize);
	_scrollXBottom = _staticres->loadRawData(kLoLScrollXBottom, tempSize);
	_scrollYBottom = _staticres->loadRawData(kLoLScrollYBottom, tempSize);

	const char *const *tmpSndList = _staticres->loadStrings(kLoLIngameSfxFiles, _ingameSoundListSize);
	if (tmpSndList) {
		_ingameSoundList.reserve(_ingameSoundListSize);
		for (int i = 0; i < _ingameSoundListSize; i++)
			_ingameSoundList.push_back(lol::String(tmpSndList[i]));
		_staticres->unloadId(kLoLIngameSfxFiles);
	}

	_buttonData = _staticres->loadButtonDefs(kLoLButtonDefs, tempSize);
	_buttonList1 = _staticres->loadRawData(kLoLButtonList1, tempSize);
	_buttonList2 = _staticres->loadRawData(kLoLButtonList2, tempSize);
	_buttonList3 = _staticres->loadRawData(kLoLButtonList3, tempSize);
	_buttonList4 = _staticres->loadRawData(kLoLButtonList4, tempSize);
	_buttonList5 = _staticres->loadRawData(kLoLButtonList5, tempSize);
	_buttonList6 = _staticres->loadRawData(kLoLButtonList6, tempSize);
	_buttonList7 = _staticres->loadRawData(kLoLButtonList7, tempSize);
	_buttonList8 = _staticres->loadRawData(kLoLButtonList8, tempSize);

	_autoMapStrings = _staticres->loadRawDataBe16(kLoLMapStringId, tempSize);

	const int legendCount = _staticres->tableRecordCount(kLoLLegendData);
	if (legendCount > 0) {
		_defaultLegendData = new MapLegendData[legendCount];
		for (int i = 0; i < legendCount; i++) {
			StaticTableRecord record;
			if (!_staticres->tableRecord(kLoLLegendData, i, record))
				break;
			const RecordReader reader(record);

			long long shapeIndex = 0;
			long long stringId = 0;
			reader.get("shapeIndex", shapeIndex);
			reader.get("stringId", stringId);

			_defaultLegendData[i].shapeIndex = (uint8)(shapeIndex & 0xFF);
			// the file of the tables before the wave W7d held the shape of
			// the legend and the flag of it in one word
			if (reader.has("enable")) {
				long long enable = 0;
				reader.get("enable", enable);
				_defaultLegendData[i].enable = enable != 0;
			} else {
				_defaultLegendData[i].enable = (shapeIndex >> 8) != 0;
			}
			// the tables of the legend of the other versions of the game
			// have one byte more in every entry: the place of the legend on
			// the screen
			if (reader.has("y")) {
				long long y = 0;
				reader.get("y", y);
				_defaultLegendData[i].y = (int8)y;
			} else {
				_defaultLegendData[i].y = (i == 10 ? -5 : 0);
			}
			_defaultLegendData[i].stringId = (uint16)stringId;
		}
		_staticres->unloadId(kLoLLegendData);
	}

	const uint8 *tmp = _staticres->loadRawData(kLoLMapCursorOvl, tempSize);
	if (tmp) {
		_mapCursorOverlay = new uint8[tempSize];
		memcpy(_mapCursorOverlay, tmp, tempSize);
		_staticres->unloadId(kLoLMapCursorOvl);
	}

	// The book of the spells: the place of the spell (the place to the
	// right, the place down) and the animation of the spell (the time
	// between the frames, the first frame, the last frame and the sound).
	const int coordCount = _staticres->tableRecordCount(kLoLSpellbookCoords);
	for (int i = 0; i < coordCount && i < 6; i++) {
		StaticTableRecord record;
		if (!_staticres->tableRecord(kLoLSpellbookCoords, i, record))
			break;
		const RecordReader reader(record);
		if (!reader.get("x", _spellBookCoords[i].x) ||
		    !reader.get("y", _spellBookCoords[i].y)) {
			error("the table kLoLSpellbookCoords has no field x or no field y");
			break;
		}
	}
	const int animCount = _staticres->tableRecordCount(kLoLSpellbookAnim);
	for (int i = 0; i < animCount && i < 7; i++) {
		StaticTableRecord record;
		if (!_staticres->tableRecord(kLoLSpellbookAnim, i, record))
			break;
		const RecordReader reader(record);
		if (!reader.get("frameDelay", _spellBookAnim[i].frameDelay) ||
		    !reader.get("firstFrame", _spellBookAnim[i].firstFrame) ||
		    !reader.get("lastFrame", _spellBookAnim[i].lastFrame) ||
		    !reader.get("soundId", _spellBookAnim[i].soundId)) {
			error("the table kLoLSpellbookAnim has no field frameDelay, "
			      "no field firstFrame, no field lastFrame or no field soundId");
			break;
		}
	}

	// The frames of the shapes of the healing: five groups of sixteen
	// frames (the heal animation of the two levels of the spell and the
	// heali animation of the three levels).
	const int healCount = _staticres->tableRecordCount(kLoLHealShapeFrames);
	for (int i = 0; i < healCount && i < 5 * 16; i++) {
		StaticTableRecord record;
		if (!_staticres->tableRecord(kLoLHealShapeFrames, i, record))
			break;
		const RecordReader reader(record);
		if (!reader.get("shapeFrame", _healShapeFrameNumbers[i / 16][i % 16])) {
			error("the table kLoLHealShapeFrames has no field shapeFrame");
			break;
		}
	}

	const int lightningCount = _staticres->tableRecordCount(kLoLLightningDefs);
	if (lightningCount > 0) {
		_lightningProps = new LightningProperty[5];
		for (int i = 0; i < 5 && i < lightningCount; i++) {
			StaticTableRecord record;
			if (!_staticres->tableRecord(kLoLLightningDefs, i, record))
				break;
			const RecordReader reader(record);

			reader.get("lastFrame", _lightningProps[i].lastFrame);
			reader.get("frameDiv", _lightningProps[i].frameDiv);
			reader.get("sfxId", _lightningProps[i].sfxId);
		}
		_staticres->unloadId(kLoLLightningDefs);
	}

	_fireBallCoords = (const int16 *)_staticres->loadRawDataBe16(kLoLFireballCoords, tempSize);

	_buttonCallbacks.clear();
	_buttonCallbacks.reserve(95);
#define cb(x) _buttonCallbacks.push_back(BUTTON_FUNCTOR(LoLEngine, this, &LoLEngine::x))
	// 0x00
	cb(clickedUpArrow);
	cb(clickedDownArrow);
	_buttonCallbacks.push_back(_buttonCallbacks[1]);
	cb(clickedLeftArrow);

	// 0x04
	cb(clickedRightArrow);
	cb(clickedTurnLeftArrow);
	cb(clickedTurnRightArrow);
	cb(clickedAttackButton);

	// 0x08
	for (int i = 0; i < 3; ++i)
		_buttonCallbacks.push_back(_buttonCallbacks[7]);
	cb(clickedMagicButton);

	// 0x0C
	for (int i = 0; i < 3; ++i)
		_buttonCallbacks.push_back(_buttonCallbacks[11]);
	cb(clickedMagicSubmenu);

	// 0x10
	cb(clickedScreen);
	cb(clickedPortraitLeft);
	for (int i = 0; i < 7; ++i)
		_buttonCallbacks.push_back(_buttonCallbacks[17]);

	// 0x19
	cb(clickedLiveMagicBarsLeft);
	for (int i = 0; i < 3; ++i)
		_buttonCallbacks.push_back(_buttonCallbacks[25]);

	// 0x1D
	cb(clickedPortraitEtcRight);
	for (int i = 0; i < 3; ++i)
		_buttonCallbacks.push_back(_buttonCallbacks[29]);

	// 0x21
	cb(clickedCharInventorySlot);
	for (int i = 0; i < 10; ++i)
		_buttonCallbacks.push_back(_buttonCallbacks[33]);

	// 0x2C
	cb(clickedExitCharInventory);
	cb(clickedSceneDropItem);
	for (int i = 0; i < 3; ++i)
		_buttonCallbacks.push_back(_buttonCallbacks[45]);

	// 0x31
	cb(clickedScenePickupItem);
	cb(clickedInventorySlot);
	for (int i = 0; i < 9; ++i)
		_buttonCallbacks.push_back(_buttonCallbacks[50]);

	// 0x3C
	cb(clickedInventoryScroll);
	cb(clickedInventoryScroll);
	cb(clickedWall);
	_buttonCallbacks.push_back(_buttonCallbacks[62]);

	// 0x40
	cb(clickedSequenceWindow);
	_buttonCallbacks.push_back(_buttonCallbacks[0]);
	_buttonCallbacks.push_back(_buttonCallbacks[1]);
	_buttonCallbacks.push_back(_buttonCallbacks[3]);

	// 0x44
	_buttonCallbacks.push_back(_buttonCallbacks[4]);
	_buttonCallbacks.push_back(_buttonCallbacks[5]);
	_buttonCallbacks.push_back(_buttonCallbacks[6]);
	cb(clickedScroll);

	// 0x48
	for (int i = 0; i < 9; ++i)
		_buttonCallbacks.push_back(_buttonCallbacks[71]);

	// 0x51
	cb(clickedSpellTargetCharacter);
	for (int i = 0; i < 3; ++i)
		_buttonCallbacks.push_back(_buttonCallbacks[81]);

	// 0x55
	cb(clickedSpellTargetScene);
	cb(clickedSceneThrowItem);
	_buttonCallbacks.push_back(_buttonCallbacks[86]);

	// 0x58
	cb(clickedOptions);
	cb(clickedRestParty);
	cb(clickedMoneyBox);
	cb(clickedCompass);

	// 0x5C
	cb(clickedAutomap);
	cb(clickedLamp);
	cb(clickedStatusIcon);
#undef cb
}

const char *LoLEngine::missingTable() const {
	// The tables of the engine that the game of Lands of Lore reads.  A
	// table that is not in the file of the tables comes back as a null
	// pointer, and the game dies on it much later, far away from the
	// reason: the run stops at the start, with the name of the table that
	// is missing.
#define LOL_TABLE(name) { name, #name }
	static const struct {
		int id;
		const char *name;
	} kRequiredTables[] = {
		LOL_TABLE(kLoLIngamePakFiles),
		LOL_TABLE(kLoLCharacterDefs),
		LOL_TABLE(kLoLIngameSfxIndex),
		LOL_TABLE(kLoLMusicTrackMap),
		LOL_TABLE(kLoLIngameGMSfxIndex),
		LOL_TABLE(kLoLIngameMT32SfxIndex),
		LOL_TABLE(kLoLIngamePcSpkSfxIndex),
		LOL_TABLE(kLoLSpellProperties),
		LOL_TABLE(kLoLGameShapeMap),
		LOL_TABLE(kLoLSceneItemOffs),
		LOL_TABLE(kLoLCharInvIndex),
		LOL_TABLE(kLoLCharInvDefs),
		LOL_TABLE(kLoLCharDefsMan),
		LOL_TABLE(kLoLCharDefsWoman),
		LOL_TABLE(kLoLCharDefsKieran),
		LOL_TABLE(kLoLCharDefsAkshel),
		LOL_TABLE(kLoLExpRequirements),
		LOL_TABLE(kLoLMonsterModifiers1),
		LOL_TABLE(kLoLMonsterModifiers2),
		LOL_TABLE(kLoLMonsterModifiers3),
		LOL_TABLE(kLoLMonsterModifiers4),
		LOL_TABLE(kLoLMonsterShiftOffsets),
		LOL_TABLE(kLoLMonsterDirFlags),
		LOL_TABLE(kLoLMonsterScaleX),
		LOL_TABLE(kLoLMonsterScaleY),
		LOL_TABLE(kLoLMonsterScaleWH),
		LOL_TABLE(kLoLInventoryDesc),
		LOL_TABLE(kLoLLevelShpList),
		LOL_TABLE(kLoLLevelDatList),
		LOL_TABLE(kLoLCompassDefs),
		LOL_TABLE(kLoLFlyingObjectShp),
		LOL_TABLE(kLoLItemPrices),
		LOL_TABLE(kLoLStashSetup),
		LOL_TABLE(kLoLDscWalls),
		LOL_TABLE(kLoLDscOvlMap),
		LOL_TABLE(kLoLDscOvlIndex),
		LOL_TABLE(kLoLDscScaleWidthData),
		LOL_TABLE(kLoLDscScaleHeightData),
		LOL_TABLE(kLoLBaseDscY),
		LOL_TABLE(kLoLDscDoorScale),
		LOL_TABLE(kLoLDscDoor4),
		LOL_TABLE(kLoLDscDoorX),
		LOL_TABLE(kLoLDscDoorY),
		LOL_TABLE(kLoLScrollXTop),
		LOL_TABLE(kLoLScrollYTop),
		LOL_TABLE(kLoLScrollXBottom),
		LOL_TABLE(kLoLScrollYBottom),
		LOL_TABLE(kLoLIngameSfxFiles),
		LOL_TABLE(kLoLButtonDefs),
		LOL_TABLE(kLoLButtonList1),
		LOL_TABLE(kLoLButtonList2),
		LOL_TABLE(kLoLButtonList3),
		LOL_TABLE(kLoLButtonList4),
		LOL_TABLE(kLoLButtonList5),
		LOL_TABLE(kLoLButtonList6),
		LOL_TABLE(kLoLButtonList7),
		LOL_TABLE(kLoLButtonList8),
		LOL_TABLE(kLoLMapStringId),
		LOL_TABLE(kLoLLegendData),
		LOL_TABLE(kLoLMapCursorOvl),
		LOL_TABLE(kLoLSpellbookCoords),
		LOL_TABLE(kLoLSpellbookAnim),
		LOL_TABLE(kLoLHealShapeFrames),
		LOL_TABLE(kLoLLightningDefs),
		LOL_TABLE(kLoLFireballCoords),
		LOL_TABLE(kLoLHistory),
	};
#undef LOL_TABLE

	for (size_t i = 0; i < ARRAYSIZE(kRequiredTables); i++) {
		if (!_staticres->hasTable(kRequiredTables[i].id))
			return kRequiredTables[i].name;
	}

	return nullptr;
}

const char *LoLEngine::wrongTableBuild() const {
	// The file of the tables has to be the file of the edition of the game
	// that is being run: the engine of ScummVM reads the tables of the
	// edition it runs (getSpecialID in engines/kyra/resource/staticres.cpp),
	// and the tables of another edition hold another map of the shapes of
	// the game and another legend of the map.  The port has to say so at
	// the start of the run, not to draw the wrong weapon in the hand of the
	// hero.
	const char *expected = _flags.isTalkie ? "05010001" : "05000001";
	if (_staticres->fileBuild() != expected)
		return expected;

	return nullptr;
}

void GUI_LoL::initStaticData() {
	GUI_V2_BUTTON(_scrollUpButton, 20, 96, 0, 1, 1, 1, 0x4487, 0, 0, 0, 25, 16, 0xFE, 0x01, 0xFE, 0x01, 0xFE, 0x01, 0);
	GUI_V2_BUTTON(_scrollDownButton, 21, 98, 0, 1, 1, 1, 0x4487, 0, 0, 0, 25, 16, 0xFE, 0x01, 0xFE, 0x01, 0xFE, 0x01, 0);

	for (uint i = 0; i < ARRAYSIZE(_menuButtons); ++i)
		GUI_V2_BUTTON(_menuButtons[i], i, 0, 0, 0, 0, 0, 0x4487, 0, 0, 0, 0, 0, 0xFE, 0x01, 0xFE, 0x01, 0xFE, 0x01, 0);

	// The menu of the port has one item more than the menu of the game of
	// 1994: the autosave of the port is one of them.
	if (_vm->gameFlags().isTalkie)
		GUI_LOL_MENU(_mainMenu, 9, 0x4000, 0, 8, -1, -1, -1, -1);
	else
		GUI_LOL_MENU(_mainMenu, 17, 0x4000, 0, 7, -1, -1, -1, -1);

	int buttonHeight = _vm->gameFlags().lang == lol::kLanguageChineseTraditional ? 20 : 15;
	int buttonStep = _vm->gameFlags().lang == lol::kLanguageChineseTraditional ? 21 : 17;
	int titleSkip = _vm->gameFlags().lang == lol::kLanguageChineseTraditional ? 26 : 22;
	int saveListYStart = _vm->gameFlags().lang == lol::kLanguageChineseTraditional ? 44 : 39;
	int saveListYOK = _vm->gameFlags().lang == lol::kLanguageChineseTraditional ? 114 : 118;

	int row = 0;

	for (row = 0; row < 4; row++)
		GUI_LOL_MENU_ITEM(_mainMenu.item[row], 0x4001 + row, 16, titleSkip + 1 + row * buttonStep, 176, buttonHeight, 0, 0);

	if (_vm->gameFlags().isTalkie) {
		GUI_LOL_MENU_ITEM(_mainMenu.item[row], 0x42D9, 16, titleSkip + 1 + row * buttonStep, 176, buttonHeight, 0, 0);
		row++;
	}

	// The autosave of the port: the game of 1994 has no such thing.
	GUI_LOL_MENU_ITEM(_mainMenu.item[row], 0x800A, 16, titleSkip + 1 + row * buttonStep, 176, buttonHeight, 0, 0);
	row++;

	GUI_LOL_MENU_ITEM(_mainMenu.item[row], 0x4006, 16, titleSkip + 1 + row * buttonStep, 176, buttonHeight, 0, 0); row++;
	GUI_LOL_MENU_ITEM(_mainMenu.item[row], 0x4005, 88, titleSkip + 1 + row * buttonStep + 2, 104, buttonHeight, 0, _vm->_keyMap[lol::kKeyEscape]); row++;

	// The menu of the port has one item more than the menu of the game of
	// 1994: the box of the menu is one row taller.
	_mainMenu.height += buttonStep;

	Button::Callback mainMenuFunctor = BUTTON_FUNCTOR(GUI_LoL, this, &GUI_LoL::clickedMainMenu);
	for (int i = 0; i < _mainMenu.numberOfItems; ++i)
		_mainMenu.item[i].callback = mainMenuFunctor;

	GUI_LOL_MENU(_loadMenu, 10, 0x400E, 1, 5, 128, 20, 128, 118);
	for (row = 0; row < 4; row++)
		GUI_LOL_MENU_ITEM(_loadMenu.item[row], 0xFFFE - row, 8, saveListYStart + row * buttonStep, 256, buttonHeight, 0, 0);
	GUI_LOL_MENU_ITEM(_loadMenu.item[4], 0x4011, 168, saveListYOK, 96, buttonHeight, 0, _vm->_keyMap[lol::kKeyEscape]);
	Button::Callback loadMenuFunctor = BUTTON_FUNCTOR(GUI_LoL, this, &GUI_LoL::clickedLoadMenu);
	for (int i = 0; i < 5; ++i)
		_loadMenu.item[i].callback = loadMenuFunctor;

	GUI_LOL_MENU(_saveMenu, 10, 0x400D, 1, 5, 128, 20, 128, 118);
	for (row = 0; row < 4; row++)
		GUI_LOL_MENU_ITEM(_saveMenu.item[row], 0xFFFE - row, 8, saveListYStart + row * buttonStep, 256, buttonHeight, 0, 0);
	GUI_LOL_MENU_ITEM(_saveMenu.item[4], 0x4011, 168, saveListYOK, 96, buttonHeight, 0, _vm->_keyMap[lol::kKeyEscape]);
	Button::Callback saveMenuFunctor = BUTTON_FUNCTOR(GUI_LoL, this, &GUI_LoL::clickedSaveMenu);
	for (int i = 0; i < 5; ++i)
		_saveMenu.item[i].callback = saveMenuFunctor;

	GUI_LOL_MENU(_deleteMenu, 10, 0x400F, 1, 5, 128, 20, 128, 118);
	for (row = 0; row < 4; row++)
		GUI_LOL_MENU_ITEM(_deleteMenu.item[row], 0xFFFE - row, 8, saveListYStart + row * buttonStep, 256, buttonHeight, 0, 0);
	GUI_LOL_MENU_ITEM(_deleteMenu.item[4], 0x4011, 168, saveListYOK, 96, buttonHeight, 0, _vm->_keyMap[lol::kKeyEscape]);
	Button::Callback deleteMenuFunctor = BUTTON_FUNCTOR(GUI_LoL, this, &GUI_LoL::clickedDeleteMenu);
	for (int i = 0; i < 5; ++i)
		_deleteMenu.item[i].callback = deleteMenuFunctor;

	GUI_LOL_MENU(_gameOptions, 17, 0x400C, 0, 6, -1, -1, -1, -1);
	row = 0;
	if (!_vm->gameFlags().isTalkie) {
		GUI_LOL_MENU_ITEM(_gameOptions.item[row], 0xFFF9, 120, titleSkip + row * buttonStep, 80, buttonHeight, 0x406A, 0); row++;
		GUI_LOL_MENU_ITEM(_gameOptions.item[row], 0xFFF8, 120, titleSkip + row * buttonStep, 80, buttonHeight, 0x406B, 0); row++;
	}

	GUI_LOL_MENU_ITEM(_gameOptions.item[row], 0xFFF7, 120, titleSkip + row * buttonStep, 80, buttonHeight, 0x406E, 0); row++;
	GUI_LOL_MENU_ITEM(_gameOptions.item[row], 0xFFF6, 120, titleSkip + row * buttonStep, 80, buttonHeight, 0x406C, 0); row++;
	GUI_LOL_MENU_ITEM(_gameOptions.item[row], 0xFFF5, 120, titleSkip + row * buttonStep, 80, buttonHeight, 0x406D, 0); row++;

	if (_vm->gameFlags().isTalkie) {
		GUI_LOL_MENU_ITEM(_gameOptions.item[row], 0xFFF4, 120, titleSkip + row * buttonStep, 80, buttonHeight, 0x42D5, 0); row++;
		GUI_LOL_MENU_ITEM(_gameOptions.item[row], 0xFFF3, 120, titleSkip + row * buttonStep, 80, buttonHeight, 0x42D2, 0); row++;
	}
	GUI_LOL_MENU_ITEM(_gameOptions.item[row], 0x4072, 104, titleSkip + row * buttonStep + 3, 96, buttonHeight, 0, _vm->_keyMap[lol::kKeyEscape]);
	Button::Callback optionsMenuFunctor = BUTTON_FUNCTOR(GUI_LoL, this, &GUI_LoL::clickedOptionsMenu);
	for (int i = 0; i < _gameOptions.numberOfItems; ++i)
		_gameOptions.item[i].callback = optionsMenuFunctor;

	GUI_LOL_MENU(_audioOptions, 18, 0x42D9, 2, 1, -1, -1, -1, -1);
	GUI_LOL_MENU_ITEM(_audioOptions.item[0], 0x4072, 152, 76, 96, buttonHeight, 0, _vm->_keyMap[lol::kKeyEscape]);
	GUI_LOL_MENU_ITEM(_audioOptions.item[1], 3, 128, 22, 114, 14, 0x42DB, 0);
	GUI_LOL_MENU_ITEM(_audioOptions.item[2], 4, 128, 39, 114, 14, 0x42DA, 0);
	GUI_LOL_MENU_ITEM(_audioOptions.item[3], 5, 128, 56, 114, 14, 0x42DC, 0);
	Button::Callback audioMenuFunctor = BUTTON_FUNCTOR(GUI_LoL, this, &GUI_LoL::clickedAudioMenu);
	for (int i = 0; i < 4; ++i)
		_audioOptions.item[i].callback = audioMenuFunctor;

	GUI_LOL_MENU(_deathMenu, 11, 0x4013, 0, 2, -1, -1, -1, -1);
	GUI_LOL_MENU_ITEM(_deathMenu.item[0], 0x4006, 8, 30, 104, buttonHeight, 0, 0);
	GUI_LOL_MENU_ITEM(_deathMenu.item[1], 0x4001, 176, 30, 104, buttonHeight, 0, 0);
	Button::Callback deathMenuFunctor = BUTTON_FUNCTOR(GUI_LoL, this, &GUI_LoL::clickedDeathMenu);
	for (int i = 0; i < 2; ++i)
		_deathMenu.item[i].callback = deathMenuFunctor;

	GUI_LOL_MENU(_savenameMenu, 7, 0x4053, 0, 2, -1, -1, -1, -1);
	GUI_LOL_MENU_ITEM(_savenameMenu.item[0], 0x4012, 8, 38, 72, buttonHeight, 0, _vm->_keyMap[lol::kKeyReturn]);
	GUI_LOL_MENU_ITEM(_savenameMenu.item[1], 0x4011, 176, 38, 72, buttonHeight, 0, _vm->_keyMap[lol::kKeyEscape]);
	Button::Callback savenameMenuFunctor = BUTTON_FUNCTOR(GUI_LoL, this, &GUI_LoL::clickedSavenameMenu);
	for (int i = 0; i < 2; ++i)
		_savenameMenu.item[i].callback = savenameMenuFunctor;

	GUI_LOL_MENU(_choiceMenu, 11, 0, 0, 2, -1, -1, -1, -1);
	GUI_LOL_MENU_ITEM(_choiceMenu.item[0], 0x4007, 8, 30, 72, buttonHeight, 0, 0);
	GUI_LOL_MENU_ITEM(_choiceMenu.item[1], 0x4008, 208, 30, 72, buttonHeight, 0, 0);
	Button::Callback choiceMenuFunctor = BUTTON_FUNCTOR(GUI_LoL, this, &GUI_LoL::clickedChoiceMenu);
	for (int i = 0; i < 2; ++i)
		_choiceMenu.item[i].callback = choiceMenuFunctor;
}

const ScreenDim Screen_LoL::_screenDimTable256C[] = {
	{ 0x00, 0x00, 0x28, 0xC8, 0xC7, 0xCF, 0x00, 0x00 }, // Taken from Intro
	{ 0x08, 0x48, 0x18, 0x38, 0xFE, 0x01, 0x00, 0x00 },
	{ 0x0E, 0x00, 0x16, 0x78, 0xFE, 0x01, 0x00, 0x00 },
	{ 0x0B, 0x7B, 0x1C, 0x12, 0xFE, 0xFC, 0x00, 0x00 },
	{ 0x0B, 0x7B, 0x1C, 0x2D, 0xFE, 0xFC, 0x00, 0x00 },
	{ 0x55, 0x7B, 0xE9, 0x37, 0xFE, 0xFC, 0x00, 0x00 },
	{ 0x0B, 0x8C, 0x10, 0x2B, 0x3D, 0x01, 0x00, 0x00 }, // Main menu box (4 entries)
	{ 0x04, 0x59, 0x20, 0x3C, 0x00, 0x00, 0x00, 0x00 },
	{ 0x05, 0x6E, 0x1E, 0x0C, 0xFE, 0x01, 0x00, 0x00 },
	{ 0x07, 0x19, 0x1A, 0x97, 0x00, 0x00, 0x00, 0x00 }, // Ingame main menu box CD version
	{ 0x03, 0x1E, 0x22, 0x8C, 0x00, 0x00, 0x00, 0x00 },
	{ 0x02, 0x48, 0x24, 0x34, 0x00, 0x00, 0x00, 0x00 },
	{ 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 },
	{ 0x0E, 0x00, 0x16, 0x78, 0xFE, 0x01, 0x00, 0x00 },
	{ 0x0D, 0xA2, 0x18, 0x0C, 0xFE, 0x01, 0x00, 0x00 },
	{ 0x0F, 0x06, 0x14, 0x6E, 0x01, 0x00, 0x00, 0x00 },
	{ 0x1A, 0xBE, 0x0A, 0x07, 0xFE, 0x01, 0x00, 0x00 },
	{ 0x07, 0x21, 0x1A, 0x85, 0x00, 0x00, 0x00, 0x00 },
	{ 0x03, 0x32, 0x22, 0x62, 0x00, 0x00, 0x00, 0x00 },
	{ 0x0B, 0x8C, 0x10, 0x33, 0x3D, 0x01, 0x00, 0x00 }, // Main menu box (5 entries, CD version only)
	{ 0x0B, 0x8C, 0x10, 0x23, 0x3D, 0x01, 0x00, 0x00 }, // Main menu box (3 entries, floppy version only)

	{ 0x01, 0x20, 0x26, 0x80, 0xDC, 0xFD, 0x00, 0x00 }, // Credits
	{ 0x09, 0x29, 0x08, 0x2C, 0x00, 0x00, 0x00, 0x00 },
	{ 0x19, 0x29, 0x08, 0x2C, 0x00, 0x00, 0x00, 0x00 },
	{ 0x01, 0x02, 0x26, 0x14, 0x00, 0x0F, 0x0E, 0x00 },
};

const ScreenDim Screen_LoL::_screenDimTableZH[] = {
	{ 0x00, 0x00, 0x28, 0xC8, 0xC7, 0xCF, 0x00, 0x00 }, // Taken from Intro // Full screen // Looks good
	{ 0x08, 0x48, 0x18, 0x38, 0xFE, 0x01, 0x00, 0x00 }, // Not checked
	{ 0x0E, 0x00, 0x16, 0x78, 0xFE, 0x01, 0x00, 0x00 }, // Not checked
	{ 0x0B, 0x7B, 0x1C, 0x12, 0xFE, 0xFC, 0x00, 0x00 }, // Not checked
	{ 0x0B, 0x7B, 0x1C, 0x2D, 0xFE, 0xFC, 0x00, 0x00 }, // Not checked
	{ 0x55, 0x7B, 0xE9, 0x37, 0xFE, 0xFC, 0x00, 0x00 }, // Not checked
	{ 0x0B, 0x7B, 0x10, 0x47, 0x3D, 0x01, 0x00, 0x00 }, // Main menu box (4 entries) // Looks good
	{ 0x04, 0x59, 0x20, 0x3C, 0x00, 0x00, 0x00, 0x00 }, // Not checked
	{ 0x05, 0x6E, 0x1E, 0x0C, 0xFE, 0x01, 0x00, 0x00 }, // Not checked
	{ 0x07, 0x19, 0x1A, 0x97, 0x00, 0x00, 0x00, 0x00 }, // Ingame main menu box CD version // Unused as Chinese version is floppy
	{ 0x03, 0x1E, 0x22, 0x8C, 0x00, 0x00, 0x00, 0x00 }, // Not checked
	{ 0x02, 0x48, 0x24, 0x34, 0x00, 0x00, 0x00, 0x00 }, // Not checked
	{ 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 }, // Not checked
	{ 0x0E, 0x00, 0x16, 0x78, 0xFE, 0x01, 0x00, 0x00 }, // Not checked
	{ 0x0D, 0xA2, 0x18, 0x0C, 0xFE, 0x01, 0x00, 0x00 }, // Not checked
	{ 0x0F, 0x06, 0x14, 0x6E, 0x01, 0x00, 0x00, 0x00 }, // Not checked
	{ 0x1A, 0xBE, 0x0A, 0x07, 0xFE, 0x01, 0x00, 0x00 }, // Not checked
	{ 0x07, 0x14, 0x1A, 0xA0, 0x00, 0x00, 0x00, 0x00 }, // Ingame main menu box floppy version // Looks good
	{ 0x03, 0x32, 0x22, 0x62, 0x00, 0x00, 0x00, 0x00 }, // Not checked
	{ 0x0B, 0x8C, 0x10, 0x33, 0x3D, 0x01, 0x00, 0x00 }, // Main menu box (5 entries, CD version only) // Unused as Chinese version is floppy
	{ 0x0B, 0x82, 0x10, 0x39, 0x3D, 0x01, 0x00, 0x00 }, // Main menu box (3 entries, floppy version only) // Looks good

	{ 0x01, 0x20, 0x26, 0x80, 0xDC, 0xFD, 0x00, 0x00 }, // Credits // Not checked
	{ 0x09, 0x29, 0x08, 0x2C, 0x00, 0x00, 0x00, 0x00 }, // Not checked
	{ 0x19, 0x29, 0x08, 0x2C, 0x00, 0x00, 0x00, 0x00 }, // Not checked
	{ 0x01, 0x02, 0x26, 0x14, 0x00, 0x0F, 0x0E, 0x00 }, // Not checked
};

const ScreenDim Screen_LoL::_screenDimTable16C[] = {
	{ 0x00, 0x00, 0x28, 0xC8, 0x33, 0x44, 0x00, 0x00 }, // Taken from Intro
	{ 0x08, 0x48, 0x18, 0x38, 0x33, 0x44, 0x00, 0x00 },
	{ 0x0E, 0x00, 0x16, 0x78, 0x33, 0x44, 0x00, 0x00 },
	{ 0x0B, 0x7B, 0x1C, 0x11, 0x33, 0x11, 0x00, 0x00 },
	{ 0x0B, 0x7B, 0x1C, 0x2D, 0x33, 0x11, 0x00, 0x00 },
	{ 0x55, 0x7B, 0xE9, 0x37, 0x33, 0x11, 0x00, 0x00 },
	{ 0x0B, 0x92, 0x10, 0x2A, 0x33, 0x44, 0x00, 0x00 }, // Main menu box (4 entries)
	{ 0x04, 0x58, 0x20, 0x3C, 0x00, 0x00, 0x00, 0x00 },
	{ 0x05, 0x6C, 0x1E, 0x0D, 0x33, 0x44, 0x00, 0x00 },
	{ 0x07, 0x20, 0x1A, 0x86, 0x00, 0x00, 0x00, 0x00 },
	{ 0x03, 0x20, 0x22, 0x8C, 0x00, 0x00, 0x00, 0x00 },
	{ 0x02, 0x48, 0x24, 0x34, 0x00, 0x00, 0x00, 0x00 },
	{ 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 },
	{ 0x0E, 0x00, 0x16, 0x78, 0x33, 0x44, 0x00, 0x00 },
	{ 0x0D, 0xA2, 0x18, 0x0C, 0x33, 0x44, 0x00, 0x00 },
	{ 0x0F, 0x06, 0x14, 0x6E, 0x44, 0x00, 0x00, 0x00 },
	{ 0x1A, 0xBE, 0x0A, 0x07, 0x33, 0x44, 0x00, 0x00 },
	{ 0x07, 0x21, 0x1A, 0x85, 0x00, 0x00, 0x00, 0x00 },
	{ 0x03, 0x32, 0x22, 0x62, 0x00, 0x00, 0x00, 0x00 },
	{ 0x0B, 0x8C, 0x10, 0x33, 0x33, 0x44, 0x00, 0x00 }, // Main menu box (5 entries, not used here)
	{ 0x0B, 0x8C, 0x10, 0x23, 0x33, 0x44, 0x00, 0x00 }, // Main menu box (3 entries)

	{ 0x01, 0x20, 0x26, 0x80, 0xDC, 0xFD, 0x00, 0x00 }, // Credits (TODO: Check this!)
	{ 0x09, 0x29, 0x08, 0x2C, 0x00, 0x00, 0x00, 0x00 },
	{ 0x19, 0x29, 0x08, 0x2C, 0x00, 0x00, 0x00, 0x00 },
	{ 0x01, 0x02, 0x26, 0x14, 0x00, 0x0F, 0x0E, 0x00 },
};

const int Screen_LoL::_screenDimTableCount = ARRAYSIZE(Screen_LoL::_screenDimTable256C);

const char *const LoLEngine::_languageExt[] = {
	"ENG",
	"FRE",
	"GER"
};

const char *const LoLEngine::_charPreviewNamesDefault[] = {
	"Ak\'shel",
	"Michael",
	"Kieran",
	"Conrad"
};

const char *const LoLEngine::_charPreviewNamesRussianFloppy[] = {
	"\x80\xAA\xE8\xA5\xAB\0",
	"\x8C\xA0\xA9\xAA\xAB\0",
	"\x8A\xA8\xE0\xA0\xAD\0",
	"\x8A\xAE\xAD\xE0\xA0\xA4\0"
};

const LoLEngine::CharacterPrev LoLEngine::_charPreviews[] = {
	{ 0x060, 0x7F, { 0x0F, 0x08, 0x05 } },
	{ 0x09A, 0x7F, { 0x06, 0x0A, 0x0F } },
	{ 0x0D4, 0x7F, { 0x08, 0x06, 0x08 } },
	{ 0x10F, 0x7F, { 0x0A, 0x0C, 0x0A } }
};

const uint16 LoLEngine::_charPosXPC98[] = {
	92, 152, 212, 268
};

const char *const LoLEngine::_charNamesJapanese[] = {
	"\x83\x41\x83\x4E\x83\x56\x83\x46\x83\x8B\0",
	"\x83\x7D\x83\x43\x83\x50\x83\x8B\x00\x00\0",
	"\x83\x4C\x81\x5B\x83\x89\x83\x93\x00\x00\0",
	"\x83\x52\x83\x93\x83\x89\x83\x62\x83\x68\0"
};

const uint8 LoLEngine::_chargenFrameTableTalkie[] = {
	0x00, 0x01, 0x02, 0x03, 0x04,
	0x05, 0x04, 0x03, 0x02, 0x01,
	0x00, 0x00, 0x01, 0x02, 0x03,
	0x04, 0x05, 0x06, 0x07, 0x08,
	0x09, 0x0A, 0x0B, 0x0C, 0x0D,
	0x0E, 0x0F, 0x10, 0x11, 0x12
};

const uint8 LoLEngine::_chargenFrameTableFloppy[] = {
	0,  1,  2,  3,  4,  5,  4,  3,  2,
	1,  0,  0,  1,  2,  3,  4,  5,  6,
	7,  8,  9, 10, 11, 12, 13, 14, 15
};

const uint16 LoLEngine::_selectionPosTable[] = {
	0x6F, 0x00, 0x8F, 0x00, 0xAF, 0x00,  0xCF, 0x00,
	0xEF, 0x00, 0x6F, 0x20, 0x8F, 0x20,  0xAF, 0x20,
	0xCF, 0x20, 0xEF, 0x20, 0x6F, 0x40,  0x8F, 0x40,
	0xAF, 0x40, 0xCF, 0x40, 0xEF, 0x40, 0x10F, 0x00
};

const uint8 LoLEngine::_selectionChar1IdxTable[] = {
	0, 0, 5, 5, 5, 5, 5, 5,
	5, 5, 5, 0, 0, 5, 5, 5,
	5, 5, 5, 5, 0, 0, 5, 5,
	5, 5, 5
};

const uint8 LoLEngine::_selectionChar2IdxTable[] = {
	1, 1, 6, 6, 1, 1, 6, 6,
	6, 6, 6, 6, 6, 1, 1, 6,
	6, 6, 1, 1, 6, 6, 6, 6,
	6, 6, 6
};

const uint8 LoLEngine::_selectionChar3IdxTable[] = {
	2, 2, 7, 7, 7, 7, 2, 2,
	7, 7, 7, 7, 7, 7, 7, 2,
	2, 7, 7, 7, 7, 2, 2, 7,
	7, 7, 7
};

const uint8 LoLEngine::_selectionChar4IdxTable[] = {
	3, 3, 8, 8, 8, 8, 3, 3,
	8, 8, 3, 3, 8, 8, 8, 8,
	8, 8, 8, 8, 8, 3, 3, 8,
	8, 8, 8
};

const uint8 LoLEngine::_reminderChar1IdxTable[] = {
	4, 4, 4, 5, 5, 5, 5, 5,
	5, 5, 5, 5, 5, 5, 5, 5,
	5
};

const uint8 LoLEngine::_reminderChar2IdxTable[] = {
	9, 9, 9, 6, 6, 6, 6, 6,
	6, 6, 6, 6, 6, 6, 6, 6,
	6
};

const uint8 LoLEngine::_reminderChar3IdxTable[] = {
	0xE, 0xE, 0xE, 0x7, 0x7, 0x7, 0x7, 0x7,
	0x7, 0x7, 0x7, 0x7, 0x7, 0x7, 0x7, 0x7,
	0x7
};

const uint8 LoLEngine::_reminderChar4IdxTable[] = {
	0xF, 0xF, 0xF, 0x8, 0x8, 0x8, 0x8, 0x8,
	0x8, 0x8, 0x8, 0x8, 0x8, 0x8, 0x8, 0x8,
	0x8
};

const uint8 LoLEngine::_selectionAnimIndexTable[] = {
	0, 5, 1, 6, 2, 7, 3, 8
};

const uint8 LoLEngine::_charInfoFrameTable[] = {
	0x0, 0x7, 0x8, 0x9, 0xA, 0xB, 0xA, 0x9,
	0x8, 0x7, 0x0, 0x0, 0x7, 0x8, 0x9, 0xA,
	0xB, 0xA, 0x9, 0x8, 0x7, 0x0, 0x0, 0x7,
	0x8, 0x9, 0xA, 0xB, 0xA, 0x9, 0x8, 0x7
};

const uint8 LoLEngine::_clock2Timers[] = {
	0x00, 0x10, 0x11, 0x03, 0x04, 0x50,
	0x51, 0x52, 0x08, 0x09, 0x0A
};

const uint8 LoLEngine::_numClock2Timers = ARRAYSIZE(LoLEngine::_clock2Timers);

const int8 LoLEngine::_mapCoords[12][4] = {
	{  0,  7,  0, -5 }, { -5,  0,  6,  0 }, {  7,  5,  7,  1 },
	{  5,  6,  4,  6 }, {  0,  7,  0, -1 }, { -3,  0,  6,  0 },
	{  6,  7,  6, -3 }, { -3,  5,  6,  5 }, {  1,  5,  1,  1 },
	{  3,  1,  3,  1 }, { -1,  6, -1, -8 }, { -7, -1,  5, -1 }
};

// Most of these settings won't get used in LOL, since the engine was already finished when these were introduced.
// And it is hardly worth the time to add any usage for this, since the only significant version difference would
// be the PC-98 16 color version. That said, I have filled all the unused parts of the struct with zeroes.
const KyraRpgGUISettings LoLEngine::_guiSettings = {
	{ _dlgButtonPosX_Def, _dlgButtonPosY_Def, 144, 254, false, 74, 9, 2, 80, { 0, 0 }, { 0, 0 }, { 0, 0 } },
	{ 136, 251, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
	{	{ 0, 0, 0 }, { 0, 0, 0 }, 0, 0,
		{ 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 },
		{ 0, 0, 0 }, { 0, 0, 0, 0, 0, 0 },
		{ 0, 0, 0 }, { 0, 0, 0 }, 0, 0, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0 }, 0,
		0, 0, 0, 0, 0, 0
	},
	{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
	{ 0, { 0, 0, 0 }, 0, 0, 0, 0, 0, { 0, 0, 0 } },
	{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, { 0, 0, 0, 0 }, { 0, 0, 0 } }
};

const KyraRpgGUISettings LoLEngine::_guiSettingsZH = {
	{ _dlgButtonPosX_Def, _dlgButtonPosY_Def, 144, 254, false, 68, 18, 2, 66, { 0, 0 }, { 0, 0 }, { 0, 0 } },
	{ 136, 251, -1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
	{	{ 0, 0, 0 }, { 0, 0, 0 }, 0, 0,
		{ 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 },
		{ 0, 0, 0 }, { 0, 0, 0, 0, 0, 0 },
		{ 0, 0, 0 }, { 0, 0, 0 }, 0, 0, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0 }, 0,
		0, 0, 0, 0, 0, 0
	},
	{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
	{ 0, { 0, 0, 0 }, 0, 0, 0, 0, 0, { 0, 0, 0 } },
	{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, { 0, 0, 0, 0 }, { 0, 0, 0 } }
};

const MistOfDoomAnimData LoLEngine::_mistAnimData[] = {
	{  0,   7,   7,  13, 155 },
	{  0,  16,  16,  17, 155 },
	{  0,  24,  24,  24, 174 },
	{  0,  19,  19,  19, 174 },
	{  0,  16,  16,  17, 175 },
};

const char *const LoLEngine::_outroShapeFileTable[] = {
	"AMAZON.SHP", "ARCHRSLG.SHP", "AVIANWRM.SHP", "BANDIT.SHP", "BOAR.SHP", "CABAL.SHP",
	"GUARD.SHP", "HAG.SHP", "HORNET.SHP", "HURZELL.SHP", "IRONGRZR.SHP", "KNOWLES.SHP",
	"LIZARD.SHP", "MANTHA.SHP", "MINOTAUR.SHP", "MORIBUND.SHP", "ORC.SHP", "ORCLDR.SHP",
	"PENTROG.SHP", "RATMAN.SHP", "ROCKLING.SHP", "SCAVNGR.SHP", "STARK.SHP",
	"SWAMPCIT.SHP", "SWAMPMON.SHP", "THUG.SHP", "VIPER.SHP", "XEOB.SHP"
};

const uint8 LoLEngine::_outroFrameTable[] = {
	 0,  0,  0,  0,  0,  1,  2,  3,
	 0,  1,  2,  3,  8,  9, 10, 11,
	 8,  9, 10, 11,  4,  5,  6,  7
};

const int16 LoLEngine::_outroRightMonsterPos[] = {
	205,  55, 205,  55, 205,  55, 205,  55,
	205,  56, 207,  57, 208,  58, 210,  59,
	213,  60, 216,  61, 220,  61, 225,  61,
	230,  61, 235,  61, 240,  61, 240,  61,
	240,  61, 240,  61, 240,  61, 240,  61,
	240,  61, 265,  61, 290,  61, 315,  61
};

const int16 LoLEngine::_outroLeftMonsterPos[] = {
	 92,  55,  92,  55,  92,  55,  92,  55,
	 92,  56,  90,  57,  85,  58,  77,  59,
	 67,  60,  57,  61,  47,  61,  35,  61,
	 35,  61,  35,  61,  35,  61,  35,  61,
	 35,  61,  35,  61,  35,  61,  35,  61,
	 35,  61,  10,  61, -20,  61, -45,  61
};

const int16 LoLEngine::_outroRightDoorPos[] = {
	200,  41, 200,  29, 200,  17, 200,   5,
	200,  -7, 200,  -7, 200,  -7, 200,  -7,
	200,   5, 200,  17, 200,  29, 200,  41,
	200,  41, 200,  41, 200,  41, 200,  41,
	200,  41, 200,  41, 200,  41, 200,  41,
	200,  41, 200,  41, 200,  41, 200,  41
};

const int16 LoLEngine::_outroLeftDoorPos[] = {
	 72,  41,  72,  29,  72,  17,  72,   5,
	 72,  -7,  72,  -7,  72,  -7,  72,  -7,
	 72,   5,  72,  17,  72,  29,  72,  41,
	 72,  41,  72,  41,  72,  41,  72,  41,
	 72,  41,  72,  41,  72,  41,  72,  41,
	 72,  41,  72,  41,  72,  41,  72,  41
};

const int LoLEngine::_outroMonsterScaleTableX[] = {
	0x050, 0x050, 0x050, 0x050, 0x050, 0x05D, 0x070, 0x085,
	0x0A0, 0x0C0, 0x0E2, 0x100, 0x100, 0x100, 0x100, 0x100,
	0x100, 0x100, 0x100, 0x100, 0x100, 0x100, 0x100, 0x100
};

const int LoLEngine::_outroMonsterScaleTableY[] = {
	0x04C, 0x04C, 0x04C, 0x04C, 0x04C, 0x059, 0x06B, 0x080,
	0x099, 0x0B8, 0x0D9, 0x100, 0x100, 0x100, 0x100, 0x100,
	0x100, 0x100, 0x100, 0x100, 0x100, 0x100, 0x100, 0x100
};

} // End of namespace Kyra

#endif
