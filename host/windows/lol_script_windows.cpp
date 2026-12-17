/*
 * lolcore — a recorded input: the playthrough as a text file.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "lol_script_windows.h"
#include "lol_host_windows.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <sstream>

namespace lol {

namespace {

/** The text of a line without its comment and without its spaces. */
std::string cleanLine(const std::string &line) {
	std::string out;
	for (size_t i = 0; i < line.size(); ++i) {
		if (line[i] == '#')
			break;
		if (line[i] == '\t' || line[i] == '\r')
			continue;
		out += line[i];
	}
	// The spaces around the words are not important.
	std::string trimmed;
	size_t start = out.find_first_not_of(' ');
	if (start != std::string::npos) {
		size_t end = out.find_last_not_of(' ');
		trimmed = out.substr(start, end - start + 1);
	}
	return trimmed;
}

} // namespace

bool InputScript::load(const std::string &path, std::string &error) {
	// The script is read through the file of the host's own world: the
	// path is a UTF-8 string of the command line, and the Win32 file
	// calls take wide characters. The whole file is read first, the way
	// the getline of the Linux host reads it line by line.
	FILE *file = _wfopen(utf8ToWide(path).c_str(), L"rb");
	if (!file) {
		error = "cannot open the script";
		return false;
	}
	std::string content;
	{
		char buf[4096];
		size_t got;
		while ((got = fread(buf, 1, sizeof(buf), file)) > 0)
			content.append(buf, got);
	}
	fclose(file);
	_path = path;

	int lineNumber = 0;
	uint32_t iteration = 0;
	size_t pos = 0;
	while (pos <= content.size()) {
		size_t end = content.find('\n', pos);
		const std::string raw = content.substr(pos, end == std::string::npos ? std::string::npos : end - pos);
		pos = end == std::string::npos ? content.size() + 1 : end + 1;
		// The file ends with a line of its own: there is no last empty line.
		if (pos > content.size() && raw.empty())
			break;
		lineNumber++;
		const std::string text = cleanLine(raw);
		if (text.empty())
			continue;

		std::istringstream parts(text);
		std::string word;
		parts >> word;

		if (word == "wait") {
			int count = 0;
			if (!(parts >> count) || count < 0) {
				error = "the wait needs a number of iterations";
				return false;
			}
			iteration += (uint32_t)count;
			continue;
		}

		TimedEvent timed;
		timed.iteration = iteration;

		if (word == "mouse") {
			std::string what;
			parts >> what;
			if (what == "move") {
				int x = 0, y = 0;
				if (!(parts >> x >> y)) {
					error = "the mouse move needs two coordinates";
					return false;
				}
				timed.event.type = kEventMouseMove;
				timed.event.mouse.x = x;
				timed.event.mouse.y = y;
				timed.movesMouse = true;
				timed.mouseX = x;
				timed.mouseY = y;
				_mouseX = x;
				_mouseY = y;
			} else if (what == "down") {
				timed.event.type = kEventMouseDown;
				// The click happens where the mouse is: the game reads
				// the place of the event, not the place of the last
				// move.
				timed.event.mouse.x = _mouseX;
				timed.event.mouse.y = _mouseY;
			} else if (what == "up") {
				timed.event.type = kEventMouseUp;
				timed.event.mouse.x = _mouseX;
				timed.event.mouse.y = _mouseY;
			} else {
				error = "the mouse takes move, down or up";
				return false;
			}
		} else if (word == "key") {
			int code = 0;
			if (!(parts >> code)) {
				error = "the key needs a code";
				return false;
			}
			timed.event.type = kEventKeyDown;
			timed.event.kbd.keycode = (KeyCode)code;
			timed.event.kbd.ascii = (code < 128) ? (uint16_t)code : 0;
		} else {
			error = "unknown event";
			return false;
		}

		_events.push_back(timed);
		if (iteration > _lastIteration)
			_lastIteration = iteration;
	}

	if (_events.empty()) {
		error = "the script has no events";
		return false;
	}
	return true;
}

void InputScript::advance(uint32_t iteration, WindowsHost &host) {
	while (_next < _events.size() && _events[_next].iteration <= iteration) {
		const TimedEvent &timed = _events[_next++];
		if (timed.movesMouse)
			host.warpMouse(timed.mouseX, timed.mouseY);
		// The key of a script is a press and a release: the game only
		// needs the press, but the host keeps both.
		if (timed.event.type == kEventKeyDown) {
			host.pushKeyEvent(timed.event);
			Event up = timed.event;
			up.type = kEventKeyUp;
			host.pushEvent(up);
		} else {
			host.pushEvent(timed.event);
		}
	}
}

} // namespace lol