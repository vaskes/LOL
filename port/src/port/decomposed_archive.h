/* port shim: standalone port file, not part of upstream ScummVM.
 *
 * The decomposed container layer of the port.
 *
 * Upstream reads a container (a PAK file) by parsing its byte stream: the
 * engine asks for a container by name, the loader returns an archive whose
 * members are windows into the container file. The port has no container
 * files: extracted/ holds every member as a separate file. This header
 * declares the two archives that replace that:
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
 */

#ifndef PORT_DECOMPOSED_ARCHIVE_H
#define PORT_DECOMPOSED_ARCHIVE_H

#include "common/archive.h"
#include "common/array.h"
#include "common/path.h"
#include "common/str.h"

class PortContainerIndex;

/**
 * The archive of one logical container of the decomposed tree.
 *
 * Every member of the container is a separate file below extracted/, so the
 * archive is a thin view on the container index: the member names come from
 * the index and the member data is read straight from disk.
 */
class DecomposedArchive : public Common::Archive {
public:
	/**
	 * @param index      the container index, it must outlive the archive
	 * @param layer      the language layer: "common", "eng", "fre" or "ger"
	 * @param container  the container name, e.g. "general.pak"
	 */
	DecomposedArchive(const PortContainerIndex *index, const Common::String &layer,
	                  const Common::String &container);

	bool hasFile(const Common::Path &path) const override;
	int listMembers(Common::ArchiveMemberList &list) const override;
	const Common::ArchiveMemberPtr getMember(const Common::Path &path) const override;
	Common::SeekableReadStream *createReadStreamForMember(const Common::Path &path) const override;

	/** The language layer of the container. */
	const Common::String &layer() const { return _layer; }

	/** The name of the container. */
	const Common::String &container() const { return _container; }

private:
	const PortContainerIndex *_index;
	Common::String _layer;
	Common::String _container;
	/** The names of the members, in index order. */
	Common::Array<Common::String> _names;
	/** The file of every member, in the same order as _names. */
	Common::Array<Common::Path> _files;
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
 * resource loader asks the port for the archive of the container instead of
 * reading a stream.
 */
class DecomposedContainerArchive : public Common::Archive {
public:
	explicit DecomposedContainerArchive(const PortContainerIndex *index);

	bool hasFile(const Common::Path &path) const override;
	int listMembers(Common::ArchiveMemberList &list) const override;
	const Common::ArchiveMemberPtr getMember(const Common::Path &path) const override;
	Common::SeekableReadStream *createReadStreamForMember(const Common::Path &path) const override;

	/** The number of logical containers of the tree. */
	unsigned containerCount() const { return (unsigned)_entries.size(); }

	/**
	 * The upstream-style name of the container with the given index,
	 * e.g. "GENERAL.PAK" or "ENG/GENERAL.PAK".
	 */
	Common::String containerName(unsigned index) const;

	/**
	 * The index of the container with the given upstream-style name.
	 *
	 * @return false when the tree has no such container
	 */
	bool findContainer(const Common::String &name, unsigned &index) const;

	/** The language layer of the container with the given index. */
	const Common::String &layer(unsigned index) const;

	/** The name of the container with the given index, e.g. "general.pak". */
	const Common::String &container(unsigned index) const;

	/**
	 * True when the container is a PAK container, i.e. when its members are
	 * the files of the tree and the container itself has no byte stream.
	 */
	bool isPakContainer(unsigned index) const;

private:
	/** One logical container of the tree. */
	struct Entry {
		/** The upstream-style name, e.g. "ENG/GENERAL.PAK". */
		Common::String name;
		/** The language layer: "common", "eng", "fre" or "ger". */
		Common::String layer;
		/** The container name, e.g. "general.pak". */
		Common::String container;
		/** The file of a whole file container, empty for a PAK container. */
		Common::Path file;
	};

	const PortContainerIndex *_index;
	Common::Array<Entry> _entries;
};

/**
 * Register the virtual containers of the decomposed tree with the search
 * manager, so that the engine finds them the way it finds the containers of
 * the original game tree.
 *
 * @param repoRoot  the repository root, i.e. the directory that holds
 *                  extracted/
 */
void portSetupDecomposedContainers(const Common::Path &repoRoot);

/**
 * The archive of the container with the given upstream-style name, e.g.
 * "GENERAL.PAK" or "ENG/GENERAL.PAK".
 *
 * @return nullptr when the name is not a container of the tree or when the
 *         container is a whole file, which the engine reads as a file
 */
Common::Archive *portDecomposedArchive(const Common::String &name);

#endif
