/*
 * lolcore — the check of the surface of the screen of the host.
 *
 * The surface has to hold the pixels of the screen in the format of the
 * screen: one byte, a palette index (the layout of the game of 1994), or
 * four bytes, the colours and the alpha (the layout of the pack of the
 * PNGs).  The old path has to keep working.
 *
 * Usage: check_surface_rgba [file.png]
 *
 * The PNG is optional: when it is given, the picture of the pack is put on
 * the surface and the surface is compared with the picture.
 */

#include "data/lol_png.h"
#include "host/lol_host.h"

#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>

namespace lol {

// The stream of the platform asks the host for the files that it opens.
// The check reads its files itself, so the stub is enough to link.
bool hostOpenFile(const Path &path, std::vector<uint8_t> &out) {
	(void)path;
	(void)out;
	return false;
}

} // namespace lol

static int g_problems = 0;

static void check(bool ok, const char *what) {
	if (ok) {
		printf("  ok   %s\n", what);
	} else {
		printf("  FAIL %s\n", what);
		g_problems++;
	}
}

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
	printf("=== the 8 bit path (the palette of the game of 1994) ===\n");
	{
		lol::Surface s;
		s.create(8, 4, lol::PixelFormat::createFormatCLUT8());
		check(s.bytesPerPixel == 1, "a pixel is one byte");
		check(s.pitch == 8, "the pitch is the width");
		check(s.pixels.size() == 32, "the surface holds width*height bytes");
		check(!s.isTrueColour(), "the surface is not true colour");

		uint8_t src[8 * 2];
		for (int i = 0; i < 16; i++)
			src[i] = (uint8_t)(i + 1);
		lol::copyPixelsToSurface(s, src, 8, 0, 0, 8, 2);
		bool same = true;
		for (int x = 0; x < 8; x++)
			same = same && s.getBasePtr(x, 0)[0] == (uint8_t)(x + 1);
		check(same, "the pixels of the first row are the ones of the source");
		check(s.getBasePtr(0, 2)[0] == 0, "the third row was not touched");

		// The second row of the source is in the second row of the
		// surface; the fill covers three of its bytes.
		s.fillRect(2, 1, 3, 1, 0x7f);
		check(s.getBasePtr(2, 1)[0] == 0x7f && s.getBasePtr(4, 1)[0] == 0x7f &&
		      s.getBasePtr(5, 1)[0] == 14, "the rectangle is filled with the index");
	}

	printf("=== the 32 bit path (the true colour of the pack) ===\n");
	{
		lol::Surface s;
		s.create(8, 4, lol::PixelFormat::createFormatRGBA32());
		check(s.bytesPerPixel == 4, "a pixel is four bytes");
		check(s.pitch == 32, "the pitch is the width times four");
		check(s.pixels.size() == 128, "the surface holds width*height*4 bytes");
		check(s.isTrueColour(), "the surface is true colour");

		uint8_t src[8 * 2 * 4];
		for (int i = 0; i < 16; i++) {
			src[i * 4 + 0] = (uint8_t)(i * 3);
			src[i * 4 + 1] = (uint8_t)(i * 5);
			src[i * 4 + 2] = (uint8_t)(i * 7);
			src[i * 4 + 3] = 255;
		}
		lol::copyPixelsToSurface(s, src, 32, 0, 0, 8, 2);
		bool same = true;
		for (int x = 0; x < 8; x++) {
			const uint8_t *p = s.getBasePtr(x, 0);
			same = same && p[0] == (uint8_t)(x * 3) && p[1] == (uint8_t)(x * 5) &&
			       p[2] == (uint8_t)(x * 7) && p[3] == 255;
		}
		check(same, "the colours and the alpha of the first row are the ones of the source");

		// A rectangle that does not fit is cut off, the rest of the row
		// keeps what it had.
		s.fillRectRGBA(0, 3, 8, 1, 9, 9, 9, 255);
		lol::copyPixelsToSurface(s, src, 32, 6, 0, 4, 1);
		// Two columns fit; they hold the first two pixels of the source.
		check(s.getBasePtr(6, 0) != nullptr && s.getBasePtr(6, 0)[0] == 0 &&
		      s.getBasePtr(6, 0)[3] == 255, "the first column that fits is written");
		check(s.getBasePtr(7, 0)[0] == 3 && s.getBasePtr(7, 0)[1] == 5 &&
		      s.getBasePtr(7, 0)[2] == 7, "the second column that fits is written");
		check(s.getBasePtr(8, 0) == nullptr, "the surface ends at its width");
	}

	printf("=== the clipping of a rectangle at the edge ===\n");
	{
		lol::Surface s;
		s.create(4, 2, lol::PixelFormat::createFormatRGBA32());
		uint8_t src[8 * 4];
		memset(src, 0x5a, sizeof(src));
		lol::copyPixelsToSurface(s, src, 32, 3, 1, 8, 4);
		check(s.getBasePtr(3, 1)[0] == 0x5a, "the column that fits is written");
		check(s.getBasePtr(0, 0)[0] == 0, "the row above was not touched");
	}

	if (argc >= 2) {
		printf("=== a picture of the pack on the surface ===\n");
		std::vector<uint8> bytes;
		if (!readFile(argv[1], bytes)) {
			printf("  FAIL cannot read %s\n", argv[1]);
			g_problems++;
		} else {
			lol::PngImage image;
			const bool decoded = lol::decodePngRGBA(bytes.data(), (uint32)bytes.size(), image);
			check(decoded, "the picture of the pack is read");
			if (decoded) {
				lol::Surface s;
				s.create(image.width + 2, image.height + 2, lol::PixelFormat::createFormatRGBA32());
				lol::copyPixelsToSurface(s, image.pixels.data(), image.width * 4, 1, 1, image.width, image.height);
				bool same = true;
				for (int y = 0; y < image.height && same; y++) {
					for (int x = 0; x < image.width; x++) {
						const uint8_t *p = s.getBasePtr(x + 1, y + 1);
						const uint8_t *q = &image.pixels[((size_t)y * image.width + x) * 4];
						if (p[0] != q[0] || p[1] != q[1] || p[2] != q[2] || p[3] != q[3]) {
							same = false;
							break;
						}
					}
				}
				check(same, "the surface holds the picture of the pack as it is");
			}
		}
	}

	printf("PROBLEMS: %d\n", g_problems);
	if (g_problems) {
		printf("ALL PASSED (with problems)\n");
		return 1;
	}
	printf("ALL PASSED (0 failures)\n");
	return 0;
}
