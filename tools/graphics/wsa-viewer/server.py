#!/usr/bin/env python3
"""The viewer of the animations of a pack of the PNGs.

The pack folder holds the groups of the graphics (WSA, CPS, SHP: the
subdirectories of the folder).  Every group holds the members of the pack,
and every member is a subdirectory with the frames of the animation: every
PNG of the member and of its subfolders, in the natural order of the names.
A member with one file is a sequence of one file.

The folders of the upscales are next to the pack: the folder of the pack is the base (the pictures of the game as they are) and every folder
<name>_x<N> next to it is the pictures of the factor N (the upscale of the
model: the folder png_x2 is the pack in the factor 2, png_x4 in the factor 4
and so on).  Named variants <name>_x<N>_<tag> (e.g. png_x4_qwen_i2i, the Qwen
2.1 i2i run over the x4 pictures) are tabs of their own labelled x4 <tag>.
The viewer shows a tab for every folder it finds, and the tab switches the
active folder: the list and the pictures come from the folder of the tab.

The index is not built once: every request of the list checks the signature
of the tree (the names, the sizes and the times of the files) and rebuilds
the index when the pack has changed.  The page also has the M007 tab: the mp4
clips with sound of <tree>/AssetsImproved/movies-v6-x4 (or the gitea sibling
when the tree has no clips); the clips are served with byte ranges as
video/mp4, and the modal plays them with the native video controls and sound.
The first frame of a clip is the preview of its card and the poster of the
video: /t/<name>.mp4 extracts it with ffmpeg (if ffmpeg is in PATH) into the
thumbnail cache beside /tmp (per uid), lazily on the first request; when
ffmpeg is absent the page falls back to the play mark.

    python3 tools/graphics/wsa-viewer/server.py --port 8123

The root and the map art default to the build tree this file lives in
(tools/graphics/wsa-viewer/server.py is three directories below the root of
lolbuild): <tree>/game/graphics/png and <tree>/game/graphics/maps_x4.  No path
of a kit or an old build is written in this file.
"""

import argparse
import hashlib
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import unquote, urlparse, quote, parse_qs

FRAME_RE = re.compile(r"^frame_([0-9]+)[.]png$")
VARIANT_RE = re.compile(r"^(?P<base>.+)_x(?P<factor>[0-9]+)$")
NAMED_VARIANT_RE = re.compile(r"^(?P<base>.+?)_x(?P<factor>[0-9]+)_(?P<tag>[A-Za-z0-9_.-]+)$")
PNG_SIG = bytes([137, 80, 78, 71, 13, 10, 26, 10])
NULL = bytes([0])


def png_size(path):
    """The size of a PNG: the head of the file is enough."""
    try:
        with open(path, "rb") as f:
            head = f.read(24)
        if len(head) < 24 or head[:8] != PNG_SIG:
            return (0, 0)
        w, h = struct.unpack(">II", head[16:24])
        return (int(w), int(h))
    except OSError:
        return (0, 0)


def natural_key(name):
    """The order of the names: the numbers inside a name are numbers."""
    key = []
    for part in re.split(r"([0-9]+)", name):
        if part.isdigit():
            key.append((0, int(part), ""))
        else:
            key.append((1, 0, part.lower()))
    return key


def tree_stamp(root):
    """The signature of the tree: it changes when a file or a folder changes."""
    h = hashlib.blake2b(digest_size=16)
    stack = [root]
    while stack:
        d = stack.pop()
        try:
            entries = sorted(os.scandir(d), key=lambda e: e.name)
        except OSError:
            continue
        for e in entries:
            try:
                if e.is_dir(follow_symlinks=False):
                    h.update(("D" + e.name).encode("utf-8", "replace"))
                    stack.append(e.path)
                elif e.is_file(follow_symlinks=False):
                    st = e.stat()
                    h.update(("F" + e.name + "|" + str(st.st_size) + "|" + str(st.st_mtime_ns)).encode("utf-8", "replace"))
            except OSError:
                continue
        h.update(NULL)
    return h.hexdigest()


def count_pictures(root):
    """The number of the PNGs of a tree: the walk without the stat of the
    files is enough for the counter of the tab."""
    total = 0
    for base, dirs, names in os.walk(root):
        for name in names:
            if name.lower().endswith(".png"):
                total += 1
    return total


def detect_variants(root):
    """The folders of the pack: the pack itself and the folders of the
    upscales that are next to it (the name of the folder is the name of the
    pack and the factor: png_x2, png_x4, png_x8).

    The folders that are not there yet are not in the list: the viewer shows
    a tab when the folder of the upscale appears.
    """
    parent = os.path.dirname(root)
    base = os.path.basename(root)
    variants = [{"id": "original", "label": "оригинал", "factor": 1, "root": root}]
    try:
        names = sorted(os.listdir(parent))
    except OSError:
        names = []
    found = []
    named = []
    for name in names:
        match = VARIANT_RE.match(name)
        if match and match.group("base") == base:
            path = os.path.join(parent, name)
            if os.path.isdir(path):
                found.append((int(match.group("factor")), path))
            continue
        named_match = NAMED_VARIANT_RE.match(name)
        if named_match and named_match.group("base") == base:
            path = os.path.join(parent, name)
            if os.path.isdir(path):
                named.append((int(named_match.group("factor")),
                              named_match.group("tag"), path))
    # The production upscale lives in the repository directory AssetsImproved
    # at the root of the port (CPS, WSA, SHP).  The pack of the game
    # (game/graphics/png) gets it as the factor 4 tab when png_x4 is not there.
    improved = os.path.join(os.path.dirname(os.path.dirname(parent)), "AssetsImproved")
    if (os.path.isdir(os.path.join(improved, "CPS"))
            and not any(factor == 4 for factor, _ in found)):
        found.append((4, improved))
    for factor, path in sorted(found):
        variants.append({"id": "x%d" % factor, "label": "x%d" % factor,
                         "factor": factor, "root": path})
    # Named folders of the same pack (e.g. png_x4_qwen_i2i, the Qwen 2.1 i2i
    # run over the x4 pictures) are tabs of their own: x4 qwen i2i.
    for factor, tag, path in sorted(named):
        variants.append({"id": "x%d_%s" % (factor, tag),
                         "label": "x%d %s" % (factor, tag),
                         "factor": factor, "root": path})
    return variants


def member_files(path):
    """The PNGs of a member: the files of the member and of its subfolders.

    The order is the folders (the member itself first, then the subfolders
    by name) and inside a folder the natural order of the names.
    """
    folders = {}
    for dirpath, dirnames, filenames in os.walk(path):
        dirnames.sort()
        rel = os.path.relpath(dirpath, path)
        rel = "" if rel == "." else rel
        for f in filenames:
            if not f.lower().endswith(".png"):
                continue
            folders.setdefault(rel, []).append(f)
    ordered = []
    dirs = []
    for d in sorted(folders):
        dirs.append(d)
        files = sorted(folders[d], key=natural_key)
        for f in files:
            ordered.append((d, f))
    return ordered, dirs


def build_index(variant, group, folder):
    """The list of the members of a group with the frames of every member.

    The member of a pack is a folder with the frames of it, and the picture
    of a group of the art of the maps of the levels is a file: the file of
    the picture is the member, and it holds one frame.
    """
    members = []
    entries = sorted(os.listdir(folder))
    for name in entries:
        path = os.path.join(folder, name)
        if not os.path.isdir(path):
            continue
        ordered, dirs = member_files(path)
        if not ordered:
            continue
        sizes = {}
        broken = 0
        for d, f in ordered:
            s = png_size(os.path.join(path, d, f))
            sizes[(d, f)] = s
            if s[0] == 0 or s[1] == 0:
                broken += 1
        w, h = sizes[ordered[0]]
        gaps = []
        gap_info = []
        for d in dirs:
            nums = []
            for dd, f in ordered:
                if dd != d:
                    continue
                m = FRAME_RE.match(f)
                if m:
                    nums.append(int(m.group(1)))
            if not nums:
                continue
            nums.sort()
            seen = set(nums)
            miss = [n for n in range(nums[-1] + 1) if n not in seen]
            if miss:
                gaps.extend(miss)
                label = (d + ": ") if d else ""
                gap_info.append(label + ", ".join(str(n) for n in miss))
        frames = []
        frame_dirs = []
        for d, f in ordered:
            rel = d + "/" + f if d else f
            parts = [quote(x, safe="") for x in rel.split("/")]
            frames.append("/f/" + quote(variant, safe="") + "/" +
                          quote(group, safe="") + "/" + quote(name, safe="") +
                          "/" + "/".join(parts))
            frame_dirs.append(d)
        members.append({
            "name": name,
            "group": group,
            "frames": frames,
            "frame_dirs": frame_dirs,
            "dirs": [d for d in dirs if d],
            "w": w,
            "h": h,
            "n": len(ordered),
            "mixed_sizes": len(set(sizes.values())) > 1,
            "gaps": gaps,
            "gap_info": gap_info,
            "broken": broken,
            "single": len(ordered) == 1,
            "sizes": sorted("%dx%d" % s for s in set(sizes.values())),
        })

    # The pictures of the group itself: the file of the picture is the
    # member (the art of the maps of the levels: the folder of the level
    # holds the pictures of its primitives).
    for name in entries:
        if not name.lower().endswith(".png"):
            continue
        path = os.path.join(folder, name)
        if not os.path.isfile(path):
            continue
        size = png_size(path)
        frames = ["/f/" + quote(variant, safe="") + "/" +
                  quote(group, safe="") + "/" + quote(name, safe="")]
        members.append({
            "name": name,
            "group": group,
            "frames": frames,
            "frame_dirs": [""],
            "dirs": [],
            "w": size[0],
            "h": size[1],
            "n": 1,
            "mixed_sizes": False,
            "gaps": [],
            "gap_info": [],
            "broken": 1 if size[0] == 0 or size[1] == 0 else 0,
            "single": True,
            "sizes": ["%dx%d" % size],
        })
    return members

MISSING_PAGE = """<!doctype html><meta charset="utf-8">
<title>the pack is not there</title>
<body style="background:#14141a;color:#e8e8ee;font:16px/1.6 sans-serif;padding:2rem">
<h1>The pack is not there</h1>
<p>The folder of the pack <code>%s</code> does not exist.</p>
<p>The pack is not tracked by git: make it in the tree of the port with
<code>bash tools/kyra/run_port.sh pack</code> and the viewer will show it.</p>
</body>
"""


def build_groups(variant, root):
    """The groups of the pack with the members of every group."""
    groups = []
    for g in sorted(os.listdir(root)):
        gp = os.path.join(root, g)
        if not os.path.isdir(gp):
            continue
        members = build_index(variant, g, gp)
        if not members:
            continue
        groups.append({"name": g, "members": members})
    return groups


MOVIE_GROUP = "M007"


def scan_movies(root):
    """The mp4 clips of the M007 card: one member per file, with sound.

    They are not frames of the PNG pack: every member is one mp4 (H.264 with
    AAC in the file of the clip); the page plays it in the modal with the
    native video controls, so the audio goes through the browser.  The list is
    read from the directory of the clean build tree (or the gitea sibling)
    on each request; 296 files are cheap to stat.
    """
    if not root or not os.path.isdir(root):
        return []
    names = []
    try:
        with os.scandir(root) as it:
            for entry in it:
                if entry.is_file() and entry.name.lower().endswith(".mp4"):
                    try:
                        names.append((entry.name, entry.stat().st_size))
                    except OSError:
                        continue
    except OSError:
        return []
    names.sort(key=lambda item: natural_key(item[0]))
    members = []
    for name, size in names:
        members.append({
            "name": name,
            "group": MOVIE_GROUP,
            "movie": True,
            "url": "/m/" + quote(name, safe=""),
            "thumb": "/t/" + quote(name, safe="") + "?v=" + str(size),
            "size": size,
            "n": 0,
            "frames": [],
            "frame_dirs": [],
            "dirs": [],
            "w": 0,
            "h": 0,
            "gaps": [],
            "gap_info": [],
            "broken": 0,
            "mixed_sizes": False,
            "single": False,
            "sizes": [],
        })
    return members


class Index:
    """The index of the packs: it is rebuilt when the pack has changed.

    Every folder of the pack (the pack itself and the folders of the
    upscales) has its own index: the tab of the folder shows its list.
    The art of the maps of the levels is a pack of its own, and it is
    shown in the tabs of the packs beside the pack of the game.
    """

    def __init__(self, root, extra=None):
        self.root = root
        self.sources = [{"id": "pack", "label": "пак игры", "root": root}]
        for item in (extra or []):
            name, _, path = item.partition("=")
            if not name or not path:
                continue
            self.sources.append({"id": name, "label": name, "root": path})
        self.states = {}
        self.built_at = 0.0
        self.build_time = 0.0

    def variants(self):
        """The folders of every pack: the pack itself and the folders of the
        upscales that are next to it.  The art of the maps of the levels is
        the pack of the maps, and the folder of its factor of 4 is next to
        it."""
        out = []
        for source in self.sources:
            for variant in detect_variants(source["root"]):
                if source["id"] == "pack":
                    vid = variant["id"]
                    label = variant["label"]
                else:
                    vid = "%s:%s" % (source["id"], variant["id"])
                    label = "%s x%d" % (source["label"], variant["factor"])
                out.append({"id": vid, "label": label, "factor": variant["factor"],
                            "root": variant["root"], "source": source["id"]})
        return out

    def variant(self, variant_id=None):
        """The variant of the id: the pack itself when the id is unknown."""
        variants = self.variants()
        if variant_id:
            for v in variants:
                if v["id"] == variant_id:
                    return v
        return variants[0] if variants else None

    def refresh(self, variant_id=None, force=False):
        """The index of the variant: it is rebuilt when its tree has changed."""
        variant = self.variant(variant_id)
        root = variant["root"]
        state = self.states.get(variant["id"], {"stamp": None, "groups": []})
        if not os.path.isdir(root):
            # The pack is not there (the pack is not tracked by git, and a
            # clean of the tree takes it away): the viewer says it instead
            # of falling over with a traceback.
            self.states[variant["id"]] = {"stamp": None, "groups": []}
            return []
        stamp = tree_stamp(root)
        if force or stamp != state["stamp"]:
            t0 = time.time()
            groups = build_groups(variant["id"], root)
            state = {"stamp": stamp, "groups": groups}
            self.built_at = time.time()
            self.build_time = time.time() - t0
            sys.stderr.write("viewer: the index of %s is rebuilt: %d groups, %.2f s\n"
                             % (variant["id"], len(groups), self.build_time))
        self.states[variant["id"]] = state
        return state["groups"]


class Handler(BaseHTTPRequestHandler):
    root = "."
    index = None
    page = b""
    page_path = ""
    movies_root = ""
    thumb_root = ""

    def log_message(self, fmt, *args):
        if self.path.startswith("/api/list"):
            return
        sys.stderr.write("viewer: " + (fmt % args) + "\n")

    def send_bytes(self, code, body, ctype, cache="no-cache"):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", cache)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(body)

    def send_video_file(self, path):
        """Send an mp4 with byte ranges: the video element can seek and play
        the AAC track of the file; a browser sends Range for it."""
        try:
            size = os.path.getsize(path)
        except OSError:
            self.send_bytes(404, b"not found", "text/plain")
            return
        start = 0
        end = size - 1
        code = 200
        content_range = ""
        rng = self.headers.get("Range")
        if rng:
            match = re.match(r"^\s*bytes=(\d*)-(\d*)\s*$", rng)
            if not match:
                self.send_response(416)
                self.send_header("Content-Range", "bytes */%d" % size)
                self.send_header("Content-Length", "0")
                self.end_headers()
                return
            first, last = match.group(1), match.group(2)
            if first == "" and last != "":
                suffix = int(last)
                start = max(0, size - suffix)
                end = size - 1
            else:
                start = int(first) if first else 0
                end = int(last) if last else size - 1
                end = min(end, size - 1)
            if start < 0 or start >= size or end < start:
                self.send_response(416)
                self.send_header("Content-Range", "bytes */%d" % size)
                self.send_header("Content-Length", "0")
                self.end_headers()
                return
            code = 206
            content_range = "bytes %d-%d/%d" % (start, end, size)
        length = end - start + 1
        self.send_response(code)
        self.send_header("Content-Type", "video/mp4")
        self.send_header("Accept-Ranges", "bytes")
        self.send_header("Content-Length", str(length))
        self.send_header("Cache-Control", "public, max-age=3600")
        if content_range:
            self.send_header("Content-Range", content_range)
        self.end_headers()
        if self.command == "HEAD":
            return
        remaining = length
        try:
            with open(path, "rb") as f:
                f.seek(start)
                while remaining > 0:
                    chunk = f.read(min(65536, remaining))
                    if not chunk:
                        break
                    self.wfile.write(chunk)
                    remaining -= len(chunk)
        except (BrokenPipeError, ConnectionResetError, OSError):
            pass

    def send_thumb_file(self, path):
        """The first frame of the mp4 as a JPEG for the preview card and the
        poster of the video.  ffmpeg extracts one frame into the per-uid
        thumbnail cache of /tmp on the first request; the cache key carries
        the size and mtime of the clip so a rebuilt clip is never stale."""
        if not self.thumb_root:
            self.send_bytes(404, b"not found", "text/plain")
            return
        try:
            st = os.stat(path)
            os.makedirs(self.thumb_root, exist_ok=True)
            key = "%s|%d|%d" % (os.path.basename(path), st.st_size, st.st_mtime_ns)
            digest = hashlib.sha256(key.encode("utf-8")).hexdigest()[:24]
            cache = os.path.join(self.thumb_root, digest + ".jpg")
        except OSError:
            self.send_bytes(404, b"not found", "text/plain")
            return
        if not os.path.isfile(cache):
            ffmpeg = shutil.which("ffmpeg")
            if not ffmpeg:
                self.send_bytes(404, b"not found", "text/plain")
                return
            cmd = [ffmpeg, "-hide_banner", "-loglevel", "error", "-threads", "1",
                   "-ss", "0", "-i", path, "-frames:v", "1",
                   "-vf", "scale=320:-2:flags=lanczos", "-q:v", "3",
                   "-f", "image2pipe", "-vcodec", "mjpeg", "pipe:1"]
            try:
                res = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                     timeout=20)
            except (OSError, subprocess.TimeoutExpired) as e:
                sys.stderr.write("viewer: thumb %s failed: %s\n"
                                 % (os.path.basename(path), e))
                self.send_bytes(404, b"not found", "text/plain")
                return
            if res.returncode != 0 or not res.stdout or not res.stdout.startswith(b"\xff\xd8"):
                sys.stderr.write("viewer: thumb %s failed: ffmpeg rc %d\n"
                                 % (os.path.basename(path), res.returncode))
                self.send_bytes(404, b"not found", "text/plain")
                return
            try:
                tmp = ""
                with tempfile.NamedTemporaryFile(delete=False, dir=self.thumb_root,
                                                 prefix=".thumb-") as tf:
                    tf.write(res.stdout)
                    tmp = tf.name
                os.replace(tmp, cache)
            except OSError:
                if tmp:
                    try:
                        os.unlink(tmp)
                    except OSError:
                        pass
                self.send_bytes(404, b"not found", "text/plain")
                return
        try:
            with open(cache, "rb") as f:
                body = f.read()
        except OSError:
            self.send_bytes(404, b"not found", "text/plain")
            return
        self.send_bytes(200, body, "image/jpeg", "public, max-age=3600")

    def do_HEAD(self):
        self.do_GET()

    def do_GET(self):
        parsed = urlparse(self.path)
        path = unquote(parsed.path)
        if path == "/":
            if not os.path.isdir(self.root):
                body = (MISSING_PAGE % self.root).encode("utf-8")
                self.send_bytes(503, body, "text/html; charset=utf-8")
                return
            body = self.page
            try:
                with open(self.page_path, "rb") as f:
                    body = f.read()
            except OSError:
                pass
            self.send_bytes(200, body, "text/html; charset=utf-8")
            return
        if path == "/api/list":
            query = parse_qs(parsed.query)
            force = query.get("force", ["0"])[0] in ("1", "yes", "true")
            wanted = query.get("variant", [None])[0]
            groups = self.index.refresh(wanted, force)
            if not os.path.isdir(self.root):
                body = json.dumps({"groups": [], "variants": [], "error":
                                   "the pack is not there: " + self.root},
                                  separators=(",", ":")).encode("utf-8")
                self.send_bytes(503, body, "application/json")
                return
            active = self.index.variant(wanted)["id"]
            variants = []
            for v in self.index.variants():
                if v["id"] == active:
                    pictures = sum(m["n"] for g in groups for m in g["members"])
                else:
                    pictures = count_pictures(v["root"])
                variants.append({"id": v["id"], "label": v["label"],
                                 "factor": v["factor"], "pictures": pictures,
                                 "root": v["root"]})
            movie_members = scan_movies(self.movies_root)
            if movie_members:
                groups = list(groups) + [{"name": MOVIE_GROUP, "kind": "movies",
                                         "members": movie_members}]
            body = json.dumps({"groups": groups, "variants": variants,
                               "variant": active, "built_at": self.index.built_at},
                              separators=(",", ":")).encode("utf-8")
            self.send_bytes(200, body, "application/json")
            return
        if path.startswith("/m/"):
            name = unquote(path[3:])
            if (not name or "/" in name or "\\" in name or name != os.path.basename(name)
                    or not name.lower().endswith(".mp4")):
                self.send_bytes(404, b"not found", "text/plain")
                return
            root = os.path.abspath(self.movies_root) if self.movies_root else ""
            if not root or not os.path.isdir(root):
                self.send_bytes(404, b"not found", "text/plain")
                return
            full = os.path.abspath(os.path.join(root, name))
            if not full.startswith(root + os.sep) or not os.path.isfile(full):
                self.send_bytes(404, b"not found", "text/plain")
                return
            self.send_video_file(full)
            return
        if path.startswith("/t/"):
            name = unquote(path[3:])
            if (not name or "/" in name or "\\" in name or name != os.path.basename(name)
                    or not name.lower().endswith(".mp4")):
                self.send_bytes(404, b"not found", "text/plain")
                return
            root = os.path.abspath(self.movies_root) if self.movies_root else ""
            if not root or not os.path.isdir(root):
                self.send_bytes(404, b"not found", "text/plain")
                return
            full = os.path.abspath(os.path.join(root, name))
            if not full.startswith(root + os.sep) or not os.path.isfile(full):
                self.send_bytes(404, b"not found", "text/plain")
                return
            self.send_thumb_file(full)
            return
        if path.startswith("/f/"):
            parts = path[3:].split("/")
            if len(parts) < 3:
                self.send_bytes(404, b"not found", "text/plain")
                return
            # the first part is the folder of the pack when it is a known
            # one (the tab of the page says it), the pack itself otherwise
            variant = self.index.variant(None)
            if parts[0] in [v["id"] for v in self.index.variants()]:
                variant = self.index.variant(parts[0])
                parts = parts[1:]
                # The member of a pack is a folder with the frames of it, and
                # the member of a group of the art of the maps of the levels
                # is the file of the picture itself: the folder of the level
                # and the file of it are enough.
                if len(parts) < 2:
                    self.send_bytes(404, b"not found", "text/plain")
                    return
            group, member = parts[0], parts[1]
            root = variant["root"]
            full = os.path.join(root, group, member, *parts[2:])
            if not os.path.abspath(full).startswith(root + os.sep):
                self.send_bytes(403, b"forbidden", "text/plain")
                return
            try:
                with open(full, "rb") as f:
                    body = f.read()
            except OSError:
                self.send_bytes(404, b"not found", "text/plain")
                return
            self.send_bytes(200, body, "image/png", "public, max-age=3600")
            return
        self.send_bytes(404, b"not found", "text/plain")


def main():
    # The defaults are the pack and the map art of the build tree this file
    # lives in: tools/graphics/wsa-viewer/server.py -> the root is up three
    # directories.  There is no hardcoded path of a kit or an old build.
    tree = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../.."))
    default_root = os.path.join(tree, "game/graphics/png")
    maps = os.path.join(tree, "game/graphics/maps_x4")
    default_extra = ["карты=" + maps] if os.path.isdir(maps) else []
    default_movies = os.path.join(tree, "AssetsImproved/movies-v6-x4")
    if not os.path.isdir(default_movies):
        sibling = os.path.normpath(os.path.join(tree, "..", "gitea",
                                               "AssetsImproved/movies-v6-x4"))
        if os.path.isdir(sibling):
            default_movies = sibling
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--root", default=default_root,
                    help="the folder of the groups (WSA, CPS, SHP); the pack of this build by default")
    ap.add_argument("--extra", action="append", default=default_extra,
                    help="another pack to show beside the pack of the game "
                         "(the name of the pack and the folder of it, "
                         "the name of the tab and the folder with the equal sign)")
    ap.add_argument("--movies", default=default_movies,
                    help="the folder of the M007 mp4 clips with sound; "
                         "<tree>/AssetsImproved/movies-v6-x4, else the gitea sibling, by default")
    default_thumbs = os.environ.get("LOL_VIEWER_THUMBS") or os.path.join(
        tempfile.gettempdir(), "wsa-viewer-thumbs.%d" % os.getuid())
    ap.add_argument("--thumbs", default=default_thumbs,
                    help="the per-uid cache folder of the first-frame JPEGs (/tmp/wsa-viewer-thumbs.<uid>)")
    ap.add_argument("--port", type=int, default=8123)
    ap.add_argument("--host", default="0.0.0.0")
    ap.add_argument("--page", default=os.path.join(os.path.dirname(os.path.abspath(__file__)), "index.html"))
    args = ap.parse_args()

    root = os.path.abspath(os.path.expanduser(args.root))
    if not os.path.isdir(root):
        sys.exit("no such folder: " + root)

    with open(args.page, "rb") as f:
        page = f.read()

    index = Index(root, args.extra)
    groups = index.refresh(force=True)

    Handler.root = root
    Handler.index = index
    Handler.page = page
    Handler.page_path = os.path.abspath(args.page)
    Handler.movies_root = os.path.abspath(os.path.expanduser(args.movies)) if args.movies else ""
    Handler.thumb_root = os.path.abspath(os.path.expanduser(args.thumbs)) if args.thumbs else ""
    movie_members = scan_movies(Handler.movies_root)

    server = ThreadingHTTPServer((args.host, args.port), Handler)
    for g in groups:
        frames = sum(m["n"] for m in g["members"])
        sys.stderr.write("viewer: %s: %d members, %d frames\n" % (g["name"], len(g["members"]), frames))
    if movie_members:
        sys.stderr.write("viewer: %s: %d mp4 clips with sound, %s\n"
                         % (MOVIE_GROUP, len(movie_members), Handler.movies_root))
        sys.stderr.write("viewer: thumbnails: %s (ffmpeg %s)\n"
                         % (Handler.thumb_root, shutil.which("ffmpeg") or "absent"))
    else:
        sys.stderr.write("viewer: %s: no mp4 clips at %s\n"
                         % (MOVIE_GROUP, Handler.movies_root))
    for v in index.variants():
        sys.stderr.write("viewer: the folder %s: %s\n" % (v["id"], v["root"]))
    sys.stderr.write("viewer: http://%s:%d/\n" % (args.host, args.port))
    server.serve_forever()


if __name__ == "__main__":
    main()
