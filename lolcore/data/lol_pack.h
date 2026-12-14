/*
 * lolcore — the index of the pack of the PNGs.
 *
 * The pack holds the graphics of the game as pictures of the plane of the
 * indices: the red channel of a picture is the index of the entry of the
 * palette of the screen, and the alpha says if the pixel is drawn at all.
 * The colour of a pixel is therefore the colour the palette of the screen
 * has at the time of the draw, not the colour the picture was baked with.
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

	/**
	 * The path of the picture of the factor 4, relative to the root of the
	 * pack.
	 *
	 * The picture of the factor 4 is the picture of the factor 1 with four
	 * times the pixels: it is the picture of the pack that the scale of the
	 * content of 4 draws.  The column is optional: the member that has no
	 * picture of the factor 4 is drawn out of the picture of the factor 1.
	 */
	std::string pngX4;

	/** The size of the picture of the factor 4, as the manifest says it. */
	uint32 widthX4 = 0;
	uint32 heightX4 = 0;

	/**
	 * The width of the picture of this member at this scale of the content.
	 *
	 * @param scale  the scale of the content: 1 or 4
	 * @return the width of the picture that the scale reads
	 */
	uint32 widthAt(int scale) const {
		return (scale > 1 && widthX4 != 0) ? widthX4 : width;
	}

	/**
	 * The height of the picture of this member at this scale of the content.
	 *
	 * @param scale  the scale of the content: 1 or 4
	 * @return the height of the picture that the scale reads
	 */
	uint32 heightAt(int scale) const {
		return (scale > 1 && heightX4 != 0) ? heightX4 : height;
	}

	/** The digest of the picture. */
	std::string sha256Png;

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
	 * Read the table of the palettes the pack was baked with.
	 *
	 * The table is a JSON document with the palettes (256 colours each) and
	 * the palette of every member of the pack.  A picture of the pack holds
	 * the colour of its pixels and not the index of the palette of the
	 * screen, so the runtime turns a colour back into an index with the
	 * palette the picture was baked with.
	 */
	bool loadPalettes(ReadStream &stream, std::string *error = nullptr);

	/** The same, for a table that is a file on the disk of the host. */
	bool loadPalettesFile(const std::string &path, std::string *error = nullptr);

	/**
	 * The index of the entry of the palette of a member that has this
	 * colour, or -1 when the member has no palette or the colour is not
	 * one of the entries of its palette.
	 */
	int paletteIndex(const std::string &member, uint32 rgb,
	                 const std::string &pak = "") const;

	/** The number of the members of the pack. */
	size_t size() const { return _entries.size(); }

	/** The member of the pack with this number. */
	const PackEntry &at(size_t index) const { return _entries[index]; }

	/** The directory the paths of the pictures are relative to. */
	const std::string &root() const { return _root; }

	/**
	 * The first member of the pack of a member of the game and a frame.
	 */
	const PackEntry *find(const std::string &member, uint32 frame,
	                      const std::string &pak = "") const;

	/**
	 * The first entry of the pack of a member of the game.
	 *
	 * The pack holds one copy of every member of the game: the copy of the
	 * container that the engine opens first, and the name of that container
	 * is the name of the PAK of the entry.
	 */
	const PackEntry *firstOf(const std::string &member,
	                         const std::string &pak = "") const;

	/**
	 * The pixels of a member of the pack.
	 *
	 * The picture is read through the host and is given in RGBA, four bytes
	 * per pixel, row by row from the top left.
	 *
	 * The scale of the pack is the scale of the content of the screen: at
	 * the scale of 4 the picture of the factor 4 of the member is read, and
	 * the member that has no picture of the factor 4 is read out of the
	 * picture of the factor 1.
	 */
	bool loadPixels(const PackEntry &entry, PngImage &image, std::string *error = nullptr) const;

	/**
	 * Read the picture of the factor 1 of a member of the pack.
	 *
	 * The picture of the factor 1 is the picture of the legacy path of the
	 * screen: its colours are the colours of the palette of the scene, and
	 * the page of the indices of 1994 holds their indices.  At the scale of
	 * 4 the page of the indices holds the indices of this picture, and the
	 * true colour frame holds the picture of the factor 4.
	 *
	 * @param entry  the member of the pack
	 * @param image  the picture that is read
	 * @param error  the message of the failure
	 * @return true when the picture was read
	 */
	bool loadPixelsBase(const PackEntry &entry, PngImage &image, std::string *error = nullptr) const;

	/**
	 * Read a picture of the pack by its name.
	 *
	 * @param name   the name of the picture, relative to the root of the pack
	 * @param image  the picture that is read
	 * @param error  the message of the failure
	 * @return true when the picture was read
	 */
	bool loadPixelsFile(const std::string &name, PngImage &image, std::string *error = nullptr) const;

	/**
	 * Set the scale of the content that the pack reads the pictures of.
	 *
	 * @param scale  the scale of the content: 1 or 4
	 */
	void setScale(int scale) { _scale = scale; }

	/** The scale of the content that the pack reads the pictures of. */
	int scale() const { return _scale; }

private:
	std::string _root;
	std::vector<PackEntry> _entries;
	int _scale = 1;

	/** The palette of every member of the pack: the name of the palette. */
	std::map<std::string, std::string> _memberPalette;

	/** The palettes of the pack, by name: 256 colours of 3 bytes. */
	std::map<std::string, std::vector<uint8_t> > _palettes;

	/** The index of the entry of every palette, by the colour of the entry. */
	mutable std::map<std::string, std::map<uint32, int> > _paletteIndexes;
};

} // namespace lol

#endif // LOLCORE_PACK_H
