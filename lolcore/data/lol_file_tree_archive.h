/*
 * lolcore — the archive of a directory of the game tree.
 *
 * The game reads its assets out of the tree it was given: the directory
 * of the game, and the directories under it. This archive is one such
 * directory: the files it holds are its members, and they are read
 * through the host.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_FILE_TREE_ARCHIVE_H
#define LOLCORE_FILE_TREE_ARCHIVE_H

#include "data/lol_archive.h"
#include "platform/lol_types.h"

namespace lol {

/**
 * A member of a directory of the game tree.
 *
 * The member is a file of the tree; its bytes are read through the host.
 */
class FileTreeMember : public ArchiveMember {
public:
	FileTreeMember(const Path &root, const Path &name)
		: _root(root), _name(name) {}

	ReadStream *createReadStream() const override;

	String getName() const override { return _name.baseName(); }
	Path getPathInArchive() const override { return _name; }

private:
	Path _root;
	Path _name;
};

/**
 * A directory of the game tree, seen as an archive.
 *
 * The game asks its assets of the archives of the tree; the directory is
 * one of them.
 */
class FileTreeArchive : public Archive {
public:
	explicit FileTreeArchive(const Path &root) : _root(root) {}

	bool hasFile(const Path &path) const override;
	int listMembers(ArchiveMemberList &list) const override;
	ArchiveMemberPtr getMember(const Path &path) const override;
	ReadStream *createReadStreamForMember(const Path &path) const override;

	/** The directory this archive holds. */
	const Path &root() const { return _root; }

private:
	Path _root;
};

} // namespace lol

#endif // LOLCORE_FILE_TREE_ARCHIVE_H
