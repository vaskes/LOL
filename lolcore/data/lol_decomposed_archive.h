/*
 * lolcore — the decomposed container layer.
 *
 * Upstream reads a container (a PAK file) by parsing its byte stream: the
 * engine asks for a container by name, the loader returns an archive whose
 * members are windows into the container file. The decomposed tree has no
 * container files: extracted/ holds every member as a separate file. This
 * header declares the two archives that replace that:
 *
 *  - DecomposedArchive is the archive of one logical container, i.e. of one
 *    (layer, container) pair of the index. Its members are the files of that
 *    container, opened directly from disk.
 *
 *  - DecomposedContainerArchive is the "global search" archive: its members
 *    are the containers themselves, addressed the way the engine addresses
 *    them - "GENERAL.PAK" for the common layer, "ENG/GENERAL.PAK" for the
 *    English one.
 *
 * The lookup key is always (layer, container, member), never the bare member
 * name: "LORESFX.ADL" exists in data/general.pak and in
 * data/eng/general.pak with different bytes.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_DECOMPOSED_ARCHIVE_H
#define LOLCORE_DECOMPOSED_ARCHIVE_H

#include "data/lol_archive.h"
#include "platform/lol_string.h"
#include "platform/lol_types.h"

#include <vector>

namespace lol {

class ContainerIndex;

/**
 * The archive of one logical container of the decomposed tree.
 *
 * Every member of the container is a separate file below extracted/, so the
 * archive is a thin view on the container index: the member names come from
 * the index and the member data is read straight from disk.
 */
class DecomposedArchive : public Archive {
public:
	/**
	 * @param index      the container index, it must outlive the archive
	 * @param layer      the language layer: "common", "eng", "fre" or "ger"
	 * @param container  the container name, e.g. "general.pak"
	 */
	DecomposedArchive(const ContainerIndex *index, const String &layer,
	                  const String &container);

	bool hasFile(const Path &path) const override;
	int listMembers(ArchiveMemberList &list) const override;
	ArchiveMemberPtr getMember(const Path &path) const override;
	ReadStream *createReadStreamForMember(const Path &path) const override;

	/** The language layer of the container. */
	const String &layer() const { return _layer; }

	/** The name of the container. */
	const String &container() const { return _container; }

private:
	const ContainerIndex *_index;
	String _layer;
	String _container;
	/** The names of the members, in index order. */
	std::vector<String> _names;
	/** The file of every member, in the same order as _names. */
	std::vector<Path> _files;
};

/**
 * The virtual containers of the decomposed tree.
 *
 * The members of this archive are the containers of the tree, addressed the
 * way the engine addresses them: the common layer by the bare container name
 * ("GENERAL.PAK"), a language layer by the language directory in front of it
 * ("ENG/GENERAL.PAK").
 *
 * A container that is a whole file (a .TLK talk file, FILEDATA.FDT, the
 * executable of the language directory, ...) is served as a file: the member
 * returns the bytes of that file. A container that is a PAK has no byte
 * stream of its own - its members are the files of the tree - so the
 * resource loader asks for the archive of the container instead of reading a
 * stream.
 */
class DecomposedContainerArchive : public Archive {
public:
	explicit DecomposedContainerArchive(const ContainerIndex *index);

	bool hasFile(const Path &path) const override;
	int listMembers(ArchiveMemberList &list) const override;
	ArchiveMemberPtr getMember(const Path &path) const override;
	ReadStream *createReadStreamForMember(const Path &path) const override;

	/** The number of logical containers of the tree. */
	unsigned containerCount() const { return (unsigned)_entries.size(); }

	/**
	 * The upstream-style name of the container with the given index,
	 * e.g. "GENERAL.PAK" or "ENG/GENERAL.PAK".
	 */
	String containerName(unsigned index) const;

	/**
	 * The index of the container with the given upstream-style name.
	 *
	 * @return false when the tree has no such container
	 */
	bool findContainer(const String &name, unsigned &index) const;

	/** The language layer of the container with the given index. */
	const String &layer(unsigned index) const;

	/** The name of the container with the given index, e.g. "general.pak". */
	const String &container(unsigned index) const;

	/**
	 * True when the container is a PAK container, i.e. when its members are
	 * the files of the tree and the container itself has no byte stream.
	 */
	bool isPakContainer(unsigned index) const;

private:
	/** One logical container of the tree. */
	struct Entry {
		/** The upstream-style name, e.g. "ENG/GENERAL.PAK". */
		String name;
		/** The language layer: "common", "eng", "fre" or "ger". */
		String layer;
		/** The container name, e.g. "general.pak". */
		String container;
		/** The file of a whole file container, empty for a PAK container. */
		Path file;
	};

	const ContainerIndex *_index;
	std::vector<Entry> _entries;
};

/**
 * Set up the asset layer for a game tree.
 *
 * The index is built once and lives for the whole run; the containers
 * namespace is registered with the resource loader so that the engine finds
 * the containers the way it finds the containers of the original game tree.
 *
 * @param repoRoot  the repository root, i.e. the directory that holds
 *                  extracted/
 */
void setupDecomposedContainers(const Path &repoRoot);

/**
 * The archive of the container with the given upstream-style name, e.g.
 * "GENERAL.PAK" or "ENG/GENERAL.PAK".
 *
 * @return nullptr when the name is not a container of the tree or when the
 *         container is a whole file, which the engine reads as a file
 */
Archive *decomposedArchive(const String &name);

/** The container index of the tree, or null before setupDecomposedContainers. */
const ContainerIndex *decomposedIndex();

} // namespace lol

#endif // LOLCORE_DECOMPOSED_ARCHIVE_H
