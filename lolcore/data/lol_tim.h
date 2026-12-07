/*
 * lolcore — the data of the cinematics of the port.
 *
 * The cinematics of the game (the files TIM) are not read out of the
 * original game any more: the runtime reads the chains of the instructions
 * and the strings out of the file port/data/tim.json, and builds the table
 * of the words and the table of the strings out of them.
 *
 * The cinematic of 1994 is an IFF file with two chunks inside: the code
 * (AVTL, a table of 16 bit words) and the strings (TEXT, a table of the
 * offsets of the strings).  The data of the port holds the instructions
 * of every function of the cinematic and the strings of the file, and the
 * cinematic runs exactly as it ran with the file of 1994.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_TIM_H
#define LOLCORE_TIM_H

#include "platform/lol_base_types.h"

#include <map>
#include <string>
#include <vector>

namespace lol {

/**
 * One instruction of a cinematic: the opcode, the flag, the delay in ticks
 * and the parameters of the instruction.
 */
struct TimInstruction {
	/** The opcode of the instruction (the lower byte of the word). */
	uint8 op = 0;

	/** The flag of the instruction (the higher byte of the word). */
	uint8 flags = 0;

	/** The delay of the instruction, in ticks of the game. */
	uint16 delay = 0;

	/** The parameters of the instruction. */
	std::vector<uint16> params;
};

/**
 * One cinematic of the game: the strings of the file and the chain of the
 * instructions of every function of the cinematic.
 */
struct TimData {
	/** The name of the member of the game, in upper case. */
	std::string name;

	/** The number of the functions of the cinematic. */
	uint32 functions = 0;

	/** The strings of the file (the names of the files of the cinematic:
	 *  the palettes, the scenes, the overlays and the bitmaps). */
	std::vector<std::string> strings;

	/** The chain of the instructions of every function. */
	std::vector<std::vector<TimInstruction> > chains;
};

/**
 * The data of the cinematics of the port.
 *
 * There is one index in a run: the file of the JSON is read once, when the
 * engine is set up.
 */
class TimIndex {
public:
	/** The index of the run. */
	static TimIndex &instance();

	/**
	 * Read the data of the cinematics.
	 *
	 * @param root   the root of the assets of the game
	 * @param error  the reason of the failure, when there is one
	 * @return true when the data was read
	 */
	bool load(const std::string &root, std::string *error = nullptr);

	/** True when the index holds the cinematics of the port. */
	bool loaded() const { return _loaded; }

	/**
	 * The cinematic of a member of the game, null when the member is not
	 * a cinematic of the port.
	 */
	const TimData *tim(const std::string &name) const;

private:
	/** The cinematics of the port, by the name of the member. */
	std::map<std::string, TimData> _tims;

	/** True when the cinematics were read. */
	bool _loaded = false;
};

} // namespace lol

#endif // LOLCORE_TIM_H
