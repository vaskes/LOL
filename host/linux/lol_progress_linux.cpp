/*
 * lolcore — the journal of the playthrough.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "lol_progress_linux.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <sstream>

namespace lol {

namespace {

/**
 * The numbers at the end of a line of the log of the game.
 *
 * The game writes its script functions like this:
 *
 *   LoLEngine::olol_setGameFlag(0x55f0e1c2d4c0) (12, 1)
 *
 * so the numbers are the ones between the last pair of brackets.
 */
bool trailingNumbers(const char *line, std::vector<long> &out) {
	const char *open = strrchr(line, '(');
	if (!open)
		return false;
	const char *close = strrchr(open, ')');
	if (!close || close < open)
		return false;

	std::string body(open + 1, close - open - 1);
	out.clear();
	size_t start = 0;
	while (start < body.size()) {
		size_t end = body.find(',', start);
		std::string part = body.substr(start, end == std::string::npos ? std::string::npos : end - start);
		// Trim the spaces.
		size_t first = part.find_first_not_of(' ');
		if (first != std::string::npos) {
			size_t last = part.find_last_not_of(' ');
			part = part.substr(first, last - first + 1);
			if (!part.empty()) {
				char *endptr = nullptr;
				long value = strtol(part.c_str(), &endptr, 0);
				if (endptr && *endptr == '\0')
					out.push_back(value);
			}
		}
		if (end == std::string::npos)
			break;
		start = end + 1;
	}
	return !out.empty();
}

/** The first word of the last group of brackets in a line of the log. */
bool firstWord(const char *line, std::string &out) {
	const char *open = strrchr(line, '(');
	if (!open)
		return false;
	const char *close = strrchr(open, ')');
	if (!close || close < open)
		return false;

	std::string body(open + 1, close - open - 1);
	size_t end = body.find(',');
	std::string word = (end == std::string::npos) ? body : body.substr(0, end);
	size_t first = word.find_first_not_of(' ');
	if (first == std::string::npos)
		return false;
	size_t last = word.find_last_not_of(' ');
	word = word.substr(first, last - first + 1);
	if (word.empty())
		return false;
	out = word;
	return true;
}

} // namespace

void ProgressTracker::onGameLine(const char *line, uint32_t iteration, uint32_t frame) {
	if (!line)
		return;

	std::vector<long> numbers;

	if (strstr(line, "olol_setGameFlag")) {
		if (trailingNumbers(line, numbers) && numbers.size() >= 2) {
			_flags++;
			_flagList.push_back(std::make_pair((uint32_t)numbers[0], (uint32_t)numbers[1]));
			char text[256];
			snprintf(text, sizeof(text), "flag %u = %u (%u flags set)",
			         (unsigned)numbers[0], (unsigned)numbers[1], _flags);
			addLine(text, iteration, frame);
		}
		return;
	}

	if (strstr(line, "olol_giveItem")) {
		_items++;
		char text[128];
		snprintf(text, sizeof(text), "item given (%u items)", _items);
		addLine(text, iteration, frame);
		return;
	}

	if (strstr(line, "olol_loadNewLevel")) {
		_levels++;
		if (trailingNumbers(line, numbers) && !numbers.empty())
			_level = (uint32_t)numbers[0];
		char text[128];
		snprintf(text, sizeof(text), "new level %u (%u levels)", _level, _levels);
		addLine(text, iteration, frame);
		return;
	}

	if (strstr(line, "olol_loadLevelGraphics")) {
		_levels++;
		std::string name;
		if (firstWord(line, name))
			_location = name;
		char text[512];
		snprintf(text, sizeof(text), "level loaded: %s (%u levels)", _location.c_str(), _levels);
		addLine(text, iteration, frame);
		return;
	}

	if (strstr(line, "olol_drawScene")) {
		_scenes++;
		if (trailingNumbers(line, numbers)) {
			_room = (uint32_t)numbers[0];
			char text[128];
			snprintf(text, sizeof(text), "scene %u drawn (%u scenes)", _room, _scenes);
			addLine(text, iteration, frame);
		}
		return;
	}
}

void ProgressTracker::addLine(const std::string &line, uint32_t iteration, uint32_t frame) {
	Line entry;
	entry.iteration = iteration;
	entry.frame = frame;
	entry.text = line;
	_lines.push_back(entry);
}

std::string ProgressTracker::lastLine() const {
	if (_lines.empty())
		return std::string();
	const Line &e = _lines.back();
	std::ostringstream out;
	out << "iteration " << e.iteration << " frame " << e.frame << ": " << e.text;
	return out.str();
}

std::string ProgressTracker::journal() const {
	std::ostringstream out;
	out << "the journal of the playthrough\n";
	out << "scenes drawn: " << _scenes << "\n";
	out << "items given: " << _items << "\n";
	out << "flags set: " << _flags << "\n";
	out << "levels loaded: " << _levels << "\n";
	out << "location: " << (_location.empty() ? "(none)" : _location) << "\n";
	out << "room: " << _room << "\n";
	out << "---\n";
	for (size_t i = 0; i < _lines.size(); ++i)
		out << "iteration " << _lines[i].iteration << " frame " << _lines[i].frame
		    << ": " << _lines[i].text << "\n";
	return out.str();
}

bool ProgressTracker::writeJournal(const std::string &path) const {
	FILE *f = fopen(path.c_str(), "wb");
	if (!f)
		return false;
	const std::string text = journal();
	fwrite(text.data(), 1, text.size(), f);
	fclose(f);
	return true;
}

} // namespace lol
