/*
 * resource/resource.cpp
 *
 * Extracted from the ScummVM Kyra engine into lolcore, our own project on
 * the LoL-specific code.
 *
 * The game code is the game's own: the LoL engine, its opcode interpreter,
 * its scenes, its resources, its scripts, its sequences, its sound and its
 * text. The framework it used to sit on is gone: the calls that reached
 * into ScummVM's common/, graphics/, audio/ and gui/ now reach our own
 * platform layer and our host interface.
 *
 * Original: ScummVM, engines/kyra/resource/resource.cpp
 * Licence:  GPLv3, as ScummVM. See the ScummVM COPYRIGHT file.
 */
/* ScummVM - Graphic Adventure Engine
 *
 * ScummVM is the legal property of its developers, whose names
 * are too numerous to list here. Please refer to the COPYRIGHT
 * file distributed with this source distribution.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

#include "game/engine/util.h"
#include "game/resource/resource.h"
#include "game/resource/resource_intern.h"

#include "platform/lol_stream.h"
#include "host/lol_host.h"
#include "host/lol_host.h"
#include "platform/lol_stream.h"

// port (wave 2D): the decomposed tree has no container files. The port's
// container index knows which files are the members of which container, so
// the resource loader can hand out that archive instead of parsing the byte
// stream of a container file.
#include "data/lol_decomposed_archive.h"
#include "data/lol_settings.h"

namespace Kyra {

Resource::Resource(KyraEngine_v1 *vm) : _archiveCache(), _files(), _archiveFiles(), _protectedFiles(), _loaders(), _vm(vm), _bigEndianPlatForm(vm->gameFlags().platform == lol::kPlatformAmiga || vm->gameFlags().platform == lol::kPlatformSegaCD) {
	initializeLoaders();

	if (_vm->game() == lol::kGameKyra1 && _vm->gameFlags().platform == lol::kPlatformMacintosh)
		lol::SearchManager::instance().addSubDirectoryMatching(lol::FSNode(lol::Settings::getPath("path")).path(), "runtime");

	// Initialize directories for playing from CD or with original
	// directory structure
	if (_vm->game() == lol::kGameKyra3)
		lol::SearchManager::instance().addSubDirectoryMatching(lol::FSNode(lol::Settings::getPath("path")).path(), "malcolm");

	if (_vm->game() == lol::kGameLol)
		lol::SearchManager::instance().addSubDirectoryMatching(lol::FSNode(lol::Settings::getPath("path")).path(), "data", 0, 2);

	_files.addSearch("global_search", &lol::SearchManager::instance().files(), 3);
	// compressed installer archives are added at level '2',
	// but that's done in Resource::reset not here
	_files.addSearch("protected", &_protectedFiles, 1);
	_files.addSearch("archives", &_archiveFiles, 0);
}

Resource::~Resource() {
	_loaders.clear();

	for (ArchiveMap::iterator i = _archiveCache.begin(); i != _archiveCache.end(); ++i)
		delete i->second;
	_archiveCache.clear();
}

bool Resource::reset() {
	unloadAllPakFiles();

	lol::FSNode dir(lol::Settings::getPath("path"));

	if (!dir.exists() || !dir.isDirectory())
		error("invalid game path '%s'", dir.getPath().c_str());

	if (_vm->game() == lol::kGameKyra1 || _vm->game() == lol::kGameEob1) {
		// We only need the file of the tables of the engine for the demo.
		if (_vm->gameFlags().isDemo && !_vm->gameFlags().isTalkie)
			return true;

		if (!_vm->gameFlags().isDemo && _vm->gameFlags().isTalkie) {
			// List of files in the talkie version, which can never be unload.
			static const char *const list[] = {
				"ADL.PAK", "CHAPTER1.VRM", "COL.PAK", "FINALE.PAK", "INTRO1.PAK", "INTRO2.PAK",
				"INTRO3.PAK", "INTRO4.PAK", "MISC.PAK", "SND.PAK", "STARTUP.PAK", "XMI.PAK",
				"CAVE.APK", "DRAGON1.APK", "DRAGON2.APK", "LAGOON.APK", nullptr
			};

			loadProtectedFiles(list);
		} else {
			// We only search in the game path to avoid any invalid PAK or
			// APK files from being picked up. This might happen, for example,
			// when the user has an Android package file in the CWD.
			lol::FSDirectory gameDir(dir);
			lol::ArchiveMemberList files;
			lol::ScopedPtr<lol::FSDirectory> gameDirRuntime;

			gameDir.listMatchingMembers(files, "*.PAK");
			gameDir.listMatchingMembers(files, "*.APK");

			if (_vm->gameFlags().platform == lol::kPlatformMacintosh) {
				gameDirRuntime.reset(gameDir.getSubDirectory("runtime"));
				if (gameDirRuntime) {
					gameDirRuntime->listMatchingMembers(files, "*.PAK");
					gameDirRuntime->listMatchingMembers(files, "*.APK");
				}
			}

			for (lol::ArchiveMemberList::const_iterator i = files.begin(); i != files.end(); ++i) {
				lol::String name = (*i)->getName();
				name.toUppercase();

				// No PAK file
				if (name == "TWMUSIC.PAK" || name == "EYE.PAK")
					continue;

				// We need to only load the script archive for the language the user specified
				if (name == ((_vm->gameFlags().lang == lol::kLanguageEnglish) ? "JMC.PAK" : "EMC.PAK"))
					continue;

				lol::Archive *archive = loadArchive((*i)->getName(), *i);

				if (archive) {
					// Hack for the Spanish version of EOB1. It has an invalid item.dat file in the
					// game directory that needs to have a lower priority than the one in EOBDATA6.PAK.
					bool highPrio = (_vm->game() == lol::kGameEob1 && _vm->gameFlags().lang == lol::kLanguageSpanish && archive->hasFile("ITEM.DAT"));
					_files.add(name, archive, highPrio ? 4 : 0, false);
				}
				else {
					error("Couldn't load PAK file '%s'", name.c_str());
				}
			}
		}
	} else if (_vm->game() == lol::kGameKyra2) {
		if (_vm->gameFlags().useInstallerPackage)
			_files.add("installer", loadInstallerArchive("WESTWOOD", "%03d", 6), 2, false);

		// mouse pointer, fonts, etc. required for initialization
		if (_vm->gameFlags().isDemo && !_vm->gameFlags().isTalkie) {
			loadPakFile("GENERAL.PAK");
		} else {
			loadPakFile("INTROGEN.PAK");
			loadPakFile("OTHER.PAK");
		}
	} else if (_vm->game() == lol::kGameKyra3) {
		loadPakFile("WESTWOOD.001");

		if (!loadFileList("FILEDATA.FDT"))
			error("Couldn't load file: 'FILEDATA.FDT'");
	} else if (_vm->game() == lol::kGameLol) {
		if (_vm->gameFlags().useInstallerPackage)
			_files.add("installer", loadInstallerArchive("WESTWOOD", "%d", 0), 2, false);

		if (!_vm->gameFlags().isTalkie && !_vm->gameFlags().isDemo) {
			static const char *const list[] = {
				"GENERAL.PAK", nullptr
			};

			loadProtectedFiles(list);
		}
	} else if (_vm->game() != lol::kGameEob2) {
		error("Unknown game id: %d", _vm->game());
		return false;   // for compilers that don't support NORETURN
	}

	return true;
}

bool Resource::loadPakFile(const lol::Path &filename) {
	lol::Path filenameFixed(filename);
	filenameFixed.toUppercase();

	lol::ArchiveMemberPtr file = _files.getMember(filenameFixed);
	if (!file)
		return false;

	return loadPakFile(filenameFixed.toString('/'), file);
}

bool Resource::loadPakFile(const lol::String &name, lol::ArchiveMemberPtr file) {
	lol::String nameFixed(name);
	nameFixed.toUppercase();

	if (_archiveFiles.hasArchive(nameFixed) || _protectedFiles.hasArchive(nameFixed))
		return true;

	lol::Archive *archive = loadArchive(nameFixed, file);
	if (!archive)
		return false;

	// The common layer comes before the layer of the language.  A member
	// that is in both layers is the member of the common layer: the game
	// asks for the icons of the items (the member of the common layer has
	// a hundred and thirty eight of them), and the member of the language
	// layer is the one of the intro (it has two).  The order of the list of
	// the files of the game is the order of the loading, not the order of
	// the search.
	_archiveFiles.add(nameFixed, archive, nameFixed.contains('/') ? 0 : 1, false);
	_memberContainers.clear();

	return true;
}

bool Resource::loadFileList(const lol::Path &filedata) {
	lol::ReadStream *f = createReadStream(filedata);

	if (!f)
		return false;

	uint32 filenameOffset = 0;
	while ((filenameOffset = f->readUint32LE()) != 0) {
		uint32 offset = f->pos();
		f->seek(filenameOffset, SEEK_SET);

		uint8 buffer[13];
		f->read(buffer, sizeof(buffer) - 1);
		buffer[12] = 0;
		f->seek(offset + 16, SEEK_SET);

		lol::String filename = lol::String((char *)buffer);
		filename.toUppercase();

		if (filename.hasSuffix(".PAK")) {
			lol::Path path(filename);
			if (!exists(path) && _vm->gameFlags().isDemo) {
				// the demo version supplied with Kyra3 does not
				// contain all pak files listed in filedata.fdt
				// so we don't do anything here if they are non
				// existent.
			} else if (!loadPakFile(path)) {
				delete f;
				error("couldn't load file '%s'", filename.c_str());
				return false;   // for compilers that don't support NORETURN
			}
		}
	}

	delete f;
	return true;
}

bool Resource::loadFileList(const char *const *filelist, uint32 numFiles) {
	if (!filelist)
		return false;

	while (numFiles--) {
		if (!loadPakFile(filelist[numFiles])) {
			error("couldn't load file '%s'", filelist[numFiles]);
			return false;   // for compilers that don't support NORETURN
		}
	}

	return true;
}

bool Resource::loadProtectedFiles(const char *const *list) {
	for (uint i = 0; list[i]; ++i) {
		lol::ArchiveMemberPtr file = _files.getMember(list[i]);
		if (!file)
			error("Couldn't find PAK file '%s'", list[i]);

		lol::Archive *archive = loadArchive(list[i], file);
		if (archive)
			_protectedFiles.add(list[i], archive, 0, false);
		else
			error("Couldn't load PAK file '%s'", list[i]);
	}

	_memberContainers.clear();

	return true;
}

void Resource::unloadPakFile(const lol::String &name, bool remFromCache) {
	lol::String nameFixed(name);
	nameFixed.toUppercase();

	// We do not remove files from '_protectedFiles' here, since
	// those are protected against unloading.
	if (_archiveFiles.hasArchive(nameFixed)) {
		_archiveFiles.remove(nameFixed);
		_memberContainers.clear();
		if (remFromCache) {
			ArchiveMap::iterator iter = _archiveCache.find(nameFixed);
			if (iter != _archiveCache.end()) {
				delete iter->second;
				_archiveCache.erase(nameFixed);
			}
		}
	}
}

bool Resource::isInPakList(const lol::String &name) {
	lol::String nameFixed(name);
	nameFixed.toUppercase();
	return (_archiveFiles.hasArchive(nameFixed) || _protectedFiles.hasArchive(nameFixed));
}

bool Resource::isInCacheList(const lol::String &name) {
	lol::String nameFixed(name);
	nameFixed.toUppercase();
	return (_archiveCache.find(nameFixed) != _archiveCache.end());
}

void Resource::unloadAllPakFiles() {
	_archiveFiles.clear();
	_protectedFiles.clear();
}

void Resource::listFiles(const lol::Path &pattern, lol::ArchiveMemberList &list) {
	_files.listMatchingMembers(list, pattern.toString());
}

uint8 *Resource::fileData(const lol::Path &file, uint32 *size) {
	lol::ReadStream *stream = createReadStream(file);
	if (!stream)
		return nullptr;

	uint32 bufferSize = stream->size();
	// A member of no bytes is not a member: the file of the member is not
	// there, and a buffer of no bytes would be read as the data of the
	// member (the wave W42.4: the build of a tree without the game in it
	// died of a segfault).
	if (bufferSize == 0) {
		delete stream;
		if (size)
			*size = 0;
		return nullptr;
	}

	uint8 *buffer = new uint8[bufferSize];
	assert(buffer);
	if (size)
		*size = bufferSize;
	stream->read(buffer, bufferSize);
	delete stream;
	return buffer;
}

bool Resource::exists(const lol::Path &file, bool errorOutOnFail) {
	if (_files.hasFile(file))
		return true;
	else if (errorOutOnFail)
		error("File '%s' can't be found", file.toString().c_str());
	return false;
}

uint32 Resource::getFileSize(const lol::Path &file) {
	lol::ReadStream *stream = createReadStream(file);
	if (!stream)
		return 0;

	uint32 size = stream->size();
	delete stream;
	return size;
}

bool Resource::loadFileToBuf(const lol::Path &file, void *buf, uint32 maxSize) {
	lol::ReadStream *stream = createReadStream(file);
	if (!stream)
		return false;

	memset(buf, 0, maxSize);
	stream->read(buf, ((int32)maxSize <= stream->size()) ? maxSize : stream->size());
	delete stream;
	return true;
}

lol::String Resource::memberContainer(const lol::String &member) const {
	const std::string key = member.c_str();

	std::map<std::string, std::string>::const_iterator it = _memberContainers.find(key);
	if (it != _memberContainers.end())
		return lol::String(it->second.c_str());

	const lol::Path path(member.c_str());

	// The protected files are asked before the archives.
	std::string container;
	const lol::String protectedName = _protectedFiles.archiveNameOf(path);
	if (!protectedName.empty())
		container = protectedName.c_str();
	else {
		const lol::String archiveName = _archiveFiles.archiveNameOf(path);
		container = archiveName.c_str();
	}

	_memberContainers[key] = container;
	return lol::String(container.c_str());
}

lol::Archive *Resource::getCachedArchive(const lol::String &file) const {
	ArchiveMap::const_iterator a = _archiveCache.find(file);
	return a != _archiveCache.end() ? a->second : 0;
}

lol::ReadStream *Resource::createReadStream(const lol::Path &file) {
	return _files.createReadStreamForMember(file);
}

lol::ReadStream *Resource::createEndianAwareReadStream(const lol::Path &file, int endianness) {
	lol::ReadStream *stream = _files.createReadStreamForMember(file);
	return stream ? new lol::EndianReadStream(stream, (endianness == kForceBE) ? true : (endianness == kForceLE ? false : _bigEndianPlatForm), DisposeAfterUse::YES) : nullptr;
}

lol::Archive *Resource::loadArchive(const lol::String &name, lol::ArchiveMemberPtr member) {
	ArchiveMap::iterator cachedArchive = _archiveCache.find(name);
	if (cachedArchive != _archiveCache.end())
		return cachedArchive->second;

	// port (wave 2D): the extracted tree holds no container files, only the
	// members of every container as separate files. A container of the tree
	// is therefore an archive of those files, and the port's container index
	// knows which file belongs to which container - so hand out that archive
	// instead of parsing a container byte stream.
	//
	// A whole file container (a .TLK talk file, ...) keeps the upstream path:
	// its byte stream is served by the namespace archive and parsed by the
	// loader that handles it.
	lol::Archive *decomposed = lol::decomposedArchive(name);
	if (decomposed) {
		_archiveCache[name] = decomposed;
		return decomposed;
	}

	lol::ReadStream *stream = member->createReadStream();

	if (!stream)
		return nullptr;

	lol::Archive *archive = nullptr;
	for (LoaderList::const_iterator i = _loaders.begin(); i != _loaders.end(); ++i) {
		if ((*i)->checkFilename(name)) {
			if ((*i)->isLoadable(name, *stream)) {
				stream->seek(0, SEEK_SET);
				archive = (*i)->load(member, *stream);
				break;
			} else {
				stream->seek(0, SEEK_SET);
			}
		}
	}

	delete stream;

	if (!archive)
		return nullptr;

	_archiveCache[name] = archive;
	return archive;
}

lol::Archive *Resource::loadInstallerArchive(const lol::Path &file, const lol::String &ext, const uint8 offset) {
	lol::String name(file.toString('/'));
	ArchiveMap::iterator cachedArchive = _archiveCache.find(name);
	if (cachedArchive != _archiveCache.end())
		return cachedArchive->second;

	lol::Archive *archive = InstallerLoader::load(this, file, ext, offset);
	if (!archive)
		return nullptr;

	_archiveCache[name] = archive;
	return archive;
}

#pragma mark -

void Resource::initializeLoaders() {
	_loaders.push_back(LoaderList::value_type(new ResLoaderPak()));
	_loaders.push_back(LoaderList::value_type(new ResLoaderInsMalcolm()));
	_loaders.push_back(LoaderList::value_type(new ResLoaderTlk()));
}

} // End of namespace Kyra
