/*
 * lolcore — the index of the pack of the PNGs.
 *
 * The pack holds the graphics of the game as pictures in true colour: the
 * RGB of a picture is the colour of the pixel, and the alpha says if the
 * pixel is drawn at all.
 *
 * The colour of a picture is the colour the pixel had at the moment the
 * game drew the member: the picture is baked with the palette that was in
 * force then, and the pack holds no palette at all.  A member that is
 * drawn under more than one palette is in the pack once per palette, and
 * the column "palette_key" of the manifest names the palette of every
 * picture: the key is the name of the file of the palette of the game, the
 * name of the member that carries a palette of its own, or the name of the
 * palette of the screen.  The key is a name and not a palette: the port
 * carries no colour of a palette anywhere.
 *
 * The manifest of the pack is a table of tab separated values.  Its header
 * names the columns, so a column that is not there is simply not read and a
 * column that is added is simply not used.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_PACK_H
#define LOLCORE_PACK_H

#include "data/lol_png.h"
#include "platform/lol_stream.h"
#include "platform/lol_types.h"

#include <cstdint>
#include <map>
#include <string>
#include <unordered_map>
#include <vector>

namespace lol {

/**
 * One member of the pack: a picture of a frame of a member of the game.
 */
struct PackEntry {
	/** The PAK of the original game that the member came from. */
	std::string pak;

	/** The member of the game, e.g. "FACE01.SHP". */
	std::string member;

	/** The number of the frame inside the member. */
	uint32 frame = 0;

	/** The path of the picture, relative to the root of the pack. */
	std::string png;

	/** The size of the picture, as the manifest says it. */
	uint32 width = 0;
	uint32 height = 0;

	/** The digest of the picture. */
	std::string sha256Png;

	/**
	 * The key of the palette the picture was baked with: the name of the
	 * palette of the game, the name of the member that carries a palette
	 * of its own, or an empty string for the picture that is the fallback
	 * of the member.
	 */
	std::string paletteKey;

	/** The scene of the screenshot the member was taken from. */
	std::string scene;

	/** The place of the member on the screen of the screenshot. */
	int x = 0;
	int y = 0;

	/** The number of the pixels that are not transparent. */
	uint32 opaquePixels = 0;

	/** The number of the pixels that differ from the screen of the old port. */
	uint32 diffPixels = 0;

	/** The tool that made the picture. */
	std::string tool;

	/** A name of the entry, for the logs: "FACE01.SHP#0". */
	std::string key() const;
};

/**
 * The index of the pack.
 */
class Pack {
public:
	/**
	 * Read the manifest of the pack.
	 *
	 * @param stream  the bytes of the manifest
	 * @param root    the directory the paths of the pictures are relative to
	 * @param error   the reason of the failure, when there is one
	 * @return true when the manifest was read
	 */
	bool load(ReadStream &stream, const std::string &root, std::string *error = nullptr);

	/**
	 * The same, for a manifest that is a file on the disk of the host.
	 */
	bool loadFile(const std::string &manifestPath, std::string *error = nullptr);

	/**
	 * The picture of a member and a frame under a palette.
	 *
	 * The picture under the key that is named is the one that was baked
	 * with that palette.  The member has no picture under that key when
	 * the key is not known: the lookup returns nothing then, and the
	 * caller decides what the member is served with (the picture of the
	 * member under the palette of the member, the fallback of the member).
	 */
	const PackEntry *find(const std::string &member, uint32 frame,
	                       const std::string &paletteKey) const;

	/** The number of the members of the pack. */
	size_t size() const { return _entries.size(); }

	/** The member of the pack with this number. */
	const PackEntry &at(size_t index) const { return _entries[index]; }

	/** The directory the paths of the pictures are relative to. */
	const std::string &root() const { return _root; }

	/**
	 * The first member of the pack of a member of the game and a frame.
	 */
	const PackEntry *find(const std::string &member, uint32 frame) const;

	/**
	 * The first entry of the pack of a member of the game.
	 *
	 * The pack holds one copy of every member of the game: the copy of the
	 * container that the engine opens first, and the name of that container
	 * is the name of the PAK of the entry.
	 */
	const PackEntry *firstOf(const std::string &member) const;

	/**
	 * The pixels of a member of the pack.
	 *
	 * The picture is read through the host and is given in RGBA, four bytes
	 * per pixel, row by row from the top left.
	 */
	bool loadPixels(const PackEntry &entry, PngImage &image, std::string *error = nullptr) const;

private:
	std::string _root;
	std::vector<PackEntry> _entries;

	// The index of the pack: the picture of a member and a frame under a key
	// of the palette is found without a walk over every row of the manifest.
	// The walk is the cost of every draw of a figure of the pack, and the
	// figures are drawn again and again (the redraw of the figures when the
	// key of the palette changes).
	std::unordered_map<std::string, const PackEntry *> _index;
	std::unordered_map<std::string, const PackEntry *> _fallback;
};

} // namespace lol

#endif // LOLCORE_PACK_H
