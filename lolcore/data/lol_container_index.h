/*
 * lolcore — access to the container index of the decomposed tree.
 *
 * The index is built by tools/build_container_index.py from
 * extracted/manifest.json. It maps a (layer, container) pair - the language
 * directory of the container in the game tree and its name - to the members
 * that container holds, and every member to the file that holds its bytes.
 *
 * The engine addresses a container by name and a member by name inside it,
 * so the lookup key is (layer, container, member) and never the bare member
 * name: "LORESFX.ADL" exists in data/general.pak and in
 * data/eng/general.pak with different bytes.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_CONTAINER_INDEX_H
#define LOLCORE_CONTAINER_INDEX_H

#include "platform/lol_string.h"
#include "platform/lol_types.h"

#include "data/lol_container_index_data.h"

#include <string>
#include <vector>

namespace lol {

/**
 * The container index of the decomposed tree.
 *
 * A single instance is shared by the whole core; it is read-only and lives
 * for the whole run.
 */
class ContainerIndex {
public:
	/**
	 * @param repoRoot  the repository root, i.e. the directory that holds
	 *                  extracted/ - the member paths in the index are
	 *                  relative to it
	 */
	explicit ContainerIndex(const Path &repoRoot);

	/**
	 * Look up a member of a container.
	 *
	 * @param layer      the language layer: "common", "eng", "fre" or "ger"
	 * @param container  the container name, e.g. "general.pak" (case-insensitive)
	 * @param member     the member name inside the container (case-insensitive)
	 * @return the path of the file holding the member, or an empty path when
	 *         the member is not in the index
	 */
	Path findMember(const String &layer, const String &container,
	                const String &member) const;

	/**
	 * Look up a member of a container, trying the given layers in order and
	 * using the first one that has the container.
	 *
	 * This mirrors how the engine resolves a container: the language specific
	 * copy first, the common one as the fallback.
	 */
	Path findMember(const std::vector<String> &layers, const String &container,
	                const String &member) const;

	/** The containers of the index, in index order. */
	void listContainers(std::vector<String> &layers,
	                    std::vector<String> &containers) const;

	/** The members of a container, in index order. */
	bool listMembers(const String &layer, const String &container,
	                 std::vector<String> &names,
	                 std::vector<Path> &paths) const;

	/** The number of containers in the index. */
	unsigned containerCount() const;

	/** The number of members in the index. */
	unsigned memberCount() const;

	/**
	 * Check the index against the tree: every member must exist and its
	 * size must match the one recorded in the manifest.
	 *
	 * @param report  receives a human readable report of the check
	 * @return true when every member is present and matches
	 */
	bool verify(String &report) const;

private:
	/** The index entry of a container, or nullptr. */
	const ContainerRec *findContainer(const String &layer, const String &container) const;

	Path _root;
};

} // namespace lol

#endif // LOLCORE_CONTAINER_INDEX_H
