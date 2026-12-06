/* port shim: standalone port file, not part of upstream ScummVM.
 *
 * Implementation of the decomposed container layer - see the header.
 *
 * Nothing here ever opens a container file: the members of a container are
 * the separate files below extracted/, and the index says which file holds
 * which member.
 */

#include "port/decomposed_archive.h"

#include "common/array.h"
#include "common/memory.h"
#include "common/stream.h"
#include "common/str.h"
#include "common/util.h"

#include "backends/fs/stdiostream.h"

#include "port/container_index.h"

namespace {

/** The index of the port: it maps (layer, container) to its members. */
PortContainerIndex *s_index = nullptr;
/** The virtual containers of the port, registered with the search manager. */
DecomposedContainerArchive *s_containers = nullptr;

/**
 * The upstream-style name of a container.
 *
 * The common layer is addressed by the bare container name ("GENERAL.PAK"),
 * a language layer by the language directory in front of it ("ENG/GENERAL.PAK").
 * The engine builds those names itself, e.g. in
 * engines/kyra/sequence/sequences_lol.cpp:180.
 */
Common::String upstreamName(const Common::String &layer, const Common::String &container) {
	if (layer == "common")
		return container;

	Common::String name(layer);
	name.toUppercase();
	name += "/";
	name += container;
	return name;
}

/**
 * True when the container is a PAK container, i.e. when its members are the
 * files of the tree and the container has no byte stream of its own.
 *
 * The name of the container is the name of the file it came from, so the
 * extension tells the two kinds apart - the same way upstream tells them
 * apart in ResLoaderPak::checkFilename().
 */
bool isPakName(const Common::String &container) {
	return container.hasSuffix(".pak") || container.hasSuffix(".apk");
}

} // end of anonymous namespace

DecomposedArchive::DecomposedArchive(const PortContainerIndex *index, const Common::String &layer,
                                     const Common::String &container)
	: _index(index), _layer(layer), _container(container) {
	Common::Array<Common::String> names;
	Common::Array<Common::Path> files;

	if (!index->listMembers(layer, container, names, files))
		return;

	for (unsigned i = 0; i < names.size(); ++i) {
		_names.push_back(names[i]);
		_files.push_back(files[i]);
	}
}

bool DecomposedArchive::hasFile(const Common::Path &path) const {
	const Common::String name = path.toString();
	for (unsigned i = 0; i < _names.size(); ++i) {
		if (_names[i].equalsIgnoreCase(name))
			return true;
	}
	return false;
}

int DecomposedArchive::listMembers(Common::ArchiveMemberList &list) const {
	for (unsigned i = 0; i < _names.size(); ++i)
		list.push_back(Common::ArchiveMemberList::value_type(
			new Common::GenericArchiveMember(Common::Path(_names[i]), *this)));
	return (int)_names.size();
}

const Common::ArchiveMemberPtr DecomposedArchive::getMember(const Common::Path &path) const {
	if (!hasFile(path))
		return Common::ArchiveMemberPtr();

	return Common::ArchiveMemberPtr(new Common::GenericArchiveMember(path, *this));
}

Common::SeekableReadStream *DecomposedArchive::createReadStreamForMember(const Common::Path &path) const {
	const Common::String name = path.toString();
	for (unsigned i = 0; i < _names.size(); ++i) {
		if (!_names[i].equalsIgnoreCase(name))
			continue;

		// Read the file directly: the search manager does not know the
		// extracted tree, and going through it would recurse into this
		// archive.
		return StdioStream::makeFromPath(_files[i].toString(), StdioStream::WriteMode_Read);
	}

	return nullptr;
}

DecomposedContainerArchive::DecomposedContainerArchive(const PortContainerIndex *index) : _index(index) {
	Common::Array<Common::String> layers;
	Common::Array<Common::String> containers;
	index->listContainers(layers, containers);

	for (unsigned i = 0; i < layers.size(); ++i) {
		Entry entry;
		entry.name = upstreamName(layers[i], containers[i]);
		entry.layer = layers[i];
		entry.container = containers[i];

		if (!isPakName(containers[i])) {
			// A whole file container: the engine reads it as a file, so the
			// archive has to hand out the bytes of that one file.
			Common::Array<Common::String> names;
			Common::Array<Common::Path> files;
			if (index->listMembers(layers[i], containers[i], names, files) && !files.empty())
				entry.file = files[0];
		}

		_entries.push_back(entry);
	}
}

Common::String DecomposedContainerArchive::containerName(unsigned index) const {
	return _entries[index].name;
}

bool DecomposedContainerArchive::findContainer(const Common::String &name, unsigned &index) const {
	for (unsigned i = 0; i < _entries.size(); ++i) {
		if (_entries[i].name.equalsIgnoreCase(name)) {
			index = i;
			return true;
		}
	}
	return false;
}

const Common::String &DecomposedContainerArchive::layer(unsigned index) const {
	return _entries[index].layer;
}

const Common::String &DecomposedContainerArchive::container(unsigned index) const {
	return _entries[index].container;
}

bool DecomposedContainerArchive::isPakContainer(unsigned index) const {
	return isPakName(_entries[index].container);
}

bool DecomposedContainerArchive::hasFile(const Common::Path &path) const {
	unsigned index = 0;
	return findContainer(path.toString(), index);
}

int DecomposedContainerArchive::listMembers(Common::ArchiveMemberList &list) const {
	for (unsigned i = 0; i < _entries.size(); ++i)
		list.push_back(Common::ArchiveMemberList::value_type(
			new Common::GenericArchiveMember(Common::Path(_entries[i].name), *this)));
	return (int)_entries.size();
}

const Common::ArchiveMemberPtr DecomposedContainerArchive::getMember(const Common::Path &path) const {
	if (!hasFile(path))
		return Common::ArchiveMemberPtr();

	return Common::ArchiveMemberPtr(new Common::GenericArchiveMember(path, *this));
}

Common::SeekableReadStream *DecomposedContainerArchive::createReadStreamForMember(const Common::Path &path) const {
	unsigned index = 0;
	if (!findContainer(path.toString(), index))
		return nullptr;

	// A PAK container has no byte stream: its members are the files of the
	// tree and the resource loader asks for the archive of the container
	// instead. Returning a stream here would mean assembling the container,
	// which the port never does.
	if (isPakContainer(index))
		return nullptr;

	const Common::Path &file = _entries[index].file;
	if (file.empty())
		return nullptr;

	return StdioStream::makeFromPath(file.toString(), StdioStream::WriteMode_Read);
}

void portSetupDecomposedContainers(const Common::Path &repoRoot) {
	if (s_index)
		return;

	s_index = new PortContainerIndex(repoRoot);
	s_containers = new DecomposedContainerArchive(s_index);

	// The virtual containers take precedence over the directories of the
	// search manager: the engine looks for a container by name and the
	// container is not a file on disk.
	SearchMan.add("decomposed-containers", s_containers, 10, false);
}

Common::Archive *portDecomposedArchive(const Common::String &name) {
	if (!s_containers)
		return nullptr;

	unsigned index = 0;
	if (!s_containers->findContainer(name, index))
		return nullptr;

	if (!s_containers->isPakContainer(index))
		return nullptr;

	Common::Array<Common::String> names;
	Common::Array<Common::Path> paths;
	s_index->listMembers(s_containers->layer(index), s_containers->container(index), names, paths);

	Common::Archive *archive = new DecomposedArchive(s_index, s_containers->layer(index), s_containers->container(index));

	// The port has no asset log of its own, so the containers the engine
	// picks up are reported here: this is what the log shows about the
	// assets that were loaded.
	printf("lolport: container %s (%s layer, %d members)\n", name.c_str(),
	       s_containers->layer(index).c_str(), static_cast<int>(names.size()));

	return archive;
}
