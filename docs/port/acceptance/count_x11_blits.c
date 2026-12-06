#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdio.h>
#include <time.h>

/* The counter of the calls of X: how many times the picture of the game
   was put into the window of X, and how many times the buffer of X was
   sent to the server.
 *
 * The port shows the window of the game with a software scaling of the
 * frame and with an XPutImage of the WHOLE window, so every showing of
 * the window costs the whole window.  This counter is loaded with
 * LD_PRELOAD and measures the old tree and the new tree alike:
 *
 *   cc -shared -fPIC -O2 -o count_x11_blits.so count_x11_blits.c -ldl
 *   LD_PRELOAD=./count_x11_blits.so ./build/bin/lolcore --path=<tree> ...
 *
 * The total is printed when the game ends ("XCOUNT: putimage=... flush=..."),
 * and the time series ("XTS: t=... put=...") shows the rate of the blits
 * over the run of the game.
 */

typedef int (*putimage_t)(void *, void *, void *, void *, int, int);
typedef int (*flush_t)(void *);

static putimage_t real_putimage = 0;
static flush_t real_flush = 0;
static unsigned long n_put = 0;
static unsigned long n_flush = 0;
static long t0 = 0;
static long last_report = 0;

static long now_ms(void) {
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (long)ts.tv_sec * 1000L + ts.tv_nsec / 1000000L;
}

int XPutImage(void *display, void *drawable, void *gc, void *image, int x, int y) {
	if (!real_putimage)
		real_putimage = (putimage_t)dlsym(RTLD_NEXT, "XPutImage");
	++n_put;
	long t = now_ms();
	if (t0 == 0) {
		t0 = t;
		last_report = t;
	}
	if (t - last_report >= 1000) {
		fprintf(stderr, "XTS: t=%ld put=%lu\n", t - t0, n_put);
		last_report = t;
	}
	return real_putimage(display, drawable, gc, image, x, y);
}

int XFlush(void *display) {
	if (!real_flush)
		real_flush = (flush_t)dlsym(RTLD_NEXT, "XFlush");
	++n_flush;
	return real_flush(display);
}

__attribute__((destructor)) static void report(void) {
	fprintf(stderr, "XCOUNT: putimage=%lu flush=%lu\n", n_put, n_flush);
}
