#!/usr/bin/env python3
"""Gate for wave 2D step 2.0: the decomposed container archive of the port.

The port must serve the members of a logical container straight from
extracted/, addressed by (layer, container, member), without opening a
container file and without assembling one.

The check drives the port binary:

  --check-archive=LAYER/CONTAINER      opens the container and reads members
  --dump-member=LAYER/CONTAINER/MEMBER  writes the bytes of one member

The bytes of three members of the container are hashed with SHA256 and
compared against extracted/manifest.json, which is the canonical digest of
the tree.
"""

import argparse
import hashlib
import json
import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = os.path.join(ROOT, "extracted", "manifest.json")
DEFAULT_BIN = os.path.join(ROOT, "port", "build", "bin", "lolport")
DEFAULT_CONTAINER = "common/general.pak"


def container_key(record):
    """The (layer, container) key of a manifest record."""
    layer = record.get("layer")
    if layer not in ("common", "eng", "fre", "ger"):
        parts = record["source_path"].split("/")
        layer = parts[-2] if len(parts) >= 2 and parts[-2] in ("eng", "fre", "ger") else "common"
    return layer, record["source_path"].split("/")[-1].upper()


def run(binary, root, *args):
    cmd = [binary, "--path=" + root] + list(args)
    proc = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    return proc


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port-bin", default=DEFAULT_BIN)
    parser.add_argument("--root", default=ROOT)
    parser.add_argument("--container", default=DEFAULT_CONTAINER,
                        help="LAYER/CONTAINER of the container to check")
    parser.add_argument("--members", type=int, default=3)
    args = parser.parse_args()

    if not os.path.isfile(args.port_bin):
        print("port binary not found: %s" % args.port_bin)
        return 1

    with open(MANIFEST) as handle:
        records = json.load(handle)

    if args.container.count("/") != 1:
        print("--container wants LAYER/CONTAINER")
        return 2
    layer, container = args.container.split("/")
    key = (layer, container.upper())

    members = [rec for rec in records if container_key(rec) == key]
    if not members:
        print("no such container in the manifest: %s/%s" % (layer, container))
        return 1

    print("container: %s/%s" % (layer, container))
    print("members in the manifest: %d" % len(members))

    # The archive itself must open and list the same members.
    proc = run(args.port_bin, args.root, "--check-archive=%s/%s" % (layer, container))
    out = proc.stdout.decode("utf-8", "replace").strip()
    err = proc.stderr.decode("utf-8", "replace").strip()
    for line in out.splitlines():
        print("  %s" % line)
    if proc.returncode != 0:
        print("the archive did not open: %s" % (err or out))
        return 1

    listed = None
    for line in out.splitlines():
        if line.startswith("members:"):
            listed = int(line.split(":", 1)[1].strip())
    if listed != len(members):
        print("member count mismatch: archive %d, manifest %d" % (listed, len(members)))
        return 1
    # Read three members and compare their bytes with the manifest.
    count = min(args.members, len(members))
    picks = [members[0], members[len(members) // 2], members[-1]][:count]

    failures = 0
    for record in picks:
        member = record["member_name"]
        proc = run(args.port_bin, args.root,
                   "--dump-member=%s/%s/%s" % (layer, container, member))
        if proc.returncode != 0:
            print("  MISS %s: %s" % (member, proc.stderr.decode("utf-8", "replace").strip()))
            failures += 1
            continue

        data = proc.stdout
        digest = hashlib.sha256(data).hexdigest()
        expected = record.get("sha256", "")
        size = record.get("size", 0)

        ok = digest == expected and (not size or len(data) == size)
        print("  %-14s %8d bytes  sha256 %s  %s" %
              (member, len(data), digest[:16], "ok" if ok else "MISMATCH"))
        if not ok:
            failures += 1
            print("    expected sha256 %s, size %d" % (expected[:16], size))

    print("read %d members, %d mismatches" % (len(picks), failures))

    # The whole namespace must be there: every logical container of the tree
    # under the name the engine uses to address it.
    if failures:
        return 1
    return check_namespace(args.port_bin, args.root, records)


def check_namespace(binary, root, records):
    """Every logical container must be reachable under its upstream-style name.

    The common layer is addressed by the bare container name, a language layer
    by the language directory in front of it. The names must be unique: the
    engine looks a container up by name alone.
    """
    proc = run(binary, root, "--list-containers")
    if proc.returncode != 0:
        print("the container namespace could not be listed: %s" %
              proc.stderr.decode("utf-8", "replace").strip())
        return 1

    lines = [l for l in proc.stdout.decode("utf-8", "replace").splitlines() if l.strip()]
    print("containers in the namespace: %d" % len(lines))

    expected = {}
    for record in records:
        layer, container = container_key(record)
        expected[(layer, container)] = expected.get((layer, container), 0) + 1

    seen = {}
    failures = 0
    for line in lines:
        parts = line.split("|")
        if len(parts) != 4:
            print("  MALFORMED %s" % line)
            failures += 1
            continue

        name, layer, container, count = parts
        key = (layer, container.upper())
        if key not in expected:
            print("  UNKNOWN %s (%s/%s)" % (name, layer, container))
            failures += 1
            continue
        if int(count) != expected[key]:
            print("  COUNT %s: archive %s, manifest %d" % (name, count, expected[key]))
            failures += 1
        if name in seen:
            print("  DUPLICATE NAME %s" % name)
            failures += 1
        seen[name] = key

    for key in expected:
        if key not in seen.values():
            print("  MISSING %s/%s" % key)
            failures += 1

    print("namespace: %d containers, %d problems" % (len(lines), failures))
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
