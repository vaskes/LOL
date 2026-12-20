#!/bin/bash
# The portable build of the port of Lands of Lore: The Throne of Chaos.
#
#   ./build.sh [options]
#
# The script builds a runnable tree of the port out of a copy of the game.
# It is portable: every dependency of the build is looked up on the machine,
# and when one of them is not there the script says what is missing and how to
# give it.  There is no path of any sandbox in the script: the folders of the
# tools of the machine are searched, not written down.
#
# The options:
#
#   --tree DIR   the tree of the port to build (by default the tree of the
#                script, or $LOL_ROOT, or ~/loltest/LOL)
#   --fresh      build a fresh clone of the repository: the tree that is there
#                goes away only when the new tree is ready and built
#   --in-place   build the tree that is there (no clone at all)
#   --deps       print the dependencies that were found and stop
#   --no-run     build the tree and print the command of the run
#   --run        build the tree and run the game (the default)
#   --help       this text
#
# The environment:
#
#   LOL_ROOT     the tree of the port (the same as --tree)
#   LOL_URL      the repository of the clone
#                (https://github.com/vaskes/LOL.git by default)
#   ISO_DIR      the folder DATA/ of the disc of 1994 (the files of the game)
#   SCUMMVM_SRC  the source of ScummVM 2026.4.0
#   AUDIO_TOOLS  the folder with xmi2mid and mididump of libADLMIDI
#   SF2_BANK     the bank of the General MIDI (FluidR3_GM.sf2)
#   MT32_ROMS    the folder with the ROM images of the MT-32
#   MT32_TOOL    the renderer of them (mt32emu-smf2wav of MUNT)
#   JOBS         the number of the jobs of the build
#   RUN=0        build the tree and stop (the command of the run is printed)
#
# The file of the configuration:
#
#   The paths of the dependencies can be written down in one file, so that
#   they are not scattered over the machine:
#
#     ~/.lol-build.env      the configuration of the player
#     build.env             the configuration of the tree (beside the script
#                           or in the tree of the port)
#
#   The lines of the file are NAME=VALUE, and the names are the names of the
#   variables of the environment above.  The value of the environment wins
#   over the value of the file.  The file build.env.sample is an example.
#
# The examples:
#
#   ./build.sh                        the tree of the script, in place
#   ./build.sh --fresh                a fresh clone, built from scratch
#   ./build.sh --tree ~/loltest/LOL   the tree of the port, in place
#   ./build.sh --deps                 what is on the machine
set -u

SELF=$(readlink -f "$0" 2>/dev/null || echo "$0")
SELF_DIR=$(cd "$(dirname "$SELF")" && pwd)

# ------------------------------------------------- the file of the configuration

FILE_ISO_DIR=""
FILE_SCUMMVM_SRC=""
FILE_AUDIO_TOOLS=""
FILE_SF2_BANK=""
FILE_MT32_ROMS=""
FILE_MT32_TOOL=""
FILE_LOL_ROOT=""
FILE_LOL_URL=""
FILE_RUN=""
FILE_JOBS=""
CONFIG_FILES=""

# The file is read, not executed: only the names that are written down here
# are taken, and the value of the environment wins over the value of the file.
load_config_file() {
    local file="$1" line name value
    [ -f "$file" ] || return 1
    CONFIG_FILES="$CONFIG_FILES $file"
    while IFS= read -r line || [ -n "$line" ]; do
        case "$line" in
            *" #"*) line=${line%% #*} ;;
        esac
        line=${line#"${line%%[![:space:]]*}"}
        case "$line" in
            *=*) ;;
            *) continue ;;
        esac
        name=${line%%=*}
        value=${line#*=}
        value=${value%"${value##*[![:space:]]}"}
        value=${value#\"}; value=${value%\"}
        value=${value#\'}; value=${value%\'}
        case "$name" in
            ISO_DIR)     FILE_ISO_DIR="$value" ;;
            SCUMMVM_SRC) FILE_SCUMMVM_SRC="$value" ;;
            AUDIO_TOOLS) FILE_AUDIO_TOOLS="$value" ;;
            SF2_BANK)    FILE_SF2_BANK="$value" ;;
            MT32_ROMS)   FILE_MT32_ROMS="$value" ;;
            MT32_TOOL)   FILE_MT32_TOOL="$value" ;;
            LOL_ROOT)    FILE_LOL_ROOT="$value" ;;
            LOL_URL)     FILE_LOL_URL="$value" ;;
            RUN)         FILE_RUN="$value" ;;
            JOBS)        FILE_JOBS="$value" ;;
        esac
    done < "$file"
    return 0
}

load_config_file "$HOME/.lol-build.env" || true
load_config_file "$SELF_DIR/build.env" || true

LOL_URL=${LOL_URL:-${FILE_LOL_URL:-https://github.com/vaskes/LOL.git}}
LOL_ROOT=${LOL_ROOT:-${FILE_LOL_ROOT:-}}
TREE=""
MODE=""
RUN_GAME=${RUN:-${FILE_RUN:-1}}
DEPS_ONLY=0

usage() {
    sed -n '2,/^set -u$/p' "$SELF" | sed '$d' | sed 's/^# \{0,1\}//'
}

fail() {
    echo "build.sh: $*" >&2
    exit 1
}

# ------------------------------------------------------------------ options

while [ $# -gt 0 ]; do
    case "$1" in
        --tree)
            [ $# -ge 2 ] || fail "--tree needs a folder"
            TREE="$2"; shift 2 ;;
        --tree=*)   TREE="${1#--tree=}"; shift ;;
        --fresh)    MODE=fresh; shift ;;
        --in-place) MODE=in-place; shift ;;
        --deps)     DEPS_ONLY=1; shift ;;
        --no-run)   RUN_GAME=0; shift ;;
        --run)      RUN_GAME=1; shift ;;
        -h|--help)  usage; exit 0 ;;
        *) echo "build.sh: unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
done

if [ -z "$TREE" ]; then
    if [ -n "$LOL_ROOT" ]; then
        TREE="$LOL_ROOT"
    elif [ -f "$SELF_DIR/tools/build_from_iso.sh" ]; then
        TREE="$SELF_DIR"
    else
        TREE="$HOME/loltest/LOL"
    fi
fi

# the configuration of the tree is the last one that is read
load_config_file "$TREE/build.env" || true

if [ -z "$MODE" ]; then
    if [ -f "$SELF_DIR/tools/build_from_iso.sh" ]; then
        # the script is in the tree of the port: the tree is built in place
        MODE=in-place
    else
        # the script is beside the tree: the tree is built as a fresh clone,
        # the way every cloner builds it
        MODE=fresh
    fi
fi

# ---------------------------------------------------------------- the checks
# The check of a dependency is a function: it takes a path and says whether
# the path is the dependency.

# the tools of libADLMIDI: xmi2mid and mididump are used from one folder, so
# the folder must hold both of them
has_audio_tools() {
    [ -x "$1/xmi2mid" ] && [ -x "$1/mididump" ]
}

# the source of ScummVM 2026.4.0: the tables of the decoder of the text of the
# game are read out of the engine of it
has_scummvm() {
    [ -f "$1/engines/kyra/engine/util.cpp" ]
}

# the ROM images of the MT-32: MUNT identifies the files by their SHA-1, so the
# names do not matter, but the set of the MT-32 v1.07 must be whole (the
# control ROM comes in two parts)
has_roms() {
    [ -d "$1" ] || return 1
    [ -f "$1/mt32_ctrl_1_07_a.rom" ] || return 1
    [ -f "$1/mt32_ctrl_1_07_b.rom" ] || return 1
    [ -f "$1/mt32_pcm.rom" ] || return 1
    return 0
}

# the copy of the game: the folder DATA/ of the disc (the talk files are the
# mark of it) or the folder of the disc that holds DATA/
has_iso() {
    [ -d "$1" ] || return 1
    if [ -f "$1/GENERAL.PAK" ] && [ -f "$1/STARTUP.PAK" ] && [ -f "$1/00.TLK" ]; then return 0; fi
    if [ -d "$1/DATA" ] && [ -f "$1/DATA/GENERAL.PAK" ] && [ -f "$1/DATA/STARTUP.PAK" ] \
            && [ -f "$1/DATA/00.TLK" ]; then return 0; fi
    return 1
}

# the copy of the game in the tree is said about when it is not whole: the
# build cannot use it, and the player has to know why the build went on
# with another copy
warn_broken_iso() {
    [ -d "$1" ] || return 0
    has_iso "$1" && return 0
    ls "$1"/*.TLK "$1"/*.PAK "$1"/DATA/*.TLK "$1"/DATA/*.PAK >/dev/null 2>&1 || return 0
    echo "  the copy of the game in $1 is not whole: the containers of the common layer are not in it"
}

is_file() {
    [ -f "$1" ]
}

is_exec() {
    [ -f "$1" ] && [ -x "$1" ]
}

# ------------------------------------------------------------- the searching
# The first candidate that the check accepts.
pick() {
    local check="$1"; shift
    local p
    for p in "$@"; do
        [ -n "$p" ] || continue
        if "$check" "$p"; then
            printf '%s\n' "$p"
            return 0
        fi
    done
    return 1
}

# The search of the machine: the roots are the folders where the tools of a
# person are, the depth is bounded and the time of the search is bounded too.
SCAN_ROOTS="/opt/lol /usr/local /srv /mnt /media /home /root"

scan() {
    local depth="$1"; shift
    local roots=""
    local r
    for r in $SCAN_ROOTS; do
        [ -d "$r" ] && roots="$roots $r"
    done
    [ -n "$roots" ] || return 1
    timeout 120 find $roots -maxdepth "$depth" "$@" 2>/dev/null
}

RESOLVED=""
STATE=""

# The value of the environment wins, then the value of the file of the
# configuration.  When one of them is given and it is not the dependency, the
# script says so instead of looking for another one.
resolve() {
    local envval="$1" fileval="$2" check="$3"; shift 3
    RESOLVED=""
    if [ -n "$envval" ]; then
        if "$check" "$envval"; then
            RESOLVED="$envval"
            STATE="the environment"
            return 0
        fi
        STATE="the value of the environment is not the dependency"
        return 1
    fi
    if [ -n "$fileval" ]; then
        if "$check" "$fileval"; then
            RESOLVED="$fileval"
            STATE="the file of the configuration"
            return 0
        fi
        STATE="the value of the file of the configuration is not the dependency"
        return 1
    fi
    local hit
    hit=$(pick "$check" "$@") || true
    if [ -n "$hit" ]; then
        RESOLVED="$hit"
        STATE="found"
        return 0
    fi
    STATE="not found"
    return 1
}

# ------------------------------------------------------------- the dependencies

ISO_VALUE=${ISO_DIR:-${FILE_ISO_DIR:-}}
SCUMMVM_VALUE=${SCUMMVM_SRC:-${FILE_SCUMMVM_SRC:-}}
AUDIO_VALUE=${AUDIO_TOOLS:-${FILE_AUDIO_TOOLS:-}}
SF2_VALUE=${SF2_BANK:-${FILE_SF2_BANK:-}}
ROMS_VALUE=${MT32_ROMS:-${FILE_MT32_ROMS:-}}
MTOOL_VALUE=${MT32_TOOL:-${FILE_MT32_TOOL:-}}

ISO=""
ISO_STATE=""
SCUMMVM=""
SCUMMVM_STATE=""
AUDIO=""
AUDIO_STATE=""
SF2=""
SF2_STATE=""
ROMS=""
ROMS_STATE=""
MTOOL=""
MTOOL_STATE=""

# the copy of the game: the tree of the port comes first (the copy of the
# game is often put in the tree), then the usual places of the machine
if resolve "${ISO_DIR:-}" "${FILE_ISO_DIR:-}" has_iso \
        "$TREE/game/_iso/DATA" "$TREE/game/_iso" \
        "/opt/lol/game/_iso/DATA" "/opt/lol/game/_iso" \
        "$HOME/loltest/LOL/game/_iso/DATA" "$HOME/loltest/iso/DATA" \
        "$HOME/loltest/iso" "/srv/lol/game/_iso/DATA"; then
    ISO="$RESOLVED"
    ISO_STATE="$STATE"
elif [ -z "$ISO_VALUE" ]; then
    ISO=$(scan 7 -type f -name '00.TLK' | head -1 | while read -r f; do dirname "$f"; done)
    if [ -n "$ISO" ]; then ISO_STATE="found"; else ISO_STATE="not found"; fi
else
    ISO_STATE="$STATE"
fi

# the copies of the game in the tree are checked
warn_broken_iso "$TREE/game/_iso"
warn_broken_iso "$TREE/game/_iso/DATA"

# the source of ScummVM 2026.4.0
if resolve "${SCUMMVM_SRC:-}" "${FILE_SCUMMVM_SRC:-}" has_scummvm \
        "$TREE/scummvm-2026.4.0" \
        "/opt/lol/scummvm-2026.4.0" "/opt/scummvm-2026.4.0" \
        "/usr/local/src/scummvm-2026.4.0" \
        "$HOME/scummvm-2026.4.0" "$HOME/src/scummvm-2026.4.0" "/opt/lol/scummvm"; then
    SCUMMVM="$RESOLVED"
    SCUMMVM_STATE="$STATE"
elif [ -z "$SCUMMVM_VALUE" ]; then
    SCUMMVM=$(scan 7 -type f -path '*/engines/kyra/engine/util.cpp' | head -1 |
              sed 's#/engines/kyra/engine/util.cpp$##')
    if [ -n "$SCUMMVM" ]; then SCUMMVM_STATE="found"; else SCUMMVM_STATE="not found"; fi
else
    SCUMMVM_STATE="$STATE"
fi

# the tools of libADLMIDI: the folder of them is one folder, because the two
# programs are used from it
if resolve "${AUDIO_TOOLS:-}" "${FILE_AUDIO_TOOLS:-}" has_audio_tools \
        "$TREE/artifact/audio-tools" \
        "$HOME/lol-tools" "$HOME/loltest/lol-tools" \
        "$HOME/libADLMIDI/build" "$HOME/adlmidi/build" \
        "/opt/lol-tools" "/opt/adlmidi-tools" \
        "/usr/local/libadlmidi" "/usr/local/adlmidi"; then
    AUDIO="$RESOLVED"
    AUDIO_STATE="$STATE"
elif [ -z "$AUDIO_VALUE" ]; then
    AUDIO=$(scan 6 -type f -name xmi2mid | while read -r f; do
                d=$(dirname "$f")
                if [ -x "$d/mididump" ]; then echo "$d"; break; fi
            done | head -1)
    if [ -z "$AUDIO" ]; then
        # the path of the shell is the last place to look at
        x=$(command -v xmi2mid 2>/dev/null || true)
        y=$(command -v mididump 2>/dev/null || true)
        if [ -n "$x" ] && [ -n "$y" ] && [ "$(dirname "$x")" = "$(dirname "$y")" ]; then
            AUDIO=$(dirname "$x")
        fi
    fi
    if [ -n "$AUDIO" ]; then AUDIO_STATE="found"; else AUDIO_STATE="not found"; fi
else
    AUDIO_STATE="$STATE"
fi

# the bank of the General MIDI
if resolve "${SF2_BANK:-}" "${FILE_SF2_BANK:-}" is_file \
        "/usr/share/sounds/sf2/FluidR3_GM.sf2" \
        "/usr/share/sounds/sf2/TimGM6mb.sf2" \
        "/usr/share/sounds/sf2/default-GM.sf2" \
        "/usr/share/soundfonts/FluidR3_GM.sf2" \
        "/usr/local/share/sounds/sf2/FluidR3_GM.sf2"; then
    SF2="$RESOLVED"
    SF2_STATE="$STATE"
elif [ -z "$SF2_VALUE" ]; then
    SF2=$(scan 6 -type f -name '*.sf2' | head -1)
    if [ -n "$SF2" ]; then SF2_STATE="found"; else SF2_STATE="not found"; fi
else
    SF2_STATE="$STATE"
fi

# the ROM images of the MT-32
if resolve "${MT32_ROMS:-}" "${FILE_MT32_ROMS:-}" has_roms \
        "$TREE/artifact/mt32-roms/versioned" "$TREE/artifact/mt32-roms" \
        "/usr/share/mt32-roms" "/usr/local/share/mt32-roms" \
        "$HOME/mt32-roms" "$HOME/.mt32-roms" "$HOME/loltest/mt32-roms"; then
    ROMS="$RESOLVED"
    ROMS_STATE="$STATE"
elif [ -z "$ROMS_VALUE" ]; then
    ROMS=$(scan 7 -type f -name 'mt32_ctrl_1_07_a.rom' | head -1 | while read -r f; do dirname "$f"; done)
    if [ -n "$ROMS" ]; then ROMS_STATE="found"; else ROMS_STATE="not found"; fi
else
    ROMS_STATE="$STATE"
fi

# the renderer of the MT-32 (MUNT)
if resolve "${MT32_TOOL:-}" "${FILE_MT32_TOOL:-}" is_exec \
        "$TREE/artifact/audio-tools/mt32emu-smf2wav" \
        "/opt/munt/build/mt32emu_smf2wav/mt32emu-smf2wav" \
        "/usr/local/bin/mt32emu-smf2wav" "/usr/bin/mt32emu-smf2wav"; then
    MTOOL="$RESOLVED"
    MTOOL_STATE="$STATE"
elif [ -z "$MTOOL_VALUE" ]; then
    MTOOL=$(command -v mt32emu-smf2wav 2>/dev/null || true)
    if [ -z "$MTOOL" ]; then
        MTOOL=$(scan 7 -type f -name 'mt32emu-smf2wav*' | head -1)
    fi
    if [ -n "$MTOOL" ]; then MTOOL_STATE="found"; else MTOOL_STATE="not found"; fi
else
    MTOOL_STATE="$STATE"
fi

# ------------------------------------------------------------------- the report

MISSING=0

report() {
    local name="$1" value="$2" state="$3" how="$4"
    if [ -n "$value" ]; then
        printf '  %-24s %s\n' "$name" "$value"
        printf '  %-24s (%s)\n' "" "$state"
    else
        printf '  %-24s NOT FOUND\n' "$name"
        printf '  %-24s %s\n' "" "$how"
        if [ -n "$state" ] && [ "$state" != "not found" ]; then
            printf '  %-24s (%s)\n' "" "$state"
        fi
        MISSING=1
    fi
}

echo
echo "== the tree =="
echo "  the tree of the port: $TREE"
echo "  the mode:             $MODE"
echo "  the script:           $SELF"
if [ -n "$CONFIG_FILES" ]; then
    echo "  the configuration:    $CONFIG_FILES"
fi
echo
echo "== the dependencies =="

report "the copy of the game" "$ISO" "$ISO_STATE" \
    "the folder DATA/ of the disc of 1994: give it in ISO_DIR"
report "the source of ScummVM" "$SCUMMVM" "$SCUMMVM_STATE" \
    "the source of ScummVM 2026.4.0: give it in SCUMMVM_SRC"
report "the tools of the sound" "$AUDIO" "$AUDIO_STATE" \
    "the folder with xmi2mid and mididump of libADLMIDI: give it in AUDIO_TOOLS"
report "the bank of the GM" "$SF2" "$SF2_STATE" \
    "the bank of the General MIDI (FluidR3_GM.sf2): give it in SF2_BANK"
report "the ROMs of the MT-32" "$ROMS" "$ROMS_STATE" \
    "the folder with the ROM images of the MT-32: give it in MT32_ROMS"
report "the renderer of MT-32" "$MTOOL" "$MTOOL_STATE" \
    "mt32emu-smf2wav of MUNT: give it in MT32_TOOL"
echo

if [ "$MISSING" = "1" ]; then
    echo "build.sh: the build cannot start: the dependencies that are not on the" >&2
    echo "build.sh: machine are written down above.  Every one of them can be" >&2
    echo "build.sh: given in the environment (the name is in the brackets) or" >&2
    echo "build.sh: written down in the file of the configuration (build.env)." >&2
    exit 1
fi

if [ "$DEPS_ONLY" = "1" ]; then
    exit 0
fi

# -------------------------------------------------------------------- the build

BUILD_TREE="$TREE"
NEW_TREE=""

if [ "$MODE" = "fresh" ]; then
    NEW_TREE="$TREE.new"
    echo "== the clone =="
    rm -rf "$NEW_TREE"
    mkdir -p "$(dirname "$NEW_TREE")"
    echo "  $LOL_URL -> $NEW_TREE"
    git clone "$LOL_URL" "$NEW_TREE" || fail "the clone of $LOL_URL failed"
    BUILD_TREE="$NEW_TREE"
    # the source of ScummVM that is in the old tree is carried over into the
    # new one, because the old tree goes away and a link to it would break
    case "$SCUMMVM" in
        "$TREE"/*)
            echo "  the source of ScummVM is carried over from the old tree"
            rm -rf "$NEW_TREE/scummvm-2026.4.0"
            cp -al "$SCUMMVM" "$NEW_TREE/scummvm-2026.4.0" 2>/dev/null ||
                cp -a "$SCUMMVM" "$NEW_TREE/scummvm-2026.4.0" ||
                fail "the copy of the source of ScummVM failed"
            if ! has_scummvm "$NEW_TREE/scummvm-2026.4.0"; then
                # the link of the old tree was a link to a place of the old
                # tree: the source is copied out of it
                rm -rf "$NEW_TREE/scummvm-2026.4.0"
                cp -aL "$SCUMMVM" "$NEW_TREE/scummvm-2026.4.0" ||
                    fail "the copy of the source of ScummVM failed"
            fi
            SCUMMVM="$NEW_TREE/scummvm-2026.4.0"
            ;;
    esac
    # the saves of the player are carried over as well
    for saves in "$TREE"/saves* "$TREE"/.saves*; do
        [ -e "$saves" ] || continue
        echo "  the saves are carried over: $(basename "$saves")"
        cp -a "$saves" "$NEW_TREE/" || true
    done
    echo
fi

echo "== the build =="
echo "  the tree: $BUILD_TREE"
cd "$BUILD_TREE" || fail "there is no tree of the port in $BUILD_TREE"

SCUMMVM_SRC="$SCUMMVM" AUDIO_TOOLS="$AUDIO" SF2_BANK="$SF2" \
MT32_ROMS="$ROMS" MT32_TOOL="$MTOOL" \
    bash tools/build_from_iso.sh "$BUILD_TREE" "$ISO" ||
    fail "the build of the tree failed"

if [ -n "$NEW_TREE" ]; then
    echo
    echo "== the swap =="
    # The tree that is there goes away under the name of the tree of the last
    # build.  Every step of the swap is checked: when the removal of the
    # tree of the last build fails (the files of it are not of the user of
    # the build), the swap is stopped with the reason of it, and the tree
    # that was built stays where it is.  The old code moved one tree inside
    # another when the removal failed, and the player was left with a tree
    # that was not built and a tree that was.
    OLD_TREE="$TREE.old"
    if [ -e "$OLD_TREE" ]; then
        echo "  the tree of the last build goes away: $OLD_TREE"
        rm -rf "$OLD_TREE" ||
            fail "the tree $OLD_TREE could not be removed: the files of it are not of the user of the build (look at them with: find $OLD_TREE ! -user $(id -un) | head); remove it with sudo"
    fi
    if [ -e "$TREE" ]; then
        echo "  the old tree goes away: $TREE"
        mv "$TREE" "$OLD_TREE" || fail "the old tree $TREE could not be moved away"
    fi
    mv "$NEW_TREE" "$TREE" || fail "the new tree $NEW_TREE could not be put in place"
    rm -rf "$OLD_TREE"
    echo "  the new tree is in place: $TREE"
    # the pack of the PNGs is the asset of the tree: the server of the
    # pictures of the player looks at it
    if [ -d "$TREE/game/graphics/png" ]; then
        echo "  the pack of the PNGs: $TREE/game/graphics/png ($(find "$TREE/game/graphics/png" -name '*.png' | wc -l) pictures)"
    else
        echo "  there is no pack of the PNGs in $TREE" >&2
    fi
    cd "$TREE" || fail "there is no tree of the port in $TREE"
fi

echo
echo "the tree is ready: $TREE"
RUN_CMD="./build100/bin/lolcore --path=. --lang=en --interactive --window=800x600"
echo "the run: $RUN_CMD"
if [ "$RUN_GAME" != "0" ]; then
    exec $RUN_CMD
fi
