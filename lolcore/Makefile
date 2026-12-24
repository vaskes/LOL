# lolcore — our own project on the LoL-specific code.
#
# The build has three layers:
#
#   lolcore/platform  our own utilities (String, Stream, Path, containers)
#   lolcore/data      the asset layer (the decomposed tree)
#   lolcore/game      the extracted game code
#
# and on top of them the host:
#
#   host/linux        the working host, so the core can be run and verified
#                     outside the engine
#
# The framework is not here: there is no ScummVM object in this link.

# The platform of the build.  linux is the test environment and stays the
# default: its flags are the ones of today, byte for byte.  windows is the
# x86_64 MinGW-w64 cross build; CROSS is the prefix of the cross compiler
# (x86_64-w64-mingw32- on the kit).
PLATFORM ?= linux
CROSS    ?=

# The version of the port: lolcore/VERSION holds it (one line).
# The same value goes into the Windows VERSIONINFO of the exe and is
# printed by --version on both platforms.
ifeq ($(origin VERSION),undefined)
VERSION := $(shell cat $(dir $(lastword $(MAKEFILE_LIST)))VERSION 2>/dev/null || echo 0.0.0)
endif
comma           := ,
VERSION_COMMA   := $(subst .,$(comma),$(VERSION).0)

# The host of the build.  host/windows has no sources yet (C009 brings it),
# so its list is empty there; this build does not create host/windows.
ifeq ($(PLATFORM),windows)
  HOST_DIR := host/windows
else
  HOST_DIR := host/linux
endif

# The compiler: for windows the cross one, unless the user gave their own
# CXX/CC.  make carries a built-in default (CXX=g++, CC=cc, origin "default"),
# so "undefined" never matches: a user override is a command line, environment
# or override value, and those are the only flavors that count here.
ifeq ($(PLATFORM),windows)
  ifeq ($(filter command line environment override,$(origin CXX)),)
    CXX := $(CROSS)g++
  endif
  ifeq ($(filter command line environment override,$(origin CC)),)
    CC  := $(CROSS)gcc
  endif
endif

CXX      ?= g++
CXXFLAGS ?= -std=c++17 -O1 -g -Wall -Wextra -Wno-unused-parameter \
            -I lolcore -I $(HOST_DIR) \
            -DENABLE_KYRA=1 -DENABLE_KYRA1=1 -DENABLE_LOL=1

# The version reaches the binaries: --version prints it, and the Windows
# resource carries it as FileVersion / ProductVersion.
CXXFLAGS += -DLOLCORE_VERSION='"$(VERSION)"'
LDFLAGS  ?=
LDLIBS   ?= -lz -lm

BUILD    := build
BINDIR   := $(BUILD)/bin
OBJDIR   := $(BUILD)/obj

# The Lua of the scripts of the game: the tree carries it, so the port does
# not depend on the Lua of the system.  The sources of the Lua are C.
CC        ?= cc
CFLAGS    ?= -std=c99 -O1 -w
LUA_DIR   := lolcore/extern/lua/src
# The libraries of the system (the files, the processes, the packages, the
# coroutines, the debug) are not part of the port: the scripts of the game do
# not need them, and the game does not want them.
LUA_SKIP  := linit.c loslib.c liolib.c loadlib.c lcorolib.c ldblib.c
LUA_SRCS  := $(filter-out $(addprefix $(LUA_DIR)/,$(LUA_SKIP)),$(wildcard $(LUA_DIR)/*.c))
LUA_OBJS  := $(patsubst %.c,$(OBJDIR)/%.o,$(LUA_SRCS))

PLATFORM_SRCS := \
	lolcore/platform/lol_string.cpp \
	lolcore/platform/lol_types.cpp \
	lolcore/platform/lol_stream.cpp \
	lolcore/platform/lol_text.cpp \
	lolcore/platform/lol_util.cpp

DATA_SRCS := \
	lolcore/data/lol_archive.cpp \
	lolcore/data/lol_container_index.cpp \
	lolcore/data/lol_decomposed_archive.cpp \
	lolcore/data/lol_file_tree_archive.cpp \
	lolcore/data/lol_search.cpp \
	lolcore/data/lol_md5.cpp \
	lolcore/data/lol_settings.cpp \
	lolcore/data/lol_thumbnail.cpp \
	lolcore/data/lol_audio.cpp \
	lolcore/data/lol_png.cpp \
	lolcore/data/lol_pack.cpp \
	lolcore/data/lol_fonts.cpp \
	lolcore/data/lol_tim.cpp \
	lolcore/data/lol_text_index.cpp \
	lolcore/data/lol_blocks.cpp \
	lolcore/data/lol_walls.cpp \
	lolcore/data/lol_maps.cpp \
	lolcore/data/lol_transparency.cpp \
	lolcore/data/lol_decorations.cpp \
	lolcore/data/lol_dip.cpp \
	lolcore/data/lol_finale.cpp \
	lolcore/data/lol_filedata.cpp \
	lolcore/data/lol_graphics_index.cpp

GAME_SRCS := $(shell find lolcore/game -name '*.cpp' | sort)

CORE_SRCS := \
	 lolcore/host/lol_debugger.cpp \
	 lolcore/host/lol_surface.cpp

# The host sources of the platform.  host/linux has the seven files of the
# working host; host/windows has none yet (C009 brings them), so the list is
# empty there and the Windows build of this card is the core only.
HOST_SRCS := $(wildcard $(HOST_DIR)/*.cpp)

# The window of the game is X11. The build works without it: the host
# stays headless and --interactive says that there is no X11.  The Windows
# build has no X11: the block is not run, so LOLCORE_HAVE_X11 is not defined.
ifneq ($(PLATFORM),windows)
X11_CFLAGS := $(shell pkg-config --cflags x11 2>/dev/null)
X11_LIBS   := $(shell pkg-config --libs x11 2>/dev/null)
ifneq ($(X11_LIBS),)
CXXFLAGS += -DLOLCORE_HAVE_X11=1 $(X11_CFLAGS)
LDLIBS   += $(X11_LIBS)
endif
endif

# The core objects: the four lists (platform, data, the core of lolcore/host,
# game) -- everything the engine needs, with no host.  The host objects are
# separate, so the names do not depend on the host.
CORE_OBJS := $(patsubst %.cpp,$(OBJDIR)/%.o,$(PLATFORM_SRCS) $(DATA_SRCS) $(CORE_SRCS) $(GAME_SRCS))
HOST_OBJS := $(patsubst %.cpp,$(OBJDIR)/%.o,$(HOST_SRCS))
# The resource of the Windows exe: VERSIONINFO (ProductName, ProductVersion,
# FileVersion, OriginalFilename).  Linux has no resource.
ifeq ($(PLATFORM),windows)
  RC_SRC  := host/windows/lolcore.rc
  RC_OBJ  := $(OBJDIR)/host/windows/lolcore.rc.o
else
  RC_SRC  :=
  RC_OBJ  :=
endif
OBJS      := $(CORE_OBJS) $(HOST_OBJS) $(RC_OBJ)
DEPS      := $(OBJS:.o=.d) $(LUA_OBJS:.o=.d)

ifeq ($(PLATFORM),windows)
  # The Windows link is static: the exe carries the runtime, no DLL.  The
  # target is the player of the story, lolcore.exe.
  LDFLAGS += -static -static-libgcc -static-libstdc++
  # The sound device of the host is the waveOut of winmm: a system DLL of
  # Windows, no runtime DLL comes with it (C011).
  LDLIBS += -lwinmm
  # The window of the game (C010): user32 is in the default libs of the
  # MinGW spec (-ladvapi32 -lshell32 -luser32 -lkernel32), gdi32 is not
  # (it comes in with -mwindows only): StretchDIBits and CreateDIBSection
  # need it, so it is added here, for the windows platform only.
  LDLIBS += -luser32 -lgdi32
  TARGET  := $(BINDIR)/lolcore.exe
else
  TARGET  := $(BINDIR)/lolcore
endif

all: independence $(TARGET)

# The core of the port -- platform, data, the core of lolcore/host, game and
# the Lua of the scripts -- without the host.  On Windows this is the whole
# cross build of this card (host/windows comes with C009).
core: $(CORE_OBJS) $(LUA_OBJS)

$(TARGET): $(OBJS) $(LUA_OBJS)
	@mkdir -p $(dir $@)
	$(CXX) $(OBJS) $(LUA_OBJS) -o $@ $(LDFLAGS) $(LDLIBS)

$(OBJDIR)/%.o: %.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -MMD -MP -c $< -o $@

# The VERSIONINFO of the Windows exe: windres turns the .rc into an object
# that the link puts into the resource section.  The version comes from
# lolcore/VERSION, so the metadata can never drift from the release.
$(OBJDIR)/host/windows/lolcore.rc.o: host/windows/lolcore.rc $(OBJDIR)/host/windows/lolcore_version.h
	@mkdir -p $(dir $@)
	$(CROSS)windres --codepage=65001 -I . -I $(dir $@) -i $< -o $@
# The version header of the Windows resource: lolcore/VERSION -> #defines.
# windres preprocesses the .rc itself, and its command-line -D does not
# reach the string values; the numbers come in as a header instead.
$(OBJDIR)/host/windows/lolcore_version.h: lolcore/VERSION FORCE
	@mkdir -p $(dir $@)
	@printf '#define LOLCORE_VERSION_STR "%s"\n#define LOLCORE_FILEVERSION %s\n#define LOLCORE_PRODUCTVERSION %s\n' '$(VERSION)' '$(VERSION_COMMA)' '$(VERSION_COMMA)' > $@

.PHONY: FORCE
FORCE:

# The Lua of the tree is C, not C++.
$(OBJDIR)/%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -MMD -MP -c $< -o $@

# The independence gate: no framework include and no framework symbol.
independence:
	@python3 lolcore/tools/check_independence.py

# The frame gate: the frame of the standalone build must be the frame of
# the oracle, byte for byte. The oracle is not part of this build, so the
# gate is run by hand, against the oracle of the repository.
#
# The parity is a gate only on the virtual clock: on the wall clock the
# frame of the game is not reproducible, not even for the oracle itself.
ORACLE ?= port/build/bin/lolport
FRAMES ?= 600

frame-gate:
	@python3 lolcore/tools/check_frame_reproducibility.py --frames $(FRAMES) --runs 2 --oracle $(ORACLE) --virtual-clock

# The journal of the playthrough: the host reads the log of the game and
# says where the game is. This target feeds the journal the lines the game
# prints and shows what the host would write out.
progress-check:
	@mkdir -p $(BUILD)/tools
	@g++ -std=c++11 -I host/linux -o $(BUILD)/tools/check_progress host/tools/check_progress.cpp host/linux/lol_progress_linux.cpp
	@$(BUILD)/tools/check_progress

# The check of the reader of the file of the tables of the engine: the
# reader has to give the bytes of the archive, byte for byte.
#
# V2FILE is the file of the tables; it is a reference and it is not in the
# tree, so it is given from outside.  When it is there, every table of it is
# compared with the bytes of the archive.
V2FILE ?=
json-reader-check:
	@mkdir -p $(BUILD)/tools
	@$(CXX) $(CXXFLAGS) lolcore/tools/check_staticres_json.cpp \
	    lolcore/game/resource/staticres_json.cpp \
	    lolcore/game/resource/lol_json.cpp \
	    -o $(BUILD)/tools/check_staticres_json
	@$(BUILD)/tools/check_staticres_json port/data/kyra.dat $(V2FILE)


# The check of the reader of the PNGs of the pack: the reader has to give
# the pixels of a picture of the pack exactly as they were written - the
# size, the mask of the transparency (0 or 255) and the colours of the
# palette of the scene (every colour of the picture is a colour of the
# palette, the picture carries no colour of its own).
#
# PNG is a picture of the pack, PALETTE the dump of the host (768 bytes),
# WIDTH and HEIGHT the size that the manifest of the pack says.
PNG      ?=
PALETTE  ?=
WIDTH    ?=
HEIGHT   ?=
png-reader-check:
	@mkdir -p $(BUILD)/tools
	@$(CXX) $(CXXFLAGS) lolcore/tools/check_png_reader.cpp \
	    lolcore/data/lol_png.cpp $(PLATFORM_SRCS) \
	    -o $(BUILD)/tools/check_png_reader $(LDLIBS)
	@$(BUILD)/tools/check_png_reader $(PNG) $(PALETTE) $(WIDTH) $(HEIGHT)


# The check of the surface of the screen of the host: the 8 bit path (the
# palette of the game of 1994) and the 32 bit path (the true colour of the
# pack of the PNGs).
#
# PNG is optional: when it is given, the picture of the pack is put on the
# surface and the surface is compared with the picture.
surface-rgba-check:
	@mkdir -p $(BUILD)/tools
	@$(CXX) $(CXXFLAGS) lolcore/tools/check_surface_rgba.cpp \
	    lolcore/host/lol_surface.cpp lolcore/data/lol_png.cpp $(PLATFORM_SRCS) \
	    -o $(BUILD)/tools/check_surface_rgba $(LDLIBS)
	@$(BUILD)/tools/check_surface_rgba $(PNG)

# The check of the index of the pack: the index has to give the picture of
# every member of the manifest, with the size and the mask of the
# transparency that the manifest says, and the lookup has to give the picture
# of the palette that a member is drawn under.
#
# MANIFEST is the manifest of the pack; the one of the rebake is the default,
# so the check runs on the pictures that are in the tree.
MANIFEST ?= docs/port/rebake/manifest.tsv
pack-reader-check:
	@mkdir -p $(BUILD)/tools
	@$(CXX) $(CXXFLAGS) lolcore/tools/check_pack_reader.cpp \
	    lolcore/data/lol_pack.cpp lolcore/data/lol_png.cpp \
	    lolcore/game/resource/lol_json.cpp $(PLATFORM_SRCS) \
	    -o $(BUILD)/tools/check_pack_reader $(LDLIBS)
	@$(BUILD)/tools/check_pack_reader $(MANIFEST)

# The oracle of the scripts: the interpreter of the port over the scripts of
# the game, with the calls of the engine replaced by the stubs of the table
# of tools/script_stubs.py.  The trace of the oracle and the trace of the
# translation into Lua have to be the same, word for word: that is the gate
# of the translation.
emc-trace-check:
	@python3 docs/port/acceptance/check_script_trace.py $(CURDIR)

# The runtime of the scripts in Lua: the port runs the scripts of the game in
# two ways, and the two runs have to give the same game: the same frames, the
# same log, the same sound.
#
# PORT is the port of the build, ROOT is the root of the assets.
PORT   ?= build/bin/lolcore
ROOT   ?= .
lua-runtime-check:
	@python3 docs/port/acceptance/check_script_runtime.py $(PORT) $(ROOT) $(FRAMES)
clean:
	rm -rf $(BUILD)

-include $(DEPS)

.PHONY: all core clean independence frame-gate progress-check json-reader-check png-reader-check surface-rgba-check pack-reader-check emc-trace-check lua-runtime-check
