# GFX viewing server — transfer to the kit toolset

**To:** Kven, who maintains the toolset of the `vaskes/LOL` kit.
**From:** Mavis (primary). Don't touch the viewer code — it's written, tested, and alive.
**Boundaries:** commits and `git push` are yours. I don't write to the kit repository, I don't rewrite the viewer files: transfer them as is, fix two hardcoded paths, and run it.

---

## 1. What this is

HTTP server for viewing the unpacked graphics of the kit (`game/graphics/png`): groups `WSA` / `CPS` / `SHP`, member — animation, frame — PNG.

What it can do:
- tabs by group, grid of cards, each card plays the member's animation;
- modal window: frame-by-frame viewing (frame strip, play/pause, fps, zoom);
- **live index**: on every list request, the signature of the directory tree is computed (names, sizes, mtime; blake2b) and the index is rebuilt if the corpus changed — after rebuilding the pack, the server doesn't need to be restarted;
- suspicious flags: skipped frames (gaps in numbering), differing frame sizes, broken frames; "suspicious only" filter;
- "Warm up frames" and "Refresh" buttons;
- Python 3 standard library only, no pip dependencies (tested on 3.14.4).

Nothing is cached on disk; PNGs are served as is (`Cache-Control: public, max-age=3600`).

**Upscale folders.**  Next to the pack are folders of enlarged images: the folder name is the pack name plus a multiplier (`png_x2`, `png_x4`, `png_x8`).  The viewer finds them itself and shows them as tabs in the "folder:" row (`original | x2 | x4 | x8`, the counter shows how many PNGs are in each).  A tab switches the **working folder**: the member list and the frames themselves are taken from it.  Each folder has its own index, which rebuilds itself when the folder changes, so an upscale folder can be filled on the fly while the tab refreshes.

The code is original, not derived from someone else's repository — no entry in `tools/graphics/PROVENANCE.md` is needed.

---

## 2. Where to get it

Host `llmhost1` (`85.136.112.144`), user `vaskes`, directory `/home/vaskes/wsa-viewer/`:

| file | size | what it is |
|---|---|---|
| `server.py` | 10 006 B / 299 lines | HTTP server: index, PNG serving |
| `index.html` | 17 756 B / 421 lines | page: three tabs, list polling every 2 s |
| `start.sh` | 511 B / 12 lines | start in background, pid in `viewer.pid`, log in `viewer.log` |
| `stop.sh` | 112 B / 2 lines | stop |
| `viewer.log` | ~43 MB | working request log — **do not take** |
| `viewer.pid` | 6 B | working pid — **do not take** |

Copying:

```sh
# from llmhost1 (via ssh)
mkdir -p tools/graphics/wsa-viewer
cp /home/vaskes/wsa-viewer/server.py /home/vaskes/wsa-viewer/index.html \
   /home/vaskes/wsa-viewer/start.sh /home/vaskes/wsa-viewer/stop.sh \
   tools/graphics/wsa-viewer/

# from another machine (rsync)
rsync -av --exclude viewer.log --exclude viewer.pid \
  vaskes@85.136.112.144:/home/vaskes/wsa-viewer/ tools/graphics/wsa-viewer/
```

The viewer is currently **alive**: pid 32073, `python3 /home/vaskes/wsa-viewer/server.py --root /home/vaskes/loltest/LOL/game/graphics/png --port 8123 --host 0.0.0.0`, URL `http://192.168.10.6:8123/`. You can look at it directly from there (or take a screenshot) before moving it.

---

## 3. Where to put it in the kit

`tools/graphics/wsa-viewer/` — next to `build_pack.py`, `check_graphics.py`, and the rest of the graphics tooling.

- kit: `/home/vaskes/loltest/LOL`, branch `main`, origin `https://github.com/vaskes/LOL.git`, HEAD at the time of handover `3aa829c`;
- the commit includes 4 files + this README;
- do **not commit** `viewer.log` and `viewer.pid`: they are not in the kit's `.gitignore` — add `viewer.log` and `viewer.pid` (or write the log to `/tmp`);
- the `game/graphics/png` directory is not part of the repository (`.gitignore` line 3: `/game`) — it appears after running `extract_graphics.py`; on a machine without the game data the server will start but will show zero groups.

---

## 4. What to fix when moving it

The code works as is, except for hardcoded paths in the shell scripts (the edits are yours, I didn't touch the code):

1. `start.sh` line 3: `DIR=/home/vaskes/wsa-viewer` → a path inside the kit. Better to compute it from the script's location: `DIR=$(cd "$(dirname "$0")" && pwd)`.
2. `start.sh` line 4: `ROOT=/home/vaskes/loltest/LOL/game/graphics/png` → in the kit the path is the same relative one: `game/graphics/png` from the kit root, i.e. `ROOT=$(cd "$DIR/../../.." && pwd)/game/graphics/png`.
3. `stop.sh` line 2: `pkill -f "wsa-viewer/server.py"` → the pattern must match the new path, otherwise stopping won't work. Option: `pkill -f "server.py --root"`. With the layout from §3 (`tools/graphics/wsa-viewer/`) the pattern remains working — the directory name is preserved; if you rename the directory, fix the pattern in both scripts (`start.sh` looks up the pid with the same `pgrep -f`).
4. Log: `>> "$DIR/viewer.log"` — unbounded growth (I accumulated 43 MB in a day). Write to `/tmp/wsa-viewer.log`.
5. Port: default 8123, `./start.sh 8130` — a different one. On llmhost1 port 8123 is already taken by the viewer.
6. Host: `--host 0.0.0.0` — the server has no authentication and no IP restriction. Fine in the lab; don't expose it externally (then use `--host 127.0.0.1` plus `ssh -L`).
7. `index.html` doesn't need editing: the server serves it from the script's directory (`--page` defaults to `index.html` next to `server.py`), the file is self-contained, with no external CDNs or dependencies.

---

## 5. Starting and stopping

```sh
cd tools/graphics/wsa-viewer
./start.sh              # or ./start.sh 8130 — a different port
# expected output: viewer: http://<ip>:8123/ pid=<pid>
./stop.sh
```

`start.sh` stops the previous instance itself (`pkill` at the beginning), starts the server in the background (`setsid --fork`), writes the pid to `viewer.pid`, and the log to `viewer.log`.

---

## 6. Verification (acceptance)

```sh
# 1. the port is listening
ss -ltn | grep 8123

# 2. API: groups and counters
curl -s 'http://127.0.0.1:8123/api/list' | python3 -c 'import json,sys; d=json.load(sys.stdin); print([(g["name"], len(g["members"]), sum(m["n"] for m in g["members"])) for g in d["groups"]])'

# 3. the page is served
curl -s -o /dev/null -w '%{http_code} %{size_download}\n' http://127.0.0.1:8123/     # expected 200 17756

# 4. frame is served
curl -s -o /dev/null -w '%{http_code}\n' 'http://127.0.0.1:8123/f/CPS/AK%27SHEL.CPS/frame_000.png'
```

Expected numbers on the current corpus (12.12.2026): CPS — 135 members / 136 frames, SHP — 90 / 4104, WSA — 296 / ~6300. The corpus is live, numbers change.

In the browser: `http://192.168.10.6:8123/` — WSA / CPS / SHP tabs.

Rebuilding the index: add or delete any PNG in `game/graphics/png/WSA` → the log will show `viewer: the index is rebuilt: 3 groups, 0.06 s`, the list on the page updates itself (polling every 2 s), no restart needed.

---

## 7. API (for scripts)

| route | what it does |
|---|---|
| `GET /` | page `index.html` |
| `GET /api/list` | JSON: groups → members → frames and metadata (`w`, `h`, `n`, `gaps`, `gap_info`, `broken`, `mixed_sizes`, `sizes`) |
| `GET /api/list?variant=x2` | same thing, but the list and frames come from the `x2` upscale folder; the response also includes `variants` (list of all folders: `id`, `label`, `factor`, `pictures`, `root`) and `variant` (active folder) |
| `GET /api/list?force=1` | force rebuild the index |
| `GET /f/<group>/<member>/<path to PNG>` | the PNG itself from the pack; escaping outside `--root` is blocked (403) |
| `GET /f/<folder>/<group>/<member>/<path to PNG>` | the same PNG from the upscale folder (`x2`, `x4`, `x8`); escaping outside this folder is blocked (403) |

---

## 8. Known pitfalls

- `viewer.log` grows without limit (43 MB per day) — rename it or write to `/tmp`;
- the index is rebuilt entirely on every tree change: for ~10k frames this is 0.06 s, on a very large corpus it will be noticeable;
- member names with an apostrophe are URL-encoded (`AK%27SHEL.CPS`) — path parsing needs `unquote`;
- there is no authorization: anyone who sees the port can read the entire PNG directory;
- the PNG corpus is not in the repository: the server is only the eye, without `game/graphics/png` the list is empty;
- frames are served from disk on demand: many parallel requests = many reads, there is no server-side cache.

---

## 9. Report

Return: the path in the kit, the commit sha, the output of the checks from §6 and a screenshot of the WSA tab. Push and commit are yours.


---

## 10. Upscale folders (SeedVR2)

Folders of enlarged pictures sit **next to the pack** and are named by multiplier:

| folder | what's in it |
|---|---|
| `game/graphics/png` | original (port pack, 18 198 PNG) |
| `game/graphics/png_x2` | ×2 (SeedVR2) |
| `game/graphics/png_x4` | ×4 (ESRGAN 4x-PocketMonsters-Alpha; earlier ×2, then another ×2) |
| `game/graphics/png_x8` | ×8 (×2 → ×4 → ×8) |

The internal structure is the same as the pack (`CPS/`, `SHP/`, `WSA/`, member → frames), so
switching tabs changes only the frame source, not the structure.

Made with the `AssetsImprovementPipelines/ComfyUI/SeedVR2/` pipeline (three passes of 2, no
math before the model, the operator's default workflow):

```sh
# three steps: 2, 2, 2
python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/upscale_gfx.py \
    --path=game/graphics/png --upscale_factor=2 --output=game/graphics/png_x2
python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/upscale_gfx.py \
    --path=game/graphics/png_x2 --upscale_factor=2 --output=game/graphics/png_x4
python3 AssetsImprovementPipelines/ComfyUI/SeedVR2/upscale_gfx.py \
    --path=game/graphics/png_x4 --upscale_factor=2 --output=game/graphics/png_x8
```

The folders are not in the repository (lots of images), the server finds them itself and shows
them as tabs; it does not show an empty folder — the tab appears when the folder
appears.

Benchmark on the kit (ComfyUI 0.48.0, RTX 5080, DiT 7B fp16): one CPS image
(320×200) — 10 s for ×2, 8 s for ×4, 13.5 s for ×8.

