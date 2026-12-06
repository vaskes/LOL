# DONE corr46: the voices of the talk files carry their own record

The wave corr46: the voices of the dialogues were shifted by one member.
The king calls the hero by the names of his neighbours ("Ahh Akshel",
"Ahh Kyra").  This note is the analysis of the cause and the record of
the acceptance.

The layers: the tools of the voices (`tools/audio/**`, the pack of the
voices) and this note.

## Step

The diagnosis of 21.11 ("the game falls back to the name with `_`") was
wrong: the names are asked for correctly.  The real cause is in the
parser of a talk container.

The oracle is the upstream implementation and nothing else: the rule of
the members of a container is the rule of
`engines/kyra/resource/resource_intern.cpp:292-355` of ScummVM 2026.4.0
(`member(name_i) = [e_{i-1}, e_i)`, the last record of a name wins).
The parser of the port (`tools/audio/extract_voice.py::talk_members()`)
did not follow that rule: the range of every member was taken by the
*next* name, so every voice carried the bytes of the member that follows
it.  A line of a dialogue was heard as the line of its neighbour.

The rule was not written a second time: the parser of the pack of the
port is the port of the upstream implementation (`tools/pak_parse.py`),
and the second rule of the upstream (the last record of a name wins) is
applied to it.

## Done

* the parser of the talk containers follows the rule of the upstream;
* the pack of the voices is rebuilt with it;
* the rebuild brought back a member that was lost by the shift: the
  voice of the chargen of the talk file 25
  (`voice/tlk/25/00000.VOC.wav`);
* the commits of the wave: the work of the executor `653b1e50`, the
  merge `43469e3e`, the acceptance `e6e3ab8e`, the table of the
  defects `4a24368e`;
* the note of the acceptance:
  `docs/port/notes/W9-VOICE-TLK-SHIFT-ACCEPTANCE.md`.

## Gate

The instrument of the acceptance is
`docs/port/acceptance/check_tlk_members.py` (the oracle is the upstream
rule above, C1 to C5).  It is run on the COMMITTED state of the wave:

    the containers            30
    the members               4883
    C1  (the range of every member)   4883 ok / 0 bad
    C2  (the fallbacks)               0 bad
    C3  (the names)                   4883 ok / 0 bad
    C4  (the offsets)                 4883 ok / 0 bad
    C5  (the digests)                 4883 ok / 0 bad

The control of the instrument: before the fix C1 was 7 ok / 4876 bad.
The named check (`check_voice_naming.sh`) is green on the broken tree
too, so it cannot be the instrument of the acceptance.

## Not done

* The push of the wave is the business of the arbiter.
* The corpus of the acceptance covers the members of the containers of
  the pack; it does not cover the sounds of the speech of the scenes
  outside the dialogues.
* The wave of the pictures (B3: the mouth of the king, B4: the weapon in
  the hand) is not done by this wave.

## Next

* B3 and B4 are the next wave of the pictures: the mouth of the king
  does not follow the speech, and the weapon in the hand of the hero is
  a crossbow instead of the dagger.
