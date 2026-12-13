/*
 * lolcore — the index of the graphics of the port.
 *
 * The pack of the PNGs carries the pictures of the game: the true colour and
 * the alpha of the transparency.  It does not carry the geometry of the
 * figures, and the runtime of the port needs it: the size of a figure, the
 * flags of its shape, the number of the frames of an animation, the size of
 * the frame and the place of its origin.
 *
 * The numbers are written down in the data directory of the port (the file
 * port/data/graphics-index.json, the tool tools/graphics/build_port_data.py
 * builds it), and the runtime reads them from there.  With them the port
 * serves a member of the game out of the pack of the PNGs, and the file of
 * the original game is not read at all.
 *
 * The member that carries a palette of its own (an animation with the flag
 * 1) gives the palette here as well: the runtime loads it into the palette
 * of the screen when the animation is opened, exactly as it did when it
 * read the file of the member.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_GRAPHICS_INDEX_H
#define LOLCORE_GRAPHICS_INDEX_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/** One shape of a member of the game: the flags of the shape, its width and
 *  its height, the size of the shape and the size of its frame.  The picture
 *  of the shape is in the pack of the PNGs. */
struct ShapeEntry {
	uint16 flags = 0;
	uint16 width = 0;
	uint16 height = 0;
	uint16 size = 0;
	uint16 frameSize = 0;
};

/** The size of the head of a synthetic shape: the flags of the shape, its
 *  width, its height, the size of the shape, the size of its frame and the
 *  room for the table of the colours of the shape.  The pixels of the shape
 *  are in the pack of the PNGs, so the head is all the runtime needs. */
const uint16 kShapeHeadSize = 32;

/**
 * Write the head of a shape into a buffer of kShapeHeadSize bytes.
 *
 * @param head   the buffer of the head
 * @param entry  the shape of the member
 */
void writeShapeHead(uint8 *head, const ShapeEntry &entry);

/** The whole sprites of a monster: the picture of every subclass of the
 *  monster (the monster and its equipment) and every bank of the palette of
 *  the monster.  The pictures are in the pack of the PNGs.
 *
 *  The engine of 1994 drew the monster and then the equipment of every
 *  slot of it over the monster.  The pack holds the picture of the whole
 *  sprite, and the keys of the equipment are here: the key of a subclass
 *  is the list of the groups of the equipment, in the order they are drawn
 *  over the monster. */
struct MonsterEntry {
	uint8 groups = 0;
	uint8 poses = 0;
	uint8 banks = 0;
	std::vector<std::vector<uint8> > sequences;
};

/** The table of the frames of an animation. */
struct AnimationEntry {
	uint32 frames = 0;
	uint16 width = 0;
	uint16 height = 0;
	int16 xAdd = 0;
	int16 yAdd = 0;
	uint16 flags = 0;
	uint16 deltaBufferSize = 0;
};

/** The composite of a scene: the background of the scene with the
 *  animation of it over it.  The picture of the composite is in the pack
 *  of the PNGs, and it is the size of the picture of the background. */
struct SceneEntry {
	/** The name of the composite in the pack. */
	std::string member;

	/** The place of the animation inside the picture of the background. */
	int ax = 0;
	int ay = 0;

	/** The size of the animation. */
	uint16 width = 0;
	uint16 height = 0;

	/** The place of the picture of the background on the screen. */
	int canvasX = 0;
	int canvasY = 0;

	/** The size of the picture of the background. */
	uint16 canvasWidth = 0;
	uint16 canvasHeight = 0;
};

/**
 * The index of the graphics of the port: the tables of the shapes, the
 * tables of the frames of the animations and the palettes of the members
 * that carry one.
 *
 * There is one index in a run: the tables are read once, when the engine is
 * set up.
 */
class GraphicsIndex {
public:
	/** The index of the run. */
	static GraphicsIndex &instance();

	/**
	 * Read the index of the graphics.
	 *
	 * @param root   the root of the assets of the game
	 * @param error  the reason of the failure, when there is one
	 * @return true when the index was read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the tables of the graphics. */
	bool loaded() const { return _loaded; }

	/** The table of the shapes of a member, null when the member is not in
	 *  the index. */
	const std::vector<ShapeEntry> *shapes(const std::string &member,
	                                       const std::string &pak = "") const;

	/** The table of the frames of an animation, null when the member is not
	 *  in the index. */
	const AnimationEntry *animation(const std::string &member,
	                                const std::string &pak = "") const;

	/** The whole sprites of a monster, null when the member is not a
	 *  monster. */
	const MonsterEntry *monster(const std::string &member) const;

	/** The palette of a member that carries one, in the bytes of the file of
	 *  the original game.  Null when the member carries no palette. */
	const std::vector<uint8_t> *palette(const std::string &member,
	                                     const std::string &pak = "") const;

	/** The composite of the scene of the animation: the background of the
	 *  scene, the movie of it and the place of it on the screen.  Null
	 *  when the scripts of the game play the animation without such a
	 *  background. */
	const SceneEntry *scene(const std::string &background,
	                         const std::string &member,
	                         int x, int y) const;

private:
	bool _loaded = false;
	std::map<std::string, std::vector<ShapeEntry> > _shapes;
	std::map<std::string, AnimationEntry> _animations;
	std::map<std::string, MonsterEntry> _monsters;
	std::map<std::string, std::vector<uint8_t> > _palettes;
	std::map<std::string, SceneEntry> _scenes;
};

} // namespace lol

#endif // LOLCORE_GRAPHICS_INDEX_H
