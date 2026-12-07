/*
 * lolcore/game/resource/staticres_json.h
 *
 * The reader of the file of the static tables of the engine.
 *
 * The port used to read the tables out of the binary archive of the engine
 * data; the file of the tables is JSON now (the contract of the format is in
 * docs/port/notes/KYRA-JSON.md, the version 2 of the format).  This reader
 * gives a table by its id: the bytes of the table (for the tables of the
 * types raw and lol_*) or the list of the strings (for the tables of the
 * type strings).
 *
 * The readers of the types of the tables do not change: the port gets the
 * bytes of the table and reads them the way it always did.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef KYRA_STATICRES_JSON_H
#define KYRA_STATICRES_JSON_H

#include "platform/lol_base_types.h"

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace lol {
class JSONValue;
}

namespace Kyra {

/**
 * The value of one field of a record of a table.
 *
 * The type of the field of the file of the tables says what the value is: a
 * number, a list of numbers or a text.
 */
struct StaticTableValue {
	enum Kind {
		kNumber,
		kNumbers,
		kText
	};

	std::string name;
	std::string type;
	Kind kind = kNumber;
	long long number = 0;
	std::vector<long long> numbers;
	std::string text;
};

/**
 * One record of a table: the values of its fields, by their names.
 *
 * The names are the names of the file of the tables.  They are there for
 * the person who reads the file: the reader of the port asks for a value by
 * a name and does not parse the bytes of the table any more.
 */
struct StaticTableRecord {
	std::vector<StaticTableValue> fields;

	/** The value of the field of this name: a number. */
	bool number(const char *name, long long &out) const;

	/** The value of the field of this name: a list of numbers. */
	bool numbers(const char *name, std::vector<long long> &out) const;

	/** The value of the field of this name: a text. */
	bool text(const char *name, std::string &out) const;

	/** True when the record has a field of this name. */
	bool has(const char *name) const;
};

/**
 * The file of the static tables of the engine.
 *
 * The file names every table, and it holds the id of the table (the number
 * the engine asks for) and the type of the table (the reader of it).  The
 * id map of the archive is not needed any more.
 */
class StaticTableFile {
public:
	StaticTableFile();
	~StaticTableFile();

	/** Read the file of the tables from the disk. */
	bool load(const char *path);

	/** Read the tables out of a memory buffer. The buffer has to outlive the reader. */
	bool loadFromMemory(const char *data, size_t size);

	/** True when the file was read and it is of the format of the contract. */
	bool isValid() const { return _valid; }

	/** The version of the format of the file. */
	int version() const { return _version; }

	/**
	 * The build of the file of the tables: the name of the member of the
	 * archive with the id map the tables were made from.
	 */
	const std::string &build() const { return _build; }

	/** The reason of the last failure of the reader. */
	const std::string &error() const { return _error; }

	/**
	 * The type of the table of the id: one of the ResTypes of the port
	 * (kRawData, kStringList, kLoLCharData, ...), -1 when the file has no
	 * table of this id.
	 */
	int tableType(int id) const;

	/**
	 * The bytes of the table of the id.
	 *
	 * For the tables of the types raw and lol_* the bytes are the bytes of
	 * the table of the archive.  For the tables of the type strings the
	 * bytes are the image of the list: the number of the strings (four
	 * bytes, big endian, the way the reader of the port reads it) and the
	 * strings, every one of them closed by a zero byte.
	 *
	 * The result is null when the file has no table of this id.
	 */
	const uint8 *tableBytes(int id, int &size) const;

	/** The strings of the table of the id (the tables of the type strings). */
	bool tableStrings(int id, std::vector<std::string> &out) const;

	/** The number of the records of the table of the id. */
	int tableRecordCount(int id) const;

	/**
	 * All the numbers of the table of the id.
	 *
	 * The numbers are the values of the records, in the order of the records
	 * and of the fields of every record.  This is the way the tables of the
	 * types raw_be16 and raw_be32 are read by the engine: a list of numbers
	 * and nothing else.
	 */
	bool tableNumbers(int id, std::vector<long long> &out) const;

	/**
	 * The record of the table of the id.
	 *
	 * False when the file has no table of this id, or when the table has no
	 * such record.
	 */
	bool tableRecord(int id, int record, StaticTableRecord &out) const;

	/** The number of the tables of the file. */
	int tableCount() const { return (int)_tables.size(); }

	/** The id of the table of the given index, in the order of the file. */
	int tableIdAt(int index) const;

	/** The name of the table of the given index, in the order of the file. */
	const std::string &tableNameAt(int index) const;

	/**
	 * The build of the table of the given index: the name of the member of
	 * the archive with the id map the table was made from.  A table of
	 * another build than the build of the file is a table that the build of
	 * the file does not have.
	 */
	const std::string &tableBuildAt(int index) const;

private:
	struct Table {
		int id = -1;
		int type = -1;
		std::string name;
		std::string build;
		std::vector<uint8> bytes;
		std::vector<std::string> strings;
		std::vector<StaticTableRecord> records;
	};

	bool readTables(const std::string &text, size_t size);
	bool readTable(const std::string &name, const lol::JSONValue &object, std::string &error);

	const Table *find(int id) const;

	std::vector<Table> _tables;
	std::string _build;
	int _version = 0;
	bool _valid = false;
	std::string _error;
};

} // namespace Kyra

#endif // KYRA_STATICRES_JSON_H
