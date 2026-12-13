/*
 * lolcore — the index of the graphics of the port.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_graphics_index.h"

#include "game/resource/lol_json.h"
#include "host/lol_host.h"
#include "platform/lol_types.h"

#include <cstring>
#include <memory>

namespace lol {

namespace {

/** The name of the file of the index in the data directory of the port. */
const char *kIndexFile = "graphics-index.json";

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

} // namespace

void writeShapeHead(uint8 *head, const ShapeEntry &entry) {
	memset(head, 0, kShapeHeadSize);

	// the flags of the shape
	head[0] = (uint8)(entry.flags & 0xFF);
	head[1] = (uint8)((entry.flags >> 8) & 0xFF);
	// the height of the shape
	head[2] = (uint8)(entry.height & 0xFF);
	// the width of the shape
	head[3] = (uint8)(entry.width & 0xFF);
	head[4] = (uint8)((entry.width >> 8) & 0xFF);
	// the copy of the height
	head[5] = (uint8)(entry.height & 0xFF);
	// the size of the shape
	head[6] = (uint8)(kShapeHeadSize & 0xFF);
	head[7] = (uint8)((kShapeHeadSize >> 8) & 0xFF);
	// the size of the frame: the frame is in the pack of the PNGs
	head[8] = 0;
	head[9] = 0;
}

GraphicsIndex &GraphicsIndex::instance() {
	static GraphicsIndex index;
	return index;
}

bool GraphicsIndex::load(const std::string &root, std::string *error) {
	_shapes.clear();
	_animations.clear();
	_monsters.clear();
	_palettes.clear();
	_scenes.clear();
	_loaded = false;

	Path path = Path(root.c_str()).join(Path("port")).join(Path("data")).join(Path(kIndexFile));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the index can also lie next to the tree of the assets
		path = Path(root.c_str()).join(Path("data")).join(Path(kIndexFile));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the index of the graphics is not there";
			return false;
		}
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)bytes.data(), bytes.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the index of the graphics could not be read: " + parseError;
		return false;
	}

	const JSONValue *shapes = document->member("shapes");
	if (shapes && shapes->isObject()) {
		for (const auto &entry : shapes->members()) {
			if (!entry.second || !entry.second->isArray())
				continue;

			std::vector<ShapeEntry> table;
			for (const auto &item : entry.second->items()) {
				if (!item || !item->isArray() || item->items().size() < 5)
					continue;

				ShapeEntry shape;
				shape.flags = (uint16)number(item->items()[0].get());
				shape.width = (uint16)number(item->items()[1].get());
				shape.height = (uint16)number(item->items()[2].get());
				shape.size = (uint16)number(item->items()[3].get());
				shape.frameSize = (uint16)number(item->items()[4].get());
				table.push_back(shape);
			}
			if (!table.empty())
				_shapes[memberName(entry.first)] = table;
		}
	}

	const JSONValue *animations = document->member("animations");
	if (animations && animations->isObject()) {
		for (const auto &entry : animations->members()) {
			if (!entry.second || !entry.second->isObject())
				continue;

			AnimationEntry animation;
			animation.frames = (uint32)number(entry.second->member("frames"));
			animation.width = (uint16)number(entry.second->member("width"));
			animation.height = (uint16)number(entry.second->member("height"));
			animation.xAdd = (int16)number(entry.second->member("x_add"));
			animation.yAdd = (int16)number(entry.second->member("y_add"));
			animation.flags = (uint16)number(entry.second->member("flags"));
			animation.deltaBufferSize = (uint16)number(entry.second->member("delta"));
			// A member that the original delivery did not have is in
			// the index with no frame: the scripts of the game ask for
			// it and the file of 1994 is not there.
			if ((animation.frames && animation.width && animation.height) ||
				(!animation.frames && !animation.width && !animation.height))
				_animations[memberName(entry.first)] = animation;
		}
	}

	const JSONValue *monsters = document->member("monsters");
	if (monsters && monsters->isObject()) {
		for (const auto &entry : monsters->members()) {
			if (!entry.second || !entry.second->isObject())
				continue;

			MonsterEntry monster;
			monster.groups = (uint8)number(entry.second->member("groups"));
			monster.poses = (uint8)number(entry.second->member("poses"));
			monster.banks = (uint8)number(entry.second->member("banks"));
			const JSONValue *sequences = entry.second->member("sequences");
			if (sequences && sequences->isArray()) {
				for (const auto &item : sequences->items()) {
					if (!item || !item->isArray())
						continue;

					std::vector<uint8> key;
					for (const auto &group : item->items())
						key.push_back((uint8)number(group.get()));
					monster.sequences.push_back(key);
				}
			}
			if (!monster.sequences.empty())
				_monsters[memberName(entry.first)] = monster;
		}
	}

	const JSONValue *palettes = document->member("palettes");
	if (palettes && palettes->isObject()) {
		for (const auto &entry : palettes->members()) {
			if (!entry.second || !entry.second->isString())
				continue;

			std::vector<uint8_t> palette = decodeBase64(entry.second->asString());
			if (!palette.empty())
				_palettes[memberName(entry.first)] = palette;
		}
	}

	const JSONValue *scenes = document->member("scenes");
	if (scenes && scenes->isObject()) {
		for (const auto &entry : scenes->members()) {
			if (!entry.second || !entry.second->isObject())
				continue;

			SceneEntry scene;
			const JSONValue *member = entry.second->member("member");
			if (!member || !member->isString())
				continue;
			scene.member = member->asString();
			scene.ax = (int)number(entry.second->member("ax"));
			scene.ay = (int)number(entry.second->member("ay"));
			scene.width = (uint16)number(entry.second->member("width"));
			scene.height = (uint16)number(entry.second->member("height"));
			scene.canvasX = (int)number(entry.second->member("canvas_x"));
			scene.canvasY = (int)number(entry.second->member("canvas_y"));
			scene.canvasWidth = (uint16)number(entry.second->member("canvas_width"));
			scene.canvasHeight = (uint16)number(entry.second->member("canvas_height"));
			if (!scene.member.empty())
				_scenes[entry.first] = scene;
		}
	}

	_loaded = !_shapes.empty() || !_animations.empty();
	if (error)
		*error = "the index of the graphics: " + std::to_string(_shapes.size()) +
		         " members of shapes, " + std::to_string(_animations.size()) +
		         " animations, " + std::to_string(_monsters.size()) + " monsters, " +
		         std::to_string(_palettes.size()) + " palettes";
	return true;
}

const std::vector<ShapeEntry> *GraphicsIndex::shapes(const std::string &member,
                                                  const std::string &pak) const {
	std::string name = memberName(member);
	if (!pak.empty()) {
		// The copy of the member of the container that is open is
		// the copy the engine reads: the copy comes first, the
		// member itself is the fallback.
		std::map<std::string, std::vector<ShapeEntry> >::const_iterator copy =
			_shapes.find(name + "@" + pak);
		if (copy != _shapes.end())
			return &copy->second;
	}
	std::map<std::string, std::vector<ShapeEntry> >::const_iterator it =
		_shapes.find(name);
	if (it == _shapes.end())
		return nullptr;
	return &it->second;
}

const AnimationEntry *GraphicsIndex::animation(const std::string &member,
                                                        const std::string &pak) const {
	std::string name = memberName(member);
	if (!pak.empty()) {
		// The copy of the member of the container that is open is
		// the copy the engine reads: the copy comes first, the
		// member itself is the fallback.
		std::map<std::string, AnimationEntry>::const_iterator copy =
			_animations.find(name + "@" + pak);
		if (copy != _animations.end())
			return &copy->second;
	}
	std::map<std::string, AnimationEntry>::const_iterator it =
		_animations.find(name);
	if (it == _animations.end())
		return nullptr;
	return &it->second;
}

const MonsterEntry *GraphicsIndex::monster(const std::string &member) const {
	std::map<std::string, MonsterEntry>::const_iterator it = _monsters.find(memberName(member));
	if (it == _monsters.end())
		return nullptr;
	return &it->second;
}

const std::vector<uint8_t> *GraphicsIndex::palette(const std::string &member,
                                                     const std::string &pak) const {
	std::string name = memberName(member);
	if (!pak.empty()) {
		// The copy of the member of the container that is open is
		// the copy the engine reads: the copy comes first, the
		// member itself is the fallback.
		std::map<std::string, std::vector<uint8_t> >::const_iterator copy =
			_palettes.find(name + "@" + pak);
		if (copy != _palettes.end())
			return &copy->second;
	}
	std::map<std::string, std::vector<uint8_t> >::const_iterator it =
		_palettes.find(name);
	if (it == _palettes.end())
		return nullptr;
	return &it->second;
}

const SceneEntry *GraphicsIndex::scene(const std::string &background,
                                            const std::string &member,
                                            int x, int y) const {
	if (background.empty() || member.empty())
		return nullptr;

	char key[256];
	snprintf(key, sizeof(key), "%s|%s|%d|%d", background.c_str(),
	         member.c_str(), x, y);
	std::map<std::string, SceneEntry>::const_iterator it = _scenes.find(key);
	if (it == _scenes.end())
		return nullptr;
	return &it->second;
}

} // namespace lol
