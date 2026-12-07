/*
 * lolcore — our own byte streams.
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "platform/lol_stream.h"

#include "host/lol_host.h"

namespace lol {

FileReadStream::FileReadStream(const Path &path) : _path(path) {
	// The host owns the file access: the core never touches a platform
	// file API.
	hostOpenFile(path, _data);
}

FileReadStream::~FileReadStream() = default;

uint32_t FileReadStream::read(void *data, uint32_t size) {
	const uint32_t avail = (_pos < _data.size()) ? (uint32_t)(_data.size() - _pos) : 0;
	const uint32_t n = size < avail ? size : avail;
	if (n && data)
		memcpy(data, _data.data() + _pos, n);
	_pos += n;
	return n;
}

uint32_t FileReadStream::seek(int64_t offset, int whence) {
	int64_t base = 0;
	switch (whence) {
	case 0: base = 0; break;     // SEEK_SET
	case 1: base = _pos; break;  // SEEK_CUR
	case 2: base = _data.size(); break; // SEEK_END
	default: break;
	}
	int64_t target = base + offset;
	if (target < 0)
		target = 0;
	if (target > (int64_t)_data.size())
		target = (int64_t)_data.size();
	_pos = (uint32_t)target;
	return _pos;
}

} // namespace lol
