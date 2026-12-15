/*
 * lolcore — our own callbacks, smart pointers and small utilities.
 *
 * The game uses the framework's Functor family for its callbacks (a button
 * click, a timer tick, an opcode handler) and the smart pointer family for
 * the members of an archive. The standard library covers both.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_UTIL_H
#define LOLCORE_UTIL_H

#include "platform/lol_string.h"
#include "platform/lol_types.h"

#include <algorithm>
#include <functional>
#include <memory>

namespace lol {

/**
 * A callback that takes one argument and returns a result.
 *
 * The callback can be empty: the game asks its callbacks whether they
 * are there before it calls them.
 */
template<class Arg, class Result>
class Functor1 : public std::function<Result(Arg)> {
public:
	using BaseType = std::function<Result(Arg)>;

	Functor1() = default;
	Functor1(const BaseType &fn) : BaseType(fn) {}
	Functor1(const Functor1 &fn) = default;
	Functor1 &operator=(const Functor1 &fn) = default;

	/** The callback of a lambda or of any other callable. */
	template<class F>
	Functor1(F fn) : BaseType(fn) {}

	/** The callback of a lambda or of any other callable. */
	template<class F>
	Functor1 &operator=(F fn) {
		BaseType::operator=(fn);
		return *this;
	}

	/** True when the callback is there. */
	bool isValid() const { return static_cast<bool>(*this); }
};

/**
 * A callback that takes two arguments and returns a result.
 */
template<class Arg1, class Arg2, class Result>
class Functor2 : public std::function<Result(Arg1, Arg2)> {
public:
	using BaseType = std::function<Result(Arg1, Arg2)>;

	Functor2() = default;
	Functor2(const BaseType &fn) : BaseType(fn) {}
	Functor2(const Functor2 &fn) = default;
	Functor2 &operator=(const Functor2 &fn) = default;

	/** The callback of a lambda or of any other callable. */
	template<class F>
	Functor2(F fn) : BaseType(fn) {}

	/** The callback of a lambda or of any other callable. */
	template<class F>
	Functor2 &operator=(F fn) {
		BaseType::operator=(fn);
		return *this;
	}

	/** True when the callback is there. */
	bool isValid() const { return static_cast<bool>(*this); }
};

/**
 * A callback that takes no arguments and returns a result.
 */
template<class Result>
class Functor0 : public std::function<Result()> {
public:
	using BaseType = std::function<Result()>;

	Functor0() = default;
	Functor0(const BaseType &fn) : BaseType(fn) {}
	Functor0(const Functor0 &fn) = default;
	Functor0 &operator=(const Functor0 &fn) = default;

	/** The callback of a lambda or of any other callable. */
	template<class F>
	Functor0(F fn) : BaseType(fn) {}

	/** The callback of a lambda or of any other callable. */
	template<class F>
	Functor0 &operator=(F fn) {
		BaseType::operator=(fn);
		return *this;
	}

	/** True when the callback is there. */
	bool isValid() const { return static_cast<bool>(*this); }
};

/**
 * The standard algorithms the game calls by name.
 *
 * The game code calls find() and find_if() the way it called them when
 * the framework put them in scope for every file.
 */
using std::find;
using std::find_if;
using std::for_each;
using std::sort;

/** A shared pointer. */
template<class T>
using SharedPtr = std::shared_ptr<T>;

/** An owning pointer. */
template<class T>
using ScopedPtr = std::unique_ptr<T>;

/** A weak pointer. */
template<class T>
using WeakPtr = std::weak_ptr<T>;

/**
 * A callback bound to a member function of an object.
 *
 * The game uses this for its timers and its button callbacks. The object is
 * held by a raw pointer: the game owns it and outlives the callback.
 */
template<class Arg, class Result, class Object>
class Functor1Mem : public Functor1<Arg, Result> {
public:
	using FuncType = Result (Object::*)(Arg);

	Functor1Mem(Object *obj, FuncType fn) {
		// The functor of a null function pointer is empty: the call of it
		// is not a call of a null pointer of a member (the report of the
		// operator of the 15th of December: the table of the opcodes of
		// the TIM holds the unimplemented opcodes as the functors of a
		// null pointer, and the opcode 0x02 of VICTOR4.TIM killed the
		// game where the check of isValid() let it through).
		if (!fn)
			return;
		*static_cast<Functor1<Arg, Result> *>(this) =
			[obj, fn](Arg a) -> Result { return (obj->*fn)(a); };
	}
};

/** A callback bound to a member function of an object, with two arguments. */
template<class Arg1, class Arg2, class Result, class Object>
class Functor2Mem : public Functor2<Arg1, Arg2, Result> {
public:
	using FuncType = Result (Object::*)(Arg1, Arg2);

	Functor2Mem(Object *obj, FuncType fn) {
		// The functor of a null function pointer is empty (see Functor1Mem).
		if (!fn)
			return;
		*static_cast<Functor2<Arg1, Arg2, Result> *>(this) =
			[obj, fn](Arg1 a, Arg2 b) -> Result { return (obj->*fn)(a, b); };
	}
};

/** A callback bound to a member function of an object, with no arguments. */
template<class Result, class Object>
class Functor0Mem : public Functor0<Result> {
public:
	using FuncType = Result (Object::*)();

	Functor0Mem(Object *obj, FuncType fn) {
		// The functor of a null function pointer is empty (see Functor1Mem).
		if (!fn)
			return;
		*static_cast<Functor0<Result> *>(this) =
			[obj, fn]() -> Result { return (obj->*fn)(); };
	}
};

// ---------------------------------------------------------------------------
// Utilities
// ---------------------------------------------------------------------------

/**
 * The name of a chunk id.
 *
 * The id is four characters; the name is those characters in order.
 * The name of a chunk that is not four characters is its own id in
 * hexadecimal.
 */
String tag2str(uint32 tag);

/** The version of the game this project plays. */
const char *version();

/** The minimum of two values. */
template<class T>
constexpr T minValue(T a, T b) { return a < b ? a : b; }

/** The maximum of two values. */
template<class T>
constexpr T maxValue(T a, T b) { return a > b ? a : b; }

/**
 * Log a message. The game logs through this; the host decides where the
 * output goes.
 */
void logInfo(const char *fmt, ...) __attribute__((format(printf, 1, 2)));

/**
 * A place where the log of the game can be watched.
 *
 * The host sets it when it wants to know what the game is doing: the
 * journal of the playthrough is built out of these lines.
 */
using LogSink = void (*)(const char *line);

/** Watch the log of the game. Null (the default) means nobody watches. */
void setLogSink(LogSink sink);

/**
 * Log a message on a debug channel.
 *
 * The game names the channel with the level constants of the engine
 * (kDebugLevelScriptFuncs and the like); the number itself only says
 * which channel the message belongs to.
 *
 * @param level    how important the message is
 * @param channel  the channel the message belongs to
 */
void debugC(int level, uint32_t channel, const char *fmt, ...)
	__attribute__((format(printf, 3, 4)));

/**
 * Log a message at a level.
 */
void debug(int level, const char *fmt, ...) __attribute__((format(printf, 2, 3)));

/**
 * The game's debug console.
 *
 * The game code calls error() and warning() the way the framework's debug
 * channels did. These are our own.
 */
void warning(const char *fmt, ...) __attribute__((format(printf, 1, 2)));

/** Report an error. */
void error(const char *fmt, ...) __attribute__((format(printf, 1, 2)));

/** Log a warning. */
void logWarning(const char *fmt, ...) __attribute__((format(printf, 1, 2)));

/** Log an error. */
void logError(const char *fmt, ...) __attribute__((format(printf, 1, 2)));

} // namespace lol

#endif // LOLCORE_UTIL_H
