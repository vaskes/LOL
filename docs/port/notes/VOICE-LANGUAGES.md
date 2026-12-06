# The voices of the three languages: what the CD really has

## The short answer

```
the German CD release speaks ENGLISH.
the dialogue voice exists exactly once, in DATA/*.TLK, and it is shared by
all three languages. The language folders (DATA/GER, DATA/ENG, DATA/FRE)
carry the program, the texts and the graphics - not a second voice.

=> German text + English voice is the behaviour of the original release.
   It is neither a defect of the port nor a defect of the conversion, and
   there are no "missing voice files": the disc never had a German voice.
```

The German dubbing that does exist in the DOS line is the **intro of the
German floppy release** (4 voices). The CD has no German voice at all.

## What was measured on the disc

The image in use:

```
/opt/lol/artifact/LANDS_OF_LORE_THRONE_OF_CHAOS.ISO
  316 833 792 B
  md5 5534d4605dfae41ab9096c13075e59f0
  = the German CD release: archive.org item
    lands-of-lore-1-the-throne-of-chaos-v-cd-1.02-d-1993-m-3-dos
    ("Language: German", "Deutsches Handbuch")
```

All four copies of this image on the box (the executor's tree, the archive
tree, the pushwork tree, `/opt/lol`) are **byte-identical** (same md5), so the
"several ISOs" that were found are copies of this one.

ISO 9660: **189 files**. `DATA/` holds the 30 `*.TLK` (228 244 919 B), 78
`*.PAK` in total, `FILEDATA.FDT`; the three language folders hold 23 (ENG),
23 (GER) and 24 (FRE) files and **not a single `.TLK`**.

### The three language folders, file by file

md5 of every file in `DATA/ENG`, compared with `DATA/GER` and `DATA/FRE`:

```
the same in all three languages
  BLEND.TAB   BLEND2.TAB   DRIVERS.PAK   FINALE.PAK   GENERAL.PAK
  HISTORY.PAK  INTRO1.PAK .. INTRO8.PAK   INTROVOC.PAK   NEW6P.FNT

different
  FINALE.EXE    FINALE.TDS    FINALE1.PAK    FINALE2.PAK
  INTRO9.PAK    LANDS.EXE     STARTUP.PAK
```

The interesting part is what the "different" list is made of: the executable
(`LANDS.EXE`, `FINALE.EXE`), the tables of it (`FINALE.TDS`), the fonts
(`NEW6P.FNT` - the same) and the **graphics** (`STARTUP.PAK`, `INTRO9.PAK`,
`FINALE1.PAK`, `FINALE2.PAK`). Not one of them is a dialogue voice.

The voice archives are **byte-identical in all three languages**:

```
INTROVOC.PAK   6 863 477 B   eng/ger/fre: 6d8a45bdd565c4f5   (the intro voice)
HISTORY.PAK    7 777 512 B   eng/ger/fre: 64e79b071a507fd96f74f20391eb3e00
GENERAL.PAK    1 225 285 B   eng/ger/fre: 93b3aac5c94b075dc41d2d69e279af00
```

`FINALE2.PAK` differs (`92d03bae…` / `76f36f35…` / `1d4996ee…`), but only in
**2 of its 30 members**: `CREDITS.TXT` and `LOLFINAL.DIP` - text. All 17
`.VOC` in it are identical in the three languages.

Conclusion: the three language folders differ in **text and pictures**, the
dialogue voice is one single English recording.

## Where the language really lives

* **Texts** - per language, inside the level packs: `L01.PAK` .. `L29.PAK`
  contain `LEVELnn.ENG`, `LEVELnn.GER`, `LEVELnn.FRE` (and `LEVELnn.XXX`);
  261 such files in the decomposed tree. The program is loaded as
  `LANDS.ENG` / `LANDS.GER` / `LANDS.FRE` out of the language folder.
* **Voice** - one set: `DATA/00.TLK` .. `DATA/29.TLK`, 4912 members
  (4882 non-empty), the CVF recordings of all 30 chapters.

So the port with `--lang=ger` shows German text and English voice - and that
is exactly what the disc does.

## Upstream ScummVM behaves the same

The LoL CD entries of the detection table
(`scummvm-2026.4.0/engines/kyra/detection_tables.h`, ~line 1395) are four
records - `EN_ANY`, `DE_DEU`, `FR_FRA` and one more - and all of them check
**the same two md5**:

```
GENERAL.PAK   05a4f588fb81dc9c0ef1f2ec20d89e24   (first 1 MB)
L01.PAK       759a0ac26808d77ea968bd392355ba1d
```

with `ADGF_DROPLANGUAGE | ADGF_CD`. There is no separate German data set:
the language is the user's choice over one and the same disc. ScummVM did not
"make only the English version" - it plays the one voice the disc holds.

The language extension is used for **names of texts only**:

```
upstream                                the port
engine/lol.cpp:605   "LANDS.%s"          lolcore/game/engine/lol.cpp:618
gui/gui_lol.cpp:2760 "LEVEL%02d.%s"      lolcore/game/gui/gui_lol.cpp:2776
script/script_lol.cpp:1162 "%s.%s"       lolcore/game/script/script_lol.cpp:1178
script/script_lol.cpp:2592 "<LANG>/"      lolcore/game/script/script_lol.cpp:2608
sequence/sequences_lol.cpp:180,1090      lolcore/game/sequence/sequences_lol.cpp:198,1090
```

The speech is addressed by the number of the talk container (`NN.TLK`), with
no language in the name anywhere.

## An independent third engine agrees

`SilentBill77/Lands-of-Lore-RS` (Rust, reads the GOG image) documents the
same layout in its `docs/FORMATE.md`:

```
DATA\    everything the languages share: the levels L01.PAK..L29.PAK, the
         scenes, the wallsets, the monsters, MUSIC.PAK, VOC.PAK, the speech
         00.TLK .. 29.TLK, FILEDATA.FDT
DATA\GER, DATA\ENG, DATA\FRE
         per language the program (LANDS.EXE, FINALE.EXE), GENERAL.PAK,
         STARTUP.PAK, the intro INTRO1-9.PAK and INTROVOC.PAK, HISTORY.PAK,
         the finale FINALE*.PAK, the fonts
         "a file of the language takes precedence over the same-named one
          in DATA"
```

Its exporter writes the dialogue speech once (`sprache/<NN>/NAME.wav`) and
the language archives only where they differ.

## The sources of the period say the same

* **PC Player 06/1994** on the CD version: "Alle Texte werden jetzt auch
  gesprochen (eine komplett deutsche Version soll in Kürze folgen; hier
  könnte noch etwas unfreiwillige Übersetzungs-Komik dazukommen)" - the CD
  speaks all texts, a completely German version shall follow shortly.
* **PC Player 03/1995**: "das ins Deutsche übersetzte Programm bietet in der
  CD-Version viel (englische) Sprachausgabe" - the German program, a lot of
  (English) speech in the CD version.
* **PC Games 06/1996** advertises "eine komplett deutsche Version" with
  "Sprecher-Rollen für die deutsche Synchronisation" - but that is **Lands of
  Lore 2 (Götterdämmerung)**, the sequel, whose German dub came in 2000.
  For the first game that promise was never kept.
* **A German playthrough of the German CD** (Kordanor, 2024): "die deutsche
  CD-Version, die zwar komplett vertont ist, dafür aber nur auf Englisch mit
  deutschen Untertiteln" - fully dubbed, but only in English, with German
  subtitles; and separately "das Intro mit deutscher Originalvertonung
  (Diskettenversion)" - the German intro voice exists on the **floppy**.
* **MobyGames** credits the DOS version with "German Voices": Rudi Wesseley
  (King Richard), Michael Scholand (Geron), Tanja Engler (Scotia), Wolf
  Lindorfer (Piglet) - four actors for four characters, exactly the cast of
  the floppy intro. There is no German dialogue cast.

## What this means for the port

1. The pack's layout is right: `game/audio/wav/voice/tlk/<NN>/` has **no
   language dimension**, because the dialogue voice has none.
2. The per-language voice folders (`voice/<lang>/introvoc.pak`,
   `voice/<lang>/finale2.pak`) hold **identical bytes** in the three
   languages (the intro archive is byte-identical, and only 2 text members of
   the finale differ). That is faithful, not wrong - but it is two redundant
   copies of ~30 MB. If the pack should be lean, the intro/finale voice can
   live once; if the layout should mirror the disc, it stays as it is.
3. `--lang=ger` in the port gives German text and English voice - the same
   as upstream ScummVM on this disc, and the same as the original CD.

## How to check any other ISO that turns up

```
1) md5sum of the image. Ours: 5534d4605dfae41ab9096c13075e59f0
2) the dialogue voice must be in the root of DATA, not in the language
   folders:
       ls ISO/DATA/*.TLK            -> 30 files
       ls ISO/DATA/GER/*.TLK        -> none
3) the intro voice must be the same in the three languages:
       md5sum ISO/DATA/{ENG,GER,FRE}/INTROVOC.PAK   -> one and the same md5
   If the three differ, that is a different edition - and then the German
   INTROVOC is worth extracting.
4) a German dialogue recording of Lands of Lore 1 does not exist to be
   found. The only German voice of the first game is the intro of the
   floppy release (8 x 3.5" disks).
```

## For the publication

The pack contains no original bytes (WAV decoded from CVF, names kept as the
game uses them). A remark worth keeping in the notes of the content pack:
the voices of the three languages are the same recording, so a reader of the
manifest should not expect three different dubbings - the disc has one.
