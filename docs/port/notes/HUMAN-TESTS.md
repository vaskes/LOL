# The log of the human tests

The reports of the tester of the wave of the tests (the releases 0.1.1
and 0.1.2).  The log is kept out of the notes of the releases
(`W42.17-RELEASE-0.1.1.md` and `W42.23-RELEASE-0.1.2.md`): the log is
already long and it grows with every report of the tester, the notes of
the releases point here.

The reports are in the notes of the waves as they came:
`W42.27-HUMAN-TEST-GORKHA-SWAMP.md`,
`W42.28-HUMAN-TEST-UPPER-OPINWOOD.md`,
`W42.29-HUMAN-TEST-OPINWOOD.md`,
`W42.30-HUMAN-TEST-LIGHTNING-SPELL.md` and
`W42.32-HUMAN-TEST-GREEN-SKULL-PLACES.md`.

## The reports of the tester

The report of the tester (14.12.2026, 00:45), as it came:

    Southland Forest completed. 2 Segfaults catched and fixed.
    Item on ground pickup bug tested and fixed.
    Buck's Hut have minor animation missed (expected after depalletization).
    Total results: fully completed.

The waves of the report: the segfault of the load of the last autosave
(`75db77ef`, the wave W42.19), the segfault of the tavern of the Southland
Forest (`8c8686832`, the wave W42.20), the item on the ground
(`8365643b2`, the wave W42.21).  The level is finished: the port goes from
the title screen through the Southland Forest to its end without a crash.

The known item of the report: the minor animation of the hut of the hunter
(the scene `LEVEL3.INF`, the movies BUCK1..BUCK4 over the background of the
hut).  It is open and it is a task of its own (the resolver of the
backgrounds of the scripts); it is not a regression of the three waves.

The next report of the tester (14.12.2026, 01:05), as it came:

    test report Draracle Cave 1 completed no bugs, Lora obtained.

The cave of Draracle is the level of the pods (the background PODS.CPS of
the level 7, 320x128) and the cave of the witch herself (the background
DRARACLE.CPS of the level 8, the scene with the five movies over one
background: DRA_FACE, DRA_HAND, DRA_FOOT, FIRE and TOADY -- the hard case
of the analysis of the backgrounds, the wave W42.6).  Lora is the movie
LORA_S.WSA, drawn over the background of the pods at (280, 48), and the
member LORA_L.WSA of the same container; the tester reached her and the game
kept its state: no bug.

The next report of the tester (14.12.2026, 02:21), as it came:

    report tester draracle cave all levels completed. emerald way taken.
    saphire way was blockes as intended. no bugs. northland forest
    completed. minor bug with TIM.WSA death animation. acceptable.

All the levels of the cave of Draracle are finished, the way of the emerald
is taken, the way of the sapphire is blocked as the game intends it, and the
forest of the north is finished too: no bug.  The one thing the tester marks
is the death animation of TIM.WSA -- a minor bug, and it is accepted.

The next report of the tester (14.12.2026, 02:26), as it came:

    northland forest completed - additional: the animation of Victor in the
    bushes does not really have Victor, only a boat; the animation of the
    boatman is correct until he speaks; the speaking animation is also absent.

The next report of the tester (14.12.2026, 02:32), as it came:

    draracle cave completeted. Draracle animation is ok. all allnamations are
    preset arm, eyes, close up portrait cloacked figure. minor bug- two
    frames of feet animation absent. acceptable.

The cave of Draracle is completed and the animation of Draracle is ok.  All
the animations of the scene are preset: the arm, the eyes, the close-up
portrait and the cloaked figure.  The one item: two frames of the animation of
the feet are absent -- a minor bug, and it is accepted.

The forest of the north is completed.  The report names three things of the
animation of the boatman in the bushes: there is no Victor in the picture of
the bushes, only a boat; the animation of the boatman is correct until he
speaks; the animation of the speaking is absent.

The next report of the tester (14.12.2026, 04:44), as it came:

    Test report Gorkha Swamp completed. helm echanged for ruby of truth.
    Shaman animation mostly ok. no first frames anim. weapon dealer ok.
    issues: 1 crash fixed, swamp hole fixed.

The swamp of Gorkha (the level 11) is completed by the tester.  The helm is
exchanged for the Ruby of Truth, the weapon dealer is ok, and the animation
of the shaman is mostly ok with the first frames of it absent.  The two
issues of the wave are marked as fixed: one crash and the pit of the swamp
(the wave W42.26).

The next report of the tester (14.12.2026, 05:32), as it came:

    Test report: Upper Opinwood before Scotia barrier completed. no bugs.

The part of the upper Opinwood before the barrier of Scotia is completed by
the tester, and the report marks no bugs.

The next report of the tester (14.12.2026, 05:58), as it came:

    Test report Opinwood completed. No bugs. I got SECOND greenscull from
    wood hollow. This is kinda RARE THING to happen but not impossible.
    Stept to reproduce in game - get a first one from a chest in upper
    Opinwood. kill a worm. than complete Opinwood there i got second green
    scull.

The Opinwood is completed by the tester and the report marks no bugs.  The
one item: a second green skull comes out of the wood hollow.  The tester
judges it a rare thing but not an impossible one, and gives the steps to
reproduce it: get the first one from a chest in the upper Opinwood, kill a
worm, complete the Opinwood -- the second green skull is there.

The operator closes that item with the places where the green skull lies in the
game: in the Opinwood it is in a tree trunk and it spawns randomly, in the
upper Opinwood it is in a chest.  The second green skull of the chest is not
a bug, it is a rare second drop of the item (the note of the wave W42.32).

The next report of the tester (14.12.2026, 06:04), as it came:

    Test report: common bug Lightnint spell animation works on level 3, bot
    no animation on level 1 or 2, screen is just flashing - no animation.

The report names a common bug: the animation of the spell Lightnint works
on the level 3, but on the levels 1 and 2 there is no animation at all --
the screen only flashes.

The reports of the tester are recorded as they come.  Nothing is measured,
nothing is changed in the build and nothing is looked into during the wave of
the tests: the report goes into the notes, and the work of the port waits for
the wave to be over.

The numbers of the three waves on the kit (the build `build100` of the
operator and the build `build-asan`):

| the run | the result |
| --- | --- |
| the item on the ground | the pixels of the item on the ground are 0 (they were 227 before the fix) |
| the load of the autosave of the slot 5 | exit 0, the md5 of the frame is the same (`801a66f4d3076270f76e53c1db6226c4`), the census of the pack keeps its 2 refusals |
| the address sanitizer | 0 reports (was 1) |

The next report of the tester (18.12.2026, 00:34), as it came:

    URBISH passed. all bugs found by you appear to be closed.

The mines of Urbish are completed by the tester (the level 13 of the mine,
MINE LVL 1, and the level 14 below it; the saves of the pass are 137 and 144).
The last report of the pass is the pit of the panel map (18.12 00:06, the save
lol.167 SWAMPMISSINGHOLE); before it the operator confirmed the ground items
after an in-game load: «I left items a couple of times and came back, they were still there,
possibly fixed».  The operator marks the bugs found in the pass as closed.

The bugs of the pass and the waves that closed them:

- the log of the game flooded the terminal after the restart and the game
  lagged (17.12, 19:05 MSK) -- the progress journal was printed whole on every
  flag and every debug line of the script; the wave W42.83 (C023);
- the piece of the crooked UI came out of the money box after the update of
  the sum of the money and after the load of the game (17.12) -- the scratch
  page of the inventory went over the panel art at the factor of 4; the wave
  W42.84 (C024);
- the ground items of the level vanished after the leave of the level and the
  return, the Mine key 2 was missing in the niche of the Urbish mine (17.12) --
  resetItems stamped only the first item of the chain of a block and the
  deeper items kept the mark -1; the wave W42.85 (C025);
- the black window of the new binary after the roll-out (17.12, 21:37 MSK) --
  the segment info of the MIT-SHM lived on the stack; the wave W42.87;
- the keys of the name of the save were lost every other time in the save name
  menu (17.12, 19:12 UTC) -- a KeyDown was eaten between the scan and the
  second drain of the input; the wave W42.89;
- the ground items of the level vanished after an in-game load, the key in the
  niche was missing (17.12, 19:41 UTC) -- resetItems of loadLevel stamped the
  items of the savegame with the level and the blocks of the level that is
  being left; the wave W42.90;
- the pit of the swamp (a permanent one) was on the atlas and not on the panel
  map (18.12, 00:06) -- the opaque floor of the block erased the mark of the
  pit drawn by the neighbour block; the wave W42.91.

The item of the minimap (the portal of the save lol.114 is on the map; the
window of the panel is the 9x9 blocks around the party and the atlas is the
whole seen map) is closed by the decision of the operator of 18.12: nothing
to change (C018, the waves W42.86 and W42.88).  By the decision of the
operator of 17.12 the save of the pass is not repaired; the mines are played
from the start.
