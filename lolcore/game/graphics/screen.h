/*
 * graphics/screen.h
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
 * Original: ScummVM, engines/kyra/graphics/screen.h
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

#ifndef KYRA_SCREEN_H
#define KYRA_SCREEN_H

#include "platform/lol_util.h"
#include "platform/lol_container.h"
#include "platform/lol_types.h"
#include "platform/lol_stream.h"
#include "host/lol_host.h"
#include "data/lol_fonts.h"
#include "data/lol_pack.h"
#include "data/lol_png.h"



#include "game/lol_game.h"
#include "game/lol_compat.h"

#include <list>
#include <map>
#include <vector>

namespace Kyra {

typedef lol::Functor0<void> UpdateFunctor;

class KyraEngine_v1;
class Screen;

struct ScreenDim {
	uint16 sx;
	uint16 sy;
	uint16 w;
	uint16 h;
	uint16 col1;
	uint16 col2;
	uint16 line;
	uint16 column;
};

/**
 * A class that handles KYRA fonts.
 */
class Font {
public:
	/* Font types
	 * Currently, we actually only care about oneByte and twoByte, but
	 * naming it like this makes it easier to extend if the need arises.
	 */
	enum Type {
		kASCII = 0,
		kJIS_X0201,
		kSJIS,
		kBIG5,
		kJohab
	};

public:
	virtual ~Font() {}

	/**
	 * Tries to load a file from the given stream
	 */
	virtual bool load(lol::ReadStream &file) = 0;

	/**
	 * Whether the font draws on the overlay.
	 */
	virtual bool usesOverlay() const { return false; }

	/**
	* Whether the font is Ascii or Sjis.
	*/
	virtual Type getType() const = 0;

	/**
	 * The font height.
	 */
	virtual int getHeight() const = 0;

	/**
	 * The font width, this is the maximal character
	 * width.
	 */
	virtual int getWidth() const = 0;

	/**
	 * Gets the width of a specific character.
	 */
	virtual int getCharWidth(uint16 c) const = 0;

	/**
	 * Gets the height of a specific character. The only font that needs this
	 * is the SegaCD one. For all other fonts this is a fixed value.
	 */
	virtual int getCharHeight(uint16 c) const { return getHeight(); }

	/**
	 * Sets a text palette map. The map contains 16 entries.
	 */
	virtual void setColorMap(const uint8 *src) = 0;

	/**
	* Sets a text 16bit palette map. Only used in in EOB II FM-Towns. The map contains 2 entries.
	*/
	virtual void setHiColorMap(const uint32 *src) {}

	enum FontStyle {
		kStyleNone			=	0,
		kStyleLeftShadow	=	1	<<	0,
		kStyleBorder		=	1	<<	1,
		kStyleFat			=	1	<<	2,
		kStyleNarrow1		=	1	<<	3,
		kStyleNarrow2		=	1	<<	4,
		kStyleFullWidth		=	1	<<	5,
		kStyleForceOneByte	=	1	<<	6
	};

	/**
	* Sets a drawing style. Only rudimentary implementation based on what is needed.
	*/
	virtual void setStyles(int styles) {}

	/**
	 * Draws a specific character.
	 *
	 * TODO/FIXME: Replace this with a nicer API. Currently
	 * the user has to assure that the character fits.
	 * We use this API, since it's hard to assure dirty rect
	 * handling from outside Screen.
	 */
	virtual void drawChar(uint16 c, byte *dst, int pitch, int bpp) const = 0;

	virtual void drawChar(uint16 c, byte *dst, int pitch, int xOffs, int yOffs) const {}
};

/**
 * Implementation of the Font interface for DOS fonts.
 *
 * TODO: Clean up the implementation. For example we might be able
 * to not to keep the whole font in memory.
 */
class DOSFont : public Font {
public:
	DOSFont();
	~DOSFont() override { unload(); }

	bool load(lol::ReadStream &file) override;
	Type getType() const override { return kASCII; }
	int getHeight() const override { return _height; }
	int getWidth() const override { return _width; }
	int getCharWidth(uint16 c) const override;
	void setColorMap(const uint8 *src) override { _colorMap = src; }
	void drawChar(uint16 c, byte *dst, int pitch, int) const override;

private:
	void unload();

	const uint8 *_colorMap;

	uint8 *_data;

	int _width, _height;

	int _numGlyphs;

	uint8 *_widthTable;
	uint8 *_heightTable;
	uint16 *_bitmapOffsets;
};

/**
 * Implementation of the Font interface for the fonts of the port.
 *
 * The metrics of the font come out of the data of the port (the file
 * port/data/fonts.json) and the glyphs out of the atlas of the PNGs next
 * to it.  The draw is the draw of the font of 1994, pixel by pixel: the
 * rows above and below the bitmap are filled with the colour of the index
 * 0 of the colour map, and the rows of the bitmap are drawn with the
 * colour of the index of the pixel.
 */
class PackFont : public Font {
public:
	/**
	 * Load a font of the port.
	 *
	 * @param data        the metrics of the font
	 * @param atlas       the indices of the pixels of the atlas
	 * @param atlasWidth  the width of the atlas
	 * @param atlasHeight the height of the atlas
	 * @return true when the font was loaded
	 */
	bool loadPack(const lol::FontData &data, const std::vector<uint8_t> &atlas,
	              uint16 atlasWidth, uint16 atlasHeight);

	/**
	 * The font of the port is not read out of a stream: it comes out of
	 * the data of the port.  The method of the base class is not used.
	 */
	bool load(lol::ReadStream &file) override { return false; }

	Type getType() const override { return kASCII; }
	int getHeight() const override { return _height; }
	int getWidth() const override { return _width; }
	int getCharWidth(uint16 c) const override;
	void setColorMap(const uint8 *src) override { _colorMap = src; }
	void drawChar(uint16 c, byte *dst, int pitch, int) const override;

private:
	const uint8 *_colorMap = nullptr;

	int _width = 0;
	int _height = 0;

	/** The metrics of the glyphs. */
	std::vector<lol::FontGlyph> _glyphs;

	/** The indices of the pixels of the atlas, one byte per pixel. */
	std::vector<uint8_t> _atlas;

	/** The width of the atlas, in pixels. */
	int _atlasWidth = 0;
};

/**
 * Implementation of the Font interface for Kyra 1 style (non-native AmigaDOS) AMIGA fonts.
 */
class AMIGAFont : public Font {
public:
	AMIGAFont();
	~AMIGAFont() override { unload(); }

	bool load(lol::ReadStream &file) override;
	Type getType() const override { return kASCII; }
	int getHeight() const override { return _height; }
	int getWidth() const override { return _width; }
	int getCharWidth(uint16 c) const override;
	void setColorMap(const uint8 *src) override {}
	void drawChar(uint16 c, byte *dst, int pitch, int) const override;

private:
	void unload();

	int _width, _height;

	struct Character {
		uint8 yOffset, xOffset, width;

		struct Graphics {
			uint16 width, height;
			uint8 *bitmap;
		} graphics;
	};

	Character _chars[255];
};

/**
 * The font of the Chinese edition.
 *
 * The Chinese edition of the game has a font of its own: the glyphs
 * are in the order of the code page of the edition, and the two byte
 * glyphs are offset from the one byte ones.
 */
class ChineseFont : public Font {
public:
	ChineseFont(int pitch, int renderWidth, int renderHeight, int spacingWidth, int spacingHeight, int extraSpacingWidth, int extraSpacingHeight);
	~ChineseFont() override;

	virtual Type getType() const override { return kBIG5; }

	bool load(lol::ReadStream &data) override;

	void setStyles(int styles) override { _border = (styles & kStyleBorder); }
	int getHeight() const override { return _spacingHeight + (_border ? _borderExtraSpacingHeight : 0); }
	int getWidth() const override { return _spacingWidth + (_border ? _borderExtraSpacingWidth : 0); }
	int getCharWidth(uint16 c) const override { return hasGlyphForCharacter(c) ? getWidth() : -1; }
	int getCharHeight(uint16 c) const override { return hasGlyphForCharacter(c) ? _renderHeight + (_border ? _borderExtraSpacingHeight : 0) : 0; }
	void setColorMap(const uint8 *src) override;
	void drawChar(uint16 c, byte *dst, int pitch, int) const override;

protected:
	uint32 getGlyphDataSize() const { return _glyphDataSize; }
	uint16 _textColor[2];
	bool _pixelColorShading;
	const uint8 *_colorMap;
	bool _border;

private:
	virtual bool hasGlyphForCharacter(uint16 c) const = 0;
	virtual uint32 getFontOffset(uint16 c) const = 0;
	virtual void processColorMap() = 0;

	const int _spacingWidth, _spacingHeight;
	const int _borderExtraSpacingWidth, _borderExtraSpacingHeight;
	const int _renderWidth, _renderHeight;

	const uint8 *_glyphData;
	uint32 _glyphDataSize;
	const uint16 _pitch;
};

/**
 * The one byte font of the Chinese edition.
 */
class ChineseOneByteFontLoL final : public ChineseFont {
public:
	ChineseOneByteFontLoL(int pitch) : ChineseFont(pitch, 8, 14, 8, 16, 0, 0) { _pixelColorShading = false; }
	void setStyles(int styles) override {}

private:
	bool hasGlyphForCharacter(uint16 c) const override { return !(c & 0x80); }
	uint32 getFontOffset(uint16 c) const override { return (c & 0x7F) * 14; }
	void processColorMap() override {
		_textColor[0] = _colorMap[1];
		_textColor[1] = _colorMap[0];
	}
};

/**
 * The two byte font of the Chinese edition.
 */
class ChineseTwoByteFontLoL final : public ChineseFont {
public:
	ChineseTwoByteFontLoL(int pitch) : ChineseFont(pitch, 16, 14, 16, 16, 0, 0) { _pixelColorShading = false; }
	void setStyles(int styles) override {}

private:
	bool hasGlyphForCharacter(uint16 c) const override { return (c & 0x80) && getFontOffset(c) < getGlyphDataSize(); }
	uint32 getFontOffset(uint16 c) const override {
		c = ((c & 0x7F00) >> 2) | (c & 0x3F);
		return c * 28;
	}
	void processColorMap() override {
		_textColor[0] = _colorMap[1];
		_textColor[1] = _colorMap[0];
	}
};


/**
 * A class that manages KYRA palettes.
 *
 * This class stores the palette data as VGA RGB internally.
 */
class Palette {
public:
	Palette(const int numColors);
	~Palette();

	enum {
		kVGABytesPerColor = 3,
		kPC98BytesPerColor = 3,
		kAmigaBytesPerColor = 2
	};

	/**
	 * Load a VGA palette from the given stream.
	 */
	void loadVGAPalette(lol::ReadStream &stream, int startIndex, int colors);

	/**
	* Load a HiColor palette from the given stream.
	*/
	void loadHiColorPalette(lol::ReadStream &stream, int startIndex, int colors);

	/**
	 * Load a EGA palette from the given stream.
	 */
	void loadEGAPalette(lol::ReadStream &stream, int startIndex, int colors);

	/**
	 * Set default CGA palette. We only need the cyan/magenta/grey mode.
	 */
	enum CGAIntensity {
		kIntensityLow = 0,
		kIntensityHigh = 1
	};

	void setCGAPalette(int palIndex, CGAIntensity intensity);

	/**
	 * Load a AMIGA palette from the given stream.
	 */
	void loadAmigaPalette(lol::ReadStream &stream, int startIndex, int colors);

	/**
	 * Load a PC98 16 color palette from the given stream.
	 */
	void loadPC98Palette(lol::ReadStream &stream, int startIndex, int colors);

	/**
	 * Return the number of colors this palette manages.
	 */
	int getNumColors() const { return _numColors; }

	/**
	 * Set all palette colors to black.
	 */
	void clear();

	/**
	 * Fill the given indexes with the given component value.
	 *
	 * @param firstCol  the first color, which should be overwritten.
	 * @param numCols   number of colors, which schould be overwritten.
	 * @param value     color component value, which should be stored.
	 */
	void fill(int firstCol, int numCols, uint8 value);

	/**
	 * Copy data from another palette.
	 *
	 * @param source    palette to copy data from.
	 * @param firstCol  the first color of the source which should be copied.
	 * @param numCols   number of colors, which should be copied. -1 all remaining colors.
	 * @param dstStart  the first color, which should be ovewritten. If -1 firstCol will be used as start.
	 */
	void copy(const Palette &source, int firstCol = 0, int numCols = -1, int dstStart = -1);

	/**
	 * Copy data from a raw VGA palette.
	 *
	 * @param source    source buffer
	 * @param firstCol  the first color of the source which should be copied.
	 * @param numCols   number of colors, which should be copied.
	 * @param dstStart  the first color, which should be ovewritten. If -1 firstCol will be used as start.
	 */
	void copy(const uint8 *source, int firstCol, int numCols, int dstStart = -1);

	/**
	 * Fetch a RGB palette.
	 *
	 * @return a pointer to the RGB palette data, the client must delete[] it.
	 */
	uint8 *fetchRealPalette() const;

	//XXX
	uint8 &operator[](const int index) {
		assert(index >= 0 && index <= _numColors * 3);
		return _palData[index];
	}

	const uint8 &operator[](const int index) const {
		assert(index >= 0 && index <= _numColors * 3);
		return _palData[index];
	}

	/**
	 * Gets raw access to the palette.
	 *
	 * TODO: Get rid of this.
	 */
	uint8 *getData() { return _palData; }
	const uint8 *getData() const { return _palData; }

private:
	uint8 *_palData;
	const int _numColors;

	static const uint8 _egaColors[];
	static const int _egaNumColors;
	static const uint8 _cgaColors[4][12];
	static const int _cgaNumColors;
};

class Screen {
public:
	enum {
		SCREEN_W = 320,
		SCREEN_H = 200,
		SCREEN_H_SEGA_NTSC = 224,
		SCREEN_PAGE_SIZE = 320 * 200 + 1024,
		SCREEN_OVL_SJIS_SIZE = 640 * 400,
		SCREEN_PAGE_NUM = 16,
		SCREEN_OVLS_NUM = 6,

		SCREEN_IDLEREFRESH_RESTART_MSEC = 250,
		SCREEN_IDLEREFRESH_RATE_MSEC = 16
	};

	enum CopyRegionFlags {
		CR_NO_P_CHECK = 0x01
	};

	enum DrawShapeFlags {
		kDRAWSHP_XFLIP			= 0x01,
		kDRAWSHP_YFLIP			= 0x02,
		kDRAWSHP_SCALE			= 0x04,
		kDRAWSHP_WINREL			= 0x10,
		kDRAWSHP_CENTER			= 0x20,
		kDRAWSHP_TABLE			= 0x40,
		kDRAWSHP_FADE			= 0x100,
		kDRAWSHP_PREDATOR		= 0x200,
		kDRAWSHP_COMPACT		= 0x400,
		kDRAWSHP_PRIORITY		= 0x800,
		kDRAWSHP_TRANSPARENT	= 0x1000,
		kDRAWSHP_BCKGRNDFADE	= 0x2000,
		kDRAWSHP_MORPH			= 0x4000,
		kDRAWSHP_COLOR			= 0x8000
	};

	enum FontId {
		FID_6_FNT = 0,
		FID_8_FNT,
		FID_9_FNT,
		FID_CRED6_FNT,
		FID_CRED8_FNT,
		FID_BOOKFONT_FNT,
		FID_GOLDFONT_FNT,
		FID_INTRO_FNT,
		FID_SJIS_FNT,
		FID_SJIS_TEXTMODE_FNT,
		FID_SJIS_LARGE_FNT,
		FID_SJIS_SMALL_FNT,
		FID_CHINESE_FNT,
		FID_KOREAN_FNT,
		FID_NUM
	};

	Screen(KyraEngine_v1 *vm, lol::Host *system, const ScreenDim *dimTable, const int dimTableSize);
	virtual ~Screen();

	// init
	virtual bool init();
	virtual lol::Error setResolution();
	virtual void enableHiColorMode(bool enabled);

	/**
	 * Is the screen ready to be drawn on?
	 *
	 * The palettes and the pages of the screen are made when the screen
	 * is initialised.  A run that stopped before that (the tables of the
	 * engine are missing) has no palette and no page, and the code that
	 * touches the screen must not touch them.
	 */
	bool isReady() const {
		return !_palettes.empty() && _palettes[0] != nullptr &&
		       _pagePtrs[0] != nullptr;
	}

	/**
	 * The pack of the PNGs of the game in true colour.
	 *
	 * The pack holds one picture per frame of every member of the game: the
	 * picture is the plane of the indices of the pixels of the figure, and
	 * the colour of a pixel is the entry of the palette of the screen at the
	 * time of the draw.  The surface of the host is a 32 bit surface with the
	 * colours of the palette of the screen.
	 *
	 * @param manifestPath  the path of the manifest of the pack
	 * @param error         the reason of the failure, when there is one
	 * @return true when the manifest was read
	 */
	bool loadPack(const std::string &manifestPath, std::string *error = nullptr);

	/**
	 * The art of the maps of the levels: the pictures of the factor of 4 of
	 * the background of the locations.
	 *
	 * The background of a location (the wall, the floor and the ceiling of
	 * the room) is the window of the scene: it is made of the tiles of the
	 * map of the level of 1994, and the pack of the PNGs holds no picture of
	 * it.  The runtime draws it out of the page of the indices of 8 bits,
	 * and the frame of the host gets blocks of 4x4 pixels of one colour
	 * (the walls of the level were not upscaled, the report of the operator
	 * of the 14th of December).  The art of the maps holds the picture of
	 * the factor of 4 of every window that the game shows.
	 *
	 * @param manifestPath  the path of the manifest of the art of the maps
	 * @param error         the reason of the failure, when there is one
	 * @return true when the manifest was read
	 */
	bool loadMapArt(const std::string &manifestPath, std::string *error = nullptr);

	/**
	 * The frame of the wide field (wave W42.55).
	 *
	 * The field of the game of 1994 is 320x200 cells: the picture of it is
	 * 4:3, and the pixel of it is 1.2 times taller than wide.  The port shows
	 * the field of the game in the frame of 16:9: the field of the game with
	 * the stone band of 17 cells above and below it and the panel of the
	 * atlas of 96 cells on the right of it -- 320 + 96 = 416 and 200 + 17 +
	 * 17 = 234 cells, 416 / 234 = 16 / 9.  The field of the game is neither
	 * scaled nor stretched: it is the field of 4:3 inside the frame of 16:9.
	 */
	static const int kPanelWidth = 96;
	static const int kPadY = 17;
	static const int kFrameWidth = SCREEN_W + kPanelWidth;
	static const int kFrameHeight = SCREEN_H + 2 * kPadY;

	/**
	 * The width of the frame of the field in the cells of the game.
	 *
	 * The wide field is the frame of 416 cells: the field of the game (320
	 * cells) and the panel of the atlas on the right of it (96 cells).  The
	 * run asks for the field of 1994 with the setting "wide" off: the gates
	 * of the waves compare the pictures of the old geometry.
	 *
	 * @return the number of the cells of a row of the frame
	 */
	int fieldWidth() const { return _wideField ? kFrameWidth : SCREEN_W; }

	/**
	 * The height of the frame of the field in the cells of the game: the
	 * field of the game and the stone band of 17 cells above and below it.
	 */
	int frameHeight() const { return _wideField ? _screenHeight + 2 * kPadY : _screenHeight; }

	/**
	 * The row of the frame that holds the row 0 of the field of the game:
	 * the stone band above the field is 17 cells tall (the frame of the
	 * cinematic has the black padding of the same 17 cells).
	 */
	int frameTop() const { return _wideField ? kPadY : 0; }

	/**
	 * The column of the frame that holds the column 0 of the field of the
	 * game (the wave W42.75).
	 *
	 * The frame of the field puts the field of the game at the left edge and
	 * the panel of the atlas of 96 cells on the right of it.  The frame of
	 * the cinematic (the intro, the prologue, the main menu and the history)
	 * centres the field of the game in the frame of 416 cells: the black
	 * padding of 48 cells on both sides and of 17 cells above and below.
	 */
	int frameLeft() const {
		return _wideField ? (_frameCinematic ? (kFrameWidth - SCREEN_W) / 2 : 0) : 0;
	}

	/** True when the field is the wide field (the frame of 416x234 cells). */
	bool wideField() const { return _wideField; }

	/** True when the frame is the frame of the cinematic (the wave W42.75). */
	bool frameCinematic() const { return _frameCinematic; }

	/**
	 * The frame of the cinematic: the field of the game in the middle of the
	 * frame, the black padding around it (the wave W42.75).
	 *
	 * The intro, the prologue, the main menu and the history are shown in
	 * this frame; the field of the game (the panel of the atlas on the right)
	 * starts with a new game or a loaded save.  Without the wide field the
	 * frame is the field of 1994 and the switch does nothing.
	 *
	 * @param on  true: the frame of the cinematic, false: the frame of the
	 *            field with the panel on the right
	 */
	void setFrameCinematic(bool on);

	/** The height of the field of the game in the cells of the game. */
	int gameHeight() const { return _screenHeight; }

	/**
	 * True when the cell of the frame is not a cell of the field of the game:
	 * the panel of the atlas on the right of the field and the stone band
	 * above and below it (wave W42.55).  The mouse of the game and the clicks
	 * of the player stay in the field of the game.
	 */
	bool isOutOfGame(int x, int y) const {
		return _wideField && (x < 0 || x >= SCREEN_W || y < 0 || y >= _screenHeight);
	}

	/**
	 * The frame of the wide field: our own asset of the game (wave W42.55).
	 *
	 * While the party has no Magic Atlas the panel of the atlas holds no map:
	 * the frame draws the panel with the stone plaque of the map of
	 * PLAYFLD.CPS in its place.  The pack of the frame holds the two pictures
	 * of it: the scale of 1 (416x234 cells) and the scale of 4 (1664x936
	 * cells).
	 *
	 * @param manifestPath  the path of the manifest of the pack of the frame
	 * @param error         the reason of the failure, when there is one
	 * @return true when the frame was read
	 */
	bool loadWideFrame(const std::string &manifestPath, std::string *error = nullptr);

	/**
	 * Turn the wide field on or off.
	 *
	 * The surface of the host is as big as the frame.  The run switches the
	 * wide field off when the picture of the frame is not in the tree: the
	 * game then runs in the field of 1994.
	 */
	void setWideField(bool on);

	// --- the overlay of the frame (waves W42.56, W42.57) ---
	//
	// The overlay is our own live layer on the frame of the wide field: RGBA
	// at the scale of the content, kFrameWidth cells by _screenHeight cells,
	// the columns 0..319 over the field of the game and the columns 320..415
	// over the panel of the atlas.  The pixel with the alpha 0 leaves what is
	// under it (the field of the game, the picture of the frame), the pixel
	// with the alpha >= 128 covers it.  The engine builds the layer: the panel
	// of the atlas (the map and the legend of the map, wave W42.56) and the
	// panel of the backpack (the rows of the inventory and the button of the
	// panel, wave W42.57).
	//
	// The true colour path puts the layer on the composed frame with the lamp
	// and the fade applied to it numerically (composeOverlay()); the 8 bit
	// path merges the layer into the indices of the frame (updateFrameIndices())
	// and copies the opaque runs of the part over the field of the game on top
	// of the page of the game (blitFrameOverlayField()).

	/**
	 * The live picture of the overlay: RGBA at the scale of the content.
	 *
	 * @param rgba    the picture, four bytes per pixel, the alpha 0 leaves the
	 *                picture under it
	 * @param width   the width of the picture: kFrameWidth * the scale
	 * @param height  the height of the picture: _screenHeight * the scale
	 */
	void setFrameOverlay(const uint8 *rgba, int width, int height);

	/** The frame has no live picture: the frame of the wide field only. */
	void clearFrameOverlay();

	/** True when the overlay is there. */
	bool frameOverlayReady() const { return _frameOverlayReady; }

	/**
	 * The picture of a frame of the pack of the PNGs at the scale of the
	 * content: the marks of the legend of the map (AUTOBUT.SHP) and the button
	 * of the inventory (GAMESHP.SHP).  The true colour path reads the pack of
	 * the PNGs of the game; the path of 8 bit reads the pack of the panel,
	 * where the tool of the panel put the same pictures.
	 *
	 * @param member  the member of the game, e.g. "AUTOBUT.SHP"
	 * @param frame   the number of the frame of the member
	 * @param rgba    the picture: RGBA, four bytes per pixel, from the top left
	 * @param width   the width of the picture
	 * @param height  the height of the picture
	 * @return true when the picture was read
	 */
	bool packPicture(const char *member, int frame, std::vector<uint8> &rgba, int &width, int &height);

	/**
	 * The picture of a figure of the game at the scale of the content, out of
	 * the pack of the PNGs.  The origin of the figure (the member and the
	 * frame that noteShapeOrigin() wrote down when the figure was loaded)
	 * gives the picture of the factor of the scale: the tile of a slot of the
	 * backpack (GAMESHP.SHP) and the icon of an item (ITEMICN.SHP).  The true
	 * colour path reads the pack of the PNGs of the game; the 8 bit path
	 * reads the pack of the frame (game/graphics/wide), where the tool of
	 * the frame put the same pictures.
	 *
	 * @param shapeData  the figure (the pointer the engine holds)
	 * @param rgba       the picture: RGBA, four bytes per pixel, from the top left
	 * @param width      the width of the picture in the pixels of the scale
	 * @param height     the height of the picture in the pixels of the scale
	 * @return true when the picture was read
	 */
	bool packShapePicture(const uint8 *shapeData, std::vector<uint8> &rgba, int &width, int &height);

	/** The colour of an entry of the palette of the screen. */
	void paletteColour(int index, uint8 &r, uint8 &g, uint8 &b) const;

	/** True when the screen is the true colour path of the pack. */
	bool isTrueColour() const { return _trueColour; }

	/**
	 * One line of the text of the panel: the glyphs of the font of the port
	 * at the cell of the game, in one colour of the panel.  The text of the
	 * panel is the text of the game (the strings of getLangString()) and the
	 * font is the font of the game (the glyphs of the atlas of the port at
	 * the cell of the game, the way the text of the levels goes to the page
	 * of the indices at any scale of the content).
	 *
	 * @param text    the string
	 * @param fontId  the font of the game
	 * @param rgba    the picture of the panel: RGBA at the scale of the content
	 * @param picW    the width of the picture
	 * @param picH    the height of the picture
	 * @param scale   the scale of the content
	 * @param x, y    the top left corner of the first cell of the text, in the
	 *                pixels of the picture
	 * @param r, g, b the colour of the ink
	 * @return the width of the text in the pixels of the picture
	 */
	int drawPanelText(const char *text, FontId fontId, std::vector<uint8> &rgba,
	                  int picW, int picH, int scale, int x, int y,
	                  uint8 r, uint8 g, uint8 b);

	/**
	 * The number of the bytes of a row of the frame of the true colour path:
	 * the frame at the scale of the content, four bytes per pixel.
	 */
	int tcFramePitch() const { return fieldWidth() * _contentScale * 4; }

	/**
	 * Draw the art of the factor of 4 of the background of a location on a
	 * page of the true colour frame.
	 *
	 * @param pageNum  the page of the screen
	 * @param x, y     the place of the window of the scene on the page
	 * @param w, h     the size of the window of the scene
	 * @param key      the key of the window (the digest of its layout)
	 * @return true when the art was drawn
	 */
	bool drawMapArt(int pageNum, int x, int y, int w, int h, const std::string &key);

	/**
	 * Draw a part of the art of the maps on a page of the true colour frame.
	 *
	 * The part is given in the pixels of the picture of the factor of 4, and
	 * it is put on the cells of the page.  The transparent pixels of the
	 * picture are not written: the art that is under them stays (the ground
	 * of the location under the wall that has a hole in it).
	 *
	 * @param pageNum  the page of the screen
	 * @param cellX, cellY  the cell of the top left corner of the part
	 * @param key      the key of the primitive
	 * @param srcX, srcY, srcW, srcH  the part of the picture of the factor 4
	 * @param flipped  the part is drawn mirrored
	 * @param clipX, clipY, clipW, clipH  the rectangle of the screen the art
	 *        is drawn in.  The room is bigger than the window of the scene,
	 *        and the art that is outside the window is not on the screen:
	 *        it must not be in the frame of the true colour either (it was
	 *        drawn over the interface of the game).  A size of 0 means the
	 *        whole screen.
	 * @return true when the art was drawn
	 */
	bool drawMapArtPart(int pageNum, int cellX, int cellY, const std::string &key,
	                    int srcX, int srcY, int srcW, int srcH, bool flipped,
	                    int clipX = 0, int clipY = 0, int clipW = 0, int clipH = 0,
	                    bool clearFirst = false);

	/**
	 * Read the palettes the pack was baked with: a picture of the pack holds
	 * the colour of its pixels, and the runtime turns the colour back into
	 * the index of the palette of the screen with them.
	 */
	bool loadPackPalettes(const std::string &path, std::string *error = nullptr);

	/**
	 * Put one frame of the pack on the surface of the host.
	 *
	 * @param member  the name of the member of the game
	 * @param frame   the number of the frame inside the member
	 * @param x, y    the place of the frame on the surface
	 * @param error   the reason of the failure, when there is one
	 * @return true when the frame was put on the surface
	 */
	bool drawPackFrame(const std::string &member, uint32 frame,
	                   int x, int y, std::string *error = nullptr);

	/** The number of the members of the pack (0 when the pack is not read). */
	size_t packSize() const { return _pack.size(); }

	/**
	 * Draw a figure of the pack on a page of the true colour frame.
	 *
	 * The picture of the pack is the plane of the indices of the pixels of
	 * the figure, so the index of every pixel is put on the page of 8 bit
	 * indices, and the colour of the pixel is the entry of the palette of
	 * the screen at that index.
	 *
	 * @param pageNum  the page of the screen the figure is drawn on
	 * @param member   the name of the member of the game
	 * @param frame    the number of the frame inside the member
	 * @param x, y     the place of the figure on the page
	 * @param w, h     the size of the figure
	 * @return true when the figure was drawn out of the pack
	 */
	/**
	 * The transparent pixels of the picture of the pack are the pixels of
	 * the index 0 of the figure of 1994.  The draw of 1994 writes them or
	 * does not write them, and the draw of the pack must do the same:
	 *
	 *  - the run of the index 0 of a shape is a run of skipped pixels: the
	 *    draw of a shape writes no pixel of it, whatever the plot of the
	 *    shape is;
	 *  - the plot 0 and the plot 1 of a WSA write every pixel of the frame,
	 *    so the pixels of the index 0 are written as the index 0;
	 *  - the plot 4 and the plot 5 of a WSA write the pixels that are not
	 *    transparent.
	 *
	 * @param skipTransparent  true when the draw of 1994 does not write the
	 *                         transparent pixels of the picture
	 */
	bool drawPackFigure(int pageNum, const std::string &member, uint32 frame,
	                    int x, int y, int w, int h, bool opaque = false,
	                    bool skipTransparent = false,
	                    const char **why = nullptr,
                    int plotFunc = 0, const uint8 *unkPtr1 = nullptr,
                    const uint8 *unkPtr2 = nullptr, const char *srcMember = nullptr,
                    int srcX = 0, int srcY = 0);

	/**
	 * The geometry of the draw of 1994, for a figure of the pack that the
	 * draw of 1994 is not a plain one: the screen cuts the shape, the shape
	 * is turned over and it is scaled, and the colours of its pixels are
	 * the colours of the table of the overlay (the lamp of the level).
	 *
	 * The picture of the pack is the shape as it is in the file, so the
	 * runtime draws it the way the draw of 1994 draws it.
	 */
	struct PackGeometry {
		int destX = 0;         // the left of the figure on the page
		int destY = 0;         // the top of the figure on the page
		int destW = 0;         // the width of the figure
		int destH = 0;         // the height of the figure
		int srcW = 0;          // the width of the shape in the file
		int srcH = 0;          // the height of the shape in the file
		bool flipX = false;    // the shape is turned over
		bool flipY = false;    // the shape is turned over
		int scaleW = 0x100;    // the scale of the shape
		int scaleH = 0x100;    // the scale of the shape
		int marginX = 0;       // the columns of the source the screen cuts
		int stateX = 0;        // the counter of the scale of the columns
		int cutX = 0;          // the columns of the figure the screen cuts
		int cutY = 0;          // the rows of the figure the screen cuts
		int marginY = 0;       // the rows of the source the screen cuts
		int stateY = 0;        // the counter of the scale of the rows
		const uint8 *table = nullptr;    // the table of the overlay
		int level = 0;         // the number of times the table is applied
		const uint8 *bgTable = nullptr;  // the table of the fading of the background
		int plotType = 0;      // the plot of 1994 (the type of the plot)
		bool noScale = true;   // the draw of 1994 is not scaled: the draw of a
		                        // row consumes the row of the source
		bool opaque = false;   // the plot of 1994 writes every pixel of the shape
	};

	/**
	 * Draw a figure of the pack with the geometry of the draw of 1994.
	 *
	 * @param pageNum  the page of the screen the figure is drawn on
	 * @param member   the name of the member of the game
	 * @param frame    the number of the frame inside the member
	 * @param geo      the geometry of the draw of 1994
	 * @param clickValue  the number of the map of the click, or -1 for the
	 *        ordinary draw.  The map of the click is the page the game looks
	 *        at to find the item under the pointer, and the number of the
	 *        item lies under every pixel of the picture of the pack that is
	 *        not transparent.
	 * @return true when the figure was drawn out of the pack
	 */
	bool drawPackFigureGeometry(int pageNum, const std::string &member, uint32 frame,
	                            const PackGeometry &geo, const char **why = nullptr,
	                            int clickValue = -1);

	/**
	 * Build the container of the shapes of a member out of the data of the
	 * port, and put it into a page.
	 *
	 * The file of the original game is not read: the pack of the PNGs
	 * carries the pictures of the figures and the data of the port carries
	 * their geometry (the flags of the shape, its width and its height).
	 *
	 * @param filename  the name of the member of the game
	 * @param dstPage   the page the container is put into
	 * @return true when the container was built
	 */
	bool buildShapeTableFromIndex(const char *filename, int tempPage, int dstPage);

	/**
	 * Copy the true colour frame of a page into another one.
	 *
	 * The copy of a page of indices has its copy here: the figures of the
	 * pack that the page holds go with it.
	 *
	 * @param srcPage, dstPage  the pages of the copy
	 * @param x1, y1            the place of the copy in the source page
	 * @param x2, y2            the place of the copy in the destination page
	 * @param w, h              the size of the copy
	 * @param transparent       true when the transparent pixels of the
	 *                          source keep the pixels of the destination
	 */
	void copyTrueColour(int srcPage, int dstPage, int x1, int y1, int x2, int y2,
	                     int w, int h, bool transparent);

	/**
	 * Forget the figures of the pack that a page holds.
	 *
	 * The page is cleared, so the figures that were on it are gone with
	 * it.
	 *
	 * @param pageNum  the page of the screen
	 */
	void clearTrueColour(int pageNum);

	/**
	 * Forget the figures of the pack that a rectangle of a page holds.
	 *
	 * What is written into the page now covers the figures that were
	 * under it, so they are not the pixels of the screen any more.
	 *
	 * The art of the room (the ground of the location and the panels of
	 * the walls) is under the figures of the pack that stand on the
	 * wall, and the figure that is drawn over it keeps the art under its
	 * transparent pixels: the caller says that the art stays.
	 *
	 * @param pageNum  the page of the screen
	 * @param x, y     the place of the rectangle on the page
	 * @param w, h     the size of the rectangle
	 * @param keepArt  the art of the room under the rectangle stays
	 */
	void clearTrueColourRect(int pageNum, int x, int y, int w, int h, bool keepArt = false);

	/**
	 * The number of the cells of the true colour frame of a page.
	 *
	 * The frame of the true colour path is the frame of the page, and not
	 * only the screen that is on it: the scroll of the scene writes the
	 * figures of the pack into the memory of the scroll, which is beyond
	 * the visible screen of the page.
	 *
	 * @return the number of the cells of the page
	 */
	size_t trueColourCells() const;

	/**
	 * The number of the bytes of the block of a cell of the true colour
	 * frame.
	 *
	 * The block of a cell holds the pixels of the cell at the scale of the
	 * content: a cell of the game is a block of 4x4 pixels at the scale of
	 * 4, and a block of one pixel at the scale of 1.
	 *
	 * @return the number of the bytes of the block of a cell
	 */
	size_t tcCellBytes() const;

	/**
	 * Copy one pixel of the true colour frame of a page.
	 *
	 * The figures of the pack are the pixels of the screen: when the page
	 * moves its pixels, the figures move with them.  This is the copy of
	 * one pixel of the true colour frame of a page.
	 *
	 * @param srcPage  the page of the screen the pixel comes from
	 * @param srcFrom  the place of the pixel in the page
	 * @param dstPage  the page of the screen the pixel goes to
	 * @param dstTo    the place the pixel goes to
	 */
	void copyTrueColourPixel(int srcPage, int srcFrom, int dstPage, int dstTo);

	/**
	 * Copy a row of the true colour frame of a page.
	 *
	 * @param srcPage  the page of the screen the row comes from
	 * @param srcFrom  the place of the row in the page
	 * @param dstPage  the page of the screen the row goes to
	 * @param dstTo    the place the row goes to
	 * @param w        the number of pixels of the row
	 */
	void copyTrueColourRow(int srcPage, int srcFrom, int dstPage, int dstTo, int w);

	/**
	 * Copy a run of the cells of the true colour frame of a page.
	 *
	 * The copy of the pixels of 1994 is made word by word, and the true
	 * colour frame moves with the words that changed: this is the copy of
	 * the run of the cells of such a word.
	 *
	 * @param srcPage  the page of the screen the cells come from
	 * @param dstPage  the page of the screen the cells go to
	 * @param srcCell  the place of the first cell in the source page
	 * @param dstCell  the place the first cell goes to
	 * @param count    the number of the cells of the copy
	 */
	void copyTrueColourCells(int srcPage, int dstPage, int srcCell, int dstCell, int count);

	/**
	 * True when the cells of the true colour frame of two pages hold
	 * different things.
	 *
	 * The layer of the indices and the layer of the true colour are two
	 * layers, and the copy of the page moves them apart: the copy of the
	 * index layer moves the words that changed, and the true colour frame
	 * moves with them.  The cells whose index did not change keep the art
	 * that they had, and the art of the source page never reaches them.
	 * The background of a scene is drawn on its own page, and the art of
	 * it must reach the visible page even when the index of the cell did
	 * not change (the report of the operator of the 15th of December: the
	 * intro and the prologue were half of the scale of 4 and half of the
	 * scale of 1).
	 *
	 * @param srcPage  the page of the screen the cells come from
	 * @param dstPage  the page of the screen the cells go to
	 * @param cell     the place of the first cell in the pages
	 * @param count    the number of the cells of the comparison
	 * @return true when the cells hold different things
	 */
	bool trueColourCellsDiffer(int srcPage, int dstPage, int cell, int count);

	/**
	 * Write one pixel of the true colour frame of a page N times.
	 *
	 * The zoom of the scene stretches a pixel of the page into a run of
	 * pixels, and the figures of the pack are stretched with it.
	 *
	 * @param srcPage  the page of the screen the pixel comes from
	 * @param srcFrom  the place of the pixel in the page
	 * @param dstPage  the page of the screen the run of pixels goes to
	 * @param dstTo    the place of the run of pixels
	 * @param count    the number of pixels of the run
	 */
	void repeatTrueColourPixel(int srcPage, int srcFrom, int dstPage, int dstTo, int count);

	/**
	 * Scale the art of the true colour frame of a page.
	 *
	 * The zoom of the prologue scales the layer of the indices, and the art
	 * of the factor of 4 must be scaled with it: the portrait of the king
	 * and of the merchant is a picture of the pack, and the zoom of the
	 * cells of the game scales the portrait the way of 1994, with the
	 * pixels of the art (the report of the operator of the 15th of
	 * December: the intro and the prologue were half of the scale of 4 and
	 * half of the scale of 1).
	 *
	 * @param srcPage, dstPage  the pages of the copy
	 * @param x1, y1, w1, h1    the rectangle of the source
	 * @param x2, y2, w2, h2    the rectangle of the destination
	 */
	void zoomTrueColourRegion(int srcPage, int x1, int y1, int w1, int h1,
	                          int dstPage, int x2, int y2, int w2, int h2);

	/**
	 * Record that a figure was not drawn out of the pack of the PNGs.
	 *
	 * The census of the pack counts the figures that the pack serves and the
	 * reasons why it does not serve the others.
	 *
	 * @param why  the reason why the figure is not drawn out of the pack
	 */
	void censusPackRefusal(const char *why);

	/**
	 * The composition of the screen of the host in true colour.
	 *
	 * The pixels of the figures of the pack are the colours of the pack;
	 * the pixels of the rest of the screen (the background and the
	 * interface) are the entries of the palette of the screen.
	 *
	 * @param dst   the pixels of the surface of the host (RGBA)
	 * @param pitch the number of bytes of a row of the surface
	 */
	void composeTrueColour(uint8 *dst, int pitch);

	/**
	 * The dump of a region of the true colour path (the tool of the wave
	 * W9): the mask of the figures of the pack, the index of the colour of
	 * every pixel, the index of the page of 8 bit and the colour of the
	 * frame.  The region is the one of the environment LOL_DUMP_REGION.
	 */
	void dumpTrueColourRegion(const uint8 *composed);

	/**
	 * The dump of a region of the 8 bit path (the tool of the wave W9): the
	 * index of the page of every pixel of the region and the colour that
	 * the index has in the palette of the screen.
	 */
	void dumpPageRegion();

	/**
	 * The number of the figure of the pack that wrote a pixel (the tool of
	 * the wave W9): the name of the figure is the member and the frame.
	 */
	int tcWriterId(const std::string &member, uint32 frame);

	/**
	 * The picture of the pack, decoded and ready to be drawn.
	 *
	 * The picture is read from the disk of the pack and decoded, and it
	 * is kept in the cache of the pictures: the picture that the cache
	 * forgets is decoded again the next time it is drawn.  The pointer is
	 * good until the next call of this method.
	 *
	 * @param key    the key of the picture in the cache
	 * @param entry  the member of the pack that holds the picture
	 * @return the picture, or null when the picture could not be read
	 */
	const lol::PngImage *tcPicture(const std::string &key, const lol::PackEntry *entry);

	/**
	 * The picture of the factor 1 of a member of the pack.
	 *
	 * The colours of the picture of the factor 1 are the colours of the
	 * palette of the scene: the legacy layer of the screen (the page of the
	 * indices) holds the indices of this picture, and the true colour frame
	 * holds the picture of the factor 4.
	 */
	const lol::PngImage *tcBasePicture(const std::string &key, const lol::PackEntry *entry);

	/**
	 * Forget the oldest pictures of the cache, until the cache has room
	 * for the given number of bytes more.
	 *
	 * @param extra  the number of bytes that the cache must have room for
	 */
	void tcCacheTrim(size_t extra);

	/**
	 * Put the frame of the true colour path on the surface of the host and
	 * present it.
	 */
	void presentTrueColour();

	/**
	 * The frame of the wide field on the frame of the true colour path.
	 *
	 * The frame is the stone band above and below the field of the game and
	 * the panel of the atlas on the right of it.  At the scale of 4 it is the
	 * picture of the factor 4 of the pack of the frame (the colours of the
	 * upscale, the lamp and the fade are applied to them numerically, the way
	 * they are applied to the art of the pack); at the scale of 1 it is the
	 * indices of the frame in the palette of the screen (the same indices
	 * that the 8 bit path copies to the host), so that the two paths present
	 * the same picture.  The cells of the field of the game hold the picture
	 * of the game, and the frame is drawn around them.
	 *
	 * @param dst   the pixels of the surface of the host (RGBA)
	 * @param pitch the number of the bytes of a row of the surface
	 */
	void composeFrame(uint8 *dst, int pitch);

	/**
	 * The overlay of the frame on the composed frame of the true colour path
	 * (the panel of the atlas and the panel of the backpack): the pixels of
	 * the layer with the alpha >= 128 cover the frame, the lamp and the fade
	 * are applied to them numerically.
	 *
	 * @param dst   the pixels of the surface of the host (RGBA)
	 * @param pitch the number of the bytes of a row of the surface
	 */
	void composeOverlay(uint8 *dst, int pitch);

	/**
	 * The indices of the frame in the palette of the screen (the scale of 1).
	 *
	 * The frame is the picture of the stone of PLAYFLD.CPS, and the picture
	 * holds the colours of it: the entry of the palette of the screen is the
	 * entry of the colour, or the entry nearest to it.
	 */
	void updateFrameIndices();

	/** The frame of the wide field on the surface of the host of the 8 bit path. */
	void blitFrameIndices();

	/**
	 * The overlay of the frame over the field of the game in the 8 bit path:
	 * the cells of the overlay that fall on the field of the game (the button
	 * of the panel of the backpack and the rows of the inventory of it) are
	 * copied out of the indices of the frame after the page of the game, so
	 * that the field the engine draws does not cover them.
	 */
	void blitFrameOverlayField();

	/**
	 * The figure of the pack of the scene.
	 *
	 * The pack holds one picture per frame of a member: the picture is the
	 * plane of the indices of the figure, and the colour of a pixel is the
	 * entry of the palette of the screen at that index.
	 *
	 * @param member  the name of the member of the game
	 * @param frame   the number of the frame inside the member
	 * @return the member of the pack, or null when the figure is not there
	 */
	const lol::PackEntry *findPackFigure(const std::string &member, uint32 frame) const;

	/**
	 * True when the pack holds the copy of the member that the engine reads.
	 *
	 * The pack holds one copy of every member of the game: the copy of the
	 * container that the engine opens first.  The engine opens the
	 * containers of the language while the prologue runs and closes them
	 * before the game starts, so for the members that the game reads from
	 * another container the copy of the pack is the copy of the prologue.
	 *
	 * @param member  the name of the member of the game
	 * @return true when the pack holds the copy of the container that is open
	 */
	bool packServesMember(const std::string &member) const;

	/** True when the pack holds the composite of a scene: the picture of the
	 *  background of the scene with the animation of it over it.  The
	 *  composite is a member of the pack that no container of the game
	 *  holds. */
	bool packServesComposite(const std::string &member) const;

	/**
	 * The name of the container the engine reads the member from.
	 *
	 * The pack holds a copy of a member for every container the engine
	 * may read it from, and the copy of the container that is open is the
	 * copy the engine reads.
	 *
	 * @param member  the name of the member of the game
	 * @return the name of the container, empty when the member is in no
	 *         container that is open
	 */
	std::string packContainer(const std::string &member) const;

	/**
	 * True when the data of the port knows the member.
	 *
	 * The data of the port is the pack of the PNGs and the index of the
	 * graphics: the registry of the original delivery is not consulted, so
	 * the port runs without the files of 1994.
	 *
	 * @param filename    the name of the member of the game
	 * @param withFrames  true when the member must have frames
	 * @return true when the port knows the member
	 */
	bool portHasMember(const char *filename, bool withFrames) const;

	/**
	 * The palette of the scene: the palette of the screen, without the ramp
	 * of a fade over it.
	 *
	 * The palette of the scene is the palette the figures of the pack are
	 * baked with: the key of it in the pack is the key of the figures of the
	 * scene.  A fade does not change it (the fade of the true colour path is
	 * a mix of the pixels, not a ramp of the palette), and the palette of the
	 * scene follows the palette of the screen when the fade is over.
	 */
	void updateScenePalette();

	/**
	 * The frame of the pack that the run shows.
	 *
	 * The pack holds one picture per member and frame, so the key of the
	 * palette is not needed to find the picture: the key "auto" means the
	 * frame waits for the palette of the screen, and any other key draws
	 * the frame at once.
	 */
	void setPackFrameRequest(const std::string &member, uint32 frame, const std::string &paletteKey,
	                         int x, int y);

	/** True when the screen draws the figures out of the pack of the PNGs. */
	bool trueColour() const { return _trueColour; }

	/**
	 * The scale of the content of the screen.
	 *
	 * The scale is the number of the pixels of the frame of the host that
	 * one cell of the game takes: the cell is the pixel of the game of
	 * 1994, and the game of 1994 is 320x200.  A scale of 4 means that the
	 * frame of the host is 1280x800 and that every cell of the game is a
	 * block of 4x4 pixels: the logic of the game, its scripts and its
	 * coordinates stay 320x200, and the pictures of the pack of the factor
	 * 4 are drawn into the blocks of the cells.
	 *
	 * The scale is a setting of the run: it is read before the pack is
	 * read and it is not changed while the game runs.
	 */
	int contentScale() const { return _contentScale; }

	/** The overlay of the engine over the art of the screen.
	 *
	 * The ruling of the operator of the 15th of December: at the factor
	 * of 4 the whole graphical interface of the game is the art of the
	 * pack, and the interface of 1994 does not paint the flat colour of
	 * the palette over it.  The overlays of the engine (the menus of the
	 * load, the save and the options, the box of the dialogue) have no
	 * picture in the pack: they cover the art of the screen with the
	 * colour of the palette and keep the art under them.
	 */
	void setLegacyOverlay(bool legacy) { _legacyOverlay = legacy; }
	/** The art of the interface stays under the repaint of 1994. */
	bool keepsGuiArt() const { return _contentScale > 1; }

	/** Cover the cells with the colour of the palette of 1994.
	 *
	 * The overlay of the engine covers the cells of the true colour
	 * frame: the cell is the colour of the page of 1994, and the art of
	 * the cell stays under it for the restore of the screen.
	 */
	void coverTrueColourRect(int pageNum, int x, int y, int w, int h);

	/**
	 * Name the table of the overlay of the palette of the interface.
	 *
	 * The table of the overlay of the palette of the interface (the
	 * _paletteOverlay1 and the _paletteOverlay2 of the engine) is a table
	 * of the entries of the palette: the shape of 1994 is drawn with the
	 * entry of the table (the button that is pressed is drawn darker,
	 * the face under the spell is drawn in the colour of the spell).  The
	 * art of the factor 4 is not the entries of the palette: its colours
	 * are the colours of the upscale.  generateOverlay() made the table as
	 * the blend of the colour of the entry with the colour of the operation
	 * (the colour 1 for the button, the colour 144 for the face), and the
	 * art of the factor 4 takes the same blend, numerically.  The tables of
	 * the scene (the lamp of the level) are not named here: they are drawn
	 * the way they are drawn.
	 *
	 * @param table    the table of the overlay (256 entries)
	 * @param pal      the palette the table was made with
	 * @param opColor  the colour of the operation of the table
	 * @param weight   the weight of the table as it was passed to generateOverlay()
	 */
	void noteOverlayBlend(const uint8 *table, const Palette &pal, int opColor, int weight);

	/**
	 * Set the scale of the content of the screen.
	 *
	 * The scale can be 1 (the game of 1994) or 4 (the pictures of the pack
	 * of the factor 4).  The scale is a setting of the run: it is set
	 * before the pack is read and the game does not change it while it
	 * runs.
	 *
	 * @param scale  the scale of the content: 1 or 4
	 * @return true when the scale was set
	 */
	bool setContentScale(int scale);

	/** The factor of the lamp: the palette of the lamp is the palette of the
	 * scene scaled by it, and the art of the factor 4 (the colours of the
	 * upscale) is scaled by the same factor, so the art and the layer of the
	 * indices are of the same brightness.
	 *
	 * @param factor  the factor of the scale of the lamp, in the 256ths
	 */
	void setLampFactor(int factor);

	/** The share of the ice blue of the freeze of the swamp (0..256).
	 *
	 * The freeze of the Gorkha Swamp of 1994 swaps the palette of the scene
	 * for the ice palette: the whole screen turns blue.  The art of the pack
	 * takes its colours from the pictures of the pack and not from the
	 * entries of the palette, so the ice blue is applied to the frame
	 * numerically: the colour is moved to (0, v, 2v), v the average of the
	 * three channels (the ice palette of 1994 is built that way).
	 *
	 * @param strength  the share of the tint, in the 256ths of the colour
	 */
	void setFreezeTint(int strength);

	/** True when the art of the factor 4 is on the screen.
	 *
	 * The art of the factor 4 is the block of the true colour of a figure
	 * of the pack that carries its own colour (the mask of the cell is 2).
	 * The acceptance of the lamp needs it: the lamp of the level is lit
	 * when the art is on the screen.
	 */
	bool tcArtOnScreen() const;

	// refresh
	int updateScreen();
	void updateBackendScreen(bool force);

	uint32 _idleUpdateTimer;

	// debug functions
	bool queryScreenDebug() const { return _debugEnabled; }
	bool enableScreenDebug(bool enable);

	// page cur. functions
	int setCurPage(int pageNum);
	void clearCurPage();

	void copyWsaRect(int x, int y, int w, int h, int dimState, int plotFunc, const uint8 *src,
	                 int unk1, const uint8 *unkPtr1, const uint8 *unkPtr2);

	// page 0 functions
	void copyToPage0(int y, int h, uint8 page, uint8 *seqBuf);
	void shakeScreen(int times);

	// page functions
	void copyRegion(int x1, int y1, int x2, int y2, int w, int h, int srcPage, int dstPage, int flags=0);
	void copyPage(uint8 srcPage, uint8 dstPage);

	void copyRegionToBuffer(int pageNum, int x, int y, int w, int h, uint8 *dest);
	void copyBlockToPage(int pageNum, int x, int y, int w, int h, const uint8 *src);

	void shuffleScreen(int sx, int sy, int w, int h, int srcPage, int dstPage, int ticks, bool transparent);
	void fillRect(int x1, int y1, int x2, int y2, uint8 color, int pageNum = -1, bool xored = false);
	// The fill of the content of the interface (the paper of the scroll of the
	// spells, the bars of the life and of the magic of the characters):
	// the flat colour of 1994 covers the art of the pack under the rectangle.
	void fillSolidRect(int x1, int y1, int x2, int y2, uint8 color, int pageNum = -1);

	void clearPage(int pageNum);

	int getPagePixel(int pageNum, int x, int y) {
		assert(_getPagePixelProc);
		return (this->*_getPagePixelProc)(pageNum, x, y);
	}
	void setPagePixel(int pageNum, int x, int y, uint8 color) {
		assert(_setPagePixelProc);
		(this->*_setPagePixelProc)(pageNum, x, y, color);
	}

	const uint8 *getCPagePtr(int pageNum) const;
	uint8 *getPageRect(int pageNum, int x, int y, int w, int h);

	// palette handling
	void fadeFromBlack(int delay=0x54, const UpdateFunctor *upFunc = 0);
	void fadeToBlack(int delay=0x54, const UpdateFunctor *upFunc = 0);

	virtual void fadePalette(const Palette &pal, int delay, const UpdateFunctor *upFunc = 0);
	virtual void getFadeParams(const Palette &pal, int delay, int &delayInc, int &diff);
	virtual int fadePalStep(const Palette &pal, int diff);

	void setPaletteIndex(uint8 index, uint8 red, uint8 green, uint8 blue);
	virtual void setScreenPalette(const Palette &pal);

	// SegaCD version
	// This is a somewhat hacky but probably least invasive way to
	// move the whole ingame screen output down a couple of lines.
	void transposeScreenOutputY(int yAdd);

	// AMIGA version only
	bool isInterfacePaletteEnabled() const { return _dualPaletteModeSplitY; }
	void enableDualPaletteMode(int splitY);
	void disableDualPaletteMode();

	virtual void getRealPalette(int num, uint8 *dst);
	Palette &getPalette(int num);
	void copyPalette(const int dst, const int src);

	// gui specific (processing on _curPage)
	void drawLine(bool vertical, int x, int y, int length, int color);
	void drawClippedLine(int x1, int y1, int x2, int y2, int color);
	virtual void drawShadedBox(int x1, int y1, int x2, int y2, int color1, int color2);
	void drawBox(int x1, int y1, int x2, int y2, int color);

	// font/text handling
	virtual bool loadFont(FontId fontId, const char *filename);
	FontId setFont(FontId fontId);

	int getFontHeight() const;
	int getFontWidth() const;

	int getCharWidth(uint16 c) const;
	int getCharHeight(uint16 c) const;
	int getTextWidth(const char *str, bool nextWordOnly = false);
	int getNumberOfCharacters(const char *str);

	void printText(const char *str, int x, int y, uint8 color1, uint8 color2, int pitch = -1);

	/**
	 * The text of the cinematics is a picture of the factor of 4: the glyph of
	 * the font is drawn into the layer of the art of the true colour path, and
	 * the block of the cell is the pixel of the glyph of the factor of 4.  The
	 * text of the levels keeps its place in the layer of the indices (the
	 * ruling of the operator of the 15th of December: the code of the text of
	 * the levels is not touched).
	 *
	 * @param on  true when the text that follows is a picture
	 */
	void setTextAsArt(bool on) { _textAsArt = on; }

	/**
	 * The page of the cinematics: the art of the text of the cinematics goes
	 * into the frame of the page of the cinematics too, and the copy of the
	 * page (checkedPageUpdate) carries it to the visible page with the frames
	 * of the movies, the way it carries the picture of the background.
	 *
	 * @param page  the page of the cinematics, -1 when there is none
	 */
	void setCinematicPage(int page) { _cinematicPage = page; }

	virtual void setTextColorMap(const uint8 *cmap) = 0;
	void setTextColor(const uint8 *cmap, int a, int b);
	void setTextColorHiCol(const uint32 *cmap);
	int setFontStyles(FontId fontId, int styles);

	const ScreenDim *getScreenDim(int dim) const;
	void modifyScreenDim(int dim, int x, int y, int w, int h);
	int screenDimTableCount() const { return _dimTableCount; }

	void setScreenDim(int dim);
	int curDimIndex() const { return _curDimIndex; }

	void setTextMarginRight(int x) { _textMarginRight = x; }
	uint16 _textMarginRight;
	bool _overdrawMargin;

	const ScreenDim *_curDim;

	lol::String _lineBreakChars;

	// shape handling
	uint8 *encodeShape(int x, int y, int w, int h, int flags);

	int setNewShapeHeight(uint8 *shape, int height);
	int resetShapeHeight(uint8 *shape);

	virtual void drawShape(uint8 pageNum, const uint8 *shapeData, int x, int y, int sd, int flags, ...);

	// --- the census of the draws (the wave W9) ---
	//
	// Every figure that reaches the screen is written down with the member
	// of the pack it comes from and with the palette that is in effect at
	// that moment.  The key of the palette is the index of the publication
	// of the palette to the host: the host dumps every publication of the
	// palette, so the dump NNN is the palette of the screen after the
	// publication NNN, and that is the palette the figure is drawn with.
	struct DrawOrigin {
		lol::String member;
		int frame;
	};

	// the member of the shape container that was loaded into a page
	// (the number of the page is written down with it: the census of the
	// draws has to know that the page carries the member)
	void notePageMember(int pageNum, const uint8 *pageData, const char *member);
	// the member and the frame of one shape that is drawn
	void noteShapeOrigin(const uint8 *shapeData, const char *member, int frame);
	// the animation that is drawn at the moment.  The flag tells that the
	// frame of the animation comes out of the pack of the PNGs: there is no
	// frame of 1994 to hold, and the page of the indices is not written.
	void setWsaDraw(const char *member, int frame, bool packOnly = false, bool offscreen = false,
	                const char *composite = nullptr, int srcX = 0, int srcY = 0,
	                bool sceneComposite = false);
	// the draw of the shape of the moment, with the palette of the moment
	void traceShapeDraw(const uint8 *shapeData);
	// the draw of the animation of the moment, with the palette of the moment
	/**
	 * Lay the delta of a frame of a movie that is drawn into the page of
	 * the indices over the page, the way of 1994.
	 *
	 * The pack holds the delta of every frame of such a movie: the colour
	 * of a pixel of the picture of the pack is the colour of the value of
	 * the delta, and the index of the value is found with the palette the
	 * picture was baked with.  The values of the delta are XORed over the
	 * page (the runtime of 1994, WSAMovie_v1::processFrame), and the
	 * picture of the page is under the frame.
	 *
	 * @param pageNum  the page of the screen the delta is laid over
	 * @param member   the name of the member of the game
	 * @param frame    the number of the frame inside the member
	 * @param write    true when the values of the delta are written over
	 *                 the page instead of being XORed over it (the base
	 *                 picture of a member is written, the deltas of the
	 *                 frames after it are XORed)
	 * @return true when the delta was laid over the page
	 */
	bool applyPackDelta(int pageNum, const std::string &member, uint32 frame,
														int x, int y, int w, int h, bool write);

	/**
	 * Write the part of the whole frame of the screen that the rectangle
	 * of the movie covers into the page of the indices.
	 *
	 * The pack holds the whole frame of the screen for a movie that is
	 * drawn over the background of the full screen (the CPS of the same
	 * name): the colour of a pixel of the picture of the pack is the
	 * colour of the entry of the palette of the background, and the index
	 * of the colour is found with the palette the picture was baked with.
	 *
	 * @param pageNum  the page of the screen the frame is written into
	 * @param member   the name of the member of the game
	 * @param frame    the number of the frame inside the member
	 * @return true when the frame was written into the page
	 */
	bool applyPackComposite(int pageNum, const std::string &member, uint32 frame,
														int x, int y, int w, int h, bool write);

	void traceWsaDraw();
	// the palette goes to the host: this is the publication N
	void publishPalette(const uint8 *colors, int start, int count);
	int palettePubIndex() const { return _palettePubIndex; }

	// mouse handling
	void hideMouse();
	void showMouse();
	bool isMouseVisible() const;
	virtual void setMouseCursor(int x, int y, const byte *shape);

	// rect handling
	virtual int getRectSize(int w, int h) = 0;

	void rectClip(int &x, int &y, int w, int h);

	// misc
	/**
	 * Put the bitmap of a member of the game into a page.
	 *
	 * @param filename  the name of the member
	 * @param tempPage  the page the bitmap is drawn into before it is copied
	 * @param dstPage   the page of the screen the bitmap is drawn into
	 * @param pal       the palette of the bitmap
	 * @param skip      true when the four bytes of the head are to be skipped
	 * @return true when the member was there
	 */
	virtual bool loadBitmap(const char *filename, int tempPage, int dstPage, Palette *pal, bool skip=false);

	/**
	 * Put the data of a bitmap that is already decoded into a page.
	 *
	 * The data of the port holds the members of the game already decoded
	 * (the wave W16: the properties of the blocks of the levels), and the
	 * runtime puts them into the page the way the file of 1994 did.
	 */
	void loadBitmapFromData(const uint8 *data, uint32 size, int dstPage, const char *member);

	/**
	 * The bitmap of the pack of the PNGs.
	 *
	 * A bitmap of the game (a CPS) is a picture of the screen.  The picture
	 * of the pack is the plane of the indices of the bitmap, and the palette
	 * of the bitmap is the data of the port: the file of the original game
	 * is not read at all.
	 *
	 * @param filename  the name of the member of the game
	 * @param tempPage  the page the bitmap is drawn into before it is copied
	 * @param dstPage   the page of the screen the bitmap is drawn into
	 * @param pal       the palette of the bitmap, null when the caller wants
	 *                  no palette
	 * @return true when the bitmap was drawn out of the pack
	 */
	bool loadBitmapFromPack(const char *filename, int tempPage, int dstPage, Palette *pal);

	virtual bool loadPalette(const char *filename, Palette &pal);
	bool loadPaletteTable(const char *filename, int firstPalette);
	virtual void loadPalette(const byte *data, Palette &pal, int bytes);

	void setAnimBlockPtr(int size);

	void setShapePages(int page1, int page2, int minY = -1, int maxY = 201);

	virtual byte getShapeFlag1(int x, int y);
	virtual byte getShapeFlag2(int x, int y);

	virtual int getDrawLayer(int x, int y);
	virtual int getDrawLayer2(int x, int y, int height);

	void blockInRegion(int x, int y, int width, int height);
	void blockOutRegion(int x, int y, int width, int height);

	int _charSpacing;
	int _lineSpacing;
	int _curPage;
	uint8 *_shapePages[2];
	int _maskMinY, _maskMaxY;
	FontId _currentFont;

	// decoding functions
	static void decodeFrame1(const uint8 *src, uint8 *dst, uint32 size);
	static uint16 decodeEGAGetCode(const uint8 *&pos, uint8 &nib);

	static void decodeFrame3(const uint8 *src, uint8 *dst, uint32 size, bool isAmiga);
	static uint decodeFrame4(const uint8 *src, uint8 *dst, uint32 dstSize);
	static void decodeFrameDelta(uint8 *dst, const uint8 *src, bool noXor = false);
	static void decodeFrameDeltaPage(uint8 *dst, const uint8 *src, const int pitch, bool noXor);

	static void convertAmigaGfx(uint8 *data, int w, int h, int depth = 5, bool wsa = false, int bytesPerPlane = -1);
	static void convertAmigaMsc(uint8 *data);

	// This seems to be a variant of shuffleScreen (which is used in LoK). At the time of coding (and long after that) the
	// fact that this is a double implementation went unnoticed. My - admittedly limited - efforts to get rid of one of these
	// implementations were unsatisfactory, though. Each method seems to be optimized to produce accurate results for its
	// specifc purpose (LoK for shuffleScreen, EoB/LoL for crossFadeRegion). Merging these methods has no priority, since we
	// can well afford the 20 lines of extra code.
	void crossFadeRegion(int x1, int y1, int x2, int y2, int w, int h, int srcPage, int dstPage);

	const void *getHiColorPalette() const { return _hiColorNativePalettes; }
	void set16bitShadingLevel(int lvl) { _hiColorShadingLevel = lvl; }

protected:
	void resetPagePtrsAndBuffers(int pageSize);
	uint8 *getPagePtr(int pageNum);

	virtual void updateDirtyRects();
	void updateDirtyRectsAmiga();
	void updateDirtyRectsOvl();

	template<typename srcPixelType, typename dstPixelType> void scale2x(uint8 *dst, int dstPitch, const uint8 *src, int srcPitch, int w, int h);
	template<typename pixelType> void mergeOverlayImpl(int x, int y, int w, int h);
	virtual void mergeOverlay(int x, int y, int w, int h) {
		assert(_mergeOverlayProc);
		(this->*_mergeOverlayProc)(x, y, w, h);
	}

	// overlay specific
	byte *getOverlayPtr(int pageNum);
	void clearOverlayPage(int pageNum);
	void clearOverlayRect(int pageNum, int x, int y, int w, int h);
	void copyOverlayRegion(int x, int y, int x2, int y2, int w, int h, int srcPage, int dstPage);

	// font/text specific
	uint16 fetchChar(const char *&s) const;
	void drawChar(uint16 c, int x, int y, int pitch = -1);

	/**
	 * The glyph of the text of the cinematics as a picture of the factor of 4:
	 * the block of the cell is the pixel of the glyph, and the colour of the
	 * cell is the entry of the palette of the scene (the mask 1 of the frame of
	 * the true colour path).
	 */
	void drawCharArt(uint16 c, int x, int y, int charWidth, int charHeight);

	int16 encodeShapeAndCalculateSize(uint8 *from, uint8 *to, int size);

	template<bool noXor> static void wrapped_decodeFrameDelta(uint8 *dst, const uint8 *src);
	template<bool noXor> static void wrapped_decodeFrameDeltaPage(uint8 *dst, const uint8 *src, const int pitch);

	typedef void (Screen::*MergeOverlayFunc)(int, int, int, int);
	MergeOverlayFunc _mergeOverlayProc;
	static const MergeOverlayFunc _mergeOverlayProcs[];
	typedef void (Screen::*Scale2xFunc)(uint8*, int, const uint8*, int, int, int);
	Scale2xFunc _scale2xProc;
	static const Scale2xFunc _scale2xProcs[];

	template<typename T> int getPagePixelImpl(int pageNum, int x, int y);
	template<typename T> void setPagePixelImpl(int pageNum, int x, int y, uint8 color);

	typedef int (Screen::*GetPagePixelProc)(int, int, int);
	GetPagePixelProc _getPagePixelProc;
	static const GetPagePixelProc _getPagePixelProcs[];
	typedef void (Screen::*SetPagePixelProc)(int, int, int, uint8);
	SetPagePixelProc _setPagePixelProc;
	static const SetPagePixelProc _setPagePixelProcs[];

	uint8 *_pagePtrs[16];
	const uint8 *_pagePtrsBuff;
	uint8 *_sjisOverlayPtrs[SCREEN_OVLS_NUM];
	uint8 _pageMapping[SCREEN_PAGE_NUM];

	// --- the census of the draws (the wave W9) ---
	//
	// The member of every shape that is drawn and the palette of the moment
	// are written to the log of the port; the tool counts the lines.
	void traceDraw(const char *member, int frame);
	lol::String pageMember(const uint8 *pageData) const;

	std::map<const uint8 *, DrawOrigin> _shapeOrigins;
	std::map<const uint8 *, lol::String> _pageMembers;
	// the owner of a page by its number (the census of the draws)
	std::map<int, lol::String> _pageOwner;
	int _palettePubIndex;
	int _palettePubCounter;
	lol::String _wsaMember;
	int _wsaFrame;
	// the frame of the animation comes out of the pack of the PNGs
	bool _wsaPackOnly;
	bool _wsaOffscreen;
	// the composite of the scene: the background of the scene with the
	// animation of it over it, and the place of the animation in it
	lol::String _wsaComposite;
	int _wsaSrcX = 0;
	int _wsaSrcY = 0;
	// the animation of the moment is the composite of the scene: the pack
	// holds the whole frame of the screen for it (the flag WF_COMPOSITE of
	// the movie: the movie is drawn over the background of the full
	// screen).
	bool _wsaSceneComposite = false;

	bool _useOverlays;
	int _fontStyles;

	Font *_fonts[FID_NUM];

	/** True for the font that comes out of the data of the port (the wave
	 *  W12), false for the font of 1994 (the FNT of the original game). */
	bool _fontIsPack[FID_NUM];

	/** The census of the fonts: the glyphs that were drawn out of the
	 *  atlas of the port and the glyphs that were drawn out of the font
	 *  of 1994. */
	uint32 _fontGlyphsPack = 0;
	uint32 _fontGlyphsOld = 0;
	uint8 _textColorsMap[16];

	/** The text that follows is a picture of the factor of 4 (the text of the
	 *  cinematics).  The text of the levels is not a picture: it stays in the
	 *  layer of the indices. */
	bool _textAsArt = false;

	/** The page of the cinematics (the page the pictures of the movies are
	 *  drawn into): -1 when the run draws no cinematics. */
	int _cinematicPage = -1;
	uint32 _textColorsMapHiCol[2];

	uint8 *_textRenderBuffer;
	int _textRenderBufferSize;

	uint8 _sjisInvisibleColor;

	// colors/palette specific
	bool _use16ColorMode;
	bool _4bitPixelPacking;
	bool _useHiResEGADithering;
	lol::PixelFormat _outputPixelFormat;
	bool _isAmiga;
	bool _useAmigaExtraColors;
	bool _isSegaCD;
	lol::RenderMode _renderMode;
	int _internalBytesPerPixel;
	int _screenPageSize;
	const int _screenHeight;
	int _yTransOffs;

	Palette *_screenPalette;

	// The census of the text (the wave W33): the colour of the text is an
	// index of the palette of the screen, and the two paths of the port
	// read the colour of that index from two palettes: the path of 1994
	// from the palette of 6 bits that the host is given, and the true
	// colour path from the palette of 8 bits that the frame of the pack
	// is composed with.
	static bool censusText();
	lol::Array<Palette *> _palettes;
	Palette *_internFadePalette;

	// the pack of the PNGs in true colour
	lol::Pack _pack;
	// the art of the maps: the pictures of the factor of 4 of the
	// background of the locations
	lol::Pack _mapArt;
	bool _trueColour;
	// The scale of the content: the number of the pixels of the frame of the
	// host that one cell of the game takes.  It is 1 (the game of 1994) or
	// 4 (the pictures of the pack of the factor 4).  The scale is a setting
	// of the run: it is set before the pack is read and the game does not
	// change it while it runs.
	int _contentScale;
	// The overlay of the engine is drawn over the screen: it has no picture
	// of the pack, and it covers the art of the screen.
	bool _legacyOverlay;
	int _hostWidth;
	int _hostHeight;
	uint8 _screenPalette8[256 * 3];
	bool _screenPaletteKnown;
	bool _packFramePending;
	std::string _packFrameMember;
	uint32 _packFrameNo;
	std::string _packFrameKey;
	int _packFrameX;
	int _packFrameY;

	// The true colour frame of the pack: one picture per page of the
	// screen, and the mask of the pixels that a figure of the pack covers.
	// The pictures are decoded once and kept, so that the animation that
	// is drawn again and again does not decode its picture again.
	std::vector<uint8> _tcPixels[SCREEN_PAGE_NUM];
	std::vector<uint8> _tcMask[SCREEN_PAGE_NUM];
	// The art of the room (the ground of the location and the panels of the
	// walls): the picture of the factor 4 of the primitives of the map.  It
	// is the base of the transparent pixels of the figures of the pack that
	// stand on the wall.
	std::vector<uint8> _tcArt[SCREEN_PAGE_NUM];
	std::vector<uint8> _tcArtPixels[SCREEN_PAGE_NUM];
	std::vector<int> _tcWriter[SCREEN_PAGE_NUM];
	std::vector<std::string> _tcWriterNames;
	// The writer of the text of the cinematics (the card C016): every cell
	// that the glyph of drawCharArt writes carries this id in the layer of
	// the writers, and the copy of the cells of the true colour frame
	// (copyTrueColourCells) leaves the stamped cells alone -- the text of a
	// cinematic is an overlay over the scene, and the copy of the page of
	// the cinematics carries the scene around it.  -1 until the first glyph
	// of the text of a cinematic is drawn: a run without the text of the
	// cinematics never stamps a cell, and the copy stays the same.
	int _textWriterId = -1;
	std::vector<uint8> _tcSurface;

	// The wide field (wave W42.55): the field of the game in the frame of
	// 416x234 cells -- the stone band above and below the field and the
	// panel of the atlas on the right of it.  The frame is our own asset of
	// the game: the pack of the frame holds the picture of it at the scale
	// of 1 and at the scale of 4, and the frame of the 8 bit path holds the
	// indices of it in the palette of the screen.
	bool _wideField;
	// The frame of the cinematic (the wave W42.75): the field of the game in
	// the middle of the frame of 416x234 cells, the black padding around it
	// (the columns 0..47 and 368..415, the rows 0..16 and 217..233).  The
	// frame of the field (false) puts the field of the game at the left edge
	// and the panel of the atlas on the right of it.
	bool _frameCinematic;
	lol::Pack _wideFrame;
	lol::PngImage _frameImage;
	std::vector<uint8> _frameIndex;
	bool _frameIndexReady;
	bool _frameDirty;

	// The overlay of the frame (waves W42.56, W42.57): the live picture of
	// the frame at the scale of the content (RGBA, kFrameWidth cells by
	// _screenHeight cells, the pixel with the alpha 0 leaves the frame).
	std::vector<uint8> _frameOverlay;
	int _frameOverlayWidth;
	int _frameOverlayHeight;
	bool _frameOverlayReady;
	// The opaque runs of the overlay that falls on the field of the game
	// (the columns 0..319 of the overlay), in the cells of the field: the
	// 8 bit path copies only them over the page of the game, so that the
	// pixels the overlay does not cover keep the field of the game.
	struct FrameOverlayRun {
		int x;
		int y;
		int w;
		int h;
	};
	std::vector<FrameOverlayRun> _frameOverlayFieldRuns;

	// The cache of the pictures of the pack (the wave W42.40): the
	// pictures of the factor 4 are read from the disk of the pack and
	// decoded on the demand, and the whole set of them does not fit into
	// the memory of a play.  The cache keeps the pictures that the game
	// draws again and again, and it forgets the oldest ones when it grows
	// over its limit: the picture that is forgotten is decoded again the
	// next time it is drawn.
	struct TcPicture {
		lol::PngImage image;
		std::list<std::string>::iterator order;
	};
	std::map<std::string, TcPicture> _tcPictures;
	std::list<std::string> _tcPictureOrder;
	size_t _tcPictureBytes;
	size_t _tcCacheLimit;
	lol::PngImage _tcScratch;
	lol::PngImage _tcScratchBase;
	uint32 _tcPicturesDecoded;

	// The number of the figures that were drawn out of the pack.
	// The census counts the draws that the pack did not serve.
	uint32 _tcFiguresDrawn;
	uint32 _tcFiguresDrawnLast;

	// The number of the pixels of the figures of the pack whose colour is
	// not one of the base palette of the scene: a figure with a palette of
	// its own (a WSA member).  Such a pixel cannot take the colour of the
	// ramped palette, so it falls back to the numeric ramp.
	uint32 _tcFiguresNoEntry;

	// The census of the pack (the wave W9-CONNECT): the number of the draws
	// of the game, by the reason why the figure of the pack was not drawn
	// for them.  The figure of the pack is drawn only when the draw of 1994
	// is a plain one; the census says what the port does and what it does
	// not do yet.
	std::map<std::string, uint32> _packCensus;

	// The index of the entry of the palette for every pixel of the frame of
	// the pack: the pack carries the colour of the pixel, and the index of
	// the entry of that colour is what the palette of the screen is made of.
	std::vector<uint8> _tcIndex[SCREEN_PAGE_NUM];

	// The map from the colour of the base palette of the scene to the index
	// of its entry: the figures of the pack carry the colour of the entry
	// of the palette of the scene, and the index of the entry is found by
	// the colour.
	void buildSceneIndex(const uint8 *palette8);
	int tcRgbIndexOf(const std::string &member, uint32 rgb) const;
	std::map<uint32, int> _tcSceneIndex;

	// A figure of the pack that was drawn: the index of the colour of a
	// figure is found in the palette of the scene, so the figures are drawn
	// again when the palette of the scene changes.
	struct TcFigure {
		int pageNum;
		std::string member;
		uint32 frame;
		int x, y, w, h;
		bool opaque;
	};
	std::vector<TcFigure> _tcFigures;

	// The ramp of the fade of the frame: the step of the fade (in the 6
	// bit form of the palette) and the number of the steps that are
	// done.  The ramp is an additive one: every channel of the frame
	// moves towards the target by the step of the fade, and it stops
	// there.  It is the ramp of the figures that carry a palette of
	// their own: the figures of the palette of the scene follow the
	// palette of the screen, which is the ramped one already.
	int _tcFadeDiff;
	int _tcFadeSteps;

	// The factors of the fade and of the lamp over the art of the factor 4:
	// the colours of the picture of the factor 4 are the colours of the
	// upscale, and they are not the entries of the palette of the screen,
	// so the fade and the lamp are applied to them numerically.  The factors
	// are in the 256ths of the colour.
	int _tcArtSrcMul[3];
	int _tcArtTgtMul[3];

	// The factor of the lamp: 256 means that the lamp does not touch the art.
	int _tcLampFactor;

	// The tint of the freeze of the swamp (the wave W42.77): the share,
	// in the 256ths, of the ice blue that the frame is moved to.  The
	// palette of 1994 turns the whole screen to the ice palette; the art
	// of the factor 4 does not go through the palette of the screen, so
	// the blue is applied to the frame numerically.
	int _tcFreezeTint;

	// The lamp of the acceptance was lit already (LOL_LAMP_FACTOR).
	bool _tcLampAcceptanceDone;

	// The sequence of the fade of the moment: the acceptance of the art of
	// the factor 4 under the fade reads it.
	uint32 _tcFadeSeq;

	// The number of the figures that the path of the geometry of the figures
	// of the pack has drawn (the wave W42.43).
	int _tcGeometryDrawn;

	void resetArtFadeFactors();

	/**
	 * The acceptance of the art of the factor 4 under the fade: the
	 * brightness of the pixels of the art of the factor 4 that the frame
	 * carries is measured and written, so the acceptance can tell that the
	 * art goes to the black with the fade to the black and that it comes
	 * back from it with the fade from the black.
	 *
	 * The measure is written when the environment asks for it
	 * (LOL_ART_FADE).
	 *
	 * @param seq      the sequence of the fade
	 * @param step     the step of the fade
	 * @param num      the number of the steps of the fade
	 * @param mixNum   the share of the fade that is done (the numerator)
	 * @param mixDen   the share of the fade that is done (the denominator)
	 * @param surface  the frame of the host that the fade composed
	 * @param pitch    the number of the bytes of a row of the frame
	 */
	void artFadeAcceptance(uint32 seq, int step, int num, int mixNum, int mixDen,
	                        const uint8 *surface, int pitch);

	// The flag of a fade: a palette that the game publishes and not a
	// step of a fade is the palette of the scene.
	bool _inFade;
	// The palette of the scene in 8 bits: the frame is composed with it
	// and with the ramp of the fade over it.
	uint8 _scenePalette8[256 * 3];

	// The ramp of the fade of the frame: the palette of the screen fades
	// by an additive ramp (one constant per step, aa1a80b8), so the colours
	// of the frame move towards the target by the same constant.
	int _tcFadeOffset;
	int _tcFadeDir;

	// The fade of the frame of the true colour path: the palette of the
	// screen is NOT ramped, the frame is mixed between the two ends of
	// the fade, per pixel.  The two ends are the palette of the screen
	// at the start of the fade and the palette the fade goes to, both
	// in the 8 bit form the frame is composed with.
	uint8 _tcFadeSrcPal8[256 * 3];
	uint8 _tcFadeTgtPal8[256 * 3];
	// The number of the steps of the fade and the step that is done:
	// the share of the fade that is done is the step over the number.
	int _tcFadeNum;
	int _tcFadeStep;

	// The frame of the dump of the steps of the fade (the acceptance of
	// the fade reads the dumps).
	std::vector<uint8> _tcFadeFrame;

	void dumpFadeFrame(uint32 seq, int step);

	uint32 shadeRGBColor(uint32 col);

	void *_hiColorNativePalettes;
	void *_hiColorConversionPalette;
	uint8 _hiColorShadingLevel;

	uint8 *_animBlockPtr;
	int _animBlockSize;

	// dimension handling
	const ScreenDim *const _dimTable;
	ScreenDim **_customDimTable;
	const int _dimTableCount;
	int _curDimIndex;

	// mouse handling
	int _mouseLockCount;
	const uint8 _cursorColorKey;

	virtual void postProcessCursor(uint8 *data, int w, int h, int pitch) {}

	enum {
		kMaxDirtyRects = 50
	};

	bool _forceFullUpdate;
	bool _paletteChanged;
	lol::List<lol::Rect> _dirtyRects;

	void addDirtyRect(int x, int y, int w, int h);

	lol::Host *_host;
	KyraEngine_v1 *_vm;

	// shape
	typedef void (Screen::*DsPlotFunc)(uint8*, uint8);
	typedef int (Screen::*DsMarginSkipFunc)(uint8*&, const uint8*&, int&);
	typedef void (Screen::*DsLineFunc)(uint8*&, const uint8*&, const DsPlotFunc, int&, int16);

	int drawShapeMarginNoScaleUpwind(uint8 *&dst, const uint8 *&src, int &cnt);
	int drawShapeMarginNoScaleDownwind(uint8 *&dst, const uint8 *&src, int &cnt);
	int drawShapeMarginScaleUpwind(uint8 *&dst, const uint8 *&src, int &cnt);
	int drawShapeMarginScaleDownwind(uint8 *&dst, const uint8 *&src, int &cnt);
	int drawShapeSkipScaleUpwind(uint8 *&dst, const uint8 *&src, int &cnt);
	int drawShapeSkipScaleDownwind(uint8 *&dst, const uint8 *&src, int &cnt);
	void drawShapeProcessLineNoScaleUpwind(uint8 *&dst, const uint8 *&src, const DsPlotFunc plot, int &cnt, int16);
	void drawShapeProcessLineNoScaleDownwind(uint8 *&dst, const uint8 *&src, const DsPlotFunc plot, int &cnt, int16);
	void drawShapeProcessLineScaleUpwind(uint8 *&dst, const uint8 *&src, const DsPlotFunc plot, int &cnt, int16 scaleState);
	void drawShapeProcessLineScaleDownwind(uint8 *&dst, const uint8 *&src, const DsPlotFunc plot, int &cnt, int16 scaleState);

	void drawShapePlotType0(uint8 *dst, uint8 cmd);
	void drawShapePlotType1(uint8 *dst, uint8 cmd);
	void drawShapePlotType3_7(uint8 *dst, uint8 cmd);
	void drawShapePlotType4(uint8 *dst, uint8 cmd);
	void drawShapePlotType5(uint8 *dst, uint8 cmd);
	void drawShapePlotType6(uint8 *dst, uint8 cmd);
	void drawShapePlotType8(uint8 *dst, uint8 cmd);
	void drawShapePlotType9(uint8 *dst, uint8 cmd);
	void drawShapePlotType11_15(uint8 *dst, uint8 cmd);
	void drawShapePlotType12(uint8 *dst, uint8 cmd);
	void drawShapePlotType13(uint8 *dst, uint8 cmd);
	void drawShapePlotType14(uint8 *dst, uint8 cmd);
	void drawShapePlotType16(uint8 *dst, uint8 cmd);
	void drawShapePlotType20(uint8 *dst, uint8 cmd);
	void drawShapePlotType21(uint8 *dst, uint8 cmd);
	void drawShapePlotType33(uint8 *dst, uint8 cmd);
	void drawShapePlotType37(uint8 *dst, uint8 cmd);
	void drawShapePlotType48(uint8 *dst, uint8 cmd);
	void drawShapePlotType52(uint8 *dst, uint8 cmd);

	const uint8 *_dsShapeFadingTable;
	int _dsShapeFadingLevel;

	// The overlay of the palette of the interface at the factor of 4: the
	// table that generateOverlay() made for the interface is a blend of the
	// colour of the entry with the colour of the operation, and the art of
	// the factor 4 takes the same blend, numerically (the pressed button of
	// the interface was not drawn darker at the factor of 4, the report of
	// the operator of the 16th of December).
	struct OverlayBlend {
		const uint8 *table;
		int t;
		int op[3];
	};
	std::vector<OverlayBlend> _overlayBlends;
	int _dsOverlayBlendT;
	int _dsOverlayBlendOp[3];
	const uint8 *_dsColorTable;
	const uint8 *_dsTransparencyTable1;
	const uint8 *_dsTransparencyTable2;
	const uint8 *_dsBackgroundFadingTable;
	int _dsDrawLayer;
	uint8 *_dsDstPage;
	int _dsTmpWidth;
	int _dsOffscreenLeft;
	int _dsOffscreenRight;
	int _dsScaleW;
	int _dsScaleH;
	int _dsOffscreenScaleVal1;
	int _dsOffscreenScaleVal2;
	int _drawShapeVar1;
	int _drawShapeVar3;
	int _drawShapeVar4;
	int _drawShapeVar5;

	// AMIGA version
	int _dualPaletteModeSplitY;

	// debug
	bool _debugEnabled;
};

} // End of namespace Kyra

#endif
