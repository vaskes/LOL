/*
 * A check of the reader of the file of the static tables of the engine.
 *
 * The reader gives a table by its id: the bytes of the table (for the tables
 * of the types raw and lol_*) or the list of the strings (for the tables of
 * the type strings).  The bytes have to be the bytes of the table of the
 * archive of the engine data, and this check proves it: it reads a table out
 * of the archive, writes it as the file of the tables writes it, reads it
 * back with the reader and compares the bytes.
 *
 * The archive of the engine data and the file of the tables are not a part
 * of the tree of the port, so their paths are given on the command line.
 * Build and run it from the root of the repository:
 *
 *   g++ -std=c++17 -O1 -I lolcore -I host/linux \
 *       lolcore/tools/check_staticres_json.cpp \
 *       lolcore/game/resource/staticres_json.cpp \
 *       lolcore/game/resource/lol_json.cpp \
 *       -o build/tools/check_staticres_json
 *   ./build/tools/check_staticres_json <the archive of the engine data> \
 *       [<the file of the tables>]
 *
 * With the file of the tables the check reads every table of it and compares
 * the bytes with the bytes of the archive.  The checks that need the archive
 * or the file are skipped when their path is not given; everything else
 * always runs.
 */

#include "game/resource/resource.h"
#include "game/resource/staticres_json.h"

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <map>
#include <string>
#include <vector>

namespace {

/**
 * The build of the file of the tables when the file does not say which one
 * it is: the edition of Lands of Lore on the CD (the special 1), DOS,
 * English.  The port runs the data of the CD, so the tables of the CD are
 * the tables of the game (the rule of the engine of ScummVM is getSpecialID
 * in engines/kyra/resource/staticres.cpp).
 */
const char *kBuildOfThePort = "05010001";

int failures = 0;

void check(const char *what, bool ok, const std::string &detail = std::string()) {
	printf("%-62s %s", what, ok ? "ok" : "FAILED");
	if (!detail.empty())
		printf(" (%s)", detail.c_str());
	printf("\n");
	if (!ok)
		++failures;
}

std::string hexOf(const std::vector<uint8_t> &bytes) {
	std::string out;
	char buffer[8];
	for (uint8_t byte : bytes) {
		snprintf(buffer, sizeof(buffer), "%02x", byte);
		out += buffer;
	}
	return out;
}

/**
 * The archive of the engine data.
 *
 * It is an archive of the engine: the head holds the offset of the data of
 * the first member, then the members themselves: a name closed by a zero
 * byte and the offset where the data of the member ends.
 */
class Archive {
public:
	bool open(const char *path) {
		FILE *file = fopen(path, "rb");
		if (!file)
			return false;

		fseek(file, 0, SEEK_END);
		const long size = ftell(file);
		fseek(file, 0, SEEK_SET);
		if (size <= 0) {
			fclose(file);
			return false;
		}

		_data.resize((size_t)size);
		const size_t read = fread(_data.data(), 1, _data.size(), file);
		fclose(file);
		if (read != _data.size())
			return false;

		return readMembers();
	}

	/** The bytes of the member with this name. */
	bool member(const std::string &name, std::vector<uint8_t> &out) const {
		const auto it = _members.find(name);
		if (it == _members.end())
			return false;
		out.assign(_data.begin() + (long)it->second.first, _data.begin() + (long)(it->second.first + it->second.second));
		return true;
	}

	/** The id map of the build with this name: the member with this name. */
	bool idMap(const std::string &name, std::vector<uint8_t> &out) const {
		return member(name, out);
	}

private:
	bool readMembers() {
		const size_t size = _data.size();
		if (size < 4)
			return false;

		size_t start = (size_t)(uint32_t)_data[0] | ((size_t)(uint32_t)_data[1] << 8) |
		               ((size_t)(uint32_t)_data[2] << 16) | ((size_t)(uint32_t)_data[3] << 24);
		const size_t firstOffset = start;
		size_t pos = 4;

		while (pos < size) {
			size_t end = pos;
			while (end < size && _data[end] != 0)
				++end;
			if (end >= size)
				return false;

			const std::string name((const char *)&_data[pos], end - pos);
			pos = end + 1;
			if (name.empty())
				break;
			if (pos + 4 > size)
				return false;

			size_t endOffset = (size_t)(uint32_t)_data[pos] | ((size_t)(uint32_t)_data[pos + 1] << 8) |
			                   ((size_t)(uint32_t)_data[pos + 2] << 16) | ((size_t)(uint32_t)_data[pos + 3] << 24);
			pos += 4;

			if (endOffset == 0 || pos == firstOffset)
				endOffset = size;
			if (endOffset < start || endOffset > size)
				return false;

			_members[name] = std::make_pair(start, endOffset - start);
			if (endOffset == size)
				break;
			start = endOffset;
		}

		return !_members.empty();
	}

	std::vector<uint8_t> _data;
	std::map<std::string, std::pair<size_t, size_t>> _members;
};

uint16_t readUint16BE(const std::vector<uint8_t> &bytes, size_t offset) {
	return (uint16_t)(((uint16_t)bytes[offset] << 8) | bytes[offset + 1]);
}

uint32_t readUint32BE(const std::vector<uint8_t> &bytes, size_t offset) {
	return ((uint32_t)bytes[offset] << 24) | ((uint32_t)bytes[offset + 1] << 16) |
	       ((uint32_t)bytes[offset + 2] << 8) | (uint32_t)bytes[offset + 3];
}

/** The name of the member of the table of the id, out of the id map of the build. */
bool memberOfId(const std::vector<uint8_t> &idMap, int id, std::string &name) {
	if (idMap.size() < 2)
		return false;

	const uint16_t count = readUint16BE(idMap, 0);
	for (uint16_t i = 0; i < count; ++i) {
		const size_t offset = 2 + 7 * (size_t)i;
		if (offset + 7 > idMap.size())
			return false;

		const uint16_t tableId = readUint16BE(idMap, offset);
		const uint32_t file = readUint32BE(idMap, offset + 3);
		if (tableId == id) {
			char buffer[16];
			snprintf(buffer, sizeof(buffer), "%08X", file);
			name = buffer;
			return true;
		}
	}
	return false;
}

} // end of anonymous namespace

int main(int argc, char **argv) {
	printf("the reader of the file of the tables of the engine\n\n");

	// 1. A table of records: the bytes are the fields of the records, in the
	//    order of the fields.
	{
		const std::string document = R"({
 "format": "lol-kyra-static",
 "version": 2,
 "source": { "file": "the archive", "tables": 1, "bytes": 6 },
 "tables": {
  "kLoLMusicTrackMap": {
   "id": 946,
   "type": "raw",
   "doc": "the music of the game",
   "bytes": 6,
   "fields": [
    {"name": "stem", "type": "uint8"},
    {"name": "trackIndex", "type": "uint8"},
    {"name": "trackNo", "type": "uint8"}
   ],
   "records": [
    {"stem": 1, "trackIndex": 97, "trackNo": 2},
    {"stem": 3, "trackIndex": 97, "trackNo": 4}
   ]
  }
 }
})";

		Kyra::StaticTableFile tables;
		const bool loaded = tables.loadFromMemory(document.data(), document.size());
		check("the file of the tables is read", loaded, tables.error());

		int size = 0;
		const uint8 *bytes = tables.tableBytes(946, size);
		const std::vector<uint8_t> image(bytes, bytes + size);
		check("the bytes of the table of the records", size == 6 && image == std::vector<uint8_t>({1, 97, 2, 3, 97, 4}),
		      hexOf(image));
		check("the type of the table is the one of the file", tables.tableType(946) == Kyra::StaticResource::kRawData);
		check("the name of the table is the one of the file", tables.tableNameAt(0) == "kLoLMusicTrackMap");
	}

	// 2. Every type of a field of the contract.
	{
		const std::string document = R"({
 "format": "lol-kyra-static",
 "version": 2,
 "tables": {
  "kFields": {
   "id": 10,
   "type": "raw",
   "bytes": 28,
   "fields": [
    {"name": "a", "type": "uint8"},
    {"name": "b", "type": "int8"},
    {"name": "c", "type": "uint16"},
    {"name": "d", "type": "int16"},
    {"name": "e", "type": "uint32"},
    {"name": "f", "type": "int32"},
    {"name": "g", "type": "char[4]"},
    {"name": "h", "type": "string"},
    {"name": "i", "type": "uint8[3]"},
    {"name": "j", "type": "uint16[2]"}
   ],
   "records": [
    {"a": 1, "b": -2, "c": 258, "d": -2, "e": 65537, "f": -2,
     "g": "abc", "h": "hi", "i": [1, 2, 3], "j": [258, 259]}
   ]
  }
 }
})";

		Kyra::StaticTableFile tables;
		const bool loaded = tables.loadFromMemory(document.data(), document.size());
		check("the file of every type of a field is read", loaded, tables.error());

		int size = 0;
		const uint8 *bytes = tables.tableBytes(10, size);
		const std::vector<uint8_t> expected = {
			0x01,                                     // uint8
			0xfe,                                     // int8 -2
			0x02, 0x01,                               // uint16 258, little endian
			0xfe, 0xff,                               // int16 -2
			0x01, 0x00, 0x01, 0x00,                   // uint32 65537
			0xfe, 0xff, 0xff, 0xff,                   // int32 -2
			'a', 'b', 'c', 0x00,                       // char[4]
			'h', 'i', 0x00,                            // string
			0x01, 0x02, 0x03,                         // uint8[3]
			0x02, 0x01, 0x03, 0x01                    // uint16[2]
		};
		const std::vector<uint8_t> image(bytes, bytes + size);
		check("the bytes of every type of a field", image == expected, hexOf(image));
	}

	// 2b. The table that says that its bytes are big endian.
	{
		const std::string document = R"({
 "format": "lol-kyra-static",
 "version": 2,
 "tables": {
  "kBig": {
   "id": 11,
   "type": "raw_be16",
   "endian": "big",
   "bytes": 4,
   "fields": [
    {"name": "a", "type": "uint16"},
    {"name": "b", "type": "uint16"}
   ],
   "records": [
    {"a": 258, "b": 1}
   ]
  }
 }
})";

		Kyra::StaticTableFile tables;
		const bool loaded = tables.loadFromMemory(document.data(), document.size());
		check("the table of the big endian bytes is read", loaded, tables.error());

		int size = 0;
		const uint8 *bytes = tables.tableBytes(11, size);
		const std::vector<uint8_t> image(bytes, bytes + size);
		check("the bytes of the big endian table", image == std::vector<uint8_t>({0x01, 0x02, 0x00, 0x01}),
		      hexOf(image));
	}

	// 3. The table of the strings: the list and its image.
	{
		const std::string document = R"({
 "format": "lol-kyra-static",
 "version": 2,
 "tables": {
  "kLoLLevelDatList": {
   "id": 972,
   "type": "strings",
   "strings": ["LEVEL01.DAT", "LEVEL02.DAT"]
  }
 }
})";

		Kyra::StaticTableFile tables;
		const bool loaded = tables.loadFromMemory(document.data(), document.size());
		check("the table of the strings is read", loaded, tables.error());

		std::vector<std::string> strings;
		const bool hasStrings = tables.tableStrings(972, strings);
		check("the strings of the table", hasStrings && strings.size() == 2 && strings[0] == "LEVEL01.DAT" &&
		                                     strings[1] == "LEVEL02.DAT");

		int size = 0;
		const uint8 *bytes = tables.tableBytes(972, size);
		const std::vector<uint8_t> expected = {
			0x00, 0x00, 0x00, 0x02,                   // the number of the strings, big endian
			'L', 'E', 'V', 'E', 'L', '0', '1', '.', 'D', 'A', 'T', 0x00,
			'L', 'E', 'V', 'E', 'L', '0', '2', '.', 'D', 'A', 'T', 0x00
		};
		const std::vector<uint8_t> image(bytes, bytes + size);
		check("the image of the list of the strings", image == expected, hexOf(image));
	}

	// 4. The table of a structure that is not established: the bytes stay.
	{
		const std::string document = R"({
 "format": "lol-kyra-static",
 "version": 2,
 "tables": {
  "kUnknown": {
   "id": 20,
   "type": "raw",
   "raw": { "note": "the structure of this table is not established", "data": [1, 2, 255] }
  }
 }
})";

		Kyra::StaticTableFile tables;
		const bool loaded = tables.loadFromMemory(document.data(), document.size());
		check("the table of the raw data is read", loaded, tables.error());

		int size = 0;
		const uint8 *bytes = tables.tableBytes(20, size);
		const std::vector<uint8_t> image(bytes, bytes + size);
		check("the bytes of the raw data", image == std::vector<uint8_t>({1, 2, 255}), hexOf(image));
	}

	// 5. The bytes of the reader are the bytes of the archive.
	if (argc > 1) {
		Archive archive;
		if (archive.open(argv[1])) {
			std::vector<uint8_t> idMap;
			std::string memberName;
			std::vector<uint8_t> tableBytes;

			if (archive.idMap(kBuildOfThePort, idMap) && memberOfId(idMap, 946, memberName) && archive.member(memberName, tableBytes)) {
				// the file of the tables writes the table of the music as the
				// records of three bytes: the stem of the file, the index of
				// the track inside it and the number of the track
				std::string document = "{\"format\": \"lol-kyra-static\", \"version\": 2, \"tables\": {";
				document += "\"kLoLMusicTrackMap\": {\"id\": 946, \"type\": \"raw\", \"bytes\": " +
				            std::to_string(tableBytes.size()) + ", \"fields\": [";
				document += "{\"name\": \"stem\", \"type\": \"uint8\"}, ";
				document += "{\"name\": \"trackIndex\", \"type\": \"uint8\"}, ";
				document += "{\"name\": \"trackNo\", \"type\": \"uint8\"}], \"records\": [";

				char buffer[64];
				for (size_t i = 0; i + 2 < tableBytes.size(); i += 3) {
					snprintf(buffer, sizeof(buffer), "%s{\"stem\": %u, \"trackIndex\": %u, \"trackNo\": %u}",
					         i ? ", " : "", tableBytes[i], tableBytes[i + 1], tableBytes[i + 2]);
					document += buffer;
				}
				document += "]}}}";

				Kyra::StaticTableFile tables;
				const bool loaded = tables.loadFromMemory(document.data(), document.size());
				check("the file of the tables of the archive is read", loaded, tables.error());

				int size = 0;
				const uint8 *bytes = tables.tableBytes(946, size);
				const bool same = size == (int)tableBytes.size() &&
				                  memcmp(bytes, tableBytes.data(), tableBytes.size()) == 0;
				check("the bytes of the reader are the bytes of the archive", same,
				      same ? std::to_string(tableBytes.size()) + " bytes" : tables.error());
			} else {
				check("the table of the music is in the archive", false);
			}
		} else {
			check("the archive of the engine data is read", false, argv[1]);
		}
	} else {
		printf("%-62s %s\n", "the bytes of the reader against the archive", "skipped (no path given)");
	}

	// 5b. Every table of the file of the tables: the bytes of the reader are
	//     the bytes of the archive.
	if (argc > 2 && argv[2][0] != '\0') {
		Archive archive;
		std::map<std::string, std::vector<uint8_t> > idMaps;

		if (!archive.open(argv[1])) {
			check("the archive of the engine data is read", false, argv[1]);
		} else {
			Kyra::StaticTableFile tables;
			const bool loaded = tables.load(argv[2]);
			check("the file of the tables is read", loaded, tables.error());

			int checked = 0;
			int same = 0;
			std::string firstBad;

			for (int i = 0; i < tables.tableCount(); ++i) {
				const int id = tables.tableIdAt(i);
				std::string memberName;
				std::vector<uint8_t> archiveBytes;

				// The table comes from the build the file of the tables
				// says: the bytes of the table are the bytes of the file
				// of the archive that the id map of that build names.
				const std::string build = tables.tableBuildAt(i).empty()
				                         ? tables.build() : tables.tableBuildAt(i);
				std::map<std::string, std::vector<uint8_t> >::iterator map = idMaps.find(build);
				if (map == idMaps.end()) {
					std::vector<uint8_t> idMap;
					if (!archive.idMap(build, idMap)) {
						if (firstBad.empty())
							firstBad = "the id map of the build " + build + " is not in the archive";
						break;
					}
					map = idMaps.insert(std::make_pair(build, idMap)).first;
				}

				if (!memberOfId(map->second, id, memberName) || !archive.member(memberName, archiveBytes)) {
					if (firstBad.empty())
						firstBad = "the table of the id " + std::to_string(id) +
						           " is not in the build " + build;
					continue;
				}

				int size = 0;
				const uint8 *bytes = tables.tableBytes(id, size);
				++checked;
				if (bytes && size == (int)archiveBytes.size() &&
				    memcmp(bytes, archiveBytes.data(), archiveBytes.size()) == 0) {
					++same;
				} else if (firstBad.empty()) {
					firstBad = "the table " + tables.tableNameAt(i) + " has " + std::to_string(size) +
					           " bytes, the archive has " + std::to_string(archiveBytes.size());
				}
			}

			check("every table of the file is the table of the archive",
			      checked > 0 && checked == same && firstBad.empty(),
			      firstBad.empty() ? std::to_string(same) + " of " + std::to_string(checked) + " tables" : firstBad);
		}
	} else {
		printf("%-62s %s\n", "every table of the file against the archive", "skipped (no path given)");
	}

	// 5c. The tables that the game reads by the names of their fields: the
	//     value of a field is the byte of the archive at its place.  The
	//     names are the names of the file of the tables, and the reader of
	//     the port asks for a value by its name.
	if (argc > 2 && argv[2][0] != '\0') {
		Archive archive;

		if (!archive.open(argv[1])) {
			check("the archive of the engine data is read", false, argv[1]);
		} else {
			Kyra::StaticTableFile tables;
			const bool loaded = tables.load(argv[2]);
			if (!loaded) {
				check("the file of the tables is read", false, tables.error());
			} else {
				// the name of a field and the place of its byte in the
				// record of the table
				struct Field {
					const char *name;
					int offset;
				};
				struct NamedTable {
					const char *name;
					int recordSize;
					std::vector<Field> fields;
				};

				const std::vector<NamedTable> named = {
					{"kLoLCharInvDefs", 2, {{"x", 0}, {"y", 1}}},
					{"kLoLSpellbookCoords", 2, {{"x", 0}, {"y", 1}}},
					{"kLoLSpellbookAnim", 4, {{"frameDelay", 0}, {"firstFrame", 1}, {"lastFrame", 2}, {"soundId", 3}}},
					{"kLoLHealShapeFrames", 1, {{"shapeFrame", 0}}},
				};

				int checked = 0;
				int same = 0;
				std::string firstBad;

				for (const NamedTable &table : named) {
					int id = -1;
					std::string build;
					for (int i = 0; i < tables.tableCount(); ++i) {
						if (tables.tableNameAt(i) == table.name) {
							id = tables.tableIdAt(i);
							build = tables.tableBuildAt(i);
							break;
						}
					}
					if (build.empty())
						build = tables.build();
					std::vector<uint8_t> idMap;
					if (!archive.idMap(build, idMap))
						idMap.clear();
					std::string memberName;
					std::vector<uint8_t> archiveBytes;
					if (id < 0 || idMap.empty() || !memberOfId(idMap, id, memberName) ||
					    !archive.member(memberName, archiveBytes)) {
						if (firstBad.empty())
							firstBad = std::string("the table ") + table.name + " is not in the archive";
						continue;
					}

					const int count = tables.tableRecordCount(id);
					for (int i = 0; i < count; ++i) {
						Kyra::StaticTableRecord record;
						if (!tables.tableRecord(id, i, record)) {
							if (firstBad.empty())
								firstBad = std::string("the record ") + std::to_string(i) + " of " + table.name + " is not there";
							break;
						}
						for (const Field &field : table.fields) {
							long long value = 0;
							const bool got = record.number(field.name, value);
							++checked;
							const size_t at = (size_t)i * table.recordSize + field.offset;
							const bool sameValue = got && at < archiveBytes.size() &&
							                          value == (long long)archiveBytes[at];
							if (sameValue) {
								++same;
							} else if (firstBad.empty()) {
								firstBad = std::string("the field ") + field.name + " of the record " +
								           std::to_string(i) + " of " + table.name +
								           (got ? " is not the byte of the archive" : " is not there");
							}
						}
					}
				}

				check("the fields of the tables of the game are the bytes of the archive",
				      checked > 0 && checked == same && firstBad.empty(),
				      firstBad.empty() ? std::to_string(same) + " of " + std::to_string(checked) + " fields" : firstBad);
			}
		}
	}

	// 6. The file of another version is refused.
	{
		const std::string document = R"({
 "format": "lol-kyra-static",
 "version": 1,
 "tables": {}
})";

		Kyra::StaticTableFile tables;
		const bool loaded = tables.loadFromMemory(document.data(), document.size());
		check("the file of another version is refused", !loaded && !tables.isValid(), tables.error());
	}

	// 7. The table that is not there.
	{
		const std::string document = R"({
 "format": "lol-kyra-static",
 "version": 2,
 "tables": {}
})";

		Kyra::StaticTableFile tables;
		const bool loaded = tables.loadFromMemory(document.data(), document.size());
		int size = 0;
		check("the table that is not there", loaded && tables.tableType(1) == -1 && tables.tableBytes(1, size) == nullptr);
	}

	// 8. The prices of the things: the table the shop of the game reads.
	//    Without it the game dies in the shop on a null pointer.
	if (argc > 2 && argv[2][0] != '\0') {
		Kyra::StaticTableFile tables;
		const bool loaded = tables.load(argv[2]);
		if (!loaded) {
			check("the file of the tables is read", false, tables.error());
		} else {
			int id = -1;
			for (int i = 0; i < tables.tableCount(); ++i) {
				if (tables.tableNameAt(i) == "kLoLItemPrices") {
					id = tables.tableIdAt(i);
					break;
				}
			}

			std::vector<long long> prices;
			const bool has = id >= 0 && tables.tableNumbers(id, prices);
			// the prices of the original: 46 of them, the first is 1 and the
			// last one is the end of the list
			check("the prices of the things are in the file",
			      has && prices.size() == 46 && prices[0] == 1 && prices[45] == 0,
			      has ? std::to_string(prices.size()) + " prices"
			           : "the table kLoLItemPrices is not there");
		}
	}

	printf("\n%s (%d failures)\n", failures ? "FAILED" : "ALL PASSED", failures);
	return failures ? 1 : 0;
}
