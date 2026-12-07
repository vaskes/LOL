/*
 * lolcore — the settings and the save files.
 *
 * The framework's ConfigManager is the launcher's configuration store: a
 * domain per game, a key per setting, defaults, a file on disk. The game
 * reads about twenty settings and writes a few of them.
 *
 * Ours is the same idea without the machinery: the host owns the settings,
 * the game reads and writes them by name.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_SETTINGS_H
#define LOLCORE_SETTINGS_H

#include "host/lol_host.h"
#include "platform/lol_base_types.h"
#include "platform/lol_container.h"
#include "platform/lol_stream.h"
#include "platform/lol_string.h"
#include "platform/lol_types.h"

namespace lol {

/**
 * The settings of the running game.
 *
 * The game reads them through the free functions below, which go to the
 * host.
 */
class Settings {
public:
	/** The value of a setting, or an empty string when it is not set. */
	static String get(const char *name);

	/** The value of a setting as an integer. */
	static int getInt(const char *name);

	/** The value of a setting as a boolean. */
	static bool getBool(const char *name);

	/** True when the setting exists. */
	static bool hasKey(const char *name);

	/** Store a setting. */
	static void set(const char *name, const String &value);

	/** Store an integer setting. */
	static void setInt(const char *name, int value);

	/** Store a boolean setting. */
	static void setBool(const char *name, bool value);

	/** The game path: the directory that holds the assets. */
	static String getPath(const char *name);

	/** The default value of a setting, used when it is not set. */
	static void registerDefault(const char *name, const String &value);

	/** The default value of an integer setting. */
	static void registerDefault(const char *name, int value);

	/** The default value of a boolean setting. */
	static void registerDefault(const char *name, bool value);

	/** Write the settings out. The host decides whether that means
	 *  anything at all. */
	static void flushToDisk();
};

/**
 * A save file that is being read.
 *
 * The game reads its save files through this: the header, the screenshot
 * and the state. The file is a stream: the game reads the header from
 * it, then the screenshot, then the state.
 */
typedef ReadStream InSaveFile;

/**
 * A save file that is being written.
 *
 * It writes through the stream the save file manager handed out, and it
 * owns that stream: deleting the save file closes it.
 */
class OutSaveFile : public WriteStream {
public:
	explicit OutSaveFile(WriteStream *wrapped) : _wrapped(wrapped) {}
	~OutSaveFile() override;

	uint32_t write(const void *data, uint32_t size) override;
	uint32_t pos() const override;
	bool err() const override;
	void finalize() override;

private:
	WriteStream *_wrapped;
};

} // namespace lol

#endif // LOLCORE_SETTINGS_H
