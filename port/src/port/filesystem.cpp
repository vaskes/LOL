/*
 * port shim: standalone port file, not part of upstream ScummVM.
 */

#include "port/filesystem.h"

#include "common/archive.h"
#include "common/path.h"
#include "common/str.h"
#include "common/util.h"

#include "backends/fs/stdiostream.h"

#include "backend/manifest_index.h"

PortArchive::PortArchive(const Common::Path &root) : _root(root) {}

const ManifestRec *PortArchive::find(const Common::Path &path) const {
	const Common::String name = path.baseName();
	for (unsigned i = 0; i < PORT_MANIFEST_N; ++i) {
		const ManifestRec &rec = PORT_MANIFEST[i];
		if (Common::String(rec.member_name).equalsIgnoreCase(name))
			return &rec;
	}
	return nullptr;
}

bool PortArchive::hasFile(const Common::Path &path) const {
	return find(path) != nullptr;
}

int PortArchive::listMembers(Common::ArchiveMemberList &list) const {
	int n = 0;
	for (unsigned i = 0; i < PORT_MANIFEST_N; ++i)
		list.push_back(Common::ArchiveMemberPtr(new Common::GenericArchiveMember(
			Common::Path(PORT_MANIFEST[i].member_name), *this)));
	return n = (int)PORT_MANIFEST_N;
}

const Common::ArchiveMemberPtr PortArchive::getMember(const Common::Path &path) const {
	return Common::ArchiveMemberPtr(new Common::GenericArchiveMember(path, *this));
}

Common::SeekableReadStream *PortArchive::createReadStreamForMember(const Common::Path &path) const {
	const ManifestRec *rec = find(path);
	if (!rec)
		return nullptr;
	Common::String full = _root.toString();
	full += "/";
	full += rec->output_path;
	return StdioStream::makeFromPath(full, StdioStream::WriteMode_Read);
}

void portSetupFilesystem(const Common::Path &extractedRoot) {
	SearchMan.add("extracted-manifest",
		new PortArchive(extractedRoot), 0);
}
