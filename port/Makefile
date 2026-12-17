# port shim: standalone port Makefile (plain make, no cmake)
#
# Two platforms, one source tree (the names the lolcore/Makefile uses):
#
#   make -C port                                        the Linux oracle
#   make -C port PLATFORM=windows CROSS=x86_64-w64-mingw32- BUILD=build-win
#                                                       the Windows x64 oracle
#
# The Windows build is the same oracle, headless, cross-built with MinGW-w64:
# no -DPOSIX -DUNIX, the POSIX-only backends are out of the source set and
# the libraries that have no MinGW build on the kit are switched off
# (USE_ALSA/MAD/VORBIS/FLAC/GIF/PNG/JPEG/BINK/INDEO3/FREETYPE2/CURL).
# zlib is the only third-party library left: the kit carries libz-mingw-w64.
# The link is fully static (-static -static-libgcc -static-libstdc++), so
# lolport.exe imports Windows system DLLs only.
PLATFORM ?= linux
CROSS    ?=
BUILD    ?= build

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
ifeq ($(PLATFORM),windows)
CXX      := $(CROSS)g++
# The Windows oracle: no -DPOSIX -DUNIX, none of the USE_* of the libraries
# the kit has no MinGW build of, no freetype include path. -DWIN32: the
# x86_64 MinGW-w64 compiler defines _WIN32 but not WIN32, and the upstream
# sources (the null platform's filesystem factory choice among them) gate on
# WIN32, the way MSVC defines it on x64 too.
CXXFLAGS ?= -std=c++17 -O1 -g -w -DFORBIDDEN_SYMBOL_ALLOW_ALL -DWIN32 -DENABLE_KYRA=1 -DENABLE_KYRA1=1 -DENABLE_LOL=1 -DUSE_NULL_DRIVER=1 -DADVDETECTION_STATIC=1 -DUSE_ZLIB=1 -DUSE_TRANSLATION=1 -DUSE_RGB_COLOR=1 -DSCUMM_LITTLE_ENDIAN -Isrc -Isrc/engines
# -lwinmm: the Windows MIDI driver (backends/midi/windows.cpp) is in the
# source set (see WINDOWS_EXCLUDE_FILES below) and links against winmm; the
# static exe then imports WINMM.dll like the rest of the Windows system DLLs.
LDLIBS   ?= -lz -lwinmm
LDFLAGS  ?= -static -static-libgcc -static-libstdc++
TARGET   := $(BUILD)/bin/lolport.exe
# The Windows source set: every .cpp under src/ except the directories and
# files listed under WINDOWS_EXCLUDE_DIRS/FILES below - the recorder save
# manager (see the note under the Linux EXCLUDE list), the POSIX-only
# backends (the posix filesystem factory, the linux/macosx audio-CD backends),
# the audio-CD, timer and mutex backends of the other platforms, the whole
# networking backend (its http files reference the curl implementations, and
# the only references outside are the gui ones under USE_HTTP, which is off),
# and the plugin providers of the other platforms (win32 stays).
#
# The platform MIDI drivers are excluded FILE BY FILE (alsa, camd, coreaudio,
# coremidi, dmedia, riscos, seq, sndio, stmidi, timidity, webmidi), NOT the
# whole backends/midi directory: windows.cpp stays. base/plugins.cpp links the
# Windows MIDI plugin under #if defined(WIN32) (LINK_PLUGIN(WINDOWS)), which
# needs g_WINDOWS_type / g_WINDOWS_getObject from backends/midi/windows.cpp;
# dropping the directory would leave those undefined and the link would fail.
# windows.cpp needs the SDL win32 wrapper, which this tree carries
# (backends/platform/sdl/win32/win32_wrapper, under a WIN32 guard). The
# headless oracle selects no MIDI device: port/src/port/main.cpp names the
# AdLib emulator as the music device on every platform (C020) - without it
# the Windows build would select winmm (the only MT_GM device of its plugin
# set) and the engine would wait for the title track in SoundMidiPC::init,
# spending the whole --quit-frames budget before the prologue. windows.cpp
# is in the set only so the plugin table and the WINMM import stay whole.
#
# The graphics backends in the tree are null only and the mixer is the port's
# own offline one, so the headless oracle needs no SDL/Win32 window.
WINDOWS_EXCLUDE_DIRS := \
	src/backends/saves/recorder \
	src/backends/fs/posix \
	src/backends/audiocd/linux \
	src/backends/audiocd/macosx \
	src/backends/audiocd/sdl \
	src/backends/audiocd/win32 \
	src/backends/networking \
	src/backends/timer/psp \
	src/backends/timer/emscripten \
	src/backends/timer/sdl \
	src/backends/mutex/pthread \
	src/backends/mutex/3ds \
	src/backends/mutex/wii \
	src/backends/mutex/sdl \
	src/backends/plugins/3ds \
	src/backends/plugins/atari \
	src/backends/plugins/ds \
	src/backends/plugins/elf \
	src/backends/plugins/firebee \
	src/backends/plugins/kolibrios \
	src/backends/plugins/posix \
	src/backends/plugins/psp \
	src/backends/plugins/psp2 \
	src/backends/plugins/riscos \
	src/backends/plugins/sdl \
	src/backends/plugins/wii
# The files below include a third-party or non-Windows header unconditionally
# (upstream builds them only under the matching USE_* flag, this tree has no
# module.mk): the ALSA OPL emulation (sys/ioctl.h + the ALSA headers, nothing
# in the tree references it), the samplerate adapter of mt32 (samplerate.h,
# never selected: the MT32EMU_WITH_*_RESAMPLER macros are undefined, so
# createDelegate returns NULL and nothing references the adapter), the MPEG2
# video codec (mpeg2dec/mpeg2.h; the one reference, codec.cpp, is under
# USE_MPEG2) and the GIF image decoder (gif_lib.h). None of them is reachable
# from the headless LoL oracle with the USE_* switches of the Windows build
# off. The Bink video decoder is out for the mirror-image reason: its header
# is under USE_BINK, its .cpp is not, and nothing outside it references the
# decoder. The curl networking files need no entry here: the whole
# backends/networking directory is already out of WINDOWS_EXCLUDE_DIRS.
# The platform MIDI drivers (alsa, camd, coreaudio, coremidi, dmedia, riscos,
# seq, sndio, stmidi, timidity, webmidi) are listed here - windows.cpp is NOT,
# see the note under WINDOWS_EXCLUDE_DIRS.
WINDOWS_EXCLUDE_FILES := \
	src/audio/alsa_opl.cpp \
	src/audio/softsynth/mt32/srchelper/SamplerateAdapter.cpp \
	src/backends/midi/alsa.cpp \
	src/backends/midi/camd.cpp \
	src/backends/midi/coreaudio.cpp \
	src/backends/midi/coremidi.cpp \
	src/backends/midi/dmedia.cpp \
	src/backends/midi/riscos.cpp \
	src/backends/midi/seq.cpp \
	src/backends/midi/sndio.cpp \
	src/backends/midi/stmidi.cpp \
	src/backends/midi/timidity.cpp \
	src/backends/midi/webmidi.cpp \
	src/image/codecs/mpeg.cpp \
	src/image/gif.cpp \
	src/video/bink_decoder.cpp
else
CXX      ?= g++
CXXFLAGS ?= -std=c++17 -O1 -g -w -DFORBIDDEN_SYMBOL_ALLOW_ALL -DPOSIX -DUNIX -DENABLE_KYRA=1 -DENABLE_KYRA1=1 -DENABLE_LOL=1 -DUSE_NULL_DRIVER=1 -DADVDETECTION_STATIC=1 -DUSE_MAD=1 -DUSE_VORBIS=1 -DUSE_FLAC=1 -DUSE_ALSA=1 -DUSE_GIF=1 -DUSE_PNG=1 -DUSE_JPEG=1 -DUSE_ZLIB=1 -DUSE_BINK=1 -DUSE_INDEO3=1 -DUSE_FREETYPE2=1 -DUSE_CURL=1 -DUSE_TRANSLATION=1 -DUSE_RGB_COLOR=1 -DSCUMM_LITTLE_ENDIAN -Isrc -Isrc/engines -I/usr/include/freetype2
LDLIBS   ?= -lz -lpthread -lsamplerate -lasound -lmad -lvorbisfile -lFLAC -ljpeg -lpng -lmpeg2 -lgif -lfreetype -lcurl
LDFLAGS  ?=
TARGET   := $(BUILD)/bin/lolport
endif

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
# graphical launcher; the headless LoL port does not use it. On Windows the
# POSIX-only backends of the WINDOWS_EXCLUDE_DIRS list are out as well.
ifeq ($(PLATFORM),windows)
EXCLUDE_ARGS := $(foreach d,$(WINDOWS_EXCLUDE_DIRS),-e '^$(d)/') \
	$(foreach f,$(WINDOWS_EXCLUDE_FILES),-e '^$(f)$$')
else
EXCLUDE_ARGS := -e '^src/backends/saves/recorder/'
endif
SRCS := $(shell find src -name '*.cpp' | grep -v $(EXCLUDE_ARGS))
OBJS := $(patsubst src/%.cpp,$(BUILD)/obj/%.o,$(SRCS))
DEPS := $(OBJS:.o=.d)

$(TARGET): $(OBJS)
	@mkdir -p $(dir $@)
	$(CXX) $(LDFLAGS) $(OBJS) -o $@ $(LDLIBS)

$(BUILD)/obj/%.o: src/%.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

-include $(DEPS)

clean:
	rm -rf $(BUILD)

.PHONY: clean