/*
 * lolcore — the data of the fonts of the port.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_fonts.h"

#include "data/lol_png.h"
#include "game/resource/lol_json.h"
#include "host/lol_host.h"
#include "platform/lol_types.h"

#include <memory>

namespace lol {

namespace {

/** The name of the file of the data of the fonts. */
const char *kFontFile = "fonts.json";

/** The name of a member in the spelling of the index: the name of the file
 *  of the game in upper case. */
std::string memberName(const std::string &member) {
	std::string name = member;
	for (size_t i = 0; i < name.size(); i++)
		if (name[i] >= 'a' && name[i] <= 'z')
			name[i] = (char)(name[i] - 'a' + 'A');
	return name;
}

/** The number of a member of the document, zero when it is not a number. */
long long number(const JSONValue *value) {
	if (!value || !value->isNumber())
		return 0;
	return value->asInteger();
}

} // namespace

FontIndex &FontIndex::instance() {
	static FontIndex index;
	return index;
}

bool FontIndex::load(const std::string &root, std::string *error) {
	_fonts.clear();
	_loaded = false;
	_root = root;

	Path path = Path(root.c_str()).join(Path("port")).join(Path("data")).join(Path(kFontFile));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the data of the port can also lie next to the tree of the assets
		path = Path(root.c_str()).join(Path("data")).join(Path(kFontFile));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the data of the fonts is not there";
			return false;
		}
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)bytes.data(), bytes.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the data of the fonts could not be read: " + parseError;
		return false;
	}

	const JSONValue *fonts = document->member("fonts");
	if (!fonts || !fonts->isObject()) {
		if (error)
			*error = "the data of the fonts has no fonts in it";
		return false;
	}

	for (const auto &entry : fonts->members()) {
		if (!entry.second || !entry.second->isObject())
			continue;

		FontData font;
		font.name = memberName(entry.first);
		font.cellWidth = (uint16)number(entry.second->member("cell_width"));
		font.cellHeight = (uint16)number(entry.second->member("cell_height"));

		const JSONValue *atlas = entry.second->member("atlas");
		if (atlas && atlas->isString())
			font.atlas = atlas->asString();

		const JSONValue *metrics = entry.second->member("metrics");
		if (metrics && metrics->isArray()) {
			for (const auto &item : metrics->items()) {
				if (!item || !item->isArray() || item->items().size() < 6)
					continue;

				FontGlyph glyph;
				glyph.width = (uint8)number(item->items()[0].get());
				glyph.top = (uint8)number(item->items()[1].get());
				glyph.height = (uint8)number(item->items()[2].get());
				glyph.x = (uint16)number(item->items()[3].get());
				glyph.y = (uint16)number(item->items()[4].get());
				glyph.present = number(item->items()[5].get()) != 0;
				font.glyphs.push_back(glyph);
			}
		}

		if (!font.glyphs.empty())
			_fonts[font.name] = font;
	}

	_loaded = !_fonts.empty();
	if (error)
		*error = "the data of the fonts: " + std::to_string(_fonts.size()) +
		         " fonts";
	return true;
}

const FontData *FontIndex::font(const std::string &name) const {
	std::map<std::string, FontData>::const_iterator it =
		_fonts.find(memberName(name));
	if (it == _fonts.end())
		return nullptr;
	return &it->second;
}

bool FontIndex::loadAtlas(const FontData &font, std::vector<uint8_t> &out,
                          uint16 &width, uint16 &height,
                          std::string *error) const {
	Path path = Path(_root.c_str()).join(Path("port")).join(Path("data")).join(Path(font.atlas.c_str()));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the data of the port can also lie next to the tree of the assets
		path = Path(_root.c_str()).join(Path("data")).join(Path(font.atlas.c_str()));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the atlas of the font " + font.name + " is not there";
			return false;
		}
	}

	PngImage image;
	if (!decodePngRGBA(bytes.data(), bytes.size(), image)) {
		if (error)
			*error = "the atlas of the font " + font.name + " could not be read";
		return false;
	}

	width = (uint16)image.width;
	height = (uint16)image.height;

	out.resize((size_t)image.width * image.height);
	for (size_t i = 0; i < out.size(); i++)
		out[i] = image.pixels[i * 4] & 0x0F;

	return true;
}

} // namespace lol
