/*
 * lolcore — the asset layer.
 *
 * The game asks for a container by name ("GENERAL.PAK", "ENG/GENERAL.PAK")
 * and then for a member inside it ("LORESFX.ADL"). This is the interface
 * between the game and the assets.
 *
 * ScummVM's Common::Archive is a framework type with a large surface
 * (alternate streams, directory listings, patterns, sub-archives). The game
 * uses four operations on it, so this is our own, with four operations.
 *
 * The lookup key is always (layer, container, member), never the bare member
 * name: "LORESFX.ADL" exists in data/general.pak and in data/eng/general.pak
 * with different bytes.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_ARCHIVE_H
#define LOLCORE_ARCHIVE_H

#include "platform/lol_stream.h"
#include "platform/lol_string.h"
#include "platform/lol_types.h"

#include <list>
#include <memory>
#include <vector>

namespace lol {

class Archive;

/**
 * One member of an archive.
 *
 * A member knows its name and how to open its bytes. The game never looks
 * inside a member other than by opening a stream on it.
 */
class ArchiveMember {
public:
	virtual ~ArchiveMember() = default;

	/** Open the member's bytes. The caller owns the stream. */
	virtual ReadStream *createReadStream() const = 0;

	/** The member name, as the game addresses it. */
	virtual String getName() const = 0;

	/** The member path, relative to the archive root. */
	virtual Path getPathInArchive() const = 0;
};

using ArchiveMemberPtr = std::shared_ptr<ArchiveMember>;
using ArchiveMemberList = std::list<ArchiveMemberPtr>;

/**
 * An archive: a named collection of members.
 *
 * The game treats a container as an archive and a member as a file inside
 * it. Nothing else.
 */
class Archive {
public:
	virtual ~Archive() = default;

	/** True when the archive holds a member with this name. */
	virtual bool hasFile(const Path &path) const = 0;

	/** Every member of the archive. */
	virtual int listMembers(ArchiveMemberList &list) const = 0;

	/** The member with this name, or null. */
	virtual ArchiveMemberPtr getMember(const Path &path) const = 0;

	/** Open the member with this name. The caller owns the stream. */
	virtual ReadStream *createReadStreamForMember(const Path &path) const = 0;

	/**
	 * The members whose name matches the pattern.
	 *
	 * The pattern may hold '*' (any run of characters) and '?' (one
	 * character); the match ignores the case.
	 */
	virtual void listMatchingMembers(ArchiveMemberList &list, const String &pattern) const;
};

/**
 * A member of an archive that opens its bytes out of that archive.
 *
 * The containers of the game hold their members as ranges of one file,
 * so the member knows the archive and asks it for the bytes.
 */
class ArchiveMemberInArchive : public ArchiveMember {
public:
	ArchiveMemberInArchive(const Path &path, const Archive &archive)
		: _path(path), _archive(archive) {}

	ReadStream *createReadStream() const override {
		return _archive.createReadStreamForMember(_path);
	}

	String getName() const override { return _path.baseName(); }
	Path getPathInArchive() const override { return _path; }

private:
	Path _path;
	const Archive &_archive;
};

/**
 * A member whose bytes are held in memory.
 *
 * The decomposed tree keeps every member as its own file, so a member is
 * normally backed by a file rather than by a buffer. This is the buffered
 * case: the whole-file containers (a .TLK talk file) and the small members
 * the engine reads at once.
 */
class MemoryArchiveMember : public ArchiveMember {
public:
	MemoryArchiveMember(const Path &path, std::vector<uint8_t> data)
		: _path(path), _data(std::move(data)) {}

	ReadStream *createReadStream() const override {
		return new MemoryReadStream(_data);
	}

	String getName() const override { return _path.baseName(); }
	Path getPathInArchive() const override { return _path; }

private:
	Path _path;
	std::vector<uint8_t> _data;
};

/**
 * A member whose bytes live in a file of the decomposed tree.
 */
class FileArchiveMember : public ArchiveMember {
public:
	FileArchiveMember(const Path &path, const Path &file) : _path(path), _file(file) {}

	ReadStream *createReadStream() const override;

	String getName() const override { return _path.baseName(); }
	Path getPathInArchive() const override { return _path; }

	const Path &file() const { return _file; }

private:
	Path _path;
	Path _file;
};

} // namespace lol

#endif // LOLCORE_ARCHIVE_H
