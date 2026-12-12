# DEMOS-ANALYSIS-2026-12-12 — three demo archives vs the production build

Date: 2026-12-12. Sources (operator-supplied, in `artifact/demos/` on the stand):
`lands1ftp.zip` (11,015,982 B), `loldemo-cd.zip` (25,767,274 B), `loredemo.zip` (1,373,907 B).
Production reference: `extracted/manifest.json` (2,375 records; the 30 TLK records
expanded into their 4,912 voice members for the name/sha index: 6,336 names,
5,186 distinct block digests). Inventory rows: 1,486 — **1,363 identical, 46 variant,
77 absent** (`demo-inventory.tsv` next to this file; classes counted per block,
byte-for-byte sha256 against EVERY production copy of the name, per the
cross-edition rule).

## 1. loredemo.zip — the official pre-release demo of 1993-07-14

`loredemo.exe` (1,374,084 B) is a ZIP self-extractor: `README.TXT` (1,527 B — "self-running
demo", "will be available in August 1993", preorder phone 800-874-4607), `SETUP.EXE`
96,704 B (1993-07-02), `GENERAL.PAK` **1,847,363 B (1993-07-14 17:23)**, `LANDS.EXE`
120,960 B (1993-07-14 19:24), `LANDS.CFG` 10 B, `SETUPENG.DIP` 3,478 B.

GENERAL.PAK holds 43 members: **7 identical to production, 13 variants, 23 members that
exist nowhere in production** (the whole container differs from every retail copy):

| class | members |
|---|---|
| movies | SCENE2.WSA 363,144 B / SCENE3.WSA 244,875 B / SCENE4.WSA 250,117 B / SCENE5.WSA 351,839 B |
| backgrounds | SCENE1.CPS 29,217 / SCENE2.CPS 27,005 / SCENE3.CPS 17,402 / SCENE4.CPS 28,095 / SCENE5.CPS 27,283 |
| ad screens | ADTEXT.CPS 7,253 / ADTEXT2.CPS 1,677 |
| font | GOLDFONT.COL 768 (6-bit, 48 nonzero) / GOLDFONT.FNT 1,928 |
| music | LOREDEMO.XMI 7,672 / LOREDEMO.C55 7,612 / LOREDEMO.ADL 10,184 (same FORM wrapper as retail LORE01A) |
| voices | TCLAP1/2/4/5.VOC 21,801/29,581/27,161/25,521, BEEORC2.VOC 72,559, BOLT.VOC 18,661, WOKMISC1.VOC 4,066 |

Variants (same name, different bytes, pre-retail builds): ALGDIG/MT32MPU/PCSPKR/SBDIG/
SBPDIG/TANDYDIG .ADV + ALFX.DRV (audio drivers), FONT9P.FNT, LOLSYSEX.XMI, and 4 voices
(SCOTIA9, BOLT2, CDAMAGE1, MWHOA1). Identical members: LOLSYSEX.C55, WOKOUT1, MSTDOOM2,
LORAGASP, RATWOK, SWING1, BLUDYELL (.VOC — BLUDYELL matches a production block that
ships under another name).

**The demo LANDS.EXE carries no data section** (the suspicion about sprites inside the
exe is answered from measurements): entropy of all 30 4-KB blocks ≤ 7.4 (0 high-entropy
blocks), the tail blocks are 2.96 and zero padding; the two `FORM` signatures sit inside
the initialized data segment (offsets 65,653 / 70,690), member names appear only as the
string table from 109,690. The retail LANDS.EXE profiles the same way. All demo content
lives in GENERAL.PAK.

The demo exe references 9 driver files that exist in NO archive (demo's own or production):
ADLIB.ADV, ADLIBG.ADV, PASDIG.ADV, PASFM.ADV, PCSOUND.DRV, SBFM.ADV, SBP1FM.ADV,
SBP2FM.ADV, TANDY.ADV — the July-1993 driver matrix (Pro Audio Spectrum, SB-OPL, Tandy,
Adlib-Gold) that retail dropped. The cd-demo/production exes keep the same 9 dead names.

### The 1993 WSA variant — measured format fact

The SCENE movies parse as WSA v2 (numFrames/xAdd/yAdd/width/height/deltaBuf/flags,
frame_data_base 354 for SCENE2) and the standard two-stage pipeline
(`decode_frame4` outer LCW → `decode_frame_delta` command walk) reproduces every frame;
but the July-1993 semantics differ from the retail table:

* `numFrames=83` (SCENE2) yields **84 frames** — the offset table holds
  (fdo−18)/4 = 84 start offsets (base frame + 83 chained frames), i.e. one more
  than the retail tool reads (`range(num_frames)`).
* `flags=0` means COPY in the retail tool (no_xor = not(flags&2)) — on the 1993 files
  copy-mode chains produce acid noise in every moving zone; the **deltas are cumulative
  XOR over the base frame** (`no_xor=False` for every frame). Verified by vision
  (12 frames): XOR chains decode clean animated sequences (monster entrances, lightning
  fades, damage numbers, alternating subtitles), copy mode decodes only frame 0.
* The movies carry no palette (flags&1 clear): they play over their own SCENE.CPS
  picture, whose embedded 768-byte palette is the right one for the frames
  (vision-verified; the frame0 indices are NOT the CPS indices — the base frame is a
  full picture of the animated state, not the static background).

Content of the four movies (vision pass over `montage_1993_xor.png`): a pre-retail
**spell-showcase demo** over the game HUD (spellbook lines Spark/Heal/Freeze/Fireball/
Hand of Fate/Mist of Doom/Lightning, active spell in red) with subtitles
"Quick, summon the swarm!" (SCENE2, orc appears in a mossy grove),
"Let them face the Mist of Doom!" (SCENE4, serpent + greenskin in a stone niche),
"Eat Lightning foul beast!" (SCENE5, blue monster closes on the camera in a skeleton
corridor, portrait damage numbers 48/39/52), and one **cutscene** (SCENE3, 320x171,
107+1 frames: a king's deathbed with lightning arcs, a standing bear-man; subtitles
"ALL ATTEMPTS TO SAVE THE KING HAVE FAILED." then "SCOTIA MUST BE FOUND AND DESTROYED!").

The five SCENE.CPS (vision pass over `montage_1993_screens.png`): an early **title
screen** (golden "LANDS OF LORE / THE THRONE OF CHAOS" over a grey castle), three HUD
scene screens (spell scrolls "Spark/Heal/Freeze" and the 7-spell version), and the
cutscene still. ADTEXT.CPS is the summer-1993 advert ("over 20 megabytes of digital
sound", "Over 80 fully animated dramatic scenes!", "AVAILABLE SUMMER 1993", preorder
phone); ADTEXT2.CPS is the blue Westwood logo screen.

The movies' frame0 + the four subtitle texts match ADTEXT's claim of "80 fully animated
scenes": these four movies are demo-era material that the October-1993 retail never
shipped; no byte of them exists under any name in production (all 23 members are absent
by digest, not only by name).

## 2. loldemo-cd.zip — the interactive CD demo, January 1994

56 files (`CD.ROM/LOL_CD` + DOSBox scripts from dosgamesarchive; the README: "One of the
finest CD-ROM game demos available", abandonware-magazines download 4168). LANDS.EXE
357,305 B and MAIN.EXE 356,480 B are "V DEMO 1.0" ("To run demo, please run lands.exe";
the engine string: "This demo contains the first 4 levels of Lands Of Lore - CD").

Member level: **1,352 of 1,366 member blocks are byte-identical to production** (all
6 demo TLKs expand to 695 voice members, every one matching a production copy; the
6 TLK containers themselves differ as files — different member rosters cut for the
demo; 35 PAK containers parsed). 14 member variants, nothing new at member level.
File level: ENG/FRE/GER.LM and VICTOR2.TIM are byte-identical to production;
FILEDATA.FDT, LANDS.EXE, MAIN.EXE are variants; README.TXT (168 B) is the only
content file absent from production. The variants:

| member | where |
|---|---|
| CAVE1.SHP 54,873 B | source/data/cave1.pak |
| LEVEL4.INF 5,588 / LEVEL05.ENG 116 | l04.pak / l05.pak |
| LANDS.ENG 10,392 / LANDS.FRE 12,027 / LANDS.GER 11,921 | startup.pak (demo strings) |
| LORE01A-D, LORE02A, LORE03A/B, LORE04A .ADL (8) | music.pak — the pre-patch arrangements |
| FILEDATA.FDT 17,052 (file, not member) | source/data/filedata.fdt |

The demo engines are OLDER than production (production MAIN.EXE is "V CD1.02 D",
356,928 B) — the demo carries no engine content that production lacks.
The absent rows for the 36 demo containers are whole-file artifacts (demo containers
ship as different files from retail containers by construction); the members were the
subject and they are identical.

## 3. lands1ftp.zip — the 1997 Westwood FTP preview pack

Mirror zip 2020, entries dated 1997-10-27; all nine `*.exe` inside are ZIP self-extractors.

* `previews/audio` — 5 WAV, **8-bit 22,050 Hz mono**: chas228m CHASE 236.3 s,
  keep228m KEEP1A 170.9 s, swam228m SWAMP 179.0 s, lol1theme THEME1A 214.3 s,
  theswamp 20.4 s cut. `songlist.txt` names them "song one…four" of the CD score and
  lists 9 further files (the 20 s cuts and the .au variants) that are NOT in this
  archive. These are **digital recordings of the CD-version score tracks**; production
  carries no digital music at all (manifest classes ADL/C55/XMI/PCS only, no member
  named CHASE/THEME1A, the strings appear nowhere in main.exe). Unique audio content
  vs production — the only digital masters of the score the port holds.
* `previews/scrnshot/ll1shots.exe` → 11 promo GIF 320x200 (1995-05-16): BIGKING, BLOOD,
  BRIDGE, CLOSEUP, DARKCOM, DARKHOLE, LANTERN, PIGPAL, SCOTIA2, SHATTER, SWARM.
  Promo screenshots, unique files, not members.
* `updates/` — the official patches: lolsound (SETUP.EXE 105,184 variant, SETUPENG.DIP
  variant, LOLWAVE.DAT/BAT, README.TXT), lolcdpch, lolen123, lolfr123, lolgr123,
  lolus123. Each is PATCH.EXE + **PATCH.RTP** (Westwood `K*` container; record layout
  observed: u32,u32,name[16],u16,u32 then the payload; one u32 = the patched file size,
  e.g. LANDS.EXE 129,584). Content by the record tables (tools/demos/rtp_overlay.py):
  * lolus123 — 16 records: LANDS.EXE, MAIN.EXE, SETUP.EXE, FINALE.EXE, DRIVERS.PAK,
    GENERAL.PAK, INTRO.PAK, CHAPTER1..8.PAK, FINALE2.PAK (the floppy-line 1.23 update);
  * lolen/fr/gr123 — 11 records each: MAIN.EXE (63,148/63,861/63,141 B), LANDS.EXE,
    GENERAL.PAK (per-language), INTRO.PAK, FINALE.EXE/2.PAK, CHAPTER2/3/7/8.PAK,
    SETUPGER.DIP;
  * lolcdpch — 19 records: **MAIN.EXE, MAINW.EXE and 16 music files** (LORE01A-D,
    LORE02A, LORE03A/B, LORE04A/05A/B/06A/B/07A/08A/B, LOREINTR, LORESFX .ADL); the
    ADL newSize values equal the production sizes (e.g. LORE01A 20,431), so the CD
    patch replaces the music files that our ISO shipped — whether the ISO already
    contains the patched bytes cannot be decided without the payload.
  * **The RTP payload is compressed/encrypted and was NOT decoded** (the name table and
    sizes are plaintext, the blobs are high-entropy, `4b1c/381b/461b…` method words).
    A payload extractor is a separate task if the operator wants the 1.23/CD-patch
    binaries and music compared into production.

## 4. What this means for the build (decisions for the operator)

1. Nothing must change in the pack/runtime: the demo content is pre-release or promo
   material, and no asset referenced by production was found missing.
2. The 23 never-released July-1993 members (4 movies, 7 screens, font, demo track,
   7 voices) are available as decoded PNGs/WSA/VOC in `artifact/demos/work/` on the
   stand; integrating them (e.g. as an archive/exhibit layer) is a separate call.
3. The measured **1993 WSA decode mode (nf+1 frames, XOR chains)** is a format fact for
   `tools/graphics` if those movies are ever baked — recorded here, not implemented.
4. The 5 preview WAVs are the only digital recordings of the CD score tracks
   (CHASE/KEEP1A/SWAMP/THEME1A) we hold — candidate reference for the music wave.
5. Open: the PATCH.RTP payload format (blocker for #1.23 content comparison).

Artifacts in this directory: `demo-inventory.tsv` (all 1,486 classified rows),
`montage_1993_screens.png` (5 SCENE.CPS + 2 ADTEXT), `montage_1993_xor.png`
(SCENE2-5.WSA f0/mid/last, XOR chains, CPS palettes). Tools: `tools/demos/`.
Numbers not measured in this analysis are marked as such and stay open.
