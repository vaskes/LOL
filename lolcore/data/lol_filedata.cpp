/*
 * lolcore — the list of the files of the game, out of the data of the port.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_filedata.h"

#include "game/resource/lol_json.h"
#include "host/lol_host.h"
#include "platform/lol_types.h"

#include <memory>

namespace lol {

namespace {

/** The name of the file of the list of the files of the game. */
const char *kFileDataFile = "filedata.json";

} // namespace

FileData &FileData::instance() {
	static FileData data;
	return data;
}

bool FileData::load(const std::string &root, std::string *error) {
	_files.clear();
	_loaded = false;

	Path path = Path(root.c_str()).join(Path("port")).join(Path("data")).join(Path(kFileDataFile));
	std::vector<uint8_t> bytes;
	if (!hostOpenFile(path, bytes) || bytes.empty()) {
		// the data of the port can also lie next to the tree of the assets
		path = Path(root.c_str()).join(Path("data")).join(Path(kFileDataFile));
		if (!hostOpenFile(path, bytes) || bytes.empty()) {
			if (error)
				*error = "the list of the files of the game is not there";
			return false;
		}
	}

	std::string parseError;
	std::unique_ptr<JSONValue> document =
		JSONValue::parse((const char *)bytes.data(), bytes.size(), parseError);
	if (!document || !document->isObject()) {
		if (error)
			*error = "the list of the files of the game could not be read: " + parseError;
		return false;
	}

	const JSONValue *filedata = document->member("filedata");
	if (!filedata || !filedata->isObject()) {
		if (error)
			*error = "the list of the files of the game has no list in it";
		return false;
	}

	const JSONValue *files = filedata->member("files");
	if (!files || !files->isArray()) {
		if (error)
			*error = "the list of the files of the game has no files in it";
		return false;
	}

	for (const auto &item : files->items()) {
		if (!item || !item->isString())
			continue;

		_files.push_back(item->asString());
	}

	_loaded = !_files.empty();
	if (error)
		*error = "the list of the files of the game: " + std::to_string(_files.size()) + " files";
	return true;
}

const std::vector<std::string> *FileData::files() const {
	if (_files.empty())
		return nullptr;

	return &_files;
}

} // namespace lol
