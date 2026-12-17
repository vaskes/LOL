# Triage: how a report of the operator becomes a card

The operator tests the game and reports; the architect (Mavis) turns every report
into a card or a backlog row.

## Where the report goes

The working chat with the architect (the operator's message). The architect answers
with the card id and the board row (BOARD.md), and the operator follows it there.

## What the operator gives when possible (each fact saves a round trip)

- the save: the number of the slot (lol.100..119), the character selected;
- where: the level, the block (the atlas), the x/y of the view, the direction;
- the steps: the keys and clicks from the save to the moment;
- what is wrong and what is expected (the screenshot of 1994, if there is one);
- the iteration of the screenshot when known (the host log prints it);
- the screenshot itself: in the chat (or in the sandbox workspace). Images and
  saves are NEVER committed to the repository (no game assets in the repo).

## What the architect does

1. Reproduces the scene on the kit (a save copy under /tmp/pl/<ID>, an input script).
2. Writes the facts into a card docs/port/board/cards/C0xx-*.md (or a triage row in
   BOARD.md when the scene is not reproducible yet) — with the checked recipe when
   one exists.
3. Sets the area, the lane (work/read), the priority, the seat (which Qwen).
4. Assigns the card to a free worker and reports the id to the operator.
A report that cannot be reproduced yet stays in BOARD.md as a `triage:` row until
the scene is found (the architect asks for the missing fact).
