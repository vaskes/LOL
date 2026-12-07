/*
 * lolcore — the IFF reader.
 *
 * The game's script and animation files are IFF files: a FORM chunk with
 * a type, holding sub-chunks with their own ids, sizes and payloads.
 *
 * ScummVM's Common::IFFParser is a general chunk navigator with support
 * for LIST, CAT and PROP nesting, alternative streams and pattern
 * matching. The game needs two things: walk the sub-chunks of the FORM
 * chunk, and read the payload of the current one.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_IFF_H
#define LOLCORE_IFF_H

#include "platform/lol_base_types.h"
#include "platform/lol_stream.h"

#include <functional>

namespace lol {

/** A chunk id: four characters, packed into a 32-bit value. */
typedef uint32 IFF_ID;

/** Build a chunk id from four characters. */
#define MKTAG(a, b, c, d) ((::lol::IFF_ID)(((uint32)(a) << 24) | ((uint32)(b) << 16) | \
	                                  ((uint32)(c) << 8) | (uint32)(d)))

/** The id of a FORM chunk. */
const IFF_ID ID_FORM = MKTAG('F', 'O', 'R', 'M');
/** The id of a LIST chunk. */
const IFF_ID ID_LIST = MKTAG('L', 'I', 'S', 'T');
/** The id of a text chunk. */
const IFF_ID ID_TEXT = MKTAG('T', 'E', 'X', 'T');
/** The id of a data chunk. */
const IFF_ID ID_DATA = MKTAG('D', 'A', 'T', 'A');

/**
 * One chunk of an IFF file: its id, its size and the stream its payload is
 * read from.
 */
struct IFFChunk {
	/** The id of the chunk. */
	IFF_ID _type = 0;

	/** The size of the chunk's payload. */
	uint32 _size = 0;

	/** The stream the payload is read from. */
	ReadStream *_stream = nullptr;
};

/**
 * A reader over the chunks of an IFF file.
 *
 * The parser reads the FORM chunk's header and then hands the sub-chunks
 * to a callback, which returns true to stop the walk.
 */
class IFFParser {
public:
	/** The callback: it is called for every chunk, with the chunk. */
	typedef std::function<bool(IFFChunk &)> IFFCallback;

	explicit IFFParser(ReadStream *stream);

	/** The type of the FORM chunk, e.g. 'EMC2' or 'AVFS'. */
	IFF_ID formType() const { return _formType; }

	/** The size of the FORM chunk's payload. */
	uint32 formSize() const { return _formSize; }

	/**
	 * Walk the sub-chunks of the FORM chunk.
	 *
	 * The callback returns true to stop the walk.
	 */
	void parse(IFFCallback &callback);

protected:
	/** The header of the FORM chunk: its id and its size. */
	IFF_ID _formHeaderID = 0;

	/** The size of the FORM chunk's payload. */
	uint32 _formSize = 0;

	/** The type of the FORM chunk. */
	IFF_ID _formType = 0;

	/** The stream the file is read from. */
	ReadStream *_stream = nullptr;
};

} // namespace lol

#endif // LOLCORE_IFF_H
