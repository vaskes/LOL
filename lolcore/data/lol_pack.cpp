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
std::vector<uint8_t> decodeBase64(const std::string &text) {
	static const char *alphabet =
		"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

	std::vector<uint8_t> out;
	out.reserve(text.size() / 4 * 3);

	uint32 buffer = 0;
	int bits = 0;
	for (size_t i = 0; i < text.size(); i++) {
		const char c = text[i];
		if (c == '=' || c == '\n' || c == '\r')
			continue;

		const char *at = strchr(alphabet, c);
		if (!at)
			return std::vector<uint8_t>();

		buffer = (buffer << 6) | (uint32)(at - alphabet);
		bits += 6;
		if (bits >= 8) {
			bits -= 8;
			out.push_back((uint8)((buffer >> bits) & 0xFF));
		}
	}

	return out;
}

/** The name of a member of the game in the spelling of the pack. */
std::string upperName(const std::string &name) {
	std::string out = name;
	for (size_t i = 0; i < out.size(); i++)
		if (out[i] >= 'a' && out[i] <= 'z')
			out[i] = (char)(out[i] - 'a' + 'A');
	return out;
}

/** The number of the column with this name, or -1 when the manifest has no such column. */
int columnIndex(const std::vector<std::string> &header, const char *name) {
	for (size_t i = 0; i < header.size(); i++) {
		if (header[i] == name)
			return (int)i;
	}
	return -1;
}

} // namespace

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
		entry.pngX4 = columnText(columns, columnIndex(header, "png_x4"));
		entry.widthX4 = columnUint(columns, columnIndex(header, "width_x4"));
		entry.heightX4 = columnUint(columns, columnIndex(header, "height_x4"));
		entry.sha256Png = columnText(columns, columnIndex(header, "sha256_png"));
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

bool Pack::loadPalettes(ReadStream &stream, std::string *error) {
	_memberPalette.clear();
	_palettes.clear();
	_paletteIndexes.clear();

	std::string text;
	if (!readAll(stream, text)) {
		if (error)
			*error = "the table of the palettes could not be read";
		return false;
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)text.data(), text.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the table of the palettes could not be read: " + parseError;
		return false;
	}

	const JSONValue *palettes = document->member("palettes");
	if (palettes && palettes->isObject()) {
		for (const auto &entry : palettes->members()) {
			if (!entry.second || !entry.second->isString())
				continue;

			std::vector<uint8_t> palette = decodeBase64(entry.second->asString());
			if (palette.size() >= 768)
				_palettes[entry.first] = palette;
		}
	}

	const JSONValue *members = document->member("members");
	if (members && members->isObject()) {
		for (const auto &entry : members->members()) {
			if (!entry.second || !entry.second->isString())
				continue;

			_memberPalette[upperName(entry.first)] = entry.second->asString();
		}
	}

	if (_memberPalette.empty()) {
		if (error)
			*error = "the table of the palettes has no member";
		return false;
	}

	return true;
}

bool Pack::loadPalettesFile(const std::string &path, std::string *error) {
	Path file(path.c_str());
	FileReadStream stream(file);
	if (stream.size() == 0) {
		if (error)
			*error = "the table of the palettes " + path + " could not be opened";
		return false;
	}

	return loadPalettes(stream, error);
}

int Pack::paletteIndex(const std::string &member, uint32 rgb, const std::string &pak) const {
	// The palette of a copy of a member is the palette of that copy:
	// the table of the palettes holds the copy under the name of the
	// member and the name of the container.
	std::string name = upperName(member);
	if (!pak.empty()) {
		std::map<std::string, std::string>::const_iterator copy =
			_memberPalette.find(name + "@" + pak);
		if (copy != _memberPalette.end())
			name = copy->first;
	}
	std::map<std::string, std::string>::const_iterator it = _memberPalette.find(name);
	if (it == _memberPalette.end())
		return -1;

	std::map<std::string, std::map<uint32, int> >::const_iterator index =
		_paletteIndexes.find(it->second);
	if (index == _paletteIndexes.end()) {
		// The map of the palette is made once: the index of a colour is
		// the first entry of the palette that has it.
		std::map<std::string, std::vector<uint8_t> >::const_iterator palette =
			_palettes.find(it->second);
		if (palette == _palettes.end())
			return -1;

		std::map<uint32, int> entries;
		for (size_t i = 0; i + 2 < palette->second.size(); i += 3) {
			const uint32 color = ((uint32)palette->second[i] << 16) |
							 ((uint32)palette->second[i + 1] << 8) |
							 (uint32)palette->second[i + 2];
			if (entries.find(color) == entries.end())
				entries[color] = (int)(i / 3);
		}
		index = _paletteIndexes.insert(std::make_pair(it->second, entries)).first;
	}

	std::map<uint32, int>::const_iterator entry = index->second.find(rgb);
	if (entry == index->second.end())
		return -1;

	return entry->second;
}

const PackEntry *Pack::find(const std::string &member, uint32 frame,
	                     const std::string &pak) const {
	// The name of the member is the name of the file of the game: the
	// engine calls it in the spelling of the call site ("autobut.shp" in
	// the automap), and the pack holds it in the spelling of the manifest.
	// The two spellings are one name: the name is compared without the
	// case, the way the palette of the member is found.  The report of the
	// operator of the 15th of December: the magic atlas of the scale of 4
	// lost its legends, because the shapes of the automap were called in
	// lower case and the pack refused every one of them (255 draws).
	const std::string want = upperName(member);
	const std::string wantPak = pak.empty() ? std::string() : upperName(pak);
	for (size_t i = 0; i < _entries.size(); i++) {
		const PackEntry &entry = _entries[i];
		if (upperName(entry.member) == want && entry.frame == frame) {
			// The pack holds a copy of the member for every container
			// the engine may read it from: the copy of the container
			// that is open is the copy the engine reads.
			if (wantPak.empty() || upperName(entry.pak) == wantPak)
				return &entry;
		}
	}
	return nullptr;
}

const PackEntry *Pack::firstOf(const std::string &member, const std::string &pak) const {
	const std::string want = upperName(member);
	const std::string wantPak = pak.empty() ? std::string() : upperName(pak);
	for (size_t i = 0; i < _entries.size(); i++) {
		if (upperName(_entries[i].member) == want) {
			if (wantPak.empty() || upperName(_entries[i].pak) == wantPak)
				return &_entries[i];
		}
	}
	return nullptr;
}

bool Pack::loadPixels(const PackEntry &entry, PngImage &image, std::string *error) const {
	// The picture of the scale of the content: the picture of the factor 4
	// when the scale is 4 and the member has one, and the picture of the
	// factor 1 otherwise (the fallback of the members that have no picture
	// of the factor 4).
	std::string name = entry.png;
	if (_scale > 1 && !entry.pngX4.empty())
		name = entry.pngX4;

	return loadPixelsFile(name, image, error);
}

bool Pack::loadPixelsBase(const PackEntry &entry, PngImage &image, std::string *error) const {
	// The picture of the factor 1: the picture of the legacy path of the
	// screen, the picture whose colours are the colours of the palette of
	// the scene.  At the scale of 4 the page of the indices of 1994 holds
	// the indices of this picture, and the true colour frame holds the
	// picture of the factor 4.
	return loadPixelsFile(entry.png, image, error);
}

bool Pack::loadPixelsFile(const std::string &name, PngImage &image, std::string *error) const {
	Path root(_root.c_str());
	Path path = root.join(Path(name.c_str()));

	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		if (error)
			*error = "the picture " + name + " could not be opened";
		return false;
	}

	if (!decodePngRGBA(bytes.data(), (uint32)bytes.size(), image)) {
		if (error)
			*error = "the picture " + name + " could not be read";
		return false;
	}

	return true;
}

} // namespace lol
