/*
 * port shim: standalone port file, not part of upstream ScummVM.
 *
 * Manifest-backed archive: every extracted asset (extracted/manifest.json ->
 * port/manifest_index.h) is addressed by its original member name; reads
 * return the raw byte-for-byte member blob from the extracted tree, exactly
 * where the original .PAK container parsing would have yielded them.
 */

#ifndef PORT_FILESYSTEM_H
#define PORT_FILESYSTEM_H

#include "common/archive.h"
#include "common/hashmap.h"
#include "common/path.h"
#include "common/str.h"

#include "backend/manifest_index.h"

class PortArchive : public Common::Archive {
public:
	explicit PortArchive(const Common::Path &root);

	bool hasFile(const Common::Path &path) const override;
	bool isPathDirectory(const Common::Path &path) const override { (void)path; return false; }
	int listMembers(Common::ArchiveMemberList &list) const override;
	const Common::ArchiveMemberPtr getMember(const Common::Path &path) const override;
	Common::SeekableReadStream *createReadStreamForMember(const Common::Path &path) const override;

private:
	const ManifestRec *find(const Common::Path &path) const;

	Common::Path _root;
};

/** Register the extracted-asset archive and the save directory. */
void portSetupFilesystem(const Common::Path &extractedRoot);

#endif
