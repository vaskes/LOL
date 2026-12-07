/*
 * lolcore/game/resource/staticres_json.cpp
 *
 * The reader of the file of the static tables of the engine.  See
 * staticres_json.h and the contract of the format in
 * docs/port/notes/KYRA-JSON.md.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "game/resource/staticres_json.h"

#include "game/resource/lol_json.h"
#include "game/resource/resource.h"

#include <cstdio>

namespace Kyra {

namespace {

/**
 * The names of the types of the tables.
 *
 * The names are the ones the file of the tables uses: they are the spelling
 * of the ResTypes of the port (the file of the tables names the type of the
 * record of the id map the way the engine does, so that the port can pick
 * the reader of it).
 */
struct TypeName {
	const char *name;
	int type;
};

const TypeName kTypeNames[] = {
	{ "strings", StaticResource::kStringList },
	{ "raw", StaticResource::kRawData },
	{ "room_list", StaticResource::kRoomList },
	{ "shape_list", StaticResource::kShapeList },
	{ "amiga_sfx_table", StaticResource::kAmigaSfxTable },
	{ "hof_sequence_data", StaticResource::k2SeqData },
	{ "hof_seq_item_anim_data", StaticResource::k2SeqItemAnimData },
	{ "hof_item_anim_definition", StaticResource::k2ItemAnimDefinition },
	{ "lol_char_data", StaticResource::kLoLCharData },
	{ "lol_spell_data", StaticResource::kLoLSpellData },
	{ "lol_compass_data", StaticResource::kLoLCompassData },
	{ "lol_flight_shp_data", StaticResource::kLoLFlightShpData },
	{ "lol_button_data", StaticResource::kLoLButtonData },
	{ "raw_be16", StaticResource::kRawDataBe16 },
	{ "raw_be32", StaticResource::kRawDataBe32 },
	{ "eob2_sequence_data", StaticResource::kEoB2SequenceData },
	{ "eob2_shape_data", StaticResource::kEoB2ShapeData },
	{ "eob_npc_data", StaticResource::kEoBNpcData }
};

/**
 * The order of the bytes of a table.
 *
 * Most of the tables are little endian, but the engine reads a part of them
 * the other way round (the buttons of the interface, the index of the sounds,
 * the things of the heroes, the experience and the modifiers of the monsters,
 * the scaling of the monsters, the doors of the dungeon scenes, the
 * fireballs, the strings of the map).  The file of the tables says so: such a
 * table carries "endian": "big".
 */
int tableEndian(const lol::JSONValue &object, std::string &error) {
	const lol::JSONValue *endian = object.member("endian");
	if (!endian)
		return 0;

	if (!endian->isString()) {
		error = "the order of the bytes of the table is not a word";
		return -1;
	}

	if (endian->asString() == "big")
		return 1;
	if (endian->asString() == "little")
		return 0;

	error = "the order of the bytes of the table is unknown";
	return -1;
}

int typeFromName(const std::string &name) {
	for (const auto &entry : kTypeNames) {
		if (name == entry.name)
			return entry.type;
	}
	return -1;
}

/**
 * The bytes of a string of the file.
 *
 * The strings of the archive are latin-1: every character is one byte.  The
 * file of the tables is UTF-8, so the characters are decoded and every one
 * of them has to fit into a byte.
 */
bool latin1Bytes(const std::string &text, std::string &out) {
	out.clear();

	size_t i = 0;
	while (i < text.size()) {
		const unsigned char c = (unsigned char)text[i];
		uint32 code = 0;
		size_t length = 0;

		if (c < 0x80) {
			code = c;
			length = 1;
		} else if ((c & 0xE0) == 0xC0) {
			code = c & 0x1F;
			length = 2;
		} else if ((c & 0xF0) == 0xE0) {
			code = c & 0x0F;
			length = 3;
		} else if ((c & 0xF8) == 0xF0) {
			code = c & 0x07;
			length = 4;
		} else {
			return false;
		}

		if (i + length > text.size())
			return false;

		for (size_t j = 1; j < length; ++j) {
			const unsigned char next = (unsigned char)text[i + j];
			if ((next & 0xC0) != 0x80)
				return false;
			code = (code << 6) | (next & 0x3F);
		}

		if (code > 0xFF)
			return false;

		out += (char)code;
		i += length;
	}

	return true;
}

/** The number of a value, when it is an integer that fits into a long long. */
bool integerOf(const lol::JSONValue &value, long long &out) {
	if (!value.isNumber() || !value.isInteger())
		return false;
	out = value.asInteger();
	return true;
}

/** The number of a value, when it fits into the given range. */
bool numberInRange(const lol::JSONValue &value, long long low, long long high, long long &out) {
	if (!integerOf(value, out))
		return false;
	return out >= low && out <= high;
}

/** Put a number into the bytes, little endian or big endian. */
void appendNumber(std::vector<uint8> &out, uint64 value, int width, bool bigEndian) {
	for (int i = 0; i < width; ++i) {
		const int shift = bigEndian ? (width - 1 - i) * 8 : i * 8;
		out.push_back((uint8)((value >> shift) & 0xFF));
	}
}

/**
 * The number of the elements of a field of an array type: "uint8[8]" is 8.
 */
bool arrayLength(const std::string &typeName, size_t &count) {
	const size_t bracket = typeName.find('[');
	if (bracket == std::string::npos || typeName.empty() || typeName[typeName.size() - 1] != ']')
		return false;

	const std::string number = typeName.substr(bracket + 1, typeName.size() - bracket - 2);
	if (number.empty())
		return false;

	count = 0;
	for (char c : number) {
		if (c < '0' || c > '9')
			return false;
		count = count * 10 + (size_t)(c - '0');
	}
	return true;
}

/** The name of the type of a field without its number: "uint8[8]" is "uint8". */
std::string baseTypeName(const std::string &typeName) {
	const size_t bracket = typeName.find('[');
	if (bracket == std::string::npos)
		return typeName;
	return typeName.substr(0, bracket);
}

/**
 * The value of a field of a record.
 *
 * The types of the fields are the ones of the contract: uint8, int8, uint16,
 * int16, uint32, int32, char[n], string, uint8[n], uint16[n], int16[n] and
 * int32[n].  The value of a field is a number, a list of numbers or a text.
 */
bool fieldValue(const std::string &typeName, const lol::JSONValue &value, StaticTableValue &out,
                std::string &error) {
	const std::string base = baseTypeName(typeName);
	size_t count = 0;
	const bool hasCount = arrayLength(typeName, count);
	// char[n] is a string of n bytes, not an array of the items
	const bool isArray = hasCount && base != "char";

	out.type = typeName;

	if (isArray) {
		if (!value.isArray()) {
			error = "the value of the field is not an array";
			return false;
		}
		if (value.items().size() != count) {
			error = "the array of the field has a wrong number of the items";
			return false;
		}
	} else if (base == "string" || base == "char") {
		if (!value.isString()) {
			error = "the value of the field is not a string";
			return false;
		}
	} else {
		if (!value.isNumber()) {
			error = "the value of the field is not a number";
			return false;
		}
	}

	if (base == "uint8" || base == "int8") {
		const long long low = (base == "uint8") ? 0 : -128;
		const long long high = (base == "uint8") ? 255 : 127;

		if (isArray) {
			out.kind = StaticTableValue::kNumbers;
			for (const auto &item : value.items()) {
				long long number = 0;
				if (!item || !numberInRange(*item, low, high, number)) {
					error = "the value of the field does not fit into a byte";
					return false;
				}
				out.numbers.push_back(number);
			}
			return true;
		}

		long long number = 0;
		if (!numberInRange(value, low, high, number)) {
			error = "the value of the field does not fit into a byte";
			return false;
		}
		out.kind = StaticTableValue::kNumber;
		out.number = number;
		return true;
	}

	if (base == "uint16" || base == "int16") {
		const long long low = (base == "uint16") ? 0 : -32768;
		const long long high = (base == "uint16") ? 65535 : 32767;

		if (isArray) {
			out.kind = StaticTableValue::kNumbers;
			for (const auto &item : value.items()) {
				long long number = 0;
				if (!item || !numberInRange(*item, low, high, number)) {
					error = "the value of the field does not fit into a word";
					return false;
				}
				out.numbers.push_back(number);
			}
			return true;
		}

		long long number = 0;
		if (!numberInRange(value, low, high, number)) {
			error = "the value of the field does not fit into a word";
			return false;
		}
		out.kind = StaticTableValue::kNumber;
		out.number = number;
		return true;
	}

	if (base == "uint32" || base == "int32") {
		const long long low = (base == "uint32") ? 0LL : -2147483648LL;
		const long long high = (base == "uint32") ? 4294967295LL : 2147483647LL;

		if (isArray) {
			out.kind = StaticTableValue::kNumbers;
			for (const auto &item : value.items()) {
				long long number = 0;
				if (!item || !numberInRange(*item, low, high, number)) {
					error = "the value of the field does not fit into a long word";
					return false;
				}
				out.numbers.push_back(number);
			}
			return true;
		}

		long long number = 0;
		if (!numberInRange(value, low, high, number)) {
			error = "the value of the field does not fit into a long word";
			return false;
		}
		out.kind = StaticTableValue::kNumber;
		out.number = number;
		return true;
	}

	if (base == "char") {
		if (!hasCount) {
			error = "the type of the field is unknown";
			return false;
		}
		out.kind = StaticTableValue::kText;
		if (!latin1Bytes(value.asString(), out.text)) {
			error = "the string of the field does not fit into the bytes of the archive";
			return false;
		}
		if (out.text.size() > count) {
			error = "the string of the field is longer than the field";
			return false;
		}
		return true;
	}

	if (base == "string") {
		out.kind = StaticTableValue::kText;
		if (!latin1Bytes(value.asString(), out.text)) {
			error = "the string of the field does not fit into the bytes of the archive";
			return false;
		}
		return true;
	}

	error = "the type of the field is unknown";
	return false;
}

/**
 * Put the value of a field into the bytes of the table.
 *
 * The bytes of a field are the bytes of the archive: the numbers are put in
 * the order of the bytes of the table (the file of the tables says which one
 * it is) and the strings are closed by the zeros of the archive.
 */
bool appendValue(std::vector<uint8> &out, const StaticTableValue &value, bool bigEndian) {
	const std::string base = baseTypeName(value.type);
	size_t count = 0;
	const bool hasCount = arrayLength(value.type, count);

	if (value.kind == StaticTableValue::kNumbers) {
		for (long long number : value.numbers) {
			if (base == "uint8" || base == "int8")
				out.push_back((uint8)(number & 0xFF));
			else if (base == "uint16" || base == "int16")
				appendNumber(out, (uint64)(uint16)(int16)number, 2, bigEndian);
			else
				appendNumber(out, (uint64)(uint32)(int32)number, 4, bigEndian);
		}
		return true;
	}

	if (value.kind == StaticTableValue::kText) {
		out.insert(out.end(), value.text.begin(), value.text.end());
		if (base == "char") {
			// the field is a string of n bytes without the zeros: the rest
			// of the field is the zeros of the archive
			out.insert(out.end(), count - value.text.size(), (uint8)0);
		} else {
			out.push_back(0);
		}
		return true;
	}

	if (base == "uint8" || base == "int8")
		out.push_back((uint8)(value.number & 0xFF));
	else if (base == "uint16" || base == "int16")
		appendNumber(out, (uint64)(uint16)(int16)value.number, 2, bigEndian);
	else
		appendNumber(out, (uint64)(uint32)(int32)value.number, 4, bigEndian);

	return true;
}

} // end of anonymous namespace

StaticTableFile::StaticTableFile() {
}

StaticTableFile::~StaticTableFile() {
}

bool StaticTableFile::load(const char *path) {
	_error.clear();

	if (!path) {
		_error = "there is no path to the file of the tables";
		return false;
	}

	FILE *file = fopen(path, "rb");
	if (!file) {
		_error = std::string("the file ") + path + " is not there";
		return false;
	}

	std::string text;
	char buffer[65536];
	size_t read = 0;
	while ((read = fread(buffer, 1, sizeof(buffer), file)) > 0)
		text.append(buffer, read);

	const bool failed = ferror(file) != 0;
	fclose(file);

	if (failed) {
		_error = std::string("the file ") + path + " could not be read";
		return false;
	}

	return readTables(text, text.size());
}

bool StaticTableFile::loadFromMemory(const char *data, size_t size) {
	_error.clear();

	if (!data) {
		_error = "there is no document of the tables";
		return false;
	}

	return readTables(std::string(data, size), size);
}

bool StaticTableFile::readTables(const std::string &text, size_t size) {
	_tables.clear();
	_version = 0;
	_valid = false;

	std::string error;
	std::unique_ptr<lol::JSONValue> root(lol::JSONValue::parse(text.data(), size, error));
	if (!root) {
		_error = "the file of the tables is not a JSON document: " + error;
		return false;
	}

	if (!root->isObject()) {
		_error = "the file of the tables is not an object";
		return false;
	}

	const lol::JSONValue *format = root->member("format");
	if (!format || !format->isString() || format->asString() != "lol-kyra-static") {
		_error = "the file of the tables is not of the format lol-kyra-static";
		return false;
	}

	const lol::JSONValue *version = root->member("version");
	long long versionNumber = 0;
	if (!version || !integerOf(*version, versionNumber)) {
		_error = "the file of the tables has no version";
		return false;
	}
	if (versionNumber != 2) {
		_error = "the version of the file of the tables is not the one of the contract";
		return false;
	}
	_version = (int)versionNumber;

	// The build of the file: the name of the member of the archive with
	// the id map the tables were made from.  A file without it is a file
	// of an older version of the format.
	const lol::JSONValue *source = root->member("source");
	if (source && source->isObject()) {
		const lol::JSONValue *build = source->member("build");
		if (build && build->isString())
			_build = build->asString();
	}

	const lol::JSONValue *tables = root->member("tables");
	if (!tables || !tables->isObject()) {
		_error = "the file of the tables has no tables";
		return false;
	}

	for (const auto &member : tables->members()) {
		if (!member.second) {
			_error = "the table " + member.first + " is not there";
			return false;
		}
		if (!readTable(member.first, *member.second, error)) {
			_error = "the table " + member.first + ": " + error;
			return false;
		}
	}

	_valid = true;
	return true;
}

bool StaticTableFile::readTable(const std::string &name, const lol::JSONValue &object, std::string &error) {
	if (!object.isObject()) {
		error = "the table is not an object";
		return false;
	}

	const lol::JSONValue *idValue = object.member("id");
	long long id = 0;
	if (!idValue || !integerOf(*idValue, id) || id < 0 || id > 65535) {
		error = "the table has no id";
		return false;
	}

	const lol::JSONValue *typeValue = object.member("type");
	if (!typeValue || !typeValue->isString()) {
		error = "the table has no type";
		return false;
	}

	const int type = typeFromName(typeValue->asString());
	if (type < 0) {
		error = "the type of the table is unknown";
		return false;
	}

	Table table;
	table.id = (int)id;
	table.type = type;
	table.name = name;

	// The build the table comes from: the tables of the build of the port,
	// and the tables of another build of the same game.
	const lol::JSONValue *buildValue = object.member("build");
	if (buildValue) {
		if (!buildValue->isString()) {
			error = "the build of the table is not a word";
			return false;
		}
		table.build = buildValue->asString();
	}

	if (type == StaticResource::kStringList) {
		const lol::JSONValue *strings = object.member("strings");
		if (!strings || !strings->isArray()) {
			error = "the table of the strings has no strings";
			return false;
		}

		for (const auto &item : strings->items()) {
			if (!item || !item->isString()) {
				error = "a string of the table is not a string";
				return false;
			}

			// the strings of the archive are latin-1: every character is one
			// byte, and the port reads them the way they are
			std::string bytes;
			if (!latin1Bytes(item->asString(), bytes)) {
				error = "a string of the table does not fit into the bytes of the archive";
				return false;
			}
			table.strings.push_back(bytes);
		}

		// the image of the list: the number of the strings and the strings
		// themselves, every one of them closed by a zero byte
		appendNumber(table.bytes, (uint64)table.strings.size(), 4, true);
		for (const std::string &text : table.strings) {
			table.bytes.insert(table.bytes.end(), text.begin(), text.end());
			table.bytes.push_back(0);
		}
	} else {
		const lol::JSONValue *records = object.member("records");
		const lol::JSONValue *raw = object.member("raw");

		if (records) {
			if (!records->isArray()) {
				error = "the records of the table are not an array";
				return false;
			}

			const lol::JSONValue *fields = object.member("fields");
			if (!fields || !fields->isArray()) {
				error = "the table of the records has no fields";
				return false;
			}

			const int endian = tableEndian(object, error);
			if (endian < 0)
				return false;
			const bool bigEndian = (endian == 1);

			for (const auto &record : records->items()) {
				if (!record || !record->isObject()) {
					error = "a record of the table is not an object";
					return false;
				}

				StaticTableRecord tableRecord;

				for (const auto &field : fields->items()) {
					if (!field || !field->isObject()) {
						error = "a field of the table is not an object";
						return false;
					}

					const lol::JSONValue *fieldName = field->member("name");
					const lol::JSONValue *fieldType = field->member("type");
					if (!fieldName || !fieldName->isString() || !fieldType || !fieldType->isString()) {
						error = "a field of the table has no name or no type";
						return false;
					}

					const lol::JSONValue *value = record->member(fieldName->asString());
					if (!value) {
						error = "the record has no field " + fieldName->asString();
						return false;
					}

					StaticTableValue tableValue;
					tableValue.name = fieldName->asString();
					if (!fieldValue(fieldType->asString(), *value, tableValue, error))
						return false;
					if (!appendValue(table.bytes, tableValue, bigEndian))
						return false;

					tableRecord.fields.push_back(tableValue);
				}

				table.records.push_back(tableRecord);
			}
		} else if (raw) {
			if (!raw->isObject()) {
				error = "the raw data of the table is not an object";
				return false;
			}

			const lol::JSONValue *data = raw->member("data");
			if (!data || !data->isArray()) {
				error = "the raw data of the table has no data";
				return false;
			}

			for (const auto &item : data->items()) {
				long long number = 0;
				if (!item || !numberInRange(*item, 0, 255, number)) {
					error = "a byte of the raw data is not a byte";
					return false;
				}
				table.bytes.push_back((uint8)number);
			}
		} else {
			error = "the table has neither records nor raw data";
			return false;
		}
	}

	const lol::JSONValue *bytes = object.member("bytes");
	if (bytes) {
		long long expected = 0;
		if (!integerOf(*bytes, expected) || expected < 0) {
			error = "the number of the bytes of the table is not a number";
			return false;
		}
		if ((size_t)expected != table.bytes.size()) {
			error = "the number of the bytes of the table does not match the data of the file";
			return false;
		}
	}

	_tables.push_back(table);
	return true;
}

const StaticTableFile::Table *StaticTableFile::find(int id) const {
	for (const Table &table : _tables) {
		if (table.id == id)
			return &table;
	}
	return nullptr;
}

int StaticTableFile::tableType(int id) const {
	const Table *table = find(id);
	return table ? table->type : -1;
}

const uint8 *StaticTableFile::tableBytes(int id, int &size) const {
	size = 0;

	const Table *table = find(id);
	if (!table)
		return nullptr;

	size = (int)table->bytes.size();
	return table->bytes.empty() ? nullptr : table->bytes.data();
}

bool StaticTableRecord::number(const char *name, long long &out) const {
	if (!name)
		return false;

	for (const auto &value : fields) {
		if (value.name != name)
			continue;
		if (value.kind != StaticTableValue::kNumber)
			return false;
		out = value.number;
		return true;
	}

	return false;
}

bool StaticTableRecord::numbers(const char *name, std::vector<long long> &out) const {
	if (!name)
		return false;

	for (const auto &value : fields) {
		if (value.name != name)
			continue;
		if (value.kind != StaticTableValue::kNumbers)
			return false;
		out = value.numbers;
		return true;
	}

	return false;
}

bool StaticTableRecord::text(const char *name, std::string &out) const {
	if (!name)
		return false;

	for (const auto &value : fields) {
		if (value.name != name)
			continue;
		if (value.kind != StaticTableValue::kText)
			return false;
		out = value.text;
		return true;
	}

	return false;
}

bool StaticTableRecord::has(const char *name) const {
	if (!name)
		return false;

	for (const auto &value : fields) {
		if (value.name == name)
			return true;
	}

	return false;
}

bool StaticTableFile::tableNumbers(int id, std::vector<long long> &out) const {
	const Table *table = find(id);
	if (!table)
		return false;

	out.clear();
	for (const auto &record : table->records) {
		for (const auto &value : record.fields) {
			if (value.kind == StaticTableValue::kNumber) {
				out.push_back(value.number);
			} else if (value.kind == StaticTableValue::kNumbers) {
				for (long long number : value.numbers)
					out.push_back(number);
			}
		}
	}

	return true;
}

int StaticTableFile::tableRecordCount(int id) const {
	const Table *table = find(id);
	if (!table)
		return -1;

	return (int)table->records.size();
}

bool StaticTableFile::tableRecord(int id, int record, StaticTableRecord &out) const {
	const Table *table = find(id);
	if (!table || record < 0 || record >= (int)table->records.size())
		return false;

	out = table->records[record];
	return true;
}

bool StaticTableFile::tableStrings(int id, std::vector<std::string> &out) const {
	const Table *table = find(id);
	if (!table || table->type != StaticResource::kStringList)
		return false;

	out = table->strings;
	return true;
}

int StaticTableFile::tableIdAt(int index) const {
	if (index < 0 || index >= (int)_tables.size())
		return -1;
	return _tables[index].id;
}

const std::string &StaticTableFile::tableNameAt(int index) const {
	static const std::string empty;
	if (index < 0 || index >= (int)_tables.size())
		return empty;
	return _tables[index].name;
}

const std::string &StaticTableFile::tableBuildAt(int index) const {
	static const std::string empty;
	if (index < 0 || index >= (int)_tables.size())
		return empty;
	return _tables[index].build;
}

} // namespace Kyra
