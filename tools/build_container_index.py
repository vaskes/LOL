#!/usr/bin/env python3
"""Build the container index of the decomposed tree.

The engine of Lands of Lore asks for game files by container: it loads
"GENERAL.PAK", "ENG/INTRO1.PAK", "STARTUP.PAK" and so on, and then reads
individual members out of them. Upstream those containers are PAK archives on
the disc; in the decomposed tree every member already sits on disk as its own
file, so the port needs a table that says

    (layer, container, member) -> file on disk

The layer is the language directory of the container in the game tree:
"source/data/eng/general.pak" is layer "eng", "source/data/general.pak" is
layer "common". The engine prefixes the container name with the language
directory for the CD ("isTalkie") release, which is exactly this layer.

Two subtleties the plain path split does not cover:

  * The installer's hard drive (source/data/hardrive/) keeps the language in
    the file name instead of the directory ("eng.lm", "setupeng.dip"). The
    manifest already records the layer for those records, so the layer comes
    from the manifest.

  * A container may hold the same member name twice: "GONG.VOC" occurs at two
    offsets in every introvoc.pak. The index keeps both records - one entry
    per manifest record, so that the member count stays the number of files in
    the tree - and a lookup by name finds the first one. The two copies are
    byte-identical, and upstream's PAK reader resolves the name to the first
    entry as well.

  * Records that are not containers at all (the 30 talkie archives, the
    installer's files, the disc image) are containers of one member each.
    They are indexed the same way, so that no file of the tree is lost.

Output: port/src/backend/container_index.h - a compile-time table the port
reads directly, plus a JSON copy for inspection.

Usage:
    tools/build_container_index.py [--check]

    --check  verify the index against the tree without writing anything:
             every member must exist and its sha256 must match the manifest.
"""
import argparse
import hashlib
import json
import os
import sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = os.path.join(REPO, "extracted", "manifest.json")
OUT_HEADER = os.path.join(REPO, "port", "src", "backend", "container_index.h")
OUT_JSON = os.path.join(REPO, "port", "src", "backend", "container_index.json")

# The language directories of the game tree, and the layer of everything else.
LANG_DIRS = ("eng", "fre", "ger")
LAYERS = ("common", "eng", "fre", "ger")


def layer_from_path(source_path):
    """The language directory of a container, or "common" when there is none."""
    parts = source_path.split("/")
    if len(parts) >= 2 and parts[-2] in LANG_DIRS:
        return parts[-2]
    return "common"


def container_name(source_path):
    """The container's file name, e.g. "general.pak"."""
    return source_path.split("/")[-1]


def build_index(records):
    """Group the manifest records into (layer, container) -> members.

    Every manifest record becomes exactly one member, so the member count is
    the number of files in the tree.
    """
    containers = {}

    for rec in records:
        source_path = rec["source_path"]
        member_name = rec["member_name"]
        output_path = rec["output_path"]

        # The manifest knows the layer of every record, including the ones
        # whose language lives in the file name rather than the directory.
        layer = rec.get("layer")
        if layer not in LAYERS:
            layer = layer_from_path(source_path)

        name = container_name(source_path)
        key = (layer, name.upper())

        entry = containers.setdefault(key, {
            "layer": layer,
            "container": name,
            "source_path": source_path,
            "members": [],
            "names": {},
        })

        member = {
            "name": member_name,
            "path": output_path,
            "size": rec.get("size", 0),
            "sha256": rec.get("sha256", ""),
            "class": rec.get("class", ""),
        }
        entry["members"].append(member)

        # A name that occurs twice in the same container: the second copy is
        # kept in the table but a lookup resolves to the first.
        count = entry["names"].get(member_name.upper(), 0)
        entry["names"][member_name.upper()] = count + 1

    return containers


def verify(containers):
    """Check every indexed member against the tree: exists and matches sha256."""
    total = 0
    missing = []
    mismatched = []
    checked = 0

    for key in sorted(containers):
        entry = containers[key]
        for member in entry["members"]:
            total += 1
            path = os.path.join(REPO, member["path"])
            if not os.path.isfile(path):
                missing.append((key, member["name"], member["path"]))
                continue
            digest = hashlib.sha256()
            with open(path, "rb") as handle:
                for chunk in iter(lambda: handle.read(1 << 20), b""):
                    digest.update(chunk)
            checked += 1
            if member["sha256"] and digest.hexdigest() != member["sha256"]:
                mismatched.append((key, member["name"], member["path"]))

    return {
        "members": total,
        "verified": checked,
        "missing": missing,
        "mismatched": mismatched,
    }


def write_header(containers, stats):
    lines = []
    index = 0
    for key in sorted(containers):
        entry = containers[key]
        lines.append('  {"%s", "%s", %d, %d}, // %s' % (
            entry["layer"], entry["container"], index, len(entry["members"]),
            entry["source_path"]))
        index += len(entry["members"])

    members = []
    for key in sorted(containers):
        for member in containers[key]["members"]:
            members.append('  {"%s", "%s", %d, "%s"}, // %s' % (
                member["name"], member["path"], member["size"],
                member["sha256"], member["class"]))

    header = """// GENERATED by tools/build_container_index.py - do not edit.
//
// Index of the decomposed game tree: which member of which container in
// which language layer lives in which file.
//
// The engine asks for a container by name ("GENERAL.PAK", or
// "ENG/GENERAL.PAK" for the language specific copy) and then for a member
// inside it. ContainerRec maps a (layer, container) pair to a range in
// ContainerMemberRec.
//
// One entry per manifest record: a container that holds the same member
// name twice (GONG.VOC in the introvoc.pak files) has two entries, and a
// lookup by name finds the first one.
#ifndef PORT_BACKEND_CONTAINER_INDEX_H
#define PORT_BACKEND_CONTAINER_INDEX_H

struct ContainerRec {
  const char *layer;      // "common", "eng", "fre" or "ger"
  const char *container;  // "general.pak", "introvoc.pak", ...
  unsigned member_first;  // first member in ContainerMemberRec[]
  unsigned member_count;
};

struct ContainerMemberRec {
  const char *name;       // member name inside the container
  const char *path;       // path of the extracted file, relative to the repo root
  unsigned size;
  const char *sha256;
};

static const ContainerRec PORT_CONTAINERS[] = {
%s
};

static const ContainerMemberRec PORT_CONTAINER_MEMBERS[] = {
%s
};

static const unsigned PORT_CONTAINER_N = %d;
static const unsigned PORT_CONTAINER_MEMBER_N = %d;

#endif
""" % ("\n".join(lines), "\n".join(members), len(containers), len(members))

    os.makedirs(os.path.dirname(OUT_HEADER), exist_ok=True)
    with open(OUT_HEADER, "w") as handle:
        handle.write(header)

    payload = {
        "containers": [
            {
                "layer": containers[key]["layer"],
                "container": containers[key]["container"],
                "source_path": containers[key]["source_path"],
                "members": containers[key]["members"],
            }
            for key in sorted(containers)
        ],
        "stats": {
            "containers": len(containers),
            "members": stats["members"],
            "verified": stats["verified"],
            "missing": len(stats["missing"]),
            "mismatched": len(stats["mismatched"]),
        },
    }
    with open(OUT_JSON, "w") as handle:
        json.dump(payload, handle, indent=1, sort_keys=True)

    return len(containers), len(members)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true",
                        help="verify the index against the tree, write nothing")
    args = parser.parse_args()

    if not os.path.isfile(MANIFEST):
        print("manifest not found: %s" % MANIFEST)
        return 1

    with open(MANIFEST) as handle:
        records = json.load(handle)

    containers = build_index(records)
    stats = verify(containers)

    by_layer = {}
    for key in containers:
        by_layer[key[0]] = by_layer.get(key[0], 0) + 1

    duplicates = 0
    for entry in containers.values():
        for count in entry["names"].values():
            if count > 1:
                duplicates += count - 1

    print("containers: %d  members: %d" % (len(containers), stats["members"]))
    print("by layer: %s" % ", ".join("%s=%d" % (l, by_layer.get(l, 0))
                                    for l in LAYERS))
    print("verified against the tree: %d" % stats["verified"])
    print("missing files: %d" % len(stats["missing"]))
    print("sha256 mismatches: %d" % len(stats["mismatched"]))
    print("duplicate member names kept: %d" % duplicates)

    for key, name, path in stats["missing"][:10]:
        print("  MISSING %s/%s -> %s" % (key[0], key[1], path))
    for key, name, path in stats["mismatched"][:10]:
        print("  MISMATCH %s/%s -> %s" % (key[0], key[1], path))

    if args.check:
        return 1 if (stats["missing"] or stats["mismatched"]) else 0

    if stats["missing"] or stats["mismatched"]:
        print("refusing to write an index that does not match the tree")
        return 1

    n_cont, n_mem = write_header(containers, stats)
    print("wrote %s (%d containers, %d members)" % (OUT_HEADER, n_cont, n_mem))
    print("wrote %s" % OUT_JSON)
    return 0


if __name__ == "__main__":
    sys.exit(main())
