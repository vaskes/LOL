/*
 * lolcore — the decomposed container layer.
 *
 * Nothing here ever opens a container file: the members of a container are
 * the separate files below extracted/, and the index says which file holds
 * which member.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_decomposed_archive.h"

#include "data/lol_search.h"

#include "data/lol_container_index.h"
#include "host/lol_host.h"

#include <cstdio>
#include <cstring>

namespace lol {

namespace {

/** The index of the tree: it maps (layer, container) to its members. */
ContainerIndex *s_index = nullptr;
/** The virtual containers of the tree, registered with the resource loader. */
DecomposedContainerArchive *s_containers = nullptr;

/**
 * The upstream-style name of a container.
 *
 * The common layer is addressed by the bare container name ("GENERAL.PAK"),
 * a language layer by the language directory in front of it ("ENG/GENERAL.PAK").
 * The engine builds those names itself, e.g. in
 * engines/kyra/sequence/sequences_lol.cpp:180.
 */
String upstreamName(const String &layer, const String &container) {
	if (layer == "common")
		return container;

	String name(layer);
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
bool isPakName(const String &container) {
	return container.hasSuffix(String(".pak")) || container.hasSuffix(String(".apk"));
}

} // end of anonymous namespace

// ---------------------------------------------------------------------------
// DecomposedArchive
// ---------------------------------------------------------------------------

DecomposedArchive::DecomposedArchive(const ContainerIndex *index, const String &layer,
                                     const String &container)
	: _index(index), _layer(layer), _container(container) {
	std::vector<String> names;
	std::vector<Path> files;

	if (!index->listMembers(layer, container, names, files))
		return;

	for (size_t i = 0; i < names.size(); ++i) {
		_names.push_back(names[i]);
		_files.push_back(files[i]);
	}
}

bool DecomposedArchive::hasFile(const Path &path) const {
	const String name = path.toString();
	for (size_t i = 0; i < _names.size(); ++i) {
		if (_names[i].equalsIgnoreCase(name))
			return true;
	}
	return false;
}

int DecomposedArchive::listMembers(ArchiveMemberList &list) const {
	for (size_t i = 0; i < _names.size(); ++i)
		list.push_back(std::make_shared<FileArchiveMember>(Path(_names[i]), _files[i]));
	return (int)_names.size();
}

ArchiveMemberPtr DecomposedArchive::getMember(const Path &path) const {
	if (!hasFile(path))
		return ArchiveMemberPtr();

	const String name = path.toString();
	for (size_t i = 0; i < _names.size(); ++i) {
		if (_names[i].equalsIgnoreCase(name))
			return std::make_shared<FileArchiveMember>(path, _files[i]);
	}
	return ArchiveMemberPtr();
}

ReadStream *DecomposedArchive::createReadStreamForMember(const Path &path) const {
	const String name = path.toString();
	for (size_t i = 0; i < _names.size(); ++i) {
		if (!_names[i].equalsIgnoreCase(name))
			continue;

		// Read the file directly: the file access of the host does not know
		// the extracted tree.
		//
		// The trace of the palette: where the file was found in the tree.
		{
			const char *n = name.c_str();
			const size_t len = strlen(n);
			if (len >= 4 && !strcasecmp(n + len - 4, ".PAL"))
				fprintf(stderr, "PAL: found '%s' in the tree at %s\n",
				        n, _files[i].toString().c_str());
		}
		return new FileReadStream(_files[i]);
	}

	return nullptr;
}

// ---------------------------------------------------------------------------
// DecomposedContainerArchive
// ---------------------------------------------------------------------------

DecomposedContainerArchive::DecomposedContainerArchive(const ContainerIndex *index) : _index(index) {
	std::vector<String> layers;
	std::vector<String> containers;
	index->listContainers(layers, containers);

	for (size_t i = 0; i < layers.size(); ++i) {
		Entry entry;
		entry.name = upstreamName(layers[i], containers[i]);
		entry.layer = layers[i];
		entry.container = containers[i];

		if (!isPakName(containers[i])) {
			// A whole file container: the engine reads it as a file, so the
			// archive has to hand out the bytes of that one file.
			std::vector<String> names;
			std::vector<Path> files;
			if (index->listMembers(layers[i], containers[i], names, files) && !files.empty())
				entry.file = files[0];
		}

		_entries.push_back(entry);
	}
}

String DecomposedContainerArchive::containerName(unsigned index) const {
	return _entries[index].name;
}

bool DecomposedContainerArchive::findContainer(const String &name, unsigned &index) const {
	for (size_t i = 0; i < _entries.size(); ++i) {
		if (_entries[i].name.equalsIgnoreCase(name)) {
			index = (unsigned)i;
			return true;
		}
	}
	return false;
}

const String &DecomposedContainerArchive::layer(unsigned index) const {
	return _entries[index].layer;
}

const String &DecomposedContainerArchive::container(unsigned index) const {
	return _entries[index].container;
}

bool DecomposedContainerArchive::isPakContainer(unsigned index) const {
	return isPakName(_entries[index].container);
}

bool DecomposedContainerArchive::hasFile(const Path &path) const {
	unsigned index = 0;
	return findContainer(path.toString(), index);
}

int DecomposedContainerArchive::listMembers(ArchiveMemberList &list) const {
	for (size_t i = 0; i < _entries.size(); ++i)
		list.push_back(std::make_shared<MemoryArchiveMember>(Path(_entries[i].name), std::vector<uint8_t>()));
	return (int)_entries.size();
}

ArchiveMemberPtr DecomposedContainerArchive::getMember(const Path &path) const {
	if (!hasFile(path))
		return ArchiveMemberPtr();

	return std::make_shared<MemoryArchiveMember>(path, std::vector<uint8_t>());
}

ReadStream *DecomposedContainerArchive::createReadStreamForMember(const Path &path) const {
	unsigned index = 0;
	if (!findContainer(path.toString(), index))
		return nullptr;

	// A PAK container has no byte stream: its members are the files of the
	// tree and the resource loader asks for the archive of the container
	// instead. Returning a stream here would mean assembling the container,
	// which we never do.
	if (isPakContainer(index))
		return nullptr;

	const Path &file = _entries[index].file;
	if (file.empty())
		return nullptr;

	return new FileReadStream(file);
}

// ---------------------------------------------------------------------------
// Setup
// ---------------------------------------------------------------------------

void setupDecomposedContainers(const Path &repoRoot) {
	if (s_index)
		return;

	s_index = new ContainerIndex(repoRoot);
	s_containers = new DecomposedContainerArchive(s_index);

	// The containers of the tree take precedence over the directories of
	// the search: the engine looks for a container by name, and the
	// container is not a file on disk.
	SearchManager::instance().add("decomposed-containers", s_containers, 10, false);
}

Archive *decomposedArchive(const String &name) {
	if (!s_containers)
		return nullptr;

	unsigned index = 0;
	if (!s_containers->findContainer(name, index))
		return nullptr;

	if (!s_containers->isPakContainer(index))
		return nullptr;

	std::vector<String> names;
	std::vector<Path> paths;
	s_index->listMembers(s_containers->layer(index), s_containers->container(index), names, paths);

	Archive *archive = new DecomposedArchive(s_index, s_containers->layer(index), s_containers->container(index));

	// The containers the engine picks up are reported here: this is what the
	// log shows about the assets that were loaded.
	printf("lolcore: container %s (%s layer, %d members)\n", name.c_str(),
	       s_containers->layer(index).c_str(), (int)names.size());

	return archive;
}

const ContainerIndex *decomposedIndex() {
	return s_index;
}

} // namespace lol
