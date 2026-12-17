/*
 * host/windows — the save files of the game.
 *
 * The save files of the game live in a directory of their own: the
 * "saves" directory under the path of the game. The names are the names
 * of the game; only the extension is added here.
 *
 * This file is part of the host of lolcore. It contains no ScummVM code.
 */

#include "lol_host_windows.h"

#include "data/lol_search.h"
#include "data/lol_settings.h"

#define NOMINMAX
#include <windows.h>

#include <cstdio>
#include <cstring>
#include <string>
#include <vector>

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

/** Create the directory of the path, one level at a time: the Win32 call
 * makes one level at a time. */
void makeSaveDirectory(const std::string &path) {
	std::string made;
	size_t pos = 0;
	while (pos < path.size()) {
		const size_t sep = path.find_first_of("/\\", pos);
		if (sep == std::string::npos)
			break;

		made = path.substr(0, sep);
		if (!made.empty())
			CreateDirectoryW(utf8ToWide(made).c_str(), nullptr);
		pos = sep + 1;
	}

	CreateDirectoryW(utf8ToWide(path).c_str(), nullptr);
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
class WindowsSaveFileManager : public lol::SaveFileManager {
public:
	lol::ReadStream *openForLoading(const lol::String &name) override {
		const std::string path = savePath(name.c_str());
		// The save is read as the bytes it is: binary mode.
		FILE *f = _wfopen(utf8ToWide(path).c_str(), L"rb");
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
		makeSaveDirectory(saveDirectory());

		// The save is written as the bytes it is: binary mode.
		FILE *f = _wfopen(utf8ToWide(savePath(name.c_str())).c_str(), L"wb");
		if (!f)
			return nullptr;

		return new FileWriteStream(f);
	}

	lol::StringArray listSavefiles(const lol::String &pattern) override {
		lol::StringArray names;

		const std::wstring dir = utf8ToWide(saveDirectory());
		const std::wstring find = dir.empty()
			? std::wstring(L"*")
			: (dir.back() == L'/' || dir.back() == L'\\' ? dir + L"*" : dir + L"\\*");

		WIN32_FIND_DATAW data;
		const HANDLE handle = FindFirstFileW(find.c_str(), &data);
		if (handle == INVALID_HANDLE_VALUE)
			return names;

		do {
			const std::string name = wideToUtf8(data.cFileName);
			if (name == "." || name == "..")
				continue;

			if (lol::matchSavePattern(pattern.c_str(), name.c_str()))
				names.push_back(name.c_str());
		} while (FindNextFileW(handle, &data));

		FindClose(handle);
		return names;
	}

	bool exists(const lol::String &name) const override {
		return GetFileAttributesW(utf8ToWide(savePath(name.c_str())).c_str())
		       != INVALID_FILE_ATTRIBUTES;
	}

	bool removeSavefile(const lol::String &name) override {
		return _wremove(utf8ToWide(savePath(name.c_str())).c_str()) == 0;
	}

	bool renameSavefile(const lol::String &oldName, const lol::String &newName) override {
		const bool ok = _wrename(utf8ToWide(savePath(oldName.c_str())).c_str(),
		                         utf8ToWide(savePath(newName.c_str())).c_str()) == 0;
		_error = ok ? lol::kNoError : lol::kWriteError;
		return ok;
	}

	lol::Error getError() const override { return _error; }

private:
	/** The error of the last operation. */
	mutable lol::Error _error;
};

} // end of anonymous namespace

SaveFileManager *createWindowsSaveFileManager() {
	static WindowsSaveFileManager manager;
	return &manager;
}

} // namespace lol