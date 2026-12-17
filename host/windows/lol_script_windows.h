/*
 * lolcore — a recorded input: the playthrough as a text file.
 *
 * The file holds one event per line:
 *
 *   mouse move X Y   the mouse goes to this place of the window
 *   mouse down       the left button goes down
 *   mouse up         the left button comes up
 *   key CODE         the key goes down and up (the code of the game)
 *   wait N           pause for N iterations of the engine
 *
 * Comments start with '#'. The pause is in iterations of the engine and
 * not in seconds: the game runs on its own clock, and only the count of
 * the iterations makes a playthrough reproducible. The counter of the
 * frames would not do: while the game waits for the player it draws
 * nothing, and that counter stands still.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_HOST_WINDOWS_SCRIPT_H
#define LOLCORE_HOST_WINDOWS_SCRIPT_H

#include "host/lol_host.h"

#include <string>
#include <vector>

namespace lol {

class WindowsHost;

/**
 * A recorded input, ready to be played.
 *
 * The script becomes a list of events, each with the frame it belongs
 * to. The host plays them: at every frame the events of that frame go
 * into the queue of the game.
 */
class InputScript {
public:
	/** Read the script from a file. False with the reason when it cannot. */
	bool load(const std::string &path, std::string &error);

	/** The events that are due at this frame go into the queue of the host. */
	void advance(uint32_t frame, WindowsHost &host);

	/** The number of the events of the script. */
	size_t eventCount() const { return _events.size(); }

	/** The iteration of the last event of the script. */
	uint32_t lastIteration() const { return _lastIteration; }

	/** The name of the script. */
	const std::string &path() const { return _path; }

private:
	struct TimedEvent {
		uint32_t iteration = 0;
		Event event;
		bool movesMouse = false;
		int mouseX = 0;
		int mouseY = 0;
	};

	std::vector<TimedEvent> _events;
	size_t _next = 0;
	uint32_t _lastIteration = 0;
	std::string _path;

	/** The place of the mouse at the moment of the script. */
	int _mouseX = 0;
	int _mouseY = 0;
};

} // namespace lol

#endif // LOLCORE_HOST_WINDOWS_SCRIPT_H