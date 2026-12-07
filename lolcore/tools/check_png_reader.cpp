/*
 * lolcore — the check of the reader of the PNGs of the pack.
 *
 * The reader has to give the pixels of a picture of the pack exactly as
 * they were written: the size, the mask of the transparency (the alpha is
 * 0 or 255, the transparent index of the figure is 0) and the colours of
 * the palette of the scene (every colour of the picture is a colour of the
 * palette of the scene, the picture carries no colour of its own).
 *
 * Usage: check_png_reader <file.png> <file.palette> [width height]
 *
 * The palette is the dump of the host: 768 bytes, the colours as the host
 * handed them over.
 */

#include "data/lol_png.h"
#include "platform/lol_stream.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <set>
#include <string>
#include <vector>

namespace lol {

// The stream of the platform asks the host for the files that it opens.
// The tool reads its files itself, so the stub is enough to link.
bool hostOpenFile(const Path &path, std::vector<uint8_t> &out) {
	(void)path;
	(void)out;
	return false;
}

} // namespace lol

static bool readFile(const char *path, std::vector<uint8> &out) {
	FILE *f = fopen(path, "rb");
	if (!f)
		return false;
	fseek(f, 0, SEEK_END);
	const long size = ftell(f);
	fseek(f, 0, SEEK_SET);
	out.resize((size_t)size);
	const size_t got = size > 0 ? fread(out.data(), 1, (size_t)size, f) : 0;
	fclose(f);
	return got == (size_t)size;
}

int main(int argc, char **argv) {
	if (argc < 3) {
		fprintf(stderr, "usage: %s <file.png> <file.palette> [width height]\n", argv[0]);
		return 2;
	}

	std::vector<uint8> pngBytes;
	if (!readFile(argv[1], pngBytes)) {
		fprintf(stderr, "FAIL: cannot read the png %s\n", argv[1]);
		return 1;
	}
	std::vector<uint8> palette;
	if (!readFile(argv[2], palette) || palette.size() != 768) {
		fprintf(stderr, "FAIL: cannot read the palette %s (768 bytes expected)\n", argv[2]);
		return 1;
	}

	std::set<std::string> colours;
	for (size_t i = 0; i < 256; i++) {
		char buf[16];
		snprintf(buf, sizeof(buf), "%02X%02X%02X", palette[i * 3], palette[i * 3 + 1], palette[i * 3 + 2]);
		colours.insert(std::string(buf));
	}

	lol::PngImage image;
	if (!lol::decodePngRGBA(pngBytes.data(), (uint32)pngBytes.size(), image)) {
		fprintf(stderr, "FAIL: the png %s was not read\n", argv[1]);
		return 1;
	}

	int problems = 0;

	if (image.sourceColourType != 6) {
		fprintf(stderr, "FAIL: the colour type of the png is %d, 6 (RGBA) expected\n", image.sourceColourType);
		problems++;
	}
	if (argc >= 5) {
		const int w = atoi(argv[3]), h = atoi(argv[4]);
		if (image.width != w || image.height != h) {
			fprintf(stderr, "FAIL: the size is %dx%d, %dx%d expected\n", image.width, image.height, w, h);
			problems++;
		}
	}
	if ((int)image.pixels.size() != image.width * image.height * 4) {
		fprintf(stderr, "FAIL: the picture has %d bytes of pixels\n", (int)image.pixels.size());
		problems++;
	}

	int opaque = 0, transparent = 0, outside = 0, half = 0;
	for (size_t i = 0; i < image.pixels.size(); i += 4) {
		const uint8 a = image.pixels[i + 3];
		if (a == 0) {
			transparent++;
			continue;
		}
		if (a != 255) {
			half++;
			continue;
		}
		opaque++;
		char buf[16];
		snprintf(buf, sizeof(buf), "%02X%02X%02X", image.pixels[i], image.pixels[i + 1], image.pixels[i + 2]);
		if (colours.find(std::string(buf)) == colours.end())
			outside++;
	}

	if (half) {
		fprintf(stderr, "FAIL: %d pixels have an alpha that is neither 0 nor 255\n", half);
		problems++;
	}
	if (outside) {
		fprintf(stderr, "FAIL: %d opaque pixels have a colour that is not in the palette\n", outside);
		problems++;
	}

	printf("%s: %dx%d, colour type %d, %d opaque, %d transparent, %d colours outside the palette\n",
	       argv[1], image.width, image.height, image.sourceColourType, opaque, transparent, outside);
	if (problems) {
		printf("PROBLEMS: %d\n", problems);
		return 1;
	}
	printf("ALL PASSED (0 failures)\n");
	return 0;
}
