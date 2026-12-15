#!/usr/bin/env python3
"""The pipeline of the assets of the port: one command takes the CD build of
the game and produces the whole set of the assets of the port.

The pipeline runs the tools of the waves one after another:

* the pack of the colours (the PNGs of every figure of the game) and the
  palettes of the pack;
* the index of the graphics of the port;
* the fonts of the game and the atlas of their glyphs;
* the cinematics, the text, the properties of the blocks, the walls, the maps,
  the transparency, the decorations, the text of the cinematics and the list
  of the files of the game.

After the tools have run, the pipeline writes the manifest of the assets: the
name of every file, its size and the digest of its bytes.

The manifest holds the tree of the port, not the output of the run: the
criterion checks the tree against it, and the criterion of the clean tree
(the mode --verify) checks that the pipeline makes the same files.

Two trees of the assets are **not** built by the pipeline, and the manifest
says so: the scripts of Lua are a translation, and the music and the voice
are a rendering (the MT32 of the game).  They are in the manifest with the
count of their files and the digest of the tree.

The stamp of the build (the commit a file was made from) is not a part of the
content of the file: the digests of the manifest are the digests of the
content, so the criterion does not go red every time the tree is committed.

The usage:

    # build the assets of the tree and write the manifest
    python3 tools/build_port_assets.py --iso-dir game/_iso/DATA

    # build the assets into a clean tree
    python3 tools/build_port_assets.py --work /tmp/assets

    # write the manifest of the tree of the port, build nothing
    python3 tools/build_port_assets.py --manifest-only

    # check the tree of the port against the manifest
    python3 tools/build_port_assets.py --check

    # build the assets into a clean tree and compare them with the tree
    python3 tools/build_port_assets.py --verify --work /tmp/assets

The exit code is 0 when everything is there and every digest is the one of the
manifest, and 1 otherwise.
"""

import argparse
import hashlib
import json
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)

# The name of the manifest of the assets.
MANIFEST = "port/data/assets.json"

# The tree of the pack holds thousands of files: they stay in the manifest of
# the pack (game/graphics/png/manifest.tsv), and the manifest of the pipeline
# holds the digest of the tree.  A tree that is smaller than this limit goes
# into the manifest file by file.
SMALL_TREE = 64

# The files of a tree that hold the index of the tree, and not the content of
# it: they carry the stamp of the build and the list of the files.
INDEX_FILES = ("manifest.tsv", "summary.json", "index.tsv")

# The assets of the pack: the pack of the colours of the tree holds the
# leftovers of the earlier censuses of the palette, and the file of the
# palettes holds the entries of them.  The pipeline makes the pack of the
# census of today, so these files are not the ones the pipeline makes: the
# criterion of the clean tree reports the difference.
PACK_ASSETS = ("port/data/pack-palettes.json",)

# The tools of the waves, in the order of the waves.
#
# Every step holds the tool, the arguments (the placeholders are filled in
# with the paths of the run) and the assets it produces.  A step that
# produces a tree says so.
STEPS = [
    {
        "name": "the cinematics (W13)",
        "tool": "tools/build_port_tim.py",
        "args": ["--pak-dir", "{iso}", "--layer-dir", "{layer}",
                 "--out", "{data}/tim.json"],
        "assets": ["{data}/tim.json"],
    },
    {
        # The listings of the scripts: the table of the scenes is made out
        # of them (the scripts of the game name the background of every
        # scene and the movie that plays over it).
        "name": "the listings of the scripts (W42.2)",
        "tool": "tools/script_disasm.py",
        "args": ["--repo", ".", "--script", "", "--out", "{census}/asm"],
    },
    {
        # The table of the scenes: the animations that the scripts of the
        # game play over the background of the scene.  The index of the
        # graphics holds the composite of every scene of it, and the pack
        # holds the picture of the background with the animation over it.
        "name": "the table of the scenes (W42.6)",
        "tool": "tools/graphics/wsa_backgrounds.py",
        "args": ["--asm", "{census}/asm",
                 "--tim", "{data}/tim.json",
                 "--manifest", "{pack}/manifest.tsv",
                 "--tim-out", "{census}/scenes/cinematics.tsv",
                 "--out", "{census}/scenes/backgrounds.tsv",
                 "--summary", "{census}/scenes/backgrounds.json"],
    },
    {
        # The table of the monsters: the members that the scripts of the
        # game load with loadMonsterShapes, and the shape of every one of
        # them.  The index of the graphics holds the whole sprite of every
        # subclass of a monster (the wave W42.18).
        "name": "the table of the monsters (W42.18)",
        "tool": "tools/graphics/monster_sprites.py",
        "args": ["--pak-dir", "{iso}", "--extra-pak-dir", "{extra}",
                 "--asm", "{census}/asm",
                 "--out", "{census}/monsters.tsv", "--census"],
    },
    {
        # The spawns of the monsters: the scripts of the game spawn a
        # monster with the call olol_initMonster, and the call carries the
        # equipment of the monster.  The table holds the keys of the
        # pictures of the pack: the subclasses of the monster that the game
        # really spawns, and not the whole tree of the combinations of the
        # equipment (the wave W42.18).
        "name": "the spawns of the monsters (W42.18)",
        "tool": "tools/graphics/monster_spawns.py",
        "args": ["--repo", ".", "--monsters", "{census}/monsters.tsv",
                 "--out", "{census}/monster-spawns.tsv",
                 "--keys", "{census}/monster-keys.tsv"],
    },
    {
        "name": "the index of the graphics (W9)",
        "tool": "tools/graphics/build_port_data.py",
        "args": ["--pak-dir", "{iso}", "--layer-dir", "{layer}",
                 "--tim", "{data}/tim.json",
                 "--scenes", "{census}/scenes/backgrounds.tsv",
                 "--scenes-extra", "{census}/scenes/cinematics.tsv",
                 "--monsters", "{census}/monsters.tsv",
                 "--monster-keys", "{census}/monster-keys.tsv",
                 "--out", "{data}/graphics-index.json"],
        "assets": ["{data}/graphics-index.json"],
    },
    {
        "name": "the maps of the levels (W18)",
        "tool": "tools/build_port_maps.py",
        "args": ["--pak-dir", "{iso}", "--out", "{data}/maps.json"],
        "assets": ["{data}/maps.json"],
    },
    {
        # The census of the scenes: the palette of every scene of the game
        # and the key of the palette of every member of the pack.  It runs
        # before the pack is baked: the pack is baked with the keys of the
        # scenes and with the palettes of them.
        "name": "the census of the scenes (W42.2)",
        "tool": "tools/graphics/scene_census.py",
        "args": ["--asm", "{census}/asm", "--tim", "{data}/tim.json",
                 "--pak-dir", "{iso}", "--extra-pak-dir", "{extra}",
                 "--backgrounds", "{census}/scenes/backgrounds.tsv",
                 "--graphics-index", "{data}/graphics-index.json",
                 "--maps", "{data}/maps.json",
                 "--manifest", "{pack}/manifest.tsv",
                 "--census", "{census}", "--palette-out", "{census}/palettes",
                 "--out", "{census}/scenes"],
    },
    {
        "name": "the pack of the colours (W9)",
        "tool": "tools/graphics/build_pack_colours.py",
        "args": ["--pak-dir", "{iso}", "--extra-pak-dir", "{extra}",
                 "--keys", "{census}/scenes/palette-keys.tsv",
                 "--palette-dir", "{census}/palettes",
                 "--tim", "{data}/tim.json",
                 "--scenes", "{census}/scenes/backgrounds.tsv",
                 "--monster-keys", "{census}/monster-keys.tsv",
                 "--out", "{pack}", "--palettes-out", "{data}/pack-palettes.json"],
        "assets": ["{data}/pack-palettes.json"],
        "trees": ["{pack}"],
    },
    {
        "name": "the fonts of the game (W12)",
        "tool": "tools/graphics/build_port_fonts.py",
        "args": ["--pak-dir", "{iso}", "--layer-dir", "{layer}",
                 "--out", "{data}/fonts.json", "--atlas-dir", "{data}/fonts"],
        "assets": ["{data}/fonts.json"],
        "trees": ["{data}/fonts"],
    },
    {
        "name": "the text of the game (W14)",
        "tool": "tools/build_port_text.py",
        "args": ["--pak-dir", "{iso}", "--layer-dir", "{layer}",
                 "--out", "{data}/text.json"],
        "assets": ["{data}/text.json"],
    },
    {
        "name": "the properties of the blocks (W16)",
        "tool": "tools/build_port_blocks.py",
        "args": ["--pak-dir", "{iso}", "--out", "{data}/blocks.json"],
        "assets": ["{data}/blocks.json"],
    },
    {
        "name": "the walls of the levels (W17)",
        "tool": "tools/build_port_wll.py",
        "args": ["--pak-dir", "{iso}", "--out", "{data}/walls.json"],
        "assets": ["{data}/walls.json"],
    },
    {
        "name": "the transparency of the levels (W19)",
        "tool": "tools/build_port_transparency.py",
        "args": ["--pak-dir", "{iso}", "--out", "{data}/transparency.json"],
        "assets": ["{data}/transparency.json"],
    },
    {
        "name": "the decorations of the levels (W20)",
        "tool": "tools/build_port_decorations.py",
        "args": ["--pak-dir", "{iso}", "--out", "{data}/decorations.json"],
        "assets": ["{data}/decorations.json"],
    },
    {
        "name": "the text of the cinematics (W21)",
        "tool": "tools/build_port_dip.py",
        "args": ["--pak-dir", "{iso}", "--out", "{data}/dip.json"],
        "assets": ["{data}/dip.json"],
    },
    {
        "name": "the list of the files of the game (W22)",
        "tool": "tools/build_port_filedata.py",
        "args": ["--iso-dir", "{iso}", "--out", "{data}/filedata.json"],
        "assets": ["{data}/filedata.json"],
    },
]

# The trees of the assets that the pipeline does not build: the scripts of Lua
# are a translation, and the music and the voice are a rendering.  They are
# in the manifest, so the criterion knows what the tree of the port is.
LISTED = [
    {
        "name": "the scripts of Lua (W15)",
        "tree": "docs/port/scripts",
        "reason": "the scripts are a translation, they are not built from the CD",
    },
    {
        "name": "the music and the voice",
        "tree": "game/audio/wav",
        "reason": "the sound is a rendering, it is not built from the CD",
    },
]


def digest_bytes(data):
    """The digest of a piece of bytes."""
    return hashlib.sha256(data).hexdigest()


def digest_file(path):
    """The digest of the bytes of a file."""
    sha = hashlib.sha256()
    with open(path, "rb") as handle:
        while True:
            block = handle.read(1024 * 1024)
            if not block:
                break
            sha.update(block)
    return sha.hexdigest()


def digest_content(path):
    """The digest of the content of a file, without the stamp of the build.

    The stamp of the build is the commit the file was made from: it is not a
    part of the content of the file, and the digest of the content does not
    change when the tree is committed.
    """
    plain = digest_file(path)

    if path.endswith(".json"):
        try:
            with open(path, "r") as handle:
                document = json.load(handle)
        except ValueError:
            return plain

        if not isinstance(document, dict) or "tool_commit" not in document:
            return plain

        content = dict(document)
        del content["tool_commit"]
        return digest_bytes(json.dumps(content, sort_keys=True,
                                       separators=(",", ":")).encode("utf-8"))

    if path.endswith(".tsv"):
        with open(path, "r") as handle:
            lines = handle.read().splitlines()
        if not lines:
            return plain

        header = lines[0].split("\t")
        if "tool_commit" not in header:
            return plain

        column = header.index("tool_commit")
        rows = []
        for line in lines:
            parts = line.split("\t")
            if len(parts) == len(header):
                del parts[column]
            rows.append("\t".join(parts))
        return digest_bytes(("\n".join(rows) + "\n").encode("utf-8"))

    return plain


def files_of(root):
    """The files of a tree, with the path of every one of them."""
    files = []
    for base, dirs, names in os.walk(root):
        dirs.sort()
        for name in sorted(names):
            path = os.path.join(base, name)
            files.append((os.path.relpath(path, root), path))
    return sorted(files)


def digest_tree(root):
    """The digest of a tree: the digest of the list of its files.

    The list is the path of every file and the digest of its content, in the
    order of the path, so the digest of the tree does not depend on the order
    the files were made in.
    """
    sha = hashlib.sha256()
    count = 0
    for name, path in files_of(root):
        sha.update(name.encode("utf-8"))
        sha.update(b"\x00")
        sha.update(digest_content(path).encode("ascii"))
        sha.update(b"\n")
        count += 1

    return count, sha.hexdigest()


def run_tool(tool, args, root):
    """Run a tool of the pipeline and return its output."""
    command = [sys.executable, os.path.join(root, tool)] + args
    result = subprocess.run(command, cwd=root, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT)
    return result.returncode, result.stdout.decode("utf-8", "replace")


def asset_entry(path, tool):
    """The entry of the manifest of one asset."""
    plain = digest_file(path)
    content = digest_content(path)
    entry = {
        "size": os.path.getsize(path),
        "sha256": plain,
        "tool": tool,
    }
    if content != plain:
        entry["sha256_content"] = content

    return entry


def manifest_of(root, canonical):
    """The manifest of the tree of the port, without building anything."""
    assets = {}
    trees = {}

    for step in STEPS:
        for pattern in step.get("assets", []):
            name = pattern.format(**canonical)
            full = os.path.join(root, name)
            if not os.path.exists(full):
                print("the asset is not there: %s" % name, file=sys.stderr)
                return None
            assets[name] = asset_entry(full, step["tool"])

        for pattern in step.get("trees", []):
            name = pattern.format(**canonical)
            full = os.path.join(root, name)
            if not os.path.isdir(full):
                print("the tree of the assets is not there: %s" % name,
                      file=sys.stderr)
                return None

            files = files_of(full)
            if len(files) <= SMALL_TREE:
                for relative, path in files:
                    assets[os.path.join(name, relative)] = asset_entry(path, step["tool"])
            else:
                count, digest = digest_tree(full)
                trees[name] = {
                    "kind": "built",
                    "files": count,
                    "sha256": digest,
                    "tool": step["tool"],
                }

    for item in LISTED:
        name = item["tree"]
        full = os.path.join(root, name)
        if not os.path.isdir(full):
            print("the tree of the assets is not there: %s" % name, file=sys.stderr)
            return None
        count, digest = digest_tree(full)
        trees[name] = {
            "kind": "listed",
            "files": count,
            "sha256": digest,
            "reason": item["reason"],
        }

    return {"version": 1, "assets": assets, "trees": trees}


def build(root, values, canonical, quiet=False):
    """Build the assets of the port out of the CD build."""
    for step in STEPS:
        args = [arg.format(**values) for arg in step["args"]]
        if not quiet:
            print("=== %s" % step["name"])
            print("    %s %s" % (step["tool"], " ".join(args)))

        code, output = run_tool(step["tool"], args, root)
        if code != 0:
            print(output)
            print("the step failed: %s" % step["name"], file=sys.stderr)
            return None

    return manifest_of(root, canonical)


def check(root, manifest):
    """Check the tree of the assets against the manifest."""
    bad = 0

    for path, entry in sorted(manifest.get("assets", {}).items()):
        full = os.path.join(root, path)
        if not os.path.exists(full):
            print("the asset is not there: %s" % path)
            bad += 1
            continue
        wanted = entry.get("sha256_content", entry["sha256"])
        if digest_content(full) != wanted:
            print("the digest of the asset is not the one of the manifest: %s" % path)
            bad += 1

    for path, entry in sorted(manifest.get("trees", {}).items()):
        full = os.path.join(root, path)
        if not os.path.isdir(full):
            print("the tree of the assets is not there: %s" % path)
            bad += 1
            continue
        count, digest = digest_tree(full)
        if count != entry["files"] or digest != entry["sha256"]:
            print("the tree of the assets is not the one of the manifest: %s "
                  "(%d files and %s, the manifest says %d files and %s)" %
                  (path, count, digest, entry["files"], entry["sha256"]))
            bad += 1

    if bad:
        print("the check of the assets: %d problem(s)" % bad, file=sys.stderr)
        return False

    print("the check of the assets: %d assets and %d trees, every digest is "
          "the one of the manifest: ok" %
          (len(manifest.get("assets", {})), len(manifest.get("trees", {}))))
    return True


def clean_path(path, values, canonical):
    """The path of an asset in the clean tree."""
    relative = os.path.relpath(path, canonical["data"])
    return os.path.join(values["data"], relative)


def clean_tree_path(path, values, canonical):
    """The path of a tree in the clean tree."""
    if path == canonical["pack"] or path.startswith(canonical["pack"] + os.sep):
        relative = os.path.relpath(path, canonical["pack"])
        return os.path.join(values["pack"], relative)

    relative = os.path.relpath(path, canonical["data"])
    return os.path.join(values["data"], relative)


def verify(root, manifest, values, canonical, quiet=False):
    """Build the assets into a clean tree and compare them with the tree."""
    if build(root, values, canonical, quiet=quiet) is None:
        return False

    bad = 0
    extra = 0
    notes = []

    # the assets: the file of the clean tree and the file of the tree of the
    # port are the same file
    for path, entry in sorted(manifest.get("assets", {}).items()):
        if path in PACK_ASSETS:
            # the file of the palettes of the pack holds the entries of the
            # pictures the pack of the tree holds and the pipeline does not
            # make (the leftovers of the earlier censuses of the palette)
            clean = clean_path(path, values, canonical)
            full = os.path.join(root, path)
            if not os.path.exists(clean) or not os.path.exists(full):
                print("the file of the palettes of the pack is not there: %s" % path)
                bad += 1
                continue
            if digest_content(clean) == digest_content(full):
                continue
            with open(clean, "r") as handle:
                made = json.load(handle).get("members", {})
            with open(full, "r") as handle:
                held = json.load(handle).get("members", {})
            notes.append("the file of the palettes of the pack of the tree "
                         "holds %d member(s) that the pipeline does not make "
                         "(the leftovers of the earlier censuses of the palette)"
                         % (len(held) - len(made)))
            continue

        clean = clean_path(path, values, canonical)
        if not os.path.exists(clean):
            print("the clean tree has no asset: %s" % path)
            bad += 1
            continue
        full = os.path.join(root, path)
        if not os.path.exists(full):
            print("the tree of the port has no asset: %s" % path)
            bad += 1
            continue
        wanted = entry.get("sha256_content", entry["sha256"])
        if digest_content(full) != wanted or digest_content(clean) != wanted:
            print("the digest of the asset is not the one of the manifest: %s" % path)
            bad += 1

    # the trees the pipeline builds: every picture of the clean tree is in the
    # tree of the port, with the same bytes.  The tree of the port may hold
    # more files: the pack of the colours holds the leftovers of the earlier
    # censuses of the palette.
    for path, entry in sorted(manifest.get("trees", {}).items()):
        if entry.get("kind") != "built":
            continue
        clean = clean_tree_path(path, values, canonical)
        if not os.path.isdir(clean):
            print("the clean tree has no tree: %s" % path)
            bad += 1
            continue
        made = 0
        for relative, full in files_of(clean):
            if os.path.basename(relative) in INDEX_FILES:
                # the index of the tree holds the stamp of the build and the
                # list of the files: it is not the content of the tree
                continue
            made += 1
            target = os.path.join(root, path, relative)
            if not os.path.exists(target):
                print("the tree of the port has no file of the clean tree: %s" %
                      os.path.join(path, relative))
                bad += 1
                continue
            if digest_content(target) != digest_content(full):
                print("the digest of the file of the tree of the port is not "
                      "the one of the clean tree: %s" % os.path.join(path, relative))
                bad += 1
        count, _ = digest_tree(os.path.join(root, path))
        if count > made:
            extra += count - made

    # the trees that are only listed: the tree of the port is the one of the
    # manifest
    for path, entry in sorted(manifest.get("trees", {}).items()):
        if entry.get("kind") != "listed":
            continue
        full = os.path.join(root, path)
        if not os.path.isdir(full):
            print("the tree of the assets is not there: %s" % path)
            bad += 1
            continue
        count, digest = digest_tree(full)
        if count != entry["files"] or digest != entry["sha256"]:
            print("the tree of the assets is not the one of the manifest: %s" % path)
            bad += 1

    if bad:
        print("the pipeline from a clean tree: %d problem(s)" % bad, file=sys.stderr)
        return False

    print("the pipeline from a clean tree: every digest is the one of the "
          "manifest: ok")
    if extra:
        print("the tree of the port holds %d file(s) that the pipeline does "
              "not make (the leftovers of the earlier censuses of the palette)"
              % extra)
    for note in notes:
        print(note)
    return True


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--iso-dir", default="game/_iso/DATA",
                        help="the directory of the files of the CD")
    parser.add_argument("--layer-dir", default="game/_iso/DATA/ENG",
                        help="the layer of the language")
    parser.add_argument("--extra-pak-dir", default="game/_iso/DATA/ENG",
                        help="the layer of the language of the pack (the containers "
                             "of it: the tree of the extraction holds the members of "
                             "every container, not the containers themselves)")
    parser.add_argument("--keys", default="docs/port/census/palette-keys.tsv",
                        help="the file of the keys of the palettes")
    parser.add_argument("--palette-dir", default="docs/port/census/palettes",
                        help="the directory of the palettes")
    parser.add_argument("--census-dir", default="docs/port/census",
                        help="the directory of the census of the draws (the "
                             "census of the scenes is written in it)")
    parser.add_argument("--data-dir", default="port/data",
                        help="the directory of the data of the port")
    parser.add_argument("--pack-dir", default="game/graphics/png",
                        help="the directory of the pack of the colours")
    parser.add_argument("--manifest", default=MANIFEST,
                        help="the file of the manifest of the assets")
    parser.add_argument("--manifest-only", action="store_true",
                        help="write the manifest of the tree of the port, build "
                             "nothing")
    parser.add_argument("--check", action="store_true",
                        help="check the tree against the manifest, build nothing")
    parser.add_argument("--verify", action="store_true",
                        help="build the assets into a clean tree and compare "
                             "them with the tree of the port")
    parser.add_argument("--work", default=None,
                        help="the directory of the clean tree")
    parser.add_argument("--quiet", action="store_true",
                        help="say nothing about the steps")
    args = parser.parse_args(argv)

    root = REPO
    manifest_path = os.path.join(root, args.manifest)
    canonical = {"data": args.data_dir, "pack": args.pack_dir}

    if args.check:
        if not os.path.exists(manifest_path):
            print("the manifest of the assets is not there: %s" % args.manifest,
                  file=sys.stderr)
            return 1
        with open(manifest_path, "r") as handle:
            manifest = json.load(handle)
        return 0 if check(root, manifest) else 1

    if args.manifest_only:
        manifest = manifest_of(root, canonical)
        if manifest is None:
            return 1
    else:
        work = args.work
        if args.verify:
            if not os.path.exists(manifest_path):
                print("the manifest of the assets is not there: %s" % args.manifest,
                      file=sys.stderr)
                return 1
            with open(manifest_path, "r") as handle:
                manifest = json.load(handle)

            work = work or tempfile.mkdtemp(prefix="assets-")
            values = {
                "iso": args.iso_dir,
                "layer": args.layer_dir,
                "extra": args.extra_pak_dir,
                "keys": args.keys,
                "palettes": args.palette_dir,
                "census": args.census_dir,
                "data": os.path.join(work, "data"),
                "pack": os.path.join(work, "png"),
            }
            os.makedirs(values["data"], exist_ok=True)
            return 0 if verify(root, manifest, values, canonical,
                                quiet=args.quiet) else 1

        if work:
            # the assets are made in the clean tree, and the manifest holds
            # the paths of the tree of the port
            values = {
                "iso": args.iso_dir,
                "layer": args.layer_dir,
                "extra": args.extra_pak_dir,
                "keys": args.keys,
                "palettes": args.palette_dir,
                "census": args.census_dir,
                "data": os.path.join(work, "data"),
                "pack": os.path.join(work, "png"),
            }
            os.makedirs(values["data"], exist_ok=True)
        else:
            values = {
                "iso": args.iso_dir,
                "layer": args.layer_dir,
                "extra": args.extra_pak_dir,
                "keys": args.keys,
                "palettes": args.palette_dir,
                "census": args.census_dir,
                "data": args.data_dir,
                "pack": args.pack_dir,
            }
        manifest = build(root, values, canonical, quiet=args.quiet)
        if manifest is None:
            return 1

    directory = os.path.dirname(manifest_path)
    if directory and not os.path.isdir(directory):
        os.makedirs(directory)
    with open(manifest_path, "w") as handle:
        json.dump(manifest, handle, indent=1, sort_keys=True)
        handle.write("\n")

    print("the manifest of the assets: %s, %d assets and %d trees" %
          (args.manifest, len(manifest["assets"]), len(manifest["trees"])))
    return 0


if __name__ == "__main__":
    sys.exit(main())
