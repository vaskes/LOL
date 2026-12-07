/*
 * lolcore — our own path type, error type, language enum and geometry.
 *
 * Small value types the game code uses. Each one replaces a ScummVM
 * framework type with the same job, written for this project only.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_TYPES_H
#define LOLCORE_TYPES_H

#include "platform/lol_base_types.h"
#include "platform/lol_string.h"

#include <cstdint>
#include <functional>
#include <string>

namespace lol {

// ---------------------------------------------------------------------------
// Path
// ---------------------------------------------------------------------------

/**
 * An asset path.
 *
 * The game's asset names are flat: "GENERAL.PAK", "ENG/GENERAL.PAK",
 * "LEVEL01.SHP". The only separator that matters is '/', so the path is a
 * string with the handful of operations the game performs on it.
 */
class Path {
public:
	/** The separator of the paths of this system. */
	static constexpr char kNativeSeparator = '/';

	/** No separator at all: the name is used as it is. */
	static constexpr char kNoSeparator = '\0';

	Path() = default;
	Path(const char *str) : _str(str ? str : "") {}
	Path(const String &str) : _str(str) {}

	/**
	 * A path built from a string and a separator.
	 *
	 * The separator of the path is the one of the system, unless the
	 * path is told to keep the string as it is.
	 */
	Path(const String &str, char separator) : _str(str) {
		if (separator != kNoSeparator)
			_rewriteSeparator(separator);
	}

	const char *c_str() const { return _str.c_str(); }
	String toString(char separator = kNativeSeparator) const;
	const String &str() const { return _str; }

	bool empty() const { return _str.empty(); }
	void clear() { _str.clear(); }

	void set(const char *str) { _str = str ? str : ""; }

	/** Put the separator of the path in place of every other separator. */
	void _rewriteSeparator(char separator);

	/** Append a component, with a separator between them. */
	void appendInPlace(const Path &other);
	void appendInPlace(const String &other);

	/**
	 * Put a name after the path, without a separator between them.
	 *
	 * This is the way a file name is completed: the extension goes
	 * straight after the name of the file.
	 */
	void appendNameInPlace(const String &other);

	/** Join two paths. */
	void joinInPlace(const Path &other);

	/** The join of two paths, as a new path. */
	Path join(const Path &other) const;

	/**
	 * The path with a component appended to it.
	 *
	 * The path is left alone; the result is a new path.
	 */
	Path append(const String &other) const {
		Path result = *this;
		result.appendInPlace(other);
		return result;
	}

	/** The last component of the path, e.g. "GENERAL.PAK". */
	String baseName() const;

	/** The path without its last component. */
	Path getParent() const;

	bool equals(const Path &other) const { return _str == other._str; }
	bool equalsIgnoreCase(const Path &other) const;

	void toUppercase() { _str.toUppercase(); }
	void toLowercase() { _str.toLowercase(); }

	bool operator==(const Path &other) const { return _str == other._str; }
	bool operator!=(const Path &other) const { return _str != other._str; }

	/** The hash of a path, ignoring the case of its letters. */
	struct IgnoreCase_Hash {
		size_t operator()(const Path &path) const {
			String lower = path.str();
			lower.toLowercase();
			return std::hash<std::string>()(lower.str());
		}
	};

	/** The equality of two paths, ignoring the case of their letters. */
	struct IgnoreCase_EqualTo {
		bool operator()(const Path &a, const Path &b) const {
			return a.equalsIgnoreCase(b);
		}
	};

private:
	String _str;
};

// ---------------------------------------------------------------------------
// Error
// ---------------------------------------------------------------------------

/** The error codes the core uses. */
enum ErrorCode {
	kNoError = 0,
	kUnknownError = -1,
	kInvalidArgument = -2,
	kOutOfMemory = -3,
	kFileNotFound = -4,
	kReadError = -5,
	kWriteError = -6,
	kUnsupported = -7
};

/**
 * The result of an operation: a code and, when it failed, a description.
 * The game code checks the code and prints the description.
 */
class Error {
public:
	Error() = default;
	Error(ErrorCode code) : _code(code) {}
	Error(ErrorCode code, const String &message) : _code(code), _message(message) {}

	ErrorCode getCode() const { return _code; }
	const String &getDesc() const { return _message; }

	bool isOk() const { return _code == kNoError; }
	explicit operator bool() const { return _code == kNoError; }

private:
	ErrorCode _code = kNoError;
	String _message;
};

// ---------------------------------------------------------------------------
// Language
// ---------------------------------------------------------------------------

/**
 * The languages Lands of Lore shipped in.
 *
 * The game uses the language to pick the asset layer and to switch a few
 * behaviours (the Japanese build skips the character name in save
 * descriptions, the Chinese build uses a different font).
 */
enum Language {
	kLanguageEnglish = 0,
	kLanguageFrench,
	kLanguageGerman,
	kLanguageJapanese,
	kLanguageChineseTraditional,
	kLanguageChineseSimplified,
	kLanguageKorean,
	kLanguageRussian,
	kLanguageSpanish,
	kLanguageItalian,
	kLanguageHebrew,
	kLanguageCzech,
	kLanguagePolish,
	kLanguageInvalid = -1
};

/** The two-letter code of a language, e.g. "en". */
const char *getLanguageCode(Language lang);

/** The language of a two-letter code. */
Language parseLanguage(const char *code);

/** The language of a name that the settings gave. */
Language parseLanguage(const String &code);

// ---------------------------------------------------------------------------
// The running game
// ---------------------------------------------------------------------------

/**
 * Which game is running.
 *
 * The engine was shared by six games. LoL is one of them, and the code
 * that is common to all of them still asks which game it is running.
 */
enum GameId {
	kGameKyra1 = 0,
	kGameKyra2 = 1,
	kGameKyra3 = 2,
	kGameLol = 4,
	kGameEob1 = 5,
	kGameEob2 = 6
};

/**
 * The platform a build targets.
 *
 * LoL shipped as a DOS title and a Mac title. The platform decides which
 * static resources are loaded and how the text is encoded.
 */
enum PlatformId {
	kPlatformDos = 0,
	kPlatformAmiga,
	kPlatformFMTowns,
	kPlatformPC98,
	kPlatformSegaCD,
	kPlatformMacintosh
};

/** How the screen is rendered. */
enum RenderMode {
	kRenderDefault = 0,
	kRenderVGA,
	kRenderCGA,
	kRenderEGA
};

/** The colour mode the engine does not support. */
const int kUnsupportedColorMode = -1;

/**
 * The render mode of a name.
 *
 * The game stores the render mode as a name in its settings, so the name
 * is turned back into the mode when the game starts.
 */
RenderMode parseRenderMode(const char *name);

/** The render mode of a name that the settings gave. */
RenderMode parseRenderMode(const String &name);

/**
 * The flags that describe the running game.
 */
struct GameFlags {
	/** Which game is running. */
	GameId gameID = kGameLol;

	/** The language of the game. */
	Language lang = kLanguageEnglish;

	/** The second language of the Chinese editions. */
	Language extraLang = kLanguageInvalid;

	/** The language a fan translation replaced. */
	Language fanLang = kLanguageInvalid;

	/** The language a fan translation replaced it with. */
	Language replacedLang = kLanguageInvalid;

	/** The platform the game runs on. */
	PlatformId platform = kPlatformDos;

	bool isTalkie = false;
	bool isDemo = false;
	bool useAltShapeHeader = false;
	bool isOldFloppy = false;
	bool useHiRes = false;
	bool use16ColorMode = false;
	bool useHiColorMode = false;
	bool useDigSound = false;
	bool useInstallerPackage = false;
};

// ---------------------------------------------------------------------------
// Geometry
// ---------------------------------------------------------------------------

/** A point in the 320x200 game space. */
struct Point {
	int x = 0;
	int y = 0;

	Point() = default;
	Point(int xx, int yy) : x(xx), y(yy) {}

	bool operator==(const Point &o) const { return x == o.x && y == o.y; }
	bool operator!=(const Point &o) const { return !(*this == o); }
};

/** A rectangle in the 320x200 game space. */
struct Rect {
	int left = 0;
	int top = 0;
	int right = 0;
	int bottom = 0;

	Rect() = default;
	Rect(int l, int t, int r, int b) : left(l), top(t), right(r), bottom(b) {}

	int width() const { return right - left; }
	int height() const { return bottom - top; }
	bool empty() const { return right <= left || bottom <= top; }

	/** True when the rectangle holds no area. */
	bool isEmpty() const { return empty(); }

	/**
	 * Clip the rectangle to the given size.
	 *
	 * The rectangle is cut to the bounds and stays empty when it lies
	 * outside of them.
	 */
	void clip(int w, int h) {
		if (right > w)
			right = w;
		if (bottom > h)
			bottom = h;
		if (left < 0)
			left = 0;
		if (top < 0)
			top = 0;
		if (right < left)
			right = left;
		if (bottom < top)
			bottom = top;
	}
	bool contains(int x, int y) const { return x >= left && x < right && y >= top && y < bottom; }
	bool contains(const Point &p) const { return contains(p.x, p.y); }

	/** True when this rectangle lies inside the other one. */
	bool contains(const Rect &other) const {
		return other.left >= left && other.right <= right &&
		       other.top >= top && other.bottom <= bottom;
	}
};

// ---------------------------------------------------------------------------
// Random
// ---------------------------------------------------------------------------

/**
 * The random number generator.
 *
 * The game draws random numbers for gameplay (damage, encounters) and for
 * cosmetic effects. The generator is a xorshift over a 32-bit seed, the same
 * construction the game was written against, so the number sequence a given
 * seed produces is unchanged.
 */
class Random {
public:
	explicit Random(uint32_t seed = 0) { setSeed(seed); }

	/**
	 * The randomness of a name.
	 *
	 * The seed is built out of the name, so the same name always gives
	 * the same sequence.
	 */
	explicit Random(const char *name) { setSeed(seedOf(name)); }

	void setSeed(uint32_t seed) {
		if (seed == 0)
			seed++;
		_seed = seed;
	}

	uint32_t getSeed() const { return _seed; }

	/**
	 * A number in [0, max]. When max is the full 32-bit range, the
	 * scrambled seed is returned directly.
	 */
	uint32_t getRandomNumber(uint32_t max) {
		scrambleSeed();
		if (max == UINT32_MAX)
			return _seed * 0xDEADBF03u;
		return (_seed * 0xDEADBF03u) % (max + 1);
	}

	/** The seed of a name. */
	static uint32_t seedOf(const char *name) {
		uint32_t seed = 0;

		if (name) {
			for (const char *p = name; *p; ++p)
				seed = seed * 31u + (uint32_t)(unsigned char)*p;
		}

		return seed;
	}

	/** One bit of randomness. */
	uint32_t getRandomBit() {
		return getRandomNumber(1);
	}

	/** A number in [min, max]. */
	uint32_t getRandomNumberRng(uint32_t min, uint32_t max) {
		return getRandomNumber(max - min) + min;
	}

private:
	void scrambleSeed() {
		_seed ^= _seed >> 13;
		_seed ^= _seed << 21;
		_seed ^= _seed >> 11;
	}

	uint32_t _seed = 0;
};

} // namespace lol

#endif // LOLCORE_TYPES_H
