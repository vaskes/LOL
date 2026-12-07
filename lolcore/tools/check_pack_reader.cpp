/*
 * lolcore — the check of the index of the pack.
 *
 * The index of the pack has to give the picture of every member of the
 * manifest, with the size that the manifest says, with a mask of the
 * transparency that is 0 or 255 everywhere, and with the number of the pixels
 * that are not transparent that the manifest says.
 *
 * The lookup of the pack is checked as well: a member and a frame have to
 * give their picture, and when the manifest holds a member and a frame under
 * several palettes, the lookup has to give the picture of the palette that is
 * asked for.  The pack holds one picture of a member and a frame under every
 * palette that the member is drawn under, and a lookup that takes no palette
 * cannot tell these pictures apart.  The check is red until the lookup of the
 * pack takes the palette.
 *
 * The manifest that is read is the one of the rebake, so the check runs on
 * the pictures of the tree and not on a picture made for the check.
 *
 * The palette of a member is not a column of the pack any more, so the check
 * reads the manifest itself, with its own reader, to know the palette of
 * every picture and to compare it with the picture that the lookup gives.
 *
 * Usage: check_pack_reader [manifest.tsv]
 */

#include "data/lol_pack.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <map>
#include <set>
#include <string>
#include <vector>

namespace lol {

// The stream of the platform asks the host for the files that it opens.  The
// check is a program of its own, so it opens the files of the tree itself.
bool hostOpenFile(const Path &path, std::vector<uint8_t> &out) {
	FILE *f = fopen(path.c_str(), "rb");
	if (!f)
		return false;
	fseek(f, 0, SEEK_END);
	const long size = ftell(f);
	fseek(f, 0, SEEK_SET);
	out.resize(size > 0 ? (size_t)size : 0);
	const size_t got = out.empty() ? 0 : fread(out.data(), 1, out.size(), f);
	fclose(f);
	return got == out.size();
}

} // namespace lol

/** One line of the manifest, as the check reads it. */
struct ManifestRow {
	std::string member;
	uint32 frame = 0;
	std::string paletteKey;
	std::string png;
	std::string sha256Png;
};

static int g_problems = 0;

static void check(bool ok, const char *what) {
	if (ok) {
		printf("  ok   %s\n", what);
	} else {
		printf("  FAIL %s\n", what);
		g_problems++;
	}
}

/** Split a line on its tabs. */
static void splitLine(const std::string &line, std::vector<std::string> &out) {
	out.clear();
	size_t start = 0;
	while (true) {
		const size_t tab = line.find('\t', start);
		if (tab == std::string::npos) {
			out.push_back(line.substr(start));
			break;
		}
		out.push_back(line.substr(start, tab - start));
		start = tab + 1;
	}
}

/** The number of a column of the header, or -1 when there is no such column. */
static int columnIndex(const std::vector<std::string> &header, const char *name) {
	for (size_t i = 0; i < header.size(); i++) {
		if (header[i] == name)
			return (int)i;
	}
	return -1;
}

/** The text of a column of a line, empty when the column is not there. */
static std::string columnText(const std::vector<std::string> &columns, int index) {
	if (index < 0 || (size_t)index >= columns.size())
		return std::string();
	return columns[index];
}

/**
 * Read the rows of the manifest with the reader of the check.
 *
 * The palette of a picture is a column of the manifest and not a field of
 * the pack, so the check has to read the manifest itself to know the palette
 * of every picture.
 */
static bool readManifestRows(const std::string &path, std::vector<ManifestRow> &rows,
                              bool *hasPaletteColumn, std::string *error) {
	rows.clear();
	*hasPaletteColumn = false;

	lol::Path file(path.c_str());
	std::vector<uint8_t> bytes;
	if (!lol::hostOpenFile(file, bytes) || bytes.empty()) {
		*error = "the manifest " + path + " could not be opened";
		return false;
	}

	const std::string text((const char *)bytes.data(), bytes.size());

	std::vector<std::string> header;
	std::vector<std::string> columns;
	int memberColumn = -1;
	int frameColumn = -1;
	int paletteColumn = -1;
	int pngColumn = -1;
	int shaColumn = -1;
	bool haveHeader = false;

	size_t at = 0;
	while (at <= text.size()) {
		const size_t end = text.find('\n', at);
		std::string line = (end == std::string::npos) ? text.substr(at)
		                                              : text.substr(at, end - at);
		at = (end == std::string::npos) ? text.size() + 1 : end + 1;

		if (!line.empty() && line[line.size() - 1] == '\r')
			line.erase(line.size() - 1);
		if (line.empty())
			continue;

		splitLine(line, columns);

		if (!haveHeader) {
			header = columns;
			haveHeader = true;
			memberColumn = columnIndex(header, "member");
			frameColumn = columnIndex(header, "frame");
			paletteColumn = columnIndex(header, "palette_key");
			pngColumn = columnIndex(header, "png");
			shaColumn = columnIndex(header, "sha256_png");
			if (memberColumn < 0 || frameColumn < 0) {
				*error = "the manifest has no column member or frame";
				return false;
			}
			*hasPaletteColumn = paletteColumn >= 0;
			continue;
		}

		ManifestRow row;
		row.member = columnText(columns, memberColumn);
		row.frame = (uint32)strtoul(columnText(columns, frameColumn).c_str(), nullptr, 10);
		row.paletteKey = columnText(columns, paletteColumn);
		row.png = columnText(columns, pngColumn);
		row.sha256Png = columnText(columns, shaColumn);
		rows.push_back(row);
	}

	if (!haveHeader) {
		*error = "the manifest is empty";
		return false;
	}

	return true;
}

int main(int argc, char **argv) {
	const std::string manifest = (argc >= 2) ? argv[1] : "docs/port/rebake/manifest.tsv";

	printf("=== the manifest of the pack ===\n");
	printf("manifest: %s\n", manifest.c_str());

	lol::Pack pack;
	std::string error;
	if (!pack.loadFile(manifest, &error)) {
		printf("  FAIL the manifest is not read: %s\n", error.c_str());
		printf("PROBLEMS: 1\n");
		return 1;
	}
	printf("members: %u\n", (unsigned)pack.size());
	check(pack.size() > 0, "the manifest gives members of the pack");

	// Every picture of the manifest has to be there, with the size and the
	// mask of the transparency that the manifest says.
	uint32 pictures = 0;
	uint32 opaqueMismatch = 0;
	uint32 sizeMismatch = 0;
	uint32 alphaMismatch = 0;
	std::set<std::string> scenes;

	for (size_t i = 0; i < pack.size(); i++) {
		const lol::PackEntry &entry = pack.at(i);
		scenes.insert(entry.scene);

		lol::PngImage image;
		if (!pack.loadPixels(entry, image, &error)) {
			printf("  FAIL the picture of %s is not read: %s\n", entry.key().c_str(), error.c_str());
			g_problems++;
			continue;
		}
		pictures++;

		if (entry.width != 0 && entry.height != 0 &&
		    ((uint32)image.width != entry.width || (uint32)image.height != entry.height)) {
			sizeMismatch++;
		}

		uint32 opaque = 0;
		bool alphaIsMask = true;
		for (size_t p = 0; p < image.pixels.size(); p += 4) {
			const uint8 alpha = image.pixels[p + 3];
			if (alpha != 0 && alpha != 255)
				alphaIsMask = false;
			if (alpha == 255)
				opaque++;
		}
		if (!alphaIsMask)
			alphaMismatch++;
		if (entry.opaquePixels != 0 && opaque != entry.opaquePixels)
			opaqueMismatch++;
	}

	check(pictures == pack.size(), "every member of the manifest has a picture");
	check(sizeMismatch == 0, "the size of every picture is the size of the manifest");
	check(alphaMismatch == 0, "the alpha of every picture is 0 or 255");
	check(opaqueMismatch == 0, "the number of the opaque pixels is the number of the manifest");

	printf("scenes: %u\n", (unsigned)scenes.size());

	// The lookup of a member and a frame has to give their picture.
	bool lookupOk = true;
	for (size_t i = 0; i < pack.size(); i++) {
		const lol::PackEntry &entry = pack.at(i);
		const lol::PackEntry *found = pack.find(entry.member, entry.frame);
		if (!found || found->member != entry.member || found->frame != entry.frame) {
			lookupOk = false;
			printf("  FAIL the member %s is not found\n", entry.key().c_str());
			break;
		}
	}
	check(lookupOk, "every member of the manifest is found by its member and its frame");
	check(pack.find("NO-SUCH-MEMBER.SHP", 0) == nullptr, "a member that is not in the pack is not found");

	// The palette of a picture is a column of the manifest and not a field of
	// the pack, so the check reads the manifest itself and asks the lookup
	// for every picture of it: the picture of a member and a frame under the
	// palette that the manifest says.
	//
	// The pack holds one picture of a member and a frame under every palette
	// that the member is drawn under, and the pictures of the palettes are
	// not the same.  A lookup that takes no palette gives the first of them
	// and cannot tell them apart, so the criterion of the palette stays: the
	// check is red until the lookup of the pack takes the palette.
	std::vector<ManifestRow> rows;
	bool hasPaletteColumn = false;
	std::string readError;
	if (!readManifestRows(manifest, rows, &hasPaletteColumn, &readError)) {
		printf("  FAIL the manifest is not read by the check: %s\n", readError.c_str());
		g_problems++;
	} else {
		// The palette of a picture of the lookup, for the report.
		std::map<std::string, std::string> paletteOfPicture;
		for (size_t i = 0; i < rows.size(); i++)
			paletteOfPicture[rows[i].png] = rows[i].paletteKey;

		uint32 wrongPicture = 0;
		uint32 wrongPalette = 0;
		uint32 membersUnderSeveralPalettes = 0;
		std::map<std::string, std::set<std::string> > palettesPerMemberFrame;

		for (size_t i = 0; i < rows.size(); i++) {
			const ManifestRow &row = rows[i];
			palettesPerMemberFrame[row.member + "#" + std::to_string(row.frame)].insert(row.paletteKey);

			const lol::PackEntry *found = pack.find(row.member, row.frame);
			if (!found) {
				wrongPicture++;
				printf("  FAIL the picture %s of the palette %s is not found\n",
				       row.png.c_str(), row.paletteKey.c_str());
				continue;
			}
			if (found->png != row.png) {
				wrongPicture++;
				const std::string gotPalette =
				    paletteOfPicture.find(found->png) != paletteOfPicture.end()
				        ? paletteOfPicture.find(found->png)->second
				        : std::string("?");
				if (gotPalette != row.paletteKey)
					wrongPalette++;
				if (wrongPicture <= 8) {
					printf("  FAIL the picture %s of the palette %s is not found: the lookup gives the picture %s of the palette %s\n",
					       row.png.c_str(), row.paletteKey.c_str(), found->png.c_str(),
					       gotPalette.c_str());
				}
			}
		}

		for (std::map<std::string, std::set<std::string> >::const_iterator it =
		         palettesPerMemberFrame.begin();
		     it != palettesPerMemberFrame.end(); ++it) {
			if (it->second.size() > 1)
				membersUnderSeveralPalettes++;
		}

		printf("members and frames under several palettes: %u\n", membersUnderSeveralPalettes);

		if (!hasPaletteColumn) {
			// The criterion of the palette cannot be judged: the manifest
			// does not name the palette of its pictures.
			check(false, "the manifest names the palette of every picture");
		} else {
			// One criterion, one problem: the picture of a member and a
			// frame under the palette that the manifest says.
			check(wrongPicture == 0,
			      "every picture of the manifest is found under the palette it is drawn under");
		}
		if (wrongPalette != 0)
			printf("  the lookup gives the picture of another palette in %u cases\n",
			       wrongPalette);
	}

	// The manifest of a pack that is not there has to be refused.
	{
		lol::Pack empty;
		std::string why;
		check(!empty.loadFile("docs/port/rebake/no-such-manifest.tsv", &why),
		      "a manifest that is not there is refused");
	}

	printf("PROBLEMS: %d\n", g_problems);
	if (g_problems) {
		printf("THE CHECK HAS PROBLEMS\n");
		return 1;
	}
	printf("THE CHECK PASSED\n");
	return 0;
}