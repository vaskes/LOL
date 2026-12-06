# port shim: standalone port Makefile (plain make, no cmake)
#
# Dependency set, trimmed to what the LoL port actually links against.
# The previous revision carried the full ScummVM set (curl, theora, vpx,
# vorbis, ...) plus the matching -DUSE_* switches; every one of those was
# dead weight here:
#
#   -ltheora -lvpx   no object in the tree references a theora/vpx symbol
#                    (the video decoders that need them were never ported)
#   USE_QUICKTIME    no source file mentions the switch
#   USE_A52          likewise
#   USE_THEORA/VPX   likewise
#   USE_SCMALOTA     likewise
#
# The switches that remain are all reachable from the sources:
# USE_MAD, USE_VORBIS, USE_FLAC (audio decoders), USE_ALSA (MIDI driver and
# FMOPL), USE_PNG/JPEG/GIF (image decoders), USE_FREETYPE2 (fonts),
# USE_CURL (networking), USE_INDEO3 and USE_BINK (video codecs), USE_ZLIB
# (compression), USE_TRANSLATION, USE_NULL_DRIVER (headless video/audio).
CXX      ?= g++
CXXFLAGS ?= -std=c++17 -O1 -g -w -DFORBIDDEN_SYMBOL_ALLOW_ALL -DPOSIX -DUNIX -DENABLE_KYRA=1 -DENABLE_KYRA1=1 -DENABLE_LOL=1 -DUSE_NULL_DRIVER=1 -DADVDETECTION_STATIC=1 -DUSE_MAD=1 -DUSE_VORBIS=1 -DUSE_FLAC=1 -DUSE_ALSA=1 -DUSE_GIF=1 -DUSE_PNG=1 -DUSE_JPEG=1 -DUSE_ZLIB=1 -DUSE_BINK=1 -DUSE_INDEO3=1 -DUSE_FREETYPE2=1 -DUSE_CURL=1 -DUSE_TRANSLATION=1 -DUSE_RGB_COLOR=1 -DSCUMM_LITTLE_ENDIAN -Isrc -Isrc/engines -I/usr/include/freetype2
LDLIBS   ?= -lz -lpthread -lsamplerate -lasound -lmad -lvorbisfile -lFLAC -ljpeg -lpng -lmpeg2 -lgif -lfreetype -lcurl

# Source selection.
#
# Every .cpp under src/ is compiled, except the subsystems that upstream
# ScummVM builds only under an opt-in configure flag. Upstream gates them
# in its module.mk files; this port has no module.mk, so the same condition
# is expressed here:
#
#   ENABLE_EVENTRECORDER  backends/module.mk:552  saves/recorder/recorder-saves.o
#
# The recorder save manager calls g_eventRec, a macro that upstream defines
# inside EventRecorder.h *under the very same guard*. Compiling the recorder
# unconditionally therefore cannot work: the header hides the macro and the
# translation unit still wants it. The recorder is a debugging aid for the
# graphical launcher; the headless LoL port does not use it.
EXCLUDE_SRCS := \
	src/backends/saves/recorder/recorder-saves.cpp

SRCS := $(shell find src -name '*.cpp' | \
	grep -v -e '^src/backends/saves/recorder/')
OBJS := $(patsubst src/%.cpp,build/obj/%.o,$(SRCS))
DEPS := $(OBJS:.o=.d)

build/bin/lolport: $(OBJS)
	@mkdir -p $(dir $@)
	$(CXX) $(OBJS) -o $@ $(LDLIBS)

build/obj/%.o: src/%.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

-include $(DEPS)

clean:
	rm -rf build

.PHONY: clean
