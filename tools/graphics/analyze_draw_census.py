#!/usr/bin/env python3
"""The census of the draws: which member of the pack is drawn under which palette.

The port writes down every figure that reaches the screen (the lines
``DRAW:`` of its log) with the member of the pack it comes from.  The lines
``CENSUS:`` of the log carry the key of the palette that was in effect at
that moment; they are written only when the environment variable
``LOL_CENSUS`` is set (the log of a normal run does not talk about
palettes).  The key of the
palette is the index of the publication of the palette to the host; the host
dumps every publication, so the dump NNN is the palette of the screen after
the publication NNN.

This tool reads the log and the dumps and

  * checks that the key of every draw is the palette that was really in
    effect (the hash of the dump of the host against the hash of the
    palette of the screen that the port writes with every publication),
  * counts the members and the frames of the pack that were drawn, under one
    palette or under more than one, and the ones that were never drawn,
  * writes the census as a TSV, so that the pack can be built from it.

Usage:
    python3 tools/graphics/analyze_draw_census.py --log <log of the port> \\
        --palette-dir <dir with the dumps> --pak-dir game/_iso/DATA \\
        --out <dir of the census> [--journal <file of the playthrough>]
"""

import argparse
import hashlib
import json
import os
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

DRAW_RE = re.compile(r'^DRAW: member (\S+) frame (\d+) out of the pack of the PNGs$')
CENSUS_RE = re.compile(r'^CENSUS: member (\S+) frame (\d+) palette ([0-9a-f]+) scene ([0-9a-f]+) screen ([0-9a-f]+)$')
PAGE_RE = re.compile(r'^PAGE: page (\d+) member (\S+)$')
PALPUB_RE = re.compile(r'^PALPUB: pub (\d+) count (\d+) start (\d+) pal ([0-9a-f]+)$')
PAL_RE = re.compile(r'^PAL: the host got (\d+) colours at (\d+):')

TOOL_NAME = "tools/graphics/analyze_draw_census.py"


def fnv1a(data):
    h = 0x811c9dc5
    for b in data:
        h ^= b
        h = (h * 0x01000193) & 0xFFFFFFFF
    return h


def read_log(path):
    """Read the lines of the census out of the log of the port."""
    draws = []
    pubs = []
    host_pals = []
    pages = []
    with open(path, "r", errors="replace") as handle:
        for line in handle:
            line = line.rstrip("\n")
            m = CENSUS_RE.match(line)
            if m:
                # The key of the draw is the digest of the palette that was
                # in force at the very moment of the draw: the digest of
                # the palette of the scene and the digest of the palette
                # of the screen.  The number of the publication of the
                # palette is not the key: it lagged behind the draw, and
                # the lag baked the figures of the beginning of a scene
                # with the palette of the boot, which is empty.
                draws.append((m.group(1), int(m.group(2)), m.group(3), m.group(4)))
                continue
            m = DRAW_RE.match(line)
            if m:
                draws.append((m.group(1), int(m.group(2)), "", ""))
                continue
            m = PAGE_RE.match(line)
            if m:
                pages.append((int(m.group(1)), m.group(2)))
                continue
            m = PALPUB_RE.match(line)
            if m:
                pubs.append((int(m.group(1)), int(m.group(2)), int(m.group(3)), m.group(4)))
                continue
            m = PAL_RE.match(line)
            if m:
                host_pals.append((int(m.group(1)), int(m.group(2))))
    return draws, pubs, host_pals, pages


def check_alignment(pubs, host_pals, palette_dir):
    """The key of the palette of a draw is the palette of the dump NNN."""
    report = {
        "publications": len(pubs),
        "publications_of_the_host": len(host_pals),
        "dumps": 0,
        "host_pal_mismatch": 0,
        "hash_mismatch": [],
        "hash_mismatch_count": 0,
        "missing_dumps": [],
    }

    if len(pubs) != len(host_pals):
        report["host_pal_mismatch"] = -1
    else:
        for (pub, count, start, _hash), (hcount, hstart) in zip(pubs, host_pals):
            if count != hcount or start != hstart:
                report["host_pal_mismatch"] += 1

    for pub, _count, _start, pal_hash in pubs:
        path = os.path.join(palette_dir, "pal.%03d" % pub)
        if not os.path.exists(path):
            report["missing_dumps"].append(pub)
            continue
        report["dumps"] += 1
        with open(path, "rb") as handle:
            data = handle.read()
        if len(data) != 768:
            report["hash_mismatch"].append((pub, "the dump is %d bytes" % len(data)))
            report["hash_mismatch_count"] += 1
            continue
        if "%08x" % fnv1a(data) != pal_hash:
            report["hash_mismatch"].append((pub, pal_hash, "%08x" % fnv1a(data)))
            report["hash_mismatch_count"] += 1

    return report


def palette_key_info(palette_dir, prefix="pub"):
    """Every palette of the dumps, named by the digest of its bytes.

    The name of a palette is its digest (the FNV-1a of its 768 bytes, the
    same digest the port prints at every draw): the name does not depend on
    the number of the publication of the palette, and two publications of
    the same palette are the same palette.
    """
    info = {}
    for name in sorted(os.listdir(palette_dir)):
        m = re.match(r'^(pal|intro)\.[0-9]+$', name)
        if not m:
            continue
        path = os.path.join(palette_dir, name)
        if os.path.getsize(path) != 768:
            continue
        with open(path, "rb") as handle:
            data = handle.read()
        digest = "%08x" % fnv1a(data)
        info.setdefault(digest, {
            "key": digest,
            "sha256": hashlib.sha256(data).hexdigest(),
            "bytes": data,
            "dumps": [],
        })
        info[digest]["dumps"].append(name)
    return info


def member_own_palette(raw):
    """The palette of a WSA member that carries one, in the 8 bit form.

    The palette of the file is 6 bit (the VGA form).  The port expands it
    when it hands it over to the host: (v * 0xFF) / 0x3F (the expansion of
    Screen::setScreenPalette, screen.cpp).  The bytes of the member are
    masked with 0x3F when they are read (Palette::loadVGAPalette).
    """
    from wsa_all_frames_extract import parse_wsa_header

    header = parse_wsa_header(raw)
    if header is None or header["palette_size"] != 0x300:
        return None

    offset = header["palette_offset"]
    pal = raw[offset:offset + 0x300]
    if len(pal) != 0x300:
        return None

    return bytes(((v & 0x3F) * 0xFF) // 0x3F for v in pal)


def title_palette(pak_dir, index):
    """The palette of the title screen: the palette of TITLE.CPS."""
    for pak in ("STARTUP.PAK", "GENERAL.PAK"):
        info = index["pak_files"].get(pak)
        if not info:
            continue
        for entry in info["entries"]:
            if entry["name"].upper() != "TITLE.CPS":
                continue
            path = os.path.join(pak_dir, pak)
            with open(path, "rb") as handle:
                handle.seek(entry["offset"])
                data = handle.read(entry["size"])
            if len(data) < 10 + 768:
                continue
            pal_size = struct.unpack_from("<H", data, 8)[0]
            if pal_size < 768:
                continue
            raw = data[10:10 + 768]
            return bytes(((v & 0x3F) * 0xFF) // 0x3F for v in raw)
    return None


def read_journal(path):
    """The scenes of the playthrough, out of the journal of the host."""
    if not path or not os.path.exists(path):
        return {"scenes_drawn": 0, "levels_loaded": 0, "location": "", "room": 0,
                "scene_list": [], "level_list": []}

    out = {"scenes_drawn": 0, "levels_loaded": 0, "location": "", "room": 0,
           "scene_list": [], "level_list": []}
    with open(path, "r", errors="replace") as handle:
        for line in handle:
            line = line.rstrip("\n")
            m = re.match(r'^scenes drawn: (\d+)$', line)
            if m:
                out["scenes_drawn"] = int(m.group(1))
                continue
            m = re.match(r'^levels loaded: (\d+)$', line)
            if m:
                out["levels_loaded"] = int(m.group(1))
                continue
            m = re.match(r'^location: (.*)$', line)
            if m:
                out["location"] = m.group(1)
                continue
            m = re.match(r'^room: (\d+)$', line)
            if m:
                out["room"] = int(m.group(1))
                continue
            m = re.match(r'^iteration (\d+) frame (\d+): scene (\d+) drawn', line)
            if m:
                out["scene_list"].append((int(m.group(1)), int(m.group(2)), int(m.group(3))))
                continue
            m = re.match(r'^iteration (\d+) frame (\d+): level loaded: (\S+)', line)
            if m:
                out["level_list"].append((int(m.group(1)), int(m.group(2)), m.group(3)))
                continue
            m = re.match(r'^iteration (\d+) frame (\d+): new level (\d+)', line)
            if m:
                out["level_list"].append((int(m.group(1)), int(m.group(2)), "level %s" % m.group(3)))
    return out


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--log", required=True, help="the log of the port")
    parser.add_argument("--palette-dir", required=True, help="the dumps of the palette")
    parser.add_argument("--pak-dir", required=True, help="the PAK corpus of the game")
    parser.add_argument("--out", required=True, help="the directory of the census")
    parser.add_argument("--journal", default=None, help="the journal of the playthrough")
    parser.add_argument("--index", default=None, help="the PAK index (built on the fly)")
    parser.add_argument("--extra-pak-dir", default=None,
                        help="another layer of the game (the layer of the language)")
    parser.add_argument("--scene-palettes", default=None,
                        help="the digests of the palettes of the scenes (the tool "
                             "tools/graphics/scene_palettes.py)")
    args = parser.parse_args(argv)

    from pak_indexer import build_index, merge_layer

    draws, pubs, host_pals, pages = read_log(args.log)
    alignment = check_alignment(pubs, host_pals, args.palette_dir)
    palettes = palette_key_info(args.palette_dir)

    # the provenance of the pages: the member that was put into a page.  The
    # copy of a region moves the pixels of the page with the name of the
    # member, and the copy itself is not traced: the members that are only
    # reachable through a copy are the ones that the census cannot see.
    page_owner = {}
    for page, member in pages:
        page_owner[page] = member.upper()

    # the members that were put into a page: they are on the screen when the
    # page they are in is copied into the page of the screen.  A page can hold
    # several members in the course of a run, so every member of every line
    # of the pages counts.
    members_on_a_page = set(member.upper() for _page, member in pages)

    index = build_index(args.pak_dir) if not (args.index and os.path.exists(args.index)) \
        else json.load(open(args.index))
    if args.extra_pak_dir:
        merge_layer(index, args.extra_pak_dir)

    # the census of the reference: the members of the pack and their frames
    pack = {}
    for pak, info in index["pak_files"].items():
        for entry in info["entries"]:
            name = entry["name"].upper()
            if not (name.endswith(".SHP") or name.endswith(".WSA")):
                continue
            pack[name] = {"pak": pak, "kind": name.split(".")[-1]}

    # the draws: member -> frame -> the palettes it was drawn under
    member_palettes = {}
    frame_palettes = {}
    draws_per_member = {}
    unknown_members = {}
    unknown_frames = {}
    unknown_palettes = {}

    # the palettes of the scenes of the game: the digest of the palette of
    # every bitmap of the corpus (the table of the tool
    # tools/graphics/scene_palettes.py).
    scene_members = {}
    if args.scene_palettes and os.path.exists(args.scene_palettes):
        with open(args.scene_palettes) as handle:
            handle.readline()
            for line in handle:
                row = line.rstrip("\n").split("\t")
                if len(row) >= 3 and row[2]:
                    scene_members[row[2]] = row[0]
    for member, frame, scene, screen in draws:
        member = member.upper()
        if member not in pack:
            unknown_members.setdefault(member, 0)
            unknown_members[member] += 1
            continue
        # The key of the draw is the digest of the palette that was in
        # force at the draw: the digest of the palette of the scene.  The
        # palette of the scene is the palette of the bitmap of the scene,
        # and the bitmap carries it in its own file, so the digest names
        # the scene of the draw.
        key = scene
        if key:
            member_palettes.setdefault(member, set()).add(key)
            frame_palettes.setdefault((member, frame), set()).add(key)
            if key not in palettes and key not in scene_members:
                unknown_palettes[key] = unknown_palettes.get(key, 0) + 1
        draws_per_member[member] = draws_per_member.get(member, 0) + 1

    # the frames of every member of the pack (the reference)
    from shp_renderer import strip_cps_container, parse_shp
    from wsa_all_frames_extract import extract_all_frames

    member_frames = {}
    own_palettes = {}
    for pak, info in index["pak_files"].items():
        for entry in info["entries"]:
            name = entry["name"].upper()
            if not (name.endswith(".SHP") or name.endswith(".WSA")):
                continue
            path = os.path.join(args.pak_dir, pak)
            with open(path, "rb") as handle:
                handle.seek(entry["offset"])
                raw = handle.read(entry["size"])
            count = 0
            if name.endswith(".WSA"):
                result = extract_all_frames(raw)
                if result is not None:
                    count = len(result[1])
                own = member_own_palette(raw)
                if own is not None:
                    own_palettes[name] = own
            else:
                container, _is_cps = strip_cps_container(raw)
                frames = parse_shp(container)
                if frames is not None:
                    count = len([f for f in frames if f is not None])
            member_frames[name] = count

    for (member, frame) in frame_palettes:
        if frame >= member_frames.get(member, 0):
            unknown_frames[(member, frame)] = member_frames.get(member, 0)

    drawn_members = sorted(member_palettes.keys())
    one = [m for m in drawn_members if len(member_palettes[m]) == 1]
    more = [m for m in drawn_members if len(member_palettes[m]) > 1]
    never = sorted(m for m in pack if m not in member_palettes)

    # the members that the census cannot see: they were put into a page and
    # the copy of the page into the screen is not traced, so the pixels of
    # the member reach the screen without a DRAW: line
    uncovered = sorted(m for m in members_on_a_page if m in pack and m not in member_palettes)

    frames_total = sum(member_frames.values())
    frames_drawn = len(frame_palettes)
    frames_never = frames_total - frames_drawn

    os.makedirs(args.out, exist_ok=True)

    # the palettes of the keys that are not the dump of a publication: the
    # palette of a member that carries one, and the palette of the title
    # screen (the fallback of the members that were never drawn)
    pal_dir = os.path.join(args.out, "palettes")
    os.makedirs(pal_dir, exist_ok=True)
    for member, data in own_palettes.items():
        with open(os.path.join(pal_dir, "own.%s.pal" % member), "wb") as handle:
            handle.write(data)

    title = title_palette(args.pak_dir, index)
    fallback_key = None
    if title is not None:
        # The fallback of a member that was never drawn: the palette of the
        # title screen, named by its digest like every other palette.
        title_digest = "%08x" % fnv1a(title)
        if title_digest in palettes:
            fallback_key = title_digest
        else:
            with open(os.path.join(pal_dir, "title.pal"), "wb") as handle:
                handle.write(title)
            fallback_key = "title"

    # the palette key of every member of the pack
    #
    #   the keys under which the member was drawn (the measurement),
    #   "own" for a member that carries a palette of its own (the game loads
    #   it into the palette of the screen, so it is the palette in effect
    #   where the member is drawn),
    #   the palette of the title screen for a member that was never drawn.
    member_keys = {}
    for member in sorted(pack.keys()):
        keys = []
        if member in own_palettes:
            keys.append("own")
        keys += sorted(member_palettes.get(member, []))
        if not keys:
            keys = [fallback_key] if fallback_key else []
        member_keys[member] = keys

    # the census, one row per frame of the pack
    census_path = os.path.join(args.out, "census.tsv")
    with open(census_path, "w") as handle:
        handle.write("member\tkind\tframe\tpalettes\tdraws\tpalette_keys\n")
        for member in sorted(pack.keys()):
            keys = member_keys[member]
            for frame in range(member_frames.get(member, 0)):
                frame_keys = sorted(frame_palettes.get((member, frame), []))
                handle.write("%s\t%s\t%d\t%d\t%d\t%s\n" % (
                    member, pack[member]["kind"], frame, len(keys),
                    draws_per_member.get(member, 0) if frame_keys else 0,
                    ",".join(frame_keys)))

    # the members of the pack and the palette key of every one of them
    members_path = os.path.join(args.out, "members.tsv")
    with open(members_path, "w") as handle:
        handle.write("member\tkind\tframes\tkeys\tdraws\tstate\n")
        for member in sorted(pack.keys()):
            keys = member_keys[member]
            state = "drawn" if member in member_palettes else "never"
            handle.write("%s\t%s\t%d\t%s\t%d\t%s\n" % (
                member, pack[member]["kind"], member_frames.get(member, 0),
                ",".join(keys), draws_per_member.get(member, 0), state))

    summary = {
        "tool": TOOL_NAME,
        "log": os.path.abspath(args.log),
        "palette_dir": os.path.abspath(args.palette_dir),
        "draws": len(draws),
        "draws_of_the_pack": sum(draws_per_member.values()),
        "alignment": alignment,
        "the_pack": {
            "members": len(pack),
            "shp_members": sum(1 for m in pack.values() if m["kind"] == "SHP"),
            "wsa_members": sum(1 for m in pack.values() if m["kind"] == "WSA"),
            "frames": frames_total,
            "shp_frames": sum(c for m, c in member_frames.items() if m.endswith(".SHP")),
            "wsa_frames": sum(c for m, c in member_frames.items() if m.endswith(".WSA")),
        },
        "the_census": {
            "members_drawn": len(drawn_members),
            "members_one_palette": len(one),
            "members_more_palettes": len(more),
            "members_never_drawn": len(never),
            "frames_drawn": frames_drawn,
            "frames_never_drawn": frames_never,
            "the_members_with_more_palettes": {
                m: sorted(member_palettes[m]) for m in more
            },
            "the_members_that_were_never_drawn": never,
            "the_members_that_were_drawn": drawn_members,
        },
        "the_unknown": {
            "members_that_are_not_in_the_pack": unknown_members,
            "frames_that_are_out_of_the_member": {
                "%s frame %d" % k: v for k, v in unknown_frames.items()
            },
        },
        "the_pages": {
            "the_owner_of_every_page": page_owner,
            "the_members_that_were_put_into_a_page": sorted(members_on_a_page),
            "the_members_of_the_pack_that_were_put_into_a_page_and_were_never_drawn": sorted(
                m for m in members_on_a_page if m in pack and m not in member_palettes),
        },
        "the_palette_keys": {
            "the_fallback_of_the_members_that_were_never_drawn": fallback_key,
            "the_members_that_carry_a_palette_of_their_own": sorted(own_palettes.keys()),
            "the_keys_of_every_member": member_keys,
        },
        "the_playthrough": read_journal(args.journal),
    }
    summary_path = os.path.join(args.out, "summary.json")
    with open(summary_path, "w") as handle:
        json.dump(summary, handle, indent=1, sort_keys=True)

    # the report, the numbers only
    report_path = os.path.join(args.out, "report.txt")
    with open(report_path, "w") as handle:
        out = handle.write
        out("the census of the draws\n")
        out("the log: %s\n" % os.path.abspath(args.log))
        out("the draws in the log: %d\n" % len(draws))
        out("the draws of the members of the pack: %d\n" % summary["draws_of_the_pack"])
        out("\n")
        out("the check of the key of the palette\n")
        out("  the publications of the port: %d\n" % alignment["publications"])
        out("  the publications of the host: %d\n" % alignment["publications_of_the_host"])
        out("  the dumps of the host: %d\n" % alignment["dumps"])
        out("  the publications of the host that the port does not have: %d\n" %
            alignment["host_pal_mismatch"])
        out("  the dumps that are missing: %d\n" % len(alignment["missing_dumps"]))
        out("  the dumps whose hash is not the hash of the palette of the screen: %d\n" %
            alignment["hash_mismatch_count"])
        for item in alignment["hash_mismatch"]:
            out("    %s\n" % (item,))
        out("\n")
        out("the pack\n")
        out("  the members: %d (%d SHP, %d WSA)\n" % (
            summary["the_pack"]["members"], summary["the_pack"]["shp_members"],
            summary["the_pack"]["wsa_members"]))
        out("  the frames: %d (%d SHP, %d WSA)\n" % (
            summary["the_pack"]["frames"], summary["the_pack"]["shp_frames"],
            summary["the_pack"]["wsa_frames"]))
        out("\n")
        out("the census\n")
        out("  the members that were drawn at least once: %d of %d\n" % (
            len(drawn_members), len(pack)))
        out("  the members that were drawn under one palette: %d\n" % len(one))
        out("  the members that were drawn under more than one palette: %d\n" % len(more))
        out("  the members that were never drawn: %d\n" % len(never))
        out("  the frames that were drawn: %d of %d\n" % (frames_drawn, frames_total))
        out("  the frames that were never drawn: %d\n" % frames_never)
        out("\n")
        out("the members that were drawn under more than one palette\n")
        for member in more:
            out("  %-16s %s\n" % (member, ", ".join(sorted(member_palettes[member]))))
        out("\n")
        out("the palette keys of the pack\n")
        out("  the fallback of the members that were never drawn: %s\n" % fallback_key)
        out("  the members that carry a palette of their own: %d\n" % len(own_palettes))
        for member in sorted(own_palettes.keys()):
            out("    %-16s own%s\n" % (member, (
                ", " + ", ".join(sorted(member_palettes[member]))) if member in member_palettes else ""))
        out("\n")
        out("the members that were never drawn (%d)\n" % len(never))
        for member in never:
            out("  %-16s %d frames\n" % (member, member_frames.get(member, 0)))
        out("\n")
        out("the pages\n")
        out("  the pages that carried a member: %d\n" % len(page_owner))
        for page in sorted(page_owner):
            out("    page %-3d %s\n" % (page, page_owner[page]))
        out("  the members that were put into a page: %d\n" % len(members_on_a_page))
        only_page = sorted(m for m in members_on_a_page if m in pack and m not in member_palettes)
        out("  the members of the pack that reach the screen only through a page: %d\n" % len(only_page))
        for member in only_page:
            out("    %-16s %d frames\n" % (member, member_frames.get(member, 0)))
        out("\n")
        out("the members that are not in the pack of the corpus\n")
        for member, count in sorted(unknown_members.items()):
            out("  %-16s %d draws\n" % (member, count))
        out("\n")
        out("the frames that are out of their member\n")
        for name, count in sorted(summary["the_unknown"]["frames_that_are_out_of_the_member"].items()):
            out("  %-24s the member has %d frames\n" % (name, count))
        out("\n")
        play = summary["the_playthrough"]
        out("the playthrough\n")
        out("  the scenes drawn: %d\n" % play["scenes_drawn"])
        out("  the levels loaded: %d\n" % play["levels_loaded"])
        out("  the location: %s\n" % play["location"])
        out("  the room: %d\n" % play["room"])
        out("  the scenes of the journal: %s\n" % ", ".join(
            str(s[2]) for s in play["scene_list"]))
        out("  the levels of the journal: %s\n" % ", ".join(
            str(s[2]) for s in play["level_list"]))

    print("the census: %d members drawn (%d under one palette, %d under more), "
          "%d never drawn, %d of %d frames drawn" % (
              len(drawn_members), len(one), len(more), len(never),
              frames_drawn, frames_total))
    print("the report: %s" % report_path)
    print("the census: %s" % census_path)
    print("the summary: %s" % summary_path)
    return 0


if __name__ == "__main__":
    sys.exit(main())
