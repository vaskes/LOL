/*
 * lolcore — the index of the pack of the PNGs.
 *
 * The manifest is a table of tab separated values with a header that names the
 * columns.  The columns that are read are the ones of the manifest of the
 * rebake: pak, member, frame, png, width, height, sha256_png, palette_key,
 * sha256_palette, scene, x, y, opaque_pixels, diff_pixels and tool.  Only
 * member, frame and png are needed to find a picture; the rest is carried
 * along for the logs and for the checks.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_pack.h"

#include "data/lol_png.h"
#include "game/resource/lol_json.h"
#include "host/lol_host.h"

#include <cstdlib>
#include <cstring>
#include <memory>

namespace lol {

namespace {

/** Read the whole stream into a string. */
bool readAll(ReadStream &stream, std::string &out) {
	out.clear();
	const uint32 size = stream.size();
	if (size == 0)
		return true;

	out.resize(size);
	uint32 done = 0;
	while (done < size) {
		const uint32 got = stream.read(&out[done], size - done);
		if (got == 0)
			break;
		done += got;
	}
	out.resize(done);
	return done == size;
}

/** Split a line into its columns. */
void splitLine(const std::string &line, std::vector<std::string> &out) {
	out.clear();
	size_t start = 0;
	while (true) {
		const size_t tab = line.find('\t', start);
		if (tab == std::string::npos) {
			out.push_back(line.substr(start));
			break;
		}
		out.push_back(line.substr(start, tab - start));
		start = tab + 1;
	}
}

/** The number of a column; an empty column is a zero. */
uint32 columnUint(const std::vector<std::string> &columns, int index) {
	if (index < 0 || (size_t)index >= columns.size())
		return 0;
	const std::string &text = columns[index];
	if (text.empty())
		return 0;
	return (uint32)strtoul(text.c_str(), nullptr, 10);
}

/** The number of a column as a signed number; an empty column is a zero. */
int columnInt(const std::vector<std::string> &columns, int index) {
	if (index < 0 || (size_t)index >= columns.size())
		return 0;
	const std::string &text = columns[index];
	if (text.empty())
		return 0;
	return (int)strtol(text.c_str(), nullptr, 10);
}

/** The text of a column; a column that is not there is empty. */
std::string columnText(const std::vector<std::string> &columns, int index) {
	if (index < 0 || (size_t)index >= columns.size())
		return std::string();
	return columns[index];
}

/** The value of a base64 string, empty when the string is not one. */
/** The name of a member of the game in the spelling of the pack. */
/** The number of the column with this name, or -1 when the manifest has no such column. */
int columnIndex(const std::vector<std::string> &header, const char *name) {
	for (size_t i = 0; i < header.size(); i++) {
		if (header[i] == name)
			return (int)i;
	}
	return -1;
}

} // namespace

// The name of a picture in the index of the pack: the member, the frame
// and the key of the palette of the picture.
static std::string packIndexKey(const std::string &member, uint32 frame, const std::string &paletteKey) {
	std::string result;
	result.reserve(member.size() + paletteKey.size() + 16);
	result += member;
	result += '\x01';
	result += std::to_string(frame);
	result += '\x01';
	result += paletteKey;
	return result;
}

std::string PackEntry::key() const {
	std::string result = member;
	result += '#';
	result += std::to_string(frame);
	return result;
}

bool Pack::load(ReadStream &stream, const std::string &root, std::string *error) {
	_entries.clear();
	_root = root;

	std::string text;
	if (!readAll(stream, text)) {
		if (error)
			*error = "the manifest could not be read";
		return false;
	}

	std::vector<std::string> header;
	std::vector<std::string> columns;

	size_t at = 0;
	bool haveHeader = false;
	int lineNumber = 0;

	while (at <= text.size()) {
		const size_t end = text.find('\n', at);
		std::string line = (end == std::string::npos)
		                   ? text.substr(at)
		                   : text.substr(at, end - at);
		at = (end == std::string::npos) ? text.size() + 1 : end + 1;
		lineNumber++;

		// The files of the pack are written on a machine of any kind, so the
		// carriage return of a file of Windows is dropped here.
		if (!line.empty() && line[line.size() - 1] == '\r')
			line.erase(line.size() - 1);

		if (line.empty())
			continue;

		splitLine(line, columns);

		if (!haveHeader) {
			header = columns;
			haveHeader = true;
			if (columnIndex(header, "member") < 0 || columnIndex(header, "frame") < 0 ||
			    columnIndex(header, "png") < 0) {
				if (error)
					*error = "the manifest has no column member, frame or png";
				return false;
			}
			continue;
		}

		PackEntry entry;
		entry.pak = columnText(columns, columnIndex(header, "pak"));
		entry.member = columnText(columns, columnIndex(header, "member"));
		entry.frame = columnUint(columns, columnIndex(header, "frame"));
		entry.png = columnText(columns, columnIndex(header, "png"));
		entry.width = columnUint(columns, columnIndex(header, "width"));
		entry.height = columnUint(columns, columnIndex(header, "height"));
		entry.sha256Png = columnText(columns, columnIndex(header, "sha256_png"));
	entry.paletteKey = columnText(columns, columnIndex(header, "palette_key"));
		entry.scene = columnText(columns, columnIndex(header, "scene"));
		entry.x = columnInt(columns, columnIndex(header, "x"));
		entry.y = columnInt(columns, columnIndex(header, "y"));
		entry.opaquePixels = columnUint(columns, columnIndex(header, "opaque_pixels"));
		entry.diffPixels = columnUint(columns, columnIndex(header, "diff_pixels"));
		entry.tool = columnText(columns, columnIndex(header, "tool"));

		if (entry.member.empty() || entry.png.empty()) {
			if (error)
				*error = "the line " + std::to_string(lineNumber) +
				         " of the manifest has no member or no picture";
			return false;
		}

		_entries.push_back(entry);
	}

	if (!haveHeader) {
		if (error)
			*error = "the manifest is empty";
		return false;
	}

	// The index of the pack: the picture of a member and a frame under a key
	// of the palette, and the fallback of the member (the row with an empty
	// key) for the members that have no picture under the key that is named.
	_index.clear();
	_fallback.clear();
	for (size_t i = 0; i < _entries.size(); i++) {
		const PackEntry &entry = _entries[i];
		_index.insert(std::make_pair(packIndexKey(entry.member, entry.frame, entry.paletteKey), &entry));

		if (entry.paletteKey.empty())
			_fallback.insert(std::make_pair(packIndexKey(entry.member, entry.frame, std::string()), &entry));
	}

	return true;
}

bool Pack::loadFile(const std::string &manifestPath, std::string *error) {
	Path path(manifestPath.c_str());
	FileReadStream stream(path);
	if (stream.size() == 0) {
		if (error)
			*error = "the manifest " + manifestPath + " could not be opened";
		return false;
	}

	// The paths of the pictures are relative to the directory of the manifest.
	Path root = path.getParent();
	return load(stream, std::string(root.c_str()), error);
}

const PackEntry *Pack::find(const std::string &member, uint32 frame,
							const std::string &paletteKey) const {
	// The picture under the key that is named, and nothing else: the
	// caller decides what the member is served with when it has no
	// picture under that key (the picture of the member under the palette
	// of the member, the fallback of the member).  The fallback of the
	// member is the row with an empty key, and it is in the index like
	// every other row.
	std::unordered_map<std::string, const PackEntry *>::const_iterator it =
		_index.find(packIndexKey(member, frame, paletteKey));
	if (it != _index.end())
		return it->second;

	return nullptr;
}

const PackEntry *Pack::firstOf(const std::string &member) const {
	for (size_t i = 0; i < _entries.size(); i++) {
		if (_entries[i].member == member)
			return &_entries[i];
	}
	return nullptr;
}

bool Pack::loadPixels(const PackEntry &entry, PngImage &image, std::string *error) const {
	Path root(_root.c_str());
	Path path = root.join(Path(entry.png.c_str()));

	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		if (error)
			*error = "the picture " + entry.png + " could not be opened";
		return false;
	}

	if (!decodePngRGBA(bytes.data(), (uint32)bytes.size(), image)) {
		if (error)
			*error = "the picture " + entry.png + " could not be read";
		return false;
	}

	return true;
}

} // namespace lol
