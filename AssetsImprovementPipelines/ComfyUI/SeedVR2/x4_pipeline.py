#!/usr/bin/env python3
"""The pipeline of the factor 4 of the pack: CPS, WSA and SHP.

The production pass of the port: every picture of the pack of the factor 1
(game/graphics/png) gets the picture of the factor 4 (AssetsImproved at the
root of the port, the Gitea directory of the improved pack), made by the
SeedVR2 workflow of the CPS (seedvr2_upscale.json: the DiT 7B fp16, the
picture by picture, not the sequence workflow), and the manifest of the pack
is rebuilt with the columns of the factor 4 (tools/make_x4_manifest.py).

The three blocks of the pipeline and their rules (the measures of the waves
W42.51..W42.68):

  * CPS  -- the screens of the game, the workflow of the CPS; the server of
    the first GPU (8188).  The pictures of the full screen (320x200);  the
    two CPS that carry the baked UI controls (PLAYFLD.CPS, PARCH.CPS) are
    post-edited after the block: the 12 rects of the controls are redrawn by
    the nearest neighbour x4 of the factor 1 sprites of GAMESHP.SHP
    (tools/graphics/edit_ui_cps.py), the neural background stays
    (the ruling of the operator of the 17.12.2026);
  * WSA  -- the movies of the scenes and the cinematics, the workflow of the
    CPS picture by picture (the sequence workflow mixes the neighbouring
    frames of the movie in the picture: the title of the game was blurred).
    The server of the first GPU ONLY (8188): the second GPU (8189) gives the
    wrong sizes for the sparse frames of the flag SITEFLAG.WSA;
  * SHP  -- the shapes, the workflow of the CPS; both servers (8188 and
    8189, the members are split between them by the pictures).  The frames
    that the model cannot make -- the tiny marks of the game with the short
    side of 1..3 pixels: the node SeedVR2VideoUpscaler wants the resolution
    of the short side of at least 16, and the wrapper asks the short side
    times 4 -- are made by the nearest neighbour x4 (the upper bound of the
    rule of the operator: the class of the glyphs and UI marks is upscaled
    by the nearest neighbour to prevent tearing), and every picture of the
    SHP that is missing in the tree of the factor 4 after the pass of the
    model is filled the same way.

The pixel-art UI of the game -- the buttons of the interface and the
marks of the map in the members AUTOBUT.SHP and GAMESHP.SHP
(NEAREST_MEMBERS below) -- always takes the nearest neighbour x4 and
never the model: the operator's ruling of the 17th of December 2026, the
neural upscale spoils the integrity of the UI and the buttons come out a
little different each.

The pipeline keeps the state of the tree of the factor 4 in the file
AssetsImproved/x4_state.tsv (the sha256 of the picture of the factor
1 that the picture of the factor 4 was made of, the method seedvr2 or
nearest, the size of the result).  A picture whose factor 1 is changed (the
bake of a wave rewrites the pack) is stale in the state and is made again;
the tree that was made before the state file is adopted as the state of the
pictures whose size is right (--no-adopt turns the adoption off).

The adoption takes a picture of a tree that was made before the state file
only while the picture of the factor 4 is not older than the picture of
the factor 1 it would be taken for (the card C015): a picture of the
factor 4 that is older than its picture of the factor 1 was made of an
older picture of the pack (the bake of a wave rewrote the picture after
the tree of the factor 4 was made), and the adoption would stamp the sha
of the new picture over the old picture and the old picture would stay up
to date for ever -- the broken palette of the page of the history came
back through that hole on the 16th of December (the bake of the wave of
the sepia re-baked the picture of the pack, the adoption of the next run
of this pipeline took the old picture of the tree of the factor 4 for the
picture of the new pack, and the page of the history kept the old colours
in the pack the game runs).  Such a picture is stale and is made again.

    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py \
        --root /home/vaskes/loltest/LOL --kind SHP --dry-run
    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py \
        --root /home/vaskes/loltest/LOL --kind all
    python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/x4_pipeline.py \
        --root /home/vaskes/loltest/LOL --kind SHP \
        --force-members APARITIN.SHP WRAITH.SHP TCABAL.SHP HEAL.SHP HEALI.SHP

The rule of the folder (AssetsImprovementPipelines/README.md): the pipeline
makes the new tree, and the pack of the port (game/graphics/png) is never
touched.  The production output tree is the Gitea directory AssetsImproved at
the root of the port (the factor 4 pack, stored in LFS), never the local build
folder game/graphics/png_x4.
"""
import argparse
import concurrent.futures
import datetime
import hashlib
import os
import shutil
import struct
import subprocess
import sys
import threading
import time

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(os.path.dirname(HERE))
UPSCALER = os.path.join(HERE, "upscale_gfx.py")

KINDS = ("CPS", "WSA", "SHP")

# The servers of the model for a block of the pipeline.  The WSA block takes
# the first GPU only (the sparse frames of the movie of the flag come out of
# the second GPU in a wrong size); the SHP block takes both.
SERVERS_OF_KIND = {
    "CPS": ["http://127.0.0.1:8188"],
    "WSA": ["http://127.0.0.1:8188"],
    "SHP": ["http://127.0.0.1:8188", "http://127.0.0.1:8189"],
}

# The factor of the production pass and the least short side of the result
# that the node SeedVR2VideoUpscaler takes (its field resolution has the
# minimum of 16).
FACTOR = 4
MIN_RESOLUTION = 16

# The pixel-art UI of the game: the buttons of the interface (AUTOBUT.SHP,
# the 122 frames of GENERAL.PAK and the same 122 of ENG/GENERAL.PAK) and
# the map marks (GAMESHP.SHP, the 89 frames of STARTUP.PAK).  The
# operator's ruling of the 17th of December 2026: the neural upscale
# spoils the integrity of the UI -- the buttons come out a little
# different each and look sloppy -- so the factor 4 of these two members
# is ALWAYS the nearest replication of the 1994 pixels, never the model;
# a state row of them is up to date only with the method nearest, so a
# seedvr2 row is stale and is remade.  The single source of the rule.
NEAREST_MEMBERS = frozenset({"AUTOBUT.SHP", "GAMESHP.SHP"})

STATE_HEADER = ["png", "sha256_x1", "method", "width_x4", "height_x4", "time"]
STATE_NAME = "x4_state.tsv"


def now_text():
    return datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")


def sha256_of(path):
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def png_size(path):
    try:
        with open(path, "rb") as handle:
            head = handle.read(24)
    except OSError:
        return None
    if len(head) < 24 or head[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    if head[12:16] != b"IHDR":
        return None
    return struct.unpack(">II", head[16:24])


def read_manifest(root):
    """The pictures of the pack of the factor 1: png -> (width, height).

    The manifest of the pack has a row per container of the member, and the
    same picture stands in the rows of two containers: the map is by the
    path of the picture.
    """
    path = os.path.join(root, "game/graphics/png/manifest.tsv")
    pictures = {}
    with open(path, encoding="utf-8") as handle:
        header = handle.readline().rstrip("\n").split("\t")
        c_png = header.index("png")
        c_w = header.index("width")
        c_h = header.index("height")
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) <= max(c_png, c_w, c_h):
                continue
            png = row[c_png]
            if png not in pictures:
                pictures[png] = (int(row[c_w]), int(row[c_h]))
    return pictures


def load_state(path):
    state = {}
    if not os.path.exists(path):
        return state
    with open(path, encoding="utf-8") as handle:
        header = handle.readline().rstrip("\n").split("\t")
        column = dict((name, number) for number, name in enumerate(header))
        for line in handle:
            row = line.rstrip("\n").split("\t")
            if len(row) < len(header) or not row[column["png"]]:
                continue
            state[row[column["png"]]] = {
                "sha256_x1": row[column["sha256_x1"]],
                "method": row[column["method"]],
                "width_x4": row[column["width_x4"]],
                "height_x4": row[column["height_x4"]],
                "time": row[column["time"]],
            }
    return state


def save_state(path, state):
    directory = os.path.dirname(os.path.abspath(path))
    if directory:
        os.makedirs(directory, exist_ok=True)
    temporary = path + ".tmp"
    with open(temporary, "w", encoding="utf-8") as handle:
        handle.write("\t".join(STATE_HEADER) + "\n")
        for png in sorted(state):
            entry = state[png]
            handle.write("\t".join([
                png, entry["sha256_x1"], entry["method"],
                str(entry["width_x4"]), str(entry["height_x4"]),
                entry["time"],
            ]) + "\n")
    os.replace(temporary, path)


def member_of(png):
    parts = png.split("/")
    return parts[0], parts[1]


def relative_of(png):
    """The path of the picture inside the folder of the member."""
    parts = png.split("/")
    return "/".join(parts[2:])


def nearest_x4(source, target, factor=FACTOR):
    """The nearest replication of the picture of the factor 1."""
    with Image.open(source) as image:
        picture = image.convert("RGBA")
    width, height = picture.size
    result = picture.resize((width * factor, height * factor), Image.NEAREST)
    directory = os.path.dirname(target)
    if directory:
        os.makedirs(directory, exist_ok=True)
    result.save(target)
    return result.size


class Logger(object):
    def __init__(self, path):
        self.path = path
        self.lock = threading.Lock()
        if path:
            directory = os.path.dirname(os.path.abspath(path))
            if directory:
                os.makedirs(directory, exist_ok=True)

    def __call__(self, text):
        line = "%s %s" % (now_text(), text)
        with self.lock:
            print(line, flush=True)
            if self.path:
                with open(self.path, "a", encoding="utf-8") as handle:
                    handle.write(line + "\n")


def run_chunk(command, log):
    """The wrapper of the upscale for one chunk of the pictures of a member.

    The output of the wrapper is kept in the log: the errors of the frames
    are printed there and are read by the caller out of the tree.
    """
    process = subprocess.run(command, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True)
    for line in process.stdout.splitlines():
        if line.strip():
            log("    " + line)
    return process.returncode


def plan_kind(kind, pictures, state, source_root, target_root, adopt, force,
              force_members, only_members, log):
    """The work of one block of the pipeline.

    Returns the planned pictures: the list for the model (by the member),
    the list for the nearest neighbour, the counters.
    """
    seedvr2 = {}
    nearest = []
    counters = {"up_to_date": 0, "adopted": 0, "forced": 0,
                "stale": 0, "missing": 0, "tiny": 0}
    for png in sorted(pictures):
        kind_of_png, member = member_of(png)
        if kind_of_png != kind:
            continue
        if only_members and member not in only_members:
            continue
        width, height = pictures[png]
        source = os.path.join(source_root, png)
        if not os.path.isfile(source):
            log("  the picture of the factor 1 is not there: %s" % png)
            continue
        target = os.path.join(target_root, png)
        size_x4 = png_size(target)
        expected = (width * FACTOR, height * FACTOR)
        size_ok = size_x4 == expected
        sha = sha256_of(source)
        entry = state.get(png)
        forced = force or member in force_members
        # The pixel-art UI (NEAREST_MEMBERS): the nearest x4 always, and
        # the state row is up to date with the method nearest only.
        always_nearest = member in NEAREST_MEMBERS
        up_methods = ("nearest",) if always_nearest else ("seedvr2", "nearest")
        # The picture of the factor 4 is older than the picture of the
        # factor 1: it was made of an older picture of the pack (the card
        # C015: the bake of a wave rewrote the picture of the factor 1
        # after the tree of the factor 4 was made).  The adoption (below)
        # must not take it for the picture of the current factor 1: the
        # row of the state would carry the sha of the new picture over the
        # old picture and the old picture would stay up to date for ever
        # (the broken palette of HIST27.CPS came back through that hole on
        # the 16th of December).  The picture is stale and is made again.
        predates_source = size_x4 is not None and \
            os.path.getmtime(target) < os.path.getmtime(source)

        if forced:
            counters["forced"] += 1
            action = "work"
        elif entry and entry["sha256_x1"] == sha and entry["method"] in \
                up_methods and size_ok:
            counters["up_to_date"] += 1
            continue
        elif entry is None and size_ok and adopt and not always_nearest \
                and not predates_source:
            # The tree of the factor 4 that was made before the state file:
            # the picture is taken as the picture of the current factor 1.
            state[png] = {"sha256_x1": sha, "method": "seedvr2",
                          "width_x4": size_x4[0], "height_x4": size_x4[1],
                          "time": now_text()}
            counters["adopted"] += 1
            continue
        elif entry is None and size_ok and predates_source:
            # The adoption is refused: the picture of the tree of the
            # factor 4 is older than the picture of the pack it would be
            # taken for (the card C015).
            counters["stale"] += 1
            action = "work"
        elif entry is not None and (entry["sha256_x1"] != sha or not size_ok):
            counters["stale"] += 1
            action = "work"
        elif size_x4 is None:
            counters["missing"] += 1
            action = "work"
        else:
            counters["stale"] += 1
            action = "work"

        if action != "work":
            continue
        tiny = min(width, height) * FACTOR < MIN_RESOLUTION or \
            min(width, height) < 1
        if always_nearest:
            # The pixel-art UI: the nearest x4 whatever the size, the
            # state or the force (NEAREST_MEMBERS).
            nearest.append((png, width, height, sha))
        elif tiny:
            counters["tiny"] += 1
            nearest.append((png, width, height, sha))
        else:
            seedvr2.setdefault(member, []).append((png, width, height, sha))
    return seedvr2, nearest, counters


def fill_nearest(items, source_root, target_root, state, log, why):
    """The nearest replication of the pictures."""
    for png, width, height, sha in items:
        source = os.path.join(source_root, png)
        target = os.path.join(target_root, png)
        size = nearest_x4(source, target)
        state[png] = {"sha256_x1": sha, "method": "nearest",
                      "width_x4": size[0], "height_x4": size[1],
                      "time": now_text()}
        reason = why
        if member_of(png)[1] in NEAREST_MEMBERS:
            reason = ("the pixel-art UI (NEAREST_MEMBERS): the nearest x4 "
                      "by the ruling of the operator of the 17.12.2026")
        log("  nearest: %s (%dx%d -> %dx%d; %s)"
            % (png, width, height, size[0], size[1], reason))


def chunks_of(member, items, servers):
    """The pictures of a member split between the servers of the block.

    The frames of one member are independent, and a big member (the 256
    frames of WRAITH.SHP) takes hours on one GPU: the member is split into
    the chunks of the near-equal size by the pictures, one chunk a server.
    """
    count = len(items)
    parts = min(len(servers), max(1, count // 4))
    if parts <= 1:
        return [items]
    size = (count + parts - 1) // parts
    return [items[i:i + size] for i in range(0, count, size)]


def make_chunk_dir(chunk_root, member, number, items, source_root):
    """The folder of a chunk of the pictures of a member: the symlinks of the
    pictures of the factor 1 in the same relative layout."""
    directory = os.path.join(chunk_root, "%s_%03d" % (member, number))
    if os.path.exists(directory):
        shutil.rmtree(directory)
    for png, _width, _height, _sha in items:
        relative = relative_of(png)
        source = os.path.join(source_root, png)
        link = os.path.join(directory, relative)
        parent = os.path.dirname(link)
        if parent:
            os.makedirs(parent, exist_ok=True)
        os.symlink(source, link)
    return directory


def run_kind(kind, plan_args, args, log, state):
    """The block of one kind: the model, then the nearest neighbour for the
    missed pictures of the SHP."""
    source_root, target_root = plan_args["source_root"], plan_args["target_root"]
    pictures = plan_args["pictures"]
    seedvr2, nearest, counters = plan_kind(
        kind, pictures, state, source_root, target_root, args.adopt,
        args.force, args.force_members, args.only_members, log)

    servers = args.servers or SERVERS_OF_KIND[kind]
    to_seedvr2 = sum(len(items) for items in seedvr2.values())
    log("== block %s: the pictures of the factor 1: %d"
        % (kind, sum(1 for p in pictures if p.startswith(kind + "/"))))
    log("   up to date: %d, adopted: %d, stale: %d, missing: %d, tiny: %d"
        % (counters["up_to_date"], counters["adopted"], counters["stale"],
           counters["missing"], counters["tiny"]))
    log("   to the model: %d pictures in %d members (the servers: %s)"
        % (to_seedvr2, len(seedvr2), ", ".join(servers)))
    log("   to the nearest neighbour: %d pictures" % len(nearest))

    if args.dry_run:
        for member in sorted(seedvr2):
            log("   %s: %d pictures to the model" % (member, len(seedvr2[member])))
        for png, width, height, _sha in nearest:
            log("   nearest: %s (%dx%d)" % (png, width, height))
        return {"model": to_seedvr2, "nearest": len(nearest), "failed": 0,
                "counters": counters}

    # The stale and the forced pictures of the factor 4 are removed: the
    # wrapper with --skip_existing makes the picture again only when the
    # output is not there.
    for member, items in seedvr2.items():
        for png, _width, _height, _sha in items:
            target = os.path.join(target_root, png)
            if os.path.exists(target):
                os.remove(target)

    nearest_now = nearest
    fill_nearest(nearest_now, source_root, target_root, state, log,
                 "the tiny mark: the node of the model takes the short side "
                 "of 16 at least")
    save_state(args.state, state)

    failed = []
    if seedvr2:
        chunk_root = os.path.join(target_root, ".chunks")
        if os.path.exists(chunk_root):
            shutil.rmtree(chunk_root)
        tasks = []
        for member in sorted(seedvr2):
            items = seedvr2[member]
            chunks = chunks_of(member, items, servers)
            for number, chunk in enumerate(chunks):
                directory = make_chunk_dir(chunk_root, member, number, chunk,
                                           source_root)
                tasks.append({"member": member, "directory": directory,
                              "items": chunk})
        # the chunks to the servers: the big ones first, the least loaded
        # server next
        load = [0] * len(servers)
        by_server = [[] for _ in servers]
        for task in sorted(tasks, key=lambda t: -len(t["items"])):
            slot = min(range(len(servers)), key=lambda i: load[i])
            by_server[slot].append(task)
            load[slot] += len(task["items"])

        def worker(slot):
            server = servers[slot]
            for task in by_server[slot]:
                member = task["member"]
                started = time.time()
                log("  the model: %s, %d pictures, the server %s"
                    % (member, len(task["items"]), server))
                code = run_chunk([
                    sys.executable, UPSCALER,
                    "--path=" + task["directory"],
                    "--upscale_factor=%d" % FACTOR,
                    "--output=" + os.path.join(target_root, KIND_DIR[kind],
                                               member),
                    "--server=" + server,
                    "--timeout=%d" % args.timeout,
                    "--skip_existing",
                ], log)
                made = 0
                for png, _width, _height, sha in task["items"]:
                    target = os.path.join(target_root, png)
                    size = png_size(target)
                    if size is None:
                        failed.append(png)
                        continue
                    state[png] = {"sha256_x1": sha, "method": "seedvr2",
                                  "width_x4": size[0], "height_x4": size[1],
                                  "time": now_text()}
                    made += 1
                save_state(args.state, state)
                log("  the model: %s: %d of %d pictures in %ds (rc=%d)"
                    % (member, made, len(task["items"]),
                       int(time.time() - started), code))
                shutil.rmtree(task["directory"], ignore_errors=True)

        with concurrent.futures.ThreadPoolExecutor(
                max_workers=len(servers)) as pool:
            futures = [pool.submit(worker, slot)
                       for slot in range(len(servers)) if by_server[slot]]
            for future in futures:
                future.result()
        shutil.rmtree(chunk_root, ignore_errors=True)

    # The SHP block: every picture that is missing in the tree of the factor
    # 4 after the pass of the model takes the nearest neighbour (the rule of
    # the operator: the missing frames of the SHP are upscaled by the
    # nearest neighbour).
    missed = []
    for png in sorted(pictures):
        kind_of_png, member = member_of(png)
        if kind_of_png != kind:
            continue
        if args.only_members and member not in args.only_members:
            continue
        target = os.path.join(target_root, png)
        if png_size(target) is None:
            missed.append(png)
    if missed and (kind == "SHP" or args.nearest_missing):
        items = []
        for png in missed:
            width, height = pictures[png]
            source = os.path.join(source_root, png)
            items.append((png, width, height, sha256_of(source)))
        log("  the missed pictures of the block %s: %d -> nearest neighbour"
            % (kind, len(items)))
        fill_nearest(items, source_root, target_root, state, log,
                     "missed after the pass of the model")
        missed = []
        save_state(args.state, state)
    elif missed:
        log("  the missed pictures of the block %s: %d (no nearest: the "
            "block fills the SHP only)" % (kind, len(missed)))
        failed.extend(missed)

    return {"model": to_seedvr2, "nearest": len(nearest_now),
            "failed": len(failed), "counters": counters}


# The folder of the member inside the tree of the factor 4 (the same layout
# as the tree of the pack: game/graphics/png/<KIND>/<MEMBER>/...).
KIND_DIR = {"CPS": "CPS", "WSA": "WSA", "SHP": "SHP"}


def apply_ui_cps_edits(root, assets_root, log):
    """The hook of the card C007, after the CPS block.

    The two CPS carry the UI controls baked in the picture (the 10 rects of
    PLAYFLD.CPS and the 2 arrow rects of PARCH.CPS, the table UI_RECTS of the
    tool): the pictures of the factor 4 keep the neural background and ONLY
    those rects are redrawn by the nearest neighbour x4 of the factor 1
    sprites of GAMESHP.SHP (the operator's ruling of the 17.12.2026: the
    neural upscale blurs the buttons, the UI must be alike).  The hook runs
    after the CPS block (never in the dry run), so a re-bake of the two CPS
    by the model cannot undo the edit; the tool is idempotent.
    """
    tool = os.path.join(REPO_ROOT, "tools/graphics/edit_ui_cps.py")
    if not os.path.isfile(tool):
        log("the tool of the UI CPS edit is not there: %s" % tool)
        return 1
    import importlib.util
    spec = importlib.util.spec_from_file_location("edit_ui_cps", tool)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.edit_all(root, log, assets_root=assets_root)


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--root", default="/home/vaskes/loltest/LOL",
                        help="the root of the port (the folder of the tree game/)")
    parser.add_argument("--kind", nargs="+", default=["all"],
                        choices=list(KINDS) + ["all"],
                        help="the blocks of the pipeline (the default: all)")
    parser.add_argument("--members", nargs="+", default=None,
                        help="the members to work with (the names, e.g. APARITIN.SHP)")
    parser.add_argument("--force", action="store_true",
                        help="make the selected pictures again whatever the state says")
    parser.add_argument("--force-members", nargs="+", default=[],
                        help="make all the pictures of the members again")
    parser.add_argument("--no-adopt", dest="adopt", action="store_false",
                        help="do not adopt the tree that was made before the state file")
    parser.add_argument("--server", dest="servers", action="append",
                        help="the server of ComfyUI (the default is per kind)")
    parser.add_argument("--timeout", type=int, default=900,
                        help="the seconds of one picture of the model")
    parser.add_argument("--nearest-missing", action="store_true",
                        help="fill the missed pictures of the CPS and the WSA "
                             "by the nearest neighbour as well (the SHP block "
                             "fills them always)")
    parser.add_argument("--dry-run", action="store_true",
                        help="print the plan; nothing is sent to the server "
                             "and nothing is written")
    parser.add_argument("--no-manifest", dest="manifest",
                        action="store_false",
                        help="do not rebuild the manifest of the factor 4")
    parser.add_argument("--state", default=None,
                        help="the file of the state (the default: "
                             "AssetsImproved/x4_state.tsv)")
    parser.add_argument("--assets", default=None,
                        help="the folder of the improved assets (the default: "
                             "the root of the port + AssetsImproved)")
    parser.add_argument("--log", default=None,
                        help="the file of the log of the run")
    args = parser.parse_args()

    root = os.path.abspath(args.root)
    source_root = os.path.join(root, "game/graphics/png")
    target_root = (os.path.abspath(args.assets) if args.assets
                   else os.path.join(root, "AssetsImproved"))
    if args.state is None:
        args.state = os.path.join(target_root, STATE_NAME)
    if args.members:
        args.only_members = set(args.members)
    else:
        args.only_members = None
    args.force_members = set(args.force_members)

    kinds = list(KINDS) if "all" in args.kind else [
        kind for kind in KINDS if kind in args.kind]

    log = Logger(args.log)
    log("the pipeline of the factor %d: the root %s, the blocks: %s"
        % (FACTOR, root, ", ".join(kinds)))
    log("the tree of the improved assets: %s" % target_root)
    if not os.path.isfile(os.path.join(source_root, "manifest.tsv")):
        log("there is no manifest of the pack: %s" % source_root)
        return 1

    pictures = read_manifest(root)
    state = load_state(args.state)
    log("the pictures of the pack: %d, the state: %d records"
        % (len(pictures), len(state)))

    plan_args = {"source_root": source_root, "target_root": target_root,
                 "pictures": pictures}
    summary = {}
    failed_total = 0
    for kind in kinds:
        result = run_kind(kind, plan_args, args, log, state)
        summary[kind] = result
        failed_total += result["failed"]
    # The hook of the card C007: after the CPS block the baked controls of
    # PLAYFLD.CPS and PARCH.CPS are redrawn from the nearest GAMESHP sprites,
    # so a re-bake of the two CPS by the model cannot undo the edit (the
    # tool is idempotent; the dry run does not write).
    if "CPS" in kinds and not args.dry_run:
        code = apply_ui_cps_edits(root, target_root, log)
        if code != 0:
            log("the UI CPS edit failed: rc=%d" % code)
            return 1
    if not args.dry_run:
        save_state(args.state, state)

    if not args.dry_run and args.manifest:
        log("the manifest of the factor 4")
        code = run_chunk([sys.executable,
                          os.path.join(REPO_ROOT, "tools/make_x4_manifest.py"),
                          root, "--assets", target_root],
                         log)
        if code != 0:
            log("the manifest of the factor 4 is not rebuilt: rc=%d" % code)
            return 1

    # the summary: the rows of the manifest of the factor 4 without the
    # picture of the factor 4
    manifest = os.path.join(source_root, "manifest_x4.tsv")
    if not args.dry_run and os.path.isfile(manifest):
        without = {}
        with open(manifest, encoding="utf-8") as handle:
            header = handle.readline().rstrip("\n").split("\t")
            c_png = header.index("png")
            c_x4 = header.index("png_x4")
            for line in handle:
                row = line.rstrip("\n").split("\t")
                if len(row) <= max(c_png, c_x4):
                    continue
                if not row[c_x4]:
                    kind_of_png, _member = member_of(row[c_png])
                    without[kind_of_png] = without.get(kind_of_png, 0) + 1
        log("the manifest of the factor 4: %d rows without the picture "
            "of the factor 4 %s" % (sum(without.values()), without))

    for kind in kinds:
        result = summary[kind]
        log("== %s: the model %d pictures, the nearest %d, failed %d"
            % (kind, result["model"], result["nearest"], result["failed"]))
        if args.dry_run:
            c = result["counters"]
            log("   up to date %d, adopted %d, stale %d, missing %d, tiny %d"
                % (c["up_to_date"], c["adopted"], c["stale"],
                   c["missing"], c["tiny"]))
    if failed_total:
        log("FAILED: %d pictures" % failed_total)
        return 1
    log("the pipeline is done")
    return 0


if __name__ == "__main__":
    sys.exit(main())
