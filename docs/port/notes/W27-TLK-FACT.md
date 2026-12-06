# W27 — THE FACT OF THE TALK FILES (`.TLK`) IS FIXED

**The decision of the operator (the questionnaire of the wave W24, item 6).**
The fact of the talk files of the original game is fixed: the files are not
read by the port, the names of their members are known, and the wave does
not make a reader of `.TLK`.

## THE FACT

**The names are known.**  The index of the containers of the game
(`lolcore/data/lol_container_index_data.h`) knows the thirty talk files of
the original delivery (`extracted/data/00.tlk/00.tlk` .. `29.tlk`), with
their size and their digest.  The instrument of the wave
(`docs/port/acceptance/check_tlk_members.py`) reads the members of those
containers by the rule of the upstream engine
(`scummvm-2026.4.0/engines/kyra/resource/resource_intern.cpp`,
`ResLoaderPak::load`) and knows every one of their names: **4883 members
in 30 containers**.

**The files are not read by the port.**  The runtime of the port reads the
voices from the converted assets (the WAV files of the manifest of the
sound), and not from the containers of the original delivery.  The trace of
the criterion of the wave W24 says it with a number: the run of the port
opens **no file of the original delivery at all** (the trace of the wave:
"no file of the original delivery was opened: ok"), and the census of the
sound of the run says that every voice comes out of the data of the port.

**The files were read once, offline, by the pipeline.**
`tools/audio/extract_voice.py` takes the members of the talk files and
writes the WAV files of the manifest; the runtime never sees the `.TLK`.

## THE MEASUREMENT (the instrument of the wave)

    containers=30  members=4883  empty=0
    C1 the manifest names the bytes of the member : 4883 ok / 0 bad
    C2 the ranges tile the data area                : 0 bad
    C3 the magic at the start of the member         : 4883 ok / 0 bad
    C4 the delivered WAV is the file of the manifest: 4883 ok / 0 bad
    C5 the index points the name to that WAV        : 4883 ok / 0 bad

    OK: every member of every talk file carries the bytes of the upstream engine

The five criteria are the oracle of the extraction (the rule of the
upstream engine, the ranges of the container, the magic of the voice, the
WAV of the manifest and the index of the pack), and the numbers are the
numbers of the members of the original game: **4883 of 4883**.

## WHAT THE WAVE DOES NOT DO

The wave does not make a reader of `.TLK`.  The runtime of the port does
not read the talk files of the original game, and it is not going to: the
voices of the game are assets of the port, they are made by the pipeline,
and the pipeline is the only thing that reads the original delivery.  The
port is clean of the original (the wave W24), and this wave fixes the fact
of the containers that carry the voices, so that the question "does the
port read `.TLK`?" has an answer with numbers and not with an opinion.
