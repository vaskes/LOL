/*
 * graphics/wsamovie.cpp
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
 * Original: ScummVM, engines/kyra/graphics/wsamovie.cpp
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

#include "game/graphics/wsamovie.h"
#include "game/resource/resource.h"

#include "data/lol_graphics_index.h"

#include "platform/lol_endian.h"

namespace Kyra {

WSAMovie_v1::WSAMovie_v1(KyraEngine_v1 *vm) : Movie(vm), _frameData(nullptr), _frameOffsTable(nullptr),
	_offscreenBuffer(nullptr), _deltaBuffer(nullptr), _currentFrame(0), _numFrames(0), _width(0), _height(0), _flags(0), _deltaBufferSize(0), _packOnly(false) {
}

WSAMovie_v1::~WSAMovie_v1() {
	close();
}

int WSAMovie_v1::open(const char *filename, int offscreenDecode, Palette *palBuf) {
	close();

	// the census of the draws (the wave W9): the name of the member, in the
	// spelling of the pack (the name of the file in upper case)
	_filename = filename ? filename : "";
	_filename.toUppercase();

	uint32 flags = 0;
	uint32 fileSize;
	uint8 *p = _vm->resource()->fileData(filename, &fileSize);
	if (!p)
		return 0;

	const uint8 *wsaData = p;
	_numFrames = READ_LE_UINT16(wsaData); wsaData += 2;
	_width = READ_LE_UINT16(wsaData); wsaData += 2;
	_height = READ_LE_UINT16(wsaData); wsaData += 2;
	_deltaBufferSize = READ_LE_UINT16(wsaData); wsaData += 2;
	_offscreenBuffer = nullptr;
	_flags = 0;
	if (_vm->gameFlags().useAltShapeHeader) {
		flags = READ_LE_UINT16(wsaData);
		wsaData += 2;
	}

	uint32 offsPal = 0;
	if (flags & 1) {
		offsPal = 0x300;
		_flags |= WF_HAS_PALETTE;
		if (palBuf)
			_screen->loadPalette(wsaData + 8 + ((_numFrames << 2) & 0xFFFF), *palBuf, 0x300);
	}

	if (offscreenDecode) {
		_flags |= WF_OFFSCREEN_DECODE;
		const int offscreenBufferSize = _width * _height;
		_offscreenBuffer = new uint8[offscreenBufferSize]();
	}

	if (_numFrames & 0x8000) {
		// This is used in the Amiga version.
		if (_vm->gameFlags().platform != lol::kPlatformAmiga)
			warning("Unhandled wsa flags 0x8000");
		_flags |= WF_FLIPPED;
		_numFrames &= 0x7FFF;
	}
	_currentFrame = _numFrames;

	_deltaBuffer = new uint8[_deltaBufferSize]();

	// read frame offsets
	_frameOffsTable = new uint32[_numFrames + 2];
	_frameOffsTable[0] = 0;
	uint32 frameDataOffs = READ_LE_UINT32(wsaData); wsaData += 4;
	bool firstFrame = true;

	if (frameDataOffs == 0) {
		firstFrame = false;
		frameDataOffs = READ_LE_UINT32(wsaData);
		_flags |= WF_NO_FIRST_FRAME;
	}

	for (int i = 1; i < _numFrames + 2; ++i) {
		_frameOffsTable[i] = READ_LE_UINT32(wsaData);
		if (_frameOffsTable[i])
			_frameOffsTable[i] -= frameDataOffs;
		wsaData += 4;
	}

	if (!_frameOffsTable[_numFrames + 1])
		_flags |= WF_NO_LAST_FRAME;

	// skip palette
	wsaData += offsPal;

	// read frame data
	const int frameDataSize = p + fileSize - wsaData;
	_frameData = new uint8[frameDataSize];
	memcpy(_frameData, wsaData, frameDataSize);

	// decode first frame
	if (firstFrame)
		Screen::decodeFrame4(_frameData, _deltaBuffer, _deltaBufferSize);

	delete[] p;
	_opened = true;

	return _numFrames;
}

void WSAMovie_v1::close() {
	if (_opened) {
		delete[] _deltaBuffer;
		delete[] _offscreenBuffer;
		delete[] _frameOffsTable;
		delete[] _frameData;
		_opened = false;
	}
	_packOnly = false;
}

void WSAMovie_v1::displayFrame(int frameNum, int pageNum, int x, int y, uint16 flags, const uint8 *table1, const uint8 *table2) {
	if (frameNum >= _numFrames || frameNum < 0 || !_opened)
		return;

	// the census of the draws (the wave W9): the animation of the moment
	//
	// The composite of the scene: the pack holds the picture of the
	// background of the scene with the animation of it over it, and the
	// runtime draws the part of it that the animation covers.
	// The composite of the scene: the movie that is drawn over the
	// background of the full screen is the composite of the scene (the flag
	// WF_COMPOSITE), and the pack holds the whole frame of the screen for
	// it.  The movie that the script of the game played over the background
	// of the scene is the composite of the scene too, and the pack holds the
	// picture of the scene with the frames of the movie over it.
	//
	// The place of the composite: the place of the animation in the picture
	// of the composite.  The scene is not bound yet when the first frame of
	// the movie is drawn (the binding of the scene happens when the movie
	// is created, and the first frame is drawn before it), and the place of
	// the animation in the composite is its own place on the screen (the
	// runtime, WSAMovie_v2::displayFrame: the place of the animation is the
	// place of the instruction plus the offset of the header of the member).
	const int srcX = _sceneComposite.empty() ? x : _sceneSrcX;
	const int srcY = _sceneComposite.empty() ? y : _sceneSrcY;
	_screen->setWsaDraw(_filename.c_str(), frameNum, _packOnly,
	                      (_flags & WF_OFFSCREEN_DECODE) != 0,
	                      _sceneComposite.empty() ? nullptr : _sceneComposite.c_str(),
	                      srcX, srcY, (_flags & WF_COMPOSITE) != 0);

	_x = x;
	_y = y;
	_drawPage = pageNum;

	// The pack of the PNGs: a movie that the engine draws into the page of
	// the indices is a movie whose deltas are laid over the picture that
	// is already on the page (the way of 1994).  The pack holds the delta
	// of every frame of such a movie, and the runtime lays it over the
	// page.
	if (_packOnly && !(_flags & WF_OFFSCREEN_DECODE)) {
		// The movie of the scene that the pack holds as the composite of
		// the scene: the binding of the scene (LoLEngine::bindSceneComposite)
		// names the member of the pack whose picture is the background of
		// the scene with the frame of the movie over it, and not the delta
		// of the frame.  The movie that the TIM draws into the page of the
		// indices (the flag of the camp of the intro, SITEFLAG.WSA, the
		// flags 0x10 of the opcode 0x02) is such a movie: the deltas of
		// its frames XORed over the packed page gave the wrong colours of
		// the flag (the report of the operator of the 16th of December),
		// and the picture of the composite is written into the page the
		// way the full screen movie of the cinematics is.
		if ((_flags & WF_COMPOSITE) || !_sceneComposite.empty())
			displayPackComposite(frameNum);
		else
			displayPackDeltas(frameNum);
		return;
	}

	// The pack of the PNGs: the frame of the animation is on the screen out
	// of the pack.  There is no frame of 1994 to decode into the page of
	// the indices, and the page is not written.
	if (_packOnly) {
		const int plotFunc = (flags & 0xFF00) >> 12;
		const int unk1 = flags & 0xFF;
		const int pageBackUp = _screen->setCurPage(_drawPage);
		_screen->copyWsaRect(_x, _y, _width, _height, 0, plotFunc, nullptr, unk1, table1, table2);
		_screen->_curPage = pageBackUp;
		return;
	}

	uint8 *dst = nullptr;
	if (_flags & WF_OFFSCREEN_DECODE)
		dst = _offscreenBuffer;
	else
		dst = _screen->getPageRect(_drawPage, _x, _y, _width, _height);

	if (_currentFrame == _numFrames) {
		if (!(_flags & WF_NO_FIRST_FRAME)) {
			if (_flags & WF_OFFSCREEN_DECODE)
				Screen::decodeFrameDelta(dst, _deltaBuffer);
			else
				Screen::decodeFrameDeltaPage(dst, _deltaBuffer, _width, (_flags & WF_XOR) == 0);
		}
		_currentFrame = 0;
	}

	// try to reduce the number of needed frame operations
	int diffCount = ABS(_currentFrame - frameNum);
	int frameStep = 1;
	int frameCount;
	if (_currentFrame < frameNum) {
		frameCount = _numFrames - frameNum + _currentFrame;
		if (diffCount > frameCount && !(_flags & WF_NO_LAST_FRAME))
			frameStep = -1;
		else
			frameCount = diffCount;
	} else {
		frameCount = _numFrames - _currentFrame + frameNum;
		if (frameCount >= diffCount || (_flags & WF_NO_LAST_FRAME)) {
			frameStep = -1;
			frameCount = diffCount;
		}
	}

	// process
	if (frameStep > 0) {
		uint16 cf = _currentFrame;
		while (frameCount--) {
			cf += frameStep;
			processFrame(cf, dst);
			if (cf == _numFrames)
				cf = 0;
		}
	} else {
		uint16 cf = _currentFrame;
		while (frameCount--) {
			if (cf == 0)
				cf = _numFrames;
			processFrame(cf, dst);
			cf += frameStep;
		}
	}

	// display
	_currentFrame = frameNum;
	if (_flags & WF_OFFSCREEN_DECODE) {
		int pageBackUp = _screen->setCurPage(_drawPage);

		int plotFunc = (flags & 0xFF00) >> 12;
		int unk1 = flags & 0xFF;

		// the draw is traced in copyWsaRect
		_screen->copyWsaRect(_x, _y, _width, _height, 0, plotFunc, _offscreenBuffer, unk1, table1, table2);

		_screen->_curPage = pageBackUp;
	} else {
		// The frame went straight into the page: the picture of the page is the
		// picture of the frame now.  The composition of the screen in true colour
		// must take the page and not the figure of the pack that was under the
		// rectangle of the frame.
		_screen->clearTrueColourRect(_drawPage, _x, _y, _width, _height);
		_screen->censusPackRefusal("the movie is drawn into the page");
		// the draw is traced here
		_screen->traceWsaDraw();
	}
}

// The pack of the PNGs: the deltas of the frames of a movie that is drawn
// into the page of the indices are laid over the page, the way of 1994.
//
// The base picture of the member is written over the page when the movie is
// drawn for the first time (the runtime of 1994), and the deltas of the
// frames after it are XORed over the page.  The pack holds the base picture
// as the frame 0 of the member: the member that carries no base picture has
// an empty frame 0, and the write of it changes nothing.
void WSAMovie_v1::displayPackDeltas(int frameNum) {
	const int pageBackUp = _screen->setCurPage(_drawPage);

	if (_currentFrame == _numFrames) {
		// the base picture of the member
		_screen->applyPackDelta(_drawPage, _filename.c_str(), 0, _x, _y,
				_width, _height, !(_flags & WF_XOR));
		_currentFrame = 0;
	}

	// the frames between the frame of the moment and the frame that is
	// asked for: the runtime of 1994 processes them one by one
	int diffCount = ABS(_currentFrame - frameNum);
	int frameStep = 1;
	int frameCount;

	if (_currentFrame < frameNum) {
		frameCount = _numFrames - frameNum + _currentFrame;
		if (diffCount > frameCount && !(_flags & WF_NO_LAST_FRAME))
			frameStep = -1;
		else
			frameCount = diffCount;
	} else {
		frameCount = _numFrames - _currentFrame + frameNum;
		if (frameCount >= diffCount || (_flags & WF_NO_LAST_FRAME)) {
			frameStep = -1;
			frameCount = diffCount;
		}
	}

	if (frameStep > 0) {
		uint16 cf = _currentFrame;
		while (frameCount--) {
			cf += frameStep;
			_screen->applyPackDelta(_drawPage, _filename.c_str(), cf, _x, _y,
					_width, _height, false);
			if (cf == _numFrames)
				cf = 0;
		}
	} else {
		uint16 cf = _currentFrame;
		while (frameCount--) {
			if (cf == 0)
				cf = _numFrames;
			_screen->applyPackDelta(_drawPage, _filename.c_str(), cf, _x, _y,
					_width, _height, false);
			cf += frameStep;
		}
	}

	_currentFrame = frameNum;

	// The frame went straight into the page: the picture of the page is the
	// picture of the frame now.  The composition of the screen in true
	// colour must take the page and not the figure of the pack.
	_screen->clearTrueColourRect(_drawPage, _x, _y, _width, _height);
	// the draw is traced here
	_screen->traceWsaDraw();

	_screen->_curPage = pageBackUp;
}

// The pack of the PNGs: the whole frame of the screen.
//
// A movie that is drawn over the background of the full screen (the CPS
// of the same name) is a full screen animation: the pack holds the
// whole frame of the screen for every frame of the movie, the
// background with the frame of the movie over it.  The runtime writes
// the part of the frame that the rectangle of the movie covers into the
// page, the way of 1994: the background is on the page already (the
// runtime draws the CPS), and the frame of the movie is over it.
//
// The frame of the pack is the whole picture of the screen, and the
// rectangle of the movie is a part of it: the picture of the page under
// the movie is the picture of the background, and the frame of the movie
// is over it.
void WSAMovie_v1::displayPackComposite(int frameNum) {
	const int pageBackUp = _screen->setCurPage(_drawPage);

	if (_currentFrame == _numFrames) {
		// The first draw of the movie is the draw of the base picture of
		// the member into the page of the visible screen: the picture of
		// the page is not written (the base picture of the corpus is empty,
		// and the whole frame of the screen is the picture of the page of
		// the draw), and the rectangle is dirty all the same.
		_screen->applyPackComposite(_drawPage, _filename.c_str(), 0, _x, _y,
				_width, _height, false);
		_currentFrame = 0;
	}

	// The pack holds the whole frame of the screen for every frame of the
	// movie: the frame that is asked for is written into the page as it is.
	//
	// The runtime of 1994 walks over the deltas of the frames between the
	// frame of the moment and the frame that is asked for, and the deltas
	// of the walk leave the picture of the frame that is asked for in the
	// page.  The pack holds no delta, it holds the frame of the screen
	// itself, so the frame that is asked for is written into the page and
	// the walk is not needed.  The walk of the frames would leave the
	// picture of the frame after the one that is asked for in the page:
	// the walk of 1994 goes backward from the frame of the moment to the
	// frame that is asked for, and the last delta of the walk is the delta
	// of the frame that comes after the one that is asked for.
	//
	// The rectangle of the frame is dirty (the estimate of the time of the
	// update of the screen counts it, and the clock of the game must count
	// the same moments in the two paths).
	_screen->applyPackComposite(_drawPage, _filename.c_str(), frameNum, _x, _y,
			_width, _height, true);

	_currentFrame = frameNum;

	// The frame of the composite went into the page of the indices and into
	// the layer of the art of the true colour path (the picture of the
	// factor of 4 of the composite).  The clear of the art of the rectangle
	// of the movie is NOT done here: the picture of the pack IS the art of
	// the factor of 4 of the frame, and the clear took it off the screen
	// (the report of the operator of the 15th of December: the rectangle of
	// the movie of the intro was a grey block of the layer of the indices
	// and the title of the game was a text of the quarter of the size).
	// the draw is traced here
	_screen->traceWsaDraw();

	_screen->_curPage = pageBackUp;
}

void WSAMovie_v1::processFrame(int frameNum, uint8 *dst) {
	if (!_opened)
		return;
	assert(frameNum <= _numFrames);
	const uint8 *src = _frameData + _frameOffsTable[frameNum];
	Screen::decodeFrame4(src, _deltaBuffer, _deltaBufferSize);
	if (_flags & WF_OFFSCREEN_DECODE)
		Screen::decodeFrameDelta(dst, _deltaBuffer);
	else
		Screen::decodeFrameDeltaPage(dst, _deltaBuffer, _width, false);
}

#pragma mark -

WSAMovieAmiga::WSAMovieAmiga(KyraEngine_v1 *vm) : WSAMovie_v1(vm), _buffer(nullptr) {}

int WSAMovieAmiga::open(const char *filename, int offscreenDecode, Palette *palBuf) {
	int res = WSAMovie_v1::open(filename, offscreenDecode, palBuf);

	if (!res)
		return 0;

	_buffer = new uint8[_width * _height];
	assert(_buffer);
	return res;
}

void WSAMovieAmiga::close() {
	if (_opened) {
		delete[] _buffer;
		_buffer = nullptr;
	}
	WSAMovie_v1::close();
}

void WSAMovieAmiga::displayFrame(int frameNum, int pageNum, int x, int y, uint16 flags, const uint8 *table1, const uint8 *table2) {
	if (frameNum >= _numFrames || frameNum < 0 || !_opened)
		return;

	// the census of the draws (the wave W9): the animation of the moment
	_screen->setWsaDraw(_filename.c_str(), frameNum);

	_x = x;
	_y = y;
	_drawPage = pageNum;

	uint8 *dst;
	dst = _buffer;
	memset(_buffer, 0, _width * _height);

	if (_currentFrame == _numFrames) {
		if (!(_flags & WF_NO_FIRST_FRAME)) {
			Screen::decodeFrameDelta(dst, _deltaBuffer, true);
			Screen::convertAmigaGfx(dst, _width, _height, 5, (_flags & WF_FLIPPED) != 0);

			if (_flags & WF_OFFSCREEN_DECODE) {
				dst = _offscreenBuffer;
				const uint8 *src = _buffer;
				int size = _width * _height;

				for (int i = 0; i < size; ++i)
					*dst++ ^= *src++;

				dst = _buffer;
			} else {
				_screen->copyBlockToPage(_drawPage, _x, _y, _width, _height, _buffer);
			}
		}
		_currentFrame = 0;
	}

	// try to reduce the number of needed frame operations
	int diffCount = ABS(_currentFrame - frameNum);
	int frameStep = 1;
	int frameCount;
	if (_currentFrame < frameNum) {
		frameCount = _numFrames - frameNum + _currentFrame;
		if (diffCount > frameCount && !(_flags & WF_NO_LAST_FRAME))
			frameStep = -1;
		else
			frameCount = diffCount;
	} else {
		frameCount = _numFrames - _currentFrame + frameNum;
		if (frameCount >= diffCount || (_flags & WF_NO_LAST_FRAME)) {
			frameStep = -1;
			frameCount = diffCount;
		}
	}

	// process
	if (frameStep > 0) {
		uint16 cf = _currentFrame;
		while (frameCount--) {
			cf += frameStep;
			processFrame(cf, dst);
			if (cf == _numFrames)
				cf = 0;
		}
	} else {
		uint16 cf = _currentFrame;
		while (frameCount--) {
			if (cf == 0)
				cf = _numFrames;
			processFrame(cf, dst);
			cf += frameStep;
		}
	}

	// display
	_currentFrame = frameNum;
	if (_flags & WF_OFFSCREEN_DECODE) {
		int pageBackUp = _screen->setCurPage(_drawPage);

		int plotFunc = (flags & 0xFF00) >> 12;
		int unk1 = flags & 0xFF;

		_screen->copyWsaRect(_x, _y, _width, _height, 0, plotFunc, _offscreenBuffer, unk1, table1, table2);

		_screen->_curPage = pageBackUp;
	}
}

void WSAMovieAmiga::processFrame(int frameNum, uint8 *dst) {
	if (!_opened)
		return;
	assert(frameNum <= _numFrames);

	memset(dst, 0, _width * _height);

	const uint8 *src = _frameData + _frameOffsTable[frameNum];
	Screen::decodeFrame4(src, _deltaBuffer, _deltaBufferSize);
	Screen::decodeFrameDelta(dst, _deltaBuffer, true);
	Screen::convertAmigaGfx(dst, _width, _height, 5, (_flags & WF_FLIPPED) != 0);

	src = dst;
	dst = nullptr;
	int dstPitch = 0;
	if (_flags & WF_OFFSCREEN_DECODE) {
		dst = _offscreenBuffer;
		dstPitch = _width;
	} else {
		dst = _screen->getPageRect(_drawPage, _x, _y, _width, _height);
		dstPitch = Screen::SCREEN_W;
	}

	for (int y = 0; y < _height; ++y) {
		for (int x = 0; x < _width; ++x)
			*dst++ ^= *src++;
		dst += dstPitch - _width;
	}
}

#pragma mark -

WSAMovie_v2::WSAMovie_v2(KyraEngine_v1 *vm) : WSAMovie_v1(vm), _xAdd(0), _yAdd(0) {}

int WSAMovie_v2::open(const char *filename, int unk1, Palette *palBuf) {
	close();

	// the census of the draws (the wave W9): the name of the member, in the
	// spelling of the pack (the name of the file in upper case).  Without
	// it the animation of the moment is not known and the draw of it is not
	// written down.
	_filename = filename ? filename : "";
	_filename.toUppercase();

	// The pack of the PNGs: the frames of the animation are in the pack, and
	// the file of the original game is not read.  The table of the frames is
	// in the data of the port.
	//
	// The picture of the pack is the picture of the frame over nothing.  The
	// picture of the engine is the picture of the buffer of the offscreen,
	// and the buffer of the offscreen is empty when the movie is opened.  But
	// when the game draws the movie into the page, the deltas of the frames
	// are laid over the picture that is already on the page: the page of
	// 1994 is the picture of the pack XORed with the picture that was under
	// the frame.  The pack serves that movie as well when the page under the
	// frame is empty (the page of a cinematics of the prologue is black),
	// and the member that the draw of 1994 XORs over the page is not served
	// out of the pack at all: the first frame of such a member is the XOR
	// of the picture of the pack with the picture that was under it.
	if (_screen->trueColour()) {
		// The copy of the member that the engine reads is the copy of the
		// container that is open.
		const std::string container = _screen->packContainer(_filename.c_str());
		const lol::AnimationEntry *animation =
			lol::GraphicsIndex::instance().animation(_filename.c_str(), container);
		if (animation && animation->frames == 0) {
			// The member is not in the original delivery: the scripts of
			// the game ask for it and the file of 1994 is not there.  1994
			// draws nothing for it, and the port draws nothing for it.
			_numFrames = 0;
			_packOnly = true;
			return 0;
		}
		// A movie that the engine draws into the page of the indices
		// is a movie whose deltas are laid over the picture that is
		// already on the page: the pack holds the delta of every frame
		// of such a movie, and the runtime lays it over the page the
		// way of 1994.  The flag 2 of the member is the flag of the
		// XOR: the deltas of such a movie are XORed over the page too,
		// so the pack serves it the same way.
		const bool pageMovie = (unk1 & 2) != 0;
		if (animation && (!(animation->flags & 2) || pageMovie)) {
			_numFrames = animation->frames;
			_xAdd = animation->xAdd;
			_yAdd = animation->yAdd;
			_width = animation->width;
			_height = animation->height;
			_deltaBufferSize = animation->deltaBufferSize;
			_flags = 0;
			if (animation->flags & 1)
				_flags |= WF_HAS_PALETTE;
			if (animation->flags & 2)
				_flags |= WF_XOR;
			// the member that carries no last frame: the runtime does not
			// loop the animation over it, and it walks the frames of the
			// movie in another way (the port, WSAMovie_v2::open).
			if (animation->flags & 4)
				_flags |= WF_NO_LAST_FRAME;
			// The mode of the draw of 1994: the frame is decoded into the
			// buffer of the offscreen and copied into the page, or the delta of
			// the frame is written into the page itself (the rule of the
			// draw of 1994, WSAMovie_v2::open).  The pack has no buffer of the
			// offscreen, but the mode tells it what the draw of 1994 does with
			// the pixels that the frame does not hold: the copy of the offscreen
			// writes every pixel of the frame, the write into the page leaves
			// the rest of the page alone.
			if (!(unk1 & 2))
				_flags |= WF_OFFSCREEN_DECODE;
			// The page member that carries the first frame of its own:
			// the pack holds the whole frames of the member (the picture
			// of every frame over nothing), not the deltas over the page,
			// and the runtime draws the frame of the pack as a picture
			// (the flag 0x08 of the index of the graphics; the report of
			// the operator of the 17th of December: PUMP1.WSA in the pump
			// room of the level 12).  The path of the picture draws the
			// frame of the pack over the page of the scene.
			if ((animation->flags & 0x08) != 0)
				_flags |= WF_OFFSCREEN_DECODE;
			_currentFrame = _numFrames;
			_packOnly = true;

			// The palette of the member: the file of the original game
			// carried it, and the data of the port carries it now.
			if (palBuf && (_flags & WF_HAS_PALETTE)) {
				// The palette of the copy of the member that the engine
				// reads is the palette of that copy.
				const std::vector<uint8_t> *palette =
					lol::GraphicsIndex::instance().palette(_filename.c_str(), container);
				if (palette && palette->size() >= 0x300)
					_screen->loadPalette(&(*palette)[0], *palBuf, 0x300);
			}

			_opened = true;
			return (int)_numFrames;
		}
	}

	uint32 flags = 0;
	uint32 fileSize;
	uint8 *p = _vm->resource()->fileData(filename, &fileSize);
	if (!p) {
		warning("couldn't load wsa file: '%s'", filename);
		return 0;
	}

	const uint8 *wsaData = p;
	_numFrames = READ_LE_UINT16(wsaData); wsaData += 2;
	_xAdd = (int16)(READ_LE_UINT16(wsaData)); wsaData += 2;
	_yAdd = (int16)(READ_LE_UINT16(wsaData)); wsaData += 2;
	_width = READ_LE_UINT16(wsaData); wsaData += 2;
	_height = READ_LE_UINT16(wsaData); wsaData += 2;
	_deltaBufferSize = READ_LE_UINT16(wsaData); wsaData += 2;
	_offscreenBuffer = nullptr;
	_flags = 0;
	flags = READ_LE_UINT16(wsaData); wsaData += 2;

	uint32 offsPal = 0;
	if (flags & 1) {
		offsPal = 0x300;
		_flags |= WF_HAS_PALETTE;
		if (palBuf)
			_screen->loadPalette(wsaData + 8 + ((_numFrames << 2) & 0xFFFF), *palBuf, 0x300);
	}

	if (flags & 2) {
		if (_vm->gameFlags().use16ColorMode) {
			offsPal = 0x30;
			_flags |= WF_HAS_PALETTE;
			if (palBuf)
				_screen->loadPalette(wsaData + 8 + ((_numFrames << 2) & 0xFFFF), *palBuf, 0x30);
		}

		_flags |= WF_XOR;
	}


	if (!(unk1 & 2)) {
		_flags |= WF_OFFSCREEN_DECODE;
		const int offscreenBufferSize = _width * _height;
		_offscreenBuffer = new uint8[offscreenBufferSize]();
	}

	if (_numFrames & 0x8000) {
		warning("Unhandled wsa flags 0x80");
		_flags |= 0x80;
		_numFrames &= 0x7FFF;
	}
	_currentFrame = _numFrames;

	_deltaBuffer = new uint8[_deltaBufferSize]();

	// read frame offsets
	_frameOffsTable = new uint32[_numFrames + 2];
	_frameOffsTable[0] = 0;
	uint32 frameDataOffs = READ_LE_UINT32(wsaData); wsaData += 4;
	bool firstFrame = true;
	if (frameDataOffs == 0) {
		firstFrame = false;
		frameDataOffs = READ_LE_UINT32(wsaData);
		_flags |= WF_NO_FIRST_FRAME;
	}

	for (int i = 1; i < _numFrames + 2; ++i) {
		_frameOffsTable[i] = READ_LE_UINT32(wsaData);
		if (_frameOffsTable[i])
			_frameOffsTable[i] -= frameDataOffs;
		wsaData += 4;
	}

	if (!_frameOffsTable[_numFrames + 1])
		_flags |= WF_NO_LAST_FRAME;

	// skip palette
	wsaData += offsPal;

	// read frame data
	const int frameDataSize = p + fileSize - wsaData;

	_frameData = new uint8[frameDataSize];
	memcpy(_frameData, wsaData, frameDataSize);

	// decode first frame
	if (firstFrame)
		Screen::decodeFrame4(_frameData, _deltaBuffer, _deltaBufferSize);

	delete[] p;
	_opened = true;

	return _numFrames;
}

} // End of namespace Kyra
