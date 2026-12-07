/*
 * lolcore — the asset search.
 *
 * The game asks for a file by name and the answer comes from a set of
 * archives, each with a priority: the archives of the protected files win
 * over the archives of the loaded containers, and the global search wins
 * over both.
 *
 * ScummVM's Common::SearchSet does this over Common::Archive. Ours does it
 * over our Archive, with the same operations the game uses:
 *
 *   add(name, archive, priority, autoFree)
 *   getMember(name) / hasFile(name) / createReadStreamForMember(name)
 *   listMatchingMembers(list, pattern)
 *   hasArchive(name) / remove(name) / clear()
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_SEARCH_H
#define LOLCORE_SEARCH_H

#include "data/lol_archive.h"
#include "platform/lol_string.h"
#include "platform/lol_types.h"

#include <vector>

namespace lol {

/**
 * A set of archives, searched by priority.
 *
 * The archives are searched in the order of their priority: the higher the
 * priority, the earlier the archive is consulted.
 */
/**
 * Match a name against a file name pattern.
 *
 * The pattern may hold '*' (any run of characters) and '?' (one
 * character). The match is case insensitive, as it was in the framework.
 */
/** True when the path exists in the file tree of the host. */
bool hostPathExists(const Path &path);

/** True when the path is a directory of the file tree of the host. */
bool hostPathIsDirectory(const Path &path);

/** The names of the files of a directory of the file tree of the host. */
bool hostListDirectory(const Path &path, std::vector<String> &names);

bool matchFilePattern(const char *pattern, const char *name);

/**
 * The pattern of the save files: '*' is any run of characters, '?' is one
 * character, '#' is one digit, and a backslash escapes the character that
 * follows it. The match ignores the case, as it did in the framework.
 */
bool matchSavePattern(const char *pattern, const char *name);

class SearchSet {
public:
	SearchSet() = default;
	~SearchSet();

	/**
	 * Add an archive to the set.
	 *
	 * @param name      the name of the archive
	 * @param archive   the archive; the set takes ownership when autoFree
	 * @param priority  the higher the priority, the earlier it is searched
	 * @param autoFree  true when the set owns the archive
	 */
	void add(const String &name, Archive *archive, int priority, bool autoFree);

	/**
	 * Add another search to the set.
	 *
	 * The set searches through the other search as it searches through
	 * an archive. The other search is not owned by this one.
	 */
	void addSearch(const String &name, SearchSet *search, int priority);

	/** The member with this name, or null. */
	ArchiveMemberPtr getMember(const Path &path) const;

	/** True when one of the archives holds this name. */
	bool hasFile(const Path &path) const;

	/** Open the member with this name. The caller owns the stream. */
	ReadStream *createReadStreamForMember(const Path &path) const;

	/**
	 * Every member whose name matches the pattern.
	 *
	 * The pattern is a file name pattern with '*' and '?' wildcards.
	 */
	void listMatchingMembers(ArchiveMemberList &list, const String &pattern) const;

	/**
	 * The name of the archive of the set that holds the member.
	 *
	 * The archives are searched in the order of their priority: the first
	 * archive that holds the member is the archive the game reads it from.
	 *
	 * @return the name of the archive, or an empty string when no archive of
	 *         the set holds the member
	 */
	String archiveNameOf(const Path &path) const;

	/** True when an archive with this name is in the set. */
	bool hasArchive(const String &name) const;

	/** Remove the archive with this name. */
	void remove(const String &name);

	/** Remove every archive. */
	void clear();

	/** The number of archives in the set. */
	size_t size() const { return _archives.size(); }

private:
	/** One thing the set searches through. */
	struct Entry {
		String name;
		Archive *archive = nullptr;
		SearchSet *search = nullptr;
		int priority = 0;
		bool autoFree = false;
	};

	/** The archives and searches, sorted so that the highest priority comes first. */
	std::vector<Entry> _archives;
};

/**
 * The global search: the set of archives the game reads its assets from.
 *
 * There is one instance of it, shared by the whole game.
 */
class SearchManager {
public:
	static SearchManager &instance();

	/** Add an archive to the global search. */
	void add(const String &name, Archive *archive, int priority, bool autoFree);

	/** Add a subdirectory of the game tree to the global search. */
	void addSubDirectoryMatching(const Path &dir, const String &subdir, int priority = 0, int depth = 0);

	/**
	 * Add a directory of the game tree to the global search.
	 *
	 * The files of the directory are the members of the archive it
	 * becomes.
	 */
	void addDirectory(const Path &dir, int priority = 0);

	/** The member with this name, or null. */
	ArchiveMemberPtr getMember(const Path &path) const;

	/** True when the global search holds this name. */
	bool hasFile(const Path &path) const;

	/** Open the member with this name. The caller owns the stream. */
	ReadStream *createReadStreamForMember(const Path &path) const;

	/** Every member whose name matches the pattern. */
	void listMatchingMembers(ArchiveMemberList &list, const String &pattern) const;

	/**
	 * The set of archives of the global search.
	 *
	 * The game puts the global search into its own set of archives, so
	 * it is given out as a search of its own.
	 */
	SearchSet &files() { return _files; }

private:
	SearchManager() = default;

	SearchSet _files;
};

/**
 * A node of the file tree.
 *
 * The game asks the file system for the game directory and for the save
 * files. In UE this is the platform file layer.
 */
class FSNode {
public:
	FSNode() = default;
	explicit FSNode(const Path &path) : _path(path) {}

	const Path &path() const { return _path; }
	String getPath() const { return _path.toString(); }

	bool exists() const;
	bool isDirectory() const;

private:
	Path _path;
};

/** A directory of the file tree. */
class FSDirectory {
public:
	FSDirectory() = default;
	explicit FSDirectory(const FSNode &node) : _node(node) {}

	/** The members of the directory matching the pattern. */
	void listMatchingMembers(ArchiveMemberList &list, const String &pattern) const;

	/** The subdirectory with this name, or null. */
	FSDirectory *getSubDirectory(const String &name) const;

private:
	FSNode _node;
};

/**
 * A file of the game tree.
 *
 * The game opens its own files through this: the save files, and the
 * files of the engine data directory.
 */
class File {
public:
	File() = default;
	explicit File(const Path &path) : _path(path) {}

	bool open(const Path &path);
	void close();
	bool isOpen() const { return _open; }

	ReadStream *readStream() const { return _stream; }

	const Path &path() const { return _path; }

private:
	Path _path;
	ReadStream *_stream = nullptr;
	bool _open = false;
};

} // namespace lol

#endif // LOLCORE_SEARCH_H
