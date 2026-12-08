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

# The assets of the pack: the wave W34 makes the pack of the census of
# today, and the table of the colours of the primitives is one of the
# assets the pipeline makes.  There is no asset of the pack that the
# pipeline does not make.
PACK_ASSETS = ()

# The tools of the waves, in the order of the waves.
#
# Every step holds the tool, the arguments (the placeholders are filled in
# with the paths of the run) and the assets it produces.  A step that
# produces a tree says so.
# The map of the levels (W18) is built before the pack of the colours
# (W34): the pack of the colours holds the picture of a member under the
# palette of the scene the member belongs to, and the map of the levels is
# where the palette of the scene is.  The pack needs the map, the map does
# not need the pack.
STEPS = [
    {
        "name": "the maps of the levels (W18)",
        "tool": "tools/build_port_maps.py",
        "args": ["--pak-dir", "{iso}", "--out", "{data}/maps.json"],
        "assets": ["{data}/maps.json"],
    },
    {
        "name": "the pack of the colours (W34)",
        "tool": "tools/graphics/build_pack_keys.py",
        "args": ["--pak-dir", "{iso}", "--extra-pak-dir", "{extra}",
                 "--out", "{pack}", "--primitives-out", "{data}/primitives.json",
                 "--scene-map", "tools/graphics/scene_map.tsv",
                 "--keys-from", "{keys}",
                 "--scene-keys-from", "{scene_keys}",
                 "--primitives-key", "{primitives_key}",
                 "--census-log", "{census_log}"],
        "assets": ["{data}/primitives.json"],
        "trees": ["{pack}"],
    },
    {
        "name": "the index of the graphics (W9)",
        "tool": "tools/graphics/build_port_data.py",
        "args": ["--pak-dir", "{iso}", "--layer-dir", "{layer}",
                 "--out", "{data}/graphics-index.json"],
        "assets": ["{data}/graphics-index.json"],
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
        "name": "the cinematics (W13)",
        "tool": "tools/build_port_tim.py",
        "args": ["--pak-dir", "{iso}", "--layer-dir", "{layer}",
                 "--out", "{data}/tim.json"],
        "assets": ["{data}/tim.json"],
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
            # The tree is not built by the pipeline: it is a translation or
            # a rendering, and the recipe of it is in the README of the kit.
            print("the tree of the assets is not there: %s (%s)" %
                  (name, item["reason"]), file=sys.stderr)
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
    parser.add_argument("--layer-dir", default=None,
                        help="the layer of the language (the ENG layer of the "
                             "tree of the files of the CD by default)")
    parser.add_argument("--extra-pak-dir", default=None,
                        help="the directory of the layer of the language of "
                             "the pack (the ENG layer of the tree of the "
                             "files of the CD by default)")
    parser.add_argument("--keys", default="docs/port/census/2026-12-07/palette-keys.tsv",
                        help="the file of the keys of the palettes that the census of the draws has seen")
    parser.add_argument("--scene-keys", default="docs/port/census/2026-12-07/scene-keys.tsv",
                        help="the file of the keys of the palettes that the game publishes while a scene is on the screen")
    parser.add_argument("--primitives-key", default=None,
                        help="the key of the palette of the screen at the end of the run: the table of the colours of the primitives is baked from it")
    parser.add_argument("--primitives-key-file",
                        default="docs/port/census/2026-12-07/primitives-key.txt",
                        help="the file of that key (the first line of it)")
    parser.add_argument("--census-log", default=None,
                        help="the log of the run of the census: the last fade of it names the key of the palette of the screen")
    parser.add_argument("--palette-dir", default="docs/port/census/palettes",
                        help="the directory of the palettes")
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

    # The layer of the language of the game lives inside the tree of the
    # files of the CD: the tree that is given by --iso-dir carries it, and
    # the tools of the pipeline are told where the CD is.  A layer that is
    # named by hand wins over the one of the tree.
    layer_dir = args.layer_dir or os.path.join(args.iso_dir, "ENG")
    extra_dir = args.extra_pak_dir or os.path.join(args.iso_dir, "ENG")

    # The key of the palette of the screen at the end of the run: the table
    # of the colours of the primitives is baked from it.  The file of the
    # wave holds it, and the log of a run of the census names it too (the
    # last fade of the run names the key the screen goes to).
    primitives_key = args.primitives_key or ""
    if not primitives_key and args.primitives_key_file and os.path.exists(args.primitives_key_file):
        with open(args.primitives_key_file, "r") as handle:
            for line in handle:
                line = line.strip()
                if line:
                    primitives_key = line
                    break
    census_log = args.census_log or ""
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
                "layer": layer_dir,
                "extra": extra_dir,
                "keys": args.keys,
                "scene_keys": args.scene_keys,
                "primitives_key": primitives_key,
                "census_log": census_log,
                "palettes": args.palette_dir,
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
                "layer": layer_dir,
                "extra": extra_dir,
                "keys": args.keys,
                "scene_keys": args.scene_keys,
                "primitives_key": primitives_key,
                "census_log": census_log,
                "palettes": args.palette_dir,
                "data": os.path.join(work, "data"),
                "pack": os.path.join(work, "png"),
            }
            os.makedirs(values["data"], exist_ok=True)
        else:
            values = {
                "iso": args.iso_dir,
                "layer": layer_dir,
                "extra": extra_dir,
                "keys": args.keys,
                "scene_keys": args.scene_keys,
                "primitives_key": primitives_key,
                "census_log": census_log,
                "palettes": args.palette_dir,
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
