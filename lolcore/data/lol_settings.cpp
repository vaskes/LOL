/*
 * lolcore — the settings and the save files.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_settings.h"

#include "platform/lol_container.h"

#include <map>
#include <string>

namespace lol {

namespace {

/** The defaults the game registered. */
std::map<std::string, std::string> &defaults() {
	static std::map<std::string, std::string> map;
	return map;
}

std::string lookup(const char *name) {
	Host *host = getHost();
	std::string value;
	if (host && host->getSetting(name, value))
		return value;

	auto it = defaults().find(name);
	if (it != defaults().end())
		return it->second;

	return std::string();
}

} // end of anonymous namespace

String Settings::get(const char *name) {
	return String(lookup(name));
}

int Settings::getInt(const char *name) {
	const std::string value = lookup(name);
	if (value.empty())
		return 0;
	return atoi(value.c_str());
}

bool Settings::getBool(const char *name) {
	const std::string value = lookup(name);
	if (value.empty())
		return false;
	return value == "1" || value == "true" || value == "yes";
}

bool Settings::hasKey(const char *name) {
	Host *host = getHost();
	if (host && host->hasSetting(name))
		return true;
	return defaults().find(name) != defaults().end();
}

void Settings::set(const char *name, const String &value) {
	Host *host = getHost();
	if (host)
		host->setSetting(name, value.str());
}

void Settings::setInt(const char *name, int value) {
	set(name, String::format("%d", value));
}

void Settings::setBool(const char *name, bool value) {
	set(name, String(value ? "1" : "0"));
}

String Settings::getPath(const char *name) {
	return get(name);
}

void Settings::registerDefault(const char *name, const String &value) {
	defaults()[name] = value.str();
}

void Settings::registerDefault(const char *name, int value) {
	defaults()[name] = String::format("%d", value).str();
}

void Settings::registerDefault(const char *name, bool value) {
	defaults()[name] = value ? "1" : "0";
}

OutSaveFile::~OutSaveFile() {
	delete _wrapped;
}

uint32_t OutSaveFile::write(const void *data, uint32_t size) {
	return _wrapped ? _wrapped->write(data, size) : 0;
}

uint32_t OutSaveFile::pos() const {
	return _wrapped ? _wrapped->pos() : 0;
}

bool OutSaveFile::err() const {
	return _wrapped ? _wrapped->err() : true;
}

void OutSaveFile::finalize() {
	if (_wrapped)
		_wrapped->finalize();
}

void Settings::flushToDisk() {
	// The host owns the settings; whether they are written out is the
	// host's business.  The Linux host writes them out: the settings of
	// the player live from one run of the game to the next one.
	Host *host = getHost();
	if (host)
		host->flushSettings();
}

} // namespace lol
