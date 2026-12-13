# The reference of the pack of the colours

The pack of the colours is the true colour of every member of the game: 521
members, 10534 pictures.  The pack is made by the pipeline of the tree from
the CD, and it is not in the repository (the .gitignore of the main keeps the
directory /game out of it).

The reference of the pack is here: the state that the operator accepted.

| the file | what it is |
|---|---|
| \`manifest.tsv\` | every picture of the accepted pack: the pack of the member, the member, the frame, the path of the picture, its size, the sha256 of its bytes, the place of it on the screen and the tool that made it (12086 rows for 10534 pictures) |
| \`palette-keys.tsv\` | the key of the palette of every member of the pack: the palette of the level, the palette of the picture, the key of the scene or the synthetic key of the rule of the wave (522 rows) |
| \`backgrounds.tsv\` | the table of the scenes: the animations that the scripts of the game play over the background of the scene (311 rows) |

## The gate

The gate of the tree compares the pack with the reference:

    python3 tools/graphics/check_pack_manifest.py \\
        --manifest docs/port/acceptance/pack/manifest.tsv \\
        --pack game/graphics/png

The gate is red when a picture of the pack is missing, when the pack holds a
picture that the reference does not name, or when the bytes of a picture are
not the bytes of the reference.  That is the diff of a wave of the colours.

The gate is in the mode \`gates\` of \`tools/kyra/run_port.sh\`, with the other
gates of the tree.

## The update of the reference

The reference is updated with the pack that the operator accepted: the three
files are taken from the tree of the pack, and the gate is green again.
