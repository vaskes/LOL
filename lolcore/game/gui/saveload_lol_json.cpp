/*
 * gui/saveload_lol_json.cpp
 *
 * The savegame of the port is a JSON document.
 *
 * The savegame of the port used to be the binary savegame of the engine of
 * ScummVM: a gzip stream with the header "WWSV" and the state of the game
 * in it, field after field, without a name.  A savegame of that kind is
 * read by the program that wrote it and by nobody else: it cannot be read
 * by eye, it cannot be diffed, and it cannot be edited by hand.
 *
 * The savegame of the port is a JSON document now.  The fields are named
 * after the fields of the savegame of the original game, the way the RE
 * repository of the game names them (KForestland/lands-of-lore-1-re:
 * docs/savegame_format.md, tools/save_reader.py): the party is
 * "characters", the state is "state", the items are "items", the levels are
 * "levels", and the name of a field is the name of the field.
 *
 * The savegame of the original game (the files _SAVEnnn.DAT of the CD) is
 * still read as it is: it is the file of 1994, and the port reads it the
 * way the oracle reads it.  The savegames of the old binary format of the
 * port are read as well, so that a player does not lose his saves.
 *
 * This file is our own code.  Licence: GPLv3, as the tree.
 */

#ifdef ENABLE_LOL

#include "game/engine/lol.h"
#include "game/graphics/screen_lol.h"
#include "game/resource/lol_json.h"

#include "platform/lol_stream.h"
#include "host/lol_host.h"

#include <cstdio>
#include <cstring>
#include <memory>
#include <string>
#include <vector>

namespace Kyra {

namespace {

/**
 * The writer of the document.
 *
 * The document is written for a person: one field per line, the fields of
 * an object indented, the arrays of numbers on one line each.  A savegame
 * of the port is meant to be read, diffed and edited by hand.
 */
class JsonWriter {
public:
	explicit JsonWriter(std::string &out) : _out(out) {}

	void beginRoot() {
		_out += "{\n";
		_depth = 1;
		_first.push_back(true);
	}

	void endRoot() {
		_depth = 0;
		_first.pop_back();
		_out += "\n}\n";
	}

	void beginObject(const char *name) {
		key(name);
		_out += "{\n";
		_depth++;
		_first.push_back(true);
	}

	void beginItemObject() {
		separator();
		_out += "{\n";
		_depth++;
		_first.push_back(true);
	}

	void endObject() {
		_depth--;
		_first.pop_back();
		_out += "\n";
		indent();
		_out += "}";
	}

	void beginArray(const char *name) {
		key(name);
		_out += "[\n";
		_depth++;
		_first.push_back(true);
	}

	void endArray() {
		_depth--;
		_first.pop_back();
		_out += "\n";
		indent();
		_out += "]";
	}

	void field(const char *name, int64_t value) {
		key(name);
		_out += std::to_string(value);
	}

	void field(const char *name, bool value) {
		key(name);
		_out += value ? "true" : "false";
	}

	void field(const char *name, const char *value) {
		key(name);
		_out += "\"";
		_out += escape(value);
		_out += "\"";
	}

	void item(int64_t value) {
		separator();
		_out += std::to_string(value);
	}

	void item(const char *value) {
		separator();
		_out += "\"";
		_out += escape(value);
		_out += "\"";
	}

private:
	void key(const char *name) {
		separator();
		_out += "\"";
		_out += escape(name);
		_out += "\": ";
	}

	void separator() {
		if (!_first.empty()) {
			if (!_first.back())
				_out += ",";
			_first.back() = false;
		}
		_out += "\n";
		indent();
	}

	void indent() {
		for (int i = 0; i < _depth; i++)
			_out += " ";
	}

	static std::string escape(const char *text) {
		std::string out;
		for (const char *p = text; p && *p; ++p) {
			switch (*p) {
			case '"':
				out += "\\\"";
				break;
			case '\\':
				out += "\\\\";
				break;
			case '\n':
				out += "\\n";
				break;
			case '\r':
				out += "\\r";
				break;
			case '\t':
				out += "\\t";
				break;
			default:
				if ((uint8)*p < 0x20) {
					char buffer[8];
					snprintf(buffer, sizeof(buffer), "\\u%04x", (uint8)*p);
					out += buffer;
				} else {
					out += *p;
				}
			}
		}
		return out;
	}

	std::string &_out;
	int _depth = 0;
	std::vector<bool> _first;
};

/** The bytes of a block as a string of hex: the walls and the flags of a level. */
std::string hexOf(const uint8 *data, size_t size) {
	static const char digits[] = "0123456789abcdef";
	std::string out;
	out.reserve(size * 2);
	for (size_t i = 0; i < size; i++) {
		out += digits[data[i] >> 4];
		out += digits[data[i] & 0x0F];
	}
	return out;
}

/** The bytes of a block out of a string of hex. */
bool unhex(const std::string &text, std::vector<uint8> &data, size_t size) {
	if (text.size() != size * 2)
		return false;
	data.resize(size);
	for (size_t i = 0; i < size; i++) {
		int value = 0;
		for (int half = 0; half < 2; half++) {
			const char c = text[i * 2 + half];
			int digit = -1;
			if (c >= '0' && c <= '9')
				digit = c - '0';
			else if (c >= 'a' && c <= 'f')
				digit = c - 'a' + 10;
			else if (c >= 'A' && c <= 'F')
				digit = c - 'A' + 10;
			if (digit < 0)
				return false;
			value = value * 16 + digit;
		}
		data[i] = (uint8)value;
	}
	return true;
}

// --- the reader of the document --------------------------------------------

/** The member of an object. The error says what is wrong when it is not there. */
const lol::JSONValue *memberOf(const lol::JSONValue *object, const char *name, std::string &error) {
	if (!object || !object->isObject()) {
		error = "the value is not an object";
		return nullptr;
	}
	const lol::JSONValue *value = object->member(name);
	if (!value) {
		error = std::string("the member '") + name + "' is not there";
		return nullptr;
	}
	return value;
}

/** A whole number out of an object. */
bool intOf(const lol::JSONValue *object, const char *name, int64_t &value, std::string &error) {
	const lol::JSONValue *member = memberOf(object, name, error);
	if (!member)
		return false;
	if (!member->isNumber() || !member->isInteger()) {
		error = std::string("the member '") + name + "' is not a whole number";
		return false;
	}
	value = member->asInteger();
	return true;
}

/** A number of an object, as the type of the field of the game. */
template <typename T>
bool numberOf(const lol::JSONValue *object, const char *name, T &value, std::string &error) {
	int64_t number = 0;
	if (!intOf(object, name, number, error))
		return false;
	value = (T)number;
	return true;
}

/** A string out of an object. */
bool stringOf(const lol::JSONValue *object, const char *name, std::string &value, std::string &error) {
	const lol::JSONValue *member = memberOf(object, name, error);
	if (!member)
		return false;
	if (!member->isString()) {
		error = std::string("the member '") + name + "' is not a string";
		return false;
	}
	value = member->asString();
	return true;
}

/** An array of whole numbers out of an object. */
template <typename T>
bool arrayOf(const lol::JSONValue *object, const char *name, T *values, size_t count, std::string &error) {
	const lol::JSONValue *member = memberOf(object, name, error);
	if (!member)
		return false;
	if (!member->isArray() || member->items().size() != count) {
		error = std::string("the member '") + name + "' is not an array of " + std::to_string(count) + " numbers";
		return false;
	}
	for (size_t i = 0; i < count; i++) {
		const lol::JSONValue *item = member->items()[i].get();
		if (!item->isNumber() || !item->isInteger()) {
			error = std::string("the member '") + name + "' holds something that is not a whole number";
			return false;
		}
		values[i] = (T)item->asInteger();
	}
	return true;
}

} // namespace

/**
 * The savegame of the port, written as a JSON document.
 */
lol::Error LoLEngine::saveGameStateJson(int slot, const char *saveName) {
	const char *fileName = getSavegameFilename(slot);

	completeDoorOperations();
	generateTempData();

	std::string text;
	JsonWriter json(text);
	json.beginRoot();
	json.field("format", "lol-savegame");
	json.field("version", (int64_t)1);
	json.field("description", saveName ? saveName : "");

	TimeDate td;
	_host->getTimeAndDate(td);
	char stamp[32];
	snprintf(stamp, sizeof(stamp), "%04d-%02d-%02d %02d:%02d:%02d",
	         td.tm_year + 1900, td.tm_mon + 1, td.tm_mday, td.tm_hour, td.tm_min, td.tm_sec);
	json.field("saved_at", stamp);
	json.field("play_seconds", (int64_t)_totalPlaySecs);

	// the party
	json.beginArray("characters");
	for (int i = 0; i < 4; i++) {
		const LoLCharacter *c = &_characters[i];
		char name[sizeof(c->name) + 1];
		memcpy(name, c->name, sizeof(c->name));
		name[sizeof(c->name)] = 0;
		json.beginItemObject();
		json.field("flags", (int64_t)c->flags);
		json.field("name", name);
		json.field("race_class_sex", (int64_t)c->raceClassSex);
		json.field("id", (int64_t)c->id);
		json.field("face", (int64_t)c->curFaceFrame);
		json.field("temp_face", (int64_t)c->tempFaceFrame);
		json.field("scream_sound", (int64_t)c->screamSfx);
		json.beginArray("item_might");
		for (int ii = 0; ii < 8; ii++)
			json.item((int64_t)c->itemsMight[ii]);
		json.endArray();
		json.beginArray("protection_against");
		for (int ii = 0; ii < 8; ii++)
			json.item((int64_t)c->protectionAgainstItems[ii]);
		json.endArray();
		json.field("item_protection", (int64_t)c->itemProtection);
		json.field("hp", (int64_t)c->hitPointsCur);
		json.field("hp_max", (int64_t)c->hitPointsMax);
		json.field("mp", (int64_t)c->magicPointsCur);
		json.field("mp_max", (int64_t)c->magicPointsMax);
		json.field("field_41", (int64_t)c->field_41);
		json.field("damage_suffered", (int64_t)c->damageSuffered);
		json.field("weapon_hit", (int64_t)c->weaponHit);
		json.field("total_might_mod", (int64_t)c->totalMightModifier);
		json.field("total_protection_mod", (int64_t)c->totalProtectionModifier);
		json.field("might_mod", (int64_t)c->might);
		json.field("protection_mod", (int64_t)c->protection);
		json.field("next_anim_update", (int64_t)c->nextAnimUpdateCountdown);
		json.beginArray("items");
		for (int ii = 0; ii < 11; ii++)
			json.item((int64_t)c->items[ii]);
		json.endArray();
		json.beginArray("skill_levels");
		for (int ii = 0; ii < 3; ii++)
			json.item((int64_t)c->skillLevels[ii]);
		json.endArray();
		json.beginArray("skill_modifiers");
		for (int ii = 0; ii < 3; ii++)
			json.item((int64_t)c->skillModifiers[ii]);
		json.endArray();
		json.beginArray("experience");
		for (int ii = 0; ii < 3; ii++)
			json.item((int64_t)c->experiencePts[ii]);
		json.endArray();
		json.beginArray("update_events");
		for (int ii = 0; ii < 5; ii++)
			json.item((int64_t)c->characterUpdateEvents[ii]);
		json.endArray();
		json.beginArray("update_delays");
		for (int ii = 0; ii < 5; ii++)
			json.item((int64_t)c->characterUpdateDelay[ii]);
		json.endArray();
		json.endObject();
	}
	json.endArray();

	// the state of the game
	json.beginObject("state");
	json.field("block", (int64_t)_currentBlock);
	json.field("x", (int64_t)_partyPosX);
	json.field("y", (int64_t)_partyPosY);
	json.field("update_flags", (int64_t)_updateFlags);
	json.field("script_direction", (int64_t)_scriptDirection);
	json.field("selected_spell", (int64_t)_selectedSpell);
	json.field("scene_default_update", (int64_t)_sceneDefaultUpdate);
	json.field("compass_broken", (int64_t)_compassBroken);
	json.field("drain_magic", (int64_t)_drainMagic);
	json.field("facing", (int64_t)_currentDirection);
	json.field("compass_direction", (int64_t)_compassDirection);
	json.field("selected_character", (int64_t)_selectedCharacter);
	json.field("level", (int64_t)_currentLevel);
	json.beginArray("inventory");
	for (int i = 0; i < 48; i++)
		json.item((int64_t)_inventory[i]);
	json.endArray();
	json.field("inventory_scroll", (int64_t)_inventoryCurItem);
	json.field("hand_item", (int64_t)_itemInHand);
	json.field("last_mouse_region", (int64_t)_lastMouseRegion);
	// the flags of the game: the ones that are set, as the RE repository
	// writes them
	json.beginArray("flags_set");
	for (uint i = 0; i < ARRAYSIZE(_flagsTable); i++)
		for (uint k = 0; k < 8; k++)
			if (_flagsTable[i] & (1 << k))
				json.item((int64_t)(i * 8 + k));
	json.endArray();
	json.beginArray("script_globals");
	for (int i = 0; i < 24; i++)
		json.item((int64_t)_globalScriptVars[i]);
	json.endArray();
	json.field("brightness", (int64_t)_brightness);
	json.field("lamp_oil", (int64_t)_lampOilStatus);
	json.field("lamp_effect", (int64_t)_lampEffect);
	json.field("money", (int64_t)_credits);
	json.beginArray("secondary_globals");
	for (int i = 0; i < 8; i++)
		json.item((int64_t)_globalScriptVars2[i]);
	json.endArray();
	json.beginArray("spells_available");
	for (int i = 0; i < 7; i++)
		json.item((int64_t)_availableSpells[i]);
	json.endArray();
	json.field("level_mask", (int64_t)_hasTempDataFlags);
	json.endObject();

	// the items of the game: the free slots are free and are not written
	// The items of the field of the current level hang on its blocks with
	// the level -1 (the mark of the attached object).  The savegame holds
	// the number of the level the item belongs to: the mark of the field
	// of the current level is written as the number of this level, the
	// same way as resetItems() of the original engine stamps it before its
	// write.  The state in memory is not changed by the write.
	json.beginArray("items");
	for (int i = 0; i < 400; i++) {
		const LoLItem *t = &_itemsInPlay[i];
		if (t->shpCurFrame_flg & 0x8000)
			continue;
		const int itemLevel = (t->level == -1 && t->block) ? _currentLevel : (int)t->level;
		json.beginItemObject();
		json.field("handle", (int64_t)i);
		json.field("next_assigned", (int64_t)t->nextAssignedObject);
		json.field("next_draw", (int64_t)t->nextDrawObject);
		json.field("flying_height", (int64_t)t->flyingHeight);
		json.field("block", (int64_t)t->block);
		json.field("x", (int64_t)t->x);
		json.field("y", (int64_t)t->y);
		json.field("level", (int64_t)itemLevel);
		json.field("property", (int64_t)t->itemPropertyIndex);
		json.field("shape_and_flags", (int64_t)t->shpCurFrame_flg);
		json.endObject();
	}
	json.endArray();

	// the levels of the game
	json.beginObject("levels");
	for (int i = 0; i < 29; i++) {
		if (!(_hasTempDataFlags & (1 << i)))
			continue;
		const LevelTempData *l = _lvlTempData[i];
		if (!l)
			continue;
		char name[16];
		snprintf(name, sizeof(name), "%d", i + 1);
		json.beginObject(name);
		json.field("difficulty", (int64_t)l->monsterDifficulty);
		json.field("changed_walls", hexOf(l->wallsXorData, 4096).c_str());
		std::vector<uint8> blockFlags(1024);
		for (int ii = 0; ii < 1024; ii++)
			blockFlags[ii] = (uint8)(l->flags[ii] & 0xFF);
		json.field("block_flags", hexOf(blockFlags.data(), blockFlags.size()).c_str());

		const LoLMonster *lm = reinterpret_cast<const LoLMonster *>(l->monsters);
		json.beginArray("monsters");
		for (int ii = 0; ii < 30; ii++) {
			const LoLMonster *m = &lm[ii];
			json.beginItemObject();
			json.field("next_assigned", (int64_t)m->nextAssignedObject);
			json.field("next_draw", (int64_t)m->nextDrawObject);
			json.field("flying_height", (int64_t)m->flyingHeight);
			json.field("block", (int64_t)m->block);
			json.field("x", (int64_t)m->x);
			json.field("y", (int64_t)m->y);
			json.field("shift_step", (int64_t)m->shiftStep);
			json.field("dest_x", (int64_t)m->destX);
			json.field("dest_y", (int64_t)m->destY);
			json.field("dest_direction", (int64_t)m->destDirection);
			json.field("hit_offset_x", (int64_t)m->hitOffsX);
			json.field("hit_offset_y", (int64_t)m->hitOffsY);
			json.field("subframe", (int64_t)m->currentSubFrame);
			json.field("mode", (int64_t)m->mode);
			json.field("fight_tick", (int64_t)m->fightCurTick);
			json.field("id", (int64_t)m->id);
			json.field("direction", (int64_t)m->direction);
			json.field("facing", (int64_t)m->facing);
			json.field("flags", (int64_t)m->flags);
			json.field("damage_received", (int64_t)m->damageReceived);
			json.field("hp", (int64_t)m->hitPoints);
			json.field("speed_tick", (int64_t)m->speedTick);
			json.field("type", (int64_t)m->type);
			json.field("ranged_attacks", (int64_t)m->numDistAttacks);
			json.field("ranged_weapon", (int64_t)m->curDistWeapon);
			json.field("ranged_tick", (int64_t)m->distAttackTick);
			json.field("assigned_item", (int64_t)m->assignedItems);
			json.beginArray("equipment_shapes");
			for (int iii = 0; iii < 4; iii++)
				json.item((int64_t)m->equipmentShapes[iii]);
			json.endArray();
			json.endObject();
		}
		json.endArray();

		const FlyingObject *lf = reinterpret_cast<const FlyingObject *>(l->flyingObjects);
		json.beginArray("flying_objects");
		for (int ii = 0; ii < _numFlyingObjects; ii++) {
			const FlyingObject *m = &lf[ii];
			json.beginItemObject();
			json.field("enabled", (int64_t)m->enable);
			json.field("type", (int64_t)m->objectType);
			json.field("attacker", (int64_t)m->attackerId);
			json.field("item", (int64_t)m->item);
			json.field("x", (int64_t)m->x);
			json.field("y", (int64_t)m->y);
			json.field("flying_height", (int64_t)m->flyingHeight);
			json.field("direction", (int64_t)m->direction);
			json.field("distance", (int64_t)m->distance);
			json.field("field_D", (int64_t)m->field_D);
			json.field("c", (int64_t)m->c);
			json.field("flags", (int64_t)m->flags);
			json.field("wall_flags", (int64_t)m->wallFlags);
			json.endObject();
		}
		json.endArray();
		json.endObject();
	}
	json.endObject();
	json.endRoot();

	lol::WriteStream *out = _saveFileMan->openForSaving(fileName);
	if (!out)
		return lol::Error(lol::kWriteError, "the save game cannot be written");

	out->write(text.data(), (uint32_t)text.size());
	out->finalize();

	if (out->err()) {
		warning("Can't write file '%s'. (Disk full?)", fileName);
		delete out;
		return lol::kUnknownError;
	}

	delete out;
	debugC(1, kDebugLevelMain, "Saved game '%s.'", saveName);
	printf("lolcore: the savegame is written: the slot %d, the name \"%s\", the play seconds %d\n",
	       slot, saveName ? saveName : "", (int)_totalPlaySecs);
	return lol::kNoError;
}


/**
 * The savegame of the port, read out of a JSON document.
 */
lol::Error LoLEngine::loadGameStateJson(lol::ReadStream *in) {
	// the whole document
	std::string text;
	uint8 buffer[8192];
	while (!in->eos()) {
		const uint32 got = in->read(buffer, sizeof(buffer));
		if (got == 0)
			break;
		text.append((const char *)buffer, got);
	}

	std::string error;
	std::unique_ptr<lol::JSONValue> root = lol::JSONValue::parse(text.data(), text.size(), error);
	if (!root || !root->isObject()) {
		warning("The savegame is not a JSON document: %s", error.c_str());
		return lol::Error(lol::kReadError, "the save game is not a JSON document");
	}

	const auto broken = [&error]() {
		warning("The savegame is broken: %s", error.c_str());
		return lol::Error(lol::kReadError, "the save game is broken");
	};

	// the format of the document
	const lol::JSONValue *format = root->member("format");
	if (!format || !format->isString() || format->asString() != "lol-savegame") {
		warning("The savegame is not a savegame of the port");
		return lol::Error(lol::kReadError, "the save game is not a savegame of the port");
	}
	const lol::JSONValue *version = root->member("version");
	if (!version || !version->isNumber() || !version->isInteger() || version->asInteger() != 1) {
		warning("The savegame is of a version the port does not know");
		return lol::Error(lol::kReadError, "the save game is of an unknown version");
	}

	// The seconds of the play come back with the savegame: the game
	// continues the clock of the savegame that was loaded.  The engine
	// of ScummVM does the same with the seconds of the header of its
	// own savegame (restartPlayTimerAt).
	const lol::JSONValue *playSeconds = root->member("play_seconds");
	if (!playSeconds || !playSeconds->isNumber() || !playSeconds->isInteger() || playSeconds->asInteger() < 0) {
		warning("The savegame has no seconds of play");
		return lol::Error(lol::kReadError, "the save game has no seconds of play");
	}
	restartPlayTimerAt((uint32)playSeconds->asInteger());

	// the party
	const uint16 *cdf[] = { _charDefsMan, _charDefsWoman, _charDefsKieran, _charDefsMan, _charDefsAkshel };
	const lol::JSONValue *characters = root->member("characters");
	if (!characters || !characters->isArray() || characters->items().size() != 4) {
		warning("The savegame has no party of four");
		return lol::Error(lol::kReadError, "the save game has no party of four");
	}
	for (int i = 0; i < 4; i++) {
		const lol::JSONValue *c = characters->items()[i].get();
		LoLCharacter *ch = &_characters[i];
		std::string name;
		if (!numberOf(c, "flags", ch->flags, error) ||
		    !stringOf(c, "name", name, error) ||
		    !numberOf(c, "race_class_sex", ch->raceClassSex, error) ||
		    !numberOf(c, "id", ch->id, error) ||
		    !numberOf(c, "face", ch->curFaceFrame, error) ||
		    !numberOf(c, "temp_face", ch->tempFaceFrame, error) ||
		    !numberOf(c, "scream_sound", ch->screamSfx, error) ||
		    !arrayOf(c, "item_might", ch->itemsMight, 8, error) ||
		    !arrayOf(c, "protection_against", ch->protectionAgainstItems, 8, error) ||
		    !numberOf(c, "item_protection", ch->itemProtection, error) ||
		    !numberOf(c, "hp", ch->hitPointsCur, error) ||
		    !numberOf(c, "hp_max", ch->hitPointsMax, error) ||
		    !numberOf(c, "mp", ch->magicPointsCur, error) ||
		    !numberOf(c, "mp_max", ch->magicPointsMax, error) ||
		    !numberOf(c, "field_41", ch->field_41, error) ||
		    !numberOf(c, "damage_suffered", ch->damageSuffered, error) ||
		    !numberOf(c, "weapon_hit", ch->weaponHit, error) ||
		    !numberOf(c, "total_might_mod", ch->totalMightModifier, error) ||
		    !numberOf(c, "total_protection_mod", ch->totalProtectionModifier, error) ||
		    !numberOf(c, "might_mod", ch->might, error) ||
		    !numberOf(c, "protection_mod", ch->protection, error) ||
		    !numberOf(c, "next_anim_update", ch->nextAnimUpdateCountdown, error) ||
		    !arrayOf(c, "items", ch->items, 11, error) ||
		    !arrayOf(c, "skill_levels", ch->skillLevels, 3, error) ||
		    !arrayOf(c, "skill_modifiers", ch->skillModifiers, 3, error) ||
		    !arrayOf(c, "experience", ch->experiencePts, 3, error) ||
		    !arrayOf(c, "update_events", ch->characterUpdateEvents, 5, error) ||
		    !arrayOf(c, "update_delays", ch->characterUpdateDelay, 5, error))
			return broken();

		memset(ch->name, 0, sizeof(ch->name));
		memcpy(ch->name, name.data(), name.size() < sizeof(ch->name) ? name.size() : sizeof(ch->name));

		if (ch->flags & 1) {
			loadCharFaceShapes(i, ch->id);
			ch->defaultModifiers = cdf[ch->raceClassSex];
		}
	}

	// the state of the game
	const lol::JSONValue *state = root->member("state");
	if (!state || !state->isObject()) {
		warning("The savegame has no state");
		return lol::Error(lol::kReadError, "the save game has no state");
	}
	if (!numberOf(state, "block", _currentBlock, error) ||
	    !numberOf(state, "x", _partyPosX, error) ||
	    !numberOf(state, "y", _partyPosY, error) ||
	    !numberOf(state, "update_flags", _updateFlags, error) ||
	    !numberOf(state, "script_direction", _scriptDirection, error) ||
	    !numberOf(state, "selected_spell", _selectedSpell, error) ||
	    !numberOf(state, "scene_default_update", _sceneDefaultUpdate, error) ||
	    !numberOf(state, "compass_broken", _compassBroken, error) ||
	    !numberOf(state, "drain_magic", _drainMagic, error) ||
	    !numberOf(state, "facing", _currentDirection, error) ||
	    !numberOf(state, "compass_direction", _compassDirection, error) ||
	    !numberOf(state, "selected_character", _selectedCharacter, error) ||
	    !numberOf(state, "level", _currentLevel, error) ||
	    !arrayOf(state, "inventory", _inventory, 48, error) ||
	    !numberOf(state, "inventory_scroll", _inventoryCurItem, error) ||
	    !numberOf(state, "hand_item", _itemInHand, error) ||
	    !numberOf(state, "last_mouse_region", _lastMouseRegion, error) ||
	    !arrayOf(state, "script_globals", _globalScriptVars, 24, error) ||
	    !numberOf(state, "brightness", _brightness, error) ||
	    !numberOf(state, "lamp_oil", _lampOilStatus, error) ||
	    !numberOf(state, "lamp_effect", _lampEffect, error) ||
	    !numberOf(state, "money", _credits, error) ||
	    !arrayOf(state, "secondary_globals", _globalScriptVars2, 8, error) ||
	    !arrayOf(state, "spells_available", _availableSpells, 7, error) ||
	    !numberOf(state, "level_mask", _hasTempDataFlags, error))
		return broken();

	// The eighth spell of the array is not a part of the savegame of
	// 1994: the savegame holds seven of them, and the reader of the
	// binary savegame of the engine of ScummVM leaves the eighth alone.
	// The reader of the port does the same.

	// the flags of the game: the ones that are set
	const lol::JSONValue *flags = memberOf(state, "flags_set", error);
	if (!flags || !flags->isArray())
		return broken();
	memset(_flagsTable, 0, sizeof(_flagsTable));
	for (const std::unique_ptr<lol::JSONValue> &item : flags->items()) {
		if (!item->isNumber() || !item->isInteger()) {
			error = "the member 'flags_set' holds something that is not a whole number";
			return broken();
		}
		const int64_t id = item->asInteger();
		if (id < 0 || id >= (int64_t)(ARRAYSIZE(_flagsTable) * 8)) {
			error = "the member 'flags_set' holds a flag that is not there";
			return broken();
		}
		_flagsTable[id >> 3] |= (1 << (id & 7));
	}

	// the items of the game: the free slots are free, the used ones are
	// the ones of the document
	for (int i = 0; i < 400; i++) {
		memset(&_itemsInPlay[i], 0, sizeof(LoLItem));
		_itemsInPlay[i].shpCurFrame_flg |= 0x8000;
	}
	const lol::JSONValue *items = root->member("items");
	if (!items || !items->isArray()) {
		warning("The savegame has no items");
		return lol::Error(lol::kReadError, "the save game has no items");
	}
	for (const std::unique_ptr<lol::JSONValue> &entry : items->items()) {
		const lol::JSONValue *item = entry.get();
		int64_t handle = 0;
		if (!intOf(item, "handle", handle, error))
			return broken();
		if (handle < 0 || handle >= 400) {
			error = "the item of the document has a handle that is not there";
			return broken();
		}
		LoLItem *t = &_itemsInPlay[handle];
		if (!numberOf(item, "next_assigned", t->nextAssignedObject, error) ||
		    !numberOf(item, "next_draw", t->nextDrawObject, error) ||
		    !numberOf(item, "flying_height", t->flyingHeight, error) ||
		    !numberOf(item, "block", t->block, error) ||
		    !numberOf(item, "x", t->x, error) ||
		    !numberOf(item, "y", t->y, error) ||
		    !numberOf(item, "level", t->level, error) ||
		    !numberOf(item, "property", t->itemPropertyIndex, error) ||
		    !numberOf(item, "shape_and_flags", t->shpCurFrame_flg, error))
			return broken();
	}

	// The savegames written before the wave W42.85 hold the items of the
	// field of the current level with the level -1 and without the number
	// of the level: the writer did not stamp them.  addLevelItems() of the
	// load of the level asks for the number of the current level, so such
	// items would stay out of the blocks and vanish from the field.  The
	// mark of the attached item is turned into the number of the current
	// level: the load of the level below hangs the item on its block
	// again.  The items of the other levels and the items in the inventory
	// do not have the mark, they are left as they are.
	for (int i = 0; i < 400; i++) {
		LoLItem *t = &_itemsInPlay[i];
		if (!(t->shpCurFrame_flg & 0x8000) && t->level == -1 && t->block)
			t->level = _currentLevel;
	}

	// the levels of the game
	const lol::JSONValue *levels = root->member("levels");
	if (!levels || !levels->isObject()) {
		warning("The savegame has no levels");
		return lol::Error(lol::kReadError, "the save game has no levels");
	}
	for (const std::pair<std::string, std::unique_ptr<lol::JSONValue>> &entry : levels->members()) {
		const int index = atoi(entry.first.c_str()) - 1;
		if (index < 0 || index >= 29) {
			error = "the document holds a level that is not there";
			return broken();
		}
		if (!(_hasTempDataFlags & (1 << index)))
			continue;
		const lol::JSONValue *level = entry.second.get();
		if (!level->isObject()) {
			error = "a level of the document is not an object";
			return broken();
		}

		LevelTempData *l = _lvlTempData[index];
		if (l) {
			delete[] l->wallsXorData;
			delete[] l->flags;
			releaseMonsterTempData(l);
			releaseFlyingObjectTempData(l);
			releaseWallOfForceTempData(l);
			releaseAutoMapTempData(l);
			delete l;
		}

		l = _lvlTempData[index] = new LevelTempData;
		uint8 *wd = new uint8[4096]();
		uint16 *wf = new uint16[1024]();
		LoLMonster *lm = new LoLMonster[30];
		FlyingObject *lf = new FlyingObject[_numFlyingObjects];
		l->wallsXorData = wd;
		l->flags = wf;
		l->monsters = lm;
		l->flyingObjects = lf;

		std::string walls, blockFlags;
		if (!stringOf(level, "changed_walls", walls, error) ||
		    !stringOf(level, "block_flags", blockFlags, error))
			return broken();

		std::vector<uint8> bytes;
		if (!unhex(walls, bytes, 4096)) {
			error = "the walls of a level are not 4096 bytes of hex";
			return broken();
		}
		memcpy(wd, bytes.data(), 4096);
		if (!unhex(blockFlags, bytes, 1024)) {
			error = "the flags of the blocks of a level are not 1024 bytes of hex";
			return broken();
		}
		for (int ii = 0; ii < 1024; ii++)
			wf[ii] = bytes[ii];

		if (!numberOf(level, "difficulty", l->monsterDifficulty, error))
			return broken();

		const lol::JSONValue *monsters = memberOf(level, "monsters", error);
		if (!monsters || !monsters->isArray() || monsters->items().size() != 30) {
			error = "a level of the document does not hold thirty monsters";
			return broken();
		}
		for (int ii = 0; ii < 30; ii++) {
			const lol::JSONValue *m = monsters->items()[ii].get();
			LoLMonster *monster = &lm[ii];
			if (!numberOf(m, "next_assigned", monster->nextAssignedObject, error) ||
			    !numberOf(m, "next_draw", monster->nextDrawObject, error) ||
			    !numberOf(m, "flying_height", monster->flyingHeight, error) ||
			    !numberOf(m, "block", monster->block, error) ||
			    !numberOf(m, "x", monster->x, error) ||
			    !numberOf(m, "y", monster->y, error) ||
			    !numberOf(m, "shift_step", monster->shiftStep, error) ||
			    !numberOf(m, "dest_x", monster->destX, error) ||
			    !numberOf(m, "dest_y", monster->destY, error) ||
			    !numberOf(m, "dest_direction", monster->destDirection, error) ||
			    !numberOf(m, "hit_offset_x", monster->hitOffsX, error) ||
			    !numberOf(m, "hit_offset_y", monster->hitOffsY, error) ||
			    !numberOf(m, "subframe", monster->currentSubFrame, error) ||
			    !numberOf(m, "mode", monster->mode, error) ||
			    !numberOf(m, "fight_tick", monster->fightCurTick, error) ||
			    !numberOf(m, "id", monster->id, error) ||
			    !numberOf(m, "direction", monster->direction, error) ||
			    !numberOf(m, "facing", monster->facing, error) ||
			    !numberOf(m, "flags", monster->flags, error) ||
			    !numberOf(m, "damage_received", monster->damageReceived, error) ||
			    !numberOf(m, "hp", monster->hitPoints, error) ||
			    !numberOf(m, "speed_tick", monster->speedTick, error) ||
			    !numberOf(m, "type", monster->type, error) ||
			    !numberOf(m, "ranged_attacks", monster->numDistAttacks, error) ||
			    !numberOf(m, "ranged_weapon", monster->curDistWeapon, error) ||
			    !numberOf(m, "ranged_tick", monster->distAttackTick, error) ||
			    !numberOf(m, "assigned_item", monster->assignedItems, error) ||
			    !arrayOf(m, "equipment_shapes", monster->equipmentShapes, 4, error))
				return broken();
			monster->properties = &_monsterProperties[monster->type];
		}

		const lol::JSONValue *flying = memberOf(level, "flying_objects", error);
		if (!flying || !flying->isArray() || flying->items().size() != (size_t)_numFlyingObjects) {
			error = "a level of the document does not hold the flying objects";
			return broken();
		}
		for (int ii = 0; ii < _numFlyingObjects; ii++) {
			const lol::JSONValue *m = flying->items()[ii].get();
			FlyingObject *object = &lf[ii];
			if (!numberOf(m, "enabled", object->enable, error) ||
			    !numberOf(m, "type", object->objectType, error) ||
			    !numberOf(m, "attacker", object->attackerId, error) ||
			    !numberOf(m, "item", object->item, error) ||
			    !numberOf(m, "x", object->x, error) ||
			    !numberOf(m, "y", object->y, error) ||
			    !numberOf(m, "flying_height", object->flyingHeight, error) ||
			    !numberOf(m, "direction", object->direction, error) ||
			    !numberOf(m, "distance", object->distance, error) ||
			    !numberOf(m, "field_D", object->field_D, error) ||
			    !numberOf(m, "c", object->c, error) ||
			    !numberOf(m, "flags", object->flags, error) ||
			    !numberOf(m, "wall_flags", object->wallFlags, error))
				return broken();
		}
	}

	// The chains of the blocks belong to the state that is being left: the
	// items of the savegame have taken the places of the old ones, and the
	// level of the savegame is already in _currentLevel.  The load of the
	// level below starts with resetItems(), which stamps every item of the
	// chains with the number of the current level and the number of the
	// block of the chain: left as they are, the chains of the level that
	// was left would stamp the items of the savegame with the number of
	// another level and the block of another level, and the items would
	// vanish from their own level (wave W42.90).  The savegame holds the
	// numbers of the levels and of the blocks of its items itself, and
	// addLevelItems() hangs the items of the current level on the blocks
	// again.  The reader of the binary savegame drops the chains the same
	// way.
	for (int i = 0; i < 1024; i++) {
		LevelBlockProperty *l = &_levelBlockProperties[i];
		l->assignedObjects = l->drawObjects = 0;
		l->direction = 5;
	}

	// the state of the game is in place: the rest of the load is the same
	// as the load of the binary savegame
	calcCharPortraitXpos();
	memset(_moneyColumnHeight, 0, sizeof(_moneyColumnHeight));
	int t = _credits;
	_credits = 0;
	giveCredits(t, 0);
	setHandItem(_itemInHand);
	// The frame of the field (wave W42.75): the loaded save is played in
	// the field of the game with the panel of the atlas on the right.
	_screen->setFrameCinematic(false);
	loadLevel(_currentLevel);
	gui_drawPlayField();

	// The clock of the autosave of the port starts again with the game
	// that was loaded.
	_lastAutosaveSecs = _totalPlaySecs;

	timerSpecialCharacterUpdate(0);
	_flagsTable[73] |= 0x08;

	while (!_screen->isMouseVisible())
		_screen->showMouse();

	return lol::kNoError;
}

/**
 * The instrument of the wave W29: the round trip of the savegame.
 *
 * The savegame is written, read back, written again, read back again and
 * written a third time.  The second and the third document have to be the
 * same: the savegame is a fixed point of the round trip.
 */
void LoLEngine::doSaveGameStateRoundtrip() {
	const int first = 990;
	const int second = 991;
	const int third = 992;

	lol::Error err = saveGameStateIntern(first, "roundtrip 1", nullptr);
	if (!err.isOk()) {
		warning("The instrument of the savegame: the first save was not written");
		printf("lolcore: savegame roundtrip: the first save was not written\n");
		return;
	}
	err = loadGameState(first);
	if (!err.isOk()) {
		warning("The instrument of the savegame: the first save was not read");
		printf("lolcore: savegame roundtrip: the first save was not read\n");
		return;
	}
	err = saveGameStateIntern(second, "roundtrip 2", nullptr);
	if (!err.isOk()) {
		warning("The instrument of the savegame: the second save was not written");
		printf("lolcore: savegame roundtrip: the second save was not written\n");
		return;
	}
	err = loadGameState(second);
	if (!err.isOk()) {
		warning("The instrument of the savegame: the second save was not read");
		printf("lolcore: savegame roundtrip: the second save was not read\n");
		return;
	}
	err = saveGameStateIntern(third, "roundtrip 3", nullptr);
	if (!err.isOk()) {
		warning("The instrument of the savegame: the third save was not written");
		printf("lolcore: savegame roundtrip: the third save was not written\n");
		return;
	}

	printf("lolcore: savegame roundtrip: three savegames written\n");
}

} // namespace Kyra

#endif // ENABLE_LOL
