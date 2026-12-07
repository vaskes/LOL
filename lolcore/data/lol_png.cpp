/*
 * lolcore — the reader of the PNGs of the pack.
 *
 * The PNG is parsed here, the pixels are unfiltered and the zlib stream of
 * the chunks of the image is inflated with the zlib of the system.  The
 * reader knows the two colour types that the pack uses: 6 (RGBA) and 2
 * (RGB).
 *
 * This file is part of lolcore, our own project on the LoL-specific code.
 * It contains no ScummVM code.
 */

#include "data/lol_png.h"

#include "platform/lol_stream.h"

#include <zlib.h>

#include <cstring>

namespace lol {

namespace {

const uint8 kSignature[8] = { 0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A };

/** The predictor of the filter of a row of the PNG (RFC 2083, 6.2.7). */
int paethPredictor(int a, int b, int c) {
	const int p = a + b - c;
	const int pa = p > a ? p - a : a - p;
	const int pb = p > b ? p - b : b - p;
	const int pc = p > c ? p - c : c - p;
	if (pa <= pb && pa <= pc)
		return a;
	if (pb <= pc)
		return b;
	return c;
}

/**
 * Undo the filter of one row of the picture.
 *
 * @param line   the row, as it came out of the zlib stream
 * @param prev   the row above it, already unfiltered (null for the first row)
 * @param len    the number of the bytes of the row
 * @param bpp    the number of the bytes of a pixel
 * @return false when the filter is not one of the five of the PNG
 */
bool unfilterRow(uint8 *line, const uint8 *prev, uint32 len, uint32 bpp, uint8 filter) {
	switch (filter) {
	case 0:
		break;
	case 1:
		for (uint32 i = bpp; i < len; i++)
			line[i] = (uint8)(line[i] + line[i - bpp]);
		break;
	case 2:
		if (prev) {
			for (uint32 i = 0; i < len; i++)
				line[i] = (uint8)(line[i] + prev[i]);
		}
		break;
	case 3:
		for (uint32 i = 0; i < len; i++) {
			const int left = (i >= bpp) ? line[i - bpp] : 0;
			const int up = prev ? prev[i] : 0;
			line[i] = (uint8)(line[i] + ((left + up) >> 1));
		}
		break;
	case 4:
		for (uint32 i = 0; i < len; i++) {
			const int left = (i >= bpp) ? line[i - bpp] : 0;
			const int up = prev ? prev[i] : 0;
			const int upLeft = (prev && i >= bpp) ? prev[i - bpp] : 0;
			line[i] = (uint8)(line[i] + paethPredictor(left, up, upLeft));
		}
		break;
	default:
		return false;
	}
	return true;
}

} // namespace

bool decodePngRGBA(ReadStream &stream, PngImage &image) {
	image = PngImage();

	uint8 signature[8];
	if (stream.read(signature, sizeof(signature)) != sizeof(signature))
		return false;
	if (memcmp(signature, kSignature, sizeof(kSignature)) != 0)
		return false;

	uint32 width = 0, height = 0;
	int bitDepth = 0, colourType = 0, interlace = 0;
	bool haveHeader = false;
	std::vector<uint8> compressed;

	while (true) {
		const uint32 length = stream.readUint32BE();
		char type[5];
		if (stream.read(type, 4) != 4)
			return false;
		type[4] = '\0';

		if (strcmp(type, "IHDR") == 0) {
			if (length != 13)
				return false;
			width = stream.readUint32BE();
			height = stream.readUint32BE();
			bitDepth = stream.readByte();
			colourType = stream.readByte();
			stream.readByte(); // the compression method
			stream.readByte(); // the filter method
			interlace = stream.readByte();
			haveHeader = true;
			if (bitDepth != 8 || (colourType != 6 && colourType != 2) || interlace != 0)
				return false;
			if (width == 0 || height == 0 || width > 8192 || height > 8192)
				return false;
		} else if (strcmp(type, "IDAT") == 0) {
			const uint32 at = (uint32)compressed.size();
			compressed.resize(at + length);
			if (length > 0 && stream.read(&compressed[at], length) != length)
				return false;
		} else if (strcmp(type, "IEND") == 0) {
			break;
		} else {
			uint8 skip[4096];
			uint32 left = length;
			while (left > 0) {
				const uint32 n = left > sizeof(skip) ? (uint32)sizeof(skip) : left;
				if (stream.read(skip, n) != n)
					return false;
				left -= n;
			}
		}

		// The CRC of the chunk: the picture is read, not checked.
		uint32 crc;
		if (stream.readUint32BE() == 0)
			return false;
		(void)crc;
	}

	if (!haveHeader || compressed.empty())
		return false;

	const uint32 channels = (colourType == 6) ? 4 : 3;
	const uint32 stride = width * channels;
	const uint32 rawSize = (stride + 1) * height;

	std::vector<uint8> raw(rawSize);
	uLongf destLen = rawSize;
	if (uncompress(raw.data(), &destLen, compressed.data(), (uLong)compressed.size()) != Z_OK)
		return false;
	if (destLen != rawSize)
		return false;

	image.width = (int)width;
	image.height = (int)height;
	image.sourceColourType = colourType;
	image.pixels.assign((size_t)width * height * 4, 0);

	const uint8 *prev = nullptr;
	uint8 *out = image.pixels.data();
	for (uint32 y = 0; y < height; y++) {
		const uint8 filter = raw[y * (stride + 1)];
		uint8 *line = &raw[y * (stride + 1) + 1];
		if (!unfilterRow(line, prev, stride, channels, filter))
			return false;

		uint8 *dst = out + (size_t)y * width * 4;
		for (uint32 x = 0; x < width; x++) {
			const uint8 *src = line + (size_t)x * channels;
			dst[x * 4 + 0] = src[0];
			dst[x * 4 + 1] = src[1];
			dst[x * 4 + 2] = src[2];
			dst[x * 4 + 3] = (channels == 4) ? src[3] : 255;
		}
		prev = line;
	}

	return true;
}

bool decodePngRGBA(const uint8 *data, uint32 size, PngImage &image) {
	MemoryReadStream stream(data, size);
	return decodePngRGBA(stream, image);
}

} // namespace lol
