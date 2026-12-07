/*
 * lolcore — the base types.
 *
 * The game code was written against ScummVM's fixed-width integer
 * typedefs and its small helper macros. These are ours: the same names,
 * the same meaning, written for this project.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_BASE_TYPES_H
#define LOLCORE_BASE_TYPES_H

#include <cassert>
#include <cstddef>
#include <cstdint>

/** An unsigned 8-bit value. */
typedef uint8_t uint8;
/** An unsigned 16-bit value. */
typedef uint16_t uint16;
/** An unsigned 32-bit value. */
typedef uint32_t uint32;
/** An unsigned 64-bit value. */
typedef uint64_t uint64;

/** A signed 8-bit value. */
typedef int8_t int8;
/** A signed 16-bit value. */
typedef int16_t int16;
/** A signed 32-bit value. */
typedef int32_t int32;
/** A signed 64-bit value. */
typedef int64_t int64;

/** An unsigned value of the platform's natural width. */
typedef unsigned int uint;
/** A signed value of the platform's natural width. */
typedef int int32_t_signed;

/** An unsigned byte. */
typedef uint8 byte;

/** The number of elements of a C array. */
#define ARRAYSIZE(x) ((int)(sizeof(x) / sizeof(x[0])))

/** One past the last element of a C array. */
#define ARRAYEND(x) ((x) + ARRAYSIZE(x))

/** The smaller of two values. */
template<class T>
constexpr T MIN(T a, T b) { return (a < b) ? a : b; }

/** The larger of two values. */
template<class T>
constexpr T MAX(T a, T b) { return (a > b) ? a : b; }

/** A value clamped to a range. */
template<class T>
constexpr T CLIP(T v, T amin, T amax) {
	return (v < amin) ? amin : ((v > amax) ? amax : v);
}

/** The absolute value of a number. */
template<class T>
constexpr T ABS(T x) { return (x >= 0) ? x : -x; }

/** Swap two values. */
template<class T>
void SWAP(T &a, T &b) {
	T tmp = a;
	a = b;
	b = tmp;
}

/**
 * Turn a 32 bit word around: its bytes are put in the other order.
 *
 * The containers of the game were written on a machine of the other
 * endianness, so the game reads the offsets out of them the other way
 * round and has to turn them back.
 */
constexpr uint32 SWAP_BYTES_32(uint32 value) {
	return ((value & 0x000000FFu) << 24) |
	       ((value & 0x0000FF00u) << 8) |
	       ((value & 0x00FF0000u) >> 8) |
	       ((value & 0xFF000000u) >> 24);
}

/**
 * Whether a stream should be disposed of after it was used.
 *
 * The framework's DisposeAfterUse flag told the decoders whether to take
 * ownership of the byte stream they were given. Ours says the same thing
 * in one word.
 */
class DisposeAfterUse {
public:
	/** Whether the stream is disposed of after it was used. */
	enum Flag {
		NO = 0,
		YES = 1
	};
};

/** The seek origins, as in <cstdio>. */
enum SeekOrigin {
	kSeekSet = 0,
	kSeekCur = 1,
	kSeekEnd = 2
};

/**
 * The format-string check of a printf-like function.
 *
 * The game marks its printf-like functions with it, so the compiler
 * checks the arguments at the call sites. The numbers are the position
 * of the format string and the position of the first argument.
 */
#if defined(__GNUC__) || defined(__clang__)
#define GCC_PRINTF(fmtIndex, firstArg) __attribute__((format(printf, fmtIndex, firstArg)))
#else
#define GCC_PRINTF(fmtIndex, firstArg)
#endif

/**
 * The same check for the compilers that spell it differently.
 *
 * It is empty everywhere: the check itself is what GCC does.
 */
#define MSVC_PRINTF

/**
 * A value that must be used, marked so that the compiler warns.
 *
 * The framework used this on the functions whose result was the only way
 * to find out that something went wrong.
 */
#if defined(__GNUC__) || defined(__clang__)
#define WARN_UNUSED_RESULT __attribute__((warn_unused_result))
#else
#define WARN_UNUSED_RESULT
#endif

#endif // LOLCORE_BASE_TYPES_H
