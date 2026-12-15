/*
 * lolcore — the scene of the RPG layer.
 *
 * The engine of the RPG layer draws the blocks of a level, the shapes
 * that stand on them and the doors that open and close. Those bodies
 * were left out of this project when the layer was cut down to what
 * this game plays; they are back here, in the shape of this project.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#if defined(ENABLE_EOB) || defined(ENABLE_LOL)

#include "game/engine/kyra_rpg.h"
#include "game/resource/resource.h"
#include "game/engine/timer.h"
#include "game/sound/sound.h"

#include "game/graphics/sha256.h"

#include "host/lol_host.h"

namespace Kyra {

// The shape of the panels of the walls: the number of the tiles of the panel
// in the window of the scene.  The shape of the panel is the place of the
// panel in the map of the location (the table of the offsets of the map).
static const uint8 kMapPanelShapes[9][2] = {
	{ 3, 5 }, { 1, 5 }, { 6, 5 }, { 2, 6 }, { 2, 8 },
	{ 10, 8 }, { 3, 12 }, { 16, 12 }, { 3, 15 }
};

// The number of the text of the kind of the primitive ("P:3:5"): the
// parser of the kind of the primitive.
static int parseNumber(const char *&at) {
	int value = 0;
	while (*at >= '0' && *at <= '9') {
		value = value * 10 + (*at - '0');
		at++;
	}
	return value;
}





void KyraRpgEngine::setLevelShapesDim(int index, int16 &x1, int16 &x2, int dim) {
	if (_lvlShapeLeftRight[index << 1] == -1) {
		x1 = 0;
		x2 = 22;

		int16 y1 = 0;
		int16 y2 = 120;

		int m = index * 18;

		for (int i = 0; i < 18; i++) {
			uint8 d = _visibleBlocks[i]->walls[_sceneDrawVarDown];
			uint8 a = _wllWallFlags[d];

			if (a & 8) {
				int t = _dscDim2[(m + i) << 1];

				if (t > x1) {
					x1 = t;
					if (!(a & 0x10))
						setDoorShapeDim(index, y1, y2, -1);
				}

				t = _dscDim2[((m + i) << 1) + 1];

				if (t < x2) {
					x2 = t;
					if (!(a & 0x10))
						setDoorShapeDim(index, y1, y2, -1);
				}
			} else {
				int t = _dscDim1[m + i];

				if (!_wllVmpMap[d] || t == -40)
					continue;

				if (t == -41) {
					x1 = 22;
					x2 = 0;
					break;
				}

				if (t > 0 && x2 > t)
					x2 = t;

				if (t < 0 && x1 < -t)
					x1 = -t;
			}

			if (x2 < x1)
				break;
		}

		x1 += (_sceneXoffset >> 3);
		x2 += (_sceneXoffset >> 3);

		_lvlShapeTop[index] = y1;
		_lvlShapeBottom[index] = y2;
		_lvlShapeLeftRight[index << 1] = x1;
		_lvlShapeLeftRight[(index << 1) + 1] = x2;
	} else {
		x1 = _lvlShapeLeftRight[index << 1];
		x2 = _lvlShapeLeftRight[(index << 1) + 1];
	}

	drawLevelModifyScreenDim(dim, x1, 0, x2, 15);
}

void KyraRpgEngine::setDoorShapeDim(int index, int16 &y1, int16 &y2, int dim) {
	uint8 a = _dscDimMap[index];

	if (_flags.gameID != lol::kGameEob1 && dim == -1 && a != 3)
		a++;

	uint8 b = a;
	if (_flags.gameID == lol::kGameEob1) {
		a += _dscDoorFrameIndex1[_currentLevel - 1];
		b += _dscDoorFrameIndex2[_currentLevel - 1];
	}

	y1 = _dscDoorFrameY1[a];
	y2 = _dscDoorFrameY2[b];

	if (dim == -1)
		return;

	const ScreenDim *cDim = screen()->getScreenDim(dim);

	screen()->modifyScreenDim(dim, cDim->sx, y1, cDim->w, y2 - y1);
}

void KyraRpgEngine::drawLevelModifyScreenDim(int dim, int16 x1, int16 y1, int16 x2, int16 y2) {
	screen()->modifyScreenDim(dim, x1, y1 << 3, x2 - x1, (y2 - y1) << 3);
}

void KyraRpgEngine::generateBlockDrawingBuffer() {
	_sceneDrawVarDown = _dscBlockMap[_currentDirection];
	_sceneDrawVarRight = _dscBlockMap[_currentDirection + 4];
	_sceneDrawVarLeft = _dscBlockMap[_currentDirection + 8];

	/*******************************************
	*             _visibleBlocks map           *
	*                                          *
	*     |     |     |     |     |     |      *
	*  00 |  01 |  02 |  03 |  04 |  05 |  06  *
	* ____|_____|_____|_____|_____|_____|_____ *
	*     |     |     |     |     |     |      *
	*     |  07 |  08 |  09 |  10 |  11 |      *
	*     |_____|_____|_____|_____|_____|      *
	*           |     |     |     |            *
	*           |  12 |  13 |  14 |            *
	*           |_____|_____|_____|            *
	*                 |     |                  *
	*              15 |  16 |  17              *
	*                 | (P) |                  *
	********************************************/

	memset(_blockDrawingBuffer, 0, 660 * sizeof(uint16));
	_mapPanels.clear();

	_wllProcessFlag = ((_currentBlock >> 5) + (_currentBlock & 0x1F) + _currentDirection) & 1;

	if (_wllProcessFlag) // floor and ceiling
		generateVmpTileDataFlipped(0, 15, 1, -330, 22, 15);
	else
		generateVmpTileData(0, 15, 1, -330, 22, 15);

	assignVisibleBlocks(_currentBlock, _currentDirection);

	uint8 t = _visibleBlocks[0]->walls[_sceneDrawVarRight];
	if (t)
		generateVmpTileData(-2, 3, t, _vmpVisOffs[0], 3, 5);

	t = _visibleBlocks[6]->walls[_sceneDrawVarLeft];
	if (t)
		generateVmpTileDataFlipped(21, 3, t, _vmpVisOffs[0], 3, 5);

	t = _visibleBlocks[1]->walls[_sceneDrawVarRight];
	uint8 t2 = _visibleBlocks[2]->walls[_sceneDrawVarDown];

	if (hasWall(t) && !(_wllWallFlags[t2] & 8))
		generateVmpTileData(2, 3, t, _vmpVisOffs[0], 3, 5);
	else if (t && (_wllWallFlags[t2] & 8))
		generateVmpTileData(2, 3, t2, _vmpVisOffs[0], 3, 5);

	t = _visibleBlocks[5]->walls[_sceneDrawVarLeft];
	t2 = _visibleBlocks[4]->walls[_sceneDrawVarDown];

	if (hasWall(t) && !(_wllWallFlags[t2] & 8))
		generateVmpTileDataFlipped(17, 3, t, _vmpVisOffs[0], 3, 5);
	else if (t && (_wllWallFlags[t2] & 8))
		generateVmpTileDataFlipped(17, 3, t2, _vmpVisOffs[0], 3, 5);

	t = _visibleBlocks[2]->walls[_sceneDrawVarRight];
	if (t)
		generateVmpTileData(8, 3, t, _vmpVisOffs[1], 1, 5);

	t = _visibleBlocks[4]->walls[_sceneDrawVarLeft];
	if (t)
		generateVmpTileDataFlipped(13, 3, t, _vmpVisOffs[1], 1, 5);

	t = _visibleBlocks[1]->walls[_sceneDrawVarDown];
	if (hasWall(t))
		generateVmpTileData(-4, 3, t, _vmpVisOffs[2], 6, 5);

	t = _visibleBlocks[5]->walls[_sceneDrawVarDown];
	if (hasWall(t))
		generateVmpTileData(20, 3, t, _vmpVisOffs[2], 6, 5);

	t = _visibleBlocks[2]->walls[_sceneDrawVarDown];
	if (hasWall(t))
		generateVmpTileData(2, 3, t, _vmpVisOffs[2], 6, 5);

	t = _visibleBlocks[4]->walls[_sceneDrawVarDown];
	if (hasWall(t))
		generateVmpTileData(14, 3, t, _vmpVisOffs[2], 6, 5);

	t = _visibleBlocks[3]->walls[_sceneDrawVarDown];
	if (t)
		generateVmpTileData(8, 3, t, _vmpVisOffs[2], 6, 5);

	t = _visibleBlocks[7]->walls[_sceneDrawVarRight];
	if (t)
		generateVmpTileData(0, 3, t, _vmpVisOffs[3], 2, 6);

	t = _visibleBlocks[11]->walls[_sceneDrawVarLeft];
	if (t)
		generateVmpTileDataFlipped(20, 3, t, _vmpVisOffs[3], 2, 6);

	t = _visibleBlocks[8]->walls[_sceneDrawVarRight];
	if (t)
		generateVmpTileData(6, 2, t, _vmpVisOffs[4], 2, 8);

	t = _visibleBlocks[10]->walls[_sceneDrawVarLeft];
	if (t)
		generateVmpTileDataFlipped(14, 2, t, _vmpVisOffs[4], 2, 8);

	t = _visibleBlocks[8]->walls[_sceneDrawVarDown];
	if (hasWall(t))
		generateVmpTileData(-4, 2, t, _vmpVisOffs[5], 10, 8);

	t = _visibleBlocks[10]->walls[_sceneDrawVarDown];
	if (hasWall(t))
		generateVmpTileData(16, 2, t, _vmpVisOffs[5], 10, 8);

	t = _visibleBlocks[9]->walls[_sceneDrawVarDown];
	if (t)
		generateVmpTileData(6, 2, t, _vmpVisOffs[5], 10, 8);

	t = _visibleBlocks[12]->walls[_sceneDrawVarRight];
	if (t)
		generateVmpTileData(3, 1, t, _vmpVisOffs[6], 3, 12);

	t = _visibleBlocks[14]->walls[_sceneDrawVarLeft];
	if (t)
		generateVmpTileDataFlipped(16, 1, t, _vmpVisOffs[6], 3, 12);

	t = _visibleBlocks[12]->walls[_sceneDrawVarDown];
	if (!(_wllWallFlags[t] & 8))
		generateVmpTileData(-13, 1, t, _vmpVisOffs[7], 16, 12);

	t = _visibleBlocks[14]->walls[_sceneDrawVarDown];
	if (!(_wllWallFlags[t] & 8))
		generateVmpTileData(19, 1, t, _vmpVisOffs[7], 16, 12);

	t = _visibleBlocks[13]->walls[_sceneDrawVarDown];
	if (t)
		generateVmpTileData(3, 1, t, _vmpVisOffs[7], 16, 12);

	t = _visibleBlocks[15]->walls[_sceneDrawVarRight];
	t2 = _visibleBlocks[17]->walls[_sceneDrawVarLeft];
	if (t)
		generateVmpTileData(0, 0, t, _vmpVisOffs[8], 3, 15);
	if (t2)
		generateVmpTileDataFlipped(19, 0, t2, _vmpVisOffs[8], 3, 15);
}

void KyraRpgEngine::generateVmpTileData(int16 startBlockX, uint8 startBlockY, uint8 vmpMapIndex, int16 vmpOffset, uint8 numBlocksX, uint8 numBlocksY) {
	if (!_wllVmpMap[vmpMapIndex])
		return;

	// The placement of the panel of the wall: the art of the factor of 4 of
	// the room is made of the ground of the location and of the panels of the
	// walls, and the game lays the panels over the ground.
	int shape = -1;
	for (size_t i = 0; i < ARRAYSIZE(_vmpOffsetsDefault); i++) {
		if ((int16)_vmpVisOffs[i] == vmpOffset) {
			shape = (int)i;
			break;
		}
	}
	if (shape >= 0) {
		MapPanel panel;
		panel.x = startBlockX;
		panel.y = startBlockY;
		panel.shape = (uint8)shape;
		panel.mapIndex = _wllVmpMap[vmpMapIndex];
		panel.tilesX = numBlocksX;
		panel.tilesY = numBlocksY;
		panel.flipped = false;
		_mapPanels.push_back(panel);
	}

	uint16 *vmp = &_vmpPtr[(_wllVmpMap[vmpMapIndex] - 1) * 431 + vmpOffset + 330];

	for (int i = 0; i < numBlocksY; i++) {
		uint16 *bl = &_blockDrawingBuffer[(startBlockY + i) * 22 + startBlockX];
		for (int ii = 0; ii < numBlocksX; ii++) {
			if ((startBlockX + ii >= 0) && (startBlockX + ii < 22) && *vmp)
				*bl = *vmp;
			bl++;
			vmp++;
		}
	}
}

void KyraRpgEngine::generateVmpTileDataFlipped(int16 startBlockX, uint8 startBlockY, uint8 vmpMapIndex, int16 vmpOffset, uint8 numBlocksX, uint8 numBlocksY) {
	if (!_wllVmpMap[vmpMapIndex])
		return;

	// The placement of the panel of the wall: the panel that is laid on the
	// left is the panel on the right, mirrored.
	int shape = -1;
	for (size_t i = 0; i < ARRAYSIZE(_vmpOffsetsDefault); i++) {
		if ((int16)_vmpVisOffs[i] == vmpOffset) {
			shape = (int)i;
			break;
		}
	}
	if (shape >= 0) {
		MapPanel panel;
		panel.x = startBlockX;
		panel.y = startBlockY;
		panel.shape = (uint8)shape;
		panel.mapIndex = _wllVmpMap[vmpMapIndex];
		panel.tilesX = numBlocksX;
		panel.tilesY = numBlocksY;
		panel.flipped = true;
		_mapPanels.push_back(panel);
	}

	uint16 *vmp = &_vmpPtr[(_wllVmpMap[vmpMapIndex] - 1) * 431 + vmpOffset + 330] + (numBlocksX - 1);
	uint16 *bl = &_blockDrawingBuffer[startBlockY * 22 + startBlockX];

	for (int i = 0; i < numBlocksY; i++) {
		uint16 *bl2 = bl;
		uint16 *vmpb = vmp;
		for (int ii = 0; ii < numBlocksX; ii++) {
			if ((startBlockX + ii >= 0) && (startBlockX + ii < 22) && *vmp)
				*bl = (*vmp & 0x4000) ? *vmp - 0x4000 : *vmp | 0x4000;
			bl++;
			vmp--;
		}
		bl = bl2 + 22;
		vmp = vmpb + numBlocksX;
	}
}

bool KyraRpgEngine::hasWall(int index) {
	if (!index || (_wllWallFlags[index] & 8))
		return false;
	return true;
}

void KyraRpgEngine::assignVisibleBlocks(int block, int direction) {
	for (int i = 0; i < 18; i++) {
		uint16 t = (block + _dscBlockIndex[direction * 18 + i]) & 0x3FF;
		_visibleBlockIndex[i] = t;
		_visibleBlocks[i] = &_levelBlockProperties[t];
		_lvlShapeLeftRight[i] = _lvlShapeLeftRight[18 + i] = -1;
	}
}

bool KyraRpgEngine::checkSceneUpdateNeed(int block) {
	if (_sceneUpdateRequired)
		return true;

	for (int i = 0; i < 15; i++) {
		if (_visibleBlockIndex[i] == block) {
			_sceneUpdateRequired = true;
			return true;
		}
	}

	if (_currentBlock == block) {
		_sceneUpdateRequired = true;
		return true;
	}

	return false;
}

uint16 KyraRpgEngine::calcNewBlockPosition(uint16 curBlock, uint16 direction) {
	static const int16 blockPosTable[] = { -32, 1, 32, -1 };
	assert(direction < ARRAYSIZE(blockPosTable));
	return (curBlock + blockPosTable[direction]) & 0x3FF;
}

void KyraRpgEngine::setVcnFormat(int outputBPP, lol::RenderMode renderMode) {
	_vcnBpp = outputBPP;

	delete[] _sceneWindowBuffer;
	_sceneWindowBuffer = new uint8[22 * 15 * 8 * 8 * _vcnBpp]();

	delete _vcnDrawLine;

	if (_vcnBpp == 4)
		_vcnDrawLine = new VcnLineDrawingMethods(new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_fw_hiCol<uint32>), new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_bw_hiCol<uint32>),
			new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_fw_trans_hiCol<uint32>), new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_bw_trans_hiCol<uint32>));
	else if (_vcnBpp == 2)
		_vcnDrawLine = new VcnLineDrawingMethods(new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_fw_hiCol<uint16>), new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_bw_hiCol<uint16>),
			new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_fw_trans_hiCol<uint16>), new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_bw_trans_hiCol<uint16>));
	else if (_flags.platform == lol::kPlatformAmiga || (_flags.gameID == lol::kGameEob1 && _flags.use16ColorMode))
		_vcnDrawLine = new VcnLineDrawingMethods(new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_fw_planar), new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_bw_planar),
			new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_fw_trans_planar), new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_bw_trans_planar));
	else if (renderMode == lol::kRenderCGA)
		_vcnDrawLine = new VcnLineDrawingMethods(new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_fw_4bit), new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_bw_4bit),
			new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_fw_trans_4bit<true>), new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_bw_trans_4bit<true>));
	else
		_vcnDrawLine = new VcnLineDrawingMethods(new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_fw_4bit), new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_bw_4bit),
			new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_fw_trans_4bit<false>), new VcnDrawProc(this, &KyraRpgEngine::vcnDraw_bw_trans_4bit<false>));
}

void KyraRpgEngine::drawVcnBlocks() {
	uint8 *d = _sceneWindowBuffer;
	uint16 *bdb = _blockDrawingBuffer;

	if (_vcnBpp > 1) {
		_vcnHiColorPalette = screen()->getHiColorPalette();
		assert(_vcnHiColorPalette);
	}

	for (int y = 0; y < 15; y++) {
		for (int x = 0; x < 22; x++) {
			bool horizontalFlip = false;
			uint16 vcnOffset = *bdb++;
			uint16 vcnExtraOffsetWll = 0;
			_wllVcnOffset2 = 0;
			_wllVcnRmdOffset = 0;

			if (vcnOffset & 0x8000) {
				// this renders a wall block over the transparent pixels of a floor/ceiling block
				vcnExtraOffsetWll = vcnOffset - 0x8000;
				vcnOffset = 0;
				_wllVcnRmdOffset = _wllVcnOffset;
			}

			if (vcnOffset & 0x4000) {
				horizontalFlip = true;
				vcnOffset &= 0x3FFF;
			}

			const uint8 *src = 0;
			if (vcnOffset) {
				src = &_vcnBlocks[vcnOffset * (_vcnSrcBitsPerPixel << 3)];
				_wllVcnOffset2 = _wllVcnOffset;
			} else {
				// floor/ceiling blocks
				vcnOffset = bdb[329];
				if (vcnOffset & 0x4000) {
					horizontalFlip = true;
					vcnOffset &= 0x3FFF;
				}

				src = (_vcfBlocks ? _vcfBlocks : _vcnBlocks) + (vcnOffset * (_vcnSrcBitsPerPixel << 3));
			}

			_vcnShiftVal = _vcnShift ? _vcnShift[vcnOffset] : _blockBrightness;

			for (int blockY = 0; blockY < 8; blockY++) {
				if (horizontalFlip)
					(*_vcnDrawLine->backwards)(d, src);
				else
					(*_vcnDrawLine->forward)(d, src);
				d += 168 * _vcnBpp;
			}
			d -= 1400 * _vcnBpp;

			if (vcnExtraOffsetWll) {
				d -= (8 * _vcnBpp);
				horizontalFlip = false;

				if (vcnExtraOffsetWll & 0x4000) {
					vcnExtraOffsetWll &= 0x3FFF;
					horizontalFlip = true;
				}

				_vcnShiftVal = _vcnShift ? _vcnShift[vcnExtraOffsetWll] : _blockBrightness;
				src = &_vcnBlocks[vcnExtraOffsetWll * (_vcnSrcBitsPerPixel << 3)];
				_vcnMaskTbl = _vcnTransitionMask ? &_vcnTransitionMask[vcnExtraOffsetWll * (_vcnSrcBitsPerPixel << 3)] : 0;

				for (int blockY = 0; blockY < 8; blockY++) {
					if (horizontalFlip)
						(*_vcnDrawLine->backwards_trans)(d, src);
					else
						(*_vcnDrawLine->forward_trans)(d, src);
					d += 168 * _vcnBpp;
				}
				d -= 1400 * _vcnBpp;
			}
		}
		d += 1232 * _vcnBpp;
	}

	screen()->copyBlockToPage(_sceneDrawPage1, _sceneXoffset, 0, 176, 120, _sceneWindowBuffer);

	// The art of the factor of 4 of the room: the ground of the location and
	// the panels of the walls.  Without it the window is drawn out of the
	// page of the indices of 8 bits, and the frame of the host gets the blocks
	// of 4x4 pixels of one colour (the walls of the level were not upscaled,
	// the report of the operator of the 14th of December).
	drawMapArtPrimitives();
}

// The key of a primitive of the map of the location: the digest of the name
// of the location, of the kind of the primitive and of the colours of the art
// of the map.  The brightness of the lamp is not a part of the key: the art
// of the factor of 4 is drawn with its own colour, and the lamp is applied to
// it numerically (the way it is applied to the figures of the pack).
std::string KyraRpgEngine::mapArtKey(const std::string &kind) const {
	std::vector<uint8> data;
	const std::string location = _lastBlockDataFile.c_str();
	data.insert(data.end(), location.begin(), location.end());
	data.push_back(0);
	data.insert(data.end(), kind.begin(), kind.end());
	data.push_back(0);
	// The palette of the map: the colours of the file of 1994, before
	// the ramp of the lamp.  The table of the colours of the map holds
	// the index of the palette of every cell of the primitive.
	data.insert(data.end(), _vcnPalette, _vcnPalette + 384);
	return sha256Hex(data.data(), (uint32)data.size());
}

// The indices of the palette of the cells of a block of the map of the
// location: the table of the colours of the map holds the index of the
// palette of every cell, and the brightness of the block is the shift of the
// file of the map.
void KyraRpgEngine::mapBlockIndices(uint16 block, uint8 *out) const {
	const uint8 *src = &_vcnBlocks[block * (_vcnSrcBitsPerPixel << 3)];
	const uint8 shift = _vcnShift ? _vcnShift[block] : _blockBrightness;
	// The offset of the special colour of the level: the engine puts it
	// to zero for every cell of the window before it draws the cell.
	const uint8 offset2 = 0;
	for (int line = 0; line < 8; line++) {
		for (int byte = 0; byte < 4; byte++) {
			const uint8 bl = src[line * 4 + byte];
			out[line * 8 + byte * 2] = _vcnColTable[((bl >> 4) + offset2) | shift];
			out[line * 8 + byte * 2 + 1] = _vcnColTable[((bl & 0x0F) + offset2) | shift];
		}
	}
}

// The dump of a primitive of the map of the location: the indices of the
// palette of the cells of the primitive, the transparency of every tile of it
// and the palette of the map.  The baker of the art of the maps makes the
// picture of the factor of 1 out of the dump, and the model of the upscale
// makes the picture of the factor of 4.
void KyraRpgEngine::dumpMapPrimitive(const std::string &folder, const std::string &kind,
                                      int mapIndex, int offset, int tilesX, int tilesY) const {
	const int width = tilesX * 8;
	const int height = tilesY * 8;
	std::vector<uint8> cells((size_t)width * height, 0);
	std::vector<uint8> transparent((size_t)tilesX * tilesY, 0);
	// The mask of the cells that hold no block of a wall: the game lays
	// the ground of the location over them, so the picture of the factor
	// of 4 has to be transparent over them.  The cell of a block of a
	// wall whose colour is the index of 0 is a black cell and not a hole:
	// the two are not the same thing, and the picture of 1994 tells them
	// apart (the report of the operator of the 15th of December: the
	// elements of the floor and of the ceiling near the door and in the
	// corners of the walls were not drawn, and the wall was not drawn
	// after the third step).
	std::vector<uint8> empty((size_t)width * height, 0);

	for (int row = 0; row < tilesY; row++) {
		for (int col = 0; col < tilesX; col++) {
			const size_t at = (size_t)row * tilesX + col;
			const uint16 entry = (mapIndex < 0)
				? _vmpPtr[row * 22 + col]
				: _vmpPtr[(mapIndex - 1) * 431 + 330 + offset + at];
			const uint16 block = entry & 0x3FFF;
			if (!block) {
				for (int line = 0; line < 8; line++)
					for (int pixel = 0; pixel < 8; pixel++)
						empty[(size_t)(row * 8 + line) * width + col * 8 + pixel] = 1;
				continue;
			}

			// The tile of a panel of the wall is laid over the ground
			// of the location, and it is transparent where its index is
			// the index of 0 (the flag of 0x8000 of the map says that
			// the wall is over the transparent pixels of the ground).
			// The ground itself is drawn as it is: the engine reads the
			// flag of 0x8000 of the ground nowhere, and the ground is
			// never transparent.
			if (mapIndex >= 0 && (entry & 0x8000))
				transparent[at] = 1;

			uint8 indices[64];
			mapBlockIndices(block, indices);
			for (int line = 0; line < 8; line++) {
				for (int pixel = 0; pixel < 8; pixel++) {
					const int source = (entry & 0x4000) ? (7 - pixel) : pixel;
					cells[(size_t)(row * 8 + line) * width + col * 8 + pixel] = indices[line * 8 + source];
				}
			}
		}
	}

	const std::string key = mapArtKey(kind);

	// The name of the picture of the primitive: the level, the location of
	// the level and the kind of the primitive.  The name is in the dump,
	// so the baker writes the picture under a name that says where the
	// primitive is (the report of the operator of the 15th of December:
	// the pictures of the primitives of the maps had the digest of the
	// picture as their name, and the work with them was hard).
	char name[256];
	if (kind == "F") {
		snprintf(name, sizeof(name), "LEVEL%02d/%s_ground",
		         (int)_currentLevel, _lastBlockDataFile.c_str());
	} else {
		int map = 0;
		int shape = 0;
		if (kind.size() > 2 && kind[0] == 'P' && kind[1] == ':') {
			const char *at = kind.c_str() + 2;
			map = parseNumber(at);
			if (*at == ':')
				shape = parseNumber(++at);
		}
		int panelWidth = 0;
		int panelHeight = 0;
		if (shape >= 0 && shape < (int)ARRAYSIZE(kMapPanelShapes)) {
			panelWidth = kMapPanelShapes[shape][0] * 8;
			panelHeight = kMapPanelShapes[shape][1] * 8;
		}
		snprintf(name, sizeof(name), "LEVEL%02d/%s_wall_%d_%dx%d",
		         (int)_currentLevel, _lastBlockDataFile.c_str(), map,
		         panelWidth, panelHeight);
	}

	// The dump of the level: the levels that share the location share the
	// primitives, and every level has its own dump (the name of the
	// picture holds the level).
	char fileName[160];
	snprintf(fileName, sizeof(fileName), "%02d_%s.bin", (int)_currentLevel,
	         key.c_str());
	const std::string path = folder + "/" + fileName;
	FILE *handle = fopen(path.c_str(), "wb");
	if (!handle)
		return;

	const char magic[8] = {'M', 'A', 'P', 'P', 'R', 'I', 'M', '3'};
	fwrite(magic, 1, 8, handle);
	const uint16 header[4] = {(uint16)width, (uint16)height, (uint16)tilesX, (uint16)tilesY};
	fwrite(header, 1, sizeof(header), handle);
	// The name of the picture and the key of the primitive.
	const uint16 nameLen = (uint16)strlen(name);
	fwrite(&nameLen, 1, sizeof(nameLen), handle);
	fwrite(name, 1, nameLen, handle);
	const uint16 keyLen = (uint16)key.size();
	fwrite(&keyLen, 1, sizeof(keyLen), handle);
	fwrite(key.data(), 1, keyLen, handle);
	fwrite(_vcnPalette, 1, 384, handle);
	fwrite(transparent.data(), 1, transparent.size(), handle);
	fwrite(empty.data(), 1, empty.size(), handle);
	fwrite(cells.data(), 1, cells.size(), handle);
	fclose(handle);
}

// The dump of the primitives of the map of the location: the ground of the
// location and the panels of the walls.  The primitives are the pieces of the
// level: the game lays the panels of the walls over the ground of the
// location, and the level is built out of them.
void KyraRpgEngine::dumpMapPrimitivesOfLocation(const std::string &folder) const {
	if (folder.empty() || !_vcnBlocks || !_vmpPtr)
		return;

	// The ground of the location: the map of the tiles of the ground (the
	// first 330 entries of the file of the map).
	dumpMapPrimitive(folder, "F", -1, 0, 22, 15);

	// The panels of the walls: every map of the location and every shape of
	// the panel.
	const int maps = (_vmpLen - 330) / 431;
	for (int map = 1; map <= maps; map++) {
		for (size_t shape = 0; shape < ARRAYSIZE(kMapPanelShapes); shape++) {
			char kind[64];
			snprintf(kind, sizeof(kind), "P:%d:%d", map, (int)shape);
			dumpMapPrimitive(folder, kind, map, (int)_vmpVisOffs[shape],
			                  kMapPanelShapes[shape][0], kMapPanelShapes[shape][1]);
		}
	}
}

// The art of the factor of 4 of the room: the ground of the location and the
// panels of the walls.  The game lays the panels of the walls over the ground
// of the location, and the art of the maps holds the picture of the factor of
// 4 of every primitive of the location.
void KyraRpgEngine::drawMapArtPrimitives() {
	const int scale = screen()->contentScale();
	if (scale <= 1)
		return;

	// The window of the scene: the room is bigger than the window, and
	// the art of the room is the art of the window only.  The art that is
	// outside the window is not on the screen: it was drawn over the
	// interface of the game and it stayed in the frame buffer (the report
	// of the operator of the 15th of December: after the dialogue of the
	// guard the elements of the level were drawn over the interface).
	// The art of the last frame is gone with the window: the scene is
	// drawn again, and the art of the room of the last frame is not on the
	// screen any more.
	screen()->clearTrueColourRect(_sceneDrawPage1, _sceneXoffset, 0, 176, 120);

	// The ground of the location: the map of the tiles of the ground.  The
	// game lays it on the floor and on the ceiling, and it lays it mirrored
	// when the flag of the level says it.
	screen()->drawMapArtPart(_sceneDrawPage1, _sceneXoffset, 0, mapArtKey("F"),
	                         0, 0, 176 * scale, 120 * scale, _wllProcessFlag != 0,
	                         _sceneXoffset, 0, 176, 120, true);

	// The panels of the walls: the game lays them over the ground, in the
	// order of the layout of the window of the scene.
	for (size_t i = 0; i < _mapPanels.size(); i++) {
		const MapPanel &panel = _mapPanels[i];
		char kind[64];
		snprintf(kind, sizeof(kind), "P:%u:%u", (unsigned)panel.mapIndex, (unsigned)panel.shape);
		screen()->drawMapArtPart(_sceneDrawPage1, _sceneXoffset + panel.x * 8, panel.y * 8,
		                         mapArtKey(kind), 0, 0,
		                         panel.tilesX * 8 * scale, panel.tilesY * 8 * scale,
		                         panel.flipped,
		                         _sceneXoffset, 0, 176, 120);
	}
}

void KyraRpgEngine::vcnDraw_fw_4bit(uint8 *&dst, const uint8 *&src) {
	for (int blockX = 0; blockX < 4; blockX++) {
		uint8 bl = *src++;
		*dst++ = _vcnColTable[((bl >> 4) + _wllVcnOffset2) | _vcnShiftVal];
		*dst++ = _vcnColTable[((bl & 0x0F) + _wllVcnOffset2) | _vcnShiftVal];
	}
}

void KyraRpgEngine::vcnDraw_bw_4bit(uint8 *&dst, const uint8 *&src) {
	src += 3;
	for (int blockX = 0; blockX < 4; blockX++) {
		uint8 bl = *src--;
		*dst++ = _vcnColTable[((bl & 0x0F) + _wllVcnOffset2) | _vcnShiftVal];
		*dst++ = _vcnColTable[((bl >> 4) + _wllVcnOffset2) | _vcnShiftVal];
	}
	src += 5;
}

template<bool cga> void KyraRpgEngine::vcnDraw_fw_trans_4bit(uint8 *&dst, const uint8 *&src) {
	for (int blockX = 0; blockX < 4; blockX++) {
		uint8 bl = *src++;
		uint8 mask = cga ? *_vcnMaskTbl++ : 0;
		uint8 h = _vcnColTable[((bl >> 4) + _wllVcnRmdOffset) | _vcnShiftVal];
		uint8 l = _vcnColTable[((bl & 0x0F) + _wllVcnRmdOffset) | _vcnShiftVal];

		if (cga)
			*dst = (*dst & (mask >> 4)) | h;
		else if (h)
			*dst = h;
		dst++;

		if (cga)
			*dst = (*dst & (mask & 0x0F)) | l;
		else if (l)
			*dst = l;
		dst++;
	}
}

template<bool cga> void KyraRpgEngine::vcnDraw_bw_trans_4bit(uint8 *&dst, const uint8 *&src) {
	src += 3;
	if (cga)
		_vcnMaskTbl += 3;
	for (int blockX = 0; blockX < 4; blockX++) {
		uint8 bl = *src--;
		uint8 mask = cga ? *_vcnMaskTbl-- : 0;
		uint8 h = _vcnColTable[((bl & 0x0F) + _wllVcnRmdOffset) | _vcnShiftVal];
		uint8 l = _vcnColTable[((bl >> 4) + _wllVcnRmdOffset) | _vcnShiftVal];

		if (cga)
			*dst = (*dst & (mask & 0x0F)) | h;
		else if (h)
			*dst = h;
		dst++;

		if (cga)
			*dst = (*dst & (mask >> 4)) | l;
		else if (l)
			*dst = l;
		dst++;
	}
	src += 5;
	if (cga)
		_vcnMaskTbl += 5;
}

template void KyraRpgEngine::vcnDraw_fw_trans_4bit<true>(uint8 *&dst, const uint8 *&src);
template void KyraRpgEngine::vcnDraw_bw_trans_4bit<true>(uint8 *&dst, const uint8 *&src);
template void KyraRpgEngine::vcnDraw_fw_trans_4bit<false>(uint8 *&dst, const uint8 *&src);
template void KyraRpgEngine::vcnDraw_bw_trans_4bit<false>(uint8 *&dst, const uint8 *&src);

template<typename T> void KyraRpgEngine::vcnDraw_fw_hiCol(uint8 *&dst, const uint8 *&src) {
	const T *hiColorPal = reinterpret_cast<const T*>(_vcnHiColorPalette);
	T *d = reinterpret_cast<T*>(dst);
	for (int blockX = 0; blockX < _vcnSrcBitsPerPixel; blockX++)
		*d++ = hiColorPal[*src++];
	dst = reinterpret_cast<uint8*>(d);
}

template<typename T> void KyraRpgEngine::vcnDraw_bw_hiCol(uint8 *&dst, const uint8 *&src) {
	src += 7;
	const T *hiColorPal = reinterpret_cast<const T*>(_vcnHiColorPalette);
	T *d = reinterpret_cast<T*>(dst);
	for (int blockX = 0; blockX < _vcnSrcBitsPerPixel; blockX++)
		*d++ = hiColorPal[*src--];
	src += 9;
	dst = reinterpret_cast<uint8*>(d);
}

template<typename T> void KyraRpgEngine::vcnDraw_fw_trans_hiCol(uint8 *&dst, const uint8 *&src) {
	const T *hiColorPal = reinterpret_cast<const T*>(_vcnHiColorPalette);
	T *d = reinterpret_cast<T*>(dst);
	for (int blockX = 0; blockX < _vcnSrcBitsPerPixel; blockX++) {
		uint8 bl = *src++;
		if (bl)
			*d = hiColorPal[bl];
		d++;
	}
	dst = reinterpret_cast<uint8*>(d);
}

template<typename T> void KyraRpgEngine::vcnDraw_bw_trans_hiCol(uint8 *&dst, const uint8 *&src) {
	src += 7;
	const T *hiColorPal = reinterpret_cast<const T*>(_vcnHiColorPalette);
	T *d = reinterpret_cast<T*>(dst);
	for (int blockX = 0; blockX < _vcnSrcBitsPerPixel; blockX++) {
		uint8 bl = *src--;
		if (bl)
			*d = hiColorPal[bl];
		d++;
	}
	src += 9;
	dst = reinterpret_cast<uint8*>(d);
}

template void KyraRpgEngine::vcnDraw_fw_hiCol<uint16>(uint8 *&dst, const uint8 *&src);
template void KyraRpgEngine::vcnDraw_fw_hiCol<uint32>(uint8 *&dst, const uint8 *&src);
template void KyraRpgEngine::vcnDraw_bw_hiCol<uint16>(uint8 *&dst, const uint8 *&src);
template void KyraRpgEngine::vcnDraw_bw_hiCol<uint32>(uint8 *&dst, const uint8 *&src);
template void KyraRpgEngine::vcnDraw_fw_trans_hiCol<uint16>(uint8 *&dst, const uint8 *&src);
template void KyraRpgEngine::vcnDraw_fw_trans_hiCol<uint32>(uint8 *&dst, const uint8 *&src);
template void KyraRpgEngine::vcnDraw_bw_trans_hiCol<uint16>(uint8 *&dst, const uint8 *&src);
template void KyraRpgEngine::vcnDraw_bw_trans_hiCol<uint32>(uint8 *&dst, const uint8 *&src);

void KyraRpgEngine::vcnDraw_fw_planar(uint8 *&dst, const uint8 *&src) {
	for (int blockX = 0; blockX < 8; blockX++) {
		uint8 col = 0;
		for (int i = 0; i < _vcnSrcBitsPerPixel; ++i)
			col |= ((src[i] >> (7 - blockX)) & 1) << i;
		*dst++ = col;
	}
	src += _vcnSrcBitsPerPixel;
}

void KyraRpgEngine::vcnDraw_bw_planar(uint8 *&dst, const uint8 *&src) {
	for (int blockX = 7; blockX >= 0; blockX--) {
		uint8 col = 0;
		for (int i = 0; i < _vcnSrcBitsPerPixel; ++i)
			col |= ((src[i] >> (7 - blockX)) & 1) << i;
		*dst++ = col;
	}
	src += _vcnSrcBitsPerPixel;
}

void KyraRpgEngine::vcnDraw_fw_trans_planar(uint8 *&dst, const uint8 *&src) {
	for (int blockX = 0; blockX < 8; blockX++) {
		uint8 col = 0;
		for (int i = 0; i < _vcnSrcBitsPerPixel; ++i)
			col |= ((src[i] >> (7 - blockX)) & 1) << i;
		if (col)
			*dst = col;
		dst++;
	}
	src += _vcnSrcBitsPerPixel;
}

void KyraRpgEngine::vcnDraw_bw_trans_planar(uint8 *&dst, const uint8 *&src) {
	for (int blockX = 7; blockX >= 0; blockX--) {
		uint8 col = 0;
		for (int i = 0; i < _vcnSrcBitsPerPixel; ++i)
			col |= ((src[i] >> (7 - blockX)) & 1) << i;
		if (col)
			*dst = col;
		dst++;
	}
	src += _vcnSrcBitsPerPixel;
}

int KyraRpgEngine::clickedWallShape(uint16 block, uint16 direction) {
	int8 v = _wllShapeMap[_levelBlockProperties[block].walls[direction]];
	if (!clickedShape(v))
		return 0;

	snd_stopSpeech(true);
	runLevelScript(block, 0x40);

	return 1;
}

int KyraRpgEngine::clickedLeverOn(uint16 block, uint16 direction) {
	int8 v = _wllShapeMap[_levelBlockProperties[block].walls[direction]];
	if (!clickedShape(v))
		return 0;

	_levelBlockProperties[block].walls[direction]++;
	_sceneUpdateRequired = true;

	if (_flags.gameID == lol::kGameLol)
		snd_playSoundEffect(30, -1);

	runLevelScript(block, _clickedSpecialFlag);

	return 1;
}

int KyraRpgEngine::clickedLeverOff(uint16 block, uint16 direction) {
	int8 v = _wllShapeMap[_levelBlockProperties[block].walls[direction]];
	if (!clickedShape(v))
		return 0;

	_levelBlockProperties[block].walls[direction]--;
	_sceneUpdateRequired = true;

	if (_flags.gameID == lol::kGameLol)
		snd_playSoundEffect(29, -1);

	runLevelScript(block, _clickedSpecialFlag);
	return 1;
}

int KyraRpgEngine::clickedWallOnlyScript(uint16 block) {
	runLevelScript(block, _clickedSpecialFlag);
	return 1;
}

void KyraRpgEngine::processDoorSwitch(uint16 block, int openClose) {
	if (block == _currentBlock)
		return;

	if ((_flags.gameID == lol::kGameLol && (_levelBlockProperties[block].assignedObjects & 0x8000)) || (_flags.gameID != lol::kGameLol  && (_levelBlockProperties[block].flags & 7)))
		return;

	if (openClose == 0) {
		for (int i = 0; i < 3; i++) {
			if (_openDoorState[i].block != block)
				continue;
			openClose = -_openDoorState[i].state;
			break;
		}
	}

	if (openClose == 0) {
		openClose = (_wllWallFlags[_levelBlockProperties[block].walls[_wllWallFlags[_levelBlockProperties[block].walls[0]] & 8 ? 0 : 1]] & 1) ? 1 : -1;
		if (_flags.gameID != lol::kGameLol)
			openClose *= -1;
	}

	openCloseDoor(block, openClose);
}

void KyraRpgEngine::openCloseDoor(int block, int openClose) {
	int s1 = -1;
	int s2 = -1;

	int c = (_wllWallFlags[_levelBlockProperties[block].walls[0]] & 8) ? 0 : 1;
	int v = _levelBlockProperties[block].walls[c];
	int flg = (_flags.gameID == lol::kGameEob1) ? 1 : ((openClose == 1) ? 0x10 : (openClose == -1 ? 0x20 : 0));

	if ((_flags.gameID == lol::kGameEob1 && openClose == -1 && !(_wllWallFlags[v] & flg)) || (!(_flags.gameID == lol::kGameEob1 && openClose == -1) && (_wllWallFlags[v] & flg)))
		return;

	for (int i = 0; i < 3; i++) {
		if (_openDoorState[i].block == block) {
			s1 = i;
			break;
		} else if (_openDoorState[i].block == 0 && s2 == -1) {
			s2 = i;
		}
	}

	if (s1 != -1 || s2 != -1) {
		if (s1 == -1)
			s1 = s2;

		_openDoorState[s1].block = block;
		_openDoorState[s1].state = openClose;
		_openDoorState[s1].wall = c;

		flg = (-openClose == 1) ? 0x10 : (-openClose == -1 ? 0x20 : 0);

		if (_wllWallFlags[v] & flg) {
			_levelBlockProperties[block].walls[c] += openClose;
			_levelBlockProperties[block].walls[c ^ 2] += openClose;

			int snd = (openClose == -1) ? 4 : (isSpecialDoor(block) ? 126 : 3);
			if (_flags.gameID == lol::kGameLol) {
				snd_processEnvironmentalSoundEffect(snd + 28, _currentBlock);
				if (!checkSceneUpdateNeed(block))
					snd_updateEnvironmentalSfx(0);
			} else {
				snd_updateEnvironmentalSfx(snd);
			}
		}

		enableTimer(_flags.gameID == lol::kGameLol ? 0 : 4);

	} else {
		while (!(flg & _wllWallFlags[v]))
			v += openClose;

		_levelBlockProperties[block].walls[c] = _levelBlockProperties[block].walls[c ^ 2] = v;
		checkSceneUpdateNeed(block);
	}
}

void KyraRpgEngine::completeDoorOperations() {
	for (int i = 0; i < 3; i++) {
		if (!_openDoorState[i].block)
			continue;

		uint16 b = _openDoorState[i].block;

		do {
			_levelBlockProperties[b].walls[_openDoorState[i].wall] += _openDoorState[i].state;
			_levelBlockProperties[b].walls[_openDoorState[i].wall ^ 2] += _openDoorState[i].state;
		} while (!(_wllWallFlags[_levelBlockProperties[b].walls[_openDoorState[i].wall]] & 0x30));

		_openDoorState[i].block = 0;
	}
}

bool KyraRpgEngine::isSpecialDoor(int block) {
	if (_flags.platform != lol::kPlatformSegaCD || _currentLevel != 2)
		return false;

	static const uint16 specialBlocks[4] = { 0x122, 0x275, 0x3C8, 0x1E7 };

	for (int i = 0; i < 4; ++i) {
		if (block == specialBlocks[i])
			return true;
	}

	return false;
}

} // End of namespace Kyra

#endif // ENABLE_EOB || ENABLE_LOL
