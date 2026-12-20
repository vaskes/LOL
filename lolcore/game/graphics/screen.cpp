/*
 * graphics/screen.cpp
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
 * Original: ScummVM, engines/kyra/graphics/screen.cpp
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

#include <algorithm>

#include "game/graphics/screen.h"
#include "game/graphics/sha256.h"
#include "game/engine/kyra_v1.h"
#include "game/resource/resource.h"

#include "data/lol_graphics_index.h"
#include "data/lol_settings.h"
#include "platform/lol_endian.h"
#include "platform/lol_stream.h"
#include "host/lol_host.h"
#include "host/lol_host.h"

#include "platform/lol_util.h"

#include "host/lol_host.h"


#define KYRA_SCREEN_IDLE_REFRESH

namespace Kyra {

Screen::Screen(KyraEngine_v1 *vm, lol::Host *system, const ScreenDim *dimTable, const int dimTableSize)
	: _host(system), _vm(vm), _sjisInvisibleColor(0), _dimTable(dimTable), _dimTableCount(dimTableSize),
	_cursorColorKey((vm->game() == lol::kGameKyra1 || vm->game() == lol::kGameEob1 || vm->game() == lol::kGameEob2) ? 0xFF : 0),
	_screenHeight(vm->gameFlags().platform == lol::kPlatformSegaCD ? SCREEN_H_SEGA_NTSC : SCREEN_H) {
	_debugEnabled = false;
	_forceFullUpdate = false;
	_maskMinY = _maskMaxY = -1;

	_mouseLockCount = 0;

	_drawShapeVar1 = 0;
	_drawShapeVar3 = 1;
	_drawShapeVar4 = 0;
	_drawShapeVar5 = 0;

	_dsShapeFadingTable = _dsColorTable = _dsTransparencyTable1 = _dsTransparencyTable2 = _dsBackgroundFadingTable = nullptr;
	_dsDstPage = nullptr;
	_dsOverlayBlendT = 0;
	_dsOverlayBlendOp[0] = _dsOverlayBlendOp[1] = _dsOverlayBlendOp[2] = 0;
	_dsShapeFadingLevel = _dsDrawLayer = _dsTmpWidth = _dsOffscreenLeft = _dsOffscreenRight = _dsScaleW = _dsScaleH = _dsOffscreenScaleVal1 = _dsOffscreenScaleVal2 = 0;

	memset(_shapePages, 0, sizeof(_shapePages));
	memset(_fonts, 0, sizeof(_fonts));
	memset(_fontIsPack, 0, sizeof(_fontIsPack));

	_pagePtrsBuff = nullptr;
	memset(_pagePtrs, 0, sizeof(_pagePtrs));
	memset(_pageMapping, 0, sizeof(_pageMapping));
	memset(_sjisOverlayPtrs, 0, sizeof(_sjisOverlayPtrs));

	_mergeOverlayProc = nullptr;
	_scale2xProc = nullptr;
	_getPagePixelProc = nullptr;
	_setPagePixelProc = nullptr;

	_renderMode = lol::kRenderDefault;

	_screenPalette = _internFadePalette = nullptr;
	_animBlockPtr = _textRenderBuffer = nullptr;
	_textRenderBufferSize = 0;

	_outputPixelFormat = lol::PixelFormat::createFormatCLUT8();
	_screenPageSize = SCREEN_PAGE_SIZE;
	_hiColorNativePalettes = nullptr;
	_hiColorConversionPalette = nullptr;
	_hiColorShadingLevel = 0;
	_internalBytesPerPixel = 1;
	_4bitPixelPacking = _useAmigaExtraColors = _isAmiga = _isSegaCD = _use16ColorMode = false;

	// the pack of the PNGs in true colour: it is not read until the run
	// asks for it, and the surface of the host is 8 bit until then
	_trueColour = false;
	// The scale of the content: the number of the pixels of the frame of
	// the host that one cell of the game takes.  It is a setting of the run.
	_contentScale = 1;
	_legacyOverlay = false;
	_hostWidth = SCREEN_W;
	_hostHeight = SCREEN_H;
	// The wide field (wave W42.55): the run turns it on in setResolution()
	// with the setting "wide" of the port.
	_wideField = false;
	// The frame of the cinematic (wave W42.75): the field of the game in the
	// middle of the frame, the black padding around it.  The run turns the
	// frame of the field on with a new game or a loaded save.
	_frameCinematic = false;
	_frameIndexReady = false;
	_frameDirty = true;
	// The overlay of the frame (waves W42.56, W42.57): the layer of the
	// frame is not there until the engine gives the picture of it.
	_frameOverlayWidth = 0;
	_frameOverlayHeight = 0;
	_frameOverlayReady = false;
	_packFramePending = false;
	_packFrameNo = 0;
	_packFrameX = 0;
	_packFrameY = 0;
	_screenPaletteKnown = false;
	_tcFadeOffset = 0;
	_tcFadeDir = 0;
	_tcFiguresDrawn = 0;
	_tcFiguresDrawnLast = 0;
	_tcFiguresNoEntry = 0;
	_inFade = false;
	memset(_scenePalette8, 0, sizeof(_scenePalette8));
	_tcFadeDiff = 0;
	_tcFadeSteps = 0;
	_tcFadeNum = 0;
	_tcFadeStep = 0;
	_tcLampFactor = 256;
	_tcFreezeTint = 0;
	_tcLampAcceptanceDone = false;
	_tcFadeSeq = 0;
	_tcGeometryDrawn = 0;
	resetArtFadeFactors();
	memset(_tcFadeSrcPal8, 0, sizeof(_tcFadeSrcPal8));
	memset(_tcFadeTgtPal8, 0, sizeof(_tcFadeTgtPal8));
	_tcFadeFrame.clear();
	for (int i = 0; i < SCREEN_PAGE_NUM; i++) {
		_tcPixels[i].clear();
		_tcMask[i].clear();
	}
	_tcSurface.clear();
	_tcPictures.clear();
	_tcPictureOrder.clear();
	_tcPictureBytes = 0;
	_tcPicturesDecoded = 0;
	// The limit of the cache of the pictures of the pack: the pictures
	// of the factor 4 are decoded on the demand, and the cache keeps
	// this many bytes of them.  The environment LOL_TC_CACHE_MB sets
	// the limit in the megabytes.
	_tcCacheLimit = 256 * 1024 * 1024;
	const char *cacheLimit = getenv("LOL_TC_CACHE_MB");
	if (cacheLimit && *cacheLimit) {
		const long mb = strtol(cacheLimit, nullptr, 10);
		if (mb >= 0)
			_tcCacheLimit = (size_t)mb * 1024 * 1024;
	}
	memset(_screenPalette8, 0, sizeof(_screenPalette8));
	_useOverlays = _useHiResEGADithering = false;

	_currentFont = FID_8_FNT;
	_fontStyles = 0;
	_paletteChanged = true;
	_textMarginRight = SCREEN_W;
	_overdrawMargin = false;
	_customDimTable = nullptr;
	_curDim = nullptr;
	_curDimIndex = 0;
	_animBlockSize = 0;

	_lineBreakChars = (_vm->gameFlags().platform == lol::kPlatformMacintosh) ? "\n\r" : "\r";
	_yTransOffs = 0;
	_dualPaletteModeSplitY = 0;

	_idleUpdateTimer = 0;

	// the census of the draws (the wave W9)
	_palettePubIndex = -1;
	_palettePubCounter = 0;
	_wsaFrame = -1;
	_wsaPackOnly = false;
}

Screen::~Screen() {
	for (int i = 0; i < SCREEN_OVLS_NUM; ++i)
		delete[] _sjisOverlayPtrs[i];

	delete[] _pagePtrsBuff;

	for (int f = 0; f < ARRAYSIZE(_fonts); ++f)
		delete _fonts[f];

	delete _screenPalette;
	delete _internFadePalette;
	delete[] _animBlockPtr;
	delete[] reinterpret_cast<uint8*>(_hiColorNativePalettes);
	delete[] reinterpret_cast<uint8*>(_hiColorConversionPalette);

	for (uint i = 0; i < _palettes.size(); ++i)
		delete _palettes[i];

	if (_customDimTable) {
		for (int i = 0; i < _dimTableCount; ++i)
			delete _customDimTable[i];
		delete[] _customDimTable;
	}

	// The census of the pack (the wave W9-CONNECT): the number of the draws
	// of the game, by the reason why the figure of the pack was not drawn
	// for them.
	for (std::map<std::string, uint32>::const_iterator i = _packCensus.begin();
	     i != _packCensus.end(); ++i)
		fprintf(stderr, "PACKCENSUS: %-46s %u\n", i->first.c_str(), (unsigned)i->second);

	// The number of the figures that the path of the geometry of the figures
	// of the pack has drawn (the wave W42.43).
	fprintf(stderr, "PACKGEOM: the figures drawn by the path of the geometry: %u\n",
	        (unsigned)_tcGeometryDrawn);

	// The census of the fonts (the wave W12): the glyphs of the run came
	// out of the atlas of the port or out of the font of 1994.
	fprintf(stderr, "FONTCENSUS: the glyphs out of the atlas of the port: %u, the glyphs out of the font of 1994: %u\n",
	        (unsigned)_fontGlyphsPack, (unsigned)_fontGlyphsOld);
}

template void Screen::mergeOverlayImpl<uint8>(int x, int y, int w, int h);
template void Screen::mergeOverlayImpl<uint16>(int x, int y, int w, int h);
template void Screen::mergeOverlayImpl<uint32>(int x, int y, int w, int h);
template void Screen::setPagePixelImpl<uint8>(int pageNum, int x, int y, uint8 color);
template void Screen::setPagePixelImpl<uint16>(int pageNum, int x, int y, uint8 color);
template void Screen::setPagePixelImpl<uint32>(int pageNum, int x, int y, uint8 color);
template int Screen::getPagePixelImpl<uint8>(int pageNum, int x, int y);
template int Screen::getPagePixelImpl<uint16>(int pageNum, int x, int y);
template int Screen::getPagePixelImpl<uint32>(int pageNum, int x, int y);
template void Screen::scale2x<uint8, uint8>(uint8 *dst, int dstPitch, const uint8 *src, int srcPitch, int w, int h);
template void Screen::scale2x<uint16, uint16>(uint8 *dst, int dstPitch, const uint8 *src, int srcPitch, int w, int h);
template void Screen::scale2x<uint32, uint32>(uint8 *dst, int dstPitch, const uint8 *src, int srcPitch, int w, int h);
template void Screen::scale2x<uint8, uint16>(uint8 *dst, int dstPitch, const uint8 *src, int srcPitch, int w, int h);
template void Screen::scale2x<uint8, uint32>(uint8 *dst, int dstPitch, const uint8 *src, int srcPitch, int w, int h);

const Screen::MergeOverlayFunc Screen::_mergeOverlayProcs[] = {
	&Screen::mergeOverlayImpl<uint8>,
	&Screen::mergeOverlayImpl<uint16>,
	&Screen::mergeOverlayImpl<uint32>};

const Screen::Scale2xFunc Screen::_scale2xProcs[] = {
	&Screen::scale2x<uint8, uint8>,
	&Screen::scale2x<uint8, uint16>,
	&Screen::scale2x<uint8, uint32>,
	&Screen::scale2x<uint16, uint16>,
	nullptr,
	nullptr,
	&Screen::scale2x<uint32, uint32>,
};

const Screen::GetPagePixelProc Screen::_getPagePixelProcs[] = {
	&Screen::getPagePixelImpl<uint8>,
	&Screen::getPagePixelImpl<uint16>,
	&Screen::getPagePixelImpl<uint32>
};

const Screen::SetPagePixelProc Screen::_setPagePixelProcs[] = {
	&Screen::setPagePixelImpl<uint8>,
	&Screen::setPagePixelImpl<uint16>,
	&Screen::setPagePixelImpl<uint32>
};

bool Screen::init() {
	_debugEnabled = false;
	_useOverlays = false;
	_use16ColorMode = _vm->gameFlags().use16ColorMode;
	_4bitPixelPacking = (_use16ColorMode && _vm->game() == lol::kGameLol);
	_isAmiga = (_vm->gameFlags().platform == lol::kPlatformAmiga);
	_isSegaCD = (_vm->gameFlags().platform == lol::kPlatformSegaCD);
	// Amiga copper palette magic requires the use of more than 32 colors for some purposes.
	_useAmigaExtraColors = (_isAmiga && _vm->game() == lol::kGameEob2);

	// We only check the "render_mode" setting for both Eye of the Beholder
	// games here, since all the other games do not support the render_mode
	// setting or handle it differently, like Kyra 1 PC-98. This avoids
	// graphics glitches and crashes in other games, when the user sets his
	// global render_mode setting to EGA for example.
	// TODO/FIXME: It would be nice not to hardcode this. But there is no
	// trivial/non annoying way to do mode checks in an easy fashion right
	// now.
	// In a more general sense, we might want to think about a way to only
	// pass valid config values, as in values which the engine can work with,
	// to the engines. We already limit the selection via our GUIO flags in
	// the game specific settings, but this is not enough due to global
	// settings allowing everything.
	if (_vm->gameFlags().platform == lol::kPlatformDos && (_vm->game() == lol::kGameEob1 || _vm->game() == lol::kGameEob2)) {
		if (lol::Settings::hasKey("render_mode"))
			_renderMode = lol::parseRenderMode(lol::Settings::get("render_mode"));
		if ((_vm->game() == lol::kGameEob1 && _renderMode != lol::kRenderVGA && _renderMode != lol::kRenderCGA && _renderMode != lol::kRenderEGA) ||
			(_vm->game() == lol::kGameEob2 && _renderMode != lol::kRenderVGA && _renderMode != lol::kRenderEGA))
				_renderMode = lol::kRenderDefault;
	} 

	// In VGA mode the odd and even page pointers point to the same buffers.
	for (int i = 0; i < SCREEN_PAGE_NUM; i++)
		_pageMapping[i] = i & ~1;
	// CGA and EGA modes use additional pages to do the CGA/EGA specific graphics conversions.
	if (_vm->game() == lol::kGameEob1 && (_renderMode == lol::kRenderCGA || _renderMode == lol::kRenderEGA)) {
		for (int i = 0; i < 8; i++)
			_pageMapping[i] = i;
	}

	memset(_shapePages, 0, sizeof(_shapePages));
	memset(_fonts, 0, sizeof(_fonts));
	memset(_fontIsPack, 0, sizeof(_fontIsPack));

	_useOverlays = (_vm->gameFlags().useHiRes && _renderMode != lol::kRenderEGA);

	if (_useOverlays) {
		_sjisInvisibleColor = (_vm->game() == lol::kGameKyra1) ? 0x80 : 0xF6;

		if (!_sjisOverlayPtrs[0]) {
			// We use the number of bytes per pixel here when the backend is in hicolor mode, since this is the surface that is passed to the backend.
			// We do this regardsless of the paramater sent to enableHiColorMode() so as not to have to change the backend color mode.
			// Conversions from 8bit to the actual bpp have to take place when copying data to this surface here.
			assert(_outputPixelFormat.bytesPerPixel > 0);
			_sjisOverlayPtrs[0] = new uint8[SCREEN_OVL_SJIS_SIZE * _outputPixelFormat.bytesPerPixel];
			assert(_sjisOverlayPtrs[0]);
			memset(_sjisOverlayPtrs[0], _sjisInvisibleColor, SCREEN_OVL_SJIS_SIZE * _outputPixelFormat.bytesPerPixel);
		}

		for (int i = 1; i < SCREEN_OVLS_NUM; ++i) {
			if (!_sjisOverlayPtrs[i]) {
				_sjisOverlayPtrs[i] = new uint8[SCREEN_OVL_SJIS_SIZE];
				assert(_sjisOverlayPtrs[i]);
				memset(_sjisOverlayPtrs[i], _sjisInvisibleColor, SCREEN_OVL_SJIS_SIZE);
			}
		}


		assert((_outputPixelFormat.bytesPerPixel >> 1) < ARRAYSIZE(_mergeOverlayProcs));
		_mergeOverlayProc = _mergeOverlayProcs[_outputPixelFormat.bytesPerPixel >> 1];
	}

	_curPage = 0;

	enableHiColorMode(false);

	const int paletteCount = _isAmiga ? 13 : 4;
	// We allow 256 color palettes in EGA mode, since original EOB II code does the same and requires it
	const int numColors = _use16ColorMode ? 16 : (_isAmiga ? 32 : (_renderMode == lol::kRenderCGA ? 4 : 256));
	const int numColorsInternal = _useAmigaExtraColors ? 64 : numColors;

	_dualPaletteModeSplitY = 0;

	_screenPalette = new Palette(numColorsInternal);
	assert(_screenPalette);

	_palettes.resize(paletteCount);
	_palettes[0] = new Palette(numColorsInternal);
	assert(_palettes[0]);

	for (int i = 1; i < paletteCount; ++i) {
		_palettes[i] = new Palette(numColors);
		assert(_palettes[i]);
	}

	// Setup CGA colors (if CGA mode is selected)
	if (_renderMode == lol::kRenderCGA) {
		Palette pal(5);
		pal.setCGAPalette(1, Palette::kIntensityHigh);
		// create additional black color 4 for use with the mouse cursor manager
		pal.fill(4, 1, 0);
		Screen::setScreenPalette(pal);
	}

	_internFadePalette = new Palette(numColorsInternal);
	assert(_internFadePalette);

	setScreenPalette(getPalette(0));

	// We setup the PC98 text mode palette at [16, 24], since that will be used
	// for KANJI characters in Lands of Lore.
	if (_use16ColorMode && _vm->gameFlags().platform == lol::kPlatformPC98) {
		uint8 palette[8 * 3];

		for (int i = 0; i < 8; ++i) {
			palette[i * 3 + 0] = ((i >> 1) & 1) * 0xFF;
			palette[i * 3 + 1] = ((i >> 2) & 1) * 0xFF;
			palette[i * 3 + 2] = ((i >> 0) & 1) * 0xFF;
		}

		publishPalette(palette, 16, 8);
	}

	_customDimTable = new ScreenDim *[_dimTableCount];
	memset(_customDimTable, 0, sizeof(ScreenDim *) * _dimTableCount);

	_curDimIndex = -1;
	_curDim = nullptr;
	_charSpacing = 0;
	_lineSpacing = 0;
	_overdrawMargin = (_vm->game() == lol::kGameEob2 && _vm->gameFlags().lang == lol::kLanguageChineseTraditional);
	for (int i = 0; i < ARRAYSIZE(_textColorsMap); ++i)
		_textColorsMap[i] = i;
	_textColorsMapHiCol[0] = _textColorsMapHiCol[1] = 0;
	_animBlockPtr = nullptr;
	_animBlockSize = 0;
	_mouseLockCount = 1;
	_host->showMouse(false);

	_forceFullUpdate = false;

	return true;
}

bool Screen::enableScreenDebug(bool enable) {
	bool temp = _debugEnabled;

	if (_debugEnabled != enable) {
		_debugEnabled = enable;

		lol::Error err = setResolution();
		if (err.getCode() != lol::kNoError){
			_debugEnabled = enable;
		} else {
			_forceFullUpdate = true;
			updateScreen();
		}
	}

	return temp;
}

lol::Error Screen::setResolution() {
	byte palette[3 * 256];
	if (!_vm->gameFlags().useHiColorMode)
		_host->grabPalette(palette, 0, 256);

	int width = 320, height = 200;

	if (_vm->gameFlags().useHiRes) {
		height = 400;

		if (_debugEnabled)
			width = 960;
		else
			width = 640;
	} else {
		if (_debugEnabled)
			width = 640;
		else
			width = 320;
	}

	if (_vm->gameFlags().platform == lol::kPlatformSegaCD)
		height = 224;

	// The wide field (wave W42.55): the field of the game in the frame of
	// 416x234 cells (16:9): the field of the game (320x200), the stone band
	// of 17 cells above and below it and the panel of the atlas of 96 cells
	// on the right of it.  The setting "wide" of the port turns it off (the
	// gates of the waves compare the pictures of the field of 1994), and the
	// screen of the debug shows two fields of the game side by side: it has
	// no frame.
	{
		const std::string wide = lol::Settings::get("wide").str();
		_wideField = !(wide == "off" || wide == "0" || wide == "no");
		if (_debugEnabled)
			_wideField = false;
	}

	// The size of the surface of the host: the pack of the PNGs is put on
	// a surface of that size.  The surface is as big as the frame: the field
	// of the game with the stone band above and below it and the panel of
	// the wide field.
	_hostWidth = width;
	_hostHeight = height;

	_host->screen().cellScale = _contentScale;
	_host->screen().gameOriginY = frameTop();
	_host->screen().gameOriginX = frameLeft();

	if (_vm->gameFlags().useHiColorMode) {
		_host->initGraphics(fieldWidth(), frameHeight(), nullptr);
		_outputPixelFormat = _host->screenFormat();
		if (_outputPixelFormat.bytesPerPixel != 2 && _outputPixelFormat.bytesPerPixel != 4)
			return lol::kUnsupported;

	} else {
		_host->initGraphics(fieldWidth(), frameHeight());
		publishPalette(palette, 0, 256);
	}
	_host->screen().cellScale = _contentScale;
	_host->screen().gameOriginY = frameTop();
	_host->screen().gameOriginX = frameLeft();

	return lol::kNoError;
}

bool Screen::setContentScale(int scale) {
	if (scale != 1 && scale != 4) {
		warning("Screen::setContentScale(): the scale of the content must be 1 or 4");
		return false;
	}

	if (_trueColour) {
		// The pack is read: the scale of the content is a setting of the run,
		// and the game does not change it while it runs.
		warning("Screen::setContentScale(): the scale is set before the pack is read");
		return false;
	}

	_contentScale = scale;
	_pack.setScale(scale);

	fprintf(stderr, "PACK: the scale of the content is %d\n", _contentScale);
	return true;
}

// The number of the bytes of the block of a cell of the true colour frame:
// the cell of the game is a block of scale x scale pixels of the frame of
// the host.
size_t Screen::tcCellBytes() const {
	return (size_t)_contentScale * _contentScale * 4;
}

bool Screen::loadPack(const std::string &manifestPath, std::string *error) {
	// The scale of the content is the scale of the pictures that the pack
	// reads: the pictures of the factor 4 at the scale of 4.
	_pack.setScale(_contentScale);

	if (!_pack.loadFile(manifestPath, error))
		return false;

	// The pictures of the pack are the indices of the pixels, so the surface
	// of the host becomes a 32 bit surface: the palette of the screen of
	// 1994 is not used any more.  The surface is as big as the scale of the
	// content asks: a cell of the game is a block of 4x4 pixels at the scale
	// of 4.
	lol::PixelFormat format = lol::PixelFormat::createFormatRGBA32();
	// The host surface is as big as the frame: the field of the game, the
	// stone band above and below it and the panel of the wide field (wave
	// W42.55).
	_host->initGraphics(fieldWidth() * _contentScale, frameHeight() * _contentScale, &format);
	_host->screen().cellScale = _contentScale;
	_host->screen().gameOriginY = frameTop();
	_host->screen().gameOriginX = frameLeft();
	_outputPixelFormat = _host->screenFormat();
	if (_outputPixelFormat.bytesPerPixel != 4) {
		if (error)
			*error = "the host did not make a 32 bit surface";
		return false;
	}

	_trueColour = true;

	fprintf(stderr, "PACK: %u pictures of the pack\n", (unsigned)_pack.size());
	return true;
}

// The art of the maps of the levels: the picture of the factor of 4 of
// the background of the locations.  The manifest of the art of the maps is
// a manifest of a pack like the pack of the PNGs: the key of the window of
// the scene is the member, and the picture of the factor of 4 of the window
// is the picture of the member.
bool Screen::loadMapArt(const std::string &manifestPath, std::string *error) {
	if (!_trueColour) {
		if (error)
			*error = "the screen is not in true colour";
		return false;
	}

	// The scale of the content is the scale of the pictures that the art
	// of the maps reads: the pictures of the factor of 4 at the scale of 4.
	_mapArt.setScale(_contentScale);

	std::string message;
	if (!_mapArt.loadFile(manifestPath, &message)) {
		if (error)
			*error = message;
		return false;
	}

	fprintf(stderr, "MAPART: %u pictures of the art of the maps\n", (unsigned)_mapArt.size());
	return true;
}

// The frame of the wide field (wave W42.55): our own asset of the game.
//
// The field of the port is the frame of 416x234 cells (16:9): the field of
// the game of 1994 (320x200 cells) with the stone band of 17 cells above and
// below it and the panel of the atlas of 96 cells on the right of it.  While
// the party has no Magic Atlas the panel of the atlas holds the placeholder:
// the stone plaque of the map of PLAYFLD.CPS and the stone around it, the
// picture of the panel that the operator gave for the panel of the field.
// The pack of the frame holds the two pictures of it, the scale of 1
// (416x234 cells) and the scale of 4 (1664x936 cells), and the picture of
// the scale of the content is the one that the frame of the host reads.
bool Screen::loadWideFrame(const std::string &manifestPath, std::string *error) {
	if (!_wideField) {
		if (error)
			*error = "the field of the run is the field of 1994";
		return false;
	}

	// The scale of the content is the scale of the picture of the frame.
	_wideFrame.setScale(_contentScale);

	std::string message;
	if (!_wideFrame.loadFile(manifestPath, &message)) {
		if (error)
			*error = message;
		return false;
	}

	const lol::PackEntry *entry = _wideFrame.find("FRAME.CPS", 0);
	if (!entry) {
		if (error)
			*error = "the pack of the frame holds no FRAME.CPS";
		return false;
	}

	lol::PngImage image;
	if (!_wideFrame.loadPixels(*entry, image, &message)) {
		if (error)
			*error = message;
		return false;
	}

	// The picture of the frame is the size of the frame at the scale of the
	// content: a picture of another size is not the frame of this field.
	const int wantW = kFrameWidth * _contentScale;
	const int wantH = (_screenHeight + 2 * kPadY) * _contentScale;
	if (image.width != wantW || image.height != wantH) {
		if (error) {
			char reason[160];
			snprintf(reason, sizeof(reason),
			         "the picture of the frame is %dx%d, and the frame of the scale of %d is %dx%d",
			         image.width, image.height, _contentScale, wantW, wantH);
			*error = reason;
		}
		return false;
	}

	_frameImage = image;
	_frameIndexReady = false;
	_frameDirty = true;

	fprintf(stderr, "PACK: the frame of the wide field: %dx%d at the scale of %d (the frame is %dx%d)\n",
	        _frameImage.width, _frameImage.height, _contentScale, fieldWidth(), frameHeight());
	return true;
}

void Screen::setWideField(bool on) {
	if (_wideField == on)
		return;

	_wideField = on;

	// The surface of the host is as big as the frame: it is made again.
	if (_trueColour) {
		lol::PixelFormat format = lol::PixelFormat::createFormatRGBA32();
		_host->initGraphics(fieldWidth() * _contentScale, frameHeight() * _contentScale, &format);
		_host->screen().cellScale = _contentScale;
		_host->screen().gameOriginY = frameTop();
	_host->screen().gameOriginX = frameLeft();
		_outputPixelFormat = _host->screenFormat();
	} else {
		byte palette[3 * 256];
		_host->grabPalette(palette, 0, 256);
		_host->initGraphics(fieldWidth(), frameHeight());
		_host->screen().cellScale = _contentScale;
		_host->screen().gameOriginY = frameTop();
	_host->screen().gameOriginX = frameLeft();
		publishPalette(palette, 0, 256);
	}
	_forceFullUpdate = true;
}

// The frame of the cinematic (wave W42.75): the field of the game in the
// middle of the frame of 416x234 cells, the black padding of 48 cells on the
// left and on the right and of 17 cells above and below it.  The frame of the
// field puts the field of the game at the left edge and the panel of the
// atlas on the right of it; the frame of the cinematic is the frame of the
// intro, the prologue, the main menu and the history.  The surface of the
// host is the same in the two frames: only the place of the field and the
// picture around it change.
void Screen::setFrameCinematic(bool on) {
	if (_frameCinematic == on)
		return;

	_frameCinematic = on;
	// The field of the game starts at the column frameLeft() of the frame:
	// the mouse of the host takes the same column off its coordinates.
	_host->screen().gameOriginX = frameLeft();
	// The indices of the frame and the layer of the panel are made again:
	// the frame of the cinematic has no panel and no stone.
	_frameDirty = true;
	_frameIndexReady = false;
	_frameOverlayFieldRuns.clear();
	if (_frameCinematic)
		clearFrameOverlay();
	_forceFullUpdate = true;
}

// The overlay of the frame (waves W42.56, W42.57).
//
// The overlay is the live picture of the frame of the wide field: RGBA at
// the scale of the content, kFrameWidth cells by _screenHeight cells, the
// columns 0..319 over the field of the game and the columns 320..415 over
// the panel of the atlas.  The engine draws the picture of the overlay (the
// panel of the atlas: the map and the legend of the map, wave W42.56; the
// panel of the backpack: the rows of the inventory and the button of the
// panel, wave W42.57) and gives it to the screen; the screen keeps it and
// puts it on the composed frame: in the true colour path with the lamp and
// the fade applied to it numerically (composeOverlay()), in the 8 bit path
// the part of the panel goes to the indices of the frame in the palette of
// the screen the way the picture of the frame does (updateFrameIndices()).
// The pixel with the alpha 0 is not part of the picture: what is under it
// (the field of the game, the stone of the frame) shows there.
void Screen::setFrameOverlay(const uint8 *rgba, int width, int height) {
	const int wantW = kFrameWidth * _contentScale;
	const int wantH = _screenHeight * _contentScale;
	if (!rgba || width != wantW || height != wantH) {
		clearFrameOverlay();
		return;
	}

	const size_t bytes = (size_t)width * height * 4;
	if (_frameOverlayReady && _frameOverlayWidth == width &&
	    _frameOverlayHeight == height && _frameOverlay.size() == bytes &&
	    memcmp(_frameOverlay.data(), rgba, bytes) == 0)
		return;

	_frameOverlay.assign(rgba, rgba + bytes);
	_frameOverlayWidth = width;
	_frameOverlayHeight = height;
	_frameOverlayReady = true;
	_frameIndexReady = false;
	_frameDirty = true;
	_forceFullUpdate = true;
}

void Screen::clearFrameOverlay() {
	if (!_frameOverlayReady && _frameOverlay.empty())
		return;
	_frameOverlay.clear();
	_frameOverlayWidth = 0;
	_frameOverlayHeight = 0;
	_frameOverlayReady = false;
	_frameIndexReady = false;
	_frameDirty = true;
	_forceFullUpdate = true;
}

// The picture of a frame of the pack of the PNGs at the scale of the
// content.  The true colour path reads the pack of the PNGs of the game;
// the path of 8 bit reads the pack of the panel (game/graphics/wide),
// where the tool of the panel put the same pictures (the frames of
// AUTOBUT.SHP of the atlas and of the legend and the frame 17 of GAMESHP.SHP
// of the button of the inventory).
bool Screen::packPicture(const char *member, int frame, std::vector<uint8> &rgba,
                         int &width, int &height) {
	rgba.clear();
	width = 0;
	height = 0;
	if (!member || !*member || frame < 0)
		return false;

	lol::PngImage image;
	std::string message;
	bool read = false;

	if (_trueColour && _pack.size() > 0) {
		const std::string name(member);
		const lol::PackEntry *entry = _pack.find(name, (uint32)frame, packContainer(name));
		if (!entry)
			entry = _pack.find(name, (uint32)frame);
		if (entry && _pack.loadPixels(*entry, image, &message))
			read = true;
	}

	if (!read && _wideFrame.size() > 0) {
		const lol::PackEntry *entry = _wideFrame.find(std::string(member), (uint32)frame);
		if (entry && _wideFrame.loadPixels(*entry, image, &message))
			read = true;
	}

	if (!read || image.width <= 0 || image.height <= 0)
		return false;
	if (image.pixels.size() < (size_t)image.width * image.height * 4)
		return false;

	rgba.swap(image.pixels);
	width = image.width;
	height = image.height;
	return true;
}

// The picture of a figure of the game at the scale of the content, out of
// the pack of the PNGs (wave W42.57): the origin of the figure gives the
// member and the frame, and the pack gives the picture of the factor of the
// scale of the content.  The true colour path reads the pack of the PNGs of
// the game; the 8 bit path reads the pack of the panel (game/graphics/wide),
// where the tool of the panel put the same pictures of the figures the panel
// draws (the tile of a slot of the backpack, GAMESHP.SHP frame 4, and the
// icon of an item, ITEMICN.SHP).
bool Screen::packShapePicture(const uint8 *shapeData, std::vector<uint8> &rgba,
                              int &width, int &height) {
	rgba.clear();
	width = 0;
	height = 0;
	if (!shapeData)
		return false;

	std::map<const uint8 *, DrawOrigin>::const_iterator it = _shapeOrigins.find(shapeData);
	if (it == _shapeOrigins.end())
		return false;

	const std::string member(it->second.member.str());
	const uint32 frame = (uint32)it->second.frame;

	lol::PngImage image;
	std::string message;
	bool read = false;

	if (_trueColour && _pack.size() > 0) {
		const lol::PackEntry *entry = _pack.find(member, frame, packContainer(member));
		if (!entry)
			entry = _pack.find(member, frame);
		if (entry && _pack.loadPixels(*entry, image, &message))
			read = true;
	}
	if (!read && _wideFrame.size() > 0) {
		const lol::PackEntry *entry = _wideFrame.find(member, frame);
		if (entry && _wideFrame.loadPixels(*entry, image, &message))
			read = true;
	}
	if (!read || image.width <= 0 || image.height <= 0)
		return false;
	if (image.pixels.size() < (size_t)image.width * image.height * 4)
		return false;

	rgba.swap(image.pixels);
	width = image.width;
	height = image.height;
	return true;
}

// The colour of an entry of the palette of the screen: the palette the frame
// of the true colour path is composed with.
void Screen::paletteColour(int index, uint8 &r, uint8 &g, uint8 &b) const {
	r = g = b = 0;
	if (index < 0 || index > 255)
		return;
	uint8 pal[3 * 256];
	if (_screenPaletteKnown) {
		memcpy(pal, _screenPalette8, sizeof(pal));
	} else {
		_host->grabPalette(pal, 0, 256);
	}
	r = pal[index * 3 + 0];
	g = pal[index * 3 + 1];
	b = pal[index * 3 + 2];
}

// One line of the text of the panel: the glyphs of the font of the game,
// drawn at the cell of the game and put into the picture of the panel as a
// block of scale x scale pixels (the text of the levels of the game lives
// in the page of the cells at any scale of the content).  The font is not
// touched: the glyphs are the glyphs of the atlas of the port and the map
// of the colours of the text is set for the line and put back afterwards.
int Screen::drawPanelText(const char *text, FontId fontId, std::vector<uint8> &rgba,
                          int picW, int picH, int scale, int x, int y,
                          uint8 r, uint8 g, uint8 b) {
	if (!text || scale < 1 || picW <= 0 || picH <= 0)
		return 0;
	if (rgba.size() < (size_t)picW * picH * 4)
		return 0;
	if (fontId < 0 || fontId >= FID_NUM || !_fonts[fontId])
		return 0;
	Font *fnt = _fonts[fontId];
	const int cellH = fnt->getHeight();
	if (cellH <= 0)
		return 0;

	const FontId oldFont = _currentFont;
	uint8 oldMap[16];
	memcpy(oldMap, _textColorsMap, sizeof(oldMap));
	uint8 inkMap[16];
	inkMap[0] = 0;
	for (int i = 1; i < 16; i++)
		inkMap[i] = 1;
	_currentFont = fontId;
	setTextColor(inkMap, 0, 15);

	const int startX = x;
	const char *s = text;
	while (true) {
		const uint16 c = fetchChar(s);
		if (!c)
			break;
		const int cw = getCharWidth(c);
		if (cw <= 0)
			continue;
		std::vector<uint8> glyph((size_t)cw * cellH, 0);
		fnt->drawChar(c, glyph.data(), cw, 1);
		for (int row = 0; row < cellH; row++) {
			for (int col = 0; col < cw; col++) {
				if (!glyph[(size_t)row * cw + col])
					continue;
				for (int dy = 0; dy < scale; dy++) {
					const int py = y + row * scale + dy;
					if (py < 0 || py >= picH)
						continue;
					for (int dx = 0; dx < scale; dx++) {
						const int px = x + col * scale + dx;
						if (px < 0 || px >= picW)
							continue;
						uint8 *p = &rgba[((size_t)py * picW + px) * 4];
						p[0] = r;
						p[1] = g;
						p[2] = b;
						p[3] = 255;
					}
				}
			}
		}
		x += cw * scale;
	}

	setTextColor(oldMap, 0, 15);
	_currentFont = oldFont;
	return x - startX;
}

// The art of the factor of 4 of the background of a location: the window of
// the scene is the picture of the room (the wall, the floor and the
// ceiling), and the picture of the factor of 4 of it is written into the
// frame of the true colour.  The cells of the window hold the art with its
// own colour (the mask 2), the way the figures of the pack hold it: the
// fade and the lamp are applied to it numerically.
bool Screen::drawMapArt(int pageNum, int x, int y, int w, int h, const std::string &key) {
	const int scale = _contentScale;
	return drawMapArtPart(pageNum, x, y, key, 0, 0, w * scale, h * scale, false);
}

// The art of the maps: the picture of the factor of 4 of a primitive of the
// map of the location (the ground of the location, the panel of a wall).
// The part of the picture is put on the cells of the page, and the
// transparent pixels of the picture are not written: the art that is under
// them stays (the ground of the location under the wall that has a hole in
// it).
bool Screen::drawMapArtPart(int pageNum, int cellX, int cellY, const std::string &key,
                            int srcX, int srcY, int srcW, int srcH, bool flipped,
                            int clipX, int clipY, int clipW, int clipH, bool clearFirst) {
	if (!_trueColour || _contentScale <= 1)
		return false;

	if (pageNum < 0 || pageNum >= SCREEN_PAGE_NUM)
		return false;

	const lol::PackEntry *entry = _mapArt.find(key, 0);
	if (!entry)
		// The primitive has no picture of the factor of 4: the page of the
		// indices is drawn, and the frame of the host gets the blocks of the
		// cells (the nearest neighbour).
		return false;

	// The trace of the art of the maps: the name of the picture of the
	// primitive (the report of the operator of the 15th of December: the
	// pictures of the primitives of the maps had the digest of the picture
	// as their name, and the work with them was hard).
	if (getenv("LOL_MAP_TRACE")) {
		static std::string lastKey;
		if (lastKey != key) {
			lastKey = key;
			fprintf(stderr, "MAPART: %s\n", entry->png.c_str());
		}
	}

	lol::PngImage image;
	std::string message;
	if (!_mapArt.loadPixels(*entry, image, &message))
		return false;

	const int scale = _contentScale;
	const int w = srcW / scale;
	const int h = srcH / scale;
	if (w <= 0 || h <= 0)
		return false;

	const int buffer = _pageMapping[pageNum];
	std::vector<uint8> &pixels = _tcPixels[buffer];
	std::vector<uint8> &mask = _tcMask[buffer];
	std::vector<uint8> &indexes = _tcIndex[buffer];
	std::vector<uint8> &art = _tcArt[buffer];
	std::vector<uint8> &artPixels = _tcArtPixels[buffer];
	// The buffers of the art of the room are their own: the figures of the
	// pack are drawn before the room, and the buffers of the true colour
	// are already there.
	if (pixels.empty()) {
		pixels.assign(trueColourCells() * tcCellBytes(), 0);
		mask.assign(trueColourCells(), 0);
		indexes.assign(trueColourCells(), 0);
	}
	if (art.empty())
		art.assign(trueColourCells(), 0);
	if (artPixels.empty())
		artPixels.assign(trueColourCells() * tcCellBytes(), 0);

	uint8 *page = getPagePtr(pageNum);
	const size_t blockBytes = tcCellBytes();

	// The window of the scene: the art of the room is the art of the
	// window of the scene only.  The room is bigger than the window, and
	// the art that is outside the window is not on the screen: it was
	// drawn over the interface of the game and it stayed in the frame
	// buffer (the report of the operator of the 15th of December: after
	// the dialogue of the guard the elements of the level were drawn over
	// the interface).
	int row0 = 0, row1 = h, col0 = 0, col1 = w;
	if (clipH > 0) {
		row0 = clipY - cellY;
		row1 = clipY + clipH - cellY;
		if (row0 < 0)
			row0 = 0;
		if (row0 > h)
			row0 = h;
		if (row1 < 0)
			row1 = 0;
		if (row1 > h)
			row1 = h;
	}
	if (clipW > 0) {
		col0 = clipX - cellX;
		col1 = clipX + clipW - cellX;
		if (col0 < 0)
			col0 = 0;
		if (col0 > w)
			col0 = w;
		if (col1 < 0)
			col1 = 0;
		if (col1 > w)
			col1 = w;
	}
	if (row0 >= row1 || col0 >= col1)
		// The part of the primitive is outside the window of the scene.
		return true;

	for (int row = row0; row < row1; row++) {
		const int py = cellY + row;
		if (py < 0 || py >= _screenHeight)
			continue;
		for (int col = col0; col < col1; col++) {
			const int px = cellX + col;
			if (px < 0 || px >= SCREEN_W)
				continue;

			const size_t at = (size_t)py * SCREEN_W + px;
			uint8 *dst = &pixels[at * blockBytes];

			// The art of the room under the pixels of the picture: the
			// transparent pixels of the picture do not write over it.
			uint8 *artDst = &artPixels[at * blockBytes];
			// The first primitive of the window of the scene (the ground of
			// the location) starts from the clean block: the art of the last
			// frame is not the base of this one.
			if (clearFirst) {
				memset(dst, 0, blockBytes);
				memset(artDst, 0, blockBytes);
			}

			bool written = false;
			for (int sy = 0; sy < scale; sy++) {
				for (int sx = 0; sx < scale; sx++) {
					const int ix = flipped ? (srcX + srcW - 1 - (col * scale + sx))
					                       : (srcX + col * scale + sx);
					const int iy = srcY + row * scale + sy;
					if (ix < 0 || iy < 0 || ix >= (int)image.width || iy >= (int)image.height)
						continue;

					const uint8 *src = &image.pixels[((size_t)iy * image.width + ix) * 4];
					const int alpha = src[3];
					if (alpha == 0)
						// The transparent pixel of the picture: the art under it
						// stays (the ground of the location under the wall that
						// has a hole in it).
						continue;

					const size_t sub = ((size_t)sy * scale + sx) * 4;
					uint8 *out = dst + sub;
					uint8 *artOut = artDst + sub;

					// The base under the pixel: the art of the room when it is
					// there, otherwise the pixel of the true colour frame that
					// the cell already holds.
					const uint8 *base = 0;
					if (artOut[3] == 255)
						base = artOut;
					else if (out[3] == 255)
						base = out;

					if (alpha == 255) {
						out[0] = src[0];
						out[1] = src[1];
						out[2] = src[2];
						out[3] = 255;
						artOut[0] = src[0];
						artOut[1] = src[1];
						artOut[2] = src[2];
						artOut[3] = 255;
					} else if (base) {
						// The soft edge and the shadow of the upscale: the pixel
						// of the picture is blended over the art under it.  The
						// report of the operator of the 15th of December: the
						// ground and the walls of the upscale had the soft edge,
						// and the hard cut of it took the stones of the floor and
						// the joints of the walls away (the black spots of the
						// floor and the black joints of the walls).
						out[0] = (uint8)((src[0] * alpha + base[0] * (255 - alpha) + 127) / 255);
						out[1] = (uint8)((src[1] * alpha + base[1] * (255 - alpha) + 127) / 255);
						out[2] = (uint8)((src[2] * alpha + base[2] * (255 - alpha) + 127) / 255);
						out[3] = 255;
						artOut[0] = out[0];
						artOut[1] = out[1];
						artOut[2] = out[2];
						artOut[3] = 255;
					} else {
						// The pixel over the transparent page: the colour of the
						// picture with its own alpha, the composition of the true
						// colour blends it over the colour of the cell.
						out[0] = src[0];
						out[1] = src[1];
						out[2] = src[2];
						out[3] = (uint8)alpha;
						artOut[0] = src[0];
						artOut[1] = src[1];
						artOut[2] = src[2];
						artOut[3] = (uint8)alpha;
					}
					written = true;
				}
			}

			// The cell of the picture of the primitive: a cell that the
			// picture does not write at all (the transparent cell of the
			// wall) keeps the cell of the art under it (the floor).
			if (written) {
				// The art with its own colour: the fade and the lamp are applied
				// to it numerically.
				mask[at] = 2;
				// The index of the cell is the index of the page: the layer of
				// the indices of 1994 is the layer of the scale of 1.
				indexes[at] = page ? page[at] : 0;
				art[at] = 1;
			}
		}
	}

	return true;
}

// The palettes the pack was baked with: a picture of the pack holds the
// colour of its pixels and not the index of the palette of the screen, so
// the runtime turns a colour back into an index with them.
bool Screen::loadPackPalettes(const std::string &path, std::string *error) {
	std::string message;
	if (!_pack.loadPalettesFile(path, &message)) {
		if (error)
			*error = message;
		return false;
	}

	fprintf(stderr, "PACK: the palettes of the pack are read\n");
	return true;
}


// A figure of the pack is a picture in true colour: the colour of its
// pixels is the colour of the picture, and the pack holds no palette and
// no variant of a figure per palette.  The picture of a figure is found by
// the member of the pack it comes from and by its frame.

const lol::PackEntry *Screen::findPackFigure(const std::string &member, uint32 frame) const {
	return _pack.find(member, frame, packContainer(member));
}

bool Screen::packServesMember(const std::string &member) const {
	// The container the engine reads the member from: the pack holds a copy
	// of the member for every container, and the copy of the container that
	// is open is the copy the engine reads.
	const std::string container = packContainer(member);
	if (container.empty())
		return false;

	return _pack.firstOf(member, container) != nullptr;
}

std::string Screen::packContainer(const std::string &member) const {
	// The layer of the resources knows the container: the answer is the
	// container that is open and that holds the member.  The archives of
	// the game hold the names of their members in upper case, and the
	// call site may spell the name in lower case (the automap asks for
	// "autobut.shp"): the name is asked for in the spelling of the
	// archive.
	std::string upper = member;
	for (size_t i = 0; i < upper.size(); i++)
		if (upper[i] >= 'a' && upper[i] <= 'z')
			upper[i] = (char)(upper[i] - 'a' + 'A');
	const lol::String container =
		_vm->resource()->memberContainer(lol::String(upper.c_str()));
	if (container.empty())
		return std::string();
	return std::string(container.c_str());
}

bool Screen::portHasMember(const char *filename, bool withFrames) const {
	if (!filename)
		return false;

	std::string member = filename;
	for (size_t i = 0; i < member.size(); i++)
		member[i] = (char)toupper((unsigned char)member[i]);

	// A movie (a WSA): the index of the graphics holds the table of its
	// frames.  A member that the original game did not have is in the
	// index with no frame: the scripts of the game ask for it, the file of
	// 1994 is not there, and 1994 draws nothing for it.
	if (member.size() > 4 && member.compare(member.size() - 4, 4, ".WSA") == 0) {
		// The copy of the member that the engine reads is the copy of the
		// container that holds it: a member that lives in a container only
		// is in the index under the name of the container, and its plain
		// name carries the number of the frames and no geometry - the
		// loader of the index drops such a name (the wave W42.19: the
		// actors of the tavern of the Southland Forest, FIREPLCE.WSA,
		// PATRON.WSA, CHANDELR.WSA and TYRUS_S.WSA, were not found, and
		// the movie of them was not made).
		const lol::AnimationEntry *animation =
			lol::GraphicsIndex::instance().animation(member, packContainer(member));
		if (!animation)
			return false;
		return !withFrames || animation->frames > 0;
	}

	// A picture of the game (a CPS) or a figure (a SHP): the pack of the
	// PNGs holds the picture, and the index of the graphics holds the
	// geometry of the figure.
	if (_pack.firstOf(member) != nullptr)
		return true;

	return lol::GraphicsIndex::instance().shapes(member) != nullptr ||
		lol::GraphicsIndex::instance().palette(member) != nullptr;
}

void Screen::setPackFrameRequest(const std::string &member, uint32 frame, const std::string &paletteKey,
                                 int x, int y) {
	_packFrameMember = member;
	_packFrameNo = frame;
	_packFrameKey = paletteKey;
	_packFrameX = x;
	_packFrameY = y;
	_packFramePending = true;

	// The key of the scene is not known yet: the frame is drawn when the
	// palette of the screen is published and its key is found in the pack.
	if (paletteKey == "auto")
		return;

	std::string error;
	if (!drawPackFrame(_packFrameMember, _packFrameNo, _packFrameX, _packFrameY, &error)) {
		fprintf(stderr, "ERROR: the frame of the pack could not be drawn: %s\n", error.c_str());
		_packFramePending = false;
		return;
	}
	_packFramePending = false;
}


bool Screen::drawPackFrame(const std::string &member, uint32 frame,
						int x, int y, std::string *error) {
	if (!_trueColour) {
		if (error)
			*error = "the pack of the PNGs is not read";
		return false;
	}

	// The pack holds the picture of the figure in true colour: the picture
	// is found by the member of the pack and by its frame, and the pack
	// holds no palette.
	const lol::PackEntry *entry = findPackFigure(member, frame);

	if (!entry) {
		if (error)
			*error = "the member " + member + " frame " + std::to_string(frame) +
					" is not in the pack";
		return false;
	}

	const std::string cacheKey = entry->key() + ";" + entry->pak;
	const lol::PngImage *picture = tcPicture(cacheKey, entry);
	if (!picture) {
		if (error)
			*error = "the picture of the pack could not be read";
		return false;
	}
	const lol::PngImage &image = *picture;
		return false;

	// The frame of the true colour path: the picture of the pack is put on
	// it, and the transparent pixels of the picture keep what is under them
	// (the draw of 1994 skips the run of the index 0).
	// The frame of the true colour path is as big as the scale of the
	// content asks.
	const int frameWidth = fieldWidth() * _contentScale;
	const int frameRows = frameHeight() * _contentScale;
	if ((int)_tcSurface.size() < frameWidth * frameRows * 4)
		_tcSurface.assign((size_t)frameWidth * frameRows * 4, 0);
	if ((int)_tcSurface.size() != frameWidth * frameRows * 4)
		_tcSurface.resize((size_t)frameWidth * frameRows * 4);
	// The frame of the wide field (wave W42.55): the stone band above and
	// below the field of the game and the panel of the atlas on the right of
	// it are under the picture of the pack of the game.
	composeFrame(_tcSurface.data(), frameWidth * 4);

	// The scale of the picture of the pack: the picture of the factor 4 has
	// four times the pixels of the cell, and the picture of the factor 1
	// (the fallback of the member that has no picture of the factor 4) has
	// one pixel for the cell.
	const int scale = _contentScale;
	const int cellWidth = (int)entry->width;
	const int picWidth = (int)entry->widthAt(_contentScale);
	const int imgScale = (cellWidth > 0 && picWidth == cellWidth * scale) ? scale : 1;

	const int fx = frameLeft();
	const int fy = frameTop();
	for (int row = 0; row < (int)image.height / imgScale; row++) {
		const int py = y + row + fy;
		if (py < 0 || py >= _screenHeight)
			continue;
		for (int col = 0; col < (int)image.width / imgScale; col++) {
			const int gx = x + col;
			if (gx < 0 || gx >= SCREEN_W)
				continue;
			const int px = fx + gx;
			for (int sy = 0; sy < scale; sy++) {
				for (int sx = 0; sx < scale; sx++) {
					const int ix = col * imgScale + (imgScale == scale ? sx : 0);
					const int iy = row * imgScale + (imgScale == scale ? sy : 0);
					if (ix >= (int)image.width || iy >= (int)image.height)
						continue;
					const uint8 *src = &image.pixels[((size_t)iy * image.width + ix) * 4];
					if (src[3] != 255)
						continue;
					uint8 *dst = &_tcSurface[((size_t)(py * scale + sy) * frameWidth +
					                            (px * scale + sx)) * 4];
					dst[0] = src[0];
					dst[1] = src[1];
					dst[2] = src[2];
					dst[3] = 255;
				}
			}
		}
	}

	// The frame of the true colour path is put on the surface of the host.
	_host->copyRectToScreen(_tcSurface.data(), frameWidth * 4, 0,
	                        _wideField ? 0 : _yTransOffs * _contentScale,
	                        frameWidth,
	                        _wideField ? frameRows : (_screenHeight - _yTransOffs) * _contentScale);
	return true;
}



int Screen::tcWriterId(const std::string &member, uint32 frame) {
	const std::string name = member + "#" + std::to_string(frame);
	for (size_t i = 0; i < _tcWriterNames.size(); i++)
		if (_tcWriterNames[i] == name)
			return (int)i;
	_tcWriterNames.push_back(name);
	return (int)_tcWriterNames.size() - 1;
}

const lol::PngImage *Screen::tcPicture(const std::string &key, const lol::PackEntry *entry) {
	std::map<std::string, TcPicture>::iterator it = _tcPictures.find(key);
	if (it != _tcPictures.end()) {
		// The picture is in the cache: it is the picture that the game
		// draws now, so it is the newest one of the cache.
		_tcPictureOrder.splice(_tcPictureOrder.begin(), _tcPictureOrder, it->second.order);
		it->second.order = _tcPictureOrder.begin();
		return &it->second.image;
	}

	// The picture is not in the cache: it is read from the disk of the
	// pack and decoded now.
	lol::PngImage image;
	std::string error;
	if (!_pack.loadPixels(*entry, image, &error)) {
		fprintf(stderr, "PACK: the picture of %s could not be read: %s\n",
		        entry->key().c_str(), error.c_str());
		return nullptr;
	}
	_tcPicturesDecoded++;

	const size_t bytes = image.pixels.size();
	if (bytes > _tcCacheLimit) {
		// The picture is too big for the cache: it is kept for the time
		// of the draw only.
		_tcScratch = image;
		return &_tcScratch;
	}

	// The cache forgets the oldest pictures, until it has room for this
	// one.
	tcCacheTrim(bytes);

	it = _tcPictures.insert(std::make_pair(key, TcPicture())).first;
	it->second.image = image;
	_tcPictureOrder.push_front(key);
	it->second.order = _tcPictureOrder.begin();
	_tcPictureBytes += bytes;
	return &it->second.image;
}

// The picture of the factor 1 of a member of the pack: the picture whose
// colours are the colours of the palette of the scene.
//
// At the scale of 4 the legacy layer of the screen (the page of the indices)
// holds the indices of this picture, and the true colour frame holds the
// picture of the factor 4: the colours of the picture of the factor 4 are the
// colours of the upscale, and they are not the colours of the palette of the
// scene.  The index of such a colour is not found in the palette, and the
// cell of the page keeps the colour that was under it: the black pixels of
// the wave W42.41.
const lol::PngImage *Screen::tcBasePicture(const std::string &key, const lol::PackEntry *entry) {
	const std::string cacheKey = key + ";base";

	std::map<std::string, TcPicture>::iterator it = _tcPictures.find(cacheKey);
	if (it != _tcPictures.end()) {
		// The picture is in the cache: it is the picture that the game
		// draws now, so it is the newest one of the cache.
		_tcPictureOrder.splice(_tcPictureOrder.begin(), _tcPictureOrder, it->second.order);
		it->second.order = _tcPictureOrder.begin();
		return &it->second.image;
	}

	// The picture is not in the cache: it is read from the disk of the
	// pack and decoded now.
	lol::PngImage image;
	std::string error;
	if (!_pack.loadPixelsBase(*entry, image, &error)) {
		fprintf(stderr, "PACK: the picture of %s could not be read: %s\n",
		        entry->key().c_str(), error.c_str());
		return nullptr;
	}
	_tcPicturesDecoded++;

	const size_t bytes = image.pixels.size();
	if (bytes > _tcCacheLimit) {
		// The picture is too big for the cache: it is kept for the time
		// of the draw only.
		_tcScratchBase = image;
		return &_tcScratchBase;
	}

	// The cache forgets the oldest pictures, until it has room for this
	// one.
	tcCacheTrim(bytes);

	it = _tcPictures.insert(std::make_pair(cacheKey, TcPicture())).first;
	it->second.image = image;
	_tcPictureOrder.push_front(cacheKey);
	it->second.order = _tcPictureOrder.begin();
	_tcPictureBytes += bytes;
	return &it->second.image;
}

void Screen::tcCacheTrim(size_t extra) {
	while (_tcPictureBytes + extra > _tcCacheLimit && !_tcPictureOrder.empty()) {
		// The oldest picture of the cache is the one that is forgotten.
		const std::string key = _tcPictureOrder.back();
		std::map<std::string, TcPicture>::iterator it = _tcPictures.find(key);
		if (it != _tcPictures.end()) {
			_tcPictureBytes -= it->second.image.pixels.size();
			_tcPictures.erase(it);
		}
		_tcPictureOrder.pop_back();
	}
}

bool Screen::drawPackFigure(int pageNum, const std::string &member, uint32 frame,
							int x, int y, int w, int h, bool opaque,
							bool skipTransparent,
							const char **why,
							int plotFunc, const uint8 *unkPtr1,
							const uint8 *unkPtr2, const char *srcMember,
							int srcX, int srcY) {
	if (!_trueColour) {
		if (why)
			*why = "the pack is not read";
		return false;
	}

	if (pageNum < 0 || pageNum >= SCREEN_PAGE_NUM) {
		if (why)
			*why = "the page is not there";
		return false;
	}

	// The composite of the scene: the picture of the pack is the picture
	// of the background of the scene, and the frame of the animation is the
	// part of it that the animation covers.
	const std::string source = (srcMember && *srcMember) ? std::string(srcMember) : member;

	const lol::PackEntry *entry = findPackFigure(source, frame);
	if (!entry) {
		if (why)
			*why = "the pack has no figure of it";
		return false;
	}

	const int writerId = tcWriterId(source, frame);

	// The size of the picture of the pack is the size of the frame.
	//
	// The picture of the scale of the content is the picture of the factor
	// 4: it has four times the pixels of the cell.  The member that has no
	// picture of the factor 4 yet is drawn out of the picture of the factor
	// 1: it has one pixel for the cell.
	const int scale = _contentScale;
	const bool hasX4 = (scale > 1 && !entry->pngX4.empty());
	const int picScale = hasX4 ? scale : 1;
	const int picWidth = hasX4 ? (int)entry->widthX4 : (int)entry->width;
	const int picHeight = hasX4 ? (int)entry->heightX4 : (int)entry->height;

	if (srcMember && *srcMember) {
		// The picture is the composite of the scene: the frame of the
		// animation is a part of it.
		if (picWidth < (srcX + w) * picScale || picHeight < (srcY + h) * picScale) {
			if (why)
				*why = "the picture of the composite is too small for the frame";
			return false;
		}
	} else if (picWidth != w * picScale || picHeight != h * picScale) {
		if (why)
			*why = "the size of the figure is not the size of the shape";
		return false;
	}
	// The picture of the pack is decoded once and kept: the animation that
	// is drawn again and again must not decode its picture again.
	const std::string cacheKey = entry->key() + ";" + entry->pak;
	const lol::PngImage *picture = tcPicture(cacheKey, entry);
	if (!picture) {
		return false;
	}

	const lol::PngImage &image = *picture;
	if (srcMember && *srcMember) {
		if (image.width < (srcX + w) * picScale || image.height < (srcY + h) * picScale)
			return false;
	} else if (image.width != w * picScale || image.height != h * picScale)
		return false;

	// The trace of the composite of a scene: the frame of the animation is
	// the part of the composite of the scene that the animation covers,
	// and the picture of the composite is the picture of the background of
	// the scene with the frame of the animation over it.  The frame is
	// read at the place of the animation inside the composite (the wave
	// W42.6), and the scale of the picture is the scale of the manifest.
	if (srcMember && *srcMember && getenv("LOL_TRACE_SCENES"))
		fprintf(stderr, "COMPOSITE: the member %s the frame %d the picture %dx%d the source %d,%d %dx%d the scale %d\n",
		        source.c_str(), (int)frame, (int)image.width, (int)image.height,
		        srcX, srcY, w, h, picScale);

	// The frame of the page: the picture of the pack and the mask of the
	// pixels that it covers.  The pages that share their buffer (the even
	// and the odd ones) share the true colour frame too.
	const int buffer = _pageMapping[pageNum];
	std::vector<uint8> &pixels = _tcPixels[buffer];
	std::vector<uint8> &mask = _tcMask[buffer];
	std::vector<uint8> &indexes = _tcIndex[buffer];
	std::vector<int> &writers = _tcWriter[buffer];
	if (pixels.empty()) {
		pixels.assign(trueColourCells() * tcCellBytes(), 0);
		mask.assign(trueColourCells(), 0);
		indexes.assign(trueColourCells(), 0);
	}
	if (writers.size() < trueColourCells())
		writers.assign(trueColourCells(), -1);

	// The figure is drawn over what the page holds: the block of the cell
	// under it (the picture of the panel of the factor 4, the placeholder
	// of the slot, the figure of the scene drawn before it) is the base of
	// the transparent pixels of the figure.  The clear of the rectangle
	// took the picture of the panel away under the figure, and the
	// transparent pixels of the figure fell back to the indices of the
	// page of 1994 (the report of the operator of the 15th of December: the
	// interface was half of the legacy path and half of the pack).

	// The scale of the picture of the pack: the picture of the factor 4 has
	// four times the pixels of the cell, and the picture of the factor 1
	// (the fallback of the member that has no picture of the factor 4) has
	// one pixel for the cell.
	//
	// The manifest tells the size of the picture of the factor 4, and the
	// picture that is decoded tells its own size: the two tell the scale of
	// the picture together.  The width of the picture alone does not tell
	// it: the picture of the composite of a scene is the picture of the
	// background of the scene, and it is wider than the frame of the
	// animation (the scene of the king, the wave W42.6).  The rule of the
	// width alone took the picture of the factor 4 for the picture of the
	// factor 1, and the frame of the animation was read out of the wrong
	// corner of the composite (the bricks instead of the face, the report
	// of the operator of the 14th of December).
	const int imgScale = (scale > 1 && (int)image.width == picWidth &&
	                      (int)image.height == picHeight)
	                     ? picScale
	                     : 1;
	const size_t blockBytes = tcCellBytes();

	// The picture of the factor 1 of the member: the colours of the palette
	// of the scene.  The index of the colour of the cell and the rules of
	// the draw of 1994 (the index 0, the table of the overlay) are the rules
	// of the picture of the factor 1: the colours of the picture of the
	// factor 4 are the colours of the upscale, and they are not the colours
	// of the palette of the scene, so the index of them is not found and the
	// page keeps the colour that was under the cell (the black pixels of the
	// wave W42.41).
	const lol::PngImage *basePicture = nullptr;
	if (scale > 1 && imgScale > 1) {
		basePicture = tcBasePicture(cacheKey, entry);
		if (basePicture &&
			((int)basePicture->width != (int)image.width / imgScale ||
			 (int)basePicture->height != (int)image.height / imgScale))
			basePicture = nullptr;
	}
	const lol::PngImage &legacyImage = basePicture ? *basePicture : image;
	for (int row = 0; row < h; row++) {
		const int py = y + row;
		if (py < 0 || py >= _screenHeight)
			continue;
		for (int col = 0; col < w; col++) {
			const int px = x + col;
			if (px < 0 || px >= SCREEN_W)
				continue;

			// The page of 8 bit indices holds the index of the colour of
			// every pixel of the figure, the way the path of 1994 holds it.
			// The copy of a page compares the index of the page with the
			// index of the figure, and the figure is lost when the two do
			// not agree.
			uint8 *page = getPagePtr(pageNum);
			const size_t at = (size_t)py * SCREEN_W + px;

			// The block of the cell: the pixels of the cell at the scale of
			// the content.
			uint8 *dst = &pixels[at * blockBytes];

			// The block of the cell under the figure: the figure of the pack
			// is drawn over what the page holds (the picture of the panel of
			// the factor 4, the placeholder of the slot), and the transparent
			// pixels of the figure keep it.
			uint8 underBuf[1024];
			const bool hasUnder = basePicture && !mask.empty() && mask[at] == 2 &&
			                      blockBytes <= sizeof(underBuf) &&
			                      pixels.size() >= (at + 1) * blockBytes;
			if (hasUnder)
				memcpy(underBuf, dst, blockBytes);

			// The index of the colour of the cell and the flag that the
			// picture of the pack wrote the cell.
			int cellIndex = -1;
			bool written = false;

			if (basePicture) {
				// The index of the colour of the cell: the index of the
				// colour of the picture of the factor 1 in the palette of
				// the scene.
				const int lx = srcX + col;
				const int ly = srcY + row;
				if (lx < 0 || ly < 0 || lx >= (int)legacyImage.width ||
					ly >= (int)legacyImage.height)
					continue;
				const uint8 *lsrc = &legacyImage.pixels[((size_t)ly * legacyImage.width + lx) * 4];

				// The block of the cell: the pixels of the picture of the
				// factor 4.  The art goes with its own colour, and its alpha
				// goes with it: the soft edge and the shadow of the upscale
				// are the pixels of the picture whose alpha is between 0 and
				// 255.  The report of the operator of the 15th of December:
				// the bottle of the inventory had the hard shadow of the
				// picture of 1994 instead of the soft shadow of the pack.
				bool hasVisible = false;
				for (int sy = 0; sy < scale; sy++) {
					for (int sx = 0; sx < scale; sx++) {
						const int ix = lx * imgScale + (imgScale == scale ? sx : 0);
						const int iy = ly * imgScale + (imgScale == scale ? sy : 0);
						uint8 *out = dst + ((size_t)sy * scale + sx) * 4;
						if (ix < 0 || iy < 0 || ix >= (int)image.width ||
							iy >= (int)image.height) {
							out[0] = out[1] = out[2] = 0;
							out[3] = 0;
							continue;
						}
						const uint8 *src = &image.pixels[((size_t)iy * image.width + ix) * 4];
						out[0] = src[0];
						out[1] = src[1];
						out[2] = src[2];
						out[3] = src[3];
						if (src[3] != 0)
							hasVisible = true;
					}
				}

				if (hasUnder) {
					// The figure is drawn over the block under it: the alpha of
					// the picture of the pack is mixed with the alpha of the
					// block under it.  The shadow of the icon falls on the
					// placeholder of the slot, and the placeholder stays under
					// the transparent pixels of the icon.
					const int count = scale * scale;
					for (int i = 0; i < count; i++) {
						uint8 *o = dst + (size_t)i * 4;
						const uint8 *u = underBuf + (size_t)i * 4;
						const int sa = o[3];
						const int ua = u[3];
						const int outA = sa + (ua * (255 - sa) + 127) / 255;
						if (outA <= 0) {
							o[0] = o[1] = o[2] = 0;
							o[3] = 0;
							continue;
						}
						for (int c = 0; c < 3; c++) {
							const int wSrc = sa * 255;
							const int wUnd = ua * (255 - sa);
							o[c] = (uint8)((o[c] * wSrc + u[c] * wUnd + outA * 127) / (outA * 255));
						}
						o[3] = (uint8)outA;
					}
				}

				int idx = -1;
				bool cellWritten = false;
				if (lsrc[3] != 255) {
					// The transparent pixel of the picture of the factor 1:
					// the pixel of the index 0 of the figure of 1994.  The
					// picture of the factor 4 can hold a pixel there all the
					// same (the soft shadow of the upscale): the pixels of
					// the block with the alpha draw it, and the page of the
					// index is not written.
					if (!hasVisible) {
						if (hasUnder)
							memcpy(dst, underBuf, blockBytes);
						else
							memset(dst, 0, blockBytes);
						continue;
					}
					if (!skipTransparent) {
						idx = 0;
						cellWritten = true;
					}
				} else {
					const uint32 rgb = ((uint32)lsrc[0] << 16) | ((uint32)lsrc[1] << 8) |
									   (uint32)lsrc[2];
					idx = tcRgbIndexOf(source, rgb);
					if (idx == 0 && !opaque) {
						// The plot of the draw does not write the pixels of
						// the index 0: the page keeps what was under them.
						if (hasUnder)
							memcpy(dst, underBuf, blockBytes);
						else
							memset(dst, 0, blockBytes);
						continue;
					}
					cellWritten = true;
				}

				if (cellWritten) {
					// The table of the transparency of the draw of 1994: it
					// can change the index of the pixel (the plot 1, 4 and 5).
					// The index of the picture is the index of 1994, and the
					// table is applied to it the way the draw of 1994 applies
					// it.
					if (unkPtr1 && idx >= 0 && (plotFunc == 1 || plotFunc == 5)) {
						const uint8 t = unkPtr1[idx];
						if (t != 0xFF) {
							const uint8 dest = page ? page[at] : 0;
							idx = unkPtr2[dest + (t << 8)];
						}
					}
					cellIndex = idx;
				}
				written = true;
			} else {
				memset(dst, 0, blockBytes);
				for (int sy = 0; sy < scale; sy++) {
					for (int sx = 0; sx < scale; sx++) {
						// The pixel of the picture of the pack that goes into this
						// pixel of the block.
						const int ix = (srcX + col) * imgScale + (imgScale == scale ? sx : 0);
						const int iy = (srcY + row) * imgScale + (imgScale == scale ? sy : 0);
						if (ix < 0 || iy < 0 || ix >= (int)image.width || iy >= (int)image.height)
							continue;

						const uint8 *src = &image.pixels[((size_t)iy * image.width + ix) * 4];

						// The index of the colour of the pixel: the picture of the
						// pack holds the colour and not the index, and the index is
						// found with the palette the picture was baked with.
						int idx;
						if (src[3] != 255) {
							// The transparent pixel of the pack: the pixel of the index
							// 0 of the figure of 1994.  The draw of 1994 writes it or
							// does not write it, and the draw of the pack must do the
							// same: the run of the index 0 of a shape is a run of
							// skipped pixels, and the plot 4 and the plot 5 of a WSA
							// write the pixels that are not transparent.
							if (skipTransparent)
								continue;
							// The plot that writes every pixel writes it too, with
							// the colour of the index 0 of the palette of the screen.
							idx = 0;
						} else {
							const uint32 rgb = ((uint32)src[0] << 16) | ((uint32)src[1] << 8) |
											   (uint32)src[2];
							idx = tcRgbIndexOf(source, rgb);
							if (idx == 0 && !opaque)
								// The plot of the draw does not write the pixels of the
								// index 0: the page keeps what was under them.
								continue;
						}

						// The table of the transparency of the draw of 1994: it can
						// change the index of the pixel (the plot 1, 4 and 5).  The
						// index of the picture is the index of 1994, and the table is
						// applied to it the way the draw of 1994 applies it.
						if (unkPtr1 && idx >= 0 && (plotFunc == 1 || plotFunc == 5)) {
							const uint8 t = unkPtr1[idx];
							if (t != 0xFF) {
								const uint8 dest = page ? page[at] : 0;
								idx = unkPtr2[dest + (t << 8)];
							}
						}

						// The colour of the pixel.  The picture of the pack is in
						// true colour: the colour of the picture is the colour of
						// the picture.
						//
						// At the scale of 4 the art goes with its own colour: the
						// colour of the picture of the factor 4 is the colour of the
						// upscale, and the entry of the palette of the screen is not
						// used for it.  The index of the colour is still found and the
						// table of the overlay (the lamp) is still applied to it, so the
						// index of the cell is the index that the lamp names: the lamp
						// for the art of the scale of 4 is a piece of work of its own.
						uint8 *out = dst + ((size_t)sy * scale + sx) * 4;
						out[0] = src[0];
						out[1] = src[1];
						out[2] = src[2];
						out[3] = 255;

						written = true;
						if (cellIndex < 0)
							cellIndex = idx;
					}
				}
			}

			if (!written)
				continue;

			// The index of the colour of the cell: the index of the colour of
			// the figure of the pack.
			if (cellIndex >= 0) {
				indexes[at] = (uint8)cellIndex;
				if (page)
					page[at] = (uint8)cellIndex;
			}

			// The mask of the cell: at the scale of 1 the colour of the cell is
			// the colour of the palette of the screen (the mask is 1), and at
			// the scale of 4 the art goes with its own colour (the mask is 2).
			if (scale > 1)
				mask[at] = 2;
			else
				mask[at] = (cellIndex >= 0) ? 1 : 2;
			writers[at] = writerId;
		}
	}
	// The figure is remembered: the index of the colour of a figure is
	// found in the palette of the scene, and the figures are drawn again
	// when the palette of the scene changes.
	bool known = false;
	for (size_t i = 0; i < _tcFigures.size(); i++) {
		TcFigure &f = _tcFigures[i];
		if (f.pageNum == pageNum && f.x == x && f.y == y && f.w == w && f.h == h) {
			f.member = source;
			f.frame = frame;
			f.opaque = opaque;
			known = true;
			break;
		}
	}
	if (!known) {
		TcFigure f;
		f.pageNum = pageNum;
		f.member = source;
		f.frame = frame;
		f.x = x;
		f.y = y;
		f.w = w;
		f.h = h;
		f.opaque = opaque;
		_tcFigures.push_back(f);
	}

	_tcFiguresDrawn++;
	return true;
}






// The trace of the path of the geometry of the figures of the pack: it is
// asked for with the environment (LOL_GEOM_TRACE), so that the log of a run
// does not grow out of proportion: the figures of the level are drawn at
// every frame.
static bool geometryTraceAsked() {
	static int trace = -1;
	if (trace < 0) {
		const char *env = getenv("LOL_GEOM_TRACE");
		trace = (env && *env && strcmp(env, "0") != 0) ? 1 : 0;
	}
	return trace != 0;
}

// A pixel of the figure of the pack is written when it is not transparent:
// the transparent pixel is the index -1, and the pixel of a figure that
// carries a palette of its own is the index -2 (it is written with the
// colour of the picture of the pack).
//
// The two loops of the margin and of the columns of the figure must not
// take the pixel of the index -2 for a transparent one: the run of the
// transparent pixels of such a pixel is empty (the run array holds the run
// of the transparent pixels only), and the loop would never go on.
static inline bool geoPixelOpaque(int index) {
	return index >= 0 || index == -2;
}

// The pack of the PNGs: the figure of the pack is drawn with the geometry
// of the draw of 1994.
//
// The picture of the pack is the shape as it is in the file, so the
// runtime draws it the way the draw of 1994 draws it: the screen cuts the
// shape, the shape is turned over and it is scaled, and the colours of its
// pixels are the colours of the table of the overlay (the lamp of the
// level).
//
// The colours of the picture of the pack are the colours of the palette of
// the scene, so the index of a pixel of the picture is found by its
// colour.  The table of the overlay is a table of indices: it is applied
// to the index of the pixel.  A colour that the palette of the scene holds
// more than once is the first entry of it: the picture of the pack cannot
// tell the entries of the same colour apart, and the table of the overlay
// is a table of colours, so the colour of the figure is the colour of the
// game of 1994 all the same.

// The draw of 1994 scales the shape column by column and row by row: the
// scale is a counter of 8 bits, every column of the source adds the scale
// to the counter, and every 256 of the counter is a column of the figure.
bool Screen::drawPackFigureGeometry(int pageNum, const std::string &member, uint32 frame,
                                    const PackGeometry &geo, const char **why, int clickValue) {
	if (!_trueColour) {
		if (why)
			*why = "the pack is not read";
		return false;
	}

	if (pageNum < 0 || pageNum >= SCREEN_PAGE_NUM) {
		if (why)
			*why = "the page is not there";
		return false;
	}

	const lol::PackEntry *entry = findPackFigure(member, frame);
	if (!entry) {
		if (why)
			*why = "the pack has no figure of it";
		return false;
	}

	const std::string cacheKey = entry->key() + ";" + entry->pak;
	const lol::PngImage *picture = tcPicture(cacheKey, entry);
	if (!picture) {
		if (why)
			*why = "the picture of the pack could not be read";
		return false;
	}

	const lol::PngImage &image = *picture;

	// The scale of the picture of the pack: the picture of the factor 4 has
	// four times the pixels of the source, and the picture of the factor 1
	// (the fallback of the member that has no picture of the factor 4) has
	// one pixel for the pixel of the source.
	//
	// The manifest tells the size of the picture of the factor 4, and the
	// picture that is decoded tells its own size: the two tell the scale of
	// the picture together.  The width of the picture alone does not tell
	// it: the source of the shape is the content of the shape, and the
	// picture of the pack is the content of the shape with the frame of it
	// cut away.  The rule of the width alone took the picture of the factor
	// 4 for the picture of the factor 1, and the walls of the level were
	// drawn at the scale of 1 (the walls of the level without the upscale,
	// the report of the operator of the 14th of December).
	const int scale = _contentScale;
	const int picWidth = (scale > 1 && entry->widthX4 != 0) ? (int)entry->widthX4
	                                                          : (int)entry->width;
	const int picHeight = (scale > 1 && entry->heightX4 != 0) ? (int)entry->heightX4
	                                                            : (int)entry->height;
	const int imgScale = (scale > 1 && (int)image.width == picWidth &&
	                      (int)image.height == picHeight)
	                     ? scale
	                     : 1;
	const size_t blockBytes = tcCellBytes();

	if (image.width != geo.srcW * imgScale || image.height != geo.srcH * imgScale) {
		if (why)
			*why = "the size of the figure is not the size of the shape";
		return false;
	}

	// The index of the colour of the cell is taken from the picture of the
	// factor 1: the colours of the picture of the factor 4 are the colours
	// of the upscale, and the index of them is not found in the palette of
	// the scene (the wave W42.41).  The block of the cell is taken from the
	// picture of the factor 4: the art goes with its own colour.
	const lol::PngImage *basePicture = nullptr;
	if (scale > 1 && imgScale > 1) {
		basePicture = tcBasePicture(cacheKey, entry);
		if (basePicture &&
			((int)basePicture->width != (int)image.width / imgScale ||
			 (int)basePicture->height != (int)image.height / imgScale))
			basePicture = nullptr;
	}
	const lol::PngImage &indexPicture = basePicture ? *basePicture : image;
	const int indexScale = basePicture ? 1 : imgScale;

	// The index of every pixel of the picture: the colour of the pixel is
	// the colour of the entry of the palette of the scene, and the index of
	// the entry is the index of the pixel.  -1: the pixel is transparent,
	// the shape of 1994 does not write it.  -2: the colour of the pixel is
	// not one of the palette of the scene: the figure carries a palette of
	// its own, and the table of the overlay cannot be applied to it.
	std::vector<int> pixelIndex((size_t)geo.srcW * geo.srcH, -1);
	for (int row = 0; row < geo.srcH; row++) {
		for (int col = 0; col < geo.srcW; col++) {
			// The pixel of the picture that stands for the pixel of the source:
			// the picture of the factor 4 holds four pixels for the pixel of the
			// source.
			const uint8 *src = &indexPicture.pixels[((size_t)(row * indexScale) * indexPicture.width + (col * indexScale)) * 4];
			if (src[3] != 255)
				// The transparent pixel of the pack: the run of the index 0
				// is skipped by the draw of 1994, so the figure of the pack
				// must not write it either.
				continue;
			// The index of the colour of the pixel in the palette of the
			// scene: the figure carries the colour, and the index of the
			// entry of that colour is what the palette of the screen is
			// made of.
			const uint32 rgb = ((uint32)src[0] << 16) | ((uint32)src[1] << 8) |
							(uint32)src[2];
			const int i = tcRgbIndexOf(member, rgb);
			if (i < 0) {
				// The colour of a figure that carries a palette of its own.
				pixelIndex[(size_t)row * geo.srcW + col] = -2;
				continue;
			}
			if (i == 0 && !geo.opaque)
				// The plot of the draw does not write the pixels of the
				// index 0.
				continue;
			// The picture of the pack is baked with the table of the
			// colours of the shape (the table of the monster): the index
			// of the picture is the index of the palette of the screen,
			// and the table of the shape must not be applied to it again.
			// The table of the fading is applied to it, the way the draw
			// of 1994 does it.
			pixelIndex[(size_t)row * geo.srcW + col] = i;
		}
	}

	// The length of the run of the transparent pixels that starts at every
	// pixel of the source: the draw of 1994 takes the pixels of the source
	// run by run.
	std::vector<int> run((size_t)geo.srcW * geo.srcH, 0);
	for (int row = 0; row < geo.srcH; row++) {
		for (int col = 0; col < geo.srcW; col++) {
			if (pixelIndex[(size_t)row * geo.srcW + col] != -1)
				continue;
			int len = 1;
			while (col + len < geo.srcW && pixelIndex[(size_t)row * geo.srcW + col + len] == -1)
				len++;
			run[(size_t)row * geo.srcW + col] = len;
		}
	}

	// The rows of the figure: the rows of the source and the rows of the
	// figure.  The screen cuts the shape at the top: the rows of the
	// source that the cut covers are not drawn.
	std::vector<int> rowSrc((size_t)geo.destH, -1);
	{
		int state = 0;
		int srcRow = 0;
		int cut = geo.cutY;

		while (true) {
			if (srcRow >= geo.srcH) {
				if (why)
					*why = "the shape is cut away";
				return false;
			}
			srcRow++;
			state += geo.scaleH;
			if (state & 0xFF00) {
				const int r = state >> 8;
				state &= 0xFF;
				cut -= r;
				if (cut <= 0) {
					if (cut < 0) {
						srcRow--;
						state += (-cut << 8);
					}
					break;
				}
			}
		}

		int dest = 0;
		while (dest < geo.destH) {
			while (!(state & 0xFF00)) {
				state += geo.scaleH;
				if (!(state & 0xFF00))
					srcRow++;
				if (srcRow >= geo.srcH) {
					if (why)
						*why = "the shape is cut away";
					return false;
				}
			}

			do {
				// The row of the source that fills the row of the figure: the
				// source is over, the row of the figure is empty.
				rowSrc[dest++] = (srcRow < geo.srcH) ? srcRow : -1;
				if (dest >= geo.destH)
					break;
				state -= 0x100;
			} while (state & 0xFF00);

			// The draw of 1994 consumes the row of the source: the row of the
			// source that follows is the row of the source that follows.  The
			// group of the rows of the figure that one row of the source fills
			// is drawn, and the next group is filled by the row of the source
			// that follows it.  The draw that is scaled takes the row of the
			// source in the skip of the scale, and the draw that is not scaled
			// takes it in the draw of the row.
			srcRow++;
		}
	}

	// The shape turned over: the first row of the source is the last row of
	// the figure.
	if (geo.flipY)
		std::reverse(rowSrc.begin(), rowSrc.end());

	// The frame of the page: the picture of the pack and the mask of the
	// pixels that it covers.
	const int buffer = _pageMapping[pageNum];
	std::vector<uint8> &pixels = _tcPixels[buffer];
	std::vector<uint8> &mask = _tcMask[buffer];
	std::vector<uint8> &indexes = _tcIndex[buffer];
	if (pixels.empty()) {
		pixels.assign(trueColourCells() * tcCellBytes(), 0);
		mask.assign(trueColourCells(), 0);
		indexes.assign(trueColourCells(), 0);
	}
	uint8 *page = getPagePtr(pageNum);

	// The figure covers what it writes and nothing else: the draw of 1994
	// keeps what was under the pixels of the index 0 of the shape.

	std::vector<int> colSrc((size_t)geo.destW, -1);

	for (int dest = 0; dest < geo.destH; dest++) {
		const int srcRow = rowSrc[dest];
		if (srcRow < 0)
			continue;

		const int py = geo.destY + dest;
		if (py < 0 || py >= _screenHeight)
			continue;

		// The margin: the columns of the source that the screen cuts on the
		// left.  The draw of 1994 takes the columns of the source run by
		// run: a run that the cut crosses is taken whole.
		int cnt = geo.marginX;
		int col = 0;
		while (cnt > 0 && col < geo.srcW) {
			if (geoPixelOpaque(pixelIndex[(size_t)srcRow * geo.srcW + col])) {
				--cnt;
				++col;
			} else {
				const int len = run[(size_t)srcRow * geo.srcW + col];
				cnt -= len;
				col += len;
			}
		}

		// The counter of the scale of the columns and the place of the
		// figure: a run that the cut crosses moves the figure.
		//
		// The margin of 1994 has two rules, and the draw that is scaled and
		// the draw that is not scaled do not follow the same one.  The draw
		// that is not scaled takes the run whole and moves the figure by the
		// columns of the run that the cut crosses.  The draw that is scaled
		// counts the columns of the source in the scale: the figure moves by
		// the scaled place of the column that follows the cut, less the cut
		// itself.
		int state = geo.stateX;
		int off = 0;
		if (geo.noScale) {
			// The run that the cut crosses is taken whole: the columns of the
			// run that the cut crosses are the columns that the figure moves
			// by, and the run leaves a hole of the same width in the figure.
			off = -cnt;
		} else if (cnt != 0) {
			int i = (geo.marginX - cnt) * geo.scaleW;
			state = i & 0xFF;
			i >>= 8;
			i -= geo.cutX;
			off = i;
		}

		// The columns of the figure: every column of the source adds the
		// scale to the counter, and every 256 of the counter is a column of
		// the figure.
		std::fill(colSrc.begin(), colSrc.end(), -1);
		int dcol = geo.flipX ? (geo.destW - 1 - off) : off;
		const int step = geo.flipX ? -1 : 1;
		int c = col;
		while (dcol >= 0 && dcol < geo.destW && c < geo.srcW) {
			if (geoPixelOpaque(pixelIndex[(size_t)srcRow * geo.srcW + c])) {
				const int s = state + geo.scaleW;
				const int n = s >> 8;
				state = s & 0xFF;
				for (int i = 0; i < n; i++) {
					if (dcol < 0 || dcol >= geo.destW)
						break;
					colSrc[dcol] = c;
					dcol += step;
				}
				c++;
			} else {
				const int len = run[(size_t)srcRow * geo.srcW + c];
				const int s = len * geo.scaleW + state;
				state = s & 0xFF;
				dcol += (s >> 8) * step;
				c += len;
			}
		}

		// The pixels of the figure.
		for (int j = 0; j < geo.destW; j++) {
			const int srcCol = colSrc[j];
			if (srcCol < 0)
				continue;

			const int px = geo.destX + j;
			if (px < 0 || px >= SCREEN_W)
				continue;

			int idx = pixelIndex[(size_t)srcRow * geo.srcW + srcCol];
			if (idx == -1)
				continue;

			const size_t at = (size_t)py * SCREEN_W + px;

			if (clickValue >= 0) {
				// The map of the click: the number of the item lies in the
				// page of the map, and the game finds the item under the
				// pointer by that number.  The picture of the pack is the
				// picture of the item, and every pixel of it that is not
				// transparent is a pixel of the item.  The colour of the
				// pixel is not asked for: the table of the map of the click
				// holds the number of the item under every index of the
				// colours of the figure but the index 0 and the index 255.
				if (page)
					page[at] = (uint8)clickValue;
				continue;
			}

	// The block of the cell: the pixels of the cell at the scale of
	// the content.
	uint8 *dst = &pixels[at * blockBytes];
	memset(dst, 0, blockBytes);

	if (idx == -2) {
		// The colour of a figure that carries a palette of its own:
		// the table of the overlay is a table of the indices of the
		// palette of the scene, and it cannot be applied to it.
		//
		// The block of the cell holds the pixels of the picture of the
		// pack: the picture of the factor 4 holds the colours of the
		// upscale, and the colour of the cell is the colour of the art.
		for (int sy = 0; sy < scale; sy++) {
			for (int sx = 0; sx < scale; sx++) {
				const int ix = srcCol * imgScale +
																(imgScale == scale ? (geo.flipX ? scale - 1 - sx : sx) : 0);
				const int iy = srcRow * imgScale +
																(imgScale == scale ? (geo.flipY ? scale - 1 - sy : sy) : 0);
				if (ix < 0 || iy < 0 || ix >= (int)image.width || iy >= (int)image.height)
						continue;
				const uint8 *src = &image.pixels[((size_t)iy * image.width + ix) * 4];
				uint8 *out = dst + ((size_t)sy * scale + sx) * 4;
				out[0] = src[0];
				out[1] = src[1];
				out[2] = src[2];
				// The alpha of the picture of the pack goes with the pixel:
				// the soft edge of the upscale.
				out[3] = src[3];
			}
		}
		mask[at] = 2;
		continue;
	}

			// The rules of the plot of 1994:
			//  - the plot 0 and the plot 4 write every pixel they get;
			//  - the plot 1, the plot 5, the plot 21 and the plot 37 do not
			//    write the pixel whose index is zero;
			//  - the plot 1, the plot 5, the plot 21 and the plot 37 apply
			//    the table of the fading to the index of the pixel;
			//  - the plot 21, the plot 52 and the plots 16, 20, 48 blend
			//    the colour of the shape with the page under it through the
			//    tables of the transparency (below);
			//  - the plot 37 gives the pixel whose index is 255 the colour of
			//    the background, faded by the table of the fading of the
			//    background.
			// The pixel whose colour is the colour of the background under the
			// figure (the pixel of the index 255 of the plot 33 and the plot 37):
			// the picture of the pack of the factor 4 holds the colour of the
			// shape (for the spot of blood of ICE.SHP it is the flat grey of the
			// index 255), and that colour is not the colour of the pixel of the
			// draw of 1994: the pixel must take the entry of the palette that
			// the table of the background names (the report of the operator of
			// the 18th of December: the spots of blood on the floor of the
			// tower were white at the scale of 4).
			bool backgroundPlot = false;
			if (geo.plotType == 33) {
				// The plot 33 (the spots of blood on the floor): the
				// pixel whose index is 255 takes the fading of the
				// background under the figure, and the other pixels
				// take the fading of the shape.  The pixel is written
				// when its index is not zero.
				if (idx == 255) {
					const uint8 under = page ? page[at] : 0;
					idx = geo.bgTable ? geo.bgTable[under] : under;
					backgroundPlot = true;
				} else {
					if (geo.table && geo.level > 0)
						for (int i = 0; i < geo.level; i++)
							idx = geo.table[idx];
					if (idx == 0)
						continue;
				}
			} else if (geo.plotType == 37 && idx == 255) {
				// The fading of the background: the pixel under the
				// figure is the one of the game of 1994.
				const uint8 under = page ? page[at] : 0;
				idx = geo.bgTable ? geo.bgTable[under] : under;
				backgroundPlot = true;
			} else if (geo.table && geo.level > 0 &&
			           (geo.plotType == 1 || geo.plotType == 5 || geo.plotType == 21 || geo.plotType == 37)) {
				for (int i = 0; i < geo.level; i++)
					idx = geo.table[idx];
			}

			// The shape of 1994 does not write the pixel whose index
			// is zero (the plot 1, the plot 5, the plot 21 and the
			// plot 37).
			if ((geo.plotType == 1 || geo.plotType == 5 || geo.plotType == 21 || geo.plotType == 37) &&
			    idx == 0)
				continue;

	// The plot 16 (the teleporters), the plot 20 (the flying fireball), the
	// plot 21 (the white tower spirits), the plot 48 (the portal) and the
	// plot 52 (the projectiles, the ghosts of the white tower): the tables
	// of the transparency blend the colour of the shape with the colour of
	// the page under it, and the table of the blend gives the entry of the
	// palette of the screen.  The figure of the pack carries the colours of
	// the shape, and the cell of the blend is the colour of that entry (the
	// report of the operator of the 17th of December: the flying fireballs
	// of the spell were not drawn).  The plot 20 and the plot 52 also map
	// through _dsColorTable in the 1994 path (screen.cpp drawShapePlotType20
	// / drawShapePlotType52), but the pack picture is already baked with
	// that table (see the comment at pixelIndex above), so the blend is the
	// only step here.
	bool transparencyBlend = false;
	if ((geo.plotType == 16 || geo.plotType == 20 || geo.plotType == 21 || geo.plotType == 48 || geo.plotType == 52) && _dsTransparencyTable1 && _dsTransparencyTable2) {
		const uint8 tOffs = _dsTransparencyTable1[idx];
		if (!(tOffs & 0x80)) {
			const uint8 under = page ? page[at] : 0;
			idx = _dsTransparencyTable2[(tOffs << 8) | under];
			transparencyBlend = true;
		}
	}

	// The colour of the pixel is the entry of the palette of the
	// screen at its index.  At the scale of 4 the art goes with its own
	// colour: the colour of the picture of the factor 4 is the colour of
	// the upscale, and the entry of the palette of the screen is not used
	// for it.
	for (int sy = 0; sy < scale; sy++) {
		for (int sx = 0; sx < scale; sx++) {
			const int ix = srcCol * imgScale +
												(imgScale == scale ? (geo.flipX ? scale - 1 - sx : sx) : 0);
			const int iy = srcRow * imgScale +
												(imgScale == scale ? (geo.flipY ? scale - 1 - sy : sy) : 0);
			uint8 *out = dst + ((size_t)sy * scale + sx) * 4;
			if (scale > 1 && !transparencyBlend && !backgroundPlot && ix >= 0 && iy >= 0 &&
					ix < (int)image.width && iy < (int)image.height) {
				const uint8 *src = &image.pixels[((size_t)iy * image.width + ix) * 4];
				if (_dsOverlayBlendT > 0) {
					// The overlay of the palette of the interface: the art of
					// the factor 4 takes the blend of the table numerically
					// (the pressed button of the interface is drawn
					// darker, the report of the operator of the 16th of
					// December).
					const int keep = 256 - _dsOverlayBlendT;
					for (int ch = 0; ch < 3; ch++)
						out[ch] = (uint8)((src[ch] * keep + _dsOverlayBlendOp[ch] * _dsOverlayBlendT + 128) >> 8);
				} else {
					out[0] = src[0];
					out[1] = src[1];
					out[2] = src[2];
				}
				// The alpha of the picture of the pack goes with the pixel:
				// the soft edge of the upscale.
				out[3] = src[3];
			} else {
				out[0] = _screenPalette8[idx * 3 + 0];
				out[1] = _screenPalette8[idx * 3 + 1];
				out[2] = _screenPalette8[idx * 3 + 2];
				out[3] = 255;
			}
		}
	}

	indexes[at] = (uint8)idx;
	if (page)
		page[at] = (uint8)idx;
	mask[at] = (scale > 1) ? 2 : 1;
		}
	}

	_tcFiguresDrawn++;
	_tcGeometryDrawn++;
	if (geometryTraceAsked())
		fprintf(stderr, "GEOM: member %s frame %d plot %d src %dx%d dest %dx%d img %d\n",
		        member.c_str(), (int)frame, geo.plotType, geo.srcW, geo.srcH,
		        geo.destW, geo.destH, imgScale);
	return true;
}

size_t Screen::trueColourCells() const {
	// The frame of the true colour path is the frame of the page: the
	// scroll of the scene writes the figures of the pack into the memory
	// of the scroll, and that memory is beyond the visible screen of the
	// page (the scroll of 1994 writes the pixels of the page there too).
	const int bytesPerCell = _internalBytesPerPixel > 0 ? _internalBytesPerPixel : 1;
	return (size_t)(_screenPageSize / bytesPerCell);
}

void Screen::clearTrueColourRect(int pageNum, int x, int y, int w, int h, bool keepArt) {
	// The figures of the pack that the page held under this rectangle are
	// covered by what is written into the page now, so they are not the
	// pixels of the screen any more.
	if (!_trueColour)
		return;

	if (pageNum < 0 || pageNum >= SCREEN_PAGE_NUM)
		return;

	const int buffer = _pageMapping[pageNum];
	std::vector<uint8> &mask = _tcMask[buffer];
	std::vector<int> &writers = _tcWriter[buffer];
	// The art of the cell: the art of the scene (1), the art of the
	// interface (2), the art of the interface that an overlay of the
	// engine covers (3).  The repaint of the interface of 1994 keeps the
	// art of the interface (the ruling of the operator of the 15th of
	// December: the whole graphical interface of the factor of 4 is the
	// art of the pack), and takes the art of the scene away.
	std::vector<uint8> &art = _tcArt[buffer];
	if (mask.empty() && (art.empty() || keepArt))
		return;

	for (int row = 0; row < h; row++) {
		const int py = y + row;
		if (py < 0 || py >= _screenHeight)
			continue;
		for (int col = 0; col < w; col++) {
			const int px = x + col;
			if (px < 0 || px >= SCREEN_W)
				continue;
			const size_t at = (size_t)py * SCREEN_W + px;
			if (!mask.empty())
				mask[at] = 0;
			if (!art.empty()) {
				if (!keepArt || art[at] != 2)
					art[at] = 0;
			}
			if (!writers.empty())
				writers[at] = -1;
		}
	}
}

void Screen::coverTrueColourRect(int pageNum, int x, int y, int w, int h) {
	// The overlay of the engine covers the cells of the true colour frame
	// with the colour of the palette of 1994: the mask 3 is the cell of
	// the colour of the page, and the art of the interface under the
	// overlay stays (the report of the operator of the 15th of December:
	// the menu of the engine had no panel of the pack, and the clear of
	// the art took the panel of the interface away with it).
	if (!_trueColour)
		return;

	if (pageNum < 0 || pageNum >= SCREEN_PAGE_NUM)
		return;

	const int buffer = _pageMapping[pageNum];
	std::vector<uint8> &mask = _tcMask[buffer];
	std::vector<int> &writers = _tcWriter[buffer];
	std::vector<uint8> &art = _tcArt[buffer];

	for (int row = 0; row < h; row++) {
		const int py = y + row;
		if (py < 0 || py >= _screenHeight)
			continue;
		for (int col = 0; col < w; col++) {
			const int px = x + col;
			if (px < 0 || px >= SCREEN_W)
				continue;
			const size_t at = (size_t)py * SCREEN_W + px;
			if (!mask.empty())
				mask[at] = 3;
			if (!art.empty() && art[at] != 0)
				art[at] = 3;
			if (!writers.empty())
				writers[at] = -1;
		}
	}
}

void Screen::noteOverlayBlend(const uint8 *table, const Palette &pal, int opColor, int weight) {
	// The table of the overlay of the palette of the interface: the blend
	// of generateOverlay() is the weight halved over 128 of the colour of
	// the entry with the colour of the operation.
	if (!table)
		return;
	int w = weight > 255 ? 255 : weight;
	OverlayBlend blend;
	blend.table = table;
	blend.t = (w >> 1) * 2;
	for (int ch = 0; ch < 3; ch++)
		blend.op[ch] = (pal[opColor * 3 + ch] * 0xFF) / 0x3F;
	for (size_t i = 0; i < _overlayBlends.size(); i++) {
		if (_overlayBlends[i].table == table) {
			_overlayBlends[i] = blend;
			return;
		}
	}
	_overlayBlends.push_back(blend);
}

void Screen::copyTrueColourPixel(int srcPage, int srcFrom, int dstPage, int dstTo) {
	// The figures of the pack are the pixels of the screen: the scroll of
	// the scene moves the pixels of the page, and the figures move with
	// them.  This is the copy of one pixel of the true colour frame.
	if (!_trueColour)
		return;

	if (srcPage < 0 || srcPage >= SCREEN_PAGE_NUM || dstPage < 0 || dstPage >= SCREEN_PAGE_NUM)
		return;

	const int srcBuffer = _pageMapping[srcPage];
	const int dstBuffer = _pageMapping[dstPage];
	std::vector<uint8> &srcPixels = _tcPixels[srcBuffer];
	std::vector<uint8> &srcMask = _tcMask[srcBuffer];
	std::vector<uint8> &srcIndexes = _tcIndex[srcBuffer];
	std::vector<int> &srcWriters = _tcWriter[srcBuffer];
	std::vector<uint8> &dstPixels = _tcPixels[dstBuffer];
	std::vector<uint8> &dstMask = _tcMask[dstBuffer];
	std::vector<uint8> &dstIndexes = _tcIndex[dstBuffer];
	std::vector<int> &dstWriters = _tcWriter[dstBuffer];
	std::vector<uint8> &srcArt = _tcArt[srcBuffer];
	std::vector<uint8> &dstArt = _tcArt[dstBuffer];
	std::vector<uint8> &srcArtPixels = _tcArtPixels[srcBuffer];
	std::vector<uint8> &dstArtPixels = _tcArtPixels[dstBuffer];
	if (srcMask.empty())
		return;

	// The frame of the destination may be empty: the page that holds the
	// memory of the scroll of the scene holds no figure of the pack, and
	// its frame is made when the scroll writes into it.
	if (dstMask.empty()) {
		dstPixels.assign(trueColourCells() * tcCellBytes(), 0);
		dstMask.assign(trueColourCells(), 0);
		dstIndexes.assign(trueColourCells(), 0);
		dstWriters.assign(trueColourCells(), -1);
	}
	if (dstArt.size() < trueColourCells())
		dstArt.assign(trueColourCells(), 0);
	if (dstArtPixels.size() < trueColourCells() * tcCellBytes())
		dstArtPixels.assign(trueColourCells() * tcCellBytes(), 0);

	if (srcFrom < 0 || srcFrom >= (int)srcMask.size() || dstTo < 0 || dstTo >= (int)dstMask.size())
		return;

	// The cell of the true colour frame holds a block of pixels at the
	// scale of the content: the copy of a cell is the copy of its block.
	const size_t blockBytes = tcCellBytes();
	if (srcPixels.size() >= (size_t)(srcFrom + 1) * blockBytes &&
	    dstPixels.size() >= (size_t)(dstTo + 1) * blockBytes)
		memcpy(&dstPixels[(size_t)dstTo * blockBytes], &srcPixels[(size_t)srcFrom * blockBytes], blockBytes);

	dstMask[dstTo] = srcMask[srcFrom];
	dstIndexes[dstTo] = srcIndexes[srcFrom];

	if (!srcWriters.empty() && !dstWriters.empty() &&
	    (int)srcWriters.size() > srcFrom && (int)dstWriters.size() > dstTo)
		dstWriters[dstTo] = srcWriters[srcFrom];
	if (!srcArt.empty() && !dstArt.empty() && srcFrom < (int)srcArt.size() && dstTo < (int)dstArt.size())
		dstArt[dstTo] = srcArt[srcFrom];
	if (!srcArtPixels.empty() && !dstArtPixels.empty()) {
		const size_t artBlock = tcCellBytes();
		if ((size_t)(srcFrom + 1) * artBlock <= srcArtPixels.size() && (size_t)(dstTo + 1) * artBlock <= dstArtPixels.size())
			memcpy(&dstArtPixels[(size_t)dstTo * artBlock], &srcArtPixels[(size_t)srcFrom * artBlock], artBlock);
	}
}

void Screen::copyTrueColourRow(int srcPage, int srcFrom, int dstPage, int dstTo, int w) {
	for (int i = 0; i < w; i++)
		copyTrueColourPixel(srcPage, srcFrom + i, dstPage, dstTo + i);
}

void Screen::copyTrueColourCells(int srcPage, int dstPage, int srcCell, int dstCell, int count) {
	// The copy of the cells of the true colour frame: the copy of the
	// pixels of 1994 is made word by word, and the true colour frame
	// moves with the words that changed.
	if (!_trueColour)
		return;

	if (srcPage < 0 || srcPage >= SCREEN_PAGE_NUM || dstPage < 0 || dstPage >= SCREEN_PAGE_NUM)
		return;

	const int srcBuffer = _pageMapping[srcPage];
	const int dstBuffer = _pageMapping[dstPage];
	std::vector<uint8> &srcPixels = _tcPixels[srcBuffer];
	std::vector<uint8> &srcMask = _tcMask[srcBuffer];
	std::vector<uint8> &srcIndexes = _tcIndex[srcBuffer];
	std::vector<uint8> &dstPixels = _tcPixels[dstBuffer];
	std::vector<uint8> &dstMask = _tcMask[dstBuffer];
	std::vector<uint8> &dstIndexes = _tcIndex[dstBuffer];
	std::vector<int> &dstWriters = _tcWriter[dstBuffer];
	std::vector<uint8> &srcArt = _tcArt[srcBuffer];
	std::vector<uint8> &dstArt = _tcArt[dstBuffer];
	std::vector<uint8> &srcArtPixels = _tcArtPixels[srcBuffer];
	std::vector<uint8> &dstArtPixels = _tcArtPixels[dstBuffer];
	if (srcMask.empty())
		return;

	// The frame of the destination may be empty: the page that holds the
	// memory of the scroll of the scene holds no figure of the pack, and
	// its frame is made when the scroll writes into it.
	if (dstMask.empty()) {
		dstPixels.assign(trueColourCells() * tcCellBytes(), 0);
		dstMask.assign(trueColourCells(), 0);
		dstIndexes.assign(trueColourCells(), 0);
	}
	if (dstWriters.size() < trueColourCells())
		dstWriters.assign(trueColourCells(), -1);
	if (dstArt.size() < trueColourCells())
		dstArt.assign(trueColourCells(), 0);
	if (dstArtPixels.size() < trueColourCells() * tcCellBytes())
		dstArtPixels.assign(trueColourCells() * tcCellBytes(), 0);

	const uint8 *page = getPagePtr(srcPage);
	const size_t blockBytes = tcCellBytes();

	for (int i = 0; i < count; i++) {
		const int s = srcCell + i;
		const int d = dstCell + i;
		if (s < 0 || s >= (int)srcMask.size() || d < 0 || d >= (int)dstMask.size())
			continue;

		// The text of a cinematic is an overlay over the scene (the card
		// C016): the cells that the glyph of drawCharArt stamped with the
		// writer of the text are the text of the visible page, and the
		// copy of the page of the cinematics carries the scene around it
		// and leaves them alone.  The restore of the next displayText
		// takes the text away (clearTrueColourRect and the copy of the
		// page of the background overwrite the writers), so the stamp is
		// the life of a line of the subtitles.  Without the text of the
		// cinematics drawn (_textWriterId == -1) no cell is ever stamped
		// and the copy stays the same.
		if (_textWriterId >= 0 && dstMask[d] != 0 &&
		    d < (int)dstWriters.size() && dstWriters[d] == _textWriterId)
			continue;

		if (srcPixels.size() >= (size_t)(s + 1) * blockBytes &&
		    dstPixels.size() >= (size_t)(d + 1) * blockBytes)
			memcpy(&dstPixels[(size_t)d * blockBytes], &srcPixels[(size_t)s * blockBytes], blockBytes);

		// The figure that goes with its own colour (the art of the factor
		// 4) is not compared with the page: the index of the page is the
		// index of the colour of the picture of the factor 1, and the colour
		// of the art is the colour of the upscale, which is not an entry of
		// the palette of the scene.  The legacy draw that covers the art
		// forgets it (clearTrueColourRect).
		const uint8 srcMaskValue = srcMask[s];
		const uint8 srcIndexValue = srcIndexes[s];
		const uint8 srcPageValue = page ? page[s] : srcIndexValue;
		const bool stale = (srcMaskValue == 1) && (srcPageValue != srcIndexValue);
		dstMask[d] = stale ? 0 : srcMaskValue;
		dstIndexes[d] = srcIndexValue;
		if (!srcArt.empty() && !dstArt.empty() && s < (int)srcArt.size() && d < (int)dstArt.size())
			dstArt[d] = srcArt[s];
		if (!srcArtPixels.empty() && !dstArtPixels.empty()) {
			const size_t artBlock = tcCellBytes();
			if ((size_t)(s + 1) * artBlock <= srcArtPixels.size() && (size_t)(d + 1) * artBlock <= dstArtPixels.size())
				memcpy(&dstArtPixels[(size_t)d * artBlock], &srcArtPixels[(size_t)s * artBlock], artBlock);
		}
	}
}

// True when the cells of the true colour frame of two pages hold
// different things.
//
// The mask of the cell tells the art that it holds: the mask 0 is the
// layer of the indices alone, the mask 1 is a figure with a palette of
// the scene, and the mask 2 is a figure with a palette of its own (the
// art of the factor of 4).  The index of the cell is the index of the
// colour of the picture of the factor of 1 of the figure.
bool Screen::trueColourCellsDiffer(int srcPage, int dstPage, int cell, int count) {
	if (!_trueColour)
		return false;

	if (srcPage < 0 || srcPage >= SCREEN_PAGE_NUM || dstPage < 0 || dstPage >= SCREEN_PAGE_NUM)
		return false;

	const int srcBuffer = _pageMapping[srcPage];
	const int dstBuffer = _pageMapping[dstPage];
	const std::vector<uint8> &srcMask = _tcMask[srcBuffer];
	const std::vector<uint8> &dstMask = _tcMask[dstBuffer];
	const std::vector<uint8> &srcIndex = _tcIndex[srcBuffer];
	const std::vector<uint8> &dstIndex = _tcIndex[dstBuffer];
	const std::vector<uint8> &srcPixels = _tcPixels[srcBuffer];
	const std::vector<uint8> &dstPixels = _tcPixels[dstBuffer];
	const std::vector<uint8> &srcArt = _tcArt[srcBuffer];
	const std::vector<uint8> &dstArt = _tcArt[dstBuffer];
	const std::vector<uint8> &srcArtPixels = _tcArtPixels[srcBuffer];
	const std::vector<uint8> &dstArtPixels = _tcArtPixels[dstBuffer];

	if (srcMask.empty() || dstMask.empty())
		return false;

	if ((int)srcMask.size() < cell + count || (int)dstMask.size() < cell + count)
		return false;

	// The block of the cell: the pixels of the picture of the factor of 4
	// that the cell holds.
	const size_t blockBytes = tcCellBytes();

	for (int i = 0; i < count; i++) {
		if (srcMask[cell + i] != dstMask[cell + i])
			return true;

		if (!srcIndex.empty() && !dstIndex.empty() &&
		    srcIndex[cell + i] != dstIndex[cell + i])
			return true;
		if (!srcArt.empty() && !dstArt.empty() && (size_t)(cell + i) < srcArt.size() && (size_t)(cell + i) < dstArt.size() &&
		    srcArt[cell + i] != dstArt[cell + i])
			return true;
		if (!srcArtPixels.empty() && !dstArtPixels.empty() && srcMask[cell + i] != 0 && dstMask[cell + i] != 0) {
			const size_t artAt = (size_t)(cell + i) * tcCellBytes();
			if (artAt + tcCellBytes() <= srcArtPixels.size() && artAt + tcCellBytes() <= dstArtPixels.size() &&
			    memcmp(&srcArtPixels[artAt], &dstArtPixels[artAt], tcCellBytes()) != 0)
				return true;
		}

		// The mask and the index tell what the cell holds, and two cells
		// can hold two different pictures with the same mask and the same
		// index: the background of the screen is drawn on its own page, and
		// the art of it must reach the visible page even when the index of
		// the cell did not change (the report of the operator of the 15th of
		// December: the intro and the prologue were half of the scale of 4
		// and half of the scale of 1).
		if (srcMask[cell + i] != 0 && !srcPixels.empty() && !dstPixels.empty()) {
			const size_t at = (size_t)(cell + i) * blockBytes;
			if (at + blockBytes <= srcPixels.size() && at + blockBytes <= dstPixels.size()) {
				if (memcmp(&srcPixels[at], &dstPixels[at], blockBytes) != 0)
					return true;
			}
		}
	}

	return false;
}

void Screen::repeatTrueColourPixel(int srcPage, int srcFrom, int dstPage, int dstTo, int count) {
	for (int i = 0; i < count; i++)
		copyTrueColourPixel(srcPage, srcFrom, dstPage, dstTo + i);
}

void Screen::zoomTrueColourRegion(int srcPage, int x1, int y1, int w1, int h1,
                                  int dstPage, int x2, int y2, int w2, int h2) {
	// The zoom of the scene stretches a picture of the pack into a run of
	// cells, and the art of the factor of 4 is stretched with it: the
	// pixels of the art are scaled, and not the cells of the game.
	if (!_trueColour)
		return;

	if (w1 <= 0 || h1 <= 0 || w2 <= 0 || h2 <= 0)
		return;

	if (srcPage < 0 || srcPage >= SCREEN_PAGE_NUM || dstPage < 0 || dstPage >= SCREEN_PAGE_NUM)
		return;

	const int srcBuffer = _pageMapping[srcPage];
	const int dstBuffer = _pageMapping[dstPage];
	std::vector<uint8> &srcPixels = _tcPixels[srcBuffer];
	std::vector<uint8> &srcMask = _tcMask[srcBuffer];
	std::vector<uint8> &srcIndex = _tcIndex[srcBuffer];
	std::vector<uint8> &srcArt = _tcArt[srcBuffer];
	std::vector<int> &srcWriter = _tcWriter[srcBuffer];
	std::vector<uint8> &srcArtPixels = _tcArtPixels[srcBuffer];
	std::vector<uint8> &dstArtPixels = _tcArtPixels[dstBuffer];
	if (srcMask.empty())
		return;

	std::vector<uint8> &dstPixels = _tcPixels[dstBuffer];
	std::vector<uint8> &dstMask = _tcMask[dstBuffer];
	std::vector<uint8> &dstIndex = _tcIndex[dstBuffer];
	std::vector<uint8> &dstArt = _tcArt[dstBuffer];
	std::vector<int> &dstWriter = _tcWriter[dstBuffer];
	if (dstMask.empty()) {
		dstPixels.assign(trueColourCells() * tcCellBytes(), 0);
		dstMask.assign(trueColourCells(), 0);
		dstIndex.assign(trueColourCells(), 0);
		dstArt.assign(trueColourCells(), 0);
		dstArtPixels.assign(trueColourCells() * tcCellBytes(), 0);
		dstWriter.assign(trueColourCells(), -1);
	}

	const int scale = _contentScale > 0 ? _contentScale : 1;
	const size_t blockBytes = tcCellBytes();

	for (int row = 0; row < h2; row++) {
		const int dy = y2 + row;
		if (dy < 0 || dy >= _screenHeight)
			continue;
		for (int col = 0; col < w2; col++) {
			const int dx = x2 + col;
			if (dx < 0 || dx >= SCREEN_W)
				continue;

			// The cell of the source of the block of the cell of the
			// destination: the pixels of the block are scaled with the
			// cell, and the cell of the source is the cell that the
			// first pixel of the block comes from.
			const int srcPixX0 = x1 * scale + ((dx * scale - x2 * scale) * w1) / w2;
			const int srcPixY0 = y1 * scale + ((dy * scale - y2 * scale) * h1) / h2;
			const int srcCellX = srcPixX0 / scale;
			const int srcCellY = srcPixY0 / scale;
			if (srcCellX < 0 || srcCellX >= SCREEN_W || srcCellY < 0 || srcCellY >= _screenHeight)
				continue;
			const size_t srcCell = (size_t)srcCellY * SCREEN_W + srcCellX;
			const size_t dstCell = (size_t)dy * SCREEN_W + dx;

			// The block of the cell: the pixels of the picture of the
			// factor of 4 are scaled with the cell.
			for (int sy = 0; sy < scale; sy++) {
				const int destPixY = dy * scale + sy;
				const int srcPixY = y1 * scale + ((destPixY - y2 * scale) * h1) / h2;
				const int cellY = srcPixY / scale;
				const int subY = srcPixY % scale;
				if (cellY < 0 || cellY >= _screenHeight)
					continue;
				for (int sx = 0; sx < scale; sx++) {
					const int destPixX = dx * scale + sx;
					const int srcPixX = x1 * scale + ((destPixX - x2 * scale) * w1) / w2;
					const int cellX = srcPixX / scale;
					const int subX = srcPixX % scale;
					if (cellX < 0 || cellX >= SCREEN_W)
						continue;
					const size_t from = ((size_t)cellY * SCREEN_W + cellX) * blockBytes +
					                    ((size_t)subY * scale + subX) * 4;
					const size_t to = dstCell * blockBytes + ((size_t)sy * scale + sx) * 4;
					if (from + 4 <= srcPixels.size() && to + 4 <= dstPixels.size())
						memcpy(&dstPixels[to], &srcPixels[from], 4);
						if (!srcArtPixels.empty() && !dstArtPixels.empty() &&
						    from + 4 <= srcArtPixels.size() && to + 4 <= dstArtPixels.size())
							memcpy(&dstArtPixels[to], &srcArtPixels[from], 4);
				}
			}

			// The cell holds the art: the mask and the index of the
			// colour go with it.
			dstMask[dstCell] = srcMask[srcCell];
			if (!srcIndex.empty() && !dstIndex.empty())
				dstIndex[dstCell] = srcIndex[srcCell];
			if (!srcArt.empty() && !dstArt.empty())
				dstArt[dstCell] = srcArt[srcCell];
			if (!srcWriter.empty() && !dstWriter.empty())
				dstWriter[dstCell] = srcWriter[srcCell];
		}
	}
}

void Screen::censusPackRefusal(const char *why) {
	if (!why)
		return;
	
	_packCensus[why]++;
	}

void Screen::clearTrueColour(int pageNum) {
	if (!_trueColour)
		return;

	if (pageNum < 0 || pageNum >= SCREEN_PAGE_NUM)
		return;

	const int buffer = _pageMapping[pageNum];
	std::fill(_tcPixels[buffer].begin(), _tcPixels[buffer].end(), 0);
	std::fill(_tcMask[buffer].begin(), _tcMask[buffer].end(), 0);
	std::fill(_tcIndex[buffer].begin(), _tcIndex[buffer].end(), 0);
	std::fill(_tcWriter[buffer].begin(), _tcWriter[buffer].end(), -1);
	// The art of the room (the ground of the location and the panels of
	// the walls) is a part of the frame of the true colour too.
	std::fill(_tcArt[buffer].begin(), _tcArt[buffer].end(), 0);
	if (!_tcArtPixels[buffer].empty())
		std::fill(_tcArtPixels[buffer].begin(), _tcArtPixels[buffer].end(), 0);
}

void Screen::copyTrueColour(int srcPage, int dstPage, int x1, int y1, int x2, int y2,
                            int w, int h, bool transparent) {
	if (!_trueColour)
		return;

	if (getenv("LOL_TRACE_DRAW"))
		fprintf(stderr, "COPY: src %d dst %d (%d,%d)->(%d,%d) %dx%d transparent %d\n",
		        srcPage, dstPage, x1, y1, x2, y2, w, h, transparent ? 1 : 0);

	if (srcPage < 0 || srcPage >= SCREEN_PAGE_NUM || dstPage < 0 || dstPage >= SCREEN_PAGE_NUM)
		return;

	const int srcBuffer = _pageMapping[srcPage];
	const int dstBuffer = _pageMapping[dstPage];
	std::vector<uint8> &srcPixels = _tcPixels[srcBuffer];
	std::vector<uint8> &srcMask = _tcMask[srcBuffer];
	std::vector<uint8> &srcIndexes = _tcIndex[srcBuffer];
	std::vector<uint8> &dstPixels = _tcPixels[dstBuffer];
	std::vector<uint8> &dstMask = _tcMask[dstBuffer];
	std::vector<uint8> &dstIndexes = _tcIndex[dstBuffer];
	std::vector<int> &srcWriters = _tcWriter[srcBuffer];
	std::vector<int> &dstWriters = _tcWriter[dstBuffer];
	std::vector<uint8> &srcArt = _tcArt[srcBuffer];
	std::vector<uint8> &dstArt = _tcArt[dstBuffer];
	std::vector<uint8> &srcArtPixels = _tcArtPixels[srcBuffer];
	std::vector<uint8> &dstArtPixels = _tcArtPixels[dstBuffer];
	if (dstPixels.empty()) {
		dstPixels.assign(trueColourCells() * tcCellBytes(), 0);
		dstMask.assign(trueColourCells(), 0);
		dstIndexes.assign(trueColourCells(), 0);
	}
	if (dstWriters.size() < trueColourCells())
		dstWriters.assign(trueColourCells(), -1);

	if (dstArt.size() < trueColourCells())
		dstArt.assign(trueColourCells(), 0);
	if (dstArtPixels.size() < trueColourCells() * tcCellBytes())
		dstArtPixels.assign(trueColourCells() * tcCellBytes(), 0);
	// The source holds no figure of the pack: the copy covers the figures
	// that the destination held, so they are gone.
	if (srcPixels.empty()) {
		clearTrueColourRect(dstPage, x2, y2, w, h);
		return;
	}

	const uint8 *page = getPagePtr(srcPage);

	for (int row = 0; row < h; row++) {
		const int sy = y1 + row;
		const int dy = y2 + row;
		if (sy < 0 || sy >= _screenHeight || dy < 0 || dy >= _screenHeight)
			continue;
		for (int col = 0; col < w; col++) {
			const int sx = x1 + col;
			const int dx = x2 + col;
			if (sx < 0 || sx >= SCREEN_W || dx < 0 || dx >= SCREEN_W)
				continue;

			// The transparent pixel of the source keeps the pixel of the
			// destination, as the copy of the page of indices does.
			if (transparent && page[(size_t)sy * SCREEN_W + sx] == 0)
				continue;

			// The cell holds a block of pixels at the scale of the content:
			// the copy of the cell is the copy of its block.
			const size_t blockBytes = tcCellBytes();
			const size_t srcIndex = ((size_t)sy * SCREEN_W + sx) * blockBytes;
			const size_t dstIndex = ((size_t)dy * SCREEN_W + dx) * blockBytes;
			memcpy(&dstPixels[dstIndex], &srcPixels[srcIndex], blockBytes);

			// The mask of the figures of the pack must follow the page
			// of 8 bit indices of the source.  Where the source holds
			// a figure of the pack, the page of the source holds the
			// index of the colour of that figure: the draw of the
			// figure writes the index into the page as well.  When the
			// two do not agree, the page of the source was written
			// after the figure was drawn - the figure is stale, and the
			// page is the truth.  The mask of the destination must be
			// cleared there, or the stale figure is seen over the
			// colour that the copy of the indices has put there.
			const uint8 srcMaskValue = srcMask[(size_t)sy * SCREEN_W + sx];
			const uint8 srcIndexValue = srcIndexes[(size_t)sy * SCREEN_W + sx];
			const uint8 srcPageValue = page[(size_t)sy * SCREEN_W + sx];
			// The figure that goes with its own colour (the art of the factor
			// 4) is not compared with the page: the index of the page is the
			// index of the colour of the picture of the factor 1, and the
			// colour of the art is the colour of the upscale, which is not an
			// entry of the palette of the scene.  The legacy draw that covers
			// the art forgets it (clearTrueColourRect).
			const bool stale = (srcMaskValue == 1) && (srcPageValue != srcIndexValue);
			if (stale)
				dstMask[(size_t)dy * SCREEN_W + dx] = 0;
			else
				dstMask[(size_t)dy * SCREEN_W + dx] = srcMaskValue;
			dstIndexes[(size_t)dy * SCREEN_W + dx] = srcIndexes[(size_t)sy * SCREEN_W + sx];
			if (!srcWriters.empty() && !dstWriters.empty())
				dstWriters[(size_t)dy * SCREEN_W + dx] = srcWriters[(size_t)sy * SCREEN_W + sx];
			if (!srcArt.empty() && !dstArt.empty() && (size_t)(sy * SCREEN_W + sx) < srcArt.size())
				dstArt[(size_t)dy * SCREEN_W + dx] = srcArt[(size_t)sy * SCREEN_W + sx];
			if (!srcArtPixels.empty() && !dstArtPixels.empty()) {
				const size_t artBlock = tcCellBytes();
				const size_t srcArtAt = ((size_t)sy * SCREEN_W + sx) * artBlock;
				const size_t dstArtAt = ((size_t)dy * SCREEN_W + dx) * artBlock;
				if (srcArtAt + artBlock <= srcArtPixels.size() && dstArtAt + artBlock <= dstArtPixels.size())
					memcpy(&dstArtPixels[dstArtAt], &srcArtPixels[srcArtAt], artBlock);
			}
		}
	}
}

// True when the palette is the black: the fade to the black and the fade
// from the black are told by it.
static bool paletteIsBlack(const Palette &pal) {
	for (int i = 0; i < pal.getNumColors() * 3; i++)
		if (pal[i] != 0)
			return false;
	return true;
}

void Screen::presentTrueColour() {
	// The lamp of the acceptance: the environment lights the lamp with the
	// factor F (LOL_LAMP_FACTOR), so the acceptance can measure the lamp on
	// the art of the factor 4 without the lantern of the level.  The lamp is
	// lit once, when the art of the factor 4 is on the screen, and the palette
	// of the lamp is the palette of the screen scaled by the factor, the way
	// the lamp of the level scales it.
	if (!_tcLampAcceptanceDone) {
		const char *env = getenv("LOL_LAMP_FACTOR");
		if (env && *env && tcArtOnScreen() && !paletteIsBlack(*_screenPalette)) {
			_tcLampAcceptanceDone = true;
			const int factor = atoi(env);
			fprintf(stderr, "LAMP: acceptance factor %d\n", factor);
			Palette &pal = getPalette(1);
			pal.copy(getPalette(0));
			for (int i = 0; i < pal.getNumColors() * 3; i++)
				pal[i] = (uint8)((pal[i] * factor) >> 8);
			setLampFactor(factor);
			fadePalette(pal, 5, 0);
			setLampFactor(256);
		}
	}

	// The frame of the true colour path is put on the surface of the host
	// and the screen is presented.  The flags of the update are not
	// touched: the 8 bit path does the same in the fade of the palette
	// (it presents the screen and leaves the flag of the palette), and the
	// counter of the frames of the host must count the same moments in the
	// two paths, or the same frame limit is not the same moment of the
	// game.
	if (getPagePtr(0) == nullptr)
		return;

	// host that the cell of the trace wrote.

	// screen and of the true colour frame that goes with it.  The trace is
	// written when the state changes, so the file holds the last state of
	// the run.

	// The frame of the true colour path is as big as the scale of the
	// content asks: at the scale of 4 the frame of the host is 1664x936.
	// The frame is the frame of the wide field (wave W42.55): the field of
	// the game, the stone band above and below it and the panel of the atlas
	// on the right of it.
	const int frameWidth = fieldWidth() * _contentScale;
	const int frameRows = frameHeight() * _contentScale;
	if ((int)_tcSurface.size() < frameWidth * frameRows * 4)
		_tcSurface.assign((size_t)frameWidth * frameRows * 4, 0);
	if ((int)_tcSurface.size() != frameWidth * frameRows * 4)
		_tcSurface.resize((size_t)frameWidth * frameRows * 4);
	composeFrame(_tcSurface.data(), frameWidth * 4);
	composeTrueColour(_tcSurface.data() +
	                  ((size_t)(frameTop() * _contentScale) * frameWidth +
	                   (size_t)frameLeft() * _contentScale) * 4,
	                  frameWidth * 4);

	// The overlay of the frame (waves W42.56, W42.57): the panel of the atlas
	// and the panel of the backpack over the composed frame of the field.
	composeOverlay(_tcSurface.data(), frameWidth * 4);

	// The acceptance of the art of the factor 4 under the fade: the art
	// must go to the black with the fade to the black, and it must come
	// back from the black with the fade from the black.
	if (_tcFadeNum > 0)
		artFadeAcceptance(_tcFadeSeq, _tcFadeStep, _tcFadeNum, _tcFadeStep, _tcFadeNum,
		                   _tcSurface.data(), frameWidth * 4);

	// host after the composition.

	// The dump of the region is the state of the frame that is presented
	// The ice blue of the freeze of the swamp (the wave W42.77): the frame
	// of the true colour path does not take its colours from the entries of
	// the palette of the screen, so the swap of the palette of 1994 for the
	// ice palette does not turn it blue.  The frame is moved to the ice blue
	// numerically: the colour goes to (0, v, 2v), v the average of the three
	// channels, by the share of the tint.
	if (_tcFreezeTint > 0) {
		const int k = _tcFreezeTint;
		const int keep = 256 - k;
		for (int y = 0; y < frameRows; y++) {
			uint8 *out = _tcSurface.data() + (size_t)y * (size_t)frameWidth * 4;
			for (int x = 0; x < frameWidth; x++, out += 4) {
				const int v = (out[0] + out[1] + out[2]) / 3;
				int tb = v * 2;
				if (tb > 255)
					tb = 255;
				out[0] = (uint8)((out[0] * keep) >> 8);
				out[1] = (uint8)((out[1] * keep + v * k) >> 8);
				out[2] = (uint8)((out[2] * keep + tb * k) >> 8);
			}
		}
	}

	// (the fade has its own frames, and they are not the frame of the
	// screen).
	dumpTrueColourRegion(_tcSurface.data());
	_host->copyRectToScreen(_tcSurface.data(), frameWidth * 4, 0,
	                        _wideField ? 0 : _yTransOffs * _contentScale,
	                        frameWidth,
	                        _wideField ? frameRows : (_screenHeight - _yTransOffs) * _contentScale);
	updateBackendScreen(true);
}

// The 6 bit form of a colour of 8 bits: the expansion of the port is
// (v * 255) / 63, and every value of 6 bits has its own value of 8 bits.
static int sixBitOf(int value8) {
	static int table[256];
	static bool ready = false;
	if (!ready) {
		for (int v = 0; v < 256; v++)
			table[v] = 0;
		for (int v6 = 0; v6 < 64; v6++)
			table[(v6 * 255) / 63] = v6;
		for (int v = 0; v < 256; v++) {
			if (table[v] == 0 && (v * 63 + 127) / 255 != 0) {
				// the colour is not one of the expansion: the nearest
				int best = 0;
				int bestDist = 1000;
				for (int v6 = 0; v6 < 64; v6++) {
					const int dist = ABS((v6 * 255) / 63 - v);
					if (dist < bestDist) {
						bestDist = dist;
						best = v6;
					}
				}
				table[v] = best;
			}
		}
		ready = true;
	}
	return table[value8 & 0xFF];
}

// One channel of a figure of the pack under the ramp of the fade of the
// frame: the channel moves from the colour of the figure towards the end of
// the ramp (the black for a fade out, the colour of the figure for a fade
// in) by the step of the fade.
static int rampFigure(int value8, int offset6, int dir) {
	int v6 = sixBitOf(value8);
	if (dir > 0) {
		if (v6 > offset6)
			v6 = offset6;
	} else {
		v6 -= offset6;
		if (v6 < 0)
			v6 = 0;
	}
	return (v6 * 255) / 63;
}

// The hash of a palette, in the 8 bit form the host gets: the same hash
// the publication of the palette carries.
static uint32 paletteHash(const Palette &pal) {
	uint32 hash = 0x811c9dc5;
	for (int i = 0; i < pal.getNumColors() * 3; i++) {
		hash ^= (uint8)((pal[i] * 0xFF) / 0x3F);
		hash *= 0x01000193;
	}
	return hash;
}

// One channel of the frame under the fade of the true colour path: the
// channel moves from the colour of the source palette of the fade to the
// colour of the target palette by the share of the fade that is done.
static inline uint8 mixChannel(int src, int tgt, int num, int den) {
	int value = src + ((tgt - src) * num) / den;
	if (value < 0)
		value = 0;
	else if (value > 255)
		value = 255;
	return (uint8)value;
}

// The map from the colour of the base palette of the scene to the index
// of its entry.
//
// The figures of the pack carry the colour of the entry of the palette
// of the scene that they were baked with, and not the index of the entry:
// the index is found by the colour.  A colour that is in the palette of the
// scene more than once is the first entry of it: the figures of the pack
// cannot tell the entries of the same colour apart.
//
// The palette is the one the figures of the pack were baked with: it is the
// palette of the scene the pack key was found with.

// The index of the entry of the base palette of the scene that has this
// colour, or -1 when the colour is not one of the palette of the scene (the
// colour of a figure that carries a palette of its own).


// The map from the colour of the base palette of the scene to the index
// of its entry.
//
// The figures of the pack carry the colour of the entry of the palette of
// the scene, and not the index of the entry: the index is found by the
// colour.  A colour that is in the palette of the scene more than once is
// the first entry of it: the figures of the pack cannot tell the entries
// of the same colour apart.
void Screen::buildSceneIndex(const uint8 *palette8) {
	_tcSceneIndex.clear();

	for (int i = 0; i < 256; i++) {
		const uint32 rgb = ((uint32)palette8[i * 3 + 0] << 16) |
						((uint32)palette8[i * 3 + 1] << 8) |
						(uint32)palette8[i * 3 + 2];
		if (_tcSceneIndex.find(rgb) == _tcSceneIndex.end())
			_tcSceneIndex[rgb] = i;
	}
}

// The index of the entry of the base palette of the scene that has this
// colour, or -1 when the colour is not one of the palette of the scene (the
// colour of a figure that carries a palette of its own).
int Screen::tcRgbIndexOf(const std::string &member, uint32 rgb) const {
	// The picture of the pack holds the colour of its pixels and not the
	// index of the palette of the screen.  The index is found with the
	// palette the picture was baked with: the index of the colour is the
	// index of the pixel of the figure of 1994.
	const int index = _pack.paletteIndex(member, rgb, packContainer(member));
	if (index >= 0)
		return index;

	// The member has no palette in the pack: the palette of the scene is
	// the fallback.
	std::map<uint32, int>::const_iterator it = _tcSceneIndex.find(rgb);
	if (it == _tcSceneIndex.end())
		return -1;

	return it->second;
}

// The art of the factor 4 does not go through the entries of the palette
// of the screen: the colours of the picture of the factor 4 are the
// colours of the upscale.  The fade and the lamp are applied to it
// numerically: the art is scaled by the factor of the lamp, and the fade
// takes it to the black and brings it back from it.
//
// The factors are in the 256ths of the colour.
void Screen::resetArtFadeFactors() {
	for (int ch = 0; ch < 3; ch++) {
		_tcArtSrcMul[ch] = 256;
		_tcArtTgtMul[ch] = 256;
	}
}

// True when the art of the factor 4 is on the screen: the mask of the
// cell is 2 when the figure of the pack carries its own colour (the art of
// the factor 4).
bool Screen::tcArtOnScreen() const {
	const std::vector<uint8> &mask = _tcMask[0];
	for (size_t i = 0; i < mask.size(); i++)
		if (mask[i] == 2)
			return true;
	return false;
}

void Screen::setLampFactor(int factor) {
	if (factor < 0)
		factor = 0;
	else if (factor > 256)
		factor = 256;
	_tcLampFactor = factor;
}

void Screen::setFreezeTint(int strength) {
	if (strength < 0)
		strength = 0;
	else if (strength > 256)
		strength = 256;
	_tcFreezeTint = strength;
}

// The acceptance of the art of the factor 4 under the fade: the brightness
// of the pixels of the art that the frame carries is measured and written.
//
// The art of the factor 4 must go to the black with the fade to the black,
// and it must come back from the black with the fade from the black, with
// the share of the fade that the layer of the indices takes.  The measure
// is written when the environment asks for it (LOL_ART_FADE): a run of a
// level has many fades, and the log of a run must not grow out of
// proportion.
void Screen::artFadeAcceptance(uint32 seq, int step, int num, int mixNum, int mixDen,
                                const uint8 *surface, int pitch) {
	const char *env = getenv("LOL_ART_FADE");
	if (!env || !*env)
		return;

	const std::vector<uint8> &mask = _tcMask[0];
	const std::vector<uint8> &pixels = _tcPixels[0];
	if (mask.empty() || pixels.empty() || !surface || pitch <= 0)
		return;
	if ((size_t)pitch * frameHeight() * _contentScale > _tcSurface.size())
		return;

	const int scale = _contentScale;
	const size_t blockBytes = tcCellBytes();
	long sum = 0;
	int maxValue = 0;
	int cells = 0;
	int artPixels = 0;

	for (int y = 0; y < _screenHeight; y++) {
		for (int x = 0; x < SCREEN_W; x++) {
			const size_t index = (size_t)y * SCREEN_W + x;
			if (mask[index] != 2)
				// The cell is not a cell of the art of the factor 4.
				continue;
			cells++;
			const uint8 *src = &pixels[index * blockBytes];
			for (int sy = 0; sy < scale; sy++) {
				for (int sx = 0; sx < scale; sx++) {
					const uint8 *px = &src[((size_t)sy * scale + sx) * 4];
					if (px[3] != 255)
						// The transparent pixel of the picture of the pack
						// is not a pixel of the art.
						continue;
					const uint8 *out = surface + ((size_t)((y + frameTop()) * scale + sy)) * pitch +
					                   ((size_t)((x + frameLeft()) * scale + sx)) * 4;
					const int value = (out[0] + out[1] + out[2]) / 3;
					sum += value;
					if (value > maxValue)
						maxValue = value;
					artPixels++;
				}
			}
		}
	}

	fprintf(stderr, "ARTFADE: seq=%u step=%d of %d mix=%d/%d cells=%d pix=%d sum=%ld max=%d\n",
	        seq, step, num, mixNum, mixDen, cells, artPixels, sum, maxValue);
}

// One channel of the art of the factor 4 under the fade and the lamp: the
// channel moves from the colour of the art towards the colour the fade
// goes to, by the share of the fade that is done.
static inline uint8 mixArt(int value8, int srcMul, int tgtMul, int num, int den) {
	const int src = (value8 * srcMul) / 256;
	const int tgt = (value8 * tgtMul) / 256;
	return mixChannel(src, tgt, num, den);
}

void Screen::composeTrueColour(uint8 *dst, int pitch) {
	const uint8 *page = getPagePtr(0);
	const std::vector<uint8> &pixels = _tcPixels[0];
	const std::vector<uint8> &mask = _tcMask[0];
	// The art of the room: the ground of the location and the panels of the
	// walls.  It is the base of the transparent pixels of the figures of the
	// pack that stand on the wall.
	const std::vector<uint8> &art = _tcArt[0];
	const std::vector<uint8> &artPixels = _tcArtPixels[0];

	// The palette the frame is composed with: the palette of the screen.
	// In the fade of the true colour path the palette of the screen is
	// NOT ramped: the frame is mixed, per pixel, between the frame of
	// the source palette of the fade and the frame of its target
	// palette.
	const uint8 *srcPal = _screenPalette8;
	const uint8 *tgtPal = _screenPalette8;
	int mixNum = 1;
	int mixDen = 1;
	if (_tcFadeNum > 0) {
		srcPal = _tcFadeSrcPal8;
		tgtPal = _tcFadeTgtPal8;
		mixNum = _tcFadeStep;
		mixDen = _tcFadeNum;
	}

	// The scale of the content: the cell of the game is a block of scale
	// x scale pixels of the frame of the host.  At the scale of 1 the
	// block is one pixel, and the frame of the host is 320x200.
	const int scale = _contentScale;
	const size_t blockBytes = tcCellBytes();

	for (int y = 0; y < _screenHeight; y++) {
		for (int x = 0; x < SCREEN_W; x++) {
			const size_t index = (size_t)y * SCREEN_W + x;

			// The colour of the cell: the entry of the palette of the scene
			// that the page holds (the background of the game of 1994 and its
			// interface).
			const uint8 color = page[index];
			uint8 cellColor[3];
			cellColor[0] = mixChannel(srcPal[color * 3 + 0], tgtPal[color * 3 + 0], mixNum, mixDen);
			cellColor[1] = mixChannel(srcPal[color * 3 + 1], tgtPal[color * 3 + 1], mixNum, mixDen);
			cellColor[2] = mixChannel(srcPal[color * 3 + 2], tgtPal[color * 3 + 2], mixNum, mixDen);

			// The block of the cell in the frame of the host.
			uint8 *block = dst + ((size_t)y * scale) * pitch + ((size_t)x * scale) * 4;

			if (!mask.empty() && mask[index] == 1) {
				// The pixel of a figure of the pack: its colour is the
				// entry of the palette of the index of its colour in
				// the palette the figure was baked with.
				const uint8 idx = _tcIndex[0][index];
				cellColor[0] = mixChannel(srcPal[idx * 3 + 0], tgtPal[idx * 3 + 0], mixNum, mixDen);
				cellColor[1] = mixChannel(srcPal[idx * 3 + 1], tgtPal[idx * 3 + 1], mixNum, mixDen);
				cellColor[2] = mixChannel(srcPal[idx * 3 + 2], tgtPal[idx * 3 + 2], mixNum, mixDen);
			}


			if (!mask.empty() && mask[index] == 2) {
				// A figure with a palette of its own: its colour is
				// not an entry of the palette it was baked with, so
				// the numeric ramp is the fallback.
				//
				// The block of the cell holds the pixels of the picture of the
				// pack: at the scale of 4 the picture of the factor 4 holds
				// the colours of the upscale, one pixel for the pixel of the
				// block.  The pixel of the block that the picture of the pack
				// does not write (the transparent pixel of the picture) keeps
				// the colour of the cell.
				const uint8 *src = &pixels[index * blockBytes];
				for (int sy = 0; sy < scale; sy++) {
					// The rows of the block are the rows of the frame of
					// the host: the row of the block is a whole row of
					// the frame, and the step of it is the pitch of the
					// frame.
					uint8 *out = block + (size_t)sy * pitch;
					for (int sx = 0; sx < scale; sx++) {
						const uint8 *pixel = src + ((size_t)sy * scale + sx) * 4;
						// The base under the pixel: the art of the room when
						// it is there, otherwise the colour of the cell.
						const uint8 *base = 0;
						if (!artPixels.empty() && !art.empty() &&
						    (art[index] == 1 || art[index] == 2)) {
							base = &artPixels[index * blockBytes +
							                  ((size_t)sy * scale + sx) * 4];
						}
						int br = cellColor[0];
						int bg = cellColor[1];
						int bb = cellColor[2];
						if (base && base[3] != 0) {
							int ar = base[0];
							int ag = base[1];
							int ab = base[2];
							if (_contentScale > 1) {
								// The art of the factor of 4: the lamp and the fade
								// are applied to it numerically, the way they are
								// applied to the art of the figure itself.
								ar = mixArt(ar, _tcArtSrcMul[0], _tcArtTgtMul[0], mixNum, mixDen);
								ag = mixArt(ag, _tcArtSrcMul[1], _tcArtTgtMul[1], mixNum, mixDen);
								ab = mixArt(ab, _tcArtSrcMul[2], _tcArtTgtMul[2], mixNum, mixDen);
							}
							const int ba = base[3];
							if (ba == 255) {
								br = ar;
								bg = ag;
								bb = ab;
							} else {
								// The soft pixel of the art under the figure blends
								// with the colour of the cell (the report of the
								// operator of the 15th of December: the ground and
								// the walls of the upscale had the soft edge, and
								// the palette of 1994 showed through it - the
								// yellow spots of the floor).
								br = (ar * ba + br * (255 - ba) + 127) / 255;
								bg = (ag * ba + bg * (255 - ba) + 127) / 255;
								bb = (ab * ba + bb * (255 - ba) + 127) / 255;
							}
						}
						const int alpha = pixel[3];
						if (alpha == 0) {
							// The picture of the pack does not write this pixel:
							// the colour of the cell is the colour of the pixel, and
							// the art of the room is under it when the room is there.
							out[0] = (uint8)br;
							out[1] = (uint8)bg;
							out[2] = (uint8)bb;
							out[3] = 255;
							out += 4;
							continue;
						}
						int r = pixel[0];
						int g = pixel[1];
						int b = pixel[2];
						if (_contentScale > 1) {
							// The art of the factor 4: the colours of the picture
							// are the colours of the upscale, and they are not the
							// entries of the palette of the screen.  The fade and
							// the lamp are applied to them numerically, with the
							// share of the fade that the layer of the indices takes.
							r = mixArt(r, _tcArtSrcMul[0], _tcArtTgtMul[0], mixNum, mixDen);
							g = mixArt(g, _tcArtSrcMul[1], _tcArtTgtMul[1], mixNum, mixDen);
							b = mixArt(b, _tcArtSrcMul[2], _tcArtTgtMul[2], mixNum, mixDen);
						} else if (_tcFadeSteps != 0) {
							const int off = _tcFadeSteps * _tcFadeDiff;
							r = rampFigure(r, off, _tcFadeDir);
							g = rampFigure(g, off, _tcFadeDir);
							b = rampFigure(b, off, _tcFadeDir);
						}
						if (alpha != 255) {
							// The soft edge and the shadow of the upscale: the
							// pixel of the picture with the alpha between 0 and
							// 255 is blended over the base.  The report of the
							// operator of the 15th of December: the bottle of
							// the inventory had the hard shadow of the picture
							// of 1994 instead of the soft shadow of the pack.
							r = (r * alpha + br * (255 - alpha) + 127) / 255;
							g = (g * alpha + bg * (255 - alpha) + 127) / 255;
							b = (b * alpha + bb * (255 - alpha) + 127) / 255;
						}
						out[0] = (uint8)r;
						out[1] = (uint8)g;
						out[2] = (uint8)b;
						out[3] = 255;
						out += 4;
						}
				}

				_tcFiguresNoEntry++;
				continue;
			}

			if (!mask.empty() && mask[index] == 0 && !art.empty() &&
			    (art[index] == 1 || art[index] == 2) &&
				    artPixels.size() >= (size_t)(index + 1) * blockBytes) {
				// The base of the interface of the factor 4: the picture of the
				// panel that the page holds (the report of the operator of the
				// 15th of December: the interface was half of the legacy path and
				// half of the pack).  The figure of the pack clears the mask over
				// the panel, and the picture of the panel stays the base of the cell.
				const uint8 *apix = &artPixels[index * blockBytes];
				for (int sy = 0; sy < scale; sy++) {
					uint8 *out = block + (size_t)sy * pitch;
					for (int sx = 0; sx < scale; sx++) {
						const uint8 *px = apix + ((size_t)sy * scale + sx) * 4;
						const int alpha = px[3];
						// The pixel of the picture of the panel that is not
						// written: the colour of the cell is the colour of the
						// pixel.
						int r = cellColor[0];
						int g = cellColor[1];
						int b = cellColor[2];
						if (alpha != 0) {
							int ar = px[0];
							int ag = px[1];
							int ab = px[2];
							if (_contentScale > 1) {
								ar = mixArt(ar, _tcArtSrcMul[0], _tcArtTgtMul[0], mixNum, mixDen);
								ag = mixArt(ag, _tcArtSrcMul[1], _tcArtTgtMul[1], mixNum, mixDen);
								ab = mixArt(ab, _tcArtSrcMul[2], _tcArtTgtMul[2], mixNum, mixDen);
							}
							if (alpha == 255) {
								r = ar;
								g = ag;
								b = ab;
							} else {
								r = (ar * alpha + r * (255 - alpha) + 127) / 255;
								g = (ag * alpha + g * (255 - alpha) + 127) / 255;
								b = (ab * alpha + b * (255 - alpha) + 127) / 255;
							}
						}
						out[0] = (uint8)r;
						out[1] = (uint8)g;
						out[2] = (uint8)b;
						out[3] = 255;
						out += 4;
						}
				}
				continue;
			}

			// The rest of the screen: the block of the cell is the colour
			// of the entry of the palette of the scene that the page holds.
			for (int sy = 0; sy < scale; sy++) {
				// The rows of the block are the rows of the frame of the
				// host: the row of the block is a whole row of the frame,
				// and the step of it is the pitch of the frame.
				uint8 *out = block + (size_t)sy * pitch;
				for (int sx = 0; sx < scale; sx++) {
					out[0] = cellColor[0];
					out[1] = cellColor[1];
					out[2] = cellColor[2];
					out[3] = 255;
					out += 4;
				}
			}
	}
	}
}

// The frame of the wide field on the frame of the true colour path.
//
// The frame is the stone band above and below the field of the game and the
// panel of the atlas on the right of it (wave W42.55).  At the scale of 4 it
// is the picture of the factor 4 of the pack of the frame: the colours of
// the upscale, and the lamp and the fade are applied to them numerically the
// way they are applied to the art of the pack.  At the scale of 1 it is the
// indices of the frame in the palette of the screen: the same indices that
// the 8 bit path copies to the host, so that the two paths present the same
// picture.  The cells of the field of the game hold the picture of the game:
// the frame is drawn around them.
void Screen::composeFrame(uint8 *dst, int pitch) {
	if (!_wideField)
		return;
	if (_frameCinematic) {
		// The frame of the cinematic (wave W42.75): the black padding
		// around the field of the game.  There is no stone of the frame
		// and no panel of the atlas: the field of the game (the 320x200
		// cells at frameLeft() and the row kPadY) is composed over the
		// black by composeTrueColour() / the page of the game.
		const int fw = kFrameWidth * _contentScale;
		const int fh = (_screenHeight + 2 * kPadY) * _contentScale;
		for (int y = 0; y < fh; y++) {
			uint8 *out = dst + (size_t)y * pitch;
			for (int x = 0; x < fw; x++, out += 4) {
				out[0] = 0;
				out[1] = 0;
				out[2] = 0;
				out[3] = 255;
			}
		}
		return;
	}
	if (_frameImage.pixels.empty())
		return;

	const int scale = _contentScale;
	const int fw = _frameImage.width;
	const int fh = _frameImage.height;
	if (fw != kFrameWidth * scale || fh != (_screenHeight + 2 * kPadY) * scale)
		return;

	// The ends of the fade and the share of it that is done: the same as the
	// frame of the game is composed with.
	const uint8 *srcPal = _screenPalette8;
	const uint8 *tgtPal = _screenPalette8;
	int mixNum = 1;
	int mixDen = 1;
	if (_tcFadeNum > 0) {
		srcPal = _tcFadeSrcPal8;
		tgtPal = _tcFadeTgtPal8;
		mixNum = _tcFadeStep;
		mixDen = _tcFadeNum;
	}

	// The cells of the field of the game: the picture of the game is there.
	const int gameX0 = SCREEN_W * scale;
	const int gameY0 = kPadY * scale;
	const int gameY1 = (kPadY + _screenHeight) * scale;

	if (scale > 1) {
		for (int y = 0; y < fh; y++) {
			const int x0 = (y >= gameY0 && y < gameY1) ? gameX0 : 0;
			uint8 *out = dst + (size_t)y * pitch + (size_t)x0 * 4;
			const uint8 *src = &_frameImage.pixels[((size_t)y * fw + x0) * 4];
			for (int x = x0; x < fw; x++) {
				out[0] = mixArt(src[0], _tcArtSrcMul[0], _tcArtTgtMul[0], mixNum, mixDen);
				out[1] = mixArt(src[1], _tcArtSrcMul[1], _tcArtTgtMul[1], mixNum, mixDen);
				out[2] = mixArt(src[2], _tcArtSrcMul[2], _tcArtTgtMul[2], mixNum, mixDen);
				out[3] = 255;
				src += 4;
				out += 4;
			}
		}

		return;
	}

	if (_frameDirty || !_frameIndexReady)
		updateFrameIndices();
	if (!_frameIndexReady)
		return;

	for (int y = 0; y < fh; y++) {
		const int x0 = (y >= gameY0 && y < gameY1) ? gameX0 : 0;
		uint8 *out = dst + (size_t)y * pitch + (size_t)x0 * 4;
		const uint8 *idx = &_frameIndex[(size_t)y * fw + x0];
		for (int x = x0; x < fw; x++) {
			const int colour = *idx++;
			out[0] = mixChannel(srcPal[colour * 3 + 0], tgtPal[colour * 3 + 0], mixNum, mixDen);
			out[1] = mixChannel(srcPal[colour * 3 + 1], tgtPal[colour * 3 + 1], mixNum, mixDen);
			out[2] = mixChannel(srcPal[colour * 3 + 2], tgtPal[colour * 3 + 2], mixNum, mixDen);
			out[3] = 255;
			out += 4;
		}
	}
}

// The overlay of the frame on the composed frame of the true colour path
// (waves W42.56, W42.57): the panel of the atlas and the panel of the
// backpack.  The layer is RGBA at the scale of the content, kFrameWidth
// cells by _screenHeight cells, and it lies on the frame at the row kPadY
// (the columns 0..319 over the field of the game and the columns 320..415
// over the panel of the atlas).  The pixel with the alpha 0 leaves the frame
// under it; the lamp and the fade are applied to the pixels of the layer
// numerically, the way they are applied to the art of the pack.
void Screen::composeOverlay(uint8 *dst, int pitch) {
	if (!_wideField || _frameCinematic || _frameImage.pixels.empty())
		return;
	if (!_frameOverlayReady || _frameOverlayWidth != kFrameWidth * _contentScale ||
	    _frameOverlayHeight != _screenHeight * _contentScale)
		return;

	int mixNum = 1;
	int mixDen = 1;
	if (_tcFadeNum > 0) {
		mixNum = _tcFadeStep;
		mixDen = _tcFadeNum;
	}

	const int py0 = kPadY * _contentScale;
	const uint8 *ov = _frameOverlay.data();
	for (int py = 0; py < _frameOverlayHeight; py++) {
		uint8 *out = dst + (size_t)(py0 + py) * pitch;
		for (int px = 0; px < _frameOverlayWidth; px++, ov += 4, out += 4) {
			if (!ov[3])
				continue;
			out[0] = mixArt(ov[0], _tcArtSrcMul[0], _tcArtTgtMul[0], mixNum, mixDen);
			out[1] = mixArt(ov[1], _tcArtSrcMul[1], _tcArtTgtMul[1], mixNum, mixDen);
			out[2] = mixArt(ov[2], _tcArtSrcMul[2], _tcArtTgtMul[2], mixNum, mixDen);
			out[3] = 255;
		}
	}
}

// The indices of the frame in the palette of the screen: the frame is the
// picture of the stone of PLAYFLD.CPS, and the picture holds the colours of
// it.  The entry of the palette of the screen is the entry of that colour,
// and the entry nearest to it when the picture has the colour that the
// palette of the screen does not (the picture of the panel is the strip of
// the operator in the palette of the original picture, and the palette of
// the screen is the palette of the game of the pack).
void Screen::updateFrameIndices() {
	_frameDirty = false;
	_frameIndexReady = false;
	_frameOverlayFieldRuns.clear();

	if (!_wideField)
		return;
	if (_frameCinematic) {
		// The frame of the cinematic (wave W42.75): the black padding
		// around the field of the game.  The entry of the black of the
		// palette of the screen is the padding; the field of the game is
		// copied over it by updateDirtyRects().
		uint8 pal[3 * 256];
		if (_screenPaletteKnown)
			memcpy(pal, _screenPalette8, sizeof(pal));
		else
			_host->grabPalette(pal, 0, 256);
		uint8 black = 0;
		for (int i = 0; i < 256; i++) {
			if (pal[i * 3 + 0] == 0 && pal[i * 3 + 1] == 0 && pal[i * 3 + 2] == 0) {
				black = (uint8)i;
				break;
			}
		}
		_frameIndex.assign((size_t)kFrameWidth * (_screenHeight + 2 * kPadY), black);
		_frameIndexReady = true;
		return;
	}
	if (_frameImage.pixels.empty())
		return;
	if (_frameImage.width != kFrameWidth || _frameImage.height != _screenHeight + 2 * kPadY)
		return;

	// The palette the screen is shown with: the palette of the screen of the
	// game (the palette of the host is the same one in the 8 bit path).
	uint8 pal[3 * 256];
	if (_screenPaletteKnown)
		memcpy(pal, _screenPalette8, sizeof(pal));
	else
		_host->grabPalette(pal, 0, 256);

	// The four special colours of the palette of the scene (the slots
	// 192..195): the game writes the colour of the text into them while it
	// prints a message (Screen_LoL::copyColor(192, col) and
	// Screen_LoL::fadeColor(192, 252, ...)), and the palette of the screen
	// follows the write.  The frame and the overlay do not use them: a
	// stone pixel of the frame that took the slot 192 (the colour of the
	// box of the messages, the same as the slot 252) turned white with the
	// message of the pick-up and red with the message of the wall (the
	// report of the operator of the 16th of December).  The nearest entry
	// is looked up among the entries the text does not change, and the
	// colour of the box is the slot 252 (the same colour, distance 0).
	const int kSpecialFirst = 192;
	const int kSpecialCount = 4;

	// The colours of the frame are few: the map of the colour to the entry
	// of the palette is made once per colour and not once per pixel.
	std::map<uint32, uint8> nearest;
	_frameIndex.assign((size_t)kFrameWidth * (_screenHeight + 2 * kPadY), 0);
	const uint8 *src = _frameImage.pixels.data();
	for (size_t at = 0; at < _frameIndex.size(); at++, src += 4) {
		const uint32 rgb = ((uint32)src[0] << 16) | ((uint32)src[1] << 8) | (uint32)src[2];
		std::map<uint32, uint8>::const_iterator it = nearest.find(rgb);
		if (it != nearest.end()) {
			_frameIndex[at] = it->second;
			continue;
		}
		int best = 0;
		int bestDistance = 0x7FFFFFFF;
		for (int i = 0; i < 256; i++) {
			if (i >= kSpecialFirst && i < kSpecialFirst + kSpecialCount)
				continue;
			const int dr = (int)pal[i * 3 + 0] - (int)src[0];
			const int dg = (int)pal[i * 3 + 1] - (int)src[1];
			const int db = (int)pal[i * 3 + 2] - (int)src[2];
			const int distance = dr * dr + dg * dg + db * db;
			if (distance < bestDistance) {
				bestDistance = distance;
				best = i;
				if (distance == 0)
					break;
			}
		}
		nearest[rgb] = (uint8)best;
		_frameIndex[at] = (uint8)best;
	}

	// The overlay of the frame (waves W42.56, W42.57): the 8 bit path merges
	// the overlay into the indices of the frame: the colours go to the entries
	// of the palette of the screen the way the colours of the frame do, and the
	// pixel with the alpha 0 leaves what is under it.  The overlay covers the
	// whole frame: the panel of the atlas (the columns 320..415) and the part
	// over the field of the game (the columns 0..319: the button and the rows
	// of the backpack, wave W42.57).  The bounds of the part over the field
	// are kept for blitFrameOverlayField(): the field of the game is drawn by
	// the page of the game, and the part of the overlay goes on top of it.
	_frameOverlayFieldRuns.clear();
	if (_frameOverlayReady && _frameOverlayWidth == kFrameWidth &&
	    _frameOverlayHeight == _screenHeight) {
		auto addFieldRun = [&](int x, int y, int w) {
			for (int i = (int)_frameOverlayFieldRuns.size() - 1; i >= 0; i--) {
				FrameOverlayRun &r = _frameOverlayFieldRuns[i];
				if (r.x == x && r.w == w && r.y + r.h == y) {
					r.h++;
					return;
				}
			}
			FrameOverlayRun r = { x, y, w, 1 };
			_frameOverlayFieldRuns.push_back(r);
		};
		for (int py = 0; py < _screenHeight; py++) {
			uint8 *row = &_frameIndex[(size_t)(kPadY + py) * kFrameWidth];
			const uint8 *ov = _frameOverlay.data() + ((size_t)py * kFrameWidth) * 4;
			int runX = -1;
			for (int px = 0; px < kFrameWidth; px++, ov += 4) {
				if (!ov[3]) {
					if (runX >= 0) {
						addFieldRun(runX, py, px - runX);
						runX = -1;
					}
					continue;
				}
				if (px < SCREEN_W && runX < 0)
					runX = px;
				const uint32 rgb = ((uint32)ov[0] << 16) | ((uint32)ov[1] << 8) | (uint32)ov[2];
				std::map<uint32, uint8>::const_iterator it = nearest.find(rgb);
				if (it != nearest.end()) {
					row[px] = it->second;
				} else {
					int best = 0;
					int bestDistance = 0x7FFFFFFF;
					for (int i = 0; i < 256; i++) {
						if (i >= kSpecialFirst && i < kSpecialFirst + kSpecialCount)
							continue;
						const int dr = (int)pal[i * 3 + 0] - (int)ov[0];
						const int dg = (int)pal[i * 3 + 1] - (int)ov[1];
						const int db = (int)pal[i * 3 + 2] - (int)ov[2];
						const int distance = dr * dr + dg * dg + db * db;
						if (distance < bestDistance) {
							bestDistance = distance;
							best = i;
							if (distance == 0)
								break;
						}
					}
					nearest[rgb] = (uint8)best;
					row[px] = (uint8)best;
				}
			}
			if (runX >= 0)
				addFieldRun(runX, py, SCREEN_W - runX);
		}
	}
	_frameIndexReady = true;
}

// The frame of the wide field on the surface of the host of the 8 bit path:
// the stone band above the field of the game, the stone band below it and
// the panel of the atlas on the right of it.  The cells of the field of the
// game are copied by the caller (updateDirtyRects).
void Screen::blitFrameIndices() {
	if (!_wideField)
		return;
	if (_frameDirty || !_frameIndexReady)
		updateFrameIndices();
	if (!_frameIndexReady)
		return;

	const int pitch = kFrameWidth;
	const int rows = _screenHeight;
	// The frame of the cinematic (wave W42.75) puts the black padding on
	// the left of the field of the game too: the columns 0..frameLeft()-1
	// and the columns frameLeft()+SCREEN_W..kFrameWidth-1.
	const int left = frameLeft();
	const int rightX = left + SCREEN_W;
	const int rightW = kFrameWidth - rightX;
	_host->copyRectToScreen(_frameIndex.data(), pitch, 0, 0, kFrameWidth, kPadY);
	_host->copyRectToScreen(_frameIndex.data() + (size_t)(kPadY + rows) * pitch, pitch,
	                        0, kPadY + rows, kFrameWidth, kPadY);
	if (left > 0)
		_host->copyRectToScreen(_frameIndex.data() + (size_t)kPadY * pitch, pitch,
		                        0, kPadY, left, rows);
	if (rightW > 0)
		_host->copyRectToScreen(_frameIndex.data() + (size_t)kPadY * pitch + rightX, pitch,
		                        rightX, kPadY, rightW, rows);
}

// The overlay of the frame over the field of the game in the 8 bit path
// (wave W42.57): the part of the overlay that falls on the field of the
// game (the button of the panel of the backpack and the rows of the
// inventory) is copied out of the indices of the frame after the page of the
// game, so that the field the engine draws does not cover it.  The cells of
// the panel (the columns 320..415) are copied by blitFrameIndices().
void Screen::blitFrameOverlayField() {
	if (!_wideField || _frameCinematic || !_frameOverlayReady || !_frameIndexReady)
		return;
	for (size_t i = 0; i < _frameOverlayFieldRuns.size(); i++) {
		const FrameOverlayRun &r = _frameOverlayFieldRuns[i];
		if (r.w <= 0 || r.h <= 0)
			continue;
		const uint8 *src = _frameIndex.data() +
		                   (size_t)(kPadY + r.y) * kFrameWidth + r.x;
		_host->copyRectToScreen(src, kFrameWidth, r.x, kPadY + r.y, r.w, r.h);
	}
}

// The dump of a region of the true colour path: the mask of the figures of
// the pack, the index of the colour of every pixel, the index of the page
// of 8 bit and the colour that the frame carries.  The dump is written
// when the region changes, so the file holds the last frame of the run.
void Screen::dumpPageRegion() {
	const char *env = getenv("LOL_DUMP_REGION");
	if (!env || !*env)
		return;

	int x0 = 0, y0 = 0, x1 = 0, y1 = 0;
	if (sscanf(env, "%d,%d,%d,%d", &x0, &y0, &x1, &y1) != 4)
		return;
	if (x0 < 0) x0 = 0;
	if (y0 < 0) y0 = 0;
	if (x1 > SCREEN_W) x1 = SCREEN_W;
	if (y1 > _screenHeight) y1 = _screenHeight;

	const uint8 *page = getPagePtr(0);
	if (!page)
		return;

	static std::vector<uint8> lastRegion;
	static bool haveRegion = false;
	std::vector<uint8> row;
	row.reserve((size_t)(x1 - x0) * 2);
	for (int y = y0; y < y1; y++)
		for (int x = x0; x < x1; x++)
			row.push_back(page[(size_t)y * SCREEN_W + x]);
	if (haveRegion && row == lastRegion)
		return;
	lastRegion = row;
	haveRegion = true;

	FILE *handle = fopen("/tmp/pageregion.txt", "w");
	if (!handle)
		return;
	for (int y = y0; y < y1; y++) {
		for (int x = x0; x < x1; x++) {
			const uint8 index = page[(size_t)y * SCREEN_W + x];
			fprintf(handle, "%d %d index %d rgb %d %d %d\n", x, y, index,
			        _screenPalette8[index * 3 + 0], _screenPalette8[index * 3 + 1],
			        _screenPalette8[index * 3 + 2]);
		}
	}
	fclose(handle);
}

void Screen::dumpTrueColourRegion(const uint8 *composed) {
	static std::vector<uint8> lastRegion;
	static bool haveRegion = false;
	const char *env = getenv("LOL_DUMP_REGION");
	if (!env || !*env)
		return;

	int x0 = 0, y0 = 0, x1 = 0, y1 = 0;
	if (sscanf(env, "%d,%d,%d,%d", &x0, &y0, &x1, &y1) != 4)
		return;
	if (x0 < 0) x0 = 0;
	if (y0 < 0) y0 = 0;
	if (x1 > SCREEN_W) x1 = SCREEN_W;
	if (y1 > _screenHeight) y1 = _screenHeight;

	std::vector<uint8> row;
	row.reserve((size_t)(x1 - x0) * 8);
	for (int y = y0; y < y1; y++) {
		for (int x = x0; x < x1; x++) {
			const size_t index = (size_t)y * SCREEN_W + x;
			const uint8 m = _tcMask[0].empty() ? 0 : _tcMask[0][index];
			const uint8 i = _tcIndex[0].empty() ? 0 : _tcIndex[0][index];
			const uint8 p = getPagePtr(0)[index];
			// The colour of the cell: the first pixel of the block of the
			// cell in the frame of the host.
			const size_t at = ((size_t)(y + frameTop()) * _contentScale) * (fieldWidth() * _contentScale) +
			                  (size_t)(x + frameLeft()) * _contentScale;
			row.push_back(m);
			row.push_back(i);
			row.push_back(p);
			row.push_back((uint8)composed[at * 4 + 0]);
			row.push_back((uint8)composed[at * 4 + 1]);
			row.push_back((uint8)composed[at * 4 + 2]);
		}
	}
	if (haveRegion && row == lastRegion)
		return;
	lastRegion = row;
	haveRegion = true;

	FILE *handle = fopen("/tmp/tcregion.txt", "w");
	if (!handle)
		return;
	for (int y = y0; y < y1; y++) {
		for (int x = x0; x < x1; x++) {
			const size_t index = (size_t)y * SCREEN_W + x;
			const uint8 m = _tcMask[0].empty() ? 0 : _tcMask[0][index];
			const uint8 i = _tcIndex[0].empty() ? 0 : _tcIndex[0][index];
			const uint8 p = getPagePtr(0)[index];
			const int writer = _tcWriter[0].empty() ? -1 : _tcWriter[0][index];
			const size_t at = ((size_t)(y + frameTop()) * _contentScale) * (fieldWidth() * _contentScale) +
			                  (size_t)(x + frameLeft()) * _contentScale;
			fprintf(handle, "%d %d mask %d index %d page %d rgb %d %d %d writer %s\n", x, y, m, i, p,
			        composed[at * 4 + 0], composed[at * 4 + 1], composed[at * 4 + 2],
			        (writer >= 0 && writer < (int)_tcWriterNames.size()) ? _tcWriterNames[writer].c_str() : "-");
		}
	}
	fclose(handle);
}

// The dump of a step of the fade: the frame of the step, composed the
// way the frame of the surface is composed, written as a PPM (P6, RGB)
// in the directory of the run.  The acceptance of the fade reads the
// dumps: the frame of the start of the fade (the share that is done is
// zero), the frame of every step and the frame of the end of the fade
// (the share that is done is one).
void Screen::dumpFadeFrame(uint32 seq, int step) {
	const int num = _tcFadeNum > 0 ? _tcFadeNum : 1;
	const int mixNum = _tcFadeNum > 0 ? step : 0;

	// The trace of the step of the fade is always written: the
	// acceptance reads it.
	fprintf(stderr, "FADEPIX: seq=%u step=%d of %d mix=%d/%d\n",
	        seq, step, _tcFadeNum, mixNum, num);

	// The frames are written only on request: LOL_FADE_DUMP=1.  A long
	// run writes many of them (the frame of every step of every fade),
	// so the default is off and the acceptance turns them on.
	static bool dumpsEnabled = false;
	static bool dumpsChecked = false;
	if (!dumpsChecked) {
		dumpsChecked = true;
		const char *env = getenv("LOL_FADE_DUMP");
		if (env && *env && strcmp(env, "1") == 0)
			dumpsEnabled = true;
	}
	if (!dumpsEnabled)
		return;

	const int frameWidth = SCREEN_W * _contentScale;
	const int frameHeight = _screenHeight * _contentScale;
	const size_t size = (size_t)frameWidth * frameHeight * 4;
	if (_tcFadeFrame.size() != size)
		_tcFadeFrame.assign(size, 0);

	composeTrueColour(_tcFadeFrame.data(), frameWidth * 4);

	char name[64];
	snprintf(name, sizeof(name), "fade_%u_%d.ppm", seq, step);
	FILE *handle = fopen(name, "wb");
	if (!handle) {
		fprintf(stderr, "FADEPIX: the file %s could not be written\n", name);
		return;
	}

	fprintf(handle, "P6\n%d %d\n255\n", frameWidth, frameHeight);
	for (int y = 0; y < frameHeight; ++y) {
		for (int x = 0; x < frameWidth; ++x) {
			const uint8 *pixel = &_tcFadeFrame[((size_t)y * frameWidth + x) * 4];
			fwrite(pixel, 1, 3, handle);
		}
	}
	fclose(handle);
}

void Screen::enableHiColorMode(bool enabled) {
	if (_outputPixelFormat.bytesPerPixel > 1 && enabled) {
		if (!_hiColorNativePalettes)
			_hiColorNativePalettes = new uint8[_outputPixelFormat.bytesPerPixel * 1024]();
		delete[] reinterpret_cast<uint8*>(_hiColorConversionPalette);
		_hiColorConversionPalette = nullptr;
		_internalBytesPerPixel = _outputPixelFormat.bytesPerPixel;
	} else {
		if (_outputPixelFormat.bytesPerPixel > 1) {
			if (!_hiColorConversionPalette)
				_hiColorConversionPalette = new uint8[_outputPixelFormat.bytesPerPixel * 256]();
		}

		delete[] reinterpret_cast<uint8*>(_hiColorNativePalettes);
		_hiColorNativePalettes = nullptr;
		_internalBytesPerPixel = 1;
	}

	resetPagePtrsAndBuffers(_isSegaCD ? SCREEN_W * _screenHeight : SCREEN_PAGE_SIZE * _internalBytesPerPixel);

	// The true colour path: the pages of the screen hold palette indices
	// (the figures of the pack are drawn on the surface of the host in
	// true colour, and the surface is composed of them and of the page),
	// so the functions of the pages are the ones of the 8 bit layout,
	// whatever the format of the surface of the host is.
	const int procBytes = _trueColour ? 1 : _outputPixelFormat.bytesPerPixel;
	int num = procBytes >> 1;
	assert((_internalBytesPerPixel & ~1) + num < ARRAYSIZE(_scale2xProcs));
	_scale2xProc = _scale2xProcs[(_internalBytesPerPixel & ~1) + num];
	assert(num < ARRAYSIZE(_getPagePixelProcs));
	_getPagePixelProc = _getPagePixelProcs[num];
	assert(num < ARRAYSIZE(_setPagePixelProcs));
	_setPagePixelProc = _setPagePixelProcs[num];
}

int Screen::updateScreen() {
	int res = 0;

	// The true colour path: the figures are put on the surface of the host
	// out of the pack of the PNGs, so the pages of 1994 are not copied to
	// it: the pages hold palette indices, and the surface holds colours.
	if (_trueColour) {
		// The screen of the host is composed of the figures of the pack
		// and of the page of the indices (the background and the
		// interface).  The pages of the screen are not there before the
		// game starts, so the frame that the run asked for stays on the
		// surface of the host until then.
		//
		// The screen is presented under the same rule as in the 8 bit
		// path: when it changes.  The counter of the frames of the host
		// must count the same moments in the two paths, or the same frame
		// limit is not the same moment of the game.
		if (_forceFullUpdate) {
			res = SCREEN_W * SCREEN_H;
		} else if (!_dirtyRects.empty()) {
			for (lol::List<lol::Rect>::const_iterator i = _dirtyRects.begin(); i != _dirtyRects.end(); ++i)
				res += (i->width() * i->height());
			res = MIN<int>(res, SCREEN_W * SCREEN_H);
		}

		bool needRealUpdate = _forceFullUpdate || !_dirtyRects.empty() || _paletteChanged;
		_paletteChanged = false;
		if (needRealUpdate && getPagePtr(0) != nullptr) {
			presentTrueColour();
			_forceFullUpdate = false;
			_dirtyRects.clear();
			if (_tcFiguresDrawn != _tcFiguresDrawnLast) {
				_tcFiguresDrawnLast = _tcFiguresDrawn;
				fprintf(stderr, "PACKFIG: %u figures out of the pack, %u pictures of the pack in the cache (%u KB), %u pictures decoded, %u pixels of the figures with a colour of their own\n",
				        (unsigned)_tcFiguresDrawn, (unsigned)_tcPictures.size(),
				        (unsigned)(_tcPictureBytes / 1024), (unsigned)_tcPicturesDecoded,
				        (unsigned)_tcFiguresNoEntry);
			}
		}

		// The estimate of the time of the update is the one of the 8 bit
		// path: the engine paces itself with it, and the clock of the
		// game must count the same moments in the two paths.
		return res / 4000;
	}

	if (_forceFullUpdate) {
		res = SCREEN_W * SCREEN_H;
	} else if (!_dirtyRects.empty()) {
		for (lol::List<lol::Rect>::const_iterator i = _dirtyRects.begin(); i != _dirtyRects.end(); ++i)
			res += (i->width() * i->height());
		// Due to overlapping the value might be larger than the actual vga video memory size.
		res = MIN<int>(res, SCREEN_W * SCREEN_H);
	}

	bool needRealUpdate = _forceFullUpdate || !_dirtyRects.empty() || _paletteChanged;
	_paletteChanged = false;

	if (_useOverlays)
		updateDirtyRectsOvl();
	else if (_isAmiga && _dualPaletteModeSplitY)
		updateDirtyRectsAmiga();
	else
		updateDirtyRects();

	if (_debugEnabled) {
		needRealUpdate = true;

		if (!_useOverlays)
			_host->copyRectToScreen(getPagePtr(2), SCREEN_W, 320, 0, SCREEN_W, SCREEN_H);
		else
			_host->copyRectToScreen(getPagePtr(2), SCREEN_W, 640, 0, SCREEN_W, SCREEN_H);
	}

	if (needRealUpdate)
		updateBackendScreen(true);

	// The dump of the region of the 8 bit path (the tool of the wave W9):
	// the index of the page of every pixel of the region and the colour
	// that the index has in the palette of the screen.
	dumpPageRegion();

	// I've determined this value for the estimated screen update time on legacy hardware experimentally
	// with a side-by-side comparison with DOSBox. This was as close as I got...
	return res / 4000;
}

#ifdef KYRA_SCREEN_IDLE_REFRESH
void Screen::updateBackendScreen(bool force) {
	if (force || _host->getMillis() >= _idleUpdateTimer) {
		_host->updateScreen();
		_idleUpdateTimer = _host->getMillis() + (force ? SCREEN_IDLEREFRESH_RESTART_MSEC : SCREEN_IDLEREFRESH_RATE_MSEC);
	}
}
#else
void Screen::updateBackendScreen(bool) {
	_host->updateScreen();
}
#endif

void Screen::updateDirtyRects() {
	const int gameY = _wideField ? kPadY : _yTransOffs;
	// The frame of the cinematic (wave W42.75) puts the field of the game
	// in the middle of the frame: its column 0 is at the column frameLeft().
	const int gameX = frameLeft();
	if (_forceFullUpdate) {
		// The frame of the wide field (wave W42.55): the stone band above
		// and below the field of the game and the panel of the atlas on the
		// right of it (the black padding of the cinematic, wave W42.75).
		if (_wideField)
			blitFrameIndices();
		_host->copyRectToScreen(getCPagePtr(0), SCREEN_W, gameX, gameY, SCREEN_W, _screenHeight - _yTransOffs);
	} else {
		const byte *page0 = getCPagePtr(0);
		lol::List<lol::Rect>::iterator it;
		for (it = _dirtyRects.begin(); it != _dirtyRects.end(); ++it) {
			_host->copyRectToScreen(page0 + it->top * SCREEN_W + it->left, SCREEN_W, it->left + gameX, it->top + gameY, it->width(), it->height());
		}
		// The frame does not change with the game: it is copied when the
		// palette changed (the frame is the indices of the palette) or when
		// it was not drawn yet.
		if (_wideField && (_frameDirty || !_frameIndexReady))
			blitFrameIndices();
	}
	// The overlay of the frame goes over the field of the game (waves W42.56,
	// W42.57): the page of the game has just been copied and the cells of the
	// overlay are put on top of it.
	if (_wideField)
		blitFrameOverlayField();
	_forceFullUpdate = false;
	_dirtyRects.clear();
}

void Screen::updateDirtyRectsAmiga() {
	if (_forceFullUpdate) {
		uint32 *pos = (uint32*)(_pagePtrs[0] + _dualPaletteModeSplitY * SCREEN_W);
		uint16 h = (SCREEN_H - _dualPaletteModeSplitY) * (SCREEN_W >> 2);
		while (h--)
			*pos++ |= 0x20202020;
		_host->copyRectToScreen(getCPagePtr(0), SCREEN_W, 0, 0, SCREEN_W, SCREEN_H);
	} else {
		lol::List<lol::Rect>::iterator it;
		for (it = _dirtyRects.begin(); it != _dirtyRects.end(); ++it) {
			if (it->bottom >= _dualPaletteModeSplitY) {
				int16 startY = MAX<int16>(_dualPaletteModeSplitY, it->top);
				int16 h = it->bottom - startY + 1;
				int16 w = it->width();
				uint8 *pos = _pagePtrs[0] + startY * SCREEN_W + it->left;
				while (h--) {
					for (int x = 0; x < w; ++x)
						*pos++ |= 0x20;
					pos += (SCREEN_W - w);
				}
			}
			_host->copyRectToScreen(_pagePtrs[0] + it->top * SCREEN_W + it->left, SCREEN_W, it->left, it->top, it->width(), it->height());
		}
	}

	_forceFullUpdate = false;
	_dirtyRects.clear();
}

void Screen::updateDirtyRectsOvl() {
	assert(_scale2xProc);
	if (_forceFullUpdate) {
		const byte *src = getCPagePtr(0);
		uint8 *dst = _sjisOverlayPtrs[0];
		(this->*_scale2xProc)(dst, 640, src, SCREEN_W, SCREEN_W, SCREEN_H);
		mergeOverlay(0, 0, 640, 400);
		_host->copyRectToScreen(dst, 640 * _outputPixelFormat.bytesPerPixel, 0, 0, 640, 400);
	} else {
		const uint8 *page0 = getCPagePtr(0);
		uint8 *ovl0 = _sjisOverlayPtrs[0];

		lol::List<lol::Rect>::iterator it;
		for (it = _dirtyRects.begin(); it != _dirtyRects.end(); ++it) {
			uint8 *dst = ovl0 + it->top * 2 * 640 * _outputPixelFormat.bytesPerPixel + it->left * 2 * _outputPixelFormat.bytesPerPixel;
			const uint8 *src = page0 + it->top * SCREEN_W * _internalBytesPerPixel + it->left * _internalBytesPerPixel;
			(this->*_scale2xProc)(dst, 640, src, SCREEN_W, it->width(), it->height());
			mergeOverlay(it->left<<1, it->top<<1, it->width()<<1, it->height()<<1);
			_host->copyRectToScreen(dst, 640 * _outputPixelFormat.bytesPerPixel, it->left << 1, it->top << 1, it->width() << 1, it->height() << 1);
		}
	}

	_forceFullUpdate = false;
	_dirtyRects.clear();
}

template<typename srcPixelType, typename dstPixelType>
void Screen::scale2x(uint8 *dst, int dstPitch, const uint8 *src, int srcPitch, int w, int h) {
	int dstAdd = (dstPitch - w) << 1;
	int srcAdd = srcPitch - w;
	dstPixelType *dstL11= reinterpret_cast<dstPixelType*>(dst);
	dstPixelType *dstL12 = dstL11 + 1;
	dstPixelType *dstL21 = dstL11 + dstPitch;
	dstPixelType *dstL22 = dstL12 + dstPitch;
	const dstPixelType *p = reinterpret_cast<const dstPixelType *>(_hiColorNativePalettes ? _hiColorNativePalettes : _hiColorConversionPalette);
	const srcPixelType *src1 = reinterpret_cast<const srcPixelType*>(src);

	while (h--) {
		for (int x = 0; x < w; x++) {
			*dstL11 = *dstL12 = *dstL21 = *dstL22 = (sizeof(srcPixelType) == sizeof(dstPixelType)) ? *src1++ : p[*src1++];
			dstL11 += 2; dstL12 += 2; dstL21 += 2; dstL22 += 2;
		}
		dstL11 += dstAdd; dstL12 += dstAdd; dstL21 += dstAdd; dstL22 += dstAdd;
		src1 += srcAdd;
	}
}

template<typename pixelType>
void Screen::mergeOverlayImpl(int x, int y, int w, int h) {
	const uint8 *src = _sjisOverlayPtrs[1] + y * 640 + x;
	const pixelType *p = reinterpret_cast<const pixelType*>(_hiColorNativePalettes ? _hiColorNativePalettes : _hiColorConversionPalette);
	pixelType *dst = reinterpret_cast<pixelType*>(_sjisOverlayPtrs[0] + y * 640 * sizeof(pixelType) + x * sizeof(pixelType));
	int add = 640 - w;

	while (h--) {
		for (x = 0; x < w; ++x) {
			uint8 col = *src++;
			if (col != _sjisInvisibleColor)
				*dst = (sizeof(pixelType) == 1) ? col : p[col];
			dst++;
		}
		dst += add;
		src += add;
	}
}

const ScreenDim *Screen::getScreenDim(int dim) const {
	assert(dim < _dimTableCount);
	return _customDimTable[dim] ? _customDimTable[dim] : &_dimTable[dim];
}

void Screen::modifyScreenDim(int dim, int x, int y, int w, int h) {
	if (!_customDimTable[dim])
		_customDimTable[dim] = new ScreenDim;

	memcpy(_customDimTable[dim], &_dimTable[dim], sizeof(ScreenDim));
	_customDimTable[dim]->sx = x;
	_customDimTable[dim]->sy = y;
	_customDimTable[dim]->w = w;
	_customDimTable[dim]->h = h;
	if (dim == _curDimIndex || _vm->game() == lol::kGameLol)
		setScreenDim(dim);
}

void Screen::setScreenDim(int dim) {
	_curDim = getScreenDim(dim);
	_curDimIndex = dim;
}

void Screen::resetPagePtrsAndBuffers(int pageSize) {
	_screenPageSize = pageSize;

	delete[] _pagePtrsBuff;
	memset(_pagePtrs, 0, sizeof(_pagePtrs));

	lol::Array<uint8> realPages;
	for (int i = 0; i < SCREEN_PAGE_NUM; i++) {
		if (std::find(realPages.begin(), realPages.end(), _pageMapping[i]) == realPages.end())
			realPages.push_back(_pageMapping[i]);
	}

	int numPages = realPages.size();
	uint32 bufferSize = numPages * _screenPageSize;

	uint8 *pos = new uint8[bufferSize]();
	_pagePtrsBuff = pos;

	memset(_pagePtrs, 0, sizeof(_pagePtrs));
	for (int i = 0; i < SCREEN_PAGE_NUM; i++) {
		if (_pagePtrs[_pageMapping[i]]) {
			_pagePtrs[i] = _pagePtrs[_pageMapping[i]];
		} else if (pos < &_pagePtrsBuff[bufferSize]) {
			_pagePtrs[i] = pos;
			pos += _screenPageSize;
		} else {
			error("Screen::resetPagePtrsAndBuffers(): Failed to allocate screen page buffers");
		}
	}
}

uint8 *Screen::getPagePtr(int pageNum) {
	assert(pageNum < SCREEN_PAGE_NUM);
	return _pagePtrs[pageNum];
}

const uint8 *Screen::getCPagePtr(int pageNum) const {
	assert(pageNum < SCREEN_PAGE_NUM);
	return _pagePtrs[pageNum];
}

uint8 *Screen::getPageRect(int pageNum, int x, int y, int w, int h) {
	assert(pageNum < SCREEN_PAGE_NUM);
	if (pageNum == 0 || pageNum == 1)
		addDirtyRect(x, y, w, h);
	return _pagePtrs[pageNum] + y * SCREEN_W + x;
}

void Screen::clearPage(int pageNum) {
	assert(pageNum < SCREEN_PAGE_NUM);
	if (pageNum == 0 || pageNum == 1)
		_forceFullUpdate = true;
	// The pages are not there before the game sets the screen up.  The
	// destructor of the engine cleans the screen up whatever the run did,
	// and a run that stopped before the screen was made must not die on
	// the null pointer of a page.
	if (getPagePtr(pageNum) != nullptr)
		memset(getPagePtr(pageNum), 0, _screenPageSize);
	clearOverlayPage(pageNum);
	// The true colour frame is the frame of the page: the figures of the
	// pack and the art of the room that the page held are gone with the
	// page.  Without this the figures of the level stayed in the frame
	// buffer over the interface of the game (the report of the operator
	// of the 15th of December: after the dialogue of the guard the
	// elements of the level were drawn over the interface).
	clearTrueColour(pageNum);
}

int Screen::setCurPage(int pageNum) {
	assert(pageNum < SCREEN_PAGE_NUM);
	int previousPage = _curPage;
	_curPage = pageNum;
	return previousPage;
}

void Screen::clearCurPage() {
	if (_curPage == 0 || _curPage == 1)
		_forceFullUpdate = true;
	// The page is not there before the game sets the screen up: the same
	// guard as in clearPage.
	if (getPagePtr(_curPage) != nullptr)
		memset(getPagePtr(_curPage), 0, _screenPageSize);
	clearOverlayPage(_curPage);

	// The pack of the PNGs: the figures that the page held are gone with
	// the page.
	clearTrueColour(_curPage);
}

void Screen::copyWsaRect(int x, int y, int w, int h, int dimState, int plotFunc, const uint8 *src,
						int unk1, const uint8 *unkPtr1, const uint8 *unkPtr2) {
	// the census of the draws (the wave W9): the animation of the moment
	traceWsaDraw();

	// The pack of the PNGs: the frame of the animation is drawn in true
	// colour, out of the pack, and not into the page of 8 bit indices.
	// The draw must be a plain one: the picture of the pack is the frame
	// as it is in the file, the transparent pixels of the frame are the
	// pixels of the index 0, and the table of the transparency must not
	// change anything.
	if (_trueColour) {
		if (!_wsaMember.empty()) {
			const ScreenDim *wsaDim = getScreenDim(dimState);
			const int wsaDimX1 = wsaDim->sx << 3;
			const int wsaDimX2 = wsaDimX1 + (wsaDim->w << 3);
			const int wsaDimY1 = wsaDim->sy;
			const int wsaDimY2 = wsaDimY1 + wsaDim->h;
			// The screen cuts the frame the way the draw of 1994 cuts it:
			// the part of the frame that is out of the screen is not
			// drawn, the rest of it is drawn where it is.
			//
			// The frame of the spell of the lightning is cut by the right
			// edge of the screen: the members LITNING1.WSA and
			// LITNING2.WSA carry the offset 15 in their header, and the
			// frame of them is 224 pixels wide, so the frame goes from
			// the pixel 108 to the pixel 332, and the screen is 320
			// pixels wide.  The frame of them was not drawn at all
			// before, and the spell of the lightning had no animation on
			// the first two levels of the spell.
			int drawX = x, drawY = y, drawW = w, drawH = h;
			int cutX = 0, cutY = 0;
			if (drawX < wsaDimX1) {
				cutX = wsaDimX1 - drawX;
				drawW -= cutX;
				drawX = wsaDimX1;
			}
			if (drawY < wsaDimY1) {
				cutY = wsaDimY1 - drawY;
				drawH -= cutY;
				drawY = wsaDimY1;
			}
			if (drawX + drawW > wsaDimX2)
				drawW = wsaDimX2 - drawX;
			if (drawY + drawH > wsaDimY2)
				drawH = wsaDimY2 - drawY;
			const bool frameVisible = drawW > 0 && drawH > 0;
			const bool wholeFrame = frameVisible && cutX == 0 && cutY == 0 &&
			                        drawW == w && drawH == h;
			// The plot 0 writes every pixel of the frame: the picture of
			// the pack is opaque there, and the pixels of the index 0 are
			// the colour of the index 0 of the palette of the screen.  The
			// plot 4 writes the pixels that are not transparent.
			bool plainPlot = false;
			bool opaquePlot = false;
			// The plot that the frame of the pack is drawn with: the plot of
			// the draw of 1994, unless the draw of 1994 does not apply it.
			int packPlot = plotFunc;
			if (_wsaPackOnly) {
				if (_wsaOffscreen) {
					// The frame of the animation is out of the pack: there is
					// no frame of 1994 to compare the table of the
					// transparency with, so only the plots that need no table
					// are served.
					// The table of the transparency of the draw of 1994 is
					// applied to the index that the colour of the picture gives,
					// so every plot of the draw of 1994 is served out of the pack.
					plainPlot = (plotFunc == 0 || plotFunc == 1 ||
					             plotFunc == 4 || plotFunc == 5);
					opaquePlot = (plotFunc == 0 || plotFunc == 1);
				} else {
					// The draw of 1994 does not decode the frame into the buffer
					// of the offscreen: it writes the pixels of the delta of the
					// frame into the page of the indices and leaves the rest of the
				// page alone.  There is no plot in that path, and the pixels
					// that the frame does not hold are not written: the frame of
					// the pack holds the pixels that the deltas of the member
				// wrote, and no delta of the corpus writes a zero (the
					// measure of the corpus: 337 members of the WSA, 0 pixels
					// written with a zero).
					plainPlot = true;
					opaquePlot = false;
					packPlot = 0;
				}
			} else {
				plainPlot = (plotFunc == 4);
				if (plotFunc == 5) {
					// The table of the transparency must not change anything for
					// the pixels of the frame that are drawn: the frame of the
					// pack is the frame as it is in the file.
					plainPlot = true;
					for (int i = 0; i < w * h && plainPlot; i++) {
						if (unkPtr1 && unkPtr1[src[i]] != 0xFF)
							plainPlot = false;
					}
				}
			}
			// The census of the pack (the wave W9-CONNECT): the reason why
			// the frame of the animation is not drawn out of the pack.
			char whyBuffer[128];
			const char *why = "drawn out of the pack";
			bool packDrawn = false;
			if (!frameVisible)
				why = "the frame is out of the screen";
			else if (!plainPlot) {
				snprintf(whyBuffer, sizeof(whyBuffer),
					"the draw of the frame is not a plain one (the plot %d)", plotFunc);
				why = whyBuffer;
			}
			else if (!_wsaComposite.empty() ? !packServesComposite(_wsaComposite.str())
			                              : !packServesMember(_wsaMember.str())) {
				// The pack holds another copy of the member: the copy of the
				// container that the engine does not read.
				why = "the pack holds another copy of the member";
			}
			else {
				if (getenv("LOL_TRACE_DRAW"))
					fprintf(stderr, "WSA: member %s frame %d plot %d at %d,%d %dx%d whole %d opaque %d page %d\n",
					        _wsaMember.c_str(), _wsaFrame, plotFunc, x, y, w, h,
					        wholeFrame ? 1 : 0, opaquePlot ? 1 : 0, _curPage);
				// The picture of the pack holds the frame of the movie at
				// the place of the composite of the scene, and the part of
				// the frame that the screen cuts is at the place of the cut
				// in the picture of the pack.
				packDrawn = drawPackFigure(_curPage, _wsaComposite.empty() ? _wsaMember.c_str()
				                                                 : _wsaComposite.c_str(),
				                        _wsaFrame, drawX, drawY, drawW, drawH,
					opaquePlot, !opaquePlot, &why, packPlot, unkPtr1, unkPtr2,
					_wsaComposite.empty() ? _wsaMember.c_str() : _wsaComposite.c_str(),
					(_wsaComposite.empty() ? 0 : _wsaSrcX) + cutX,
					(_wsaComposite.empty() ? 0 : _wsaSrcY) + cutY);
			}

			// The frame that was drawn out of the pack is a change of the
			// screen: the rectangle of the frame is dirty and the overlay is
			// cleared.  The 8 bit path does the same at the end of this
			// function, and the counter of the frames of the host must count
			// the same moments in the two paths.
			if (packDrawn) {
				if (_curPage == 0 || _curPage == 1)
					addDirtyRect(drawX, drawY, drawW, drawH);
				if (!_use16ColorMode)
					clearOverlayRect(_curPage, drawX, drawY, drawW, drawH);
			}

			_packCensus[why]++;
		}
	}

	// The frame of the animation is out of the pack: the page of the
	// indices has no frame of 1994 to hold, and the picture of the pack is
	// the frame.
	if (_wsaPackOnly)
		return;

	// The trace of the frame of 1994: the first pixels of the frame that the
	// draw of the animation uses.  The tool of the wave W9 compares them
	// with the picture of the pack.
	if (src && getenv("LOL_TRACE_DRAW")) {
		const ScreenDim *traceDim = getScreenDim(dimState);
		fprintf(stderr, "WSAFRAME: member %s frame %d at %d,%d %dx%d dim %d,%d %dx%d first",
		        _wsaMember.c_str(), _wsaFrame, x, y, w, h,
		        traceDim->sx << 3, traceDim->sy, traceDim->w << 3, traceDim->h);
		for (int i = 0; i < 16; i++)
			fprintf(stderr, " %d", src[i]);
		fprintf(stderr, "\n");
	}

	uint8 *dstPtr = getPagePtr(_curPage);
	uint8 *origDst = dstPtr;

	const ScreenDim *dim = getScreenDim(dimState);
	int dimX1 = dim->sx << 3;
	int dimX2 = dim->w << 3;
	dimX2 += dimX1;

	int dimY1 = dim->sy;
	int dimY2 = dim->h;
	dimY2 += dimY1;

	int temp = y - dimY1;
	if (temp < 0) {
		if ((temp += h) <= 0)
			return;
		else {
			SWAP(temp, h);
			y += temp - h;
			src += (temp - h) * w;
		}
	}

	temp = dimY2 - y;
	if (temp <= 0)
		return;

	if (temp < h)
		h = temp;

	int srcOffset = 0;
	temp = x - dimX1;
	if (temp < 0) {
		temp = -temp;
		srcOffset = temp;
		x += temp;
		w -= temp;
	}

	int srcAdd = 0;

	temp = dimX2 - x;
	if (temp <= 0)
		return;

	if (temp < w) {
		SWAP(w, temp);
		temp -= w;
		srcAdd = temp;
	}

	dstPtr += y * SCREEN_W + x;
	uint8 *dst = dstPtr;

	if (_curPage == 0 || _curPage == 1)
		addDirtyRect(x, y, w, h);

	if (!_use16ColorMode)
		clearOverlayRect(_curPage, x, y, w, h);

	temp = h;
	int curY = y;
	while (h--) {
		src += srcOffset;
		++curY;
		int cW = w;

		switch (plotFunc) {
		case 0:
			memcpy(dst, src, cW);
			src += cW;
			break;

		case 1:
			while (cW--) {
				uint8 d = *src++;
				uint8 t = unkPtr1[d];
				if (t != 0xFF)
					d = unkPtr2[*dst + (t << 8)];
				*dst++ = d;
			}
			break;

		case 4:
			while (cW--) {
				uint8 d = *src++;
				if (d)
					*dst = d;
				++dst;
			}
			break;

		case 5:
			while (cW--) {
				uint8 d = *src++;
				if (d) {
					uint8 t = unkPtr1[d];
					if (t != 0xFF)
						d = unkPtr2[*dst + (t << 8)];
					*dst = d;
				}
				++dst;
			}
			break;

		case 8:
		case 9:
			while (cW--) {
				uint8 d = *src++;
				uint8 t = _shapePages[0][dst - origDst] & 7;
				if (unk1 < t && (curY > _maskMinY && curY < _maskMaxY))
					d = _shapePages[1][dst - origDst];
				*dst++ = d;
			}
			break;

		case 12:
		case 13:
			while (cW--) {
				uint8 d = *src++;
				if (d) {
					uint8 t = _shapePages[0][dst - origDst] & 7;
					if (unk1 < t && (curY > _maskMinY && curY < _maskMaxY))
						d = _shapePages[1][dst - origDst];
					*dst++ = d;
				} else {
					d = _shapePages[1][dst - origDst];
					*dst++ = d;
				}
			}
			break;

		default:
			break;
		}

		dst = (dstPtr += SCREEN_W);
		src += srcAdd;
	}
}

template <typename T> int Screen::getPagePixelImpl(int pageNum, int x, int y) {
	assert(pageNum < SCREEN_PAGE_NUM);
	assert(x >= 0 && x < SCREEN_W && y >= 0 && y < _screenHeight);
	if (sizeof(T) == 1)
		return _pagePtrs[pageNum][y * SCREEN_W + x];
	else
		return static_cast<int>(reinterpret_cast<T*>(_pagePtrs[pageNum])[y * SCREEN_W + x]);
}

template<typename T>
void Screen::setPagePixelImpl(int pageNum, int x, int y, uint8 color) {
	assert(pageNum < SCREEN_PAGE_NUM);
	assert(x >= 0 && x < SCREEN_W && y >= 0 && y < _screenHeight);

	if (pageNum == 0 || pageNum == 1)
		addDirtyRect(x, y, 1, 1);

	// The pixel covers the figure of the pack that was under it.
	clearTrueColourRect(pageNum, x, y, 1, 1);

	if (sizeof(T) == 1) {
		if (_4bitPixelPacking) {
			color &= 0x0F;
			color |= (color << 4);
		} else if (_renderMode == lol::kRenderCGA) {
			color &= 0x03;
		} else if (_use16ColorMode || (_renderMode == lol::kRenderEGA && !_useHiResEGADithering)) {
			color &= 0x0F;
		}
		_pagePtrs[pageNum][y * SCREEN_W + x] = color;
	} else {
		reinterpret_cast<T*>(_pagePtrs[pageNum])[y * SCREEN_W + x] = reinterpret_cast<T*>(_hiColorNativePalettes)[color];
	}
}

void Screen::fadeFromBlack(int delay, const UpdateFunctor *upFunc) {
	fadePalette(getPalette(0), delay, upFunc);
}

void Screen::fadeToBlack(int delay, const UpdateFunctor *upFunc) {
	if (_renderMode == lol::kRenderEGA)
		return;

	Palette pal(getPalette(0).getNumColors());
	fadePalette(pal, delay, upFunc);
}

void Screen::fadePalette(const Palette &pal, int delay, const UpdateFunctor *upFunc) {

	// The diagnostic of the fade: the palette of the screen the fade starts
	// from and the palette it goes to.  The two paths must start the fade
	// of the same scene from the same palette, or the steps of the fade
	// are different ones and the trajectory of the publications differs.
	uint32 fadeSeq;
	{
		static unsigned fadeSeqCounter = 0;
		fadeSeq = fadeSeqCounter++;
		fprintf(stderr, "FADEIN: seq %u screen %08x target %08x delay %d tc %d\n",
		        fadeSeq, paletteHash(*_screenPalette), paletteHash(pal), delay,
		        (int)_trueColour);
	}

	if (_renderMode == lol::kRenderEGA || _internalBytesPerPixel > 1)
		setScreenPalette(pal);

	updateScreen();

	if (_renderMode == lol::kRenderCGA || _renderMode == lol::kRenderEGA || _internalBytesPerPixel > 1)
		return;

	int diff = 0, delayInc = 0;
	getFadeParams(pal, delay, delayInc, diff);

	// The fade of the frame of the true colour path is a per pixel one:
	// the palette of the screen is not ramped, the frame is mixed
	// between the two ends of the fade.  The two ends are the palette
	// of the screen at the start of the fade and the palette the fade
	// goes to, in the 8 bit form the frame is composed with.
	if (_trueColour) {
		uint8 maxDiff = 0;
		for (int i = 0; i < pal.getNumColors() * 3; ++i) {
			const int d = ABS(pal[i] - (*_screenPalette)[i]);
			if (d > maxDiff)
				maxDiff = (uint8)d;
		}

		// The number of the steps of the fade is the number of the steps
		// of the 8 bit path: the palette of the 8 bit path moves every
		// entry by diff, so the entry that is the farthest needs
		// maxDiff/diff steps.  The counter of the frames of the host
		// must count the same moments in the two paths.
		_tcFadeNum = (diff > 0) ? ((maxDiff + diff - 1) / diff) : 0;
		_tcFadeStep = 0;

		memcpy(_tcFadeSrcPal8, _screenPalette8, sizeof(_tcFadeSrcPal8));
		memset(_tcFadeTgtPal8, 0, sizeof(_tcFadeTgtPal8));
		for (int i = 0; i < pal.getNumColors(); ++i) {
			_tcFadeTgtPal8[i * 3 + 0] = (pal[i * 3 + 0] * 0xFF) / 0x3F;
			_tcFadeTgtPal8[i * 3 + 1] = (pal[i * 3 + 1] * 0xFF) / 0x3F;
			_tcFadeTgtPal8[i * 3 + 2] = (pal[i * 3 + 2] * 0xFF) / 0x3F;
		}

		// The direction and the step of the ramp of the figures that
		// carry a palette of their own: the numeric ramp is kept for
		// them, they are not entries of the palette of the scene.
		int target = 0;
		int current = 0;
		for (int i = 0; i < pal.getNumColors() * 3; i++) {
			target += pal[i];
			current += (*_screenPalette)[i];
		}
		_tcFadeDir = (target > current) ? 1 : ((target < current) ? -1 : 0);
		_tcFadeOffset = 0;
		_tcFadeSteps = 0;
		_tcFadeDiff = diff;

		// The art of the factor 4 does not go through the entries of the
		// palette of the screen: the colours of the picture of the factor 4
		// are the colours of the upscale.  The fade and the lamp are applied
		// to it numerically.
		//
		// The fade to the black takes the art to the black and the fade from
		// the black brings it back from it, with the share of the fade that
		// the layer of the indices takes.  The lamp is a scale of the palette
		// of the screen: the art is scaled by the same factor, so the art and
		// the layer of the indices are of the same brightness.  A palette of
		// another scene leaves the art as it is: the art carries a palette of
		// its own.
		resetArtFadeFactors();
		if (paletteIsBlack(*_screenPalette)) {
			// The fade from the black.
			for (int ch = 0; ch < 3; ch++)
				_tcArtSrcMul[ch] = 0;
		} else if (paletteIsBlack(pal)) {
			// The fade to the black.
			for (int ch = 0; ch < 3; ch++)
				_tcArtTgtMul[ch] = 0;
		} else if (_tcLampFactor != 256) {
			// The lamp.
			for (int ch = 0; ch < 3; ch++)
				_tcArtTgtMul[ch] = _tcLampFactor;
		}

		// The frame of the start of the fade: the share of the fade
		// that is done is zero.
		dumpFadeFrame(fadeSeq, 0);

		// The acceptance of the art of the factor 4: the frame of the start
		// of the fade is the frame that the fade goes from, and the art of
		// it is the art of the factor 4 before the fade.
		_tcFadeSeq = fadeSeq;
		artFadeAcceptance(fadeSeq, 0, _tcFadeNum, 0, 1, _tcSurface.data(),
		                   tcFramePitch());
	}

	int delayAcc = 0;
	_inFade = true;
	while (!_vm->shouldQuit()) {
		delayAcc += delayInc;

		// The step of the fade: in the true colour path the palette is
		// not ramped, the frame is mixed by one more share of the
		// fade.  The number of the steps is the number of the steps of
		// the 8 bit path, so the two paths take the same time and the
		// counter of the frames of the host counts the same moments.
		int refreshed = 0;
		if (_trueColour) {
			if (_tcFadeStep < _tcFadeNum) {
				_tcFadeStep++;
				refreshed = 1;

				// The palette of the end of the fade is published
				// once, at the last step: the publication of the
				// palette does not change during the fade any more.
				if (_tcFadeStep == _tcFadeNum)
					setScreenPalette(pal);
			}
		} else {
			// The 8 bit path: the palette of the screen is ramped.
			_tcFadeNum = 0;
			refreshed = fadePalStep(pal, diff);
		}

		// The step of the ramp of the frame, in the 8 bit form: the step
		// of the palette is in the 6 bit form.  The ramp is the one of
		// the figures that carry a palette of their own.
		if (_trueColour && _tcFadeDir != 0) {
			_tcFadeOffset += (diff * 255) / 63;
			_tcFadeSteps++;
		}

		if (upFunc && upFunc->isValid())
			(*upFunc)();
		else if (_trueColour) {
			// The frame is presented at every step of the fade.  The
			// flags of the update are not touched: the 8 bit path does
			// not touch them in the fade either (the surface of the
			// corpus is an 8 bit one, so the fade of the 8 bit path
			// presents the screen without going through updateScreen),
			// and the update that follows the fade presents a frame in
			// the 8 bit path and in the true colour path alike.  The
			// counter of the frames of the host must count the same
			// moments in the two paths.
			presentTrueColour();
		}
		else if (_outputPixelFormat.bytesPerPixel > 1)
			updateScreen();
		else {
			updateBackendScreen(true);
		}

		if (_trueColour)
			dumpFadeFrame(fadeSeq, _tcFadeStep);

		if (!refreshed)
			break;

		_vm->delay((delayAcc >> 8) * 1000 / 60);
		delayAcc &= 0xFF;
	}

	// In case we should quit we setup the final palette here. This avoids
	// ugly palette glitches when quitting while fading. This can for example
	// be noticed when quitting while viewing the family album in Kyra3.
	if (_vm->shouldQuit()) {
		setScreenPalette(pal);
	}

	// The fade of the frame is over: the frames are composed with the
	// palette of the screen again.
	_tcFadeNum = 0;
	resetArtFadeFactors();

	_inFade = false;

	// The palette of the screen is the palette of the scene again: the
	// fade is over, and the palette it went to is published.
	updateScenePalette();
}

void Screen::getFadeParams(const Palette &pal, int delay, int &delayInc, int &diff) {
	uint8 maxDiff = 0;

	for (int i = 0; i < pal.getNumColors() * 3; ++i) {
		diff = ABS(pal[i] - (*_screenPalette)[i]);
		maxDiff = MAX<uint8>(maxDiff, diff);
	}

	delayInc = (delay << 8) & 0x7FFF;
	if (maxDiff != 0)
		delayInc /= maxDiff;

	delay = delayInc;
	for (diff = 1; diff <= maxDiff; ++diff) {
		if (delayInc >= 512)
			break;
		delayInc += delay;
	}
}

int Screen::fadePalStep(const Palette &pal, int diff) {
	// The ramp of the palette of the screen: the palette of the screen is
	// published at every step of the fade.  The trajectory of the
	// publications must be the one of the 8 bit path, or the same frame
	// limit is not the same moment of the game.
	_internFadePalette->copy(*_screenPalette);

	bool needRefresh = false;

	for (int i = 0; i < pal.getNumColors() * 3; ++i) {
		int c1 = pal[i];
		int c2 = (*_internFadePalette)[i];
		if (c1 != c2) {
			needRefresh = true;
			if (c1 > c2) {
				c2 += diff;
				if (c1 < c2)
					c2 = c1;
			}

			if (c1 < c2) {
				c2 -= diff;
				if (c1 > c2)
					c2 = c1;
			}

			(*_internFadePalette)[i] = (uint8)c2;
		}
	}

	if (needRefresh)
		setScreenPalette(*_internFadePalette);

	return needRefresh ? 1 : 0;
}

void Screen::setPaletteIndex(uint8 index, uint8 red, uint8 green, uint8 blue) {
	Palette &pal = getPalette(0);

	const int offset = index * 3;

	if (pal[offset + 0] == red && pal[offset + 1] == green && pal[offset + 2] == blue)
		return;

	pal[offset + 0] = red;
	pal[offset + 1] = green;
	pal[offset + 2] = blue;

	setScreenPalette(pal);
}

void Screen::getRealPalette(int num, uint8 *dst) {
	const int colors = _use16ColorMode ? 16 : (_isAmiga ? 32 : 256);
	const uint8 *palData = getPalette(num).getData();

	if (!palData) {
		memset(dst, 0, colors * 3);
		return;
	}

	for (int i = 0; i < colors; ++i) {
		dst[0] = (palData[0] * 0xFF) / 0x3F;
		dst[1] = (palData[1] * 0xFF) / 0x3F;
		dst[2] = (palData[2] * 0xFF) / 0x3F;
		dst += 3;
		palData += 3;
	}
}

void Screen::setScreenPalette(const Palette &pal) {
	uint8 screenPal[256 * 3];
	_screenPalette->copy(pal);

	// The palette of the screen in the form the host gets: the entries that
	// the publication does not touch keep the colour they had, the way the
	// palette of the host keeps it.  The buffer must not carry the rubbish
	// of the stack: the digest of the palette is the name of it in the pack
	// of the PNGs, and the rubbish would make a name that is of no palette.
	memcpy(screenPal, _screenPalette8, sizeof(screenPal));

	for (int i = 0; i < pal.getNumColors(); ++i) {
		screenPal[3 * i + 0] = (pal[i * 3 + 0] * 0xFF) / 0x3F;
		screenPal[3 * i + 1] = (pal[i * 3 + 1] * 0xFF) / 0x3F;
		screenPal[3 * i + 2] = (pal[i * 3 + 2] * 0xFF) / 0x3F;
	}

	_paletteChanged = true;
	// The frame of the wide field is the indices of the palette: it is made
	// again when the palette changes (wave W42.55).
	_frameDirty = true;
	publishPalette(screenPal, 0, pal.getNumColors());

	// The palette of the screen in the form the host gets: the pack of the
	// PNGs is keyed by the digest of it.
	memcpy(_screenPalette8, screenPal, sizeof(_screenPalette8));
	_screenPaletteKnown = true;

	// The true colour path: the figures of the pack are the indices of the
	// pixels, and the palette of the screen colours them when the frame is
	// composed.  A palette of a fade is a step of the ramp of the frame,
	// and the palette of the scene does not change with it: the palette of
	// the scene follows the palette of the screen when the fade is over
	// (updateScenePalette).
	if (_trueColour) {
		if (!_inFade)
			updateScenePalette();

		// The frame of the pack that the run asked for: it is drawn when
		// the scene has its palette.
		if (_packFramePending && _packFrameKey == "auto") {
			std::string error;
			if (drawPackFrame(_packFrameMember, _packFrameNo, _packFrameX, _packFrameY, &error))
				_packFramePending = false;
			else
				fprintf(stderr, "ERROR: the frame of the pack could not be drawn: %s\n", error.c_str());
		}
	}
}

// --- the census of the draws (the wave W9) ---
//
// Every figure that reaches the screen is written down with the member of
// the pack it comes from and with the palette that is in effect at that
// moment.  The key of the palette is the index of the publication of the
// palette to the host: the host dumps every publication of the palette
// (LinuxHost::setPalette, host/linux/lol_host_linux.cpp), so the dump NNN
// is the palette of the screen after the publication NNN, and that is the
// palette the figure is drawn with.

void Screen::notePageMember(int pageNum, const uint8 *pageData, const char *member) {
	if (!pageData || !member)
		return;

	_pageMembers[pageData] = member;

	// the census of the draws (the wave W9): the page carries the member
	// that was put into it.  The copy of the region moves the pixels of the
	// page and the name with it: the copy itself is not traced.  The line
	// is written when the owner of the page changes, so that the log holds
	// one line per change and not one line per load.
	std::map<int, lol::String>::iterator it = _pageOwner.find(pageNum);
	if (it == _pageOwner.end() || it->second != member) {
		_pageOwner[pageNum] = member;
		fprintf(stderr, "PAGE: page %d member %s\n", pageNum, member);
	}
}

void Screen::noteShapeOrigin(const uint8 *shapeData, const char *member, int frame) {
	if (!shapeData || !member)
		return;

	DrawOrigin origin;
	origin.member = member;
	origin.frame = frame;
	_shapeOrigins[shapeData] = origin;
}

lol::String Screen::pageMember(const uint8 *pageData) const {
	std::map<const uint8 *, lol::String>::const_iterator it = _pageMembers.find(pageData);
	if (it == _pageMembers.end())
		return lol::String();

	return it->second;
}

void Screen::setWsaDraw(const char *member, int frame, bool packOnly, bool offscreen,
                        const char *composite, int srcX, int srcY, bool sceneComposite) {
	_wsaMember = member ? member : "";
	_wsaFrame = frame;
	_wsaPackOnly = packOnly;
	_wsaOffscreen = offscreen;
	_wsaComposite = composite ? composite : "";
	_wsaSrcX = srcX;
	_wsaSrcY = srcY;
	_wsaSceneComposite = sceneComposite;
}

// The pack of the PNGs: the composite of a scene is a member of the pack
// that no container of the game holds: the copy of the member of the
// container of the movie is the copy of the composite.
bool Screen::packServesComposite(const std::string &member) const {
	if (member.empty())
		return false;

	return _pack.firstOf(member, "") != nullptr;
}

// The pack of the PNGs: a movie that the engine draws into the page of the
// indices is a movie whose deltas are laid over the picture that is already
// on the page (the runtime of 1994, WSAMovie_v1::processFrame): the page is
// XORed with the values of the delta of the frame.
//
// The pack holds the delta of every frame of such a movie: the colour of a
// pixel of the picture of the pack is the colour of the value of the delta,
// and the index of the value is found with the palette the picture was baked
// with (tcRgbIndexOf).  The values of the delta are XORed over the page of the
// indices, and the picture of the page is under the frame.
bool Screen::applyPackDelta(int pageNum, const std::string &member, uint32 frame,
							int x, int y, int w, int h, bool write) {
	if (!_trueColour)
		return false;

	if (pageNum < 0 || pageNum >= SCREEN_PAGE_NUM)
		return false;

	const lol::PackEntry *entry = findPackFigure(member, frame);
	if (!entry)
		return false;

	// The size of the picture of the pack is the size of the frame: the
	// picture of the factor 4 has four times the pixels of the frame, and
	// the picture of the factor 1 (the fallback of the member that has no
	// picture of the factor 4) has one pixel for the cell.
	const int scale = _contentScale;
	const bool hasX4 = (scale > 1 && !entry->pngX4.empty());
	const int picScale = hasX4 ? scale : 1;
	const int picWidth = hasX4 ? (int)entry->widthX4 : (int)entry->width;
	const int picHeight = hasX4 ? (int)entry->heightX4 : (int)entry->height;
	if (picWidth != w * picScale || picHeight != h * picScale)
		return false;

	// The picture of the factor 1 of the member: the page of the indices
	// holds its indices, the way it holds them at the scale of 1.  The
	// colours of the picture of the factor 4 are the colours of the
	// upscale, and they are not the colours of the palette of the scene:
	// the index of such a colour is not found, and the cell of the page
	// keeps the colour that was under it (the black pixels of the wave
	// W42.41).
	//
	// The picture of the factor 4 of a movie that is drawn into the page is
	// not drawn at all: the deltas of the frames are laid over the page the
	// way of 1994, and the XOR of two colours is not a colour.
	const std::string cacheKey = entry->key() + ";" + entry->pak;
	const lol::PngImage *picture = nullptr;
	int imgScale = 1;
	if (scale > 1) {
		picture = tcBasePicture(cacheKey, entry);
		if (picture && ((int)picture->width != w || (int)picture->height != h))
			picture = nullptr;
	}
	if (!picture) {
		picture = tcPicture(cacheKey, entry);
		if (!picture)
			return false;
		imgScale = (scale > 1 && (int)picture->width == w * scale) ? scale : 1;
	}

	const lol::PngImage &image = *picture;
	if (image.width != w * imgScale || image.height != h * imgScale)
		return false;

	// The rectangle of the frame is the rectangle of the draw of 1994: the
	// page is asked for the way the runtime of 1994 asks for it, and the
	// rectangle is dirty (the estimate of the time of the update of the
	// screen counts it, and the clock of the game must count the same
	// moments in the two paths).
	uint8 *page = getPageRect(pageNum, x, y, w, h);
	if (!page)
		return false;

	for (int row = 0; row < h; row++) {
		const int py = y + row;
		if (py < 0 || py >= _screenHeight)
			continue;
		for (int col = 0; col < w; col++) {
			const int px = x + col;
			if (px < 0 || px >= SCREEN_W)
				continue;

			// The picture of the factor 4 is taken back to the cells of the
			// game: the page of 1994 holds one index for the cell.
			const uint8 *src = &image.pixels[((size_t)(row * imgScale) * image.width +
											(col * imgScale)) * 4];
			// The transparent pixel of the pack is the pixel the program of
			// the frame does not write: the page keeps the picture it has.
			if (src[3] != 255)
				continue;

			// The index of the value of the delta: the picture of the pack
			// holds the colour of the value, and the index is found with the
			// palette the picture was baked with.
			const uint32 rgb = ((uint32)src[0] << 16) | ((uint32)src[1] << 8) |
			                   (uint32)src[2];
			const int idx = tcRgbIndexOf(member, rgb);
			if (idx < 0)
				continue;

			const size_t at = (size_t)row * SCREEN_W + col;
			if (write)
				page[at] = (uint8)idx;
			else
				page[at] ^= (uint8)idx;
		}
	}

	// The frame went straight into the page: the picture of the page is the
	// picture of the frame now.  The composition of the screen in true
	// colour must take the page and not the figure of the pack that was
	// under the rectangle of the frame.
	clearTrueColourRect(pageNum, x, y, w, h);

	return true;
}

bool Screen::applyPackComposite(int pageNum, const std::string &member, uint32 frame,
								int x, int y, int w, int h, bool write) {
	if (!_trueColour)
		return false;

	if (pageNum < 0 || pageNum >= SCREEN_PAGE_NUM)
		return false;

	const lol::PackEntry *entry = findPackFigure(member, frame);
	if (!entry)
		return false;

	// The picture of the pack is decoded once and kept: the animation that
	// is drawn again and again must not decode its picture again.
	const std::string cacheKey = entry->key() + ";" + entry->pak;
	const lol::PngImage *picture = tcPicture(cacheKey, entry);
	if (!picture)
		return false;

	const lol::PngImage &image = *picture;

	// The picture of the pack is the picture of the screen: the movie is
	// drawn over it, and the parts of the movie that are outside of the
	// screen are cut off, the way of 1994.
	//
	// The picture of the factor 4 has four times the pixels of the screen,
	// and the picture of the factor 1 (the fallback of the member that has
	// no picture of the factor 4) has one pixel for the cell.
	const int scale = _contentScale;
	const int picWidth = (scale > 1 && entry->widthX4 != 0) ? (int)entry->widthX4
	                                                          : (int)entry->width;
	const int picHeight = (scale > 1 && entry->heightX4 != 0) ? (int)entry->heightX4
	                                                            : (int)entry->height;
	const int picScale = (scale > 1 && (int)image.width == picWidth &&
	                      (int)image.height == picHeight)
	                     ? scale
	                     : 1;

	// The picture of the pack is the picture of the screen: the composite of
	// a scene is the whole frame of the screen, and the rectangle of the
	// draw of 1994 is a part of it.  A member that is smaller than the
	// screen is drawn at the place of the draw of 1994 (the planes of 176
	// pixels of the rooms and the small members of the cinematics): the
	// picture of the pack is not refused, it is put into the blocks of the
	// cells of the place of the draw.
	const bool wholeScreen = (int)image.width >= SCREEN_W * picScale &&
	                         (int)image.height >= _screenHeight * picScale;
	if (!wholeScreen && ((int)image.width <= 0 || (int)image.height <= 0))
		return false;

	// The place of the picture in the frame of the screen: the picture of a
	// composite is the frame of the screen itself, and the picture of a
	// member that is smaller than the screen starts at the place of the
	// draw.
	const int artOriginX = wholeScreen ? 0 : x;
	const int artOriginY = wholeScreen ? 0 : y;

	// The picture of the factor 1 of the member: the page of the indices
	// holds its indices, the way it holds them at the scale of 1.  The
	// colours of the picture of the factor 4 are the colours of the upscale,
	// and they are not the colours of the palette of the scene: the index of
	// such a colour is not found, and the cell of the page keeps the colour
	// that was under it (the black pixels of the wave W42.41).
	const lol::PngImage *base = nullptr;
	if (scale > 1 && picScale == scale) {
		base = tcBasePicture(cacheKey, entry);
		if (base && ((int)base->width != SCREEN_W || (int)base->height < _screenHeight))
			base = nullptr;
	}
	const lol::PngImage &legacyImage = base ? *base : image;
	const int legacyScale = base ? 1 : picScale;
	// The place of the picture of the factor 1 in the frame of the screen:
	// the picture of the member is the frame of the screen itself, and the
	// picture of a member that is smaller than the screen starts at the
	// place of the draw.
	const bool legacyWholeScreen = (int)legacyImage.width >= SCREEN_W * legacyScale &&
	                               (int)legacyImage.height >= _screenHeight * legacyScale;
	const int legacyOriginX = legacyWholeScreen ? 0 : x;
	const int legacyOriginY = legacyWholeScreen ? 0 : y;

	// The rectangle of the frame is the rectangle of the draw of 1994: the
	// page is asked for the way the runtime of 1994 asks for it, and the
	// rectangle is dirty (the estimate of the time of the update of the
	// screen counts it, and the clock of the game must count the same
	// moments in the two paths).
	uint8 *page = getPageRect(pageNum, x, y, w, h);
	if (!page)
		return false;

	if (!write) {
		// The first draw of the movie is the draw of the base picture of
		// the member into the page of the visible screen: the picture of the
		// page is not written (the base picture of the corpus is empty,
		// and the whole frame of the screen is the picture of the page of
		// the draw), and the rectangle is dirty all the same.
		clearTrueColourRect(pageNum, x, y, w, h);
		return true;
	}

	// The frame of the true colour path: at the scale of 4 the picture of
	// the factor 4 goes into the blocks of the cells, the way the picture of
	// the background goes into them.
	const int buffer = _pageMapping[pageNum];
	std::vector<uint8> &tcPixels = _tcPixels[buffer];
	std::vector<uint8> &tcMask = _tcMask[buffer];
	std::vector<uint8> &tcIndex = _tcIndex[buffer];
	if (scale > 1 && tcPixels.empty()) {
		tcPixels.assign(trueColourCells() * tcCellBytes(), 0);
		tcMask.assign(trueColourCells(), 0);
		tcIndex.assign(trueColourCells(), 0);
	}
	const size_t blockBytes = tcCellBytes();

	// The movie covers the figures of the pack that the page held under the
	// rectangle of the frame: the clear is before the draw of the picture.
	clearTrueColourRect(pageNum, x, y, w, h);

	for (int row = 0; row < h; row++) {
		const int py = y + row;
		if (py < 0 || py >= _screenHeight)
			continue;
		for (int col = 0; col < w; col++) {
			const int px = x + col;
			if (px < 0 || px >= SCREEN_W)
				continue;

			// The colour of the cell: the colour of the picture of the
			// factor 1 (the colours of the palette of the scene).
			const int legacyX = (px - legacyOriginX) * legacyScale;
			const int legacyY = (py - legacyOriginY) * legacyScale;
			if (legacyX < 0 || legacyY < 0 || legacyX >= (int)legacyImage.width ||
			    legacyY >= (int)legacyImage.height)
				continue;
			const uint8 *src = &legacyImage.pixels[((size_t)legacyY * legacyImage.width +
													legacyX) * 4];
			// The transparent pixel of the pack is the pixel the frame does
			// not hold: the page keeps the picture it has.
			if (src[3] != 255)
				continue;

			// The index of the colour of the pixel: the picture of the pack
			// holds the colour of the pixel, and the index is found with the
			// palette the picture was baked with.
			const uint32 rgb = ((uint32)src[0] << 16) | ((uint32)src[1] << 8) |
			                   (uint32)src[2];
			const int idx = tcRgbIndexOf(member, rgb);
			if (idx < 0)
				continue;

			const size_t at = (size_t)row * SCREEN_W + col;
			page[at] = (uint8)idx;

			// The block of the cell: the pixels of the picture of the factor
			// 4.  The art goes with its own colour: the colour of the
			// upscale is the colour of the picture of the pack, and the
			// entry of the palette of the screen is not used for it.
			if (scale > 1 && picScale == scale) {
				const int bx = (px - artOriginX) * scale;
				const int by = (py - artOriginY) * scale;
				if (bx < 0 || by < 0 || bx + scale > (int)image.width ||
				    by + scale > (int)image.height)
					continue;
				const size_t abs = (size_t)py * SCREEN_W + px;
				uint8 *dst = &tcPixels[abs * blockBytes];
				memset(dst, 0, blockBytes);
				for (int sy = 0; sy < scale; sy++) {
					for (int sx = 0; sx < scale; sx++) {
						const size_t p = ((size_t)(by + sy) * image.width + (bx + sx)) * 4;
						uint8 *out = dst + ((size_t)sy * scale + sx) * 4;
						out[0] = image.pixels[p + 0];
						out[1] = image.pixels[p + 1];
						out[2] = image.pixels[p + 2];
						out[3] = 255;
					}
				}
				tcMask[abs] = 2;
				tcIndex[abs] = (uint8)idx;
			}
		}
	}

	return true;
}

// The census of the draws: it is asked for with the environment, so that
// the log of a run does not talk about the palettes of the draws.
static bool censusAsked() {
	static int census = -1;
	if (census < 0) {
		const char *env = getenv("LOL_CENSUS");
		census = (env && *env && strcmp(env, "0") != 0) ? 1 : 0;
	}
	return census != 0;
}

void Screen::traceDraw(const char *member, int frame) {
	// The draw is out of the file of 1994: the picture of it is out of the
	// pack of the PNGs (the line is the trace of the draws of the pack, and it
	// is not a refusal: the pack holds the picture of every frame that the
	// report of the operator of the 15th of December counted).
	fprintf(stderr, "DRAW: member %s frame %d: the picture is out of the pack of the PNGs (the file of 1994 is not read)\n", member, frame);

	// The census of the draws wants to know the palette of the screen
	// under every draw of a figure.  It is written only when the census is
	// asked for, so that the log of a run does not talk about palettes.
	if (censusAsked())
		fprintf(stderr, "CENSUS: member %s frame %d palette pub%d\n", member, frame, _palettePubIndex);
}

void Screen::traceShapeDraw(const uint8 *shapeData) {
	std::map<const uint8 *, DrawOrigin>::const_iterator it = _shapeOrigins.find(shapeData);
	if (it == _shapeOrigins.end())
		return;

	traceDraw(it->second.member.c_str(), it->second.frame);
}

void Screen::traceWsaDraw() {
	if (_wsaMember.empty())
		return;

	// The composite of the scene: the picture of the pack that the frame of
	// the animation is drawn out of.  It holds the background of the scene
	// and the frame of the animation in it.
	//
	// The trace of the draw of a movie that is a composite of the scene says
	// that the composite of the scene is the picture that the frame is drawn
	// out of (the report of the operator of the 15th of December: the line
	// "out of the pack of the PNGs" was read as a refusal, and it is not
	// one: the pack holds the picture of every frame that the movie draws).
	if (_wsaSceneComposite || !_wsaComposite.empty()) {
		const char *composite = _wsaComposite.empty() ? _wsaMember.c_str()
		                                              : _wsaComposite.c_str();
		fprintf(stderr, "COMPOSITE: the composite of the scene: member %s frame %d at %d,%d "
		        "(the picture is out of the pack of the PNGs, the file of 1994 is not read)\n",
		        composite, _wsaFrame, _wsaSrcX, _wsaSrcY);
		if (censusAsked())
			fprintf(stderr, "CENSUS: composite %s frame %d at %d,%d\n",
			        _wsaComposite.c_str(), _wsaFrame, _wsaSrcX, _wsaSrcY);
		return;
	}

	traceDraw(_wsaMember.c_str(), _wsaFrame);
}

void Screen::publishPalette(const uint8 *colors, int start, int count) {
	_host->setPalette(colors, start, count);

	// The index of the publication: the host dumps the palette of every
	// publication, so the dump NNN is the palette of the screen after the
	// publication NNN.
	_palettePubIndex = _palettePubCounter++;

	// The hash of the palette of the screen (in the 8 bit form the host
	// gets), so that the dump of the host can be checked against the
	// palette that the game believes in.  The palette of the screen does
	// not exist yet when the resolution is set, so the hash is 0 then.
	uint32 hash = 0;
	if (_screenPalette) {
		const uint8 *data = _screenPalette->getData();
		hash = 0x811c9dc5;
		for (int i = 0; i < _screenPalette->getNumColors() * 3; i++) {
			hash ^= (uint8)((data[i] * 0xFF) / 0x3F);
			hash *= 0x01000193;
		}
	}

	fprintf(stderr, "PALPUB: pub %d count %d start %d pal %08x\n", _palettePubIndex, count, start, hash);
}

// The palette of the scene: the palette of the screen, without the ramp
// of a fade over it.
//
// The palette of the scene is the palette of the screen when the fade is
// over: the fade publishes the palette it goes to at its last step, and the
// palette of the scene follows the palette of the screen then.
void Screen::updateScenePalette() {
	memcpy(_scenePalette8, _screenPalette8, sizeof(_scenePalette8));

	// The map from the colour of the base palette of the scene to the index
	// of its entry: the figures of the pack carry the colour of the entry
	// of the palette of the scene, and the index of the entry is what the
	// palette of the screen is made of.
	buildSceneIndex(_scenePalette8);

	// The figures of the pack are not drawn again: the index of the
	// colour of a figure is found in the palette the picture was baked with,
	// and not in the palette of the scene.  The colour of a figure is the
	// colour of the entry of the palette of the screen, so a new palette of
	// the scene changes the colour of the figures by itself.

	// The palette of the screen is the palette of the scene: the fade is
	// over, so the frame is at its own colours.  A step of a fade is a
	// palette of its own, and the ramp of the frame goes on with it.
	_tcFadeOffset = 0;
	_tcFadeDir = 0;
	_tcFadeSteps = 0;
}

void Screen::transposeScreenOutputY(int yAdd) {
	updateScreen();
	_yTransOffs = yAdd;
}

void Screen::enableDualPaletteMode(int splitY) {
	_dualPaletteModeSplitY = splitY;

	_forceFullUpdate = true;
	_dirtyRects.clear();

	// TODO: We might need to reset the mouse cursor

	updateScreen();
}

void Screen::disableDualPaletteMode() {
	_dualPaletteModeSplitY = 0;
	_forceFullUpdate = true;
}

void Screen::copyToPage0(int y, int h, uint8 page, uint8 *seqBuf) {
	assert(y + h <= _screenHeight);
	const uint8 *src = getPagePtr(page) + y * SCREEN_W;
	uint8 *dstPage = getPagePtr(0) + y * SCREEN_W;
	for (int i = 0; i < h; ++i) {
		for (int x = 0; x < SCREEN_W; ++x) {
			if (seqBuf[x] != src[x]) {
				seqBuf[x] = src[x];
				dstPage[x] = src[x];
			}
		}
		src += SCREEN_W;
		seqBuf += SCREEN_W;
		dstPage += SCREEN_W;
	}

	// The figures of the pack are the pixels of the page: the copy of the
	// sequence moves them with the pixels of 1994.
	if (_trueColour)
		copyTrueColour(page, 0, 0, y, 0, y, SCREEN_W, h, false);

	addDirtyRect(0, y, SCREEN_W, h);
	// This would remove the text in the end sequence of
	// the (Kyrandia 1) FM-TOWNS version.
	// Since this method is just used for the Seqplayer
	// this shouldn't be a problem anywhere else, so it's
	// safe to disable the call here.
	//clearOverlayRect(0, 0, y, SCREEN_W, h);
}

void Screen::copyRegion(int x1, int y1, int x2, int y2, int w, int h, int srcPage, int dstPage, int flags) {
	if (x2 < 0) {
		if (x2  <= -w)
			return;
		w += x2;
		x1 -= x2;
		x2 = 0;
	} else if (x2 + w >= SCREEN_W) {
		if (x2 > SCREEN_W)
			return;
		w = SCREEN_W - x2;
	}

	if (y2 < 0) {
		if (y2 <= -h)
			return;
		h += y2;
		y1 -= y2;
		y2 = 0;
	} else if (y2 + h >= _screenHeight) {
		if (y2 > _screenHeight)
			return;
		h = _screenHeight - y2;
	}

	const uint8 *src = getPagePtr(srcPage) + y1 * SCREEN_W * _internalBytesPerPixel + x1 * _internalBytesPerPixel;
	uint8 *dst = getPagePtr(dstPage) + y2 * SCREEN_W * _internalBytesPerPixel + x2 * _internalBytesPerPixel;

	if (src == dst)
		return;

	if (dstPage == 0 || dstPage == 1)
		addDirtyRect(x2, y2, w, h);

	copyOverlayRegion(x1, y1, x2, y2, w, h, srcPage, dstPage);

	// The pack of the PNGs: the figures of the pack that the source page
	// holds go with the copy.
	if (_trueColour) {
		const int tcW = w;
		const int tcH = h;
		copyTrueColour(srcPage, dstPage, x1, y1, x2, y2, tcW, tcH, (flags & CR_NO_P_CHECK) == 0);
	}

	if (flags & CR_NO_P_CHECK) {
		while (h--) {
			memmove(dst, src, w * _internalBytesPerPixel);
			src += SCREEN_W * _internalBytesPerPixel;
			dst += SCREEN_W * _internalBytesPerPixel;
		}
	} else {
		if (_internalBytesPerPixel == 4) {
			while (h--) {
				for (int i = 0; i < w; ++i) {
					uint32 px = reinterpret_cast<const uint32*>(src)[i];
					if (px)
						reinterpret_cast<uint32*>(dst)[i] = px;
				}
				src += SCREEN_W * _internalBytesPerPixel;
				dst += SCREEN_W * _internalBytesPerPixel;
			}
		} else if (_internalBytesPerPixel == 2) {
			while (h--) {
				for (int i = 0; i < w; ++i) {
					uint16 px = reinterpret_cast<const uint16*>(src)[i];
					if (px)
						reinterpret_cast<uint16*>(dst)[i] = px;
				}
				src += SCREEN_W * _internalBytesPerPixel;
				dst += SCREEN_W * _internalBytesPerPixel;
			}
		} else {
			while (h--) {
				for (int i = 0; i < w; ++i) {
					if (src[i])
						dst[i] = src[i];
				}
				src += SCREEN_W * _internalBytesPerPixel;
				dst += SCREEN_W * _internalBytesPerPixel;
			}
		}
	}
}

void Screen::copyRegionToBuffer(int pageNum, int x, int y, int w, int h, uint8 *dest) {
	if (y < 0) {
		dest += (-y) * w * _internalBytesPerPixel;
		h += y;
		y = 0;
	} else if (y + h > _screenHeight) {
		h = _screenHeight - y;
	}

	int pitch = w;
	if (x < 0) {
		dest += -x * _internalBytesPerPixel;
		w += x;
		x = 0;
	} else if (x + w > SCREEN_W) {
		w = SCREEN_W - x;
	}

	if (w < 0 || h < 0)
		return;

	uint8 *pagePtr = getPagePtr(pageNum);

	for (int i = y; i < y + h; ++i)
		memcpy(dest + (i - y) * pitch * _internalBytesPerPixel, pagePtr + i * SCREEN_W * _internalBytesPerPixel + x * _internalBytesPerPixel, w * _internalBytesPerPixel);
}

void Screen::copyPage(uint8 srcPage, uint8 dstPage) {
	uint8 *src = getPagePtr(srcPage);
	uint8 *dst = getPagePtr(dstPage);
	if (src != dst)
		memcpy(dst, src, SCREEN_W * _screenHeight * _internalBytesPerPixel);
	copyOverlayRegion(0, 0, 0, 0, SCREEN_W, _screenHeight, srcPage, dstPage);

	// The pack of the PNGs: the figures of the pack that the source page
	// holds go with the copy.
	if (_trueColour)
		copyTrueColour(srcPage, dstPage, 0, 0, 0, 0, SCREEN_W, _screenHeight, false);

	if (dstPage == 0 || dstPage == 1)
		_forceFullUpdate = true;
}

void Screen::copyBlockToPage(int pageNum, int x, int y, int w, int h, const uint8 *src) {
	if (y < 0) {
		src += (-y) * w * _internalBytesPerPixel;
		h += y;
		y = 0;
	} else if (y + h > _screenHeight) {
		h = _screenHeight - y;
	}

	int pitch = w;
	if (x < 0) {
		src += -x * _internalBytesPerPixel;
		w += x;
		x = 0;
	} else if (x + w > SCREEN_W) {
		w = SCREEN_W - x;
	}

	if (w < 0 || h < 0)
		return;

	uint8 *dst = getPagePtr(pageNum) + y * SCREEN_W * _internalBytesPerPixel + x * _internalBytesPerPixel;

	if (pageNum == 0 || pageNum == 1)
		addDirtyRect(x, y, w, h);

	clearOverlayRect(pageNum, x, y, w, h);

	// The pack of the PNGs: the text covers the figures of the pack that
	// were under it.
	clearTrueColourRect(pageNum, x, y, w, h);

	while (h--) {
		memcpy(dst, src, w * _internalBytesPerPixel);
		dst += SCREEN_W * _internalBytesPerPixel;
		src += pitch * _internalBytesPerPixel;
	}
}

void Screen::shuffleScreen(int sx, int sy, int w, int h, int srcPage, int dstPage, int ticks, bool transparent) {
	assert(sx >= 0 && w <= SCREEN_W);
	int x;
	uint16 x_offs[SCREEN_W];
	for (x = 0; x < SCREEN_W; ++x)
		x_offs[x] = x;

	for (x = 0; x < w; ++x) {
		int i = _vm->_rnd.getRandomNumber(w - 1);
		SWAP(x_offs[x], x_offs[i]);
	}

	assert(sy >= 0 && h <= SCREEN_H);
	int y;
	uint8 y_offs[SCREEN_H];
	for (y = 0; y < SCREEN_H; ++y)
		y_offs[y] = y;

	for (y = 0; y < h; ++y) {
		int i = _vm->_rnd.getRandomNumber(h - 1);
		SWAP(y_offs[y], y_offs[i]);
	}

	int32 start, now;
	int wait;
	for (y = 0; y < h && !_vm->shouldQuit(); ++y) {
		start = (int32)_host->getMillis();
		int y_cur = y;
		for (x = 0; x < w; ++x) {
			int i = sx + x_offs[x];
			int j = sy + y_offs[y_cur];
			++y_cur;
			if (y_cur >= h)
				y_cur = 0;

			uint8 color = getPagePixel(srcPage, i, j);
			if (!transparent || color != 0)
				setPagePixel(dstPage, i, j, color);
		}
		// forcing full update for now
		_forceFullUpdate = true;
		updateScreen();
		now = (int32)_host->getMillis();
		wait = ticks * _vm->tickLength() - (now - start);
		if (wait > 0)
			_vm->delay(wait);
	}

	copyOverlayRegion(sx, sy, sx, sy, w, h, srcPage, dstPage);

	if (_vm->shouldQuit()) {
		copyRegion(sx, sy, sx, sy, w, h, srcPage, dstPage);
		updateBackendScreen(true);
	}
}

void Screen::fillRect(int x1, int y1, int x2, int y2, uint8 color, int pageNum, bool xored) {
	assert(x2 < SCREEN_W && y2 < _screenHeight);
	uint32 hcolor = 0;
	if (pageNum == -1)
		pageNum = _curPage;

	uint8 *dst = getPagePtr(pageNum) + y1 * SCREEN_W * _internalBytesPerPixel + x1 * _internalBytesPerPixel;

	if (pageNum == 0 || pageNum == 1)
		addDirtyRect(x1, y1, x2-x1+1, y2-y1+1);

	clearOverlayRect(pageNum, x1, y1, x2-x1+1, y2-y1+1);

	// The pack of the PNGs: the rectangle covers the figures of the pack
	// that were under it.
	//
	// The ruling of the operator of the 15th of December: at the factor of
	// 4 the whole graphical interface is the art of the pack, and the
	// interface of 1994 does not paint the flat colour of the palette over
	// it: the fill erases the figures of the pack, and the art of the
	// panel under the rectangle stays the base of the cell.  At the scale
	// of 1 the interface is the interface of 1994, and the fill takes the
	// art away the way it did.
	if (_contentScale > 1 && _legacyOverlay)
		// The overlay of the engine (the menu, the box of the dialogue)
		// covers the art of the screen: the cell is the colour of the
		// palette of the overlay, and the art under it stays.
		coverTrueColourRect(pageNum, x1, y1, x2-x1+1, y2-y1+1);
	else
		clearTrueColourRect(pageNum, x1, y1, x2-x1+1, y2-y1+1, keepsGuiArt());

	if (_4bitPixelPacking) {
		color &= 0x0F;
		color |= (color << 4);
	} else if (_renderMode == lol::kRenderCGA) {
		color &= 0x03;
	} else if (_use16ColorMode || (_renderMode == lol::kRenderEGA && !_useHiResEGADithering)) {
		color &= 0x0F;
	} else if (_internalBytesPerPixel > 1)
		hcolor = shadeRGBColor(_internalBytesPerPixel == 4 ? reinterpret_cast<const uint32*>(_hiColorNativePalettes)[color] : reinterpret_cast<const uint16*>(_hiColorNativePalettes)[color]);

	if (xored) {
		// no 16 bit support for this (unneeded)
		for (; y1 <= y2; ++y1) {
			for (int x = x1; x <= x2; ++x)
				dst[x] ^= color;
			dst += SCREEN_W;
		}
	} else {
		for (; y1 <= y2; ++y1) {
			if (_internalBytesPerPixel == 4) {
				uint32 *ptr = reinterpret_cast<uint32*>(dst);
				for (int i = 0; i < x2 - x1 + 1; i++)
					*ptr++ = hcolor;
			} else if (_internalBytesPerPixel == 2) {
				uint16 *ptr = reinterpret_cast<uint16*>(dst);
				for (int i = 0; i < x2 - x1 + 1; i++)
					*ptr++ = static_cast<uint16>(hcolor);
			} else {
				memset(dst, color, x2 - x1 + 1);
			}
			dst += SCREEN_W * _internalBytesPerPixel;
		}
	}
}

// The fill of the content of the interface: the flat colour of the fill of
// 1994 is the picture of the rectangle, and the art of the panel of the pack
// under it is covered by the colour.  The fill of the interface that
// repaints the panel keeps the art of the panel (fillRect); the fill of the
// content does not (the report of the operator of the 17th of December: the
// scroll of the spells was holey, the paper of it showed the relief of the
// panel under it, and the bars of the life and of the magic of the
// characters showed the gold of the panel).
void Screen::fillSolidRect(int x1, int y1, int x2, int y2, uint8 color, int pageNum) {
	if (pageNum == -1)
		pageNum = _curPage;

	fillRect(x1, y1, x2, y2, color, pageNum);

	// fillRect kept the art of the interface under the rectangle: the
	// content of the fill covers it, the cell is the colour of the fill.
	if (_trueColour)
		clearTrueColourRect(pageNum, x1, y1, x2 - x1 + 1, y2 - y1 + 1);
}

void Screen::drawBox(int x1, int y1, int x2, int y2, int color) {
	drawClippedLine(x1, y1, x2, y1, color);
	drawClippedLine(x1, y1, x1, y2, color);
	drawClippedLine(x2, y1, x2, y2, color);
	drawClippedLine(x1, y2, x2, y2, color);
}

void Screen::drawShadedBox(int x1, int y1, int x2, int y2, int color1, int color2) {
	assert(x1 >= 0 && y1 >= 0);
	fillRect(x1, y1, x2, y1 + 1, color1);
	fillRect(x2 - 1, y1, x2, y2, color1);

	drawClippedLine(x1, y1, x1, y2, color2);
	drawClippedLine(x1 + 1, y1 + 1, x1 + 1, y2 - 1, color2);
	drawClippedLine(x1, y2 - 1, x2 - 1, y2 - 1, color2);
	drawClippedLine(x1, y2, x2, y2, color2);
}

void Screen::drawClippedLine(int x1, int y1, int x2, int y2, int color) {
	if (x1 < 0)
		x1 = 0;
	else if (x1 > 319)
		x1 = 319;

	if (x2 < 0)
		x2 = 0;
	else if (x2 > 319)
		x2 = 319;

	if (y1 < 0)
		y1 = 0;
	else if (y1 > 199)
		y1 = 199;

	if (y2 < 0)
		y2 = 0;
	else if (y2 > 199)
		y2 = 199;

	if (x1 == x2)
		if (y1 > y2)
			drawLine(true, x1, y2, y1 - y2 + 1, color);
		else
			drawLine(true, x1, y1, y2 - y1 + 1, color);
	else
		if (x1 > x2)
			drawLine(false, x2, y1, x1 - x2 + 1, color);
		else
			drawLine(false, x1, y1, x2 - x1 + 1, color);
}

void Screen::drawLine(bool vertical, int x, int y, int length, int color) {
	uint8 *ptr = getPagePtr(_curPage) + y * SCREEN_W * _internalBytesPerPixel + x * _internalBytesPerPixel;

	// The line covers the figures of the pack that were under it.  At the
	// factor of 4 the art of the panel under the line stays (the ruling of
	// the operator of the 15th of December: the graphical interface of the
	// upscale is the art of the pack, and the line of 1994 is not painted
	// over it).
	if (_contentScale > 1 && _legacyOverlay) {
		if (vertical)
			coverTrueColourRect(_curPage, x, y, 1, length);
		else
			coverTrueColourRect(_curPage, x, y, length, 1);
	} else if (vertical)
		clearTrueColourRect(_curPage, x, y, 1, length, keepsGuiArt());
	else
		clearTrueColourRect(_curPage, x, y, length, 1, keepsGuiArt());

	if (_4bitPixelPacking) {
		color &= 0x0F;
		color |= (color << 4);
	} else if (_renderMode == lol::kRenderCGA) {
		color &= 0x03;
	} else if (_use16ColorMode || (_renderMode == lol::kRenderEGA && !_useHiResEGADithering)) {
		color &= 0x0F;
	} else if (_internalBytesPerPixel > 1)
		color = static_cast<int>(shadeRGBColor(_internalBytesPerPixel == 4 ? reinterpret_cast<const uint32*>(_hiColorNativePalettes)[color] : reinterpret_cast<const uint16*>(_hiColorNativePalettes)[color]));

	if (vertical) {
		assert((y + length) <= SCREEN_H);
		int currLine = 0;
		if (_internalBytesPerPixel == 4) {
			uint32 *p = reinterpret_cast<uint32*>(ptr);
			while (currLine < length) {
				*p = color;
				p += SCREEN_W;
				currLine++;
			}
		} else if (_internalBytesPerPixel == 2) {
			uint16 *p = reinterpret_cast<uint16*>(ptr);
			while (currLine < length) {
				*p = static_cast<uint16>(color);
				p += SCREEN_W;
				currLine++;
			}
		} else {
			while (currLine < length) {
				*ptr = color;
				ptr += SCREEN_W;
				currLine++;
			}
		}
	} else {
		assert((x + length) <= SCREEN_W);
		if (_internalBytesPerPixel == 4) {
			uint32 *p = reinterpret_cast<uint32*>(ptr);
			std::fill<uint32*, uint32>(p, &p[length], color);
		} else if (_internalBytesPerPixel == 2) {
			uint16 *p = reinterpret_cast<uint16*>(ptr);
			std::fill<uint16*, uint32>(p, &p[length], color);
		} else {
			memset(ptr, color, length);
		}
	}

	if (_curPage == 0 || _curPage == 1)
		addDirtyRect(x, y, (vertical) ? 1 : length, (vertical) ? length : 1);

	clearOverlayRect(_curPage, x, y, (vertical) ? 1 : length, (vertical) ? length : 1);
}

void Screen::setAnimBlockPtr(int size) {
	delete[] _animBlockPtr;
	_animBlockPtr = new uint8[size]();
	assert(_animBlockPtr);
	_animBlockSize = size;
}

void Screen::setTextColor(const uint8 *cmap8, int a, int b) {
	memcpy(&_textColorsMap[a], cmap8, (b - a + 1));
	// We need to update the color tables of all fonts, we
	// setup so far here.
	for (int i = 0; i < FID_NUM; ++i) {
		if (_fonts[i])
			_fonts[i]->setColorMap(_textColorsMap);
	}
}

void Screen::setTextColorHiCol(const uint32 *cmap) {
	assert(cmap);
	_textColorsMapHiCol[0] = cmap[0];
	_textColorsMapHiCol[1] = cmap[1];
	// We need to update the color tables of all fonts, we
	// setup so far here.
	for (int i = 0; i < FID_NUM; ++i) {
		if (_fonts[i])
			_fonts[i]->setHiColorMap(_textColorsMapHiCol);
	}
}

int Screen::setFontStyles(FontId fontId, int styles) {
	assert(_fonts[fontId]);
	SWAP(_fontStyles, styles);
	_fonts[fontId]->setStyles(_fontStyles);
	return styles;
}

bool Screen::loadFont(FontId fontId, const char *filename) {
	if (fontId == FID_SJIS_FNT) {
		warning("Trying to replace system SJIS font");
		return true;
	}

	Font *&fnt = _fonts[fontId];

	// The wave W12: the font of the game comes out of the data of the
	// port.  The metrics of the font are in the file of the JSON
	// (port/data/fonts.json) and the glyphs are in the atlas of the PNGs
	// next to it.  The file of the original game is not read at all.
	//
	// The path of 1994 (the port with --no-pack) reads the FNT of the
	// original game: it is the oracle of the gate, and the gate is what
	// says that the conversion did not change the picture of the game.
	if (_trueColour) {
		const lol::FontData *data = lol::FontIndex::instance().font(filename);
		if (data) {
			std::vector<uint8_t> atlas;
			uint16 atlasWidth = 0;
			uint16 atlasHeight = 0;
			std::string message;
			if (lol::FontIndex::instance().loadAtlas(*data, atlas, atlasWidth,
			                                        atlasHeight, &message)) {
				// The font of the run is the font of the data of the port.
				delete fnt;
				fnt = new PackFont();
				assert(fnt);

				bool ret = static_cast<PackFont *>(fnt)->loadPack(*data, atlas,
				                                              atlasWidth, atlasHeight);

				fnt->setColorMap(_textColorsMap);
				_fontIsPack[fontId] = true;
				return ret;
			}

			// The atlas of the font is not there (the tree of the assets
			// has no atlas of the fonts): the font of 1994 is used, and
			// the trace of the run says that the FNT of the original game
			// was read.  The criterion of the wave is red, and it must be.
			fprintf(stderr, "FINDICES: the atlas of the font %s is not there (%s): the font of 1994 is used\n",
			        filename, message.c_str());
		}
	}

	if (!fnt) {
		// This project plays the English edition of the game: the font
		// of the DOS, and the font of the Amiga on the Amiga.
		if (_isAmiga)
			fnt = new AMIGAFont();
		else
			fnt = new DOSFont();

		assert(fnt);
	}

	lol::ReadStream *file = _vm->resource()->createReadStream(filename);
	if (!file)
		error("Font file '%s' is missing", filename);

	bool ret = fnt->load(*file);

	fnt->setColorMap(_textColorsMap);
	delete file;
	_fontIsPack[fontId] = false;
	return ret;
}

Screen::FontId Screen::setFont(FontId fontId) {
	FontId prev = _currentFont;
	_currentFont = fontId;

	assert(_fonts[_currentFont]);
	return prev;
}

int Screen::getFontHeight() const {
	return _fonts[_currentFont]->getHeight();
}

int Screen::getFontWidth() const {
	return _fonts[_currentFont]->getWidth();
}

int Screen::getCharWidth(uint16 c) const {
	int width = _fonts[_currentFont]->getCharWidth(c);
	if (_isSegaCD || _fonts[_currentFont]->getType() == Font::kASCII || (_fonts[_currentFont]->getType() == Font::kJohab && c < 0x80))
		width += _charSpacing;
	return width;
}

int Screen::getCharHeight(uint16 c) const {
	return _fonts[_currentFont]->getCharHeight(c);
}

int Screen::getTextWidth(const char *str, bool nextWordOnly) {
	int curLineLen = 0;
	int maxLineLen = 0;

	FontId curFont = _currentFont;
	Font::Type curType = _fonts[curFont]->getType();

	while (1) {

		uint16 c = fetchChar(str);

		if (c == 0 || (nextWordOnly && (c == 2 || c == 6 || c == 13 || c == 32 || c == 0x4081))) {
			break;
		} else if (c < 128 && _lineBreakChars.contains((char)c)) {
			if (curLineLen > maxLineLen)
				maxLineLen = curLineLen;
			else
				curLineLen = 0;
		} else {
			curLineLen += getCharWidth(c);
		}
	}

	return MAX(curLineLen, maxLineLen);
}

int Screen::getNumberOfCharacters(const char *str) {
	int res = 0;
	while (fetchChar(str))
		++res;
	return res;
}

// The census of the text (the wave W33): the colour of the text is an
// index of the palette of the screen, and the two paths of the port read
// the colour of that index from two palettes: the path of 1994 from the
// palette of 6 bits that the host is given, and the true colour path from
// the palette of 8 bits that the frame of the pack is composed with.
//
// A colour that the game copies (Screen_LoL::copyColor) changes the
// palette of 6 bits and the palette of the host, and the palette of 8
// bits follows it only when the whole palette is published again.  The
// census writes the colour of the text and the colour that each of the
// two palettes holds for it, so that a text that the two paths colour
// differently is seen.
bool Screen::censusText() {
	static int census = -1;
	if (census < 0) {
		const char *env = getenv("LOL_TEXT_CENSUS");
		census = (env && *env && strcmp(env, "0") != 0) ? 1 : 0;
	}
	return census == 1;
}

void Screen::printText(const char *str, int x, int y, uint8 color1, uint8 color2, int pitch) {
	if (censusText()) {
		const uint8 *p8 = _screenPalette8 + color1 * 3;
		const uint8 *p6 = _screenPalette ? _screenPalette->getData() + color1 * 3 : nullptr;
		lol::logInfo("TEXTCOLOR: dim %d colour %d palette8 %d %d %d palette6 %d %d %d\n",
		        curDimIndex(), color1,
		        p8[0], p8[1], p8[2],
		        p6 ? (p6[0] * 0xFF) / 0x3F : -1, p6 ? (p6[1] * 0xFF) / 0x3F : -1, p6 ? (p6[2] * 0xFF) / 0x3F : -1);
	}

	uint32 cmapHiCol[2];
	if (_hiColorNativePalettes) {
		if (_internalBytesPerPixel == 4) {
			cmapHiCol[0] = color2 ? shadeRGBColor(reinterpret_cast<uint32*>(_hiColorNativePalettes)[color2]) : 0xFFFFFFFF;
			cmapHiCol[1] = reinterpret_cast<uint32*>(_hiColorNativePalettes)[color1];
		} else {
			cmapHiCol[0] = color2 ? shadeRGBColor(reinterpret_cast<uint16*>(_hiColorNativePalettes)[color2]) : 0xFFFF;
			cmapHiCol[1] = reinterpret_cast<uint16*>(_hiColorNativePalettes)[color1];
		}
		setTextColorHiCol(cmapHiCol);
	}

	uint8 cmap8[2];
	cmap8[0] = color2;
	cmap8[1] = color1;
	setTextColor(cmap8, 0, 1);

	FontId curFont = _currentFont;
	Font::Type curType = _fonts[curFont]->getType();

	if (x < 0)
		x = 0;
	else if (x >= SCREEN_W)
		return;

	int x_start = x;
	if (y < 0)
		y = 0;
	else if (y >= _screenHeight)
		return;

	int charHeight = 0;
	bool enableWordWrap = _isSegaCD && _vm->gameFlags().lang != lol::kLanguageJapanese;

	while (1) {

		uint16 c = fetchChar(str);
		charHeight = MAX<int>(charHeight, getCharHeight(c));

		if (c == 0) {
			break;
		} else if (c < 128 && _lineBreakChars.contains((char)c)) {
			x = x_start;
			y += (charHeight + _lineSpacing);
		} else {
			bool needDrawing = true;
			int charWidth = getCharWidth(c);
			int needSpace = enableWordWrap ? getTextWidth(str, true) + charWidth : charWidth;
			if (x + needSpace > _textMarginRight) {
				if (_overdrawMargin && (x + needSpace <= Screen::SCREEN_W)) {
					// The Chinese version of EOB II has a weird way of handling the right margin.
					// It will squeeze in the final character even if it goes over the margin
					// (see e. g. the chargen screen "Your party is complete. Select the PLAY button...").
					drawChar(c, x, y, pitch);
					needDrawing = false;
				}
				x = x_start;
				y += (charHeight + _lineSpacing);
				if (enableWordWrap) {
					// skip space at beginning of the line
					c = fetchChar(str);
					if (c == 0)
						return;
					charWidth = getCharWidth(c);
				}
				if (y >= _screenHeight)
					break;
			}
			if (needDrawing) {
				drawChar(c, x, y, pitch);
				x += charWidth;
			}
		}
	}
}

uint16 Screen::fetchChar(const char *&s) const {
	const int fontType = _fonts[_currentFont]->getType();
	if (fontType == Font::kASCII)
		return (uint8)*s++;

	uint16 ch = (uint8)*s++;

	if (((fontType == Font::kSJIS || fontType == Font::kJIS_X0201) && (ch <= 0x7F || (ch >= 0xA1 && ch <= 0xDF))) ||
		((fontType == Font::kBIG5 || fontType == Font::kJohab) && ch < 0x80))
			return ch;

	ch |= (uint8)(*s++) << 8;
	return ch;
}

void Screen::drawChar(uint16 c, int x, int y, int pitch) {
	Font *fnt = _fonts[_currentFont];
	assert(fnt);

	// The census of the fonts (the wave W12): the glyphs that were drawn
	// out of the atlas of the port and the glyphs that were drawn out of
	// the font of 1994.
	if (_fontIsPack[_currentFont])
		_fontGlyphsPack++;
	else
		_fontGlyphsOld++;

	const bool useOverlay = fnt->usesOverlay();
	const int charWidth = fnt->getCharWidth(c);
	const int charHeight = fnt->getCharHeight(c);

	if (x < 0 || y < 0)
		return;
	if (x + charWidth > SCREEN_W || y + charHeight > _screenHeight)
		return;

	// The text covers the figures of the pack that were under it: the
	// draw of 1994 writes the text into the page of the indices, and the
	// figure of the pack is drawn over it.
	clearTrueColourRect(_curPage, x, y, charWidth, charHeight);

	if (_isSegaCD) {
		fnt->drawChar(c, _textRenderBuffer + (((y >> 3) * pitch + (x >> 3)) << 5) + ((y & 7) << 2) + ((x & 7) >> 1), pitch, x & 7, y & 7);
	} else if (useOverlay) {
		uint8 *destPage = getOverlayPtr(_curPage);
		if (!destPage) {
			warning("trying to draw SJIS char on unsupported page %d", _curPage);
			return;
		}

		int bpp = (_currentFont == Screen::FID_SJIS_LARGE_FNT) ? _outputPixelFormat.bytesPerPixel : 1;
		destPage += (y * 2) * 640 * bpp + (x * 2 * bpp);

		fnt->drawChar(c, destPage, 640, bpp);
	} else {
		fnt->drawChar(c, getPagePtr(_curPage) + y * SCREEN_W * _internalBytesPerPixel + x * _internalBytesPerPixel, SCREEN_W, _internalBytesPerPixel);
	}

	// The text of the cinematics is a picture of the factor of 4: the glyph
	// goes into the layer of the art of the true colour path, and the block
	// of the cell is the pixel of the glyph of the factor of 4.  The text of
	// the levels keeps its place in the layer of the indices (the ruling of
	// the operator of the 15th of December).
	if (_trueColour && _contentScale > 1 && _textAsArt && !useOverlay &&
	    !_isSegaCD && _fontIsPack[_currentFont])
		drawCharArt(c, x, y, charWidth, charHeight);

	if (!_isSegaCD && (_curPage == 0 || _curPage == 1))
		addDirtyRect(x, y, charWidth, charHeight);
}

// The glyph of the text of the cinematics as a picture of the factor of 4.
//
// The text of a cinematic is a logo over the art of the factor of 4: the
// title of the game (LANDS of LORE - THE THRONE of CHAOS) is the text of the
// prologue, and there is no picture of it in the delivery of the game.  The
// layer of the indices holds one index for the cell of the game, so the
// text of it is a quarter of the size of the art of the factor of 4: the
// glyph goes into the layer of the art of the true colour path, and the
// block of the cell is the pixel of the glyph of the factor of 4.
//
// The colour of the cell is the entry of the palette of the scene (the mask
// 1 of the frame of the true colour path): the fade of the screen is applied
// to it the way it is applied to the layer of the indices.
void Screen::drawCharArt(uint16 c, int x, int y, int charWidth, int charHeight) {
	Font *fnt = _fonts[_currentFont];
	const int cellHeight = fnt->getHeight();
	if (charWidth <= 0 || cellHeight <= 0 || charHeight <= 0)
		return;

	// The writer of the text of the cinematics (the card C016): the layer
	// of the writers names the author of every cell, and the copy of the
	// cells of the true colour frame leaves the stamped cells alone.  The
	// id is asked of the registrar once, when the first glyph is drawn.
	if (_textWriterId < 0)
		_textWriterId = tcWriterId("text", 0);

	// The bitmap of the glyph: the colour of the cell that the glyph writes,
	// and zero in the cells that it does not write.  The glyph of the font of
	// the port is a bitmap of the cell of the font.
	std::vector<uint8> glyph((size_t)charWidth * cellHeight, 0);
	fnt->drawChar(c, glyph.data(), charWidth, 1);

	// The pages that hold the art of the text: the page the text is drawn
	// into (the visible page) and the page of the cinematics.  The copy of
	// the page of the cinematics (checkedPageUpdate) carries the art of the
	// text to the visible page with the frames of the movies, the way it
	// carries the picture of the background.
	const int pages[2] = { _curPage, _cinematicPage };
	for (int pageIndex = 0; pageIndex < 2; pageIndex++) {
		const int page = pages[pageIndex];
		if (page < 0 || page >= SCREEN_PAGE_NUM)
			continue;
		const int buffer = _pageMapping[page];
		std::vector<uint8> &mask = _tcMask[buffer];
		std::vector<uint8> &indexes = _tcIndex[buffer];
		if (mask.empty() || indexes.empty())
			continue;

		// The layer of the writers of the page (the card C016): the cell
		// that the glyph writes carries the id of the text, so that the
		// copy of the cells of the true colour frame leaves it alone.
		std::vector<int> &writers = _tcWriter[buffer];
		if (writers.size() < trueColourCells())
			writers.assign(trueColourCells(), -1);

		const int rows = charHeight < cellHeight ? charHeight : cellHeight;
		for (int row = 0; row < rows; row++) {
			for (int col = 0; col < charWidth; col++) {
				const uint8 color = glyph[(size_t)row * charWidth + col];
				if (!color)
					continue;
				const int cx = x + col;
				const int cy = y + row;
				if (cx < 0 || cy < 0 || cx >= SCREEN_W || cy >= _screenHeight)
					continue;
				const size_t cell = (size_t)cy * SCREEN_W + cx;
				mask[cell] = 1;
				indexes[cell] = color;
				writers[cell] = _textWriterId;
			}
		}
	}

	if (getenv("LOL_TRACE_TEXT"))
		fprintf(stderr, "TEXT: the glyph %d at %d,%d is a picture of the factor of 4 (page %d, the page of the cinematics %d)\n",
		        c, x, y, _curPage, _cinematicPage);
}

void Screen::drawShape(uint8 pageNum, const uint8 *shapeData, int x, int y, int sd, int flags, ...) {
	if (!shapeData)
		return;

	// the census of the draws (the wave W9): the figure and the palette
	traceShapeDraw(shapeData);

	// The pack of the PNGs: the member of the game and the frame of it
	// that this shape is.  The shape is drawn out of the pack, in true
	// colour, when the pack holds it and when the draw is a plain one.
	DrawOrigin shapeOrigin;
	bool haveShapeOrigin = false;
	if (_trueColour) {
		std::map<const uint8 *, DrawOrigin>::const_iterator it = _shapeOrigins.find(shapeData);
		if (it != _shapeOrigins.end()) {
			shapeOrigin = it->second;
			haveShapeOrigin = true;
		}
	}

	if (_vm->gameFlags().useAltShapeHeader)
		shapeData += 2;

	if (*shapeData & 1)
		flags |= kDRAWSHP_COMPACT;

	va_list args;
	va_start(args, flags);

	static const int drawShapeVar2[] = {
		1, 3, 2, 5, 4, 3, 2, 1
	};

	_dsShapeFadingTable = nullptr;
	_dsShapeFadingLevel = 0;
	_dsOverlayBlendT = 0;
	_dsOverlayBlendOp[0] = _dsOverlayBlendOp[1] = _dsOverlayBlendOp[2] = 0;
	_dsColorTable = nullptr;
	_dsTransparencyTable1 = nullptr;
	_dsTransparencyTable2 = nullptr;
	_dsBackgroundFadingTable = nullptr;
	_dsDrawLayer = 0;

	if (flags & kDRAWSHP_COLOR) {
		_dsColorTable = va_arg(args, uint8 *);
	}

	if (flags & kDRAWSHP_FADE) {
		_dsShapeFadingTable = va_arg(args, uint8 *);
		_dsShapeFadingLevel = va_arg(args, int);
		if (!_dsShapeFadingLevel)
			flags &= ~kDRAWSHP_FADE;

		// The table of the overlay of the palette of the interface: the
		// art of the factor 4 takes the blend that the table makes, the
		// numerically way the lamp and the fade of the frame take it (the
		// pressed button of the interface is drawn darker, the report of
		// the operator of the 16th of December).  The table of the scene is
		// not named here, and the art of the factor 4 keeps the colour it
		// had.
		for (size_t bi = 0; bi < _overlayBlends.size(); bi++) {
			if (_overlayBlends[bi].table != _dsShapeFadingTable)
				continue;
			int keep = 256;
			for (int lv = 0; lv < _dsShapeFadingLevel; lv++)
				keep = (keep * (256 - _overlayBlends[bi].t)) / 256;
			_dsOverlayBlendT = 256 - keep;
			for (int ch = 0; ch < 3; ch++)
				_dsOverlayBlendOp[ch] = _overlayBlends[bi].op[ch];
			break;
		}
	}

	if (flags & kDRAWSHP_TRANSPARENT) {
		_dsTransparencyTable1 = va_arg(args, uint8 *);
		_dsTransparencyTable2 = va_arg(args, uint8 *);
	}

	if (flags & kDRAWSHP_PREDATOR) {
		_drawShapeVar1 = (_drawShapeVar1 + 1) & 0x7;
		_drawShapeVar3 = drawShapeVar2[_drawShapeVar1];
		_drawShapeVar4 = 0;
		_drawShapeVar5 = 256;
	}

	if (flags & kDRAWSHP_MORPH)
		_drawShapeVar5 = va_arg(args, int);

	if (flags & kDRAWSHP_PRIORITY)
		_dsDrawLayer = va_arg(args, int);

	if (flags & kDRAWSHP_SCALE) {
		_dsScaleW = va_arg(args, int);
		_dsScaleH = va_arg(args, int);
	} else {
		_dsScaleW = 0x100;
		_dsScaleH = 0x100;
	}

	// The scale of the scene can be forced by the environment.  The zoom
	// of the game is a scale, and the figures that the screen cuts are cut
	// in every scale: the acceptance of the margin of the figures needs
	// the scale of 256, the zoom of the game, and the figure of the port
	// and the figure of 1994 must agree there too.
	const char *forcedScale = getenv("LOL_FORCE_SCALE");
	if (forcedScale && *forcedScale) {
		const int value = atoi(forcedScale);
		if (value > 0) {
			_dsScaleW = value;
			_dsScaleH = value;
		}
	}

	if ((flags & kDRAWSHP_BCKGRNDFADE) && _vm->game() != lol::kGameKyra1)
		_dsBackgroundFadingTable = va_arg(args, uint8 *);

	va_end(args);

	static const DsMarginSkipFunc dsMarginFunc[] = {
		&Screen::drawShapeMarginNoScaleUpwind,
		&Screen::drawShapeMarginNoScaleDownwind,
		&Screen::drawShapeMarginNoScaleUpwind,
		&Screen::drawShapeMarginNoScaleDownwind,
		&Screen::drawShapeMarginScaleUpwind,
		&Screen::drawShapeMarginScaleDownwind,
		&Screen::drawShapeMarginScaleUpwind,
		&Screen::drawShapeMarginScaleDownwind
	};

	static const DsMarginSkipFunc dsSkipFunc[] = {
		&Screen::drawShapeMarginNoScaleUpwind,
		&Screen::drawShapeMarginNoScaleDownwind,
		&Screen::drawShapeMarginNoScaleUpwind,
		&Screen::drawShapeMarginNoScaleDownwind,
		&Screen::drawShapeSkipScaleUpwind,
		&Screen::drawShapeSkipScaleDownwind,
		&Screen::drawShapeSkipScaleUpwind,
		&Screen::drawShapeSkipScaleDownwind
	};

	static const DsLineFunc dsLineFunc[] = {
		&Screen::drawShapeProcessLineNoScaleUpwind,
		&Screen::drawShapeProcessLineNoScaleDownwind,
		&Screen::drawShapeProcessLineNoScaleUpwind,
		&Screen::drawShapeProcessLineNoScaleDownwind,
		&Screen::drawShapeProcessLineScaleUpwind,
		&Screen::drawShapeProcessLineScaleDownwind,
		&Screen::drawShapeProcessLineScaleUpwind,
		&Screen::drawShapeProcessLineScaleDownwind
	};

	static const DsPlotFunc dsPlotFunc[] = {
		&Screen::drawShapePlotType0,		// used by Kyra 1 + 2
		&Screen::drawShapePlotType1,		// used by Kyra 3
		nullptr,
		&Screen::drawShapePlotType3_7,		// used by Kyra 3 (shadow)
		&Screen::drawShapePlotType4,		// used by Kyra 1, 2 + 3
		&Screen::drawShapePlotType5,		// used by Kyra 1
		&Screen::drawShapePlotType6,		// used by Kyra 1 (invisibility)
		&Screen::drawShapePlotType3_7,		// used by Kyra 1 (invisibility)
		&Screen::drawShapePlotType8,		// used by Kyra 2
		&Screen::drawShapePlotType9,		// used by Kyra 1 + 3
		nullptr,
		&Screen::drawShapePlotType11_15,	// used by Kyra 1 (invisibility) + Kyra 3 (shadow)
		&Screen::drawShapePlotType12,		// used by Kyra 2
		&Screen::drawShapePlotType13,		// used by Kyra 1
		&Screen::drawShapePlotType14,		// used by Kyra 1 (invisibility)
		&Screen::drawShapePlotType11_15,	// used by Kyra 1 (invisibility)
		&Screen::drawShapePlotType16,		// used by LoL PC-98/16 Colors (teleporters),
		nullptr, nullptr, nullptr,
		&Screen::drawShapePlotType20,		// used by LoL (heal spell effect)
		&Screen::drawShapePlotType21,		// used by LoL (white tower spirits)
		nullptr, nullptr, nullptr, nullptr,	nullptr, nullptr, nullptr, nullptr, nullptr, nullptr,
		nullptr,
		&Screen::drawShapePlotType33,		// used by LoL (blood spots on the floor)
		nullptr, nullptr, nullptr,
		&Screen::drawShapePlotType37,		// used by LoL (monsters)
		nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr,
		&Screen::drawShapePlotType48,		// used by LoL (slime spots on the floor)
		nullptr, nullptr, nullptr,
		&Screen::drawShapePlotType52,		// used by LoL (projectiles)
		nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr,
		nullptr
	};

	int scaleCounterV = 0;

	const int drawFunc = flags & 0x0F;
	DsMarginSkipFunc dsProcessMargin = dsMarginFunc[drawFunc];
	DsMarginSkipFunc dsScaleSkip = dsSkipFunc[drawFunc];
	DsLineFunc dsProcessLine = dsLineFunc[drawFunc];

	int ppc = (flags >> 8) & 0x3F;
	// The map of the click: the plot of the map writes the number of
	// the item in the page of the map and not the colour of the pixel:
	// the number of the item must lie in the map as it is.
	if (flags & kDRAWSHP_TABLE)
		ppc = 4;
	DsPlotFunc dsPlot = dsPlotFunc[ppc];
	DsPlotFunc dsPlot2 = dsPlotFunc[ppc], dsPlot3 = dsPlotFunc[ppc];
	if (_vm->gameFlags().gameID == lol::kGameKyra3 && (flags & kDRAWSHP_PRIORITY))
		dsPlot3 = dsPlotFunc[ppc & ~8];

	if (!dsPlot || !dsPlot2 || !dsPlot3) {
		if (!dsPlot2)
			warning("Missing drawShape plotting method type %d", ppc);
		if (dsPlot3 != dsPlot2 && !dsPlot3)
			warning("Missing drawShape plotting method type %d", ppc & ~8);
		return;
	}

	int curY = y;
	const uint8 *src = shapeData;
	uint8 *dst = _dsDstPage = getPagePtr(pageNum);

	const ScreenDim *dsDim = getScreenDim(sd);
	dst += (dsDim->sx << 3);

	if (!(flags & kDRAWSHP_WINREL))
		x -= (dsDim->sx << 3);

	int x2 = (dsDim->w << 3);
	int y1 = dsDim->sy;
	if (flags & kDRAWSHP_WINREL)
		y += y1;

	int y2 = y1 + dsDim->h;

	uint16 shapeFlags = READ_LE_UINT16(src); src += 2;

	int shapeHeight = *src++;
	uint16 shapeWidth = READ_LE_UINT16(src); src += 2;

	// The size of the shape as it is in the file: the picture of the pack
	// holds the whole shape, so a shape that the screen cuts must not be
	// drawn out of the pack.
	const int shapeHeightOrig = shapeHeight;
	const int shapeWidthOrig = shapeWidth;

	int shpWidthScaled1 = shapeWidth;
	int shpWidthScaled2 = shapeWidth;

	if (flags & kDRAWSHP_SCALE) {
		shapeHeight = (shapeHeight * _dsScaleH) >> 8;
		shpWidthScaled1 = shpWidthScaled2 = (shapeWidth * _dsScaleW) >> 8;

		if (!shapeHeight || !shpWidthScaled1)
			return;
	}

	if (flags & kDRAWSHP_CENTER) {
		x -= (shpWidthScaled1 >> 1);
		y -= (shapeHeight >> 1);
	}

	src += 3;

	uint16 frameSize = READ_LE_UINT16(src); src += 2;

	int colorTableColors = ((_vm->game() != lol::kGameKyra1) && (shapeFlags & 4)) ? *src++ : 16;

	if (!(flags & kDRAWSHP_COLOR) && (shapeFlags & 1))
		_dsColorTable = src;

	if (flags & kDRAWSHP_COMPACT)
		src += colorTableColors;

	if (!(shapeFlags & 2)) {
		decodeFrame4(src, _animBlockPtr, frameSize);
		src = _animBlockPtr;
	}

	// The pack of the PNGs: the rows of the figure that the screen cuts
	// at the top (the figure of the pack is drawn with the geometry of the
	// draw of 1994).
	int packCutY = 0;

	int t = (flags & kDRAWSHP_YFLIP) ? y2 - y - shapeHeight : y - y1;

	if (t < 0) {
		shapeHeight += t;
		if (shapeHeight <= 0) {
			return;
		}

		packCutY = -t;

		t *= -1;
		const uint8 *srcBackUp = nullptr;

		do {
			_dsOffscreenScaleVal1 = 0;
			srcBackUp = src;
			_dsTmpWidth = shapeWidth;

			int cnt = shapeWidth;
			(this->*dsScaleSkip)(dst, src, cnt);

			scaleCounterV += _dsScaleH;

			if (scaleCounterV & 0xFF00) {
				uint8 r = scaleCounterV >> 8;
				scaleCounterV &= 0xFF;
				t -= r;
			}
		} while (!(scaleCounterV & 0xFF00) && (t > 0));

		if (t < 0) {
			src = srcBackUp;
			scaleCounterV += (-t << 8);
		}

		if (!(flags & kDRAWSHP_YFLIP))
			y = y1;
	}

	t = (flags & kDRAWSHP_YFLIP) ? y + shapeHeight - y1 : y2 - y;
	if (t <= 0)
		return;

	if (t < shapeHeight) {
		shapeHeight = t;
		if (flags & kDRAWSHP_YFLIP)
			y = y1;
	}

	_dsOffscreenLeft = 0;
	if (x < 0) {
		shpWidthScaled1 += x;
		_dsOffscreenLeft = -x;
		if (_dsOffscreenLeft >= shpWidthScaled2)
			return;
		x = 0;
	}

	_dsOffscreenRight = 0;
	t = x2 - x;

	if (t <= 0)
		return;

	if (t < shpWidthScaled1) {
		shpWidthScaled1 = t;
		_dsOffscreenRight = shpWidthScaled2 - _dsOffscreenLeft - shpWidthScaled1;
	}

	int dsPitch = 320;
	int ty = y;

	if (flags & kDRAWSHP_YFLIP) {
		dsPitch *= -1;
		ty = ty - 1 + shapeHeight;
	}

	if (flags & kDRAWSHP_XFLIP) {
		SWAP(_dsOffscreenLeft, _dsOffscreenRight);
		dst += (shpWidthScaled1 - 1);
	}

	dst += (320 * ty + x);

	if (flags & kDRAWSHP_SCALE) {
		_dsOffscreenRight = 0;
		_dsOffscreenScaleVal2 = _dsOffscreenLeft;
		_dsOffscreenLeft <<= 8;
		_dsOffscreenScaleVal1 = (_dsOffscreenLeft % _dsScaleW) * -1;
		_dsOffscreenLeft /= _dsScaleW;
	}

	if (shapeHeight <= 0 || shpWidthScaled1 <= 0)
		return;

	// The pack of the PNGs: the shape is drawn in true colour, out of the
	// pack, and not into the page of 8 bit indices.  The draw must be a
	// plain one: the picture of the pack is the shape as it is in the file
	// - no scale, no flip, no fade of the shape, no table of colours of its
	// own - and the screen must not cut it.
	// The way the shape is plotted must be the way the pack was made.  The
	// pack holds the shape under the table of colours of the shape itself,
	// and the pixels of the index 0 of that table are the transparent ones.
	// The plot type 5 is that way (the table of colours, and the pixels of
	// the index 0 keep what is under them), and the plot type 1 is that way
	// for a shape that carries no table of colours.
	// The plot type 0 and the plot type 4 write every pixel of the shape:
	// the picture of the pack is opaque there, and the pixels of the index
	// 0 of the palette are the colour of the index 0.
	const bool ownColorTable = (shapeFlags & 1) != 0;
	const bool plainPlot = (ppc == 0 && !ownColorTable) ||
	                       (ppc == 1 && !ownColorTable) ||
	                       ((ppc == 4 || ppc == 5) && ownColorTable &&
	                        !(flags & kDRAWSHP_COLOR));
	// The draw of 1994 does not write the pixels of the index 0 of a
	// shape: the run of the index 0 is a run of skipped pixels and the page
	// keeps what was under it.  The figure of the pack must not write them
	// either, so the page of the port is the page of the game.
	//
	// The plot 4 writes the pixels of the index of the table of the colours
	// of the shape that is 0 as the index 0 of the palette of the screen:
	// the shape has no pixel of the command 0 of its own, but the table of
	// its colours can map a command to the index 0.
	const bool opaquePlot = (ppc == 4);

	bool packDrawn = false;
	if (_trueColour) {
		const uint8 *pageBase = getPagePtr(pageNum);
		const int destX = (int)((dst - pageBase) % SCREEN_W);
		const int destY = (int)((dst - pageBase) / SCREEN_W);

		// The census of the pack (the wave W9-CONNECT): the reason of every
		// refusal is counted.
		char whyBuffer[160];
		const char *why = "drawn out of the pack";

		// The draw of 1994 is a plain one when the screen does not cut the
		// shape, when the shape is not turned over and not scaled, and when
		// the colours of its pixels are the colours of the palette of the
		// scene.
		const bool plain = haveShapeOrigin && plainPlot && _dsShapeFadingLevel == 0 &&
		                   !(flags & (kDRAWSHP_SCALE | kDRAWSHP_XFLIP | kDRAWSHP_YFLIP)) &&
		                   shapeHeight == shapeHeightOrig && shpWidthScaled1 == shapeWidthOrig;

		if (getenv("LOL_TRACE_DRAW"))
			fprintf(stderr, "SHAPE: member %s frame %d plot %d plain %d ownTable %d at %d,%d dest %dx%d src %dx%d flags %d fading %d page %d margin %d\n",
			        shapeOrigin.member.c_str(), shapeOrigin.frame, ppc, plain ? 1 : 0,
			        ownColorTable ? 1 : 0, destX, destY, shpWidthScaled1, shapeHeight,
			        shapeWidthOrig, shapeHeightOrig, (int)flags, _dsShapeFadingLevel, pageNum,
			        _dsOffscreenLeft);

		if (!haveShapeOrigin)
			why = "the origin of the shape is not known";
		else if (!packServesMember(shapeOrigin.member.str()))
			// The pack holds another copy of the member: the copy of the
			// container that the engine does not read.
			why = "the pack holds another copy of the member";
		else if (plain)
			// The run of the index 0 of a shape is a run of skipped
			// pixels: the draw of 1994 writes no pixel of it, whatever
			// the plot of the shape is.
			packDrawn = drawPackFigure(pageNum, shapeOrigin.member.c_str(), shapeOrigin.frame,
			                           destX, destY, shapeWidthOrig, shapeHeightOrig,
			                           opaquePlot, true, &why);
		else {
			// The draw of 1994 is not a plain one: the figure of the pack is
			// drawn with the geometry of the draw of 1994: the screen cuts
			// the shape, the shape is turned over and it is scaled, and the
			// colours of its pixels are the colours of the table of the
			// overlay (the lamp of the level).
			PackGeometry geo;
			geo.destX = destX - ((flags & kDRAWSHP_XFLIP) ? (shpWidthScaled1 - 1) : 0);
			geo.destY = destY - ((flags & kDRAWSHP_YFLIP) ? (shapeHeight - 1) : 0);
			geo.destW = shpWidthScaled1;
			geo.destH = shapeHeight;
			geo.srcW = shapeWidthOrig;
			geo.srcH = shapeHeightOrig;
			geo.flipX = (flags & kDRAWSHP_XFLIP) != 0;
			geo.flipY = (flags & kDRAWSHP_YFLIP) != 0;
			geo.scaleW = _dsScaleW;
			geo.scaleH = _dsScaleH;
			geo.marginX = _dsOffscreenLeft;
			geo.stateX = (flags & kDRAWSHP_SCALE) ? _dsOffscreenScaleVal1 : 0;
			geo.cutX = (flags & kDRAWSHP_SCALE) ? _dsOffscreenScaleVal2 : 0;
			geo.cutY = packCutY;
			geo.table = _dsShapeFadingTable;
			geo.level = _dsShapeFadingLevel;
			geo.bgTable = _dsBackgroundFadingTable;
			geo.plotType = ppc;
			// The draw that is not scaled eats the row of the source when
			// it draws it: the next row of the figure is the next row of
			// the source.  The draw that is scaled takes the row of the
			// source in the skip of the scale.
			geo.noScale = (drawFunc < 4);
			geo.opaque = opaquePlot;

			// The plots that the runtime serves: the plot 0 and the plot 4
			// write every pixel of the shape, the plot 1 and the plot 5
			// write the pixels of the table of the overlay, the plot 37
			// writes the fading of the background of the pixels that the
			// table of the colours of the shape names 255, and the plot 33
			// writes the spots of blood on the floor.
			// The figures that carry a table of the colours of their own
			// (the monsters, the plot 37) are drawn out of the pack with
			// that table: the index of the picture of the pack is the index
			// of the shape of 1994, and the table of the shape turns it into
			// the index of the palette of the screen.
			// The map of the click: the number of the item lies in the page
			// of the map, and the game finds the item under the pointer by
			// that number.  The shapes of the port hold the geometry of the
			// figures and not their pixels, and the draw of 1994 has no
			// pixels to draw: the map of the click (the plot 4 with a table
			// of the colours) is drawn out of the pack of the PNGs, the way
			// the picture of the item is, but with the number of the item
			// under every pixel of the picture of the pack that is not
			// transparent.
			if (flags & kDRAWSHP_TABLE) {
				// The table of the map of the click holds the number of the
				// item under every index of the colours of the figure but
				// the index 0 and the index 255.
				int value = 0;
				for (int i = 1; i < 255 && !value; i++)
					value = _dsColorTable ? _dsColorTable[i] : 0;
				if (!value) {
					snprintf(whyBuffer, sizeof(whyBuffer),
					         "the table of the map of the click is empty");
					why = whyBuffer;
				} else
					packDrawn = drawPackFigureGeometry(pageNum, shapeOrigin.member.c_str(),
					                                    shapeOrigin.frame, geo, &why, value);
			} else {
				// The plot 21 (the white tower spirits) and the plot 52 (the
				// projectiles, the ghosts of the white tower) are plots of 1994
				// that map through the table of colours and the tables of
				// transparency (drawShapePlotType21 / drawShapePlotType52),
				// the way the plots 16, 20 and 48 do; the pack picture is
				// baked with the table of colours of the shape, so the blend
				// (and for the plot 21 the fade and the skip of the zero) is
				// the only step of the geometry path (the report of the
				// operator of the 18th of December: the ghosts of the level 3
				// of the white tower were refused here — 86 draws of the plot
				// 52 — and were not drawn at all, the shape of the port holds
				// no pixels for the draw of 1994).
				const bool ownColorPlot = ((ppc == 5 || ppc == 21 || ppc == 37 || ppc == 52) && (flags & kDRAWSHP_COLOR));
				const bool knownPlot = (((ppc == 0 || ppc == 1 || ppc == 4 || ppc == 5 || ppc == 16 || ppc == 20 || ppc == 21 || ppc == 33 || ppc == 37 || ppc == 48 || ppc == 52) &&
				                        !(flags & kDRAWSHP_COLOR)) || ownColorPlot);
				if (!knownPlot) {
					snprintf(whyBuffer, sizeof(whyBuffer),
					         "the draw is not a plain one (the plot %d, the flags of the shape %d, the colour %d)",
					         ppc, (int)shapeFlags, (flags & kDRAWSHP_COLOR) ? 1 : 0);
					why = whyBuffer;
				} else
					packDrawn = drawPackFigureGeometry(pageNum, shapeOrigin.member.c_str(),
					                                    shapeOrigin.frame, geo, &why);
			}
		}

		_packCensus[why]++;
	}

	if (pageNum == 0 || pageNum == 1)
		addDirtyRect(x, y, shpWidthScaled1, shapeHeight);
	clearOverlayRect(pageNum, x, y, shpWidthScaled1, shapeHeight);



	// The picture of the pack is the figure: the page of the indices is
	// not written where the pack has the figure, and the figure of 1994
	// is not drawn there.
	if (packDrawn)
		return;

	// The shape of the port holds no pixels: the geometry of the shape is
	// in the data of the port, and the pixels of the figure are in the
	// pack of the PNGs.  The pack did not serve this figure, and the draw
	// of 1994 would read the pixels of the shape - and they are not there:
	// the read runs off the end of the frame of the animation, and the
	// game dies of it.  The measure: the shape of the palette of the
	// monster, the frame 16 of the member: the pack holds the sprite of
	// the monster under that number, and the shape of the palette is not
	// its picture.  The figure is not drawn at all.
	if (_trueColour && frameSize == 0)
		return;

	// The figure is not in the pack: the page of the indices is written
	// the way the game of 1994 writes it, and the mask of the true colour
	// path says that the page is seen there.
	uint8 *d = dst;

	bool normalPlot = true;
	while (true) {
		while (!(scaleCounterV & 0xFF00)) {
			scaleCounterV += _dsScaleH;
			if (!(scaleCounterV & 0xFF00)) {
				_dsTmpWidth = shapeWidth;
				int cnt = shapeWidth;
				(this->*dsScaleSkip)(d, src, cnt);
			}
		}

		const uint8 *b_src = src;

		do {
			src = b_src;
			_dsTmpWidth = shapeWidth;
			int cnt = _dsOffscreenLeft;
			int scaleState = (this->*dsProcessMargin)(d, src, cnt);

			if (_dsTmpWidth) {
				cnt += shpWidthScaled1;
				if (cnt > 0) {
					if (flags & kDRAWSHP_PRIORITY)
						normalPlot = (curY > _maskMinY && curY < _maskMaxY);
					dsPlot = normalPlot ? dsPlot2 : dsPlot3;
					(this->*dsProcessLine)(d, src, dsPlot, cnt, scaleState);
				}
				cnt += _dsOffscreenRight;
				if (cnt)
					(this->*dsScaleSkip)(d, src, cnt);
			}
			dst += dsPitch;
			d = dst;
			++curY;

			if (!--shapeHeight)
				return;

			scaleCounterV -= 0x100;
		} while (scaleCounterV & 0xFF00);
	}
}

int Screen::drawShapeMarginNoScaleUpwind(uint8 *&dst, const uint8 *&src, int &cnt) {
	while (cnt-- > 0) {
		if (*src++)
			continue;
		cnt = cnt + 1 - (*src++);
	}

	cnt++;
	dst -= cnt;
	return 0;
}

int Screen::drawShapeMarginNoScaleDownwind(uint8 *&dst, const uint8 *&src, int &cnt) {
	while (cnt-- > 0) {
		if (*src++)
			continue;
		cnt = cnt + 1 - (*src++);
	}

	cnt++;
	dst += cnt;
	return 0;
}

int Screen::drawShapeMarginScaleUpwind(uint8 *&dst, const uint8 *&src, int &cnt) {
	_dsTmpWidth -= cnt;

	while (cnt > 0) {
		--cnt;
		if (*src++)
			continue;

		cnt = cnt + 1 - (*src++);
	}

	if (!cnt)
		return _dsOffscreenScaleVal1;

	_dsTmpWidth += cnt;

	int i = (_dsOffscreenLeft - cnt) * _dsScaleW;
	int res = i & 0xFF;
	i >>= 8;
	i -= _dsOffscreenScaleVal2;
	dst += i;
	cnt = -i;

	return res;
}

int Screen::drawShapeMarginScaleDownwind(uint8 *&dst, const uint8 *&src, int &cnt) {
	_dsTmpWidth -= cnt;

	while (cnt > 0) {
		--cnt;
		if (*src++)
			continue;

		cnt = cnt + 1 - (*src++);
	}

	if (!cnt)
		return _dsOffscreenScaleVal1;

	_dsTmpWidth += cnt;

	int i = (_dsOffscreenLeft - cnt) * _dsScaleW;
	int res = i & 0xFF;
	i >>= 8;
	i -= _dsOffscreenScaleVal2;
	dst -= i;
	cnt = -i;

	return res;
}

int Screen::drawShapeSkipScaleUpwind(uint8 *&dst, const uint8 *&src, int &cnt) {
	cnt = _dsTmpWidth;

	if (cnt <= 0)
		return 0;

	do {
		--cnt;
		if (*src++)
			continue;
		cnt = cnt + 1 - (*src++);
	} while (cnt > 0);

	return 0;
}

int Screen::drawShapeSkipScaleDownwind(uint8 *&dst, const uint8 *&src, int &cnt) {
	cnt = _dsTmpWidth;
	bool found = false;

	if (cnt == 0)
		return 0;

	do {
		--cnt;
		if (*src++)
			continue;
		found = true;
		cnt = cnt + 1 - (*src++);
	} while (cnt > 0);

	return found ? 0 : _dsOffscreenScaleVal1;
}

void Screen::drawShapeProcessLineNoScaleUpwind(uint8 *&dst, const uint8 *&src, const DsPlotFunc plot, int &cnt, int16) {
	do {
		uint8 c = *src++;
		if (c) {
			uint8 *d = dst++;
			(this->*plot)(d, c);
			cnt--;
		} else {
			c = *src++;
			dst += c;
			cnt -= c;
		}
	} while (cnt > 0);
}

void Screen::drawShapeProcessLineNoScaleDownwind(uint8 *&dst, const uint8 *&src, const DsPlotFunc plot, int &cnt, int16) {
	do {
		uint8 c = *src++;
		if (c) {
			uint8 *d = dst--;
			(this->*plot)(d, c);
			cnt--;
		} else {
			c = *src++;
			dst -= c;
			cnt -= c;
		}
	} while (cnt > 0);
}

void Screen::drawShapeProcessLineScaleUpwind(uint8 *&dst, const uint8 *&src, const DsPlotFunc plot, int &cnt, int16 scaleState) {
	int c = 0;

	do {
		if ((scaleState & 0x8000) || !(scaleState & 0xFF00)) {
			c = *src++;
			_dsTmpWidth--;
			if (c) {
				scaleState += _dsScaleW;
			} else {
				_dsTmpWidth++;
				c = *src++;
				_dsTmpWidth -= c;
				int r = c * _dsScaleW + scaleState;
				dst += (r >> 8);
				cnt -= (r >> 8);
				scaleState = r & 0xFF;
			}
		} else if (scaleState) {
			(this->*plot)(dst++, c);
			scaleState -= 0x100;
			cnt--;
		}
	} while (cnt > 0);

	cnt = -1;
}

void Screen::drawShapeProcessLineScaleDownwind(uint8 *&dst, const uint8 *&src, const DsPlotFunc plot, int &cnt, int16 scaleState) {
	int c = 0;

	do {
		if ((scaleState & 0x8000) || !(scaleState & 0xFF00)) {
			c = *src++;
			_dsTmpWidth--;
			if (c) {
				scaleState += _dsScaleW;
			} else {
				_dsTmpWidth++;
				c = *src++;
				_dsTmpWidth -= c;
				int r = c * _dsScaleW + scaleState;
				dst -= (r >> 8);
				cnt -= (r >> 8);
				scaleState = r & 0xFF;
			}
		} else {
			(this->*plot)(dst--, c);
			scaleState -= 0x100;
			cnt--;
		}
	} while (cnt > 0);

	cnt = -1;
}

void Screen::drawShapePlotType0(uint8 *dst, uint8 cmd) {
	*dst = cmd;
}

void Screen::drawShapePlotType1(uint8 *dst, uint8 cmd) {
	for (int i = 0; i < _dsShapeFadingLevel; ++i)
		cmd = _dsShapeFadingTable[cmd];

	if (cmd)
		*dst = cmd;
}

void Screen::drawShapePlotType3_7(uint8 *dst, uint8 cmd) {
	cmd = *dst;
	for (int i = 0; i < _dsShapeFadingLevel; ++i)
		cmd = _dsShapeFadingTable[cmd];

	if (cmd)
		*dst = cmd;
}

void Screen::drawShapePlotType4(uint8 *dst, uint8 cmd) {
	*dst = _dsColorTable[cmd];
}

void Screen::drawShapePlotType5(uint8 *dst, uint8 cmd) {
	cmd = _dsColorTable[cmd];
	for (int i = 0; i < _dsShapeFadingLevel; ++i)
		cmd = _dsShapeFadingTable[cmd];

	if (cmd)
		*dst = cmd;
}

void Screen::drawShapePlotType6(uint8 *dst, uint8 cmd) {
	int t = _drawShapeVar4 + _drawShapeVar5;
	if (t & 0xFF00) {
		cmd = dst[_drawShapeVar3];
		t &= 0xFF;
	} else {
		cmd = _dsColorTable[cmd];
	}

	_drawShapeVar4 = t;
	*dst = cmd;
}

void Screen::drawShapePlotType8(uint8 *dst, uint8 cmd) {
	uint32 relOffs = dst - _dsDstPage;
	int t = (_shapePages[0][relOffs] & 0x7F) & 0x87;
	if (_dsDrawLayer < t)
		cmd = _shapePages[1][relOffs];

	*dst = cmd;
}

void Screen::drawShapePlotType9(uint8 *dst, uint8 cmd) {
	uint32 relOffs = dst - _dsDstPage;
	int t = (_shapePages[0][relOffs] & 0x7F) & 0x87;
	if (_dsDrawLayer < t) {
		cmd = _shapePages[1][relOffs];
	} else {
		for (int i = 0; i < _dsShapeFadingLevel; ++i)
			cmd = _dsShapeFadingTable[cmd];
	}

	if (cmd)
		*dst = cmd;
}

void Screen::drawShapePlotType11_15(uint8 *dst, uint8 cmd) {
	uint32 relOffs = dst - _dsDstPage;
	int t = (_shapePages[0][relOffs] & 0x7F) & 0x87;

	if (_dsDrawLayer < t) {
		cmd = _shapePages[1][relOffs];
	} else {
		cmd = *dst;
		for (int i = 0; i < _dsShapeFadingLevel; ++i)
			cmd = _dsShapeFadingTable[cmd];
	}

	if (cmd)
		*dst = cmd;
}

void Screen::drawShapePlotType12(uint8 *dst, uint8 cmd) {
	uint32 relOffs = dst - _dsDstPage;
	int t = (_shapePages[0][relOffs] & 0x7F) & 0x87;
	if (_dsDrawLayer < t) {
		cmd = _shapePages[1][relOffs];
	} else {
		cmd = _dsColorTable[cmd];
	}

	*dst = cmd;
}

void Screen::drawShapePlotType13(uint8 *dst, uint8 cmd) {
	uint32 relOffs = dst - _dsDstPage;
	int t = (_shapePages[0][relOffs] & 0x7F) & 0x87;
	if (_dsDrawLayer < t) {
		cmd = _shapePages[1][relOffs];
	} else {
		cmd = _dsColorTable[cmd];
		for (int i = 0; i < _dsShapeFadingLevel; ++i)
			cmd = _dsShapeFadingTable[cmd];
	}

	if (cmd)
		*dst = cmd;
}

void Screen::drawShapePlotType14(uint8 *dst, uint8 cmd) {
	uint32 relOffs = dst - _dsDstPage;
	int t = (_shapePages[0][relOffs] & 0x7F) & 0x87;
	if (_dsDrawLayer < t) {
		cmd = _shapePages[1][relOffs];
	} else {
		t = _drawShapeVar4 + _drawShapeVar5;
		if (t & 0xFF00) {
			cmd = dst[_drawShapeVar3];
			t &= 0xFF;
		} else {
			cmd = _dsColorTable[cmd];
		}
	}

	_drawShapeVar4 = t;
	*dst = cmd;
}

void Screen::drawShapePlotType16(uint8 *dst, uint8 cmd) {
	uint8 tOffs = _dsTransparencyTable1[cmd];
	if (!(tOffs & 0x80))
		cmd = _dsTransparencyTable2[tOffs << 8 | *dst];
	*dst = cmd;
}

void Screen::drawShapePlotType20(uint8 *dst, uint8 cmd) {
	cmd = _dsColorTable[cmd];
	uint8 tOffs = _dsTransparencyTable1[cmd];
	if (!(tOffs & 0x80))
		cmd = _dsTransparencyTable2[tOffs << 8 | *dst];

	*dst = cmd;
}

void Screen::drawShapePlotType21(uint8 *dst, uint8 cmd) {
	cmd = _dsColorTable[cmd];
	uint8 tOffs = _dsTransparencyTable1[cmd];
	if (!(tOffs & 0x80))
		cmd = _dsTransparencyTable2[tOffs << 8 | *dst];

	for (int i = 0; i < _dsShapeFadingLevel; ++i)
		cmd = _dsShapeFadingTable[cmd];

	if (cmd)
		*dst = cmd;
}

void Screen::drawShapePlotType33(uint8 *dst, uint8 cmd) {
	if (cmd == 255) {
		*dst = _dsBackgroundFadingTable[*dst];
	} else {
		for (int i = 0; i < _dsShapeFadingLevel; ++i)
			cmd = _dsShapeFadingTable[cmd];
		if (cmd)
			*dst = cmd;
	}
}

void Screen::drawShapePlotType37(uint8 *dst, uint8 cmd) {
	cmd = _dsColorTable[cmd];

	if (cmd == 255) {
		cmd = _dsBackgroundFadingTable[*dst];
	} else {
		for (int i = 0; i < _dsShapeFadingLevel; ++i)
			cmd = _dsShapeFadingTable[cmd];
	}

	if (cmd)
		*dst = cmd;
}

void Screen::drawShapePlotType48(uint8 *dst, uint8 cmd) {
	uint8 offs = _dsTransparencyTable1[cmd];
	if (!(offs & 0x80))
		cmd = _dsTransparencyTable2[(offs << 8) | *dst];
	*dst = cmd;
}

void Screen::drawShapePlotType52(uint8 *dst, uint8 cmd) {
	cmd = _dsColorTable[cmd];
	uint8 offs = _dsTransparencyTable1[cmd];

	if (!(offs & 0x80))
		cmd = _dsTransparencyTable2[(offs << 8) | *dst];

	*dst = cmd;
}

void Screen::decodeFrame1(const uint8 *src, uint8 *dst, uint32 size) {
	const uint8 *dstEnd = dst + size;

	struct Pattern {
		const uint8 *pos;
		uint16 len;
	};

	Pattern *patterns = new Pattern[3840];
	uint16 numPatterns = 0;
	uint8 nib = 0;

	uint16 code = decodeEGAGetCode(src, nib);
	uint8 last = code & 0xFF;

	uint8 *dstPrev = dst;
	uint16 count = 1;
	uint16 countPrev = 1;

	*dst++ = last;

	while (dst < dstEnd) {
		code = decodeEGAGetCode(src, nib);
		uint8 cmd = code >> 8;

		if (cmd--) {
			code = (cmd << 8) | (code & 0xFF);
			uint8 *tmpDst = dst;

			if (code < numPatterns) {
				const uint8 *tmpSrc = patterns[code].pos;
				countPrev = patterns[code].len;
				last = *tmpSrc;
				for (int i = 0; i < countPrev; i++)
					*dst++ = *tmpSrc++;

			} else {
				const uint8 *tmpSrc = dstPrev;
				count = countPrev;
				for (int i = 0; i < countPrev; i++)
					*dst++ = *tmpSrc++;
				*dst++ = last;
				countPrev++;
			}

			if (numPatterns < 3840) {
				patterns[numPatterns].pos = dstPrev;
				patterns[numPatterns++].len = ++count;
			}

			dstPrev = tmpDst;
			count = countPrev;

		} else {
			*dst++ = last = (code & 0xFF);

			if (numPatterns < 3840) {
				patterns[numPatterns].pos = dstPrev;
				patterns[numPatterns++].len = ++count;
			}

			dstPrev = dst - 1;
			count = 1;
			countPrev = 1;
		}
	}
	delete[] patterns;
}

uint16 Screen::decodeEGAGetCode(const uint8 *&pos, uint8 &nib) {
	uint16 res = READ_BE_UINT16(pos++);
	if ((++nib) & 1) {
		res >>= 4;
	} else {
		pos++;
		res &= 0xFFF;
	}
	return res;
}

void Screen::decodeFrame3(const uint8 *src, uint8 *dst, uint32 size, bool isAmiga) {
	const uint8 *dstEnd = dst + size;
	while (dst < dstEnd) {
		int8 code = *src++;
		if (code == 0) {
			uint16 sz = isAmiga ? READ_LE_UINT16(src) : READ_BE_UINT16(src);
			src += 2;
			memset(dst, *src++, sz);
			dst += sz;
		} else if (code < 0) {
			memset(dst, *src++, -code);
			dst -= code;
		} else {
			memcpy(dst, src, code);
			dst += code;
			src += code;
		}
	}
}

uint Screen::decodeFrame4(const uint8 *src, uint8 *dst, uint32 dstSize) {
	uint8 *dstOrig = dst;
	uint8 *dstEnd = dst + dstSize;
	while (1) {
		int count = dstEnd - dst;
		if (count == 0)
			break;

		uint8 code = *src++;
		if (!(code & 0x80)) { // 8th bit isn't set
			int len = MIN(count, (code >> 4) + 3); //upper half of code is the length
			int offs = ((code & 0xF) << 8) | *src++; //lower half of code as byte 2 of offset.
			const uint8 *dstOffs = dst - offs;
			while (len--)
				*dst++ = *dstOffs++;
		} else if (code & 0x40) { // 7th bit is set
			int len = (code & 0x3F) + 3;
			if (code == 0xFE) {
				len = READ_LE_UINT16(src); src += 2;
				if (len > count)
					len = count;

				memset(dst, *src++, len); dst += len;
			} else {
				if (code == 0xFF) {
					len = READ_LE_UINT16(src);
					src += 2;
				}

				int offs = READ_LE_UINT16(src); src += 2;
				if (len > count)
					len = count;

				const uint8 *dstOffs = dstOrig + offs;
				while (len--)
					*dst++ = *dstOffs++;
			}
		} else if (code != 0x80) { // not just the 8th bit set.
			//Copy some bytes from source to dest.
			int len = MIN(count, code & 0x3F);
			while (len--)
				*dst++ = *src++;
		} else {
			break;
		}
	}
	return dst - dstOrig;
}

void Screen::decodeFrameDelta(uint8 *dst, const uint8 *src, bool noXor) {
	if (noXor)
		wrapped_decodeFrameDelta<true>(dst, src);
	else
		wrapped_decodeFrameDelta<false>(dst, src);
}

template<bool noXor>
void Screen::wrapped_decodeFrameDelta(uint8 *dst, const uint8 *src) {
	while (1) {
		uint8 code = *src++;
		if (code == 0) {
			uint8 len = *src++;
			code = *src++;
			while (len--) {
				if (noXor)
					*dst++ = code;
				else
					*dst++ ^= code;
			}
		} else if (code & 0x80) {
			code -= 0x80;
			if (code != 0) {
				dst += code;
			} else {
				uint16 subcode = READ_LE_UINT16(src); src += 2;
				if (subcode == 0) {
					break;
				} else if (subcode & 0x8000) {
					subcode -= 0x8000;
					if (subcode & 0x4000) {
						uint16 len = subcode - 0x4000;
						code = *src++;
						while (len--) {
							if (noXor)
								*dst++ = code;
							else
								*dst++ ^= code;
						}
					} else {
						while (subcode--) {
							if (noXor)
								*dst++ = *src++;
							else
								*dst++ ^= *src++;
						}
					}
				} else {
					dst += subcode;
				}
			}
		} else {
			while (code--) {
				if (noXor)
					*dst++ = *src++;
				else
					*dst++ ^= *src++;
			}
		}
	}
}

void Screen::decodeFrameDeltaPage(uint8 *dst, const uint8 *src, int pitch, bool noXor) {
	if (noXor)
		wrapped_decodeFrameDeltaPage<true>(dst, src, pitch);
	else
		wrapped_decodeFrameDeltaPage<false>(dst, src, pitch);
}

void Screen::convertAmigaGfx(uint8 *data, int w, int h, int depth, bool wsa, int bytesPerPlane) {
	const int planeWidth = (bytesPerPlane == -1) ? (w + 7) / 8 : bytesPerPlane;
	const int planeSize = planeWidth * h;
	const uint imageSize = planeSize * depth;

	// Our static buffer which holds the plane data. We need this
	// because the "data" pointer is both source and destination pointer.
	// The buffer has enough space to fit the AMIGA MSC files, which are
	// the biggest graphics files found in the AMIGA version.
	static uint8 temp[40320];
	assert(imageSize <= sizeof(temp));

	// WSA files store their graphics data in a little different format, than
	// the usual AMIGA graphics format used in BitMaps. Thus we need to do
	// some special handling for them here. Means we convert them into
	// the usual format.
	//
	// TODO: We might think of moving this conversion into the WSAMovieAmiga
	// class.
	if (wsa) {
		const byte *src = data;
		for (int y = 0; y < h; ++y) {
			for (int x = 0; x < planeWidth; ++x)
				for (int i = 0; i < depth; ++i)
					temp[y * planeWidth + x + planeSize * i] = *src++;
		}
	} else {
		memcpy(temp, data, imageSize);
	}

	for (int y = 0; y < h; ++y) {
		for (int x = 0; x < w; ++x) {
			const int bytePos = x / 8 + y * planeWidth;
			const int bitPos = 7 - (x & 7); // x & 7 == x % 8

			byte col = 0;

			for (int i = 0; i < depth; ++i)
				col |= ((temp[bytePos + planeSize * i] >> bitPos) & 1) << i;

			*data++ = col;
		}
	}
}

void Screen::convertAmigaMsc(uint8 *data) {
	// MSC files are always 320x144, thus we can safely assume
	// this to be correct. Also they contain 7 planes instead
	// of the normal 5 planes, which is used in 32 color mode.
	// The need for 7 planes can be explained, because the MSC
	// files have 6 bits for the layer number (bits 1 to 6)
	// and one bit for the "blocked" flag (bit 0), and every
	// plane contains one bit per pixel.
	convertAmigaGfx(data, 320, 144, 7);

	// We need to do some post conversion, since
	// the AMIGA MSC format is different from the DOS
	// one we use internally for our code.That is even
	// after converting it from the AMIGA plane based
	// approach to one byte per pixel approach.
	for (int i = 0; i < 320 * 144; ++i) {
		// The lowest bit indicates, whether the position
		// is walkable or not. If the bit is set, the
		// position is walkable, elsewise it is blocked.
		if (data[i] & 1)
			data[i] &= 0xFE;
		else
			data[i] |= 0x80;

		// The graphics layer for the pixel is saved
		// in the following format:
		// The highest bit set indicates the number of
		// the graphics layer. We count the first
		// bit as 0 here, thus we need to add one,
		// to get the correct number.
		//
		// Funnily since the first bit (bit 0) is
		// resevered for testing whether the position
		// is walkable or not, there is no possibility
		// for layer 1 to be present.
		int layer = 0;
		for (int k = 0; k < 7; ++k)
			if (data[i] & (1 << k))
				layer = k + 1;

		data[i] &= 0x80;
		data[i] |= layer;
	}
}

template<bool noXor>
void Screen::wrapped_decodeFrameDeltaPage(uint8 *dst, const uint8 *src, int pitch) {
	int count = 0;
	uint8 *dstNext = dst;
	while (1) {
		uint8 code = *src++;
		if (code == 0) {
			uint8 len = *src++;
			code = *src++;
			while (len--) {
				if (noXor)
					*dst++ = code;
				else
					*dst++ ^= code;

				if (++count == pitch) {
					count = 0;
					dstNext += SCREEN_W;
					dst = dstNext;
				}
			}
		} else if (code & 0x80) {
			code -= 0x80;
			if (code != 0) {
				dst += code;

				count += code;
				while (count >= pitch) {
					count -= pitch;
					dstNext += SCREEN_W;
					dst = dstNext + count;
				}
			} else {
				uint16 subcode = READ_LE_UINT16(src); src += 2;
				if (subcode == 0) {
					break;
				} else if (subcode & 0x8000) {
					subcode -= 0x8000;
					if (subcode & 0x4000) {
						uint16 len = subcode - 0x4000;
						code = *src++;
						while (len--) {
							if (noXor)
								*dst++ = code;
							else
								*dst++ ^= code;

							if (++count == pitch) {
								count = 0;
								dstNext += SCREEN_W;
								dst = dstNext;
							}
						}
					} else {
						while (subcode--) {
							if (noXor)
								*dst++ = *src++;
							else
								*dst++ ^= *src++;

							if (++count == pitch) {
								count = 0;
								dstNext += SCREEN_W;
								dst = dstNext;
							}
						}
					}
				} else {
					dst += subcode;

					count += subcode;
					while (count >= pitch) {
						count -= pitch;
						dstNext += SCREEN_W;
						dst = dstNext + count;
					}

				}
			}
		} else {
			while (code--) {
				if (noXor)
					*dst++ = *src++;
				else
					*dst++ ^= *src++;

				if (++count == pitch) {
					count = 0;
					dstNext += SCREEN_W;
					dst = dstNext;
				}
			}
		}
	}
}

uint8 *Screen::encodeShape(int x, int y, int w, int h, int flags) {
	uint8 *srcPtr = &_pagePtrs[_curPage][y * SCREEN_W + x];
	int16 shapeSize = 0;
	uint8 *tmp = srcPtr;
	int xpos = w;

	for (int i = h; i > 0; --i) {
		uint8 *start = tmp;
		shapeSize += w;
		xpos = w;
		while (xpos) {
			uint8 value = *tmp++;
			--xpos;

			if (!value) {
				shapeSize += 2;
				int16 curX = xpos;
				bool skip = false;

				while (xpos) {
					value = *tmp++;
					--xpos;

					if (value) {
						skip = true;
						break;
					}
				}

				if (!skip)
					++curX;

				curX -= xpos;
				shapeSize -= curX;

				while (curX > 0xFF) {
					curX -= 0xFF;
					shapeSize += 2;
				}
			}
		}

		tmp = start + SCREEN_W;
	}

	int16 shapeSize2 = shapeSize;
	if (_vm->gameFlags().useAltShapeHeader)
		shapeSize += 12;
	else
		shapeSize += 10;

	if (flags & 1)
		shapeSize += 16;

	uint8 table[274];
	int tableIndex = 0;

	uint8 *newShape = nullptr;
	newShape = new uint8[shapeSize+16];
	assert(newShape);

	byte *dst = newShape;

	if (_vm->gameFlags().useAltShapeHeader)
		dst += 2;

	WRITE_LE_UINT16(dst, (flags & 3)); dst += 2;
	*dst = h; dst += 1;
	WRITE_LE_UINT16(dst, w); dst += 2;
	*dst = h; dst += 1;
	WRITE_LE_UINT16(dst, shapeSize); dst += 2;
	WRITE_LE_UINT16(dst, shapeSize2); dst += 2;

	byte *src = srcPtr;
	if (flags & 1) {
		dst += 16;
		memset(table, 0, sizeof(table));
		tableIndex = 1;
	}

	for (int ypos = h; ypos > 0; --ypos) {
		uint8 *srcBackUp = src;
		xpos = w;
		while (xpos) {
			uint8 value = *src++;
			if (value) {
				if (flags & 1) {
					if (!table[value]) {
						if (tableIndex == 16) {
							value = 1;
						} else {
							table[0x100+tableIndex] = value;
							table[value] = tableIndex;
							++tableIndex;
							value = table[value];
						}
					} else {
						value = table[value];
					}
				}
				--xpos;
				*dst++ = value;
			} else {
				int16 temp = 1;
				--xpos;

				while (xpos) {
					if (*src)
						break;
					++src;
					++temp;
					--xpos;
				}

				while (temp > 0xFF) {
					*dst++ = 0;
					*dst++ = 0xFF;
					temp -= 0xFF;
				}

				if (temp & 0xFF) {
					*dst++ = 0;
					*dst++ = temp & 0xFF;
				}
			}
		}
		src = srcBackUp + SCREEN_W;
	}

	if (!(flags & 2)) {
		if (shapeSize > _animBlockSize) {
			dst = newShape;
			if (_vm->gameFlags().useAltShapeHeader)
				dst += 2;

			flags = READ_LE_UINT16(dst);
			flags |= 2;
			WRITE_LE_UINT16(dst, flags);
		} else {
			src = newShape;
			if (_vm->gameFlags().useAltShapeHeader)
				src += 2;
			if (flags & 1)
				src += 16;

			src += 10;
			uint8 *shapePtrBackUp = src;
			dst = _animBlockPtr;
			memcpy(dst, src, shapeSize2);

			int16 size = encodeShapeAndCalculateSize(_animBlockPtr, shapePtrBackUp, shapeSize2);
			if (size > shapeSize2) {
				shapeSize -= shapeSize2 - size;
				uint8 *newShape2 = new uint8[shapeSize];
				assert(newShape2);
				memcpy(newShape2, newShape, shapeSize);
				delete[] newShape;
				newShape = newShape2;
			} else {
				dst = shapePtrBackUp;
				src = _animBlockPtr;
				memcpy(dst, src, shapeSize2);
				dst = newShape;
				if (_vm->gameFlags().useAltShapeHeader)
					dst += 2;
				flags = READ_LE_UINT16(dst);
				flags |= 2;
				WRITE_LE_UINT16(dst, flags);
			}
		}
	}

	dst = newShape;
	if (_vm->gameFlags().useAltShapeHeader)
		dst += 2;
	WRITE_LE_UINT16((dst + 6), shapeSize);

	if (flags & 1) {
		dst = newShape + 10;
		if (_vm->gameFlags().useAltShapeHeader)
			dst += 2;
		src = &table[0x100];
		memcpy(dst, src, sizeof(uint8)*16);
	}

	return newShape;
}

int16 Screen::encodeShapeAndCalculateSize(uint8 *from, uint8 *to, int size_to) {
	byte *fromPtrEnd = from + size_to;
	bool skipPixel = true;
	byte *tempPtr = nullptr;
	byte *toPtr = to;
	byte *fromPtr = from;
	byte *toPtr2 = to;

	*to++ = 0x81;
	*to++ = *from++;

	while (from < fromPtrEnd) {
		byte *curToPtr = to;
		to = fromPtr;
		int size = 1;

		while (true) {
			byte curPixel = *from;
			if (curPixel == *(from+0x40)) {
				byte *toBackUp = to;
				to = from;

				for (int i = 0; i < (fromPtrEnd - from); ++i) {
					if (*to++ != curPixel)
						break;
				}
				--to;
				uint16 diffSize = (to - from);
				if (diffSize >= 0x41) {
					skipPixel = false;
					from = to;
					to = curToPtr;
					*to++ = 0xFE;
					WRITE_LE_UINT16(to, diffSize); to += 2;
					*to++ = curPixel;
					curToPtr = to;
					to = toBackUp;
					continue;
				} else {
					to = toBackUp;
				}
			}

			bool breakLoop = false;
			while (true) {
				if ((from - to) == 0) {
					breakLoop = true;
					break;
				}
				for (int i = 0; i < (from - to); ++i) {
					if (*to++ == curPixel)
						break;
				}
				if (*(to-1) == curPixel) {
					if (*(from+size-1) != *(to+size-2))
						continue;

					byte *fromBackUp = from;
					byte *toBackUp = to;
					--to;
					const int checkSize = fromPtrEnd - from;
					for (int i = 0; i < checkSize; ++i) {
						if (*from++ != *to++)
							break;
					}
					if (*(from - 1) == *(to - 1))
						++to;
					from = fromBackUp;
					int temp = to - toBackUp;
					to = toBackUp;
					if (temp >= size) {
						size = temp;
						tempPtr = toBackUp - 1;
					}
					break;
				} else {
					breakLoop = true;
					break;
				}
			}

			if (breakLoop)
				break;
		}

		to = curToPtr;
		if (size > 2) {
			uint16 word = 0;
			if (size <= 0x0A) {
				uint16 diffSize = from - tempPtr;
				if (diffSize <= 0x0FFF) {
					byte highByte = ((diffSize & 0xFF00) >> 8) + (((size & 0xFF) - 3) << 4);
					word = ((diffSize & 0xFF) << 8) | highByte;
					WRITE_LE_UINT16(to, word); to += 2;
					from += size;
					skipPixel = false;
					continue;
				}
			}

			if (size > 0x40) {
				*to++ = 0xFF;
				WRITE_LE_UINT16(to, size); to += 2;
			} else {
				*to++ = ((size & 0xFF) - 3) | 0xC0;
			}

			word = tempPtr - fromPtr;
			WRITE_LE_UINT16(to, word); to += 2;
			from += size;
			skipPixel = false;
		} else {
			if (!skipPixel) {
				toPtr2 = to;
				*to++ = 0x80;
			}

			if (*toPtr2 == 0xBF) {
				toPtr2 = to;
				*to++ = 0x80;
			}

			++(*toPtr2);
			*to++ = *from++;
			skipPixel = true;
		}
	}
	*to++ = 0x80;

	return (to - toPtr);
}

uint32 Screen::shadeRGBColor(uint32 col) {
	uint8 r = 0, g = 0, b = 0;
	_outputPixelFormat.colorToRGB(col, r, g, b);

	r = (r > _hiColorShadingLevel) ? r - _hiColorShadingLevel : 0;
	g = (g > _hiColorShadingLevel) ? g - _hiColorShadingLevel : 0;
	b = (b > _hiColorShadingLevel) ? b - _hiColorShadingLevel : 0;

	return _outputPixelFormat.RGBToColor(r, g, b);
}

void Screen::hideMouse() {
	++_mouseLockCount;
	_host->showMouse(false);
}

void Screen::showMouse() {
	if (_mouseLockCount == 1) {
		_host->showMouse(true);

		updateBackendScreen(true);
	}

	if (_mouseLockCount > 0)
		_mouseLockCount--;
}


bool Screen::isMouseVisible() const {
	return _mouseLockCount == 0;
}

void Screen::setShapePages(int page1, int page2, int minY, int maxY) {
	_shapePages[0] = _pagePtrs[page1];
	_shapePages[1] = _pagePtrs[page2];
	_maskMinY = minY;
	_maskMaxY = maxY;
}

void Screen::setMouseCursor(int x, int y, const byte *shape) {
	if (!shape)
		return;

	if (_vm->gameFlags().useAltShapeHeader)
		shape += 2;

	int mouseHeight = *(shape + 2);
	int mouseWidth = (READ_LE_UINT16(shape + 3)) + 2;

	if (_vm->gameFlags().useAltShapeHeader)
		shape -= 2;

	if (_vm->gameFlags().useHiRes) {
		x <<= 1;
		y <<= 1;
		mouseWidth <<= 1;
		mouseHeight <<= 1;
	}

	uint8 *cursor = new uint8[mouseHeight * mouseWidth];
	fillRect(0, 0, mouseWidth, mouseHeight, _cursorColorKey, 8);
	drawShape(8, shape, 0, 0, 0, 0);

	int xOffset = 0;

	if (_vm->gameFlags().useHiRes) {
		xOffset = mouseWidth;
		scale2x<uint8, uint8>(getPagePtr(8) + mouseWidth, SCREEN_W, getPagePtr(8), SCREEN_W, mouseWidth, mouseHeight);
		postProcessCursor(getPagePtr(8) + mouseWidth, mouseWidth, mouseHeight, SCREEN_W);
	} else {
		postProcessCursor(getPagePtr(8), mouseWidth, mouseHeight, SCREEN_W);
	}

	_host->showMouse(false);
	copyRegionToBuffer(8, xOffset, 0, mouseWidth, mouseHeight, cursor);
	_host->replaceCursor(cursor, mouseWidth, mouseHeight, x, y, _cursorColorKey);
	if (isMouseVisible())
		_host->showMouse(true);
	delete[] cursor;

	// makes sure that the cursor is drawn
	// we do not use Screen::updateScreen here
	// so we can be sure that changes to page 0
	// are NOT updated on the real screen here
	updateBackendScreen(true);
}

Palette &Screen::getPalette(int num) {
	assert(num >= 0 && (uint)num < _palettes.size());
	return *_palettes[num];
}

void Screen::copyPalette(const int dst, const int src) {
	getPalette(dst).copy(getPalette(src));
}

byte Screen::getShapeFlag1(int x, int y) {
	uint8 color = _shapePages[0][y * SCREEN_W + x];
	color &= 0x80;
	color ^= 0x80;

	if (color & 0x80)
		return 1;
	return 0;
}

byte Screen::getShapeFlag2(int x, int y) {
	uint8 color = _shapePages[0][y * SCREEN_W + x];
	color &= 0x7F;
	color &= 0x87;
	return color;
}

int Screen::getDrawLayer(int x, int y) {
	int xpos = x - 8;
	int ypos = y - 1;
	int layer = 1;

	for (int curX = xpos; curX < xpos + 16; ++curX) {
		int tempLayer = getShapeFlag2(curX, ypos);

		if (layer < tempLayer)
			layer = tempLayer;

		if (layer >= 7)
			return 7;
	}
	return layer;
}

int Screen::getDrawLayer2(int x, int y, int height) {
	int xpos = x - 8;
	int ypos = y - 1;
	int layer = 1;

	for (int useX = xpos; useX < xpos + 16; ++useX) {
		for (int useY = ypos - height; useY < ypos; ++useY) {
			int tempLayer = getShapeFlag2(useX, useY);

			if (tempLayer > layer)
				layer = tempLayer;

			if (tempLayer >= 7)
				return 7;
		}
	}
	return layer;
}


int Screen::setNewShapeHeight(uint8 *shape, int height) {
	if (_vm->gameFlags().useAltShapeHeader)
		shape += 2;

	int oldHeight = shape[2];
	shape[2] = height;
	return oldHeight;
}

int Screen::resetShapeHeight(uint8 *shape) {
	if (_vm->gameFlags().useAltShapeHeader)
		shape += 2;

	int oldHeight = shape[2];
	shape[2] = shape[5];
	return oldHeight;
}

void Screen::blockInRegion(int x, int y, int width, int height) {
	assert(_shapePages[0]);
	byte *toPtr = _shapePages[0] + (y * 320 + x);
	for (int i = 0; i < height; ++i) {
		byte *backUpTo = toPtr;
		for (int i2 = 0; i2 < width; ++i2)
			*toPtr++ &= 0x7F;
		toPtr = (backUpTo + 320);
	}
}

void Screen::blockOutRegion(int x, int y, int width, int height) {
	assert(_shapePages[0]);
	byte *toPtr = _shapePages[0] + (y * 320 + x);
	for (int i = 0; i < height; ++i) {
		byte *backUpTo = toPtr;
		for (int i2 = 0; i2 < width; ++i2)
			*toPtr++ |= 0x80;
		toPtr = (backUpTo + 320);
	}
}

void Screen::rectClip(int &x, int &y, int w, int h) {
	if (x < 0)
		x = 0;
	else if (x + w >= 320)
		x = 320 - w;

	if (y < 0)
		y = 0;
	else if (y + h >= 200)
		y = 200 - h;
}

void Screen::shakeScreen(int times) {
	static const int8 _shakeParaPC[] = { 32, 0, -4, 32, 0, 0 };
	static const int8 _shakeParaFMTOWNS[] = { 32, 0, -4, 48, 0, 4, 32, -4, 0, 32, 4, 0, 32, 0, 0 };

	const int8 *shakeData = _shakeParaPC;
	int steps = ARRAYSIZE(_shakeParaPC) / 3;

	// The FM-TOWNS version has a slightly better shake animation
	// TODO: check PC-98 version
	if (_vm->gameFlags().platform == lol::kPlatformFMTowns) {
		shakeData = _shakeParaFMTOWNS;
		steps = ARRAYSIZE(_shakeParaFMTOWNS) / 3;
	}

	lol::Event event;

	while (times--) {
		const int8 *data = shakeData;
		for (int i = 0; i < steps; ++i) {
			// The original PC version did not need an artificial delay, but we do or the shake will be
			// too fast to be actually seen.
			uint32 end = _host->getMillis() + data[0];
			_host->setShakePos(data[1], data[2]);

			for (uint32 now = _host->getMillis(); now < end; ) {
				// Update the event manager to keep smooth mouse pointer movement.
				while (_vm->eventManager()->pollEvent(event)) {
					if (event.type == lol::kEventKeyDown) {
						// This is really the only thing that should be handled.
						if (event.kbd.keycode == lol::kKeyQ && event.kbd.hasFlags(lol::kKeyCtrl))
							_vm->quitGame();
					}
				}
				updateBackendScreen(true);
				now = _host->getMillis();
				_host->delayMillis(MIN<uint>(end - now, 10));
			}
			data += 3;
		}
	}
}

bool Screen::buildShapeTableFromIndex(const char *filename, int tempPage, int dstPage) {
	// The pack of the PNGs: the pictures of the figures are in the pack, and
	// the geometry of the figures is in the data of the port.  The file of
	// the original game is not read.
	const std::vector<lol::ShapeEntry> *table =
		lol::GraphicsIndex::instance().shapes(filename);
	if (!table || table->empty())
		return false;

	// The pack holds one copy of every member: the copy of the container
	// that the engine reads is the copy the engine reads.
	if (!packServesMember(filename))
		return false;

	// The container of the shapes: the number of the shapes, the offset of
	// every shape and the shapes themselves.  The offset is counted from
	// the start of the container, and the shape itself is two bytes further
	// (the port reads the shape at that place).
	const uint32 count = (uint32)table->size();
	const uint32 headerSize = 2 + count * 4;
	// The head of the shape is ten bytes, the table of the colours of the
	// shape is sixteen bytes, and the decoder of the frame has no frame to
	// decode: the room of the shape is the head and the table.
	const uint32 shapeSize = lol::kShapeHeadSize;
	const uint32 total = headerSize + count * (2 + shapeSize);
	if (total > (uint32)_screenPageSize)
		return false;

	uint8 *dst = getPagePtr(dstPage);
	if (!dst)
		return false;

	memset(dst, 0, _screenPageSize);

	// the number of the shapes
	dst[0] = (uint8)(count & 0xFF);
	dst[1] = (uint8)((count >> 8) & 0xFF);

	for (uint32 i = 0; i < count; i++) {
		const uint32 at = headerSize + i * (2 + shapeSize);

		// the offset of the shape
		dst[2 + i * 4 + 0] = (uint8)(at & 0xFF);
		dst[2 + i * 4 + 1] = (uint8)((at >> 8) & 0xFF);
		dst[2 + i * 4 + 2] = (uint8)((at >> 16) & 0xFF);
		dst[2 + i * 4 + 3] = (uint8)((at >> 24) & 0xFF);

		// the head of the shape
		lol::writeShapeHead(dst + at + 2, (*table)[i]);
	}

	if (dstPage == 0 || tempPage == 0)
		_forceFullUpdate = true;

	// the census of the draws (the wave W9): the shapes of this member are
	// the ones that are copied out of this page
	notePageMember(dstPage, dst, filename);

	return true;
}

void Screen::loadBitmapFromData(const uint8 *data, uint32 size, int dstPage, const char *member) {
	if (!data || !size)
		return;

	uint8 *dstData = getPagePtr(dstPage);
	memset(dstData, 0, _screenPageSize);
	if (size > _screenPageSize)
		size = _screenPageSize;
	memcpy(dstData, data, size);

	// the census of the draws (the wave W9): the page carries the member
	// that was put into it
	notePageMember(dstPage, dstData, member);
}

bool Screen::loadBitmapFromPack(const char *filename, int tempPage, int dstPage, Palette *pal) {
	// The pack of the PNGs: the bitmap is a picture of the screen, and the
	// file of the original game is not read.  The picture of the pack is in
	// true colour: the colour of a pixel is the colour of the picture, and
	// the index of the colour is found in the palette of the bitmap.  The
	// palette of the bitmap is the palette of the screen at the moment the
	// bitmap is drawn (the port loads it into the palette of the screen),
	// so the index of the colour is the index of the screen, and the page
	// of 1994 holds it.
	if (!filename)
		return false;

	std::string member = filename;
	for (size_t i = 0; i < member.size(); i++)
		member[i] = (char)toupper((unsigned char)member[i]);

	// Only a bitmap of the game (a CPS) is served out of the pack this way.
	// A shape (a SHP) is served by the table of the shapes of the port: the
	// runtime needs the head of the shape and not its picture.
	if (member.size() < 4 || member.compare(member.size() - 4, 4, ".CPS") != 0)
		return false;

	// The pack holds one copy of every member: the copy of the container
	// that the engine reads is the copy the engine reads.
	if (!packServesMember(member))
		return false;

	const lol::PackEntry *entry = findPackFigure(member, 0);
	if (!entry)
		return false;

	lol::PngImage image;
	std::string message;
	if (!_pack.loadPixels(*entry, image, &message)) {
		error("the bitmap of the pack could not be read: %s", message.c_str());
		return false;
	}

	uint8 *dstData = getPagePtr(dstPage);
	if (!dstData)
		return false;

	memset(dstData, 0, _screenPageSize);
	if (getenv("LOL_TRACE_DRAW"))
		fprintf(stderr, "BITMAP: member %s the picture %dx%d the entry %dx%d the page %d the scale %d\n",
		        member.c_str(), (int)image.width, (int)image.height, (int)entry->width,
		        (int)entry->height, dstPage, _contentScale);

	// The map from the colour of the palette of the bitmap to the index of
	// its entry: the palette of the file is 6 bit, and the expansion of
	// the port is (v * 0xFF) / 0x3F.
	std::map<uint32, int> bitmapIndex;
	const std::vector<uint8_t> *bitmapPalette =
		lol::GraphicsIndex::instance().palette(member, packContainer(member));
	if (bitmapPalette && bitmapPalette->size() >= 0x300) {
		for (int i = 0; i < 256; i++) {
			const uint32 r = (((uint32)(*bitmapPalette)[i * 3 + 0] & 0x3F) * 0xFF) / 0x3F;
			const uint32 g = (((uint32)(*bitmapPalette)[i * 3 + 1] & 0x3F) * 0xFF) / 0x3F;
			const uint32 b = (((uint32)(*bitmapPalette)[i * 3 + 2] & 0x3F) * 0xFF) / 0x3F;
			const uint32 rgb = (r << 16) | (g << 8) | b;
			if (bitmapIndex.find(rgb) == bitmapIndex.end())
				bitmapIndex[rgb] = i;
		}
	}

	// The scale of the picture of the pack: the picture of the factor 4 has
	// four times the pixels of the cell, and the picture of the factor 1
	// (the fallback of the member that has no picture of the factor 4) has
	// one pixel for the cell.
	//
	// The manifest tells the size of the picture of the factor 4, and the
	// picture that is decoded tells its own size: the two tell the scale of
	// the picture together.
	const int scale = _contentScale;
	const int picWidth = (scale > 1 && entry->widthX4 != 0) ? (int)entry->widthX4
	                                                          : (int)entry->width;
	const int picHeight = (scale > 1 && entry->heightX4 != 0) ? (int)entry->heightX4
	                                                            : (int)entry->height;
	const int imgScale = (scale > 1 && (int)image.width == picWidth &&
	                      (int)image.height == picHeight)
	                     ? scale
	                     : 1;

	// The frame of the true colour path: at the scale of 4 the picture of the
	// factor 4 is the picture of the background, and its pixels go into the
	// blocks of the cells.
	const int buffer = _pageMapping[dstPage];
	std::vector<uint8> &tcPixels = _tcPixels[buffer];
	std::vector<uint8> &tcMask = _tcMask[buffer];
	std::vector<uint8> &tcIndex = _tcIndex[buffer];
	std::vector<uint8> &tcArt = _tcArt[buffer];
	std::vector<uint8> &tcArtPixels = _tcArtPixels[buffer];
	if (scale > 1) {
		if (tcPixels.empty()) {
			tcPixels.assign(trueColourCells() * tcCellBytes(), 0);
			tcMask.assign(trueColourCells(), 0);
			tcIndex.assign(trueColourCells(), 0);
		}

		// The bitmap covers the whole screen: the figures of the pack that
		// the page held are gone.  The clear is before the draw of the
		// picture: the picture of the factor 4 is the picture of the
		// background, and it goes into the blocks of the cells.
		if (tcArt.size() < trueColourCells())
			tcArt.assign(trueColourCells(), 0);
		if (tcArtPixels.size() < trueColourCells() * tcCellBytes())
			tcArtPixels.assign(trueColourCells() * tcCellBytes(), 0);

		clearTrueColourRect(dstPage, 0, 0, SCREEN_W, _screenHeight);
	}

	// The picture of the pack is in true colour: the index of the colour
	// of the pixel is found in the palette of the bitmap, and the index is
	// what the page of 1994 holds.
	// The picture of a bitmap of the game is the picture of the file: it is
	// in the left upper corner of the page of the screen, and it is not the
	// size of the page.  The lines of the picture are copied one by one, and
	// the rest of the page keeps the index 0.
	//
	// The page of 1994 holds one index for the cell: the picture of the
	// factor 4 is taken back to the cells of the game, and its pixels go
	// into the block of the cell of the true colour frame.
	//
	// At the scale of 4 the page of the indices holds the indices of the
	// picture of the factor 1: the colours of the picture of the factor 4
	// are the colours of the upscale, and they are not the colours of the
	// palette of the scene.  The legacy path of the screen (the palette of
	// the scene, the interface, the copies of the pages) must behave the
	// way it behaves at the scale of 1, and the picture of the factor 1 is
	// the picture of the scale of 1.
	lol::PngImage baseImage;
	bool haveBase = false;
	if (scale > 1) {
		if (_pack.loadPixelsBase(*entry, baseImage, &message))
			haveBase = true;
		else
			// The member has no picture of the factor 1: the picture of the
			// scale of the content is the picture of the factor 1 as well.
			baseImage = image;
	}
	const lol::PngImage &legacyImage = (scale > 1) ? baseImage : image;
	const int legacyScale = (scale > 1 && haveBase) ? 1 : imgScale;

	for (int row = 0; row < (int)legacyImage.height / legacyScale; row++) {
		for (int col = 0; col < (int)legacyImage.width / legacyScale; col++) {
			const size_t at = (size_t)row * SCREEN_W + col;
			if (at >= (size_t)_screenPageSize)
				break;
			const size_t i = ((size_t)(row * legacyScale) * legacyImage.width + (col * legacyScale)) * 4;
			const uint32 rgb = ((uint32)legacyImage.pixels[i + 0] << 16) |
							((uint32)legacyImage.pixels[i + 1] << 8) |
							(uint32)legacyImage.pixels[i + 2];
			// The index of the colour of the pixel: the picture of the
			// factor 1 holds the colours of the palette of the bitmap, and
			// the index of the colour is the index of the entry of it.
			int index = _pack.paletteIndex(member, rgb, packContainer(member));
			if (index < 0) {
				std::map<uint32, int>::const_iterator it = bitmapIndex.find(rgb);
				index = (it != bitmapIndex.end()) ? it->second : 0;
			}
			dstData[at] = (uint8)index;

			if (scale > 1) {
				// The block of the cell: the pixels of the picture of the
				// factor 4.  The art goes with its own colour: the colour of
				// the picture is the colour of the upscale, and the entry of
				// the palette of the screen is not used for it.
				//
				// The picture of the factor 4 is the picture of the factor 1
				// with four times the pixels.  The member that has no
				// picture of the factor 4 is drawn out of the picture of the
				// factor 1: the cell takes the pixel of the factor 1, and
				// the block of the cell is that pixel, four times.
				const int bx = col * imgScale;
				const int by = row * imgScale;
				if (bx + scale > (int)image.width || by + scale > (int)image.height)
					continue;
				uint8 *dst = &tcPixels[at * tcCellBytes()];
				memset(dst, 0, tcCellBytes());
				for (int sy = 0; sy < scale; sy++) {
					for (int sx = 0; sx < scale; sx++) {
						const int ix = (imgScale == scale) ? (bx + sx) : bx;
						const int iy = (imgScale == scale) ? (by + sy) : by;
						const size_t p = ((size_t)iy * image.width + ix) * 4;
						uint8 *out = dst + ((size_t)sy * scale + sx) * 4;
						out[0] = image.pixels[p + 0];
						out[1] = image.pixels[p + 1];
						out[2] = image.pixels[p + 2];
						out[3] = 255;
					}
				}
				tcMask[at] = 2;
				tcIndex[at] = (uint8)index;
				if (tcArtPixels.size() >= (at + 1) * tcCellBytes()) {
					memcpy(&tcArtPixels[at * tcCellBytes()], dst, tcCellBytes());
					// The art of the interface of the game (the playfield,
					// the inventory of the character, the parchment of the
					// automap) is the art of the interface of the factor
					// of 4: the repaint of the interface of 1994 keeps it
					// (the ruling of the operator of the 15th of
					// December).  The art of the scene (a room, a screen
					// of the story) goes with the clear of the page.
					const bool panel = member == "PLAYFLD.CPS" || member == "PARCH.CPS" ||
					                   (member.size() == 11 && member.compare(0, 6, "INVENT") == 0 &&
					                    member.compare(7, 4, ".CPS") == 0);
					tcArt[at] = panel ? 2 : 1;
				}

			}
		}
	}

	if (getenv("LOL_TRACE_DRAW")) {
		int nonZero = 0;
		int maskNotZero = 0;
		for (size_t k = 0; k < (size_t)_screenPageSize && k < (size_t)(SCREEN_W * _screenHeight); k++)
			if (dstData[k])
				nonZero++;
		for (size_t k = 0; k < tcMask.size(); k++)
			if (tcMask[k])
				maskNotZero++;
		fprintf(stderr, "BITMAP: member %s the page %d holds %d cells of the index and %d cells of the mask\n",
		        member.c_str(), dstPage, nonZero, maskNotZero);
	}

	// The bitmap covers the whole screen: the figures of the pack that the
	// page held are gone.  At the scale of 4 the clear was before the draw
	// of the picture of the factor 4: the picture is the background of the
	// scene, and it is in the blocks of the cells.
	if (scale == 1)
		clearTrueColourRect(dstPage, 0, 0, SCREEN_W, _screenHeight);

	if (dstPage == 0 || tempPage == 0)
		_forceFullUpdate = true;

	// The palette of the bitmap: the file of the original game carried it,
	// and the data of the port carries it now.
	if (pal) {
		if (bitmapPalette && bitmapPalette->size() >= 0x300)
			loadPalette(&(*bitmapPalette)[0], *pal, 0x300);
	}

	// the census of the draws (the wave W9): the shapes of this member are
	// the ones that are copied out of this page
	notePageMember(dstPage, dstData, filename);

	return true;
}

bool Screen::loadBitmap(const char *filename, int tempPage, int dstPage, Palette *pal, bool skip) {
	// The pack of the PNGs: the bitmap is served out of the pack, and the
	// file of the original game is not read.
	if (_trueColour && loadBitmapFromPack(filename, tempPage, dstPage, pal))
		return true;

	// The pack of the PNGs: the member is served out of the pack, and the
	// file of the original game is not read.  The geometry of the member is
	// the data of the port.
	if (_trueColour && buildShapeTableFromIndex(filename, tempPage, dstPage))
		return true;

	uint32 fileSize;
	uint8 *srcData = _vm->resource()->fileData(filename, &fileSize);

	if (!srcData) {
		warning("couldn't load bitmap: '%s'", filename);
		// The member is not there: the page is cleared, so that the caller
		// does not read the data of the member that was there before (the
		// wave W42.4: the build of a tree without the game in it died of a
		// segfault).
		memset(getPagePtr(dstPage), 0, _screenPageSize);
		return false;
	}

	if (skip)
		srcData += 4;

	const char *ext = filename + strlen(filename) - 3;
	uint8 compType = srcData[2];
	uint32 imgSize = (_vm->game() == lol::kGameKyra2 && !lol::stricmp(ext, "CMP")) ? READ_LE_UINT16(srcData) : READ_LE_UINT32(srcData + 4);
	uint16 palSize = READ_LE_UINT16(srcData + 8);

	if (pal && palSize)
		loadPalette(srcData + 10, *pal, palSize);

	uint8 *srcPtr = srcData + 10 + palSize;
	uint8 *dstData = getPagePtr(dstPage);
	memset(dstData, 0, _screenPageSize);
	if (dstPage == 0 || tempPage == 0)
		_forceFullUpdate = true;

	// the census of the draws (the wave W9): the shapes of this member are
	// the ones that are copied out of this page
	notePageMember(dstPage, dstData, filename);

	switch (compType) {
	case 0:
		memcpy(dstData, srcPtr, imgSize);
		break;
	case 1:
		Screen::decodeFrame1(srcPtr, dstData, imgSize);
		break;
	case 3:
		Screen::decodeFrame3(srcPtr, dstData, imgSize, _isAmiga);
		break;
	case 4:
		Screen::decodeFrame4(srcPtr, dstData, imgSize);
		break;
	default:
		error("Unhandled bitmap compression %d", compType);
	}

	if (skip)
		srcData -= 4;

	delete[] srcData;
	return true;
}

bool Screen::loadPalette(const char *filename, Palette &pal) {
	if (_renderMode == lol::kRenderCGA)
		return true;

	// The wave W31: the palette of the game comes out of the data of the
	// port (the file port/data/graphics-index.json): the file of the
	// original game is not read at all.
	const std::vector<uint8_t> *portPalette =
		lol::GraphicsIndex::instance().palette(filename);
	if (portPalette && portPalette->size() >= 0x300) {
		debugC(3, kDebugLevelScreen, "Screen::loadPalette('%s', %p) out of the data of the port",
		       filename, (const void *)&pal);
		loadPalette(&(*portPalette)[0], pal, 0x300);
		fprintf(stderr, "PAL: loaded '%s' out of the data of the port: 256 colours\n",
		        filename);
		return true;
	}

	lol::ReadStream *stream = _vm->resource()->createReadStream(filename);

	if (!stream)
		return false;

	debugC(3, kDebugLevelScreen, "Screen::loadPalette('%s', %p)", filename, (const void *)&pal);

	const int maxCols = _hiColorNativePalettes ? 256 : pal.getNumColors();
	int numCols = 0;

	if (_isAmiga) {
		numCols = stream->size() / Palette::kAmigaBytesPerColor;
		pal.loadAmigaPalette(*stream, 0, MIN(maxCols, numCols));
	} else if (_vm->gameFlags().platform == lol::kPlatformPC98 && _use16ColorMode) {
		numCols = stream->size() / Palette::kPC98BytesPerColor;
		pal.loadPC98Palette(*stream, 0, MIN(maxCols, numCols));
	} else if (_renderMode == lol::kRenderEGA) {
		numCols = stream->size();
		// There aren't any 16 color EGA palette files. So this shouldn't ever get triggered.
		assert (numCols != 16);
		numCols /= Palette::kVGABytesPerColor;
		pal.loadVGAPalette(*stream, 0, numCols);
	} else {
		if (_internalBytesPerPixel > 1) {
			numCols = stream->size() / 2;
			pal.loadHiColorPalette(*stream, 0, numCols);
		} else if (!_hiColorNativePalettes) {
			numCols = stream->size() / Palette::kVGABytesPerColor;
			pal.loadVGAPalette(*stream, 0, MIN(maxCols, numCols));
		} else {
			error("Screen::loadPalette(): Failed to load file '%s' with invalid size %d in HiColor mode", filename, (int)stream->size());
		}
	}

	// The trace of the palette: how many colours the file carried and
	// what the screen got out of the first bytes of the file.
	{
		char first[8 * 8] = "";
		for (int i = 0; i < 8; ++i) {
			char b[8];
			snprintf(b, sizeof(b), " %02X", (unsigned)pal[i * 3 + 0]);
			strcat(first, b);
		}
		fprintf(stderr, "PAL: loaded '%s': %d bytes, %d colours, red of the first eight: %s\n",
		        filename, (int)stream->size(), numCols, first);
	}

	if (numCols > maxCols)
		warning("Palette file '%s' includes %d colors, but the target palette only support %d colors", filename, numCols, maxCols);

	delete stream;
	return true;
}

bool Screen::loadPaletteTable(const char *filename, int firstPalette) {
	lol::ReadStream *stream = _vm->resource()->createReadStream(filename);

	if (!stream)
		return false;

	debugC(3, kDebugLevelScreen, "Screen::loadPaletteTable('%s', %d)", filename, firstPalette);

	if (_isAmiga) {
		const int numColors = getPalette(firstPalette).getNumColors();
		const int palSize = getPalette(firstPalette).getNumColors() * Palette::kAmigaBytesPerColor;
		const int numPals = stream->size() / palSize;

		for (int i = 0; i < numPals; ++i)
			getPalette(i + firstPalette).loadAmigaPalette(*stream, 0, numColors);
	} else {
		const int numColors = getPalette(firstPalette).getNumColors();
		const int palSize = getPalette(firstPalette).getNumColors() * Palette::kVGABytesPerColor;
		const int numPals = stream->size() / palSize;

		for (int i = 0; i < numPals; ++i)
			getPalette(i + firstPalette).loadVGAPalette(*stream, 0, numColors);
	}

	delete stream;
	return true;
}

void Screen::loadPalette(const byte *data, Palette &pal, int bytes) {
	lol::MemoryReadStream stream(data, bytes);

	if (_isAmiga) {
		// EOB II Amiga sometimes has multiple palettes here one after
		// the other (64 bytes each). We only load the first one here.
		pal.loadAmigaPalette(stream, 0, MIN<int>(32, stream.size() / Palette::kAmigaBytesPerColor));
	} else if (_vm->gameFlags().platform == lol::kPlatformPC98 && _use16ColorMode) {
		pal.loadPC98Palette(stream, 0, stream.size() / Palette::kPC98BytesPerColor);
	} else if (_renderMode == lol::kRenderEGA) {
		// EOB II checks the number of palette bytes to distinguish between real EGA palettes
		// and normal palettes (which are used to generate a color map).
		if (stream.size() == 16)
			pal.loadEGAPalette(stream, 0, stream.size());
		else
			pal.loadVGAPalette(stream, 0, stream.size() / Palette::kVGABytesPerColor);
	} else
		pal.loadVGAPalette(stream, 0, stream.size() / Palette::kVGABytesPerColor);
}

// dirty rect handling

void Screen::addDirtyRect(int x, int y, int w, int h) {
	if (_dirtyRects.size() >= kMaxDirtyRects || _forceFullUpdate) {
		_forceFullUpdate = true;
		return;
	}

	lol::Rect r(x, y, x + w, y + h);

	// Clip rectangle
	r.clip(SCREEN_W, _screenHeight - _yTransOffs);

	// If it is empty after clipping, we are done
	if (r.isEmpty())
		return;

	// Check if the new rectangle is contained within another in the list
	lol::List<lol::Rect>::iterator it;
	for (it = _dirtyRects.begin(); it != _dirtyRects.end(); ) {
		// If we find a rectangle which fully contains the new one,
		// we can abort the search.
		if (it->contains(r))
			return;

		// Conversely, if we find rectangles which are contained in
		// the new one, we can remove them
		if (r.contains(*it))
			it = _dirtyRects.erase(it);
		else
			++it;
	}

	// If we got here, we can safely add r to the list of dirty rects.
	_dirtyRects.push_back(r);
}

// overlay functions

byte *Screen::getOverlayPtr(int page) {
	page &= ~1;

	if (page == 0)
		return _sjisOverlayPtrs[1];
	else if (page == 2)
		return _sjisOverlayPtrs[2];

	if (_vm->game() == lol::kGameKyra2) {
		if (page == 12)
			return _sjisOverlayPtrs[3];
	} else if (_vm->game() == lol::kGameLol) {
		if (page == 4)
			return _sjisOverlayPtrs[3];
		if (page == 6)
			return _sjisOverlayPtrs[4];
		if (page == 12)
			return _sjisOverlayPtrs[5];
	}

	return nullptr;
}

void Screen::clearOverlayPage(int page) {
	byte *dst = getOverlayPtr(page);
	if (!dst)
		return;
	memset(dst, _sjisInvisibleColor, SCREEN_OVL_SJIS_SIZE);
}

void Screen::clearOverlayRect(int page, int x, int y, int w, int h) {
	byte *dst = getOverlayPtr(page);

	if (!dst || w < 0 || h < 0)
		return;

	x <<= 1; y <<= 1;
	w <<= 1; h <<= 1;

	dst += y * 640 + x;

	if (w == 640 && h == 400) {
		memset(dst, _sjisInvisibleColor, SCREEN_OVL_SJIS_SIZE);
	} else {
		while (h--) {
			memset(dst, _sjisInvisibleColor, w);
			dst += 640;
		}
	}
}

void Screen::copyOverlayRegion(int x, int y, int x2, int y2, int w, int h, int srcPage, int dstPage) {
	byte *dst = getOverlayPtr(dstPage);
	const byte *src = getOverlayPtr(srcPage);

	if (!dst || !src)
		return;

	x <<= 1; x2 <<= 1;
	y <<= 1; y2 <<= 1;
	w <<= 1; h <<= 1;

	if (w == 640 && h == 400) {
		memcpy(dst, src, SCREEN_OVL_SJIS_SIZE);
	} else {
		dst += y2 * 640 + x2;
		src += y * 640 + x;

		while (h--) {
			for (x = 0; x < w; ++x)
				memmove(dst, src, w);
			dst += 640;
			src += 640;
		}
	}
}

void Screen::crossFadeRegion(int x1, int y1, int x2, int y2, int w, int h, int srcPage, int dstPage) {
	if (srcPage > 13 || dstPage > 13)
		error("Screen::crossFadeRegion(): attempting to use temp page as source or dest page.");

	hideMouse();

	uint16 *wB = (uint16 *)_pagePtrs[14];
	uint8 *hB = _pagePtrs[14] + 640 * _internalBytesPerPixel;

	for (int i = 0; i < w; i++)
		wB[i] = i;

	for (int i = 0; i < h; i++)
		hB[i] = i;

	for (int i = 0; i < w; i++)
		SWAP(wB[_vm->_rnd.getRandomNumberRng(0, w - 1)], wB[i]);

	for (int i = 0; i < h; i++)
		SWAP(hB[_vm->_rnd.getRandomNumberRng(0, h - 1)], hB[i]);

	uint8 *s = _pagePtrs[srcPage];
	uint8 *d = _pagePtrs[dstPage];

	for (int i = 0; i < h; i++) {
		int iH = i;
		uint32 end = _host->getMillis() + 3;
		for (int ii = 0; ii < w; ii++) {
			int sX = (x1 + wB[ii]);
			int sY = (y1 + hB[iH]);
			int dX = (x2 + wB[ii]);
			int dY = (y2 + hB[iH]);

			if (++iH >= h)
				iH = 0;

			if (_internalBytesPerPixel == 4)
				reinterpret_cast<uint32*>(d)[dY * 320 + dX] = reinterpret_cast<uint32*>(s)[sY * 320 + sX];
			else if (_internalBytesPerPixel == 2)
				reinterpret_cast<uint16*>(d)[dY * 320 + dX] = reinterpret_cast<uint16*>(s)[sY * 320 + sX];
			else
				d[dY * 320 + dX] = s[sY * 320 + sX];
			addDirtyRect(dX, dY, 1, 1);
		}

		// This tries to speed things up, to get similar speeds as in DOSBox etc.
		// We can't write single pixels directly into the video memory like the original did.
		// We also (unlike the original) want to aim at similar speeds for all platforms.
		if (!(i % 10))
			updateScreen();

		uint32 cur = _host->getMillis();
		if (end > cur)
			_host->delayMillis(end - cur);
	}

	updateScreen();
	showMouse();
}

#pragma mark -

DOSFont::DOSFont() {
	_data = _widthTable = _heightTable = nullptr;
	_colorMap = nullptr;
	_width = _height = _numGlyphs = 0;
	_bitmapOffsets = nullptr;
}

bool DOSFont::load(lol::ReadStream &file) {
	unload();

	_data = new uint8[file.size()];
	assert(_data);

	file.read(_data, file.size());
	if (file.err())
		return false;

	const uint16 fontSig = READ_LE_UINT16(_data + 2);

	if (fontSig != 0x0500) {
		warning("DOSFont: invalid font: %.04X)", fontSig);
		return false;
	}

	const uint16 descOffset = READ_LE_UINT16(_data + 4);

	_width = _data[descOffset + 5];
	_height = _data[descOffset + 4];
	_numGlyphs = _data[descOffset + 3] + 1;

	_bitmapOffsets = (uint16 *)(_data + READ_LE_UINT16(_data + 6));
	_widthTable = _data + READ_LE_UINT16(_data + 8);
	_heightTable = _data + READ_LE_UINT16(_data + 12);

	for (int i = 0; i < _numGlyphs; ++i)
		_bitmapOffsets[i] = READ_LE_UINT16(&_bitmapOffsets[i]);

	return true;
}

int DOSFont::getCharWidth(uint16 c) const {
	if (c >= _numGlyphs)
		return 0;
	return _widthTable[c];
}

void DOSFont::drawChar(uint16 c, byte *dst, int pitch, int) const {
	if (c >= _numGlyphs)
		return;

	if (!_bitmapOffsets[c])
		return;

	const uint8 *src = _data + _bitmapOffsets[c];
	const uint8 charWidth = _widthTable[c];

	if (!charWidth)
		return;

	pitch -= charWidth;

	uint8 charH1 = _heightTable[c * 2 + 0];
	uint8 charH2 = _heightTable[c * 2 + 1];
	uint8 charH0 = _height - (charH1 + charH2);

	while (charH1--) {
		uint8 col = _colorMap[0];
		for (int i = 0; i < charWidth; ++i) {
			if (col != 0)
				*dst = col;
			++dst;
		}
		dst += pitch;
	}

	while (charH2--) {
		uint8 b = 0;
		for (int i = 0; i < charWidth; ++i) {
			uint8 col;
			if (i & 1) {
				col = _colorMap[b >> 4];
			} else {
				b = *src++;
				col = _colorMap[b & 0xF];
			}
			if (col != 0) {
				*dst = col;
			}
			++dst;
		}
		dst += pitch;
	}

	while (charH0--) {
		uint8 col = _colorMap[0];
		for (int i = 0; i < charWidth; ++i) {
			if (col != 0)
				*dst = col;
			++dst;
		}
		dst += pitch;
	}
}

void DOSFont::unload() {
	delete[] _data;
	_data = _widthTable = _heightTable = nullptr;
	_colorMap = nullptr;
	_width = _height = _numGlyphs = 0;
	_bitmapOffsets = nullptr;
}


// The font of the port: the metrics of the font come out of the data of
// the port and the glyphs out of the atlas of the PNGs.  The draw is the
// draw of the font of 1994, pixel by pixel.

bool PackFont::loadPack(const lol::FontData &data, const std::vector<uint8_t> &atlas,
                          uint16 atlasWidth, uint16 atlasHeight) {
	_glyphs = data.glyphs;
	_atlas = atlas;
	_atlasWidth = atlasWidth;
	_width = data.cellWidth;
	_height = data.cellHeight;

	return !_glyphs.empty();
}

int PackFont::getCharWidth(uint16 c) const {
	if (c >= (int)_glyphs.size())
		return 0;
	return _glyphs[c].width;
}

void PackFont::drawChar(uint16 c, byte *dst, int pitch, int) const {
	if (c >= (int)_glyphs.size())
		return;

	const lol::FontGlyph &glyph = _glyphs[c];

	// The font of 1994 draws nothing when the glyph has no bitmap.
	if (!glyph.present)
		return;

	const uint8 charWidth = glyph.width;
	if (!charWidth)
		return;

	pitch -= charWidth;

	uint8 charH1 = glyph.top;
	uint8 charH2 = glyph.height;
	// The rows below the bitmap: the count is the height of the cell less
	// the rows of the cell above the bitmap and the rows of the bitmap.
	// The arithmetic of the font of 1994 is the arithmetic of the byte,
	// and a font whose rows do not fit in the cell wraps around.
	uint8 charH0 = (uint8)(_height - (charH1 + charH2));

	while (charH1--) {
		uint8 col = _colorMap[0];
		for (int i = 0; i < charWidth; ++i) {
			if (col != 0)
				*dst = col;
			++dst;
		}
		dst += pitch;
	}

	int row = 0;
	while (charH2--) {
		for (int i = 0; i < charWidth; ++i) {
			const size_t at = (size_t)(glyph.y + row) * _atlasWidth + glyph.x + i;
			const uint8 index = at < _atlas.size() ? _atlas[at] : 0;
			const uint8 col = _colorMap[index];
			if (col != 0) {
				*dst = col;
			}
			++dst;
		}
		dst += pitch;
		++row;
	}

	while (charH0--) {
		uint8 col = _colorMap[0];
		for (int i = 0; i < charWidth; ++i) {
			if (col != 0)
				*dst = col;
			++dst;
		}
		dst += pitch;
	}
}


AMIGAFont::AMIGAFont() {
	_width = _height = 0;
	memset(_chars, 0, sizeof(_chars));
}

bool AMIGAFont::load(lol::ReadStream &file) {
	const uint16 dataSize = file.readUint16BE();
	if (dataSize + 2 != file.size())
		return false;

	_width = file.readByte();
	_height = file.readByte();

	// Read the character definition offset table
	uint16 offsets[ARRAYSIZE(_chars)];
	for (int i = 0; i < ARRAYSIZE(_chars); ++i)
		offsets[i] = file.readUint16BE() + 4;

	if (file.err())
		return false;

	for (int i = 0; i < ARRAYSIZE(_chars); ++i) {
		file.seek(offsets[i], SEEK_SET);

		_chars[i].yOffset = file.readByte();
		_chars[i].xOffset = file.readByte();
		_chars[i].width = file.readByte();
		file.readByte(); // unused

		// If the y offset is 255, then the character
		// does not have any bitmap representation
		if (_chars[i].yOffset != 255) {
			Character::Graphics &g = _chars[i].graphics;

			g.width = file.readUint16BE();
			g.height = file.readUint16BE();

			int depth = file.readByte();
			int specialWidth = file.readByte();
			int flags = file.readByte();
			int bytesPerPlane = file.readByte();

			assert(depth != 0 && specialWidth == 0 && flags == 0 && bytesPerPlane != 0);

			// Allocate a temporary buffer to store the plane data
			const int planesSize = bytesPerPlane * g.height * depth;
			uint8 *tempData = new uint8[MAX(g.width * g.height, planesSize)];
			assert(tempData);

			file.read(tempData, planesSize);

			// Convert the plane based graphics to our graphic format
			Screen::convertAmigaGfx(tempData, g.width, g.height, depth, false, bytesPerPlane);

			// Create a buffer perfectly fitting the character
			g.bitmap = new uint8[g.width * g.height];
			assert(g.bitmap);

			memcpy(g.bitmap, tempData, g.width * g.height);
			delete[] tempData;
		}

		if (file.err())
			return false;
	}

	return !file.err();
}

int AMIGAFont::getCharWidth(uint16 c) const {
	if (c >= 255)
		return 0;
	return _chars[c].width;
}

void AMIGAFont::drawChar(uint16 c, byte *dst, int pitch, int) const {
	if (c >= 255)
		return;

	if (_chars[c].yOffset == 255)
		return;

	dst += _chars[c].yOffset * pitch;
	dst += _chars[c].xOffset;

	pitch -= _chars[c].graphics.width;

	const uint8 *src = _chars[c].graphics.bitmap;
	assert(src);

	for (int y = 0; y < _chars[c].graphics.height; ++y) {
		for (int x = 0; x < _chars[c].graphics.width; ++x) {
			if (*src)
				*dst = *src;
			++src;
			++dst;
		}

		dst += pitch;
	}
}

void AMIGAFont::unload() {
	_width = _height = 0;
	for (int i = 0; i < ARRAYSIZE(_chars); ++i)
		delete[] _chars[i].graphics.bitmap;
	memset(_chars, 0, sizeof(_chars));
}

ChineseFont::ChineseFont(int pitch, int renderWidth, int renderHeight, int spacingWidth, int spacingHeight, int extraSpacingWidth, int extraSpacingHeight) : Font(),
	_renderWidth(renderWidth), _renderHeight(renderHeight), _spacingWidth(spacingWidth), _spacingHeight(spacingHeight), _pitch(pitch), _border(false), _colorMap(nullptr),
	_borderExtraSpacingWidth(extraSpacingWidth), _borderExtraSpacingHeight(extraSpacingHeight), _glyphData(0), _glyphDataSize(0), _pixelColorShading(true) {
}

ChineseFont::~ChineseFont() {
	delete[] _glyphData;
}

bool ChineseFont::load(lol::ReadStream &data) {
	if (_glyphData)
		return false;

	if (!data.size())
		return false;

	_glyphDataSize = data.size();
	uint8 *dst = new uint8[_glyphDataSize];
	if (!dst)
		return false;

	data.read(dst, _glyphDataSize);
	_glyphData = dst;

	return true;
}

void ChineseFont::setColorMap(const uint8 *src) {
	_colorMap = src;
	processColorMap();
}

void ChineseFont::drawChar(uint16 c, byte *dst, int pitch, int) const {
	static const int8 drawSeqNormal[4] = { 0, 0, 0, -1 };
	static const int8 drawSeqOutline[19] = { 1, 0, 1, 0, 1, 1, 2, 1, 1, 1, 1, 1, 1, 2, 1, 1, 1, 0, -1 };

	if (!hasGlyphForCharacter(c))
		return;

	uint32 offs = getFontOffset(c);
	assert(offs < _glyphDataSize);
	const uint8 *glyphData = _glyphData + offs;

	for (const int8 *i = _border ? drawSeqOutline : drawSeqNormal; *i != -1; i += 3) {
		const uint8 *data = glyphData;
		uint8 *dst3 = dst;
		dst = &dst3[i[0] + i[1] * _pitch];
		for (int h = 0; h < _renderHeight; ++h) {
			uint8 in = 0;
			int bt = -1;
			uint8 *dst2 = dst;
			for (int x = 0; x < _renderWidth; ++x) {
				if (bt == -1) {
					in = *data++;
					bt = 7;
				}
				if (in & (1 << (bt--))) {
					if (_pixelColorShading)
						*(uint16*)dst = _textColor[i[2]];
					else
						*dst = _textColor[i[2]] & 0xff;
				}
				dst++;
			}
			dst = dst2 + _pitch;
		}
		dst = dst3;
	}
}

Palette::Palette(const int numColors) : _palData(nullptr), _numColors(numColors) {
	_palData = new uint8[numColors * 3]();
	assert(_palData);
}

Palette::~Palette() {
	delete[] _palData;
	_palData = nullptr;
}

void Palette::loadVGAPalette(lol::ReadStream &stream, int startIndex, int colors) {
	assert(startIndex + colors <= _numColors);

	uint8 *pos = _palData + startIndex * 3;
	for (int i = 0 ; i < colors * 3; i++)
		*pos++ = stream.readByte() & 0x3F;
}

void Palette::loadHiColorPalette(lol::ReadStream &stream, int startIndex, int colors) {
	uint16 *pos = (uint16*)(_palData + startIndex * 2);
	for (int i = 0; i < colors; i++)
		*pos++ = stream.readUint16LE();
}

void Palette::loadEGAPalette(lol::ReadStream &stream, int startIndex, int colors) {
	assert(startIndex + colors <= 16);

	uint8 *dst = _palData + startIndex * 3;
	for (int i = 0; i < colors; i++) {
		uint8 index = stream.readByte();
		assert(index < _egaNumColors);
		memcpy(dst, &_egaColors[index * 3], 3);
		dst += 3;
	}
}

void Palette::setCGAPalette(int palIndex, CGAIntensity intensity) {
	assert(_numColors >= _cgaNumColors);
	assert(!(palIndex & ~1));
	memcpy(_palData, _cgaColors[palIndex * 2 + intensity], _cgaNumColors * 3);
}

void Palette::loadAmigaPalette(lol::ReadStream &stream, int startIndex, int colors) {
	assert(startIndex + colors <= _numColors);

	for (int i = 0; i < colors; ++i) {
		uint16 col = stream.readUint16BE();
		_palData[(i + startIndex) * 3 + 2] = ((col & 0xF) * 0x3F) / 0xF; col >>= 4;
		_palData[(i + startIndex) * 3 + 1] = ((col & 0xF) * 0x3F) / 0xF; col >>= 4;
		_palData[(i + startIndex) * 3 + 0] = ((col & 0xF) * 0x3F) / 0xF; col >>= 4;
	}
}

void Palette::loadPC98Palette(lol::ReadStream &stream, int startIndex, int colors) {
	assert(startIndex + colors <= _numColors);

	for (int i = 0; i < colors; ++i) {
		const byte g = stream.readByte(), r = stream.readByte(), b = stream.readByte();

		_palData[(i + startIndex) * 3 + 0] = ((r & 0xF) * 0x3F) / 0xF;
		_palData[(i + startIndex) * 3 + 1] = ((g & 0xF) * 0x3F) / 0xF;
		_palData[(i + startIndex) * 3 + 2] = ((b & 0xF) * 0x3F) / 0xF;
	}
}

void Palette::clear() {
	memset(_palData, 0, _numColors * 3);
}

void Palette::fill(int firstCol, int numCols, uint8 value) {
	assert(firstCol >= 0 && firstCol + numCols <= _numColors);

	memset(_palData + firstCol * 3, CLIP<int>(value, 0, 63), numCols * 3);
}

void Palette::copy(const Palette &source, int firstCol, int numCols, int dstStart) {
	if (numCols == -1)
		numCols = MIN(source.getNumColors(), _numColors) - firstCol;
	if (dstStart == -1)
		dstStart = firstCol;

	assert(numCols >= 0 && numCols <= _numColors);
	assert(firstCol >= 0 && firstCol <= source.getNumColors());
	assert(dstStart >= 0 && dstStart + numCols <= _numColors);

	memmove(_palData + dstStart * 3, source._palData + firstCol * 3, numCols * 3);
}

void Palette::copy(const uint8 *source, int firstCol, int numCols, int dstStart) {
	if (dstStart == -1)
		dstStart = firstCol;

	assert(numCols >= 0 && numCols <= _numColors);
	assert(firstCol >= 0);
	assert(dstStart >= 0 && dstStart + numCols <= _numColors);

	memmove(_palData + dstStart * 3, source + firstCol * 3, numCols * 3);
}

uint8 *Palette::fetchRealPalette() const {
	uint8 *buffer = new uint8[_numColors * 3];
	assert(buffer);

	uint8 *dst = buffer;
	const uint8 *palData = _palData;

	for (int i = 0; i < _numColors; ++i) {
		dst[0] = (palData[0] << 2) | (palData[0] & 3);
		dst[1] = (palData[1] << 2) | (palData[1] & 3);
		dst[2] = (palData[2] << 2) | (palData[2] & 3);

		dst += 3;
		palData += 3;
	}

	return buffer;
}

const uint8 Palette::_egaColors[] = {
	0x00, 0x00, 0x00, 0x00, 0x00, 0xAA, 0x00, 0xAA, 0x00, 0x00, 0xAA, 0xAA,
	0xAA, 0x00, 0x00, 0xAA,	0x00, 0xAA, 0xAA, 0x55, 0x00, 0xAA, 0xAA, 0xAA,
	0x55, 0x55, 0x55, 0x55, 0x55, 0xFF, 0x55, 0xFF,	0x55, 0x55, 0xFF, 0xFF,
	0xFF, 0x55, 0x55, 0xFF, 0x55, 0xFF, 0xFF, 0xFF, 0x55, 0xFF, 0xFF, 0xFF
};

const int Palette::_egaNumColors = ARRAYSIZE(_egaColors) / 3;

const uint8 Palette::_cgaColors[4][12] = {
	{ 0x00, 0x00, 0x00, 0x00, 0x2A, 0x00, 0x2A, 0x00, 0x00, 0x2A, 0x15, 0x00 },
	{ 0x00, 0x00, 0x00, 0x15, 0x3F, 0x15, 0x3F, 0x15, 0x15, 0x3F, 0x3F, 0x15 },
	{ 0x00, 0x00, 0x00, 0x00, 0x2A, 0x2A, 0x2A, 0x00, 0x2A, 0x2A, 0x2A, 0x2A },
	{ 0x00, 0x00, 0x00, 0x15, 0x3F, 0x3F, 0x3F, 0x15, 0x3F, 0x3F, 0x3F, 0x3F }
};

const int Palette::_cgaNumColors = ARRAYSIZE(_cgaColors[0]) / 3;

} // End of namespace Kyra
