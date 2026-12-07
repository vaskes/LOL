/*
 * lolcore — the data of the fonts of the port.
 *
 * The fonts of the game are not read out of the FNT of DOS any more: the
 * runtime reads the metrics of a font out of the file port/data/fonts.json
 * and the glyphs of the font out of the atlas of the PNGs next to it.
 *
 * The atlas holds the indices of the colour map of the text and not the
 * colours: the text of the game is drawn in the colours of the moment,
 * and the runtime gives the colour of an index with the colour map of the
 * screen.  The draw of the glyph is the draw of the font of 1994, pixel
 * by pixel.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_FONTS_H
#define LOLCORE_FONTS_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/**
 * One glyph of a font: the width of the glyph, the rows of the cell above
 * the bitmap, the rows of the bitmap, the place of the glyph in the atlas
 * and the flag that the file of 1994 had a bitmap for this glyph.
 *
 * The flag is not the width: a glyph of the width of 5 and no bitmap is
 * not drawn at all, and the layout of the text keeps its width.
 */
struct FontGlyph {
	/** The width of the glyph, in pixels. */
	uint8 width = 0;

	/** The rows of the cell of the glyph above the bitmap. */
	uint8 top = 0;

	/** The rows of the bitmap of the glyph. */
	uint8 height = 0;

	/** The column of the glyph in the atlas. */
	uint16 x = 0;

	/** The row of the glyph in the atlas. */
	uint16 y = 0;

	/** True when the file of 1994 had a bitmap for this glyph. */
	bool present = false;
};

/**
 * One font of the game: the size of the cell of a glyph, the metrics of
 * the glyphs and the path of the atlas of the glyphs.
 */
struct FontData {
	/** The name of the member of the game, in upper case. */
	std::string name;

	/** The width of the cell of a glyph. */
	uint16 cellWidth = 0;

	/** The height of the cell of a glyph. */
	uint16 cellHeight = 0;

	/** The path of the atlas of the glyphs, relative to the data of the
	 *  port. */
	std::string atlas;

	/** The metrics of the glyphs, by the code of the glyph. */
	std::vector<FontGlyph> glyphs;
};

/**
 * The data of the fonts of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when
 * the engine is set up, and the atlas of a font is read when the font is
 * loaded.
 */
class FontIndex {
public:
	/** The index of the run. */
	static FontIndex &instance();

	/**
	 * Read the data of the fonts.
	 *
	 * @param root   the root of the assets of the game
	 * @param error  the reason of the failure, when there is one
	 * @return true when the data was read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the fonts of the port. */
	bool loaded() const { return _loaded; }

	/**
	 * The font of a member of the game, null when the member is not a
	 * font of the port.
	 */
	const FontData *font(const std::string &name) const;

	/**
	 * The indices of the pixels of the atlas of a font.
	 *
	 * @param font   the font of the game
	 * @param out    the indices of the pixels, one byte per pixel
	 * @param width  the width of the atlas
	 * @param height the height of the atlas
	 * @param error  the reason of the failure, when there is one
	 * @return true when the atlas was read
	 */
	bool loadAtlas(const FontData &font, std::vector<uint8_t> &out,
	               uint16 &width, uint16 &height,
	               std::string *error = nullptr) const;

private:
	/** The root of the assets of the game. */
	std::string _root;

	/** The fonts of the port, by the name of the member. */
	std::map<std::string, FontData> _fonts;

	/** True when the fonts were read. */
	bool _loaded = false;
};

} // namespace lol

#endif // LOLCORE_FONTS_H
