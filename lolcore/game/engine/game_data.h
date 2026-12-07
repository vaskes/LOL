/*
 * lolcore — the shared game data structures.
 *
 * Upstream these live in kyra/engine/kyra_lok.h, in the middle of the
 * Kyrandia 1 engine. LoL uses the same structures, so they are carried in
 * a header of their own: the shape and room tables, the character
 * description, the loop and exit descriptions and the bead state.
 *
 * Extracted from the ScummVM Kyra engine into lolcore, our own project on
 * the LoL-specific code.
 *
 * Original: ScummVM, engines/kyra/engine/kyra_lok.h
 * Licence:  GPLv3, as ScummVM. See the ScummVM COPYRIGHT file.
 */

#ifndef KYRA_GAME_DATA_H
#define KYRA_GAME_DATA_H

#include "platform/lol_base_types.h"

namespace Kyra {

/** A character of the party. */
struct Character {
	uint16 sceneId;
	uint8 height;
	uint8 facing;
	uint16 currentAnimFrame;
	int8 inventoryItems[10];
	int16 x1, y1, x2, y2;
};

/** One shape of a shape table. */
struct Shape {
	uint8 imageIndex;
	int8 xOffset, yOffset;
	uint8 x, y, w, h;
};

/** One room of a room table. */
struct Room {
	uint8 nameIndex;
	uint16 northExit;
	uint16 eastExit;
	uint16 southExit;
	uint16 westExit;
	int8 itemsTable[12];
	uint16 itemsXPos[12];
	uint8 itemsYPos[12];
	uint8 needInit[12];
};

/** A loop of a sequence. */
struct SeqLoop {
	const uint8 *ptr = nullptr;
	uint16 count = 0;
};

/** The exits of a scene. */
struct SceneExits {
	uint16 northXPos;
	uint8  northYPos;
	uint16 eastXPos;
	uint8  eastYPos;
	uint16 southXPos;
	uint8  southYPos;
	uint16 westXPos;
	uint8  westYPos;
};

/** The state of a bead, the little sparkles of the Kyrandia games. */
struct BeadState {
	int16 x;
	int16 y;
	int16 width;
	int16 height;
	int16 dstX;
	int16 dstY;
	uint8  dstColor;
	uint8  srcColor;
	uint8  mode;
	uint16 counter;
};

} // End of namespace Kyra

#endif // KYRA_GAME_DATA_H
