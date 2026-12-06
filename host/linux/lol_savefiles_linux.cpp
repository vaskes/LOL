/*
 * host/linux — the save files of the game.
 *
 * The save files of the game live in a directory of their own: the
 * "saves" directory under the path of the game. The names are the names
 * of the game; only the extension is added here.
 *
 * This file is part of the host of lolcore. It contains no ScummVM code.
 */

#include "lol_host_linux.h"

#include "data/lol_search.h"
#include "data/lol_settings.h"

#include <cstdio>
#include <cstring>
#include <dirent.h>
#include <sys/stat.h>
#include <unistd.h>

namespace lol {

namespace {

/** The directory the save files live in, under the path of the game.  The
 * port can give another directory: the gates of the port need a game
 * without the save files of the player. */
std::string saveDirectory() {
	// The value of the setting is a string of its own: the pointer that the
	// call of the temporary gives dies with the call, and the path of the
	// saves would be read out of a dead memory.
	const lol::String saves = lol::Settings::get("saves");
	if (!saves.empty())
		return saves.str();

	const lol::String path = lol::Settings::getPath("path");
	return path.str() + "/saves";
}

/** The path of a save file. */
std::string savePath(const std::string &name) {
	return saveDirectory() + "/" + name;
}

/** A write stream over a file. */
class FileWriteStream : public lol::WriteStream {
public:
	FileWriteStream(FILE *file) : _file(file), _error(false) {}

	~FileWriteStream() override {
		if (_file)
			fclose(_file);
	}

	uint32_t write(const void *data, uint32_t size) override {
		if (!_file || !data)
			return 0;

		const size_t written = fwrite(data, 1, size, _file);
		if (written != size)
			_error = true;

		return (uint32_t)written;
	}

	uint32_t pos() const override {
		if (!_file)
			return 0;

		return (uint32_t)ftell(_file);
	}

	bool err() const override {
		// The game asks whether the save went through after the file was
		// closed: the file is gone by then, so the answer is the one the
		// write remembered.
		if (_error)
			return true;

		return _file && ferror(_file) != 0;
	}

	void finalize() override {
		if (_file) {
			if (fflush(_file) != 0)
				_error = true;

			if (fclose(_file) != 0)
				_error = true;

			_file = nullptr;
		}
	}

private:
	FILE *_file;
	bool _error;
};

/** The save files of the game, on disk. */
class LinuxSaveFileManager : public lol::SaveFileManager {
public:
	lol::ReadStream *openForLoading(const lol::String &name) override {
		const std::string path = savePath(name.c_str());
		FILE *f = fopen(path.c_str(), "rb");
		if (!f)
			return nullptr;

		fseek(f, 0, SEEK_END);
		const long size = ftell(f);
		fseek(f, 0, SEEK_SET);

		if (size < 0) {
			fclose(f);
			return nullptr;
		}

		std::vector<uint8_t> data((size_t)size);
		const size_t got = size > 0 ? fread(data.data(), 1, (size_t)size, f) : 0;
		fclose(f);
		data.resize(got);

		return new lol::MemoryReadStream(std::move(data));
	}

	lol::WriteStream *openForSaving(const lol::String &name) override {
		mkdir(saveDirectory().c_str(), 0755);

		FILE *f = fopen(savePath(name.c_str()).c_str(), "wb");
		if (!f)
			return nullptr;

		return new FileWriteStream(f);
	}

	lol::StringArray listSavefiles(const lol::String &pattern) override {
		lol::StringArray names;

		DIR *dir = opendir(saveDirectory().c_str());
		if (!dir)
			return names;

		while (const struct dirent *entry = readdir(dir)) {
			const std::string name = entry->d_name;
			if (name == "." || name == "..")
				continue;

			if (lol::matchSavePattern(pattern.c_str(), name.c_str()))
				names.push_back(name.c_str());
		}

		closedir(dir);
		return names;
	}

	bool exists(const lol::String &name) const override {
		struct stat info;
		return stat(savePath(name.c_str()).c_str(), &info) == 0;
	}

	bool removeSavefile(const lol::String &name) override {
		return ::remove(savePath(name.c_str()).c_str()) == 0;
	}

	bool renameSavefile(const lol::String &oldName, const lol::String &newName) override {
		const bool ok = ::rename(savePath(oldName.c_str()).c_str(),
		                         savePath(newName.c_str()).c_str()) == 0;
		_error = ok ? lol::kNoError : lol::kWriteError;
		return ok;
	}

	lol::Error getError() const override { return _error; }

private:
	/** The error of the last operation. */
	mutable lol::Error _error;
};

} // end of anonymous namespace

SaveFileManager *createLinuxSaveFileManager() {
	static LinuxSaveFileManager manager;
	return &manager;
}

} // namespace lol
