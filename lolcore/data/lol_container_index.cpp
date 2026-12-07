/*
 * lolcore — access to the container index of the decomposed tree.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_container_index.h"

#include "data/lol_container_index_data.h"

#include <cstdio>

namespace lol {

namespace {

/** Case-insensitive comparison of two names. */
bool equalsNoCase(const String &a, const String &b) {
	return a.equalsIgnoreCase(b);
}

} // end of anonymous namespace

ContainerIndex::ContainerIndex(const Path &repoRoot) : _root(repoRoot) {
}

unsigned ContainerIndex::containerCount() const {
	return LOLCORE_CONTAINER_N;
}

unsigned ContainerIndex::memberCount() const {
	return LOLCORE_CONTAINER_MEMBER_N;
}

const ContainerRec *ContainerIndex::findContainer(const String &layer,
                                                  const String &container) const {
	for (unsigned i = 0; i < LOLCORE_CONTAINER_N; ++i) {
		const ContainerRec &rec = LOLCORE_CONTAINERS[i];
		if (equalsNoCase(rec.layer, layer) && equalsNoCase(rec.container, container))
			return &rec;
	}
	return nullptr;
}

Path ContainerIndex::findMember(const String &layer, const String &container,
                                const String &member) const {
	const ContainerRec *rec = findContainer(layer, container);
	if (!rec)
		return Path();

	for (unsigned i = 0; i < rec->member_count; ++i) {
		const ContainerMemberRec &m = LOLCORE_CONTAINER_MEMBERS[rec->member_first + i];
		if (equalsNoCase(m.name, member))
			return _root.join(Path(m.path));
	}
	return Path();
}

Path ContainerIndex::findMember(const std::vector<String> &layers, const String &container,
                                const String &member) const {
	for (size_t i = 0; i < layers.size(); ++i) {
		const ContainerRec *rec = findContainer(layers[i], container);
		if (!rec)
			continue;

		for (unsigned j = 0; j < rec->member_count; ++j) {
			const ContainerMemberRec &m = LOLCORE_CONTAINER_MEMBERS[rec->member_first + j];
			if (equalsNoCase(m.name, member))
				return _root.join(Path(m.path));
		}
	}
	return Path();
}

void ContainerIndex::listContainers(std::vector<String> &layers,
                                    std::vector<String> &containers) const {
	for (unsigned i = 0; i < LOLCORE_CONTAINER_N; ++i) {
		layers.push_back(LOLCORE_CONTAINERS[i].layer);
		containers.push_back(LOLCORE_CONTAINERS[i].container);
	}
}

bool ContainerIndex::listMembers(const String &layer, const String &container,
                                 std::vector<String> &names,
                                 std::vector<Path> &files) const {
	const ContainerRec *rec = findContainer(layer, container);
	if (!rec)
		return false;

	for (unsigned i = 0; i < rec->member_count; ++i) {
		const ContainerMemberRec &m = LOLCORE_CONTAINER_MEMBERS[rec->member_first + i];
		names.push_back(m.name);
		files.push_back(_root.join(Path(m.path)));
	}

	return true;
}

bool ContainerIndex::verify(String &report) const {
	unsigned missing = 0;
	unsigned sizeMismatch = 0;
	unsigned checked = 0;

	for (unsigned c = 0; c < LOLCORE_CONTAINER_N; ++c) {
		const ContainerRec &rec = LOLCORE_CONTAINERS[c];
		for (unsigned i = 0; i < rec.member_count; ++i) {
			const ContainerMemberRec &m = LOLCORE_CONTAINER_MEMBERS[rec.member_first + i];

			// Read the file directly: the file access of the host knows
			// nothing about the extracted tree.
			const Path file = _root.join(Path(m.path));
			FILE *f = fopen(file.c_str(), "rb");
			if (!f) {
				++missing;
				continue;
			}
			fseek(f, 0, SEEK_END);
			const long size = ftell(f);
			fclose(f);
			++checked;
			if (m.size != 0 && (uint32_t)size != m.size)
				++sizeMismatch;
		}
	}

	report = String::format(
		"containers: %u, members: %u, present: %u, missing: %u, size mismatches: %u",
		LOLCORE_CONTAINER_N, LOLCORE_CONTAINER_MEMBER_N, checked, missing, sizeMismatch);

	return missing == 0 && sizeMismatch == 0;
}

} // namespace lol
