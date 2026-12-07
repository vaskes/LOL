/*
 * lolcore — the asset search.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_search.h"

#include "data/lol_file_tree_archive.h"

#include "host/lol_host.h"

#include <algorithm>
#include <cstdio>

namespace lol {

bool hostPathExists(const Path &path) {
	Host *host = getHost();
	return host ? host->pathExists(path.toString().c_str()) : false;
}

bool hostPathIsDirectory(const Path &path) {
	Host *host = getHost();
	return host ? host->pathIsDirectory(path.toString().c_str()) : false;
}

bool hostListDirectory(const Path &path, std::vector<String> &names) {
	Host *host = getHost();
	if (!host)
		return false;

	std::vector<std::string> raw;
	host->listDirectory(path.toString().c_str(), raw);

	for (const std::string &name : raw)
		names.push_back(name.c_str());

	return true;
}

/**
 * Match a name against a file name pattern.
 *
 * The pattern may hold '*' (any run of characters) and '?' (one character).
 * The match is case insensitive, as it was in the framework.
 */
bool matchFilePattern(const char *pattern, const char *name) {
	const char *p = pattern;
	const char *n = name;
	const char *starP = nullptr;
	const char *starN = nullptr;

	while (*n) {
		if (*p == '?' || (*p && tolower((unsigned char)*p) == tolower((unsigned char)*n))) {
			++p;
			++n;
		} else if (*p == '*') {
			starP = ++p;
			starN = n;
		} else if (starP) {
			p = starP;
			n = ++starN;
		} else {
			return false;
		}
	}

	while (*p == '*')
		++p;
	return *p == '\0';
}

bool matchSavePattern(const char *pattern, const char *name) {
	// The semantics of the framework: '*' is any run of characters, '?' is
	// one character, '#' is one digit, and a backslash escapes the next
	// character. The case does not matter.
	const char *p = pattern;
	const char *n = name;
	const char *starP = nullptr;
	const char *starN = nullptr;
	bool escaped = false;

	for (;;) {
		if (*p == '\0') {
			if (*n == '\0')
				return true;
			if (starP) {
				p = starP;
				n = ++starN;
				escaped = false;
				continue;
			}
			return false;
		}

		if (!escaped && *p == '*') {
			starP = ++p;
			starN = n;
			continue;
		}

		if (!escaped && *p == '\\') {
			escaped = true;
			++p;
			continue;
		}

		bool matched;
		if (escaped) {
			matched = (*p == *n);
		} else if (*p == '?') {
			matched = true;
		} else if (*p == '#') {
			matched = (*n >= '0' && *n <= '9');
		} else {
			matched = (tolower((unsigned char)*p) == tolower((unsigned char)*n));
		}

		if (matched) {
			++p;
			++n;
			escaped = false;
			continue;
		}

		if (starP) {
			p = starP;
			n = ++starN;
			escaped = false;
			continue;
		}
		return false;
	}
}

// ---------------------------------------------------------------------------
// SearchSet
// ---------------------------------------------------------------------------

SearchSet::~SearchSet() {
	for (auto &e : _archives) {
		if (e.autoFree)
			delete e.archive;
	}
}

void SearchSet::add(const String &name, Archive *archive, int priority, bool autoFree) {
	// An archive with this name replaces the old one.
	remove(name);

	Entry e;
	e.name = name;
	e.archive = archive;
	e.priority = priority;
	e.autoFree = autoFree;
	_archives.push_back(e);

	// The highest priority is searched first.
	std::stable_sort(_archives.begin(), _archives.end(),
	                 [](const Entry &a, const Entry &b) { return a.priority > b.priority; });
}

void SearchSet::addSearch(const String &name, SearchSet *search, int priority) {
	// A search with this name replaces the old one.
	remove(name);

	Entry e;
	e.name = name;
	e.search = search;
	e.priority = priority;
	e.autoFree = false;
	_archives.push_back(e);

	// The highest priority is searched first.
	std::stable_sort(_archives.begin(), _archives.end(),
	                 [](const Entry &a, const Entry &b) { return a.priority > b.priority; });
}

ArchiveMemberPtr SearchSet::getMember(const Path &path) const {
	for (const auto &e : _archives) {
		if (e.search) {
			ArchiveMemberPtr member = e.search->getMember(path);
			if (member)
				return member;
			continue;
		}

		ArchiveMemberPtr member = e.archive->getMember(path);
		if (member)
			return member;
	}
	return ArchiveMemberPtr();
}

bool SearchSet::hasFile(const Path &path) const {
	for (const auto &e : _archives) {
		if (e.search) {
			if (e.search->hasFile(path))
				return true;
			continue;
		}

		if (e.archive->hasFile(path))
			return true;
	}
	return false;
}

ReadStream *SearchSet::createReadStreamForMember(const Path &path) const {
	for (const auto &e : _archives) {
		if (e.search) {
			ReadStream *stream = e.search->createReadStreamForMember(path);
			if (stream)
				return stream;
			continue;
		}

		ReadStream *stream = e.archive->createReadStreamForMember(path);
		if (stream)
			return stream;
	}
	return nullptr;
}

void SearchSet::listMatchingMembers(ArchiveMemberList &list, const String &pattern) const {
	for (const auto &e : _archives) {
		if (e.search) {
			e.search->listMatchingMembers(list, pattern);
			continue;
		}

		ArchiveMemberList members;
		e.archive->listMembers(members);
		for (const auto &member : members) {
			if (matchFilePattern(pattern.c_str(), member->getName().c_str()))
				list.push_back(member);
		}
	}
}

String SearchSet::archiveNameOf(const Path &path) const {
	for (const auto &e : _archives) {
		if (e.search) {
			const String name = e.search->archiveNameOf(path);
			if (!name.empty())
				return name;
			continue;
		}

		if (e.archive && e.archive->hasFile(path))
			return e.name;
	}
	return String();
}

bool SearchSet::hasArchive(const String &name) const {
	for (const auto &e : _archives) {
		if (e.name.equalsIgnoreCase(name))
			return true;
	}
	return false;
}

void SearchSet::remove(const String &name) {
	for (auto it = _archives.begin(); it != _archives.end(); ++it) {
		if (it->name.equalsIgnoreCase(name)) {
			if (it->autoFree)
				delete it->archive;
			_archives.erase(it);
			return;
		}
	}
}

void SearchSet::clear() {
	for (auto &e : _archives) {
		if (e.autoFree)
			delete e.archive;
	}
	_archives.clear();
}

// ---------------------------------------------------------------------------
// SearchManager
// ---------------------------------------------------------------------------

SearchManager &SearchManager::instance() {
	static SearchManager manager;
	return manager;
}

void SearchManager::add(const String &name, Archive *archive, int priority, bool autoFree) {
	_files.add(name, archive, priority, autoFree);
}

void SearchManager::addSubDirectoryMatching(const Path &dir, const String &subdir, int priority, int depth) {
	// The directory is an archive of its own: the game asks its assets
	// of it as it asks them of the containers.
	const Path root = dir.join(Path(subdir.c_str()));

	if (!hostPathIsDirectory(root))
		return;

	_files.add(subdir, new FileTreeArchive(root), priority, true);

	// The directories under it are archives as well, when the game
	// looks that deep.
	if (depth <= 0)
		return;

	std::vector<String> names;
	if (!hostListDirectory(root, names))
		return;

	for (const String &name : names) {
		const Path child = root.join(Path(name.c_str()));
		if (!hostPathIsDirectory(child))
			continue;

		_files.add(name, new FileTreeArchive(child), priority, true);
	}
}

void SearchManager::addDirectory(const Path &dir, int priority) {
	if (!hostPathIsDirectory(dir))
		return;

	_files.add(dir.baseName(), new FileTreeArchive(dir), priority, true);
}

ArchiveMemberPtr SearchManager::getMember(const Path &path) const {
	return _files.getMember(path);
}

bool SearchManager::hasFile(const Path &path) const {
	return _files.hasFile(path);
}

ReadStream *SearchManager::createReadStreamForMember(const Path &path) const {
	return _files.createReadStreamForMember(path);
}

void SearchManager::listMatchingMembers(ArchiveMemberList &list, const String &pattern) const {
	_files.listMatchingMembers(list, pattern);
}

// ---------------------------------------------------------------------------
// FSNode / FSDirectory / File
// ---------------------------------------------------------------------------

bool FSNode::exists() const {
	return hostPathExists(_path);
}

bool FSNode::isDirectory() const {
	return hostPathIsDirectory(_path);
}

void FSDirectory::listMatchingMembers(ArchiveMemberList &list, const String &pattern) const {
	std::vector<String> names;
	if (!hostListDirectory(_node.path(), names))
		return;

	for (const String &name : names) {
		const Path path(name.c_str());

		if (hostPathIsDirectory(_node.path().join(path)))
			continue;

		if (!matchFilePattern(pattern.c_str(), name.c_str()))
			continue;

		list.push_back(ArchiveMemberList::value_type(new FileTreeMember(_node.path(), path)));
	}
}

FSDirectory *FSDirectory::getSubDirectory(const String &name) const {
	(void)name;
	return nullptr;
}

bool File::open(const Path &path) {
	close();
	_path = path;
	_stream = new FileReadStream(path);
	_open = true;
	return true;
}

void File::close() {
	delete _stream;
	_stream = nullptr;
	_open = false;
}

} // namespace lol
