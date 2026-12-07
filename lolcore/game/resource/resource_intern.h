/*
 * resource/resource_intern.h
 *
 * Extracted from the ScummVM Kyra engine into lolcore, our own project on
 * the LoL-specific code.
 *
 * The game code is the game's own: the LoL engine, its opcode interpreter,
 * its scenes, its resources, its scripts, its sequences, its sound and its
 * text. The framework it used to sit on is gone: the calls that reached
 * into ScummVM's common/, graphics/, audio/ and gui/ now reach our own
 * platform layer and our host interface.
 *
 * Original: ScummVM, engines/kyra/resource/resource_intern.h
 * Licence:  GPLv3, as ScummVM. See the ScummVM COPYRIGHT file.
 */
/* ScummVM - Graphic Adventure Engine
 *
 * ScummVM is the legal property of its developers, whose names
 * are too numerous to list here. Please refer to the COPYRIGHT
 * file distributed with this source distribution.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

#ifndef KYRA_RESOURCE_INTERN_H
#define KYRA_RESOURCE_INTERN_H

#include "data/lol_archive.h"
#include "platform/lol_container.h"
#include "platform/lol_string.h"
#include "platform/lol_container.h"
#include "platform/lol_stream.h"

#include "game/lol_compat.h"

namespace Kyra {

class Resource;

class PlainArchive : public lol::Archive {
public:
	struct Entry {
		Entry() : offset(0), size(0) {}
		Entry(uint32 o, uint32 s) : offset(o), size(s) {}

		uint32 offset;
		uint32 size;
	};

	PlainArchive(lol::ArchiveMemberPtr file);

	void addFileEntry(const lol::Path &name, const Entry entry);
	Entry getFileEntry(const lol::Path &name) const;

	// lol::Archive API implementation
	bool hasFile(const lol::Path &path) const override;
	int listMembers(lol::ArchiveMemberList &list) const override;
	lol::ArchiveMemberPtr getMember(const lol::Path &path) const override;
	lol::ReadStream *createReadStreamForMember(const lol::Path &path) const override;
private:
	typedef lol::HashMap<lol::Path, Entry, lol::Path::IgnoreCase_Hash, lol::Path::IgnoreCase_EqualTo> FileMap;

	lol::ArchiveMemberPtr _file;
	FileMap _files;
};

class TlkArchive : public lol::Archive {
public:
	TlkArchive(lol::ArchiveMemberPtr file, uint16 entryCount, const uint32 *fileEntries);
	~TlkArchive() override;

	bool hasFile(const lol::Path &path) const override;
	int listMembers(lol::ArchiveMemberList &list) const override;
	lol::ArchiveMemberPtr getMember(const lol::Path &path) const override;
	lol::ReadStream *createReadStreamForMember(const lol::Path &path) const override;
private:
	lol::ArchiveMemberPtr _file;

	const uint32 *findFile(const lol::Path &path) const;

	const uint16 _entryCount;
	const uint32 *const _fileEntries;
};

class CachedArchive : public lol::Archive {
public:
	struct InputEntry {
		lol::Path name;

		byte *data;
		uint32 size;
	};

	typedef lol::List<InputEntry> FileInputList;

	CachedArchive(const FileInputList &files);
	~CachedArchive() override;

	bool hasFile(const lol::Path &path) const override;
	int listMembers(lol::ArchiveMemberList &list) const override;
	lol::ArchiveMemberPtr getMember(const lol::Path &path) const override;
	lol::ReadStream *createReadStreamForMember(const lol::Path &path) const override;
private:
	struct Entry {
		byte *data;
		uint32 size;
	};

	typedef lol::HashMap<lol::Path, Entry, lol::Path::IgnoreCase_Hash, lol::Path::IgnoreCase_EqualTo> FileMap;
	FileMap _files;
};


class ResArchiveLoader {
public:
	virtual ~ResArchiveLoader() {}
	virtual bool checkFilename(const lol::String &filename) const = 0;
	virtual bool isLoadable(const lol::String &filename, lol::ReadStream &stream) const = 0;
	virtual lol::Archive *load(lol::ArchiveMemberPtr file, lol::ReadStream &stream) const = 0;
};

class ResLoaderPak : public ResArchiveLoader {
public:
	bool checkFilename(const lol::String &filename) const override;
	bool isLoadable(const lol::String &filename, lol::ReadStream &stream) const override;
	lol::Archive *load(lol::ArchiveMemberPtr file, lol::ReadStream &stream) const override;
};

class ResLoaderInsMalcolm : public ResArchiveLoader {
public:
	bool checkFilename(const lol::String &filename) const override;
	bool isLoadable(const lol::String &filename, lol::ReadStream &stream) const override;
	lol::Archive *load(lol::ArchiveMemberPtr file, lol::ReadStream &stream) const override;
};

class ResLoaderTlk : public ResArchiveLoader {
public:
	bool checkFilename(const lol::String &filename) const override;
	bool isLoadable(const lol::String &filename, lol::ReadStream &stream) const override;
	lol::Archive *load(lol::ArchiveMemberPtr file, lol::ReadStream &stream) const override;
};

class InstallerLoader {
public:
	static lol::Archive *load(Resource *owner, const lol::Path &filename, const lol::String &extension, const uint8 offset);
};

} // End of namespace Kyra

#endif
