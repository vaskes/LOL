/*
 * lolcore — the asset layer's archive members.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_archive.h"
#include "data/lol_search.h"

namespace lol {

ReadStream *FileArchiveMember::createReadStream() const {
	return new FileReadStream(_file);
}

void Archive::listMatchingMembers(ArchiveMemberList &list, const String &pattern) const {
	ArchiveMemberList members;
	listMembers(members);
	for (const auto &member : members) {
		if (matchFilePattern(pattern.c_str(), member->getName().c_str()))
			list.push_back(member);
	}
}

} // namespace lol
