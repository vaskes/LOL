/*
 * resource/staticres.cpp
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
 * Original: ScummVM, engines/kyra/resource/staticres.cpp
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
#include "game/graphics/screen.h"

#include "platform/lol_endian.h"

namespace Kyra {

/**
 * The file of the tables of the engine.
 *
 * The file is looked up in the tree of the game, next to the other data of
 * the engine: the search of the resources finds it there, the same way it
 * found the archive of the engine data before.
 */
bool StaticResource::loadStaticTableFile() {
	Resource *res = _vm->resource();

	lol::ArchiveMemberList tableFiles;
	res->listFiles(lol::Path(staticTableFilename()), tableFiles);

	bool found = false;
	for (lol::ArchiveMemberList::iterator i = tableFiles.begin(); i != tableFiles.end(); ++i) {
		lol::ReadStream *stream = (*i)->createReadStream();
		if (!stream)
			continue;

		const uint32 size = stream->size();
		std::string text;
		text.resize(size);
		if (size > 0)
			stream->read((uint8 *)&text[0], size);
		delete stream;

		if (!_tables.loadFromMemory(text.data(), text.size()))
			continue;

		// the tables of the file have to be readable one by one, the way the
		// game asks for them
		if (prefetchId(-1)) {
			found = true;
			break;
		}

		unloadId(-1);
		_tables = StaticTableFile();
	}

	if (!found) {
		lol::String errorMessage = "You're missing the '" + StaticResource::staticTableFilename() + "' file of the tables of the engine, or it got corrupted.";
		error("%s", errorMessage.c_str());

		// The tables of the engine are not there: every table of them
		// comes back empty, and the pointers of the game that point into
		// them are null.  The run must stop HERE, with the message: the
		// engine goes on without the tables and dies on the first null
		// pointer, far away from the reason.
		return false;
	}

	return true;
}

bool StaticResource::init() {
#define proc(x) &StaticResource::x
	static const FileType fileTypeTable[] = {
		{ kStringList, proc(loadStringTable), proc(freeStringTable) },
		{ StaticResource::kRoomList, proc(loadDummy), proc(freeDummy) },
		{ kShapeList, proc(loadDummy), proc(freeDummy) },
		{ kAmigaSfxTable, proc(loadDummy), proc(freeDummy) },
		{ kRawData, proc(loadRawData), proc(freeRawData) },

		{ k2SeqData, proc(loadDummy), proc(freeDummy) },
		{ k2SeqItemAnimData, proc(loadDummy), proc(freeDummy) },
		{ k2ItemAnimDefinition, proc(loadDummy), proc(freeDummy) },

#ifdef ENABLE_LOL
		{ kLoLCharData, proc(loadCharData), proc(freeCharData) },
		{ kLoLSpellData, proc(loadSpellData), proc(freeSpellData) },
		{ kLoLCompassData, proc(loadCompassData), proc(freeCompassData) },
		{ kLoLFlightShpData, proc(loadFlyingObjectData), proc(freeFlyingObjectData) },
#else
		{ kLoLCharData, proc(loadDummy), proc(freeDummy) },
		{ kLoLSpellData, proc(loadDummy), proc(freeDummy) },
		{ kLoLCompassData, proc(loadDummy), proc(freeDummy) },
		{ kLoLFlightShpData, proc(loadDummy), proc(freeDummy) },
#endif
		{ kRawDataBe16, proc(loadRawDataBe16), proc(freeRawDataBe16) },
#if defined(ENABLE_EOB) || defined(ENABLE_LOL)
		{ kRawDataBe32, proc(loadRawDataBe32), proc(freeRawDataBe32) },
#endif
#ifdef ENABLE_LOL
		{ kLoLButtonData, proc(loadButtonDefs), proc(freeButtonDefs) },
#else
		{ kLoLButtonData, proc(loadDummy), proc(freeDummy) },
#endif

#ifdef ENABLE_EOB
		{ kEoB2SequenceData, proc(loadEoB2SeqData), proc(freeEoB2SeqData) },
		{ kEoB2ShapeData, proc(loadEoB2ShapeData), proc(freeEoB2ShapeData) },
		{ kEoBNpcData, proc(loadEoBNpcData), proc(freeEoBNpcData) },
#endif

		{ 0, nullptr, nullptr }
	};
#undef proc
	_fileLoader = fileTypeTable;

	return loadStaticTableFile();
}

void StaticResource::deinit() {
	unloadId(-1);
}

const char *const *StaticResource::loadStrings(int id, int &strings) {
	return (const char *const *)getData(id, kStringList, strings);
}

const uint8 *StaticResource::loadRawData(int id, int &size) {
	return (const uint8 *)getData(id, kRawData, size);
}

const uint16 *StaticResource::loadRawDataBe16(int id, int &entries) {
	return (const uint16 *)getData(id, kRawDataBe16, entries);
}

bool StaticResource::prefetchId(int id) {
	if (id == -1) {
		for (int i = 0; i < _tables.tableCount(); ++i) {
			if (!prefetchId(_tables.tableIdAt(i)))
				return false;
		}
		return true;
	}

	const void *ptr = nullptr;
	int type = -1, size = -1;

	if (checkResList(id, type, ptr, size))
		return true;

	// the file of the tables holds the type of every table: the reader of
	// the type is the one the game has always used
	const int tableType = _tables.tableType(id);
	if (tableType < 0)
		return false;

	const FileType *filetype = getFiletype(tableType);
	if (!filetype)
		return false;

	ResData data;
	data.id = id;
	data.type = tableType;
	data.size = 0;
	data.data = nullptr;

	// the readers of the types take the table of the id out of the file of
	// the tables: the typed ones take the records by their names, the raw
	// ones take the bytes of the table
	if (!(this->*(filetype->load))(id, data.data, data.size))
		return false;

	_resList.push_back(data);

	return true;
}

void StaticResource::unloadId(int id) {
	lol::List<ResData>::iterator pos = _resList.begin();
	for (; pos != _resList.end();) {
		if (pos->id == id || id == -1) {
			const FileType *filetype = getFiletype(pos->type);
			(this->*(filetype->free))(pos->data, pos->size);
			pos = _resList.erase(pos);
			if (id != -1)
				break;
		} else {
			++pos;
		}
	}
}

bool StaticResource::checkResList(int id, int &type, const void *&ptr, int &size) {
	lol::List<ResData>::iterator pos = _resList.begin();
	for (; pos != _resList.end(); ++pos) {
		if (pos->id == id) {
			size = pos->size;
			type = pos->type;
			ptr = pos->data;
			return true;
		}
	}
	return false;
}

const StaticResource::FileType *StaticResource::getFiletype(int type) {
	if (!_fileLoader)
		return nullptr;

	for (int i = 0; _fileLoader[i].load; ++i) {
		if (_fileLoader[i].type == type)
			return &_fileLoader[i];
	}

	return nullptr;
}

const void *StaticResource::getData(int id, int requesttype, int &size) {
	const void *ptr = nullptr;
	int type = -1;
	size = 0;

	if (checkResList(id, type, ptr, size)) {
		if (type == requesttype)
			return ptr;
		return nullptr;
	}

	if (!prefetchId(id))
		return nullptr;

	if (checkResList(id, type, ptr, size)) {
		if (type == requesttype)
			return ptr;
	}

	return nullptr;
}

bool StaticResource::loadDummy(int id, void *&ptr, int &size) {
	return true;
}

bool StaticResource::loadStringTable(int id, void *&ptr, int &size) {
	std::vector<std::string> strings;
	if (!_tables.tableStrings(id, strings))
		return false;

	size = (int)strings.size();
	char **output = new char *[size];
	assert(output);

	for (int i = 0; i < size; ++i) {
		output[i] = new char[strings[i].size() + 1];
		lol::strlcpy(output[i], strings[i].c_str(), strings[i].size() + 1);
	}

	ptr = output;
	return true;
}

bool StaticResource::loadRawData(int id, void *&ptr, int &size) {
	int bytesSize = 0;
	const uint8 *bytes = _tables.tableBytes(id, bytesSize);
	if (!bytes && bytesSize != 0)
		return false;

	ptr = new uint8[bytesSize];
	if (bytesSize > 0)
		memcpy(ptr, bytes, bytesSize);
	size = bytesSize;
	return true;
}

bool StaticResource::loadRawDataBe16(int id, void *&ptr, int &size) {
	std::vector<long long> numbers;
	if (!_tables.tableNumbers(id, numbers))
		return false;

	size = (int)numbers.size();

	uint16 *r = new uint16[size];

	for (int i = 0; i < size; i++)
		r[i] = (uint16)numbers[i];

	ptr = r;
	return true;
}

void StaticResource::freeDummy(void *&ptr, int &size) {
}

void StaticResource::freeRawData(void *&ptr, int &size) {
	uint8 *data = (uint8 *)ptr;
	delete[] data;
	ptr = nullptr;
	size = 0;
}

void StaticResource::freeStringTable(void *&ptr, int &size) {
	char **data = (char **)ptr;
	while (size--)
		delete[] data[size];
	delete[] data;
	ptr = nullptr;
	size = 0;
}

void StaticResource::freeRawDataBe16(void *&ptr, int &size) {
	uint16 *data = (uint16 *)ptr;
	delete[] data;
	ptr = 0;
	size = 0;
}

const int8 KyraEngine_v1::_addXPosTable[] = {
	 4,  4,  0, -4, -4, -4,  0,  4
};

const int8 KyraEngine_v1::_addYPosTable[] = {
	 0, -2, -2, -2,  0,  2,  2,  2
};

const int8 KyraEngine_v1::_charAddXPosTable[] = {
	 0,  4,  4,  4, 0, -4, -4, -4
};

const int8 KyraEngine_v1::_charAddYPosTable[] = {
	-2, -2,  0,  2, 2,  2,  0, -2
};

} // End of namespace Kyra
