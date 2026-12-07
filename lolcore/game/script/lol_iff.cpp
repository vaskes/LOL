/*
 * lolcore — the reader of the IFF files.
 *
 * The script and animation files of the game are IFF files: a FORM
 * chunk with a type, holding sub-chunks with their own ids, sizes and
 * payloads.
 *
 * Every chunk is handed to the callback with a stream of its own, which
 * holds the bytes of that chunk and no more; when the callback is done,
 * the reader moves on to the next chunk.
 *
 * The files of Westwood are not written the way the format says, and
 * the reader has to know it. Two quirks of the writer are in every file
 * of the game:
 *
 *   - The size of the FORM chunk is the size of the whole file, and
 *     the size of the file minus twelve for the animations. The engine
 *     of the oracle corrects the size before it reads the file:
 *
 *       port/src/engines/kyra/script/script.h:104-109
 *         _formChunk.size = (_formChunk.size + 1) & ~1;
 *         if (_formType == MKTAG('E','M','C','2'))
 *           _formChunk.size -= 8;
 *         else if (_formType == MKTAG('A','V','F','S'))
 *           _formChunk.size += 4;
 *
 *   - Every chunk is padded to an even number of bytes, and the reader
 *     eats the padding byte:
 *
 *       port/src/common/formats/iff_container.cpp
 *         void feed() {
 *             if (size % 2) { size++; }
 *             while (!hasReadAll()) { readByte(); }
 *         }
 *
 * The reader of the core counts the bytes of the form the same way the
 * reader of the oracle does: the type of the form counts as four bytes,
 * and every chunk counts the eight bytes of its header and its payload,
 * padded to an even length.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "game/script/lol_iff.h"

#include "platform/lol_stream.h"

namespace lol {

IFFParser::IFFParser(ReadStream *stream) : _stream(stream) {
	_formHeaderID = _stream->readUint32BE();
	_formSize = _stream->readUint32BE();
	_formType = _stream->readUint32BE();
}

void IFFParser::parse(IFFCallback &callback) {
	// The size of the form as the oracle counts it: the size of the
	// file for the scripts of EMC (the type EMC2), the size of the file
	// minus eight for the animations (the type AVFS), and the size of
	// the file minus twelve for everything else.
	uint32 limit = (_formSize + 1) & ~1;
	if (_formType == MKTAG('E', 'M', 'C', '2'))
		limit -= 8;
	else if (_formType == MKTAG('A', 'V', 'F', 'S'))
		limit += 4;

	// The bytes of the form that the reader has read so far. The type
	// of the form counts as four bytes.
	uint32 read = 4;

	// The size of the chunk before this one. A chunk of an odd size is
	// followed by a byte of padding, which the reader eats.
	uint32 chunkSize = 0;

	while (true) {
		if (chunkSize & 1) {
			chunkSize++;
			_stream->readByte();
		}
		read += chunkSize;

		// The form is over: the oracle stops here as well.
		if (read >= limit)
			break;

		// The header of the chunk: its id and its size.
		read += 8;
		const IFF_ID id = _stream->readUint32BE();
		const uint32 size = _stream->readUint32BE();

		const uint32 end = _stream->pos() + size;

		// The stream of the chunk holds its bytes and no more.
		SubReadStream *sub = new SubReadStream(_stream, _stream->pos(), end,
		                                       DisposeAfterUse::NO);

		IFFChunk chunk;
		chunk._type = id;
		chunk._size = size;
		chunk._stream = sub;

		const bool stop = callback(chunk);

		delete sub;

		// The reader is at the end of the chunk now.
		_stream->seek(end, SEEK_SET);
		chunkSize = size;

		if (stop)
			return;
	}
}

} // namespace lol
