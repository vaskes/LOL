# Wxx.yy: <the subject of the wave in one line, lower case after the colon>

<!--
The template of the note of a wave (docs/port/notes/).  Copy it to
Wxx.yy-THE-TOPIC-IN-CAPS.md and fill it in.  The rules:

* the file name is the number of the wave and the topic in capital letters
  with dashes (W42.52-THE-INTERFACE-OF-THE-FACTOR-OF-4.md);
* the note is text: no picture, no sound, no dump.  The fence of the
  repository (tools/guard_repo.sh, FORBIDDEN_EXT) refuses png, jpg, ppm,
  wav, iso and the rest of the media anywhere in the tree, docs/ included.
  The evidence stays on the kit (a path, the md5/sha256 of the frame, the
  numbers) and the note names it;
* every number is measured by a command of this wave (a gate, a probe, a
  run of the port) and the command is named; a number from memory is not a
  number;
* the subject of the commit is the title of the note, 72 characters at
  most, and it reads by itself: the kind and the subject first, the details
  in the body (the body may be long: the numbers, the paths, the md5s);
* an operator word is quoted as it was said, with the date;
* a negative result is written too: what was tried and did not work saves
  the next wave the same road.
-->

One paragraph: what the wave is about, when it was done, who ran it, what
decided it (the operator word, the board card, the crash report).

## The report of the operator

> <the word of the operator, verbatim, with the date — or: no report of the
> operator; the wave came from the board card C0xx.>

## <The sections of the work: one per finding or fix>

The order is the order of the work: the symptom, the root cause, the fix,
the check.  The code is named by file and function (the line if it helps);
the addresses of the original are not needed here — this is the port.

## The numbers of the wave

* the gates: the scale of 1 build100 `<md5>` (before -> after),
  the scale of 1 build-x4 `<md5>`, the factor of 4 `<md5>`;
* the pack of the PNGs: <N> pictures, <0> missing, <0> extra, <0> changed
  against the reference;
* the binaries of the kit: build-x4 `<md5>`, build100 `<md5>`;
* the frames of the acceptance: <the name of the frame> `<md5>`, ...;
* the tests of the tools: <N> OK, <M> failed;
* the run of the kit: <the scenario, the iterations, the result>.

## What is not done

* <what was left open and why: a blocker, the next wave, the operator's
  decision that is waited for>.

## What was learned

* <the pitfalls: the wrong hypothesis, the trap of the format, the rule
  that came out of the wave>.
