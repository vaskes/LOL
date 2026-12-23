# W9-MUSIC — main menu: my B1 diagnosis from 21.11 is wrong

**Mavis, 01.12.2026.** The numbers are mine, taken on the bench on 01.12.2026.

## What my note from 21.11 said

> B1 | no music in the main menu | the file of the title theme is empty:
> `game/audio/wav/music/LOLTITLE/LOLTITLE-0.wav` is 44 bytes, the chunk of the
> data is 0 bytes. The other 286 files of the music are good.

**This causality is not confirmed.** The file is indeed empty, but the port
never requests it.

## Measurements

**1. The port does not request the title theme.** Music in the port follows the path
`lolcore/game/sound/sound_lol.cpp:262-292` (`snd_loadSoundFile` → `loadSoundFile`)
and `lolcore/game/sound/sound_driver.cpp:114-176` (`SoundDriver::loadSoundFile` /
`playTrack`): the file name is taken from the game's resource set
(`set.files[file]`), and the WAV is looked up along the path
`<root>/game/audio/wav/music/<STEM>/<STEM>-<track>.wav`.

Run of the main menu (`docs/port/playthrough/title-screen.txt`, 450 menu frames):

```
MUSIC: ...            ← 0 lines
the file could not be read   ← 0
```

The mixer dump (`--dump-audio`) **was not created at all**: the mixer starts only with
the first sound, which means not a single sound played in this run — neither music
nor an effect.

The string `LOLTITLE` is also absent from the static data
(`port/data/static-data-v2.json`), and the DOS path builds the name as `LORE%02d%c`
(`sound_lol.cpp:269`) — "LOLTITLE" cannot be built that way.

**2. Music works in the game.** Run of the level (`playthrough/level1.txt`):

```
MUSIC: the file that is loaded is LORE01a
MUSIC: the resource LORE01a -> /opt/lol/game/audio/wav/music/LORE01A/LORE01A-2.wav
MUSIC: the track 2 is played
MUSIC: the file that is loaded is LOREINTR
MUSIC: the resource LOREINTR -> .../LOREINTR/LOREINTR-1.wav
MUSIC: the track 1 is played
MUSIC: the resource LOREINTR -> .../LOREINTR/LOREINTR-6.wav
MUSIC: the track 6 is played
the file could not be read   ← 0
```

All three files were found and played.

**3. The empty WAV of the title theme is the only empty render in the entire pack, and it
is useless.** In `tools/audio/manifest.tsv` there is exactly one line with `samples=0`:

```
common/startup.pak/LOLTITLE.XMI  music/LOLTITLE/LOLTITLE-0.wav  RENDERED_MIDI_EMPTY
```

The remaining 132 lines of `RENDERED_MIDI_EMPTY` are C55 banks (instruments without
notes, as it should be), and the music of these themes is carried by 320 lines of `SIBLING_SUBSONG`.

**4. Why the title XMI is empty.** Parsing according to upstream rules
(`audio/midiparser_xmidi.cpp`: delta is the sum of bytes without the high bit, the end
of the delta is the event byte; note duration is a regular MIDI-VLQ; there is no
note-off, the note duration is set explicitly):

```
LOLTITLE.XMI: 1 sub-song, 3040 event bytes, 0 notes
LORE01A.XMI : 11 sub-songs, 2133 notes
```

The first events of the title's sub-song are META (0x54, 0x1D, 0x0D), and the body at 0x1D looks like
ADL timbre data. That is, the title file carries **an instrument bank, not music**.

## What remains open

The cause of the silence in the main menu is **not** the empty WAV of the title theme. Open question:
**why is no theme requested at all on the menu screen** (0 requests, while in the level themes are requested and play). The theme in the original is played on the SEQ command (`snd_playWanderScoreViaMap` → `snd_playTheme`, in the port and in upstream
the code matches), so the question is which command and with which index should arrive on this screen — and whether it arrives.

Layer: both the data and the game code (`lolcore/game/**`) — the executor layer. My layer
(`lolcore/data/**`, `host/linux/**`) decides nothing here.

## What should not be done

* Do not "fix" `LOLTITLE-0.wav`: the resource is unreachable, an empty file is neither heard nor
  seen; "fixing" it in the manifest will not give music in the menu.
* Do not declare B1 closed based on the empty WAV: the symptom (silence in the menu) and this file
  are not related.

## Tools

* Menu run: `lolcore --virtual-clock --input=docs/port/playthrough/title-screen.txt
  --dump-audio=…` and parsing the `MUSIC:` lines in the log.
* Check "is there at least one sound in the run": the mixer dump is created only with
  the first sound — its absence means silence.

## Upstream oracle: according to DOS rules the menu is silent (Mavis addendum, 01.12.2026)

I found in upstream ScummVM 2026.4.0 the exact rules by which the game
requests music. They settle the question "should music play in the menu".

**1. How the music file name is built.**
`engines/kyra/sound/sound_lol.cpp:243-256`:

```c
void LoLEngine::snd_loadSoundFile(int track) {
    int t = (track - 250) * 3;
    if (t < 0 || (_curMusicFileIndex == _musicTrackMap[t] && _curMusicFileExt == (char)_musicTrackMap[t + 1]))
        return;
    _sound->loadSoundFile(Common::Path(Common::String::format("LORE%02d%c", _musicTrackMap[t], (char)_musicTrackMap[t + 1])));
}
```

Track ≥ 250 → `t = (track-250)*3`; in the `_musicTrackMap` table lie three numbers:
the file number, the set letter and the track number in the set. The name is `LORE%02d%c`
(`LORE01A`). The table lies in the game's static data:
`engines/kyra/resource/staticres_lol.cpp:258` (`kLoLMusicTrackMap`).
`snd_playTrack` (`sound_lol.cpp:261-274`) plays track `_musicTrackMap[t+2]`.

**2. Where the track comes from.** `engines/kyra/sound/sound.cpp:277-310`
(`snd_playWanderScoreViaMap(command, restart)`), DOS path:

```c
if (_curMusicTheme != _trackMap[command * 2]) {
    if (_trackMap[command * 2] != -1 && _trackMap[command * 2] != -2)
        snd_playTheme(_trackMap[command * 2], -1);
}
...
_sound->playTrack(_trackMap[command * 2 + 1]);
```

That is: the SEQ command `playWanderScoreViaMap` → `_trackMap` (scene themes) →
`snd_playTheme` → `snd_playTrack` → `LORE%02d%c`. On screen **two**
tracks are played: the theme (`_trackMap[command*2]`) and its loop (`_trackMap[command*2+1]`).

**3. The startup screen and menu in upstream do not ask for music.**
`LoLEngine::mainMenu()` (`engines/kyra/engine/lol.cpp:707-780`) and
`LoLEngine::startup()` (same place) contain not a single music call. The only
call to `snd_playTrack` in `lol.cpp` is the death menu, line 3694 (track 325).

**4. The `LOREINTR` set is the game's intro set, and `LOREINTR.XMI` is also the
MT-32 initialization file.** `engines/kyra/sound/sound_pc_midi.cpp:130-190`
(`SoundMidiPC::init()`): in MT-32 mode for LoL, `LOREINTR` is loaded
(its track 0 is played), voice — `INTROVOC.PAK`; in GM mode — `LOLSYSEX` +
`GENERAL.PAK`. The game's sets are named in `staticres_lol.cpp:219-224`:
`LOREDEMO` (demo), `LOREINTR` (intro), `LOREFINL` (finale).

**5. The port code matches upstream** in these places:

| | port | upstream |
|---|---|---|
| music file name | `lolcore/game/sound/sound_lol.cpp:262-292` | `sound_lol.cpp:243-290` |
| SEQ command → theme | `lolcore/game/sound/sound.cpp:525-566` | `sound.cpp:277-310` |
| track 325 (death menu) | `lolcore/game/engine/lol.cpp:3786` | `lol.cpp:3694` |

Sets in the distribution: `LORE01A`…`LORE08B`, `LOREFINL`, `LOREINTR`, `LORESFX`,
`LOLSYSEX`, `LOLTITLE`.

### Conclusion

According to the oracle (upstream is the DOS path, same rules), **the original's
startup screen and menu are silent**: music starts from the scene, on the SEQ
command. The port matches this: its requests `LORE01A-2`, `LOREINTR-1`, `LOREINTR-6` are
exactly the upstream mechanism (screen theme and its loop), and there are 0 failures.

So **B1 in the wording "there is no music in the main menu" is not a port defect**:
the expectation is not confirmed by the oracle. The screen I measured
(`docs/port/playthrough/title-screen.txt`) is the screen the port itself draws
("the logo and the first pictures of the intro"), not the game scene; it has no
counterpart in upstream, and the oracle does not govern it.

What remains open is no longer a defect but a **feature request**: if the DOS
version's attract mode is needed (splash screen, intro music and dawn voice at startup), this must
be done explicitly, as a separate task, in the executor layer (`lolcore/game/**`).
