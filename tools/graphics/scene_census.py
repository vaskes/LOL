#!/usr/bin/env python3
"""The census of the scenes of the game: the palette of every scene of the
game and the key of the palette of every member of the pack.

The pack of the true colour holds a picture of every frame of every member
of the game, and the colour of a pixel of the picture is the colour of the
entry of the palette of the scene the member was drawn in.  The runtime
turns the colour back into the index of the palette of the screen, and the
index is what the page of 1994 holds.  So the palette that a picture is
baked with has to be the palette of the scene: the colours of the file on
the disk are the colours of the game, and the baking does not change the
game (the index of a colour is the index of the same colour of the scene).

The census of the draws (docs/port/census) measures the palette of the
screen at the moment of every draw of a member, and it is the truth.  It
has seen the scenes of the intro and of the level 1 only: the game has many
scenes (the cinematics of the history, the levels of the world), and a run
that walks them all is a work of its own.  A member that the census has
seen drawn during a fade is measured under the palette of the fade, and the
palette of a fade is a black screen: the measurement alone can neither fill
the pack nor be trusted as the palette of a scene.

This tool derives the scenes of the game from the data of the game itself:

  * a scene of a cutscene is its background: the script loads a bitmap (a
    CPS) and plays the movies over it.  The file of the background carries
    the palette of the screen at the moment it was drawn (the header of the
    file, 768 bytes), and that is the palette of the scene;
  * a scene of a level is the graphics of the level: the script of the
    level (LEVELn.INI) names them, and the palette of the level is in the
    .VCN of the graphics (the table of the colours of the level, the
    fourth table of the file), or in the .PAL file that the script names;
  * a member that carries a palette of its own (a movie with the flag of
    the palette in its header) keeps it: the runtime loads it into the
    palette of the screen when the movie is played (wsamovie.cpp), and the
    colours of such a member do not depend on the scene.

Usage:
    python3 tools/graphics/scene_census.py --asm <dir of the listings> \\
        --tim port/data/tim.json --pak-dir game/_iso/DATA \\
        --extra-pak-dir game/_iso/DATA/ENG \\
        --graphics-index port/data/graphics-index.json \\
        --maps port/data/maps.json --manifest game/graphics/png/manifest.tsv \\
        --out <dir of the census>
"""

import argparse
import base64
import collections
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from build_pack_colours import member_own_palette  # noqa: E402
from pak_indexer import build_index, merge_layer, ordered_paks  # noqa: E402
from shp_renderer import parse_shp, strip_cps_container  # noqa: E402
from tim_blocks import load_blocks  # noqa: E402

# The call of a listing: the address, the name of the call and its arguments.
CALL_RE = re.compile(r"^([0-9A-F]{4}):.*?;\s*(olol_\w+)\((.*)\)\s*\[the id")
# A string of the arguments: the name of a member of the game.
STRING_RE = re.compile('"b\'(.*?)\'(?=[,")])')

# The tables of the .VCN of a level: the length of the table of the shifts,
# the table of the shifts, the table of the colours of the level (128
# bytes), the palette of the level (384 bytes).
# The runtime, LoLEngine::loadLevelGraphics (game/engine/scene_lol.cpp).
VCN_SHIFT = 2
VCN_COLOURS = 128
VCN_PALETTE = 384


def args_of(text):
    """The arguments of a call: the strings are taken out, the rest are
    the values of the stack, in the order of the engine."""
    clean = STRING_RE.sub(" ", text)
    out = []
    for token in clean.split(","):
        token = token.strip()
        if token:
            out.append(token)
    return out


def number_of(token):
    """The number of an argument of a call: the question mark is a value
    the listing of the script does not know."""
    try:
        return int(token)
    except (TypeError, ValueError):
        return None


def parse_calls(path):
    """The calls of a listing of a script, in the order of the addresses."""
    calls = []
    with open(path, errors="replace") as handle:
        for line in handle:
            match = CALL_RE.match(line)
            if not match:
                continue
            strings = STRING_RE.findall(match.group(3))
            calls.append({
                "address": int(match.group(1), 16),
                "call": match.group(2),
                "strings": strings,
                "args": args_of(match.group(3)),
            })
    return calls


def expand6(palette):
    """The 6 bit palette of a file of the game as the 8 bit palette of the
    host: the expansion of the port is (v * 0xFF) / 0x3F (the palette of the
    screen, Screen::setScreenPalette)."""
    return bytes((v * 255) // 63 for v in palette)


def is_degenerate(palette):
    """The palette of a fade: the screen is black."""
    if not palette:
        return True
    return not any(palette)


def dumps_of(census, key):
    """The palette that the census has measured under the key."""
    if not census or not key.startswith("pub"):
        return None
    path = os.path.join(census, "palettes", "pal." + key[3:])
    if not os.path.exists(path):
        return None
    return open(path, "rb").read()


def palette_of_index(graphics_index, member):
    """The palette of a member of the game that the data of the port holds
    (the palettes of the files of the game that are not pictures: the .PAL
    and the .COL files)."""
    palettes = graphics_index.get("palettes", {})
    if member in palettes:
        return base64.b64decode(palettes[member])
    return None


# The slots of the palette of a level that the file of 1994 keeps as the
# placeholder magenta (the empty slot of the palette of the file): the art
# of the level draws them, so the palette of the screen has to hold the
# colour the art reads with there.
PALETTE_SLOT_PATCHES = {
    # the level 22 (Yvel): the slot 104 of YVEL1.VCN is the placeholder of
    # the file, and the doors of the town draw it (YID1OPN.WSA 513 pixels,
    # YID2OPN.WSA 970 pixels, the 98 frames of the shape YVEL1.SHP 285
    # pixels).  The pixels of the slot stand inside the dither of the grey
    # yard of the opening: their neighbours are the slots 79..82 of the same
    # palette ((145,145,161), (121,121,141), (101,101,121), (76,76,105)),
    # and the grey (121,121,141) of the slot 80 is the colour they read
    # with (the report of the operator of the 16th of December: the magenta
    # pixels of the doors of Yvel).  The baker moves the slot by one
    # (fix_palette) because the slot 80 is used too: the grey is the same.
    "YVEL1": {104: (121, 121, 141)},
}

# The slots of the palette of a member that the review of the operator of the
# 16th of December 2026 corrected: the member takes a palette of its own, the
# palette of its key with these slots replaced (the key "pat.<MEMBER>").
#
# * the ghosts and the guard of the White Tower (the levels 19..21, the key
#   scn.TOWER1, and the level 27, the key scn.CIMMERIA): the table of the
#   colours of the shapes names the slot 20 of the palette of the level, and
#   the slot 20 of the palettes of the tower is the bright green (0, 133, 32)
#   of the ramp of the slime (the slots 17..22).  The cloak of the apparition
#   (APARITIN.SHP 1382 pixels of the frame 0), of the wraith (WRAITH.SHP) and
#   of the guard (TCABAL.SHP 550 pixels of the frame 0) came out bright
#   green, and the guard came out green altogether.  The lining of the cloak
#   is the dark cloth: the slot takes the darkest brown of the ramp of the
#   shadows of the same palette (the slot 63, (28, 12, 12)), and the guard
#   keeps the gold of his armour.
# * the healing of 1994 (HEAL.SHP, HEALI.SHP): the shapes are drawn with the
#   slots 2..5 and 143 of the palette of the effects (col.FXPAL.COL), and
#   those slots are white, pale yellow, yellow and orange there: the heal
#   came out warm.  The operator: the healing in the game is blue.  The
#   slots take the blue ramp of the same palette of the effects (the slots
#   9..12: (80, 198, 255), (80, 137, 255), (101, 105, 182), (60, 64, 153))
#   and its lightest cyan for the white slot 2.
MEMBER_SLOT_PATCHES = {
    "APARITIN.SHP": {20: (28, 12, 12)},
    "WRAITH.SHP": {20: (28, 12, 12)},
    "TCABAL.SHP": {20: (28, 12, 12)},
    "HEAL.SHP": {2: (224, 246, 255), 3: (80, 198, 255),
                 4: (80, 137, 255), 5: (101, 105, 182),
                 143: (80, 198, 255)},
    "HEALI.SHP": {2: (224, 246, 255), 3: (80, 198, 255),
                  4: (80, 137, 255), 5: (101, 105, 182),
                  143: (80, 198, 255)},
}


def palette_of_vcn(maps, name, upper=None):
    """The palette of a level: the fourth table of the .VCN of the level."""
    entry = maps.get("maps", {}).get(name + ".VCN")
    if not entry:
        return None
    data = bytes.fromhex(entry["data"])
    if len(data) < VCN_SHIFT:
        return None
    length = data[0] | (data[1] << 8)
    offset = VCN_SHIFT + length + VCN_COLOURS
    palette = data[offset:offset + VCN_PALETTE]
    if len(palette) != VCN_PALETTE:
        return None
    # The palette of the level is the lower half of the palette of the
    # screen; the upper half is the half of the general layer: the engine
    # loads the table of the level into the lower half of the palette of the
    # screen and leaves the upper half of the general layer alone.
    if upper is None:
        upper = bytes(768 - VCN_PALETTE)
    out = bytearray(expand6(palette) + upper)
    # The placeholder magenta of the own half of the palette of the level
    # takes the colour of the art (PALETTE_SLOT_PATCHES).
    for slot, colour in PALETTE_SLOT_PATCHES.get(name, {}).items():
        at = slot * 3
        if at + 3 <= VCN_PALETTE and tuple(out[at:at + 3]) == (255, 0, 255):
            out[at:at + 3] = bytes(colour)
    return bytes(out)


def picture_of_monster(raw):
    """The table of the remap of the slots of a monster: the picture 16 of the
    file of the monster.

    The engine of 1994 gives a monster the picture of its palette (upstream
    engine/sprites_lol.cpp: loadMonsterShapes).  The picture is the table of
    the remap: the first column is the colour of the level, the second is the
    colour of the monster.  The picture of the wraith is 3x14, and the
    thirteen colours of its figures are in it: the figure of the monster is
    drawn with the palette of the level and with the colours of the picture.
    """
    if not raw:
        return None
    container, _is_cps = strip_cps_container(raw)
    frames = parse_shp(container)
    if not frames or len(frames) < 17:
        return None
    frame = frames[16]
    if frame is None or frame["color_table"] is not None:
        return None
    width = frame["width"]
    pixels = frame["pixels"]
    if not pixels:
        return None
    if isinstance(pixels[0], int):
        rows = [pixels[y * width:(y + 1) * width]
                for y in range(frame["height"])]
    else:
        rows = [list(row) for row in pixels]
    remap = {}
    for row in rows:
        if len(row) < 2:
            continue
        base, own = row[0], row[1]
        if own and own != base:
            remap[base] = own
    return remap or None


def palette_of_ice(palette):
    """The palette of the ice of the spell of 1994.

    While the spell is on, the engine paints the screen in the colour of the
    ice (the palette tpal of LoLEngine::processMagicIce): every colour of the
    lower half of the screen loses its red and doubles its blue, and the
    shards of the ice are drawn with it.
    """
    out = bytearray(palette)
    for i in range(1, 128):
        if (i + 1) * 3 > len(palette):
            break
        r = palette[i * 3] * 63 // 255
        g = palette[i * 3 + 1] * 63 // 255
        b = palette[i * 3 + 2] * 63 // 255
        avg = (r + g + b) // 3
        out[i * 3] = 0
        out[i * 3 + 1] = avg * 255 // 63
        out[i * 3 + 2] = min(avg * 2, 63) * 255 // 63
    out[0] = out[1] = out[2] = 0
    return bytes(out)


def read_corpus(pak_dir, extra_pak_dirs):
    """The members of the PAK corpus: the name and the bytes of every copy."""
    index = build_index(pak_dir)
    layer_prefixes = []
    for extra in extra_pak_dirs:
        merge_layer(index, extra)
        layer_prefixes.append(os.path.basename(os.path.normpath(extra)).upper() + "/")
    corpus = {}
    for pak in ordered_paks(index, layer_prefixes):
        info = index["pak_files"][pak]
        path = info.get("path") or os.path.join(pak_dir, pak)
        with open(path, "rb") as handle:
            for entry in info["entries"]:
                name = entry["name"].upper()
                if not (name.endswith(".SHP") or name.endswith(".WSA")
                        or name.endswith(".CPS")):
                    continue
                handle.seek(entry["offset"])
                corpus.setdefault(name, []).append((pak, handle.read(entry["size"])))
    return corpus


def level_of_listing(name):
    """The level of a listing: the name of the script names it."""
    match = re.match(r"^LEVEL(\d+)\.", name)
    if not match:
        return None
    return int(match.group(1))


def graphics_of_level(asm_dir, level):
    """The graphics of a level: the script LEVELn.INI names them."""
    path = os.path.join(asm_dir, "LEVEL%d.INI.asm" % level)
    if not os.path.exists(path):
        return None, None
    for call in parse_calls(path):
        if call["call"] != "olol_loadLevelGraphics" or not call["strings"]:
            continue
        names = call["strings"]
        return names[0].upper(), (names[1].upper() if len(names) > 1 else None)
    return None, None


def read_backgrounds(path):
    """The background of every animation that the scripts of the game play.

    The table is made by the tool tools/graphics/wsa_backgrounds.py: the
    background of an animation is the background of the page when the
    animation is played, and not the background of the page when the
    animation is created (the script creates the animations of a scene
    before it loads the background of the scene).
    """
    table = {}
    if not path or not os.path.exists(path):
        return table
    with open(path) as handle:
        header = handle.readline().rstrip("\n").split("\t")
        index = dict((name, number) for number, name in enumerate(header))
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < len(header):
                continue
            script = row[index["script"]] if "script" in index else ""
            member = row[index["member"]].upper() if "member" in index else ""
            background = row[index["background"]].upper() if "background" in index else ""
            if not member:
                continue
            table.setdefault((script, member), background)
    return table


def scenes_of_listing(path, level_graphics, backgrounds=None):
    """The scenes of a script: the level it plays and the background of
    every cutscene, and the members of the game that belong to them.
    The animations of the script are collected as well: the movie, the
    place of it and the sounds that play with it."""
    level, level_palette = level_graphics
    background = None
    scenes = []
    animations = []
    for call in parse_calls(path):
        name = call["call"]
        strings = call["strings"]
        if name == "olol_loadLevelGraphics":
            if strings:
                level = strings[0].upper()
            level_palette = strings[1].upper() if len(strings) > 1 else None
            background = None
        elif name == "olol_loadBitmap":
            if strings:
                background = strings[0].upper()
        elif name == "olol_setupBackgroundAnimationPart":
            # the parts of an animation: the sound of a part of it
            index = number_of(call["args"][0]) if call["args"] else None
            sfx = number_of(call["args"][8]) if len(call["args"]) > 8 else None
            frame = number_of(call["args"][9]) if len(call["args"]) > 9 else None
            for animation in animations:
                if animation["index"] == index:
                    if sfx is not None and sfx >= 0:
                        animation["parts"].append((sfx, frame))
                    break
        elif name == "olol_playSoundEffect":
            track = number_of(call["args"][0]) if call["args"] else None
            if track is not None and animations:
                animations[-1]["tracks"].append(track)
        elif name in ("olol_loadLevelShapes", "olol_loadMonsterShapes",
                      "olol_loadDoorShapes"):
            if strings:
                scenes.append({"member": strings[0].upper(),
                               "scene": ("level", level, level_palette),
                               "script": os.path.basename(path)})
        elif name == "olol_initAnimStruct":
            if strings:
                member = strings[0].upper() + ".WSA"
                # The background of the animation is the background of the
                # page when the animation is played: the table of the
                # scenes knows it (the tool wsa_backgrounds.py).
                if backgrounds is not None:
                    found = backgrounds.get((os.path.basename(path), member))
                    if found is not None:
                        background = found
                scenes.append({
                    "member": member,
                    "scene": ("background", background, None) if background
                    else ("level", level, level_palette),
                    "script": os.path.basename(path)})
                animations.append(animation_of(call, background, level,
                                               level_palette, path))
    return scenes, animations


def animation_of(call, background, level, level_palette, path):
    """The animation of a call of the engine: the movie, the index of the
    animation, the place of it on the screen, the number of the ticks
    between the frames of it and the sounds that play with it.

    The call of the engine (olol_initAnimStruct) names the movie (the
    first argument is the name of the file), the index of the animation,
    the place of it on the screen and the time between the frames of it.
    The parts of the animation (olol_setupBackgroundAnimationPart) name
    the sound of a part and the frame the sound plays at; the sounds the
    script plays (olol_playSoundEffect) belong to the animation of the
    moment.
    """
    args = call["args"]

    def number(index):
        return number_of(args[index]) if len(args) > index else None

    return {
        "member": call["strings"][0].upper() + ".WSA",
        "index": number(1),
        "x": number(2),
        "y": number(3),
        "delay": number(4),
        "background": background,
        "scene": ("background", background, None) if background
        else ("level", level, level_palette),
        "script": os.path.basename(path),
        "tracks": [],
        "parts": [],
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--asm", required=True,
                        help="the directory of the listings of the scripts")
    parser.add_argument("--tim", default="port/data/tim.json",
                        help="the data of the cinematics")
    parser.add_argument("--pak-dir", default="game/_iso/DATA")
    parser.add_argument("--extra-pak-dir", action="append", default=[])
    parser.add_argument("--graphics-index", default="port/data/graphics-index.json")
    parser.add_argument("--maps", default="port/data/maps.json")
    parser.add_argument("--manifest", default="game/graphics/png/manifest.tsv")
    parser.add_argument("--census", default=None,
                        help="the census of the draws (the measured keys)")
    parser.add_argument("--out", required=True)
    parser.add_argument("--backgrounds", default=None,
                        help="the table of the scenes: the background of "
                             "every animation that the scripts play")
    parser.add_argument("--palette-out", default=None,
                        help="the folder of the palettes of the scenes (the "
                             "pack is baked with them and with the palettes "
                             "of the census of the draws)")
    args = parser.parse_args(argv)

    graphics_index = json.load(open(args.graphics_index))
    maps = json.load(open(args.maps))
    corpus = read_corpus(args.pak_dir, args.extra_pak_dir)

    # The palette of the members of the corpus that carry one: the movie
    # with the flag of the palette and the background of a cutscene (the
    # palette of the screen at the moment it was drawn).
    own_palette = {}
    for name, copies in corpus.items():
        for _pak, raw in copies:
            palette = member_own_palette(raw)
            if palette is not None:
                own_palette.setdefault(name, palette)
                break

    # The palette of the general layer: the palette of the picture of the
    # layer of the interface (PLAYFLD.CPS).  The engine loads it into the
    # palette of the screen at the start, and the level loads its own table
    # into the lower half only: the upper half of the palette of the screen
    # of a level is the half of the general layer.
    general_palette = own_palette.get("PLAYFLD.CPS")
    general_upper = general_palette[384:768] if general_palette else bytes(384)

    # The members of the pack: the name and the container it is in.  The
    # manifest of the pack is the list of them when the pack is made; when
    # the census runs before the pack is baked (the census of the scenes
    # runs before it), the corpus of the game is the list of them.
    members = {}
    if args.manifest and os.path.exists(args.manifest):
        with open(args.manifest) as handle:
            handle.readline()
            for line in handle:
                row = line.rstrip("\n").split("\t")
                members.setdefault(row[1].upper(), row[0])
    else:
        for name in corpus:
            members.setdefault(name, "")

    # The scenes of the cinematics: the blocks of the data of the
    # cinematics name the movie and the background it is played over.
    scenes = []
    animations = []
    if args.tim and os.path.exists(args.tim):
        for name, block in load_blocks(args.tim).items():
            background = (block.get("cps") or "").upper()
            scenes.append({
                "member": name.upper(),
                "scene": ("background", background, None) if background
                else ("level", None, None),
                "script": block.get("tim", "")})

    # The scenes of the scripts of the levels.
    backgrounds = read_backgrounds(args.backgrounds)
    levels = {}
    for name in sorted(os.listdir(args.asm)):
        if not name.endswith(".asm"):
            continue
        level = level_of_listing(name)
        level_graphics = graphics_of_level(args.asm, level) if level else (None, None)
        if level and level_graphics[0]:
            levels[level] = level_graphics
        found, found_animations = scenes_of_listing(
            os.path.join(args.asm, name), level_graphics, backgrounds)
        for scene in found:
            scenes.append(scene)
        for animation in found_animations:
            animations.append(animation)

    # The key of the palette of every scene.
    keys = {}
    palette_of = {}
    members_of_scene = {}

    def key_of_scene(scene):
        kind, name, override = scene
        if not name:
            return None, None
        if kind == "background":
            palette = own_palette.get(name)
            if palette is None:
                return None, None
            return "scn." + name, palette
        if override:
            palette = palette_of_index(graphics_index, override)
            if palette is not None:
                return ("scn." + override,
                        expand6(palette[:VCN_PALETTE]) + general_upper)
        palette = palette_of_vcn(maps, name, general_upper)
        if palette is None:
            return None, None
        return "scn." + name, palette

    for scene in scenes:
        key, palette = key_of_scene(scene["scene"])
        if key is None:
            continue
        keys.setdefault(key, palette)
        palette_of.setdefault(scene["member"], key)
        members_of_scene.setdefault(key, set()).add(scene["member"])

    # The scenery of a level is the shape of the graphics of the level: the
    # engine loads it when the level starts (the table of the shapes of the
    # levels, staticres_lol.cpp), and the script of the level names it only
    # when it loads it itself.
    for level in sorted(levels):
        name, override = levels[level]
        member = name + ".SHP"
        if member not in members:
            continue
        key, palette = key_of_scene(("level", name, override))
        if key is None:
            continue
        keys.setdefault(key, palette)
        palette_of.setdefault(member, key)
        members_of_scene.setdefault(key, set()).add(member)

    # The backgrounds of the game are scenes of their own.
    for member in members:
        if member in palette_of:
            continue
        if member.endswith(".CPS") and member in own_palette:
            key = "scn." + member
            keys.setdefault(key, own_palette[member])
            palette_of[member] = key
            members_of_scene.setdefault(key, set()).add(member)


    # === The rules of the palette of a member that the script does not name
    # (the section 10 of the handover): a member that is not drawn by a
    # script of a level takes the palette of the layer where it lives -- the
    # effects of the general layer, the objects of the level of its pack, the
    # palette that the engine loads next to it. ===
    paks_of = {}
    for _name, _copies in corpus.items():
        paks_of[_name] = set(_pak for _pak, _raw in _copies)

    def palette_of_key(key):
        if key.startswith("pub"):
            # The palette the census of the draws measured (the dump of the
            # host of the publication of the palette).
            if not args.census:
                return None
            path = os.path.join(args.census, "palettes", "pal." + key[3:])
            if not os.path.exists(path):
                return None
            with open(path, "rb") as handle:
                return handle.read(768)
        if key.startswith("scn."):
            _name = key[4:]
            _raw = palette_of_index(graphics_index, _name)
            if _raw is not None:
                # The palette of a CPS or PAL file of the game is the full
                # 256 colour VGA palette of the scene.  The members that the
                # script draws with the upper half of that palette (the gas
                # of the mine, the scrolls, the book, the compass) take their
                # colour from the upper half; truncating the palette to the
                # 128 colours of a level threw that half away and the member
                # came out dead or garbled.  Expand all 256 colours.
                _full = _raw[:768]
                if len(_full) < 768:
                    _full = _full + bytes(768 - len(_full))
                return expand6(_full)
            return palette_of_vcn(maps, _name, general_upper)
        if key.startswith("col."):
            _raw = palette_of_index(graphics_index, key[4:])
            if _raw is None:
                return None
            # The .COL palettes of the game are 6 bit VGA (the values 0..63);
            # the port draws every palette 8 bit, so they are expanded here the
            # way the screen palette is (Screen::setScreenPalette).  Without
            # this the effects of the general layer come out dim -- the colour
            # is right, the brightness a quarter of it.
            if _raw and max(_raw) <= 63:
                _raw = expand6(_raw)
            return _raw
        if key.startswith("own."):
            # The palette a member carries itself (the flag 0x01 of the WSA):
            # the key own.<member>.pal names the file the census writes, and
            # the bake reads it by its name.  Another member can take it (the
            # operator: RICHARD1 and RICHARD3 take the palette RICH1 carries).
            _member = key[4:]
            if _member.endswith(".pal"):
                _member = _member[:-4]
            return own_palette.get(_member)
        return None

    # The scene of every level: the graphics that LEVELn.INI names, or their
    # override, as a key of a palette.
    scene_of_level = {}
    for _level in sorted(levels):
        _name, _override = levels[_level]
        if not _name:
            continue
        _key = "scn." + (_override if _override else _name)
        if palette_of_key(_key) is None:
            _key = "scn." + _name
        if palette_of_key(_key) is not None:
            scene_of_level[_level] = _key

    # The palette of the effects of the general layer and the palette that
    # the engine loads next to the mist of the level.
    FX_KEY = "col.FXPAL.COL"
    ENGINE_PALETTE = {"DARKLITE.WSA": "col.LITEPAL1.COL"}
    for _key in [FX_KEY] + list(ENGINE_PALETTE.values()):
        if _key not in keys:
            _pal = palette_of_key(_key)
            if _pal is not None:
                keys[_key] = _pal

    # R2: the effects of the general layer take the palette of the effects.
    # The general layer wins over the scene: an effect of it is an effect
    # wherever the script of a level draws it.  Only the animations of the
    # layer are effects: the backgrounds (CPS) of the layer keep the
    # palette of their own, and the shapes keep the key they had.
    if FX_KEY in keys:
        for member in members:
            if not member.upper().endswith(".WSA"):
                continue
            if not any(_pak in ("GENERAL.PAK", "ENG/GENERAL.PAK")
                       for _pak in paks_of.get(member, ())):
                continue
            palette_of[member] = FX_KEY
            members_of_scene.setdefault(FX_KEY, set()).add(member)

    # R7: the palette that the engine loads next to the member.
    for member, _key in ENGINE_PALETTE.items():
        if _key in keys:
            palette_of.setdefault(member, _key)
            members_of_scene.setdefault(_key, set()).add(member)

    # R8: the shapes of the general layer (the icons of the items, the
    # effects of the interface) are drawn with the palette of the screen of
    # the scene they stand in, and their colours live in the upper half of
    # the palette of the screen -- the half of the general layer.  The pack
    # holds one palette for a member: the palette of the screen of the
    # level 1 (the scene the census of the draws has covered) is taken.
    GENERAL_KEY = "scn.GENERAL"
    if general_palette is not None:
        _general = palette_of_vcn(maps, "CAVE1", general_upper)
        keys[GENERAL_KEY] = _general if _general else general_palette
    for member in members:
        if member in palette_of:
            continue
        for _pak in sorted(paks_of.get(member, ())):
            if _pak.upper() in ("GENERAL.PAK", "STARTUP.PAK",
                                "ENG/GENERAL.PAK", "ENG/STARTUP.PAK"):
                palette_of[member] = GENERAL_KEY
                members_of_scene.setdefault(GENERAL_KEY, set()).add(member)
                break

    # R4: a member of a movie of a cutscene takes the scene of the cutscene
    # in which the movie is played: the background at the moment of
    # runTimScript (the last loadBitmap), or the scene of the level.
    film_scene = {}
    for _name in sorted(os.listdir(args.asm)):
        if not _name.endswith(".asm"):
            continue
        _level = level_of_listing(_name)
        _cur = scene_of_level.get(_level) if _level else None
        _bg = None
        _slot_film = {}
        for _call in parse_calls(os.path.join(args.asm, _name)):
            _kind = _call["call"]
            _strings = _call["strings"]
            _args = _call["args"]
            if _kind == "olol_loadLevelGraphics":
                _bg = None
            elif _kind == "olol_loadBitmap" and _strings:
                _bg = _strings[0].upper()
            elif _kind == "olol_loadTimScript" and _strings:
                _slot = number_of(_args[0]) if _args else None
                if _slot is not None and _slot not in _slot_film:
                    _slot_film[_slot] = _strings[0].upper()
            elif _kind == "olol_releaseTimScript":
                _slot = number_of(_args[0]) if _args else None
                if _slot is not None:
                    _slot_film.pop(_slot, None)
            elif _kind == "olol_runTimScript":
                _slot = number_of(_args[0]) if _args else None
                _movie = _slot_film.get(_slot)
                if _movie and _movie not in film_scene:
                    _key = None
                    if _bg:
                        _key, _pal = key_of_scene(("background", _bg, None))
                    if _key is None:
                        _key = _cur
                    if _key:
                        film_scene[_movie] = _key
    _members_of_movie = {}
    if args.tim and os.path.exists(args.tim):
        for _member, _block in load_blocks(args.tim).items():
            _movie = (_block.get("tim") or "").upper()
            _members_of_movie.setdefault(_movie, set()).add(_member.upper())
    for _movie, _key in film_scene.items():
        for _member in _members_of_movie.get(_movie + ".TIM", ()):
            if _member not in palette_of:
                palette_of[_member] = _key
                members_of_scene.setdefault(_key, set()).add(_member)

    # R5: a member named directly in the data of the script of a level takes
    # the palette of that level.
    _index = build_index(args.pak_dir)
    for _extra in args.extra_pak_dir:
        merge_layer(_index, _extra)
    _inf = {}
    for _pak, _info in _index["pak_files"].items():
        _path = _info.get("path") or os.path.join(args.pak_dir, _pak)
        try:
            with open(_path, "rb") as _handle:
                for _entry in _info["entries"]:
                    _n = _entry["name"].upper()
                    if _n.endswith(".INF"):
                        _handle.seek(_entry["offset"])
                        _inf[_n] = _handle.read(_entry["size"])
        except OSError:
            continue
    _need = [m for m in members if m.endswith(".WSA") and m not in palette_of]
    if _inf and _need:
        _names = sorted(set(m[:-4] for m in _need), key=len, reverse=True)
        _pat = re.compile("(?<![A-Z0-9_])(" +
                          "|".join(re.escape(n) for n in _names) +
                          ")(?![A-Z0-9_])")
        for _iname in sorted(_inf):
            _match = re.match(r"^LEVEL(\d+)\.INF$", _iname)
            if not _match:
                continue
            _scene = scene_of_level.get(int(_match.group(1)))
            if not _scene:
                continue
            for _hit in set(_pat.findall(
                    _inf[_iname].decode("latin-1").upper())):
                _member = _hit + ".WSA"
                if _member not in palette_of:
                    palette_of[_member] = _scene
                    members_of_scene.setdefault(_scene, set()).add(_member)

    # R6: the objects of the layer of a level (O##.PAK) take the palette of
    # that level.  O00A is the layer of the interface: it is not a level.
    for member in members:
        if member in palette_of:
            continue
        for _pak in sorted(paks_of.get(member, ())):
            _match = re.match(r"^O(\d\d)", _pak.upper())
            if _match:
                _level = int(_match.group(1))
                if _level and _level in scene_of_level:
                    palette_of[member] = scene_of_level[_level]
                    members_of_scene.setdefault(scene_of_level[_level],
                                                set()).add(member)
                break

    # The palette corrections of the operator (the build review): the member
    # takes the palette the operator names, over the rule of the section 10.
    # The key is the palette of the CPS he names, or the palette of the member
    # he points at (DRVICTOR for the gladstone keep, SCROLLE for the scrolls).
    PALETTE_CORRECTIONS = {
        # the palette of TALAMSCA.CPS (the keep folk, the scrolls)
        "DAWN_L.WSA": "scn.TALAMSCA.CPS",
        "GERIM_L.WSA": "scn.TALAMSCA.CPS",
        "NATHL_L.WSA": "scn.TALAMSCA.CPS",
        "PAULSN_L.WSA": "scn.TALAMSCA.CPS",
        "WILL_L.WSA": "scn.TALAMSCA.CPS",
        # the book of the keep: the operator calls it dead and points at the
        # gladstone keep; TALAMSCA.CPS is the palette of the keep folk and it
        # renders the book, while GERIM.CPS (the first guess) left it flat
        "BOOK.WSA": "scn.TALAMSCA.CPS",
        # the scrolls: the operator (the build review, 2026-12-12) calls
        # scn.SCROLL.CPS a regression -- TALAMSCA.CPS was correct in the build
        # he tested -- so they return to TALAMSCA.CPS; SCROLLF/G follow SCROLLE
        "SCROLLE.WSA": "scn.TALAMSCA.CPS",
        "SCROLLF.WSA": "scn.TALAMSCA.CPS",
        "SCROLLG.WSA": "scn.TALAMSCA.CPS",
        # the palette of BRUNO.CPS (the cliff and the tavern folk of YVEL)
        "BRUCLIFF.WSA": "scn.BRUNO.CPS",
        "BRUNORM.WSA": "scn.BRUNO.CPS",
        "BRUSAM.WSA": "scn.BRUNO.CPS",
        # the palette of their own CPS
        "COMNDR2.WSA": "scn.COMNDR2.CPS",
        "COUNC1.WSA": "scn.COUNCIL.CPS",
        "COUNC2.WSA": "scn.COUNCIL.CPS",
        "COUNC3.WSA": "scn.COUNCIL.CPS",
        "COUNC4.WSA": "scn.COUNCIL.CPS",
        # the palette of TAVERN.CPS
        "TIMOTHYL.WSA": "scn.TAVERN.CPS",
        "PHILIP.WSA": "scn.TAVERN.CPS",
        "TYRUS_L.WSA": "scn.TAVERN.CPS",
        # the compass of the HUD: the operator offered Roland's Manor or a
        # standard palette; ROLAND.CPS renders it blank, but TAVERN.CPS (the
        # palette of the level where the compass stands) renders the dial, the
        # bezel and the needle -- 96% of its pixels are in the upper half
        "COMPASSE.WSA": "scn.TAVERN.CPS",
        "COMPASSF.WSA": "scn.TAVERN.CPS",
        "COMPASSG.WSA": "scn.TAVERN.CPS",
        # the gladstone keep: the palette DRVICTOR carries (scn.GERIM.CPS)
        "DRGEREM.WSA": "scn.GERIM.CPS",
        "DRNATHAN.WSA": "scn.GERIM.CPS",
        # the portcullis of the level 1: the level 1 takes the scenery of the
        # keep (LEVEL1.INI names KEEP), so the picture of the portcullis is
        # drawn over the palette of the keep, and not over the palette of the
        # caves of the level 5 (CAVE1) that the operator called wrong (the
        # review of 2026-12-13).
        "PORTCLLS.WSA": "scn.KEEP",
        # The wraith of the tower carries a palette of its own: the engine of
        # 1994 gives a monster the picture of the palette that is the shape 16
        # of the file of the monster (upstream engine/sprites_lol.cpp:
        # loadMonsterShapes), and the wraith carries it (3x14: the column 0 is
        # the colour of the level, the column 1 is the colour of the monster),
        # so the picture of the wraith is drawn with that palette and not with
        # the palette of the level (the apparition and the guard of the tower
        # carry no such picture, so they keep the colours of the level).
        # The census has no rule for that remap yet, so the wraith keeps the
        # palette of the level (scn.TOWER1) and the member is still to be
        # corrected (the review of the operator of 2026-12-13).
        "DOOR.SHP": "scn.GENERAL",
        # the pumps of the level 12 (Urbish): the palette of the screen of the
        # level, not the palette of the picture of the background -- the game
        # loads the picture of the background into the slot 3 and the movie is
        # drawn with the palette of the screen (the level)
        "PUMP1.WSA": "scn.URBISH",
        "PUMP2.WSA": "scn.URBISH",
        "PUMP3.WSA": "scn.URBISH",
        "PUMP4.WSA": "scn.URBISH",
        "PUMP5.WSA": "scn.URBISH",
        # the ruby of the truth: a member of the pack of level 28 (O28A) that
        # the census has never seen drawn, so the scene rule gave it the VCN
        # palette of the castle (128 colours, no upper half) and the 34% of its
        # pixels in the upper half came out black.  The backdrop of level 28,
        # KING_LAY.CPS, is the full palette of the scene and renders the ruby.
        "TRUTH.WSA": "scn.KING_LAY.CPS",
        # the gas of the Draracle cave
        "GASEXP1.WSA": "scn.DRARACLE.CPS",
        "GASEXP2.WSA": "scn.DRARACLE.CPS",
        "GASEXP3.WSA": "scn.DRARACLE.CPS",
        # the magic shroud of the castle (level 28): the engine fades it
        # through LITEPAL1/2/3; LITEPAL1 is the first, partial fade and it
        # leaves the centre of the frame black.  LITEPAL3 is the full, restored
        # palette and renders the temple without the black void.
        "DARKLITE.WSA": "col.LITEPAL3.COL",
        # BIGVIC of the catwalk caves (level 23, O23A): the operator first
        # named TALAMSCA.CPS, but it left magenta and blue patches on the
        # face.  BIGVIC lives in the pack of the DARKCOM scene and that
        # palette renders the portrait clean -- the warm skin, the hair, the
        # mustache and the studded strap all read.
        "BIGVIC.WSA": "scn.DARKCOM.CPS",
        # The faces of the heroes of the screen of the choice.  The
        # portraits are cut out of the picture of that screen: the search of
        # the indices of the pixels of a face in the pictures of the game
        # (the indices of the shape against the indices of the picture)
        # finds FACE01, FACE05, FACE08 and FACE09 in CHAR.CPS (at 154,127 /
        # 271,127 / 212,127 / 96,127), and not one of the nine faces is in a
        # picture with another palette.  The palette of the screen of the
        # choice is the palette of the picture CHAR.CPS (the key
        # scn.CHAR.CPS of the census).
        # The key pub652 that the census measured when it drew FACE05 is the
        # palette of that screen in a moment of a fade (every colour of
        # pub652 is the colour of scn.CHAR.CPS darkened), so the faces came
        # out dark (the review of the operator of 2026-12-13).
        "FACE01.SHP": "scn.CHAR.CPS",
        "FACE05.SHP": "scn.CHAR.CPS",
        "FACE02.SHP": "scn.CHAR.CPS",
        "FACE03.SHP": "scn.CHAR.CPS",
        "FACE04.SHP": "scn.CHAR.CPS",
        "FACE06.SHP": "scn.CHAR.CPS",
        "FACE07.SHP": "scn.CHAR.CPS",
        "FACE08.SHP": "scn.CHAR.CPS",
        "FACE09.SHP": "scn.CHAR.CPS",
        # The auto button of the pedestal (the arrow of the compass): the
        # tips of the arrow are drawn with the slots 192..195 of the palette
        # of the screen, and the general layer keeps those slots in reserve
        # (they are magenta in the palette of the picture of the interface),
        # so the button came out with magenta pixels.  The picture of the
        # pedestal is CHAR.CPS, and its slots 192..195 hold the colours of
        # the arrow (the review of the operator of 2026-12-13).
        "AUTOBUT.SHP": "scn.CHAR.CPS",
        # The flag of the camp (ENG/INTRO6.PAK): the movie is a delta of the
        # page of the indices (the flags 0x10 of the TIM, no background of
        # its own), it is drawn 173 times in the scene of the camp, and the
        # census of the draws measured the palette of the screen under those
        # draws: twenty palettes of the fade, and the fully lit one (pal.339
        # and pal.340, byte for byte) is the palette of the picture PIGGY.CPS
        # of the scene.  The key pub454 of the wave W42.13 was the palette of
        # the fade that the accepted pack held, and the donor TENT.WSA of the
        # wave W42.51 was the palette of the figures of the camp and not of
        # the scene: the operator chose the palette of the scene by the
        # measurements (the 16th of December).  The reserved half of the
        # palette of PIGGY.CPS (the placeholder magenta) is filled by the
        # half of the general layer in the baker of the pack.
        "SITEFLAG.WSA": "scn.PIGGY.CPS",
        # exactly the palette RICH1 carries (the operator, 2026-12-12): RICH1
        # is in ENG/INTRO5.PAK with the flag 0x01, RICHARD1/3 carry none
        "RICHARD1.WSA": "own.RICH1.WSA.pal",
        "RICHARD3.WSA": "own.RICH1.WSA.pal",
        # The healing of 1994: the shapes of the spell are drawn with the
        # colours of the effects (the tables of the transparency are built
        # from FXPAL.COL: LoLEngine::createTransparencyTables, and the colours
        # of the spell are the slots 2..5 of that palette: white, pale
        # yellow, yellow, orange).  In the palette of the general layer those
        # slots are red and pink, and the healing came out red (the review of
        # the operator of 2026-12-13: the healing in the game is not red).
        "HEAL.SHP": "col.FXPAL.COL",
        "HEALI.SHP": "col.FXPAL.COL",
    }
    for _member, _key in PALETTE_CORRECTIONS.items():
        # The key can be a key the census builds itself: the synthetic
        # scn.GENERAL of the rule R8 (the palette of the screen of the
        # general layer) is not a file of the game, so palette_of_key cannot
        # resolve it and the correction was dropped silently (the door of
        # the credits of the finale stayed on the fallback pub568 and came
        # out grey).  The keys the census has built come first.
        _pal = keys.get(_key)
        if _pal is None:
            _pal = palette_of_key(_key)
        if _pal is None:
            print("the correction of the operator does not resolve: %s -> %s"
                  % (_member, _key), file=sys.stderr)
            continue
        keys[_key] = _pal
        palette_of[_member] = _key
        members_of_scene.setdefault(_key, set()).add(_member)

    # The palette of a monster of its own and the palette of the ice of the
    # spell of 1994: the two palettes the engine builds by itself.
    def palette_of_the_member(member):
        key = palette_of.get(member)
        if key is None:
            return None, None
        palette = keys.get(key)
        if palette is None:
            palette = palette_of_key(key)
        if palette is None:
            return None, None
        return key, palette

    # The wraith of the tower carries a picture of its own palette: the
    # picture 16 of its file is the table of the remap of the slots (the first
    # column is the colour of the level, the second is the colour of the
    # monster: the engine of 1994 draws the monster with it, upstream
    # engine/sprites_lol.cpp: loadMonsterShapes).  The apparition and the
    # guard of the tower carry no such picture (their files hold sixteen
    # figures), so they keep the colours of the level.
    for _member in ("WRAITH.SHP",):
        _copies = corpus.get(_member)
        _remap = picture_of_monster(_copies[0][1]) if _copies else None
        _key, _base = palette_of_the_member(_member)
        if not _remap or _base is None:
            print("the palette of the monster does not resolve: %s" % _member,
                  file=sys.stderr)
            continue
        _palette = bytearray(_base)
        for _from, _to in _remap.items():
            if (_from + 1) * 3 > len(_palette) or (_to + 1) * 3 > len(_palette):
                continue
            _palette[_from * 3:_from * 3 + 3] = _base[_to * 3:_to * 3 + 3]
        _key = "mon." + _member
        keys[_key] = bytes(_palette)
        palette_of[_member] = _key
        members_of_scene.setdefault(_key, set()).add(_member)
        print("the monster %s carries a palette of its own: %s" % (_member, _remap))

    # The ice of the spell of 1994: while the spell is on, the engine paints
    # the screen in the colour of the ice (the palette tpal of
    # LoLEngine::processMagicIce), and the shards of the ice are drawn with
    # it.  The shards are the figure of the general layer, so the palette of
    # the screen of the layer is the one that is tinted.
    for _member in ("ICE.SHP",):
        _key, _base = palette_of_the_member(_member)
        if _base is None:
            print("the palette of the ice does not resolve: %s" % _member,
                  file=sys.stderr)
            continue
        _key = "ice." + _member
        keys[_key] = palette_of_ice(_base)
        palette_of[_member] = _key
        members_of_scene.setdefault(_key, set()).add(_member)

    # The slots of the palette of a member that the review of the operator
    # corrected (MEMBER_SLOT_PATCHES): the member takes a palette of its own,
    # the palette of its key with the listed slots replaced.
    for _member, _slots in MEMBER_SLOT_PATCHES.items():
        if _member not in palette_of:
            print("the patched member has no palette: %s" % _member,
                  file=sys.stderr)
            continue
        _key, _base = palette_of_the_member(_member)
        if _base is None:
            print("the palette of the patched member does not resolve: %s" % _member,
                  file=sys.stderr)
            continue
        _palette = bytearray(_base)
        for _slot, _colour in _slots.items():
            if (_slot + 1) * 3 > len(_palette):
                continue
            _palette[_slot * 3:_slot * 3 + 3] = bytes(_colour)
        _key = "pat." + _member
        keys[_key] = bytes(_palette)
        palette_of[_member] = _key
        members_of_scene.setdefault(_key, set()).add(_member)
        print("the member %s takes the slots %s of a palette of its own"
              % (_member, ", ".join(str(s) for s in sorted(_slots))))

    # The measured keys of the census of the draws: the truth, where the
    # census has seen the member drawn.  A member that the census never
    # saw drawn keeps the fallback key of the census, and the scene of the
    # script is better than the fallback.
    measured = {}
    fallback = {}
    draws_of = {}
    if args.census:
        path = os.path.join(args.census, "members.tsv")
        if os.path.exists(path):
            with open(path) as handle:
                head = handle.readline().rstrip("\n").split("\t")
                index = {name: i for i, name in enumerate(head)}
                for line in handle:
                    row = line.rstrip("\n").split("\t")
                    draws = int(row[index["draws"]]) if "draws" in index else 0
                    draws_of[row[index["member"]].upper()] = draws
        path = os.path.join(args.census, "palette-keys.tsv")
        if os.path.exists(path):
            with open(path) as handle:
                handle.readline()
                for line in handle:
                    row = line.rstrip("\n").split("\t")
                    if len(row) < 2 or not row[0]:
                        continue
                    member = row[0].upper()
                    if draws_of.get(member, 0) > 0:
                        measured[member] = row[1]
                    else:
                        fallback[member] = row[1]

    os.makedirs(args.out, exist_ok=True)
    palettes_dir = args.palette_out or os.path.join(args.out, "palettes")
    os.makedirs(palettes_dir, exist_ok=True)

    default_key = "pub568"
    if fallback:
        counts = collections.Counter(fallback.values())
        default_key = counts.most_common(1)[0][0]

    # The key of every member: the palette of their own, then the scene of
    # the member, then the measurement of the census (when it is not the
    # palette of a fade), then the fallback of the census.
    rows = []
    stats = {"measured": 0, "scene": 0, "fallback": 0, "own": 0}
    for member in sorted(members):
        key = None
        if member in own_palette and member.endswith(".WSA"):
            key = "own"
            stats["own"] += 1
        elif member in palette_of:
            key = palette_of[member]
            stats["scene"] += 1
        if key is None or (key != "own" and is_degenerate(keys.get(key))):
            measured_key = measured.get(member)
            if measured_key == "own":
                key = "own"
            elif measured_key and not is_degenerate(dumps_of(args.census, measured_key)):
                if key is None:
                    key = measured_key
                    stats["measured"] += 1
            elif key is None and member in fallback:
                key = fallback[member]
                stats["fallback"] += 1
        if not key:
            key = default_key
        rows.append((member, key))

    with open(os.path.join(args.out, "palette-keys.tsv"), "w") as handle:
        handle.write("member\tkey\n")
        for member, key in rows:
            handle.write("%s\t%s\n" % (member, key))

    for key, palette in sorted(keys.items()):
        with open(os.path.join(palettes_dir, key), "wb") as handle:
            handle.write(palette)

    with open(os.path.join(args.out, "animations.tsv"), "w") as handle:
        handle.write("member\tscript\tanim_index\tx\ty\tdelay_ticks\t"
                     "background\tpalette_key\ttracks\tparts\n")
        for animation in animations:
            key, _palette = key_of_scene(animation["scene"])
            tracks = ",".join(str(t) for t in animation["tracks"])
            parts = ",".join("%d:%d" % (sfx, frame if frame is not None else 0)
                             for sfx, frame in animation["parts"])
            handle.write("\t".join([
                animation["member"], animation["script"],
                str(animation["index"]), str(animation["x"]),
                str(animation["y"]), str(animation["delay"]),
                animation["background"] or "", key or "", tracks, parts,
            ]) + "\n")

    with open(os.path.join(args.out, "scenes.tsv"), "w") as handle:
        handle.write("scene\tkey\tmembers\n")
        for key in sorted(members_of_scene):
            handle.write("%s\t%s\t%d\n" % (key, key, len(members_of_scene[key])))

    # The check of the scenes against the measurement: the palette of the
    # scene of a member that the census has seen drawn is the palette that
    # the census has measured.
    check = {"same": 0, "other": 0, "none": 0}
    for member, key in rows:
        if not member in measured or not member in palette_of:
            continue
        measured_palette = dumps_of(args.census, measured[member])
        scene_palette = keys.get(palette_of[member])
        if measured_palette is None or scene_palette is None:
            check["none"] += 1
        elif measured_palette[:384] == scene_palette[:384]:
            check["same"] += 1
        else:
            check["other"] += 1

    print("the scenes: %d keys of the palettes" % len(keys))
    print("the animations of the scripts: %d" % len(animations))
    print("the members of the pack: %d" % len(members))
    print("  the palette of their own: %d" % stats["own"])
    print("  the census measured: %d" % stats["measured"])
    print("  the scene of the script: %d" % stats["scene"])
    print("  the fallback of the census: %d" % stats["fallback"])
    print("the check of the scenes against the measurement: %s" % check)
    return 0


if __name__ == "__main__":
    sys.exit(main())
