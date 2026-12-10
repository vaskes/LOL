# W42.3 — The rebuild of the port makes the pack of the scenes

*10.12.2026*

## 1. The complaint

The operator rebuilt the tree of the port with the script of the kit
(`build.sh`, which calls `tools/build_from_iso.sh`) and the result was
the pack of the colours of 04.12: the times of the files were new, the
bytes were the old ones.  The colours of the pictures were broken (the
palette of the screen of the fallback), the background of the scene was
not applied to the sequence of the PNGs of a movie, and the pictures were
cropped.

## 2. The cause

The pipeline of the assets baked the pack with the keys of the **census of
the draws** alone:

* step 7 of `tools/build_from_iso.sh` measures the palette of the screen
  at the moment of every draw of a member (`docs/port/census`);
* step 8 calls `tools/build_port_assets.py`, which bakes the pack with
  the keys of that census (`--keys docs/port/census/palette-keys.tsv`
  and `--palette-dir docs/port/census/palettes`).

The census of the scenes (the palette of every scene of the game and the
key of the palette of every member of the pack, `tools/graphics/scene_census.py`)
was never called by the pipeline: it was a tool of the wave W42.2 that
was run by hand.  So the rebuild made the same pack again, byte for byte
(the manifest of the pack of the tree of the operator was the manifest of
the pack of 04.12, and the key of `ACCEPT.WSA` was the fallback
`pub568`).

## 3. The fix

The census of the scenes is now a step of the pipeline, and it runs
**before** the pack is baked:

* the listings of the scripts (the disassembler `tools/script_disasm.py`,
  all sixty scripts of the game) go into `docs/port/census/scenes/asm`;
* `tools/graphics/scene_census.py` reads them, the data of the
  cinematics (`port/data/tim.json`), the index of the graphics and the
  maps of the levels, the census of the draws and the corpus of the game
  (the pack is not made yet, so the members of the pack are the members
  of the corpus), and writes
  * `docs/port/census/scenes/palette-keys.tsv` — the key of the palette
    of every member (its own palette, then the scene of the script, then
    the measurement of the census, then the fallback);
  * `docs/port/census/scenes/animations.tsv` — the movie, the place of
    it, the time between its frames and the sounds that play with it;
  * the palettes of the scenes into `docs/port/census/palettes`, next to
    the palettes of the census of the draws;
* the pack is baked with the keys of the scenes and with the palettes of
  both censuses.

The order of the steps of `tools/build_port_assets.py` follows: the
cinematics, the index of the graphics, the maps of the levels, the
listings of the scripts, the census of the scenes, the pack of the
colours, the rest of the tables.

## 4. A defect of the wave W42.2 found on the way

The palettes of the scenes of the wave W42.2 were **cut in half**: the
first 384 bytes of the palette of the background and 384 zero bytes.  The
palette of the screen of the game has 256 entries, and the file of the
background (a CPS) carries all of them (the header of the file: the size
of the palette is 768 bytes).  The upper half of the palette was black,
and the pictures that use a colour of it were black too: the first frame
of `ACCEPT.WSA` had **21 black pixels** on the gold of the temple of
the sun.  The census of the scenes takes the whole palette of the file
now, and the pack of the tree of the port has no black pixel of the
scenes any more.

## 5. The metadata of the movies

The frames of a movie of the pack are a sequence of the PNGs, and the
sequence is not a video yet: the time between the frames and the sound
that plays with them are in the scripts of the game.  The new tool
`tools/graphics/wsa_metadata.py` writes one JSON file per movie of the
pack into `game/graphics/wsa`:

```
{
 "member": "ACCEPT.WSA",
 "frames": 12,
 "width": 176,
 "height": 96,
 "folder": "WSA/ACCEPT.WSA",
 "tick_ms": 16,
 "frame_delay_ticks": 10,
 "duration_ms": 1920,
 "scenes": [
  {"script": "LEVEL8.INF.asm", "background": "PEDESTAL.CPS",
   "palette": "scn.PEDESTAL.CPS", "x": 112, "y": 24,
   "frame_delay_ticks": 10, "duration_ms": 160,
   "tracks": [118], "parts": []}
 ],
 "sounds": [
  {"track": 118, "name": "ACCEPT2", "file": "sfx/voc.pak/ACCEPT2.wav",
   "duration_ms": 1611, "source": "script"}
 ]
}
```

* the number of the frames and the size of them: the pack of the colours;
* the time between the frames: the number of the ticks of the game that
  the script names (`olol_initAnimStruct`), a tick is a sixtieth of a
  second (the engine: `_tickLength`);
* the sounds: the sounds of the sound tracks only (the music of the game
  is not a sound effect and is not in the metadata).  The number of the
  sound is the number of the track of the table of the sounds of the
  game (`kLoLIngameSfxIndex`), the table of the game names the file of
  every track (`kLoLIngameSfxFiles`, the static resource of the engine)
  and the scripts name the file of a track again
  (`olol_assignCustomSfx`).  The time of the sound is the time of the
  WAV file of the pack of the sound.

296 movies, 118 sounds.  The time between the frames is in the scripts of
the game (146 movies) or in the engine (the movies of the cinematics: the
command that opens a movie of a TIM gives it ten ticks, 69 movies).  The
81 movies that the engine plays by itself (the pictures of the interface,
the shapes of the levels) have no time in the scripts: their JSON says so
("delay_source": null).

## 6. The gates

* the criterion of the palettes of the pack: 10 550 pictures, 0 problems;
* the corpus of the WSA: 296 members compared with the pack, the alpha
  differs in 0, the colour in 0, the index in 0 (the five members whose
  picture is not the picture of 1994 are the detail of the wave W41,
  the same as before);
* the criterion of the cinematics: ok;
* the finale: ALL PASSED;
* the criterion of the wave W24: ok;
* the two paths of the acceptance: 192 000 pixels, 0 differences (the
  two lines about the fades are the property of the pack of 04.12 too);
* the tree of the operator: the rebuild of the tree with the script of
  the kit makes the pack of the tree of the port byte for byte (the
  digest of the manifest of the pack of the two trees is the same one:
  136f4d690354df2005ba728e5070b3d6fcb75ace339a9629cb0ed23fe3a221bd),
  and the criterion of the palettes of the pack: 10 550 pictures, 0
  problems;
* the pipeline from a clean tree: the pack of the clean tree is the pack
  of the tree, byte for byte.

## 7. The tree of the operator

The code is in the kit (GitHub), the data of the census of the scenes is
in the tree of the port (Gitea).  The operator rebuilds the tree with
the script of the kit; the pack of the colours is baked with the keys of
the scenes now, and the metadata of the movies is written with it.
