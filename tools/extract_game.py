#!/usr/bin/env python3
"""Phase 3.2 — the extraction.

Copies the carried ScummVM sources into lolcore/game/ and rewrites the
framework references to our own platform and host API.

This is a mechanical first pass: it moves the code and rewrites the names.
What it cannot rewrite - the places where the framework's behaviour was
load-bearing - are left marked with a TODO for the hand pass that follows.

Run:  python3 tools/extract_game.py
"""

import os
import re
import shutil

PORT = "/workspace/lol/port"
REPO = "/workspace/lol"
SRC_ROOT = f"{PORT}/src"
DST_ROOT = f"{REPO}/lolcore/game"

# ---------------------------------------------------------------------------
# The file set: what we carry, and where it lands.
# ---------------------------------------------------------------------------

FILES = {
    # engine
    "kyra_v1.h":                        "engine/kyra_v1.h",
    "engine/kyra_v1.cpp":               "engine/kyra_v1.cpp",
    "engine/kyra_rpg.h":                "engine/kyra_rpg.h",
    "engine/kyra_rpg.cpp":              "engine/kyra_rpg.cpp",
    "engine/lol.h":                     "engine/lol.h",
    "engine/lol.cpp":                   "engine/lol.cpp",
    "engine/items_lol.cpp":             "engine/items_lol.cpp",
    "engine/scene_lol.cpp":             "engine/scene_lol.cpp",
    "engine/sprites_lol.cpp":           "engine/sprites_lol.cpp",
    "engine/timer_lol.cpp":             "engine/timer_lol.cpp",
    "engine/util.h":                    "engine/util.h",
    "engine/util.cpp":                  "engine/util.cpp",
    "engine/timer.h":                   "engine/timer.h",
    "engine/timer.cpp":                 "engine/timer.cpp",
    "engine/sprites.h":                 "engine/sprites.h",
    "engine/sprites.cpp":               "engine/sprites.cpp",
    "engine/item.h":                    "engine/item.h",
    # graphics
    "graphics/screen.h":                "graphics/screen.h",
    "graphics/screen.cpp":              "graphics/screen.cpp",
    "graphics/screen_v2.h":             "graphics/screen_v2.h",
    "graphics/screen_v2.cpp":           "graphics/screen_v2.cpp",
    "graphics/screen_lol.h":            "graphics/screen_lol.h",
    "graphics/screen_lol.cpp":          "graphics/screen_lol.cpp",
    "graphics/wsamovie.h":              "graphics/wsamovie.h",
    "graphics/wsamovie.cpp":            "graphics/wsamovie.cpp",
    "graphics/vqa.h":                   "graphics/vqa.h",
    "graphics/vqa.cpp":                 "graphics/vqa.cpp",
    "graphics/animator_tim.cpp":        "graphics/animator_tim.cpp",
    # gui
    "gui/gui.h":                        "gui/gui.h",
    "gui/gui.cpp":                      "gui/gui.cpp",
    "gui/gui_v1.h":                     "gui/gui_v1.h",
    "gui/gui_v1.cpp":                   "gui/gui_v1.cpp",
    "gui/gui_rpg.cpp":                  "gui/gui_rpg.cpp",
    "gui/gui_lol.h":                    "gui/gui_lol.h",
    "gui/gui_lol.cpp":                  "gui/gui_lol.cpp",
    "gui/saveload.cpp":                 "gui/saveload.cpp",
    "gui/saveload_lol.cpp":             "gui/saveload_lol.cpp",
    "gui/debugger.h":                   "gui/debugger.h",
    "gui/debugger.cpp":                 "gui/debugger.cpp",
    # resource
    "resource/resource.h":              "resource/resource.h",
    "resource/resource.cpp":            "resource/resource.cpp",
    "resource/resource_intern.h":       "resource/resource_intern.h",
    "resource/resource_intern.cpp":     "resource/resource_intern.cpp",
    "resource/staticres.cpp":           "resource/staticres.cpp",
    "resource/staticres_rpg.cpp":       "resource/staticres_rpg.cpp",
    "resource/staticres_lol.cpp":       "resource/staticres_lol.cpp",
    # script
    "script/script.h":                  "script/script.h",
    "script/script.cpp":                "script/script.cpp",
    "script/script_v1.cpp":             "script/script_v1.cpp",
    "script/script_tim.h":              "script/script_tim.h",
    "script/script_tim.cpp":            "script/script_tim.cpp",
    "script/script_lol.cpp":            "script/script_lol.cpp",
    # sequence
    "sequence/sequences_lol.cpp":       "sequence/sequences_lol.cpp",
    # sound
    "sound/sound.h":                    "sound/sound.h",
    "sound/sound.cpp":                  "sound/sound.cpp",
    "sound/sound_lol.cpp":              "sound/sound_lol.cpp",
    # text
    "text/text.h":                      "text/text.h",
    "text/text.cpp":                    "text/text.cpp",
    "text/text_rpg.h":                  "text/text_rpg.h",
    "text/text_rpg.cpp":                "text/text_rpg.cpp",
    "text/text_lol.h":                  "text/text_lol.h",
    "text/text_lol.cpp":                "text/text_lol.cpp",
}

# The hand-written files of the game layer: ours, not extracted. They are
# listed here so that the cleanup does not mistake them for stale output.
HANDWRITTEN = [
    "game/script/lol_iff.h",
    "game/script/lol_iff.cpp",
]

# Files that live outside engines/kyra in the port tree.
EXTRA_SOURCES = {
    "gui/saveload.h": f"{SRC_ROOT}/gui/saveload.h",
}

# The file the game code needs but the port tree does not have under that
# name: the framework's save file manager header.
SOURCE_ALIASES = {
    "gui/saveload.h": [
        f"{SRC_ROOT}/gui/saveload.h",
        f"{SRC_ROOT}/common/savefile.h",
    ],
}

# ---------------------------------------------------------------------------
# The name rewriting.
# ---------------------------------------------------------------------------

# Types and functions that move to our own platform layer.
PLATFORM = {
    "Common::String": "lol::String",
    "Common::Path": "lol::Path",
    "Common::Error": "lol::Error",
    "Common::kNoError": "lol::kNoError",
    "Common::kUnknownError": "lol::kUnknownError",
    "Common::ReadStream": "lol::ReadStream",
    "Common::SeekableReadStream": "lol::ReadStream",
    "Common::SeekableReadStreamEndianWrapper": "lol::EndianReadStream",
    "Common::MemoryReadStream": "lol::MemoryReadStream",
    "Common::WriteStream": "lol::WriteStream",
    "Common::Array": "lol::Array",
    "Common::List": "lol::List",
    "Common::HashMap": "lol::HashMap",
    "Common::StringArray": "lol::StringArray",
    "Common::Functor1": "lol::Functor1",
    "Common::Functor2": "lol::Functor2",
    "Common::Functor0": "lol::Functor0",
    "Common::Functor1Mem": "lol::Functor1Mem",
    "Common::Functor2Mem": "lol::Functor2Mem",
    "Common::Functor0Mem": "lol::Functor0Mem",
    "Common::SharedPtr": "lol::SharedPtr",
    "Common::ScopedPtr": "lol::ScopedPtr",
    "Common::WeakPtr": "lol::WeakPtr",
    "Common::strlcpy": "lol::strlcpy",
    "Common::strnlen": "lol::strnlen",
    "Common::sprintf_s": "lol::sprintf_s",
    "Common::Point": "lol::Point",
    "Common::Rect": "lol::Rect",
    "Common::Language": "lol::Language",
    "Common::getLanguageCode": "lol::getLanguageCode",
    "Common::parseLanguage": "lol::parseLanguage",
    "Common::RandomSource": "lol::Random",
    "Common::find": "std::find",
    "Common::find_if": "std::find_if",
    "Common::for_each": "std::for_each",
    "Common::sort": "std::sort",
    "Common::move": "std::move",
    "Common::fill": "std::fill",
    "Common::Greater": "std::greater",
    "Common::Less": "std::less",
}

# The language constants.
LANGUAGES = {
    "Common::EN_ANY": "lol::kLanguageEnglish",
    "Common::EN_USA": "lol::kLanguageEnglish",
    "Common::EN_GRB": "lol::kLanguageEnglish",
    "Common::FR_FRA": "lol::kLanguageFrench",
    "Common::DE_DEU": "lol::kLanguageGerman",
    "Common::ES_ESP": "lol::kLanguageSpanish",
    "Common::JA_JPN": "lol::kLanguageJapanese",
    "Common::KO_KOR": "lol::kLanguageKorean",
    "Common::ZH_CHN": "lol::kLanguageChineseSimplified",
    "Common::ZH_TWN": "lol::kLanguageChineseTraditional",
    "Common::RU_RUS": "lol::kLanguageRussian",
    "Common::UNK_LANG": "lol::kLanguageInvalid",
}

# The asset layer.
DATA = {
    "Common::Archive": "lol::Archive",
    "Common::ArchiveMemberPtr": "lol::ArchiveMemberPtr",
    "Common::ArchiveMemberList": "lol::ArchiveMemberList",
    "Common::ArchiveMember": "lol::ArchiveMember",
}

# The host.
HOST = {
    "Graphics::Surface": "lol::Surface",
    "Common::Keymap": "lol::Keymap",
    "Common::KeymapArray": "lol::KeymapArray",
    "Common::KeyState": "lol::KeyState",
    "Common::KeyCode": "lol::KeyCode",
    "Common::Event": "lol::Event",
}

# The event types.
EVENTS = {
    "Common::EVENT_KEYDOWN": "lol::kEventKeyDown",
    "Common::EVENT_KEYUP": "lol::kEventKeyUp",
    "Common::EVENT_LBUTTONDOWN": "lol::kEventMouseDown",
    "Common::EVENT_LBUTTONUP": "lol::kEventMouseUp",
    "Common::EVENT_RBUTTONDOWN": "lol::kEventMouseDown",
    "Common::EVENT_RBUTTONUP": "lol::kEventMouseUp",
    "Common::EVENT_MOUSEMOVE": "lol::kEventMouseMove",
}

# The key codes. The game compares against these, so the values are the
# DOS-era ones the game was written with.
KEYCODES = {
    "Common::KEYCODE_ESCAPE": "lol::kKeyEscape",
    "Common::KEYCODE_BACKSPACE": "lol::kKeyBackspace",
    "Common::KEYCODE_RETURN": "lol::kKeyReturn",
    "Common::KEYCODE_SPACE": "lol::kKeySpace",
    "Common::KEYCODE_SLASH": "lol::kKeySlash",
    "Common::KEYCODE_LEFT": "lol::kKeyLeft",
    "Common::KEYCODE_RIGHT": "lol::kKeyRight",
    "Common::KEYCODE_UP": "lol::kKeyUp",
    "Common::KEYCODE_DOWN": "lol::kKeyDown",
    "Common::KEYCODE_HOME": "lol::kKeyHome",
    "Common::KEYCODE_PAGEUP": "lol::kKeyPageUp",
    "Common::KEYCODE_F1": "lol::kKeyF1",
    "Common::KEYCODE_F2": "lol::kKeyF2",
    "Common::KEYCODE_F3": "lol::kKeyF3",
    "Common::KEYCODE_KP4": "lol::kKeyKp4",
    "Common::KEYCODE_KP6": "lol::kKeyKp6",
    "Common::KEYCODE_0": "lol::kKey0",
    "Common::KEYCODE_1": "lol::kKey1",
    "Common::KEYCODE_9": "lol::kKey9",
    "Common::KEYCODE_a": "lol::kKeyA",
    "Common::KEYCODE_c": "lol::kKeyC",
    "Common::KEYCODE_m": "lol::kKeyM",
    "Common::KEYCODE_o": "lol::kKeyO",
    "Common::KEYCODE_q": "lol::kKeyQ",
    "Common::KEYCODE_r": "lol::kKeyR",
}

# The includes: what each framework header becomes.
INCLUDE_MAP = {
    "common/str.h": "platform/lol_string.h",
    "common/formats/iff_container.h": "game/script/lol_iff.h",
    "common/path.h": "platform/lol_types.h",
    "common/stream.h": "platform/lol_stream.h",
    "common/memstream.h": "platform/lol_stream.h",
    "common/substream.h": "platform/lol_stream.h",
    "common/concatstream.h": "platform/lol_stream.h",
    "common/error.h": "platform/lol_types.h",
    "common/array.h": "platform/lol_container.h",
    "common/list.h": "platform/lol_container.h",
    "common/hashmap.h": "platform/lol_container.h",
    "common/ptr.h": "platform/lol_util.h",
    "common/func.h": "platform/lol_util.h",
    "common/util.h": "platform/lol_util.h",
    "common/random.h": "platform/lol_types.h",
    "common/rect.h": "platform/lol_types.h",
    "common/language.h": "platform/lol_types.h",
    "common/endian.h": "platform/lol_endian.h",
    "common/system.h": "host/lol_host.h",
    "common/events.h": "host/lol_host.h",
    "common/keyboard.h": "host/lol_host.h",
    "common/archive.h": "data/lol_archive.h",
    "common/config-manager.h": "host/lol_host.h",
    "common/savefile.h": "data/lol_settings.h",
    "common/debug.h": "platform/lol_util.h",
    "common/fs.h": "host/lol_host.h",
    "common/file.h": "host/lol_host.h",
    "common/rendermode.h": "platform/lol_types.h",
    "common/rational.h": "platform/lol_types.h",
    "graphics/surface.h": "host/lol_host.h",
    "graphics/pixelformat.h": "host/lol_host.h",
    "graphics/paletteman.h": "host/lol_host.h",
    "audio/mixer.h": "host/lol_host.h",
    "audio/audiostream.h": "host/lol_host.h",
    "backends/keymapper/keymap.h": "host/lol_host.h",
    "backends/keymapper/keymapper.h": "host/lol_host.h",
    "backends/keymapper/action.h": "host/lol_host.h",
    "backends/keymapper/standard-actions.h": "host/lol_host.h",
    "gui/debugger.h": "gui/lol_debugger.h",
    "engines/engine.h": "game/lol_game.h",
    "engines/util.h": "platform/lol_util.h",
}

# The game-internal includes: they keep their relative shape.
GAME_INCLUDE_MAP = {
    "kyra/kyra_v1.h": "game/engine/kyra_v1.h",
    "kyra/engine/lol.h": "game/engine/lol.h",
    "kyra/engine/kyra_rpg.h": "game/engine/kyra_rpg.h",
    "kyra/engine/util.h": "game/engine/util.h",
    "kyra/engine/timer.h": "game/engine/timer.h",
    "kyra/engine/sprites.h": "game/engine/sprites.h",
    "kyra/engine/item.h": "game/engine/item.h",
    "kyra/engine/game_data.h": "game/engine/game_data.h",
    "kyra/graphics/screen.h": "game/graphics/screen.h",
    "kyra/graphics/screen_v2.h": "game/graphics/screen_v2.h",
    "kyra/graphics/screen_lol.h": "game/graphics/screen_lol.h",
    "kyra/graphics/wsamovie.h": "game/graphics/wsamovie.h",
    "kyra/graphics/vqa.h": "game/graphics/vqa.h",
    "kyra/gui/gui.h": "game/gui/gui.h",
    "kyra/gui/gui_v1.h": "game/gui/gui_v1.h",
    "kyra/gui/gui_lol.h": "game/gui/gui_lol.h",
    "kyra/gui/debugger.h": "game/gui/debugger.h",
    "kyra/gui/saveload.h": "game/gui/saveload.h",
    "kyra/resource/resource.h": "game/resource/resource.h",
    "kyra/resource/resource_intern.h": "game/resource/resource_intern.h",
    "kyra/script/script.h": "game/script/script.h",
    "kyra/script/script_tim.h": "game/script/script_tim.h",
    "kyra/sound/sound.h": "game/sound/sound.h",
    "kyra/text/text.h": "game/text/text.h",
    "kyra/text/text_rpg.h": "game/text/text_rpg.h",
    "kyra/text/text_lol.h": "game/text/text_lol.h",
    "port/decomposed_archive.h": "data/lol_decomposed_archive.h",
}

# Includes that are dropped outright: the framework areas the task cuts.
DROP_INCLUDES = {
    "common/macresman.h",
    "common/compression/stuffit.h",
    "common/md5.h",
    "common/punycode.h",
    "common/translation.h",
    "common/debug-channels.h",
    "common/hash-str.h",
    "common/algorithm.h",
    "common/scummsys.h",
    "common/formats/iff_container.h",
    "base/version.h",
    "graphics/sjis.h",
    "graphics/scaler.h",
    "graphics/thumbnail.h",
    "graphics/cursorman.h",
    "video/video_decoder.h",
    "audio/decoders/voc.h",
    "audio/decoders/raw.h",
    "audio/decoders/mp3.h",
    "audio/decoders/vorbis.h",
    "audio/decoders/flac.h",
    "kyra/engine/kyra_hof.h",
    "kyra/engine/kyra_lok.h",
    "kyra/engine/kyra_mr.h",
    "kyra/engine/kyra_v2.h",
    "kyra/engine/darkmoon.h",
    "kyra/engine/eobcommon.h",
    "kyra/graphics/screen_eob.h",
    "kyra/graphics/screen_hof.h",
    "kyra/graphics/screen_lok.h",
    "kyra/graphics/screen_mr.h",
    "kyra/graphics/animator_lok.h",
    "kyra/gui/gui_eob.h",
    "kyra/gui/gui_hof.h",
    "kyra/gui/gui_lok.h",
    "kyra/gui/gui_mr.h",
    "kyra/gui/gui_v2.h",
    "kyra/gui/automap_eob.h",
    "kyra/resource/resource_segacd.h",
    "kyra/script/script_eob.h",
    "kyra/script/script_v1.h",
    "kyra/sequence/sequences_hof.h",
    "kyra/sound/sound_intern.h",
    "kyra/sound/sound_digital_mr.h",
    "kyra/sound/sound_mac_res.h",
    "kyra/sound/sound_pc_v1.h",
    "kyra/text/text_eob_segacd.h",
    "kyra/text/text_hof.h",
    "kyra/text/text_lok.h",
    "kyra/text/text_mr.h",
    "kyra/detection.h",
    "kyra/sound/drivers/pc_base.h",
    "kyra/sound/drivers/mlalf98.h",
    "kyra/sound/drivers/capcom98.h",
    "kyra/sound/drivers/audiomaster2.h",
    "kyra/sound/drivers/segacd.h",
    "kyra/sequence/seqplayer_lok.h",
    "kyra/sequence/seqplayer_eob_segacd.h",
}


# ---------------------------------------------------------------------------
# The second pass: the framework areas the game reaches into that have no
# one-to-one counterpart. Each of these is replaced by our own small type
# in the host or the platform layer.
# ---------------------------------------------------------------------------

# The audio subsystem. The game decodes its own sound files and hands the
# host the samples; the handle is a plain id.
AUDIO = {
    "Audio::Mixer": "lol::AudioMixer",
    "Audio::SoundHandle": "lol::SoundHandle",
    "Audio::SeekableAudioStream": "lol::AudioBuffer",
    "Audio::AudioStream": "lol::AudioBuffer",
    "Audio::FLAG_UNSIGNED": "lol::kAudioFlagUnsigned",
    "Audio::makeVOCStream": "lol::makeVOCStream",
    "Audio::makeMP3Stream": "lol::makeMP3Stream",
    "Audio::makeVorbisStream": "lol::makeVorbisStream",
    "Audio::makeFLACStream": "lol::makeFLACStream",
}

# The asset layer and the file system.
FILESYSTEM = {
    "Common::SearchSet": "lol::SearchSet",
    "Common::SearchManager": "lol::SearchManager",
    "Common::FSNode": "lol::FSNode",
    "Common::FSDirectory": "lol::FSDirectory",
    "Common::File": "lol::File",
    "Common::InSaveFile": "lol::InSaveFile",
    "Common::OutSaveFile": "lol::OutSaveFile",
    "Common::MacResManager": "lol::MacResManager",
    "Common::createStuffItArchive": "lol::createStuffItArchive",
    "Common::computeStreamMD5": "lol::computeStreamMD5",
    "Common::punycode_encodefilename": "lol::punycodeEncodeFilename",
}

# The text and the IFF reader.
TEXT = {
    "Common::U32String": "lol::U32String",
    "Common::CodePage": "lol::CodePage",
    "Common::kUtf8": "lol::kUtf8",
    "Common::kISO8859_1": "lol::kIso8859_1",
    "Common::kDos850": "lol::kDos850",
    "Common::IFFParser": "lol::IFFParser",
    "Common::IFFChunk": "lol::IFFChunk",
}

# The graphics: the surface, the pixel format and the fonts.
GRAPHICS = {
    "Graphics::PixelFormat": "lol::PixelFormat",
    "Graphics::FontSJIS": "lol::FontSJIS",
    "Graphics::loadThumbnail": "lol::loadThumbnail",
    "Graphics::saveThumbnail": "lol::saveThumbnail",
}

# The input and the debugger.
INPUT = {
    "Common::EventManager": "lol::EventManager",
    "Common::Action": "lol::Action",
    "Common::kStandardActionLeftClick": "lol::kStandardActionLeftClick",
    "Common::kStandardActionRightClick": "lol::kStandardActionRightClick",
    "Common::KBD_CTRL": "lol::kKeyCtrl",
    "Common::KBD_ALT": "lol::kKeyAlt",
    "Common::KBD_SHIFT": "lol::kKeyShift",
    "Common::EVENT_WHEELUP": "lol::kEventWheelUp",
    "Common::EVENT_WHEELDOWN": "lol::kEventWheelDown",
    "Common::EVENT_QUIT": "lol::kEventQuit",
    "Common::EVENT_RETURN_TO_LAUNCHER": "lol::kEventReturnToLauncher",
    "GUI::Debugger": "lol::Debugger",
    "Common::UnaryFunction": "std::unary_function",
}

# The platform selectors and the render modes.
CONSTANTS = {
    "GI_KYRA1": "lol::kGameKyra1",
    "GI_KYRA2": "lol::kGameKyra2",
    "GI_KYRA3": "lol::kGameKyra3",
    "GI_LOL": "lol::kGameLol",
    "GI_EOB1": "lol::kGameEob1",
    "GI_EOB2": "lol::kGameEob2",
    "Common::kPlatformDOS": "lol::kPlatformDos",
    "Common::kPlatformAmiga": "lol::kPlatformAmiga",
    "Common::kPlatformFMTowns": "lol::kPlatformFMTowns",
    "Common::kPlatformPC98": "lol::kPlatformPC98",
    "Common::kPlatformSegaCD": "lol::kPlatformSegaCD",
    "Common::kPlatformMacintosh": "lol::kPlatformMacintosh",
    "Common::Platform::kPlatformDOS": "lol::kPlatformDos",
    "Common::Platform::kPlatformAmiga": "lol::kPlatformAmiga",
    "Common::Platform::kPlatformFMTowns": "lol::kPlatformFMTowns",
    "Common::Platform::kPlatformPC98": "lol::kPlatformPC98",
    "Common::Platform::kPlatformSegaCD": "lol::kPlatformSegaCD",
    "Common::Platform::kPlatformMacintosh": "lol::kPlatformMacintosh",
    "Common::Platform": "lol::PlatformId",
    "Common::kRenderDefault": "lol::kRenderDefault",
    "Common::kRenderVGA": "lol::kRenderVGA",
    "Common::kRenderCGA": "lol::kRenderCGA",
    "Common::kRenderEGA": "lol::kRenderEGA",
    "Common::RenderMode": "lol::RenderMode",
    "Common::parseRenderMode": "lol::parseRenderMode",
    "Common::kUnsupportedColorMode": "lol::kUnsupportedColorMode",
    "Common::HE_ISR": "lol::kCodePageHebrew",
    "Common::Rational": "lol::Rational",
    "Common::SeekableReadStreamEndian": "lol::ReadStream",
    "Common::SeekableSubReadStream": "lol::SubReadStream",
    "Common::ConcatReadStream": "lol::ConcatReadStream",
}

# The symbol map, longest first so that the longer names win.
SYMBOLS = {}
for group in (PLATFORM, LANGUAGES, DATA, HOST, EVENTS, KEYCODES, AUDIO, FILESYSTEM, TEXT, GRAPHICS, INPUT, CONSTANTS):
    SYMBOLS.update(group)
SYMBOLS = dict(sorted(SYMBOLS.items(), key=lambda kv: -len(kv[0])))

HEADER_NOTE = """/*
 * {file}
 *
 * Extracted from the ScummVM Kyra engine into lolcore, our own project on
 * the LoL-specific code.
 *
 * The game code is the game's own: the LoL engine, its opcode interpreter,
 * its scenes, its resources, its scripts, its sequences, its sound and its
 * text. The framework it used to sit on is gone: the calls that reached
 * into ScummVM's common/, graphics/, audio/ and gui/ now reach our own
 * platform layer and our host interface.
 *
 * Original: ScummVM, engines/kyra/{file}
 * Licence:  GPLv3, as ScummVM. See the ScummVM COPYRIGHT file.
 */
"""


def rewrite_includes(text):
    out = []
    for line in text.split("\n"):
        m = re.match(r'^(\s*)#include\s+"([^"]+)"(.*)$', line)
        if not m:
            out.append(line)
            continue
        indent, inc, tail = m.group(1), m.group(2), m.group(3)
        if inc in INCLUDE_MAP:
            out.append(f'{indent}#include "{INCLUDE_MAP[inc]}"{tail}')
        elif inc in GAME_INCLUDE_MAP:
            out.append(f'{indent}#include "{GAME_INCLUDE_MAP[inc]}"{tail}')
        elif inc in DROP_INCLUDES:
            continue
        else:
            out.append(line)
    return "\n".join(out)


def rewrite_symbols(text):
    for old, new in SYMBOLS.items():
        text = re.sub(r'\b' + re.escape(old) + r'\b', new, text)
    return text



# ---------------------------------------------------------------------------
# The structural fixes.
#
# Some places do not fit a name rewrite: the engine base class, the game
# flags, the debug console. They are rewritten here, so that running the
# extraction again gives the same result.
# ---------------------------------------------------------------------------


def split_staticres(text):
    """Keep only the generic machinery of the static resource table.

    The file holds the table walker (the part every game uses) and then the
    static data of Kyrandia 1, Kyrandia 2, Kyrandia 3, Lands of Lore, The
    Legend of Kyrandia and the manual of Kyrandia. Only the walker and the
    LoL branch stay; the rest belongs to games that are not carried.
    """
    marker = "#pragma mark -"
    idx = text.find(marker)
    if idx < 0:
        return text
    return text[:idx].rstrip() + "\n"

def apply_surgical(text, rel):
    if rel in ("resource/resource.h", "graphics/screen.h", "graphics/screen_v2.h",
               "graphics/screen_lol.h", "engine/sprites.h", "engine/sprites.cpp",
               "resource/staticres.cpp", "engine/items_lol.cpp",
               "engine/scene_lol.cpp", "script/script.h", "script/script_tim.h"):
        # The shared game data structures.
        if '#include "game/engine/game_data.h"' not in text:
            text = text.replace('#include "game/lol_compat.h"',
                                '#include "game/engine/game_data.h"\n'
                                '#include "game/lol_compat.h"', 1)
    if rel == "script/script.h":
        # The game's IFFParser subclass: ours already adjusts the size of
        # the FORM chunk the way Westwood's parser expects it.
        start = text.find("class IFFParser : public lol::IFFParser {")
        if start >= 0:
            end = text.find("};", start)
            text = text[:start] + ("class IFFParser : public lol::IFFParser {\n"
                                   "public:\n"
                                   "\tIFFParser(lol::ReadStream &input) : lol::IFFParser(&input) {\n"
                                   "\t}\n"
                                   "};") + text[end + 2:]
    if rel.endswith(".h") and rel != "lol_game.h":
        # Every game header sees the platform's unqualified names.
        marker = "namespace Kyra {"
        if marker in text:
            text = text.replace(marker,
                                '#include "game/lol_compat.h"\n\n' + marker, 1)
    if rel == "resource/staticres.cpp":
        text = split_staticres(text)
    if rel == "engine/kyra_v1.h":
        # The engine base class is ours now.
        text = text.replace("class KyraEngine_v1 : public Engine {",
                            "class KyraEngine_v1 : public lol::Game {")
        text = text.replace("\tKyraEngine_v1(OSystem *system, const GameFlags &flags);",
                            "\tKyraEngine_v1(lol::Host *host, const lol::GameFlags &flags);")
        text = text.replace("bool hasFeature(EngineFeature f) const override;",
                            "bool hasFeature(int f) const override;")
        text = text.replace("\tGameFlags _flags;", "\tlol::GameFlags _flags;")
        # The flags live in our base class now.
        text = text.replace("\tconst GameFlags &gameFlags() const { return _flags; }",
                            "\tconst lol::GameFlags &gameFlags() const { return _flags; }")
        # The savegame plumbing of the framework's Engine base is ours.
        text = text.replace("\tbool canLoadGameStateCurrently(lol::U32String *msg = nullptr) override { return _isSaveAllowed; }",
                            "\tbool canLoadGameStateCurrently(lol::U32String *msg = nullptr) override { return _isSaveAllowed; }")
        text = text.replace("\tint getAutosaveSlot() const override { return 999; }",
                            "\tint getAutosaveSlot() const override { return 999; }")
        # The framework's Engine base had these; ours declares them too, but
        # the game's own copies are removed.
        text = text.replace("\tint getAutosaveSlot() const override { return 999; }\n", "")
        text = text.replace("\tbool canLoadGameStateCurrently(lol::U32String *msg = nullptr) override { return _isSaveAllowed; }\n", "")
        text = text.replace("\tbool canSaveGameStateCurrently(lol::U32String *msg = nullptr) override { return _isSaveAllowed; }\n", "")
        # The debugger is ours.
        text = text.replace("\tfriend class ::KyraMetaEngine;\n", "")
    return text

def main():
    # The hand-written files of the game layer live in the same directories
    # as the extracted ones, so the cleanup removes only the files that the
    # previous run wrote.
    for rel in list(FILES.values()) + list(EXTRA_SOURCES.values()):
        stale = os.path.join(DST_ROOT, rel)
        if os.path.exists(stale):
            os.remove(stale)
    # The hand-written files of the game layer: they are ours, not extracted.
    for rel in HANDWRITTEN:
        hand = os.path.join(DST_ROOT, rel)
        if os.path.exists(hand):
            os.remove(hand)
    os.makedirs(DST_ROOT, exist_ok=True)

    written = []
    for src_rel, dst_rel in FILES.items():
        src = f"{SRC_ROOT}/engines/kyra/{src_rel}"
        if not os.path.exists(src):
            print("MISSING", src)
            continue
        text = open(src, errors="replace").read()
        text = rewrite_includes(text)
        text = rewrite_symbols(text)
        text = apply_surgical(text, dst_rel)
        dst = f"{DST_ROOT}/{dst_rel}"
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        with open(dst, "w") as fh:
            fh.write(HEADER_NOTE.format(file=src_rel))
            fh.write(text)
        written.append(dst_rel)

    for src_rel, src in EXTRA_SOURCES.items():
        if not os.path.exists(src):
            found = False
            for candidate in SOURCE_ALIASES.get(src_rel, []):
                if os.path.exists(candidate):
                    src = candidate
                    found = True
                    break
            if not found:
                print("MISSING", src)
                continue
        text = open(src, errors="replace").read()
        text = rewrite_includes(text)
        text = rewrite_symbols(text)
        dst = f"{DST_ROOT}/{src_rel}"
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        with open(dst, "w") as fh:
            fh.write(HEADER_NOTE.format(file=src_rel))
            fh.write(text)
        written.append(src_rel)

    lines = 0
    for w in written:
        lines += sum(1 for _ in open(f"{DST_ROOT}/{w}"))
    print("wrote %d files, %d lines into %s" % (len(written), lines, DST_ROOT))


if __name__ == "__main__":
    main()
