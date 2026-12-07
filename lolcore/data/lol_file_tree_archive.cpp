/*
 * lolcore — the archive of a directory of the game tree.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_file_tree_archive.h"

#include "data/lol_search.h"
#include "host/lol_host.h"

#include <cstdio>
#include <vector>

namespace lol {

ReadStream *FileTreeMember::createReadStream() const {
	std::vector<uint8_t> data;
	if (!hostOpenFile(_root.join(_name), data))
		return nullptr;

	return new MemoryReadStream(std::move(data));
}

bool FileTreeArchive::hasFile(const Path &path) const {
	return hostPathExists(_root.join(path));
}

int FileTreeArchive::listMembers(ArchiveMemberList &list) const {
	std::vector<String> names;
	if (!hostListDirectory(_root, names))
		return 0;

	int count = 0;
	for (const String &name : names) {
		const Path path(name.c_str());

		// The directories of the tree are not members of it: the
		// members are the files.
		if (hostPathIsDirectory(_root.join(path)))
			continue;

		list.push_back(ArchiveMemberList::value_type(new FileTreeMember(_root, path)));
		++count;
	}

	return count;
}

ArchiveMemberPtr FileTreeArchive::getMember(const Path &path) const {
	if (!hasFile(path))
		return ArchiveMemberPtr();

	return ArchiveMemberPtr(new FileTreeMember(_root, path));
}

ReadStream *FileTreeArchive::createReadStreamForMember(const Path &path) const {
	std::vector<uint8_t> data;
	if (!hostOpenFile(_root.join(path), data))
		return nullptr;

	return new MemoryReadStream(std::move(data));
}

} // namespace lol
