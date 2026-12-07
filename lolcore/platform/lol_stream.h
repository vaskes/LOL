/*
 * lolcore — our own byte streams.
 *
 * The game reads its assets through a seekable byte stream: shapes, script
 * files, animation tables. ScummVM's Common::ReadStream family is a deep
 * hierarchy (SeekableReadStream, SeekableSubReadStream, MemoryReadStream,
 * ConcatReadStream, the endian wrapper) built for a framework that has to
 * serve a launcher, a debugger and twenty engines.
 *
 * Here the core needs one thing: a seekable, readable byte stream with the
 * game-endian accessors. So this is one interface and the two implementations
 * the core actually uses — a stream over a memory buffer and a stream over a
 * file the host opened.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#ifndef LOLCORE_STREAM_H
#define LOLCORE_STREAM_H

#include "platform/lol_base_types.h"
#include "platform/lol_types.h"

#include <cstdint>
#include <cstring>
#include <vector>

namespace lol {

/**
 * A readable byte stream.
 *
 * All the multi-byte accessors read in the game's byte order unless the
 * name says otherwise (BE = big endian, LE = little endian). Reading past
 * the end yields zero, so a truncated asset does not crash the game.
 */
class ReadStream {
public:
	virtual ~ReadStream() = default;

	/** Read up to size bytes. Returns the number of bytes actually read. */
	virtual uint32_t read(void *data, uint32_t size) = 0;

	/** Move the read position. Returns the new position. */
	virtual uint32_t seek(int64_t offset, int whence = 0) = 0;

	/** The current read position. */
	virtual uint32_t pos() const = 0;

	/** The total number of bytes in the stream. */
	virtual uint32_t size() const = 0;

	/** True when the read position is at the end. */
	bool eos() const { return pos() >= size(); }

	/** True when the last read failed. */
	virtual bool err() const { return false; }

	/** Skip over the given number of bytes. */
	uint32_t skip(int64_t amount) { return seek(amount, 1); }

	uint8_t readByte() {
		uint8_t v = 0;
		read(&v, 1);
		return v;
	}

	int8_t readSByte() {
		uint8_t v = 0;
		read(&v, 1);
		return (int8_t)v;
	}

	uint16_t readUint16LE() {
		uint8_t b[2] = { 0, 0 };
		read(b, 2);
		return (uint16_t)(b[0] | (b[1] << 8));
	}

	uint16_t readUint16BE() {
		uint8_t b[2] = { 0, 0 };
		read(b, 2);
		return (uint16_t)((b[0] << 8) | b[1]);
	}

	int16_t readSint16LE() {
		uint8_t b[2] = { 0, 0 };
		read(b, 2);
		return (int16_t)(b[0] | (b[1] << 8));
	}

	int16_t readSint16BE() {
		uint8_t b[2] = { 0, 0 };
		read(b, 2);
		return (int16_t)((b[0] << 8) | b[1]);
	}

	uint32_t readUint32LE() {
		uint8_t b[4] = { 0, 0, 0, 0 };
		read(b, 4);
		return (uint32_t)b[0] | ((uint32_t)b[1] << 8) |
		       ((uint32_t)b[2] << 16) | ((uint32_t)b[3] << 24);
	}

	uint32_t readUint32BE() {
		uint8_t b[4] = { 0, 0, 0, 0 };
		read(b, 4);
		return ((uint32_t)b[0] << 24) | ((uint32_t)b[1] << 16) |
		       ((uint32_t)b[2] << 8) | (uint32_t)b[3];
	}

	int32_t readSint32LE() {
		return (int32_t)readUint32LE();
	}

	int32_t readSint32BE() {
		return (int32_t)readUint32BE();
	}

	virtual uint32_t readUint32() { return readUint32LE(); }
};

/**
 * A read stream over a part of another stream.
 *
 * The game reads a member out of a container without copying it: the
 * container is one file, and each member is a range in it. The range
 * stream reads only its own part and takes the parent with it when it
 * is done.
 */
class SubReadStream : public ReadStream {
public:
	SubReadStream(ReadStream *parent, uint64_t begin, uint64_t end,
	              DisposeAfterUse::Flag dispose = DisposeAfterUse::NO)
		: _parent(parent), _begin(begin), _end(end), _pos(begin), _dispose(dispose) {}

	~SubReadStream() override {
		if (_dispose == DisposeAfterUse::YES)
			delete _parent;
	}

	uint32_t read(void *data, uint32_t size) override {
		if (_pos >= _end)
			return 0;

		uint64_t left = _end - _pos;
		if (size > left)
			size = (uint32_t)left;

		_parent->seek((int64_t)_pos, SEEK_SET);
		const uint32_t got = _parent->read(data, size);
		_pos += got;
		return got;
	}

	uint32_t seek(int64_t offset, int whence = 0) override {
		int64_t target = 0;

		if (whence == SEEK_SET)
			target = (int64_t)_begin + offset;
		else if (whence == SEEK_CUR)
			target = (int64_t)_pos + offset;
		else
			target = (int64_t)_end + offset;

		if (target < (int64_t)_begin)
			target = (int64_t)_begin;
		if (target > (int64_t)_end)
			target = (int64_t)_end;

		_pos = (uint64_t)target;
		return (uint32_t)_pos;
	}

	uint32_t pos() const override { return (uint32_t)_pos; }
	uint32_t size() const override { return (uint32_t)(_end - _begin); }
	bool err() const override { return _parent->err(); }

private:
	ReadStream *_parent;
	uint64_t _begin;
	uint64_t _end;
	uint64_t _pos;
	DisposeAfterUse::Flag _dispose;
};

/**
 * A read stream over a memory buffer.
 *
 * The buffer is not copied, unless the stream is given the bytes to keep:
 * a stream that owns its bytes stays valid after the buffer it was read
 * from is gone.
 */
class MemoryReadStream : public ReadStream {
public:
	MemoryReadStream(const uint8_t *data, uint32_t size) : _data(data), _size(size), _pos(0) {}
	/** The stream keeps the bytes it reads. */
	explicit MemoryReadStream(std::vector<uint8_t> data)
		: _owned(std::move(data)), _data(_owned.data()), _size((uint32_t)_owned.size()), _pos(0) {}

	uint32_t read(void *out, uint32_t size) override {
		const uint32_t avail = (_pos < _size) ? (_size - _pos) : 0;
		const uint32_t n = size < avail ? size : avail;
		if (n && out)
			memcpy(out, _data + _pos, n);
		_pos += n;
		return n;
	}

	uint32_t seek(int64_t offset, int whence = 0) override {
		int64_t base = 0;
		switch (whence) {
		case 0: base = 0; break;       // SEEK_SET
		case 1: base = _pos; break;    // SEEK_CUR
		case 2: base = _size; break;   // SEEK_END
		default: break;
		}
		int64_t target = base + offset;
		if (target < 0)
			target = 0;
		if (target > _size)
			target = _size;
		_pos = (uint32_t)target;
		return _pos;
	}

	uint32_t pos() const override { return _pos; }
	uint32_t size() const override { return _size; }

private:
	/** The bytes, when the stream keeps them. */
	std::vector<uint8_t> _owned;

	const uint8_t *_data;
	uint32_t _size;
	uint32_t _pos;
};

/**
 * A read stream over a file.
 *
 * The file is read through the host, so the core never touches a platform
 * file API: the host decides how the bytes are fetched (in UE that is a pak
 * or the platform file layer).
 */
class FileReadStream : public ReadStream {
public:
	explicit FileReadStream(const Path &path);
	~FileReadStream() override;

	uint32_t read(void *data, uint32_t size) override;
	uint32_t seek(int64_t offset, int whence = 0) override;
	uint32_t pos() const override { return _pos; }
	uint32_t size() const override { return (uint32_t)_data.size(); }

private:
	Path _path;
	std::vector<uint8_t> _data;
	uint32_t _pos = 0;
};

/**
 * A read stream that reads its bytes with the opposite byte order. The game
 * uses it for the few assets that are stored in the other order.
 */
/**
 * A read stream over data that is stored in a fixed endianness.
 *
 * The game reads savegames that were written by the original interpreter
 * (little endian) and savegames that were written by itself (big
 * endian), so it says which one it is looking at and gets the values in
 * the order of the machine it runs on.
 *
 * The stream may own the stream it reads from: the flag says whether it
 * disposes of it when it is done.
 */
class EndianReadStream : public ReadStream {
public:
	EndianReadStream(ReadStream *stream, bool bigEndian,
	                 DisposeAfterUse::Flag dispose = DisposeAfterUse::NO)
		: _stream(stream), _bigEndian(bigEndian), _dispose(dispose) {}

	~EndianReadStream() override {
		if (_dispose == DisposeAfterUse::YES)
			delete _stream;
	}

	uint32_t read(void *data, uint32_t size) override { return _stream->read(data, size); }
	uint32_t seek(int64_t offset, int whence = 0) override { return _stream->seek(offset, whence); }
	uint32_t pos() const override { return _stream->pos(); }
	uint32_t size() const override { return _stream->size(); }
	bool err() const override { return _stream->err(); }

	/** A 16 bit value, in the endianness of the stream. */
	uint16_t readUint16() { return _bigEndian ? _stream->readUint16BE() : _stream->readUint16LE(); }
	int16_t readSint16() { return _bigEndian ? _stream->readSint16BE() : _stream->readSint16LE(); }
	/** A 32 bit value, in the endianness of the stream. */
	uint32_t readUint32() override { return _bigEndian ? _stream->readUint32BE() : _stream->readUint32LE(); }
	int32_t readSint32() { return _bigEndian ? _stream->readSint32BE() : _stream->readSint32LE(); }

private:
	ReadStream *_stream;
	bool _bigEndian;
	DisposeAfterUse::Flag _dispose;
};

/** A writable byte stream. */
class WriteStream {
public:
	virtual ~WriteStream() = default;
	virtual uint32_t write(const void *data, uint32_t size) = 0;
	virtual uint32_t pos() const = 0;

	/** True when the last write failed. */
	virtual bool err() const { return false; }

	/**
	 * Finish the stream: flush what is buffered and close it.
	 *
	 * After this the stream takes no more writes. Reading the error
	 * state is still allowed.
	 */
	virtual void finalize() {}

	uint32_t writeByte(uint8_t v) { return write(&v, 1); }
	uint32_t writeSByte(int8_t v) { return write(&v, 1); }
	uint32_t writeUint32BE(uint32_t v) {
		uint8_t b[4] = { (uint8_t)(v >> 24), (uint8_t)(v >> 16), (uint8_t)(v >> 8), (uint8_t)v };
		return write(b, 4);
	}
	uint32_t writeUint32LE(uint32_t v) {
		uint8_t b[4] = { (uint8_t)v, (uint8_t)(v >> 8), (uint8_t)(v >> 16), (uint8_t)(v >> 24) };
		return write(b, 4);
	}
	uint32_t writeSint32BE(int32_t v) { return writeUint32BE((uint32_t)v); }
	uint32_t writeSint32LE(int32_t v) { return writeUint32LE((uint32_t)v); }
	uint32_t writeUint16BE(uint16_t v) {
		uint8_t b[2] = { (uint8_t)(v >> 8), (uint8_t)v };
		return write(b, 2);
	}
	uint32_t writeUint16LE(uint16_t v) {
		uint8_t b[2] = { (uint8_t)v, (uint8_t)(v >> 8) };
		return write(b, 2);
	}
	uint32_t writeSint16BE(int16_t v) { return writeUint16BE((uint16_t)v); }
	uint32_t writeSint16LE(int16_t v) { return writeUint16LE((uint16_t)v); }
};

/** A write stream that collects into a memory buffer. */
class MemoryWriteStream : public WriteStream {
public:
	uint32_t write(const void *data, uint32_t size) override {
		const uint8_t *p = (const uint8_t *)data;
		_buffer.insert(_buffer.end(), p, p + size);
		return size;
	}
	uint32_t pos() const override { return (uint32_t)_buffer.size(); }

	const std::vector<uint8_t> &buffer() const { return _buffer; }

private:
	std::vector<uint8_t> _buffer;
};

} // namespace lol

#endif // LOLCORE_STREAM_H
