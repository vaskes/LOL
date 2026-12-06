/*
 * port shim: standalone port file, not part of upstream ScummVM.
 *
 * Access to the container index of the decomposed tree.
 *
 * The index is built by tools/build_container_index.py from
 * extracted/manifest.json. It maps a (layer, container) pair - the language
 * directory of the container in the game tree and its name - to the members
 * that container holds, and every member to the file that holds its bytes.
 *
 * The engine addresses a container by name and a member by name inside it,
 * so the lookup key is (layer, container, member) and never the bare member
 * name: "LORESFX.ADL" exists in data/general.pak and in data/eng/general.pak
 * with different bytes.
 */

#ifndef PORT_CONTAINER_INDEX_H
#define PORT_CONTAINER_INDEX_H

#include "common/array.h"
#include "common/path.h"
#include "common/str.h"

#include "backend/container_index.h"

/**
 * The container index of the decomposed tree.
 *
 * A single instance is shared by the whole port; it is read-only and lives
 * for the whole run.
 */
class PortContainerIndex {
public:
	/**
	 * @param repoRoot  the repository root, i.e. the directory that holds
	 *                  extracted/ - the member paths in the index are
	 *                  relative to it
	 */
	explicit PortContainerIndex(const Common::Path &repoRoot);

	/**
	 * Look up a member of a container.
	 *
	 * @param layer      the language layer: "common", "eng", "fre" or "ger"
	 * @param container  the container name, e.g. "general.pak" (case-insensitive)
	 * @param member     the member name inside the container (case-insensitive)
	 * @return the path of the file holding the member, or an empty path when
	 *         the member is not in the index
	 */
	Common::Path findMember(const Common::String &layer, const Common::String &container,
	                        const Common::String &member) const;

	/**
	 * Look up a member of a container, trying the given layers in order and
	 * using the first one that has the container.
	 *
	 * This mirrors how the engine resolves a container: the language specific
	 * copy first, the common one as the fallback.
	 *
	 * @param layers     the layers to try, in order
	 * @param container  the container name (case-insensitive)
	 * @param member     the member name inside the container (case-insensitive)
	 * @return the path of the file holding the member, or an empty path
	 */
	Common::Path findMember(const Common::Array<Common::String> &layers,
	                        const Common::String &container,
	                        const Common::String &member) const;

	/**
	 * The containers of the index, in index order.
	 *
	 * @param layers     receives the language layer of every container
	 * @param containers receives the name of every container
	 */
	void listContainers(Common::Array<Common::String> &layers,
	                    Common::Array<Common::String> &containers) const;

	/**
	 * The members of a container, in index order.
	 *
	 * @param layer      the language layer
	 * @param container  the container name (case-insensitive)
	 * @param names      receives the name of every member
	 * @param paths      receives the file of every member
	 * @return false when the container is not in the index
	 */
	bool listMembers(const Common::String &layer, const Common::String &container,
	                 Common::Array<Common::String> &names,
	                 Common::Array<Common::Path> &paths) const;

	/** The number of containers in the index. */
	unsigned containerCount() const;

	/** The number of members in the index. */
	unsigned memberCount() const;

	/**
	 * Check the index against the tree: every member must exist and its
	 * sha256 must match the one recorded in the manifest.
	 *
	 * @param report  receives a human readable report of the check
	 * @return true when every member is present and matches
	 */
	bool verify(Common::String &report) const;

private:
	/** The index entry of a container, or nullptr. */
	const ContainerRec *findContainer(const Common::String &layer, const Common::String &container) const;

	Common::Path _root;
};

#endif
