/*
 * port shim: standalone port file, not part of upstream ScummVM.
 *
 * Access to the container index of the decomposed tree - see container_index.h.
 */

#include "port/container_index.h"

#include "common/array.h"
#include "common/memory.h"
#include "common/stream.h"
#include "common/str.h"
#include "common/util.h"

#include "backends/fs/stdiostream.h"

#include "backend/container_index.h"

namespace {

/** Case-insensitive comparison of two names. */
bool equalsNoCase(const Common::String &a, const Common::String &b) {
	return a.equalsIgnoreCase(b);
}

} // end of anonymous namespace

PortContainerIndex::PortContainerIndex(const Common::Path &repoRoot) : _root(repoRoot) {
}

unsigned PortContainerIndex::containerCount() const {
	return PORT_CONTAINER_N;
}

unsigned PortContainerIndex::memberCount() const {
	return PORT_CONTAINER_MEMBER_N;
}

const ContainerRec *PortContainerIndex::findContainer(const Common::String &layer,
                                                      const Common::String &container) const {
	for (unsigned i = 0; i < PORT_CONTAINER_N; ++i) {
		const ContainerRec &rec = PORT_CONTAINERS[i];
		if (equalsNoCase(rec.layer, layer) && equalsNoCase(rec.container, container))
			return &rec;
	}
	return nullptr;
}

Common::Path PortContainerIndex::findMember(const Common::String &layer,
                                            const Common::String &container,
                                            const Common::String &member) const {
	const ContainerRec *rec = findContainer(layer, container);
	if (!rec)
		return Common::Path();

	for (unsigned i = 0; i < rec->member_count; ++i) {
		const ContainerMemberRec &m = PORT_CONTAINER_MEMBERS[rec->member_first + i];
		if (equalsNoCase(m.name, member))
			return _root.join(m.path);
	}
	return Common::Path();
}

Common::Path PortContainerIndex::findMember(const Common::Array<Common::String> &layers,
                                            const Common::String &container,
                                            const Common::String &member) const {
	for (uint i = 0; i < layers.size(); ++i) {
		const ContainerRec *rec = findContainer(layers[i], container);
		if (!rec)
			continue;

		for (unsigned j = 0; j < rec->member_count; ++j) {
			const ContainerMemberRec &m = PORT_CONTAINER_MEMBERS[rec->member_first + j];
			if (equalsNoCase(m.name, member))
				return _root.join(m.path);
		}
	}
	return Common::Path();
}

void PortContainerIndex::listContainers(Common::Array<Common::String> &layers,
                                        Common::Array<Common::String> &containers) const {
	for (unsigned i = 0; i < PORT_CONTAINER_N; ++i) {
		layers.push_back(PORT_CONTAINERS[i].layer);
		containers.push_back(PORT_CONTAINERS[i].container);
	}
}

bool PortContainerIndex::listMembers(const Common::String &layer, const Common::String &container,
                                     Common::Array<Common::String> &names,
                                     Common::Array<Common::Path> &files) const {
	const ContainerRec *rec = findContainer(layer, container);
	if (!rec)
		return false;

	for (unsigned i = 0; i < rec->member_count; ++i) {
		const ContainerMemberRec &m = PORT_CONTAINER_MEMBERS[rec->member_first + i];
		names.push_back(m.name);
		files.push_back(_root.join(m.path));
	}

	return true;
}

bool PortContainerIndex::verify(Common::String &report) const {
	unsigned missing = 0;
	unsigned sizeMismatch = 0;
	unsigned checked = 0;

	for (unsigned c = 0; c < PORT_CONTAINER_N; ++c) {
		const ContainerRec &rec = PORT_CONTAINERS[c];
		for (unsigned i = 0; i < rec.member_count; ++i) {
			const ContainerMemberRec &m = PORT_CONTAINER_MEMBERS[rec.member_first + i];
			// Read the file directly: Common::File and Common::File::exists()
			// go through the search manager, which knows nothing about the
			// extracted tree.
			Common::ScopedPtr<Common::SeekableReadStream> stream(
				StdioStream::makeFromPath(_root.join(m.path).toString(),
				                           StdioStream::WriteMode_Read));
			if (!stream) {
				++missing;
				continue;
			}
			++checked;
			if (m.size != 0 && (uint32)stream->size() != m.size)
				++sizeMismatch;
		}
	}

	// The digest check lives in tools/build_container_index.py: upstream's
	// common layer has MD5 but no SHA256, and the manifest records SHA256.
	report = Common::String::format(
		"containers: %u, members: %u, present: %u, missing: %u, size mismatches: %u",
		PORT_CONTAINER_N, PORT_CONTAINER_MEMBER_N, checked, missing, sizeMismatch);

	return missing == 0 && sizeMismatch == 0;
}
