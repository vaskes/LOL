#!/bin/bash
# The build of a runnable tree of the port out of a copy of the game.
#
#   tools/build_from_iso.sh [ROOT] [DIR_WITH_THE_CD_IMAGE]
#
# ROOT is the tree of the port (by default the tree of this script).
# DIR_WITH_THE_CD_IMAGE is the folder with the files of the CD image of 1994
# (the folder DATA/ of the disc: the containers of the common layer and the
# layer of the language).  It is optional when the copy of the game is
# already in the tree (game/_iso/DATA).
#
# The steps of the script:
#   1. the copy of the game is put in place (game/_iso/DATA);
#   2. the tree of the source is made (source/data): the names of the files
#      of the disc are in upper case, the layer of the language is read out
#      of the path of a file, so the tree of the source is in lower case;
#   3. the manifest of the members is built and the members are extracted
#      (extracted/): the engine reads the game out of this tree;
#   4. the tables of the engine are built (port/data/static-data-v2.json);
#   5. the scripts of the game are translated into Lua (docs/port/scripts);
#   6. the headless host is built (build100/bin/lolcore);
#   7. the census of the draws is measured: the game is played, the palette
#      under which every figure reaches the screen is written down, and the
#      keys of the palettes are read out of the log of the run;
#   8. the assets of the port are baked: the census of the scenes (the
#      palette of every scene of the game and the key of the palette of
#      every member of the pack), the pack of the PNGs (the palette of
#      every figure is baked into its picture) and the tables of the game;
#   9. the sound of the game is made: the voices, the effects and the music;
#  10. the metadata of the movies is written: the number of the frames of
#      every movie, the time between them and the sound that plays with
#      them;
#  11. the full frames of the animations are written: the picture of the
#      screen for every frame of every movie of the game (the background of
#      the scene with the frames of the movie over it);
#  11b. the frame of the wide field is written;
#  11c. the art of the maps is made: game/graphics/maps_x4 (the factor of 1)
#      and game/graphics/maps_x4_x4 (the factor of 4, nearest pixel);
#  11d. the pack of the factor 4 is read: game/graphics/png/manifest_x4.tsv
#      is written and game/graphics/png_x4 points at AssetsImproved; the two
#      launchers run-legacy.sh and run-x4.sh are installed at the root;
#  12. the manifest of the assets is written again: it lists the tree of the
#      sound, which was made after the pack.
#
# The renderers of the sound (libADLMIDI, the bank of the General MIDI, MUNT
# and the ROM images of the MT-32) are not a part of the kit: the player gives
# them (AUDIO_TOOLS, SF2_BANK, MT32_ROMS and MT32_TOOL).
set -u

ROOT=${1:-$(cd "$(dirname "$0")/.." && pwd)}
ISO=${2:-}
cd "$ROOT" || exit 1

fail() {
    echo "build_from_iso.sh: $*" >&2
    exit 1
}

step() {
    echo
    echo "=== $* ==="
}

JOBS=${JOBS:-$(nproc 2>/dev/null || echo 4)}

step "1. the copy of the game"
# The copy of the game is the folder of the disc: the containers of the
# common layer are in it (GENERAL.PAK, STARTUP.PAK), and the layer of the
# language is in ENG/.  The folder of the common layer is found by the
# content of the folder and not by the name of a subfolder: the copy of the
# common layer has an empty DATA/ in it, and a copy that is put one level
# too high is a tree without the game in it (the wave W42.4: the build of
# such a tree died of a segfault).
if [ -n "$ISO" ]; then
    [ -d "$ISO" ] || fail "no such folder: $ISO"
    COMMON=""
    if [ -f "$ISO/GENERAL.PAK" ] && [ -f "$ISO/STARTUP.PAK" ]; then
        # the folder of the common layer itself
        COMMON="$ISO"
    elif [ -f "$ISO/DATA/GENERAL.PAK" ] && [ -f "$ISO/DATA/STARTUP.PAK" ]; then
        # the folder of the disc that holds the common layer in DATA/
        COMMON="$ISO/DATA"
    else
        fail "the folder $ISO is not the copy of the game: there is no GENERAL.PAK in it"
    fi
    mkdir -p game/_iso/DATA
    cp -rn "$COMMON"/. game/_iso/DATA/ ||
        fail "the copy of the game failed ($COMMON -> game/_iso/DATA): the disk may be full"
    if [ "$COMMON" != "$ISO" ]; then
        # the layers of the languages are next to the common layer in the
        # folder of the disc
        for layer in ENG FRE GER SPA ITA; do
            [ -d "$ISO/$layer" ] || continue
            mkdir -p "game/_iso/DATA/$layer"
            cp -rn "$ISO/$layer"/. "game/_iso/DATA/$layer"/ ||
                fail "the copy of the layer $layer failed"
        done
    fi
    # The copy is checked: every file of the source is in the copy, and it
    # is the same size.  A copy that is not whole is a tree that cannot be
    # built, and the failure of the build has to be said here, and not seen
    # later as a crash of the engine.
    SRC=$(cd "$COMMON" && find . -type f -printf '%P %s\n' | LC_ALL=C sort)
    DST=$(cd game/_iso/DATA && find . -type f -printf '%P %s\n' | LC_ALL=C sort)
    MISSING=$(comm -23 <(printf '%s\n' "$SRC") <(printf '%s\n' "$DST"))
    if [ -n "$MISSING" ]; then
        echo "build_from_iso.sh: the copy of the game is not whole:" >&2
        printf '%s\n' "$MISSING" | head -20 >&2
        fail "the copy of the game failed ($COMMON -> game/_iso/DATA)"
    fi
    echo "the copy of the game: $COMMON -> game/_iso/DATA ($(printf '%s\n' "$DST" | grep -c '') files)"
fi
[ -d game/_iso/DATA ] || fail "there is no game/_iso/DATA: the files of the CD image are not in the tree"

step "2. the tree of the source"
python3 tools/make_source_tree.py --iso-dir game/_iso/DATA --out source/data || fail "the tree of the source failed"

step "3. the manifest of the members and the extraction"
# The tables of the decoder of the text of the game are in the repository
# (tools/decode_tables.py, read by tools/decode_text.py); no reference tree
# of ScummVM is needed for the build: the tables are checked against it only
# when the reference file is at hand (python3 tools/decode_text.py --check-tables).
if [ ! -f extracted/manifest.json ]; then
    python3 tools/build_manifest.py || fail "the build of the manifest failed"
fi
CLASSES=$(python3 -c "import json;print(' '.join(sorted({r['class'] for r in json.load(open('extracted/manifest.json'))})))")
if [ "$(cat extracted/.classes 2>/dev/null)" != "$CLASSES" ]; then
    for cls in $CLASSES; do
        python3 tools/extract.py "$cls" > /dev/null || fail "the extraction of the class $cls failed"
    done
    echo "$CLASSES" > extracted/.classes
else
    echo "the extraction is done already"
fi
echo "the tree of the game: $(du -sh extracted | cut -f1)"

step "4. the tables of the engine"
python3 tools/kyra/make_kyra_json.py \
    --names docs/port/notes/table-names.json \
    --out port/data/static-data-v2.json || fail "the build of the tables of the engine failed"
echo "the tables of the engine: $(wc -c < port/data/static-data-v2.json) bytes"

step "5. the scripts of the game"
# The translation of the scripts reads the tables of the engine (the names of
# the cells of the stack of the caller), so the tables come first.
# The translation is made on EVERY build: docs/port/scripts is not tracked by
# git (.gitignore), and a tree that kept the translations of an older tool ran
# the old defect (the wave W42.73: the kit of the swamp kept the translations
# from before the wave W42.25, because the build made them only when the folder
# was empty, and the wall types of the pits were lost on every load of the
# level 11; the tree LOL.new, translated from scratch, was good).
rm -f docs/port/scripts/*.lua
python3 tools/script_lua.py --repo . --script ALL --out docs/port/scripts || fail "the translation of the scripts failed"
python3 docs/port/acceptance/check_script_lua.py . > /dev/null || fail "the check of the translation of the scripts failed"
echo "the scripts of the game: $(ls docs/port/scripts/*.lua 2>/dev/null | wc -l) translations"

step "6. the headless host"
make -f lolcore/Makefile BUILD=build100 -j"$JOBS" || fail "the build of the host failed"
[ -x build100/bin/lolcore ] || fail "there is no build100/bin/lolcore"

step "7. the census of the draws"
if [ ! -f docs/port/census/palette-keys.tsv ] || [ -n "${CENSUS_AGAIN:-}" ]; then
    # the census is measured again: the numbers of the publications of the
    # palettes are the numbers of the run, and the keys of the pack are the
    # keys of that run.
    rm -rf docs/port/census
    mkdir -p docs/port/census/palettes
    LOL_CENSUS=1 build100/bin/lolcore --path=. --lang=en --no-pack --virtual-clock \
        --input=docs/port/playthrough/census.txt --quit-frames=20000 --quit-iterations=700000 \
        --dump-palette=docs/port/census/palettes/pal \
        --dump-progress=census-journal.txt \
        --trace-input > census.log 2>&1 || fail "the run of the census failed (see census.log)"
    # The log of the run is checked: a member of the game that is not there
    # is an error in the log, and a run of the census that ends with an
    # error is not the census of the draws (the wave W42.4).
    if grep -q '^ERROR: ' census.log; then
        grep '^ERROR: ' census.log | head -5 >&2
        fail "the run of the census failed with an error (see census.log)"
    fi
    python3 tools/graphics/analyze_draw_census.py \
        --log census.log --palette-dir docs/port/census/palettes \
        --pak-dir game/_iso/DATA --extra-pak-dir game/_iso/DATA/ENG \
        --journal census-journal.txt \
        --out docs/port/census || fail "the census of the draws failed"
    # the census of the pack: the keys of the scenes are added to the keys of
    # the draws, and the file of the keys (one key per member) is written.
    # The census of the pack goes into a folder of its own: the tool copies
    # the palettes of the census into the folder it writes, and the copy of
    # a folder into itself is not a copy.
    python3 tools/graphics/pack_keys.py \
        --census docs/port/census --scenes tools/graphics/pack_scenes.tsv \
        --out docs/port/census/pack || fail "the census of the pack failed"
    python3 tools/graphics/palette_keys.py \
        --census docs/port/census/pack --out docs/port/census/palette-keys.tsv \
        || fail "the keys of the palettes failed"
fi
echo "the keys of the palettes: $(grep -c '' docs/port/census/palette-keys.tsv) rows"
echo "the palettes of the host: $(ls docs/port/census/palettes | wc -l) files"

step "8. the assets of the port"
# The manifest of the assets lists the tree of the sound.  The sound is
# made in the step 9, so the tree is empty here: the manifest is written
# again when the sound is there.
if [ ! -d game/audio/wav ]; then
    mkdir -p game/audio/wav
fi
# the pack of the PNGs is made again from the census of today: the old pack
# goes away, so that the two schemes are never mixed in one tree.
rm -rf game/graphics/png
python3 tools/build_port_assets.py --iso-dir game/_iso/DATA \
    --extra-pak-dir game/_iso/DATA/ENG || fail "the pipeline of the assets failed"
echo "the pack of the PNGs: $(grep -c '' game/graphics/png/manifest.tsv) rows of the manifest"

# The data of the finale: the four members of the original delivery baked
# into port/data/finale.json (BLEND.TAB, BLEND2.TAB, CREDITS.TXT and
# MONSTERS.PAL; the runtime serves the finale out of the port data).  The
# tree of the kit kept the file from the earlier build; a clean clone has no
# file until this tool writes it.
python3 tools/graphics/build_finale_data.py --pak-dir game/_iso/DATA \
    --layer-dir game/_iso/DATA/ENG --out port/data/finale.json \
    || fail "the data of the finale failed"
echo "the data of the finale: $(wc -c < port/data/finale.json) bytes"

step "9. the sound of the game"
# The tree of the sound is made from scratch when it is not there.  In a
# fresh clone it never is, so the cloner builds the sound of the game too.
if [ ! -f game/audio/wav/index.tsv ]; then
    bash tools/build_audio.sh "$ROOT" || fail "the build of the sound failed"
else
    echo "the tree of the sound is already there"
fi

step "10. the metadata of the movies"
# The metadata of every movie of the pack: the number of the frames of it,
# the time between the frames and the sound that plays with it.  The sound
# is made in the step 9, so the tree of the sound is there.
python3 tools/graphics/wsa_metadata.py --pack game/graphics/png \
    --census docs/port/census/scenes --asm docs/port/census/asm \
    --static port/data/static-data-v2.json \
    --audio-index game/audio/wav/index.tsv --audio-root game/audio/wav \
    --out game/graphics/wsa || fail "the metadata of the movies failed"
echo "the metadata of the movies: $(ls game/graphics/wsa 2>/dev/null | wc -l) files"

step "11. the table of the scenes"
# The animations that the scripts of the game play over the background of the
# scene: the pack holds the picture of the background with the animation of
# it over it (the composite of the scene).
python3 tools/graphics/wsa_backgrounds.py --asm docs/port/census/asm \
    --tim port/data/tim.json --manifest game/graphics/png/manifest.tsv \
    --tim-out docs/port/census/scenes/cinematics.tsv \
    --out docs/port/census/scenes/backgrounds.tsv \
    --summary docs/port/census/scenes/backgrounds.json || fail "the table of the scenes failed"
echo "the table of the scenes: $(grep -c '' docs/port/census/scenes/backgrounds.tsv) rows"

# The index of the graphics is written again: the table of step 8 ran before
# the pack existed and gave the cinematics their zero places; the pack of the
# PNGs is there now, and the index picks up the places of the 14 cinematics
# of the TIM (the old kit's graphics-index.json byte for byte: 737,259 B,
# sha256 288d1f92...63eb0635eb).  The pack and the data of step 8 are not
# changed by the pass.
python3 tools/graphics/build_port_data.py --pak-dir game/_iso/DATA \
    --layer-dir game/_iso/DATA/ENG \
    --tim port/data/tim.json \
    --scenes docs/port/census/scenes/backgrounds.tsv \
    --scenes-extra docs/port/census/scenes/cinematics.tsv \
    --monsters docs/port/census/monsters.tsv \
    --monster-keys docs/port/census/monster-keys.tsv \
    --out port/data/graphics-index.json \
    || fail "the index of the graphics failed"
echo "the index of the graphics: $(wc -c < port/data/graphics-index.json) bytes"

# The frame of the wide field (wave W42.55): our own asset of the game.
# The field of the port is the frame of 416x234 cells (16:9): the field of
# the game of 1994, the stone band of 17 cells above and below it and the
# panel of the atlas of 96 cells on the right of it.  While the party has no
# Magic Atlas the panel is the placeholder: the stone plaque of PLAYFLD.CPS
# and the stone around it (the strip game/graphics/wide/minimap.png of the
# tree).  The picture of the factor 4 of the frame is made of the pictures
# of the factor 4 of PLAYFLD.CPS (the upscale of the pack), so the frame
# waits for them.
step "11b. the frame of the wide field"
if [ -f AssetsImproved/CPS/PLAYFLD.CPS/frame_000.png ]; then
    python3 tools/graphics/build_wide_frame.py --root="$ROOT" \
        || fail "the frame of the wide field failed"
else
    echo "the frame of the wide field needs the pictures of the factor 4 (AssetsImproved): skipped"
fi

step "11c. the art of the maps"
# The art of the maps of the levels (the ground of a location and the panels
# of its walls): the runtime dumps the primitives of the locations, the
# factor of 1 is written out of the dumps, and the factor of 4 is the nearest
# pixel of the factor of 1 (the ruling of the operator of the 16th of
# December: the model invents detail the primitive of 1994 does not hold).
MAPWORK="$ROOT/.map-art-work"
rm -rf "$MAPWORK"
mkdir -p "$MAPWORK/primdump" "$MAPWORK/saves" "$MAPWORK/config"
python3 tools/graphics/level_locations.py --scripts=docs/port/scripts \
    --out="$MAPWORK/levels.tsv" || fail "the table of the levels failed"
env -u LOL_PACK -u LOL_PACK_MANIFEST XDG_CONFIG_HOME="$MAPWORK/config" \
    LOL_MAP_PRIM="$MAPWORK/levels.tsv" LOL_MAP_DUMP="$MAPWORK/primdump" \
    build100/bin/lolcore --path="$ROOT" --lang=en --virtual-clock \
    --quit-frames=1 --saves="$MAPWORK/saves" > "$MAPWORK/dump.log" 2>&1 \
    || fail "the dump of the primitives of the maps failed (see $MAPWORK/dump.log)"
if ! grep -q '^MAPPRIM: the primitives of the maps are dumped$' "$MAPWORK/dump.log"; then
    grep '^MAPPRIM: ' "$MAPWORK/dump.log" | head -10 >&2
    fail "the dump of the primitives of the maps did not finish (see $MAPWORK/dump.log)"
fi
rm -rf game/graphics/maps_x4 game/graphics/maps_x4_x4
python3 tools/graphics/build_map_art.py --dumps="$MAPWORK/primdump" \
    --out=game/graphics/maps_x4 || fail "the art of the maps at the factor of 1 failed"
python3 tools/graphics/nearest_map_art.py --out=game/graphics/maps_x4 \
    || fail "the art of the maps at the factor of 4 failed"
python3 tools/graphics/build_map_art.py --out=game/graphics/maps_x4 \
    --manifest-only || fail "the manifest of the art of the maps failed"
python3 tools/graphics/nearest_map_art.py --out=game/graphics/maps_x4 --check \
    || fail "the check of the art of the maps at the factor of 4 failed"
echo "the art of the maps: $(find game/graphics/maps_x4 -name '*.png' | wc -l) pictures of the factor of 1, $(find game/graphics/maps_x4_x4 -name '*.png' | wc -l) of the factor of 4; $(grep -c '' game/graphics/maps_x4/manifest.tsv) manifest rows"

step "11d. the pack of the factor 4 and the launchers"
if [ -d AssetsImproved ]; then
    python3 tools/make_x4_manifest.py "$ROOT" --assets "$ROOT/AssetsImproved" \
        > "$MAPWORK/x4-manifest.log" 2>&1 \
        || fail "the manifest of the pack of the factor 4 failed"
    cat "$MAPWORK/x4-manifest.log"
    if ! grep -q 'with the picture of the factor 4, 0 without' "$MAPWORK/x4-manifest.log"; then
        fail "the manifest of the factor 4 has rows without a picture (see $MAPWORK/x4-manifest.log)"
    fi
    ln -sfn ../../AssetsImproved game/graphics/png_x4 \
        || fail "the link game/graphics/png_x4 failed"
    echo "the manifest of the factor 4: $(grep -c '' game/graphics/png/manifest_x4.tsv) rows, $(wc -c < game/graphics/png/manifest_x4.tsv) bytes"
else
    echo "the pack of the factor 4 needs AssetsImproved: skipped"
    rm -f game/graphics/png_x4
fi
install -m 0755 tools/launchers/run-legacy.sh "$ROOT/run-legacy.sh" \
    || fail "the launcher run-legacy.sh failed"
install -m 0755 tools/launchers/run-x4.sh "$ROOT/run-x4.sh" \
    || fail "the launcher run-x4.sh failed"
bash -n "$ROOT/run-legacy.sh" || fail "the syntax of run-legacy.sh failed"
bash -n "$ROOT/run-x4.sh" || fail "the syntax of run-x4.sh failed"
echo "the launchers: $ROOT/run-legacy.sh, $ROOT/run-x4.sh"
rm -rf "$MAPWORK"

step "12. the manifest of the assets"
# The manifest lists the tree of the sound, and the tree of the sound was
# made after the pack: the manifest is written again.
python3 tools/build_port_assets.py --iso-dir game/_iso/DATA --manifest-only \
    || fail "the manifest of the assets failed"
echo "the manifest of the assets: $(wc -c < port/data/assets.json) bytes"

echo
echo "the tree is ready:"
echo "  legacy:   ./run-legacy.sh"
echo "  x4:       ./run-x4.sh"
echo "  headless: build100/bin/lolcore --path=. --lang=en --interactive --window=800x600"
