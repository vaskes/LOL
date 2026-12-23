# XMI Audit: are there "extended" game commands and branches in the music

Date: 13.11.2026. Author: Mavis (arbiter). Method: byte-level analysis of all XMI members from
`extracted/data/**` + comparison with the oracle (`scummvm-2026.4.0`) and with the port.

## Short answer

1. **There are no game commands in the music data.** The entire event vocabulary is standard MIDI plus
the Westwood/XMIDI dialect; there is not a single "command runs when X" event.
2. **There is exactly one external pointer** — a MIDI marker with the text `HORSE-D1.ROL` (in two files).
The game does not read it (the XMIDI parser has no FF 06 handling) ⇒ it is a leftover authoring tag,
not an executable condition.
3. **Branching exists, but it is in the game code, not in the data**: the game selects the *index* of a track/theme
in the file; the file only provides a set of variants.
4. **There are no loops or branches in our files** — so the port does not need loop metadata.

## What the format is

Westwood AIL/XMIDI: `FORM XDIR` → `INFO` (first byte = number of tracks) → `CAT` → `FORM XMID`
(convector + `EVNT` with events, `TIMB` with timbres).

```
LORE01A.XMI : INFO = 0b 00 -> 11 tracks     LORESFX.XMI : 35 00 -> 53
LOREINTR    : 38 00 -> 56                   LOREFINL    : 05 00 -> 5
LOLTITLE    : 01 00 -> 1                    LOLSYSEX    : 01 00 -> 1
```

The number of tracks matches both the manifest (`track_index` 0..N-1) and the tool message
«Attempt to load song number: 0 / 11».

**XMIDI dialect (not standard MIDI):** delta time is encoded as a sum of bytes with the
high bit cleared, while a byte with the high bit set is already an event
(`MidiParser_XMIDI::readVLQ2`, `scummvm-2026.4.0/audio/midiparser_xmidi.cpp:103`). Note-offs
are absent as separate events (a note with zero velocity = off).

## Event census (20 different files, 281 tracks)

```
note on            32575     program change      2360     pitch bend         957
sysex (Westwood)     364      tempo (FF 51)        323     time sig (FF 58)   281
end of track        281      key sig (FF 59)      158     SMPTE (FF 54)      123
MIDI port (FF 21)   582      marker (FF 06)         2     controller 127     451
controller 100      394      controller 0           43     controller 27       1
```

Never encountered **not once**: FF 7F (sequencer-specific), system common / realtime (F1–F6, F8–FE),
FF 09 (device name), text meta FF 01–04 in the source.

### Marker — the only external pointer

```
eng/general.pak/LORESFX.XMI    off=2396    'HORSE-D1.ROL'
eng/startup.pak/LOREINTR.XMI   off=29386   'HORSE-D1.ROL'
```

`HORSE-D1.ROL` — the name of the horse animation resource. This is an authoring marker (where in the music the
horse "appears"). Neither the oracle nor the port reads markers ⇒ safe; but documented in the manifest.

### sysex — these are timbres, not commands

All 364 sysex messages have the form `F0 41 10 16 12 ...` — the proprietary Westwood/AIL format: they contain
instrument definitions (OPL2 patches for the AIL synthesizer), not commands.

### XMIDI controllers: no loops or jumps in our files

The XMIDI parser knows: `0x74` FOR_LOOP (loop start), `0x75` NEXT_BREAK (exit/repeat),
`0x77` CALLBACK_TRIG (host callback), `0x78` SEQ_BRANCH_INDEX (RBRN jump table).
**These controllers never appear in our files** ⇒ no theme loops "internally"
or jumps along a branch.

### On-the-fly engine patching (MT-32 floppy only)

`engines/kyra/sound/sound_pc_midi.cpp:272` rewrites the bytes of `LOREINTR.XMI` (0x6210..0x6221),
turning the first pitch bend into a loop marker — but only if `_musicFile[0x6210] == 0xE1`
(the "MT-32 floppy" build). In our file that byte is `0x64` ⇒ **the patch does not apply to our data**,
the loop in our version is written differently.

## Where the branching actually happens

In the game code (ported to the port one-to-one):

```
lolcore/game/script/script_tim.cpp:764  cmd_playMusicTrack -> _vm->sound()->playTrack(param[0])
lolcore/game/script/script_lol.cpp:1361 olol_playMusicTrack -> snd_playTrack(stackPos(0))
lolcore/game/engine/lol.cpp:3707        snd_playTrack(325)  (story event)
lolcore/game/engine/scene_lol.cpp:115    snd_playTrack(_curMusicTheme)
```

`LoLEngine::snd_playTrack` (oracle `sound_lol.cpp:247-270`) looks up by track number in
`_musicTrackMap` a triple **(file, extension, track index)** and calls
`playTrack(index)` — that is, the game selects a *theme* within the file. Oracle comment
(`sound_pc_v1.cpp`): «the game, in the castle, to cycle between different songs».

So: **the data provides the options (11/53/56 themes in the file), the game script makes the decision.**
There is no feedback from music to the game.

## Consequences for the port

* WAV is needed at **(file, track_index)** — this is already the W7b requirement after the Mavis edit.
* There are no loop points ⇒ WAV can be played in full, loop metadata is not needed.
* Tempo is preserved by the converter: in all 281 SMFs there is FF 51, values 24–180 BPM
  (most often 120/84/60/72/96). **Mavis's claim in corr5 and in commit `04038f14`
  ("there are no tempo events, rendering runs at 120 BPM") was incorrect** — it arose from
  a broken SMF parser; fixed here.
* The source is XMI, that is, the **MT-32 variant of the music** (the DOS path plays `.ADL`, the MIDI path —
  `.XMI`/`.C55`, see `SoundMidiPC::getFileName`). The timbres in WAV are from the built-in bank
  of libADLMIDI, not from the C55 patches ⇒ **the sound does not match the DOS CD mix**; this must
  be recorded in `PROVENANCE.md`.
* Marker `HORSE-D1.ROL` — add to the manifest `note` (2 lines), nothing needs to be executed.

## What was used to measure

`w7b/mavis-probe/xmi-audit/` (on the host): `xmi_loops.py` — parsing of the container and events according to
the semantics of `MidiParser_XMIDI`; `midi_audit.py` — a correct SMF parser with running status;
`xmi_audit4.py` — chunk traversal. All three are read-only, nothing in the executor's tree was changed.
