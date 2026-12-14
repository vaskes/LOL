# Changelog

The history of the port of *Lands of Lore: The Throne of Chaos*.

Every entry is a commit of the repository: the kind of the commit and its
title are the header of the entry, the rest of the message of the commit is
the text under it.  The releases are the tags of the repository: the note of
a release is the message of the commit of its tag.

The file is made by the tool `tools/make_changelog.py` out of the history of
the repository:

    python3 tools/make_changelog.py --out CHANGELOG.md

## Unreleased

The commits that are after the release v0.1.2.

### 2026-12-14

- **feat(assets)** — the files of the pipeline of the sequence and the tool of the manifest of the factor 4 come into the tree (`71da7af4`)
  the script upscale_sequence.py and the file seedvr2_4k_sequence.json of the pipeline of SeedVR2 (the pass of the members of the pack one after the other, with the guard of the size of the picture) and the tool tools/make_x4_manifest.py (it adds the columns png_x4, width_x4 and height_x4 to the manifest of the pack: the member that has no picture of the factor 4 yet gets the empty columns, and the runtime draws it out of the picture of the factor 1); the manifest of the factor 4 of the whole pack holds 23263 members, 16343 of them have a picture of the factor 4 and 6919 have none; nothing of the code of the port is changed (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.39 holds the decision of the operator after the look at the result (`71025a9c`)
  the set of the diffusion is not to be touched, and the CPS in the factor 4 of the diffusion (the 136 files of SeedVR2 in game/graphics/png_x4/CPS) is accepted, so the group CPS is closed with the diffusion and the pass of the ESRGAN over it is not to be run over these files; the group WSA has no set of its own yet (the 2518 files of the pass of the ESRGAN were thrown away with gan_x4, the group can be passed again into png_x4/WSA when the operator says so); nothing of the code of the port is changed (Mavis, 2026-12-14)

- **feat(assets)** — the workflow of the operator over the group SHP comes into the tree (`843b9e8d`)
  the file esrgan_pocketmonsters_api.json (the standard node of ComfyUI, the gluing of the alpha by JoinImageWithAlpha), the note of the wave W42.39 holds the comparison of the two chains (the same 40 files of the group SHP passed by both chains: 0 differing pixels, the maximum of the difference of a channel is 0, the node of the gluing changes only the assembly of the tensor of four channels) and the measurement of the alpha of the result over 1384 files (52382528 pixels: the alpha differs from the nearest in 7.02%, the pixels with a half alpha 6.70%, the halo outside the silhouette 2.84%, the blur inside 4.18%, the black specks of the model of three channels are not here: 29686 of 5030528 pixels of the edge are black, 0.59%, the price is the soft fringe: 3760958 pixels of the edge came with a half alpha); the decision of the operator: the set of the upscales goes into game/graphics/png_x4 (CPS, SHP, WSA) and the set game/graphics/gan_x4 is thrown away (1.4 GB: CPS 136, WSA 2518, SHP 2045), the run of the group SHP is continued in png_x4/SHP with --skip_existing (2045 files done, all of them whole, the speed is 0.29 s a picture), the paths of the pipeline and of the viewer are corrected to png_x4, nothing of the code of the port is changed (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.38 holds the decision of the operator: the run of the ESRGAN over the pack is stopped, it interferes and it is of no use at the moment (`b69b9a6f`)
  the state of the run is recorded (the group CPS is done in 136 of 136, the group WSA is at 2518 of 6294, the group SHP has not started, 1334 MB in game/graphics/gan_x4), the runner of the stages is killed, the queue of the server is cleared, the video memory of the card is free again, the container of ComfyUI stands for the operator to look at the files of the workflows and of the nodes in /home/vaskes/esrgan_wf, the measurements of the alpha and the comparison of the two models are in the note of the wave W42.37, nothing of the code of the port is changed (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.37 holds the two workflows of the ESRGAN of the pixel art that the operator has ordered (`7d120368`)
  4x PixelPerfectV4 (Mutin Choler) over the group CPS and the group WSA and 4x PocketMonsters-Alpha (Joey) over the group SHP, where the alpha matters; the models are installed (the first by the downloader of the OpenModelDB, the second by the mirror of HuggingFace: its sha256 is the sha256 of the OpenModelDB), and the nodes of the tree carry the alpha, because the node of ComfyUI loses it (it separates the alpha and gives the RGB to the model, and it makes the alpha bigger with the bilinear filter: the pack has the alpha in 1330 of the 6294 frames of the WSA and in 10750 of the 11768 members of the SHP, and it is binary in the whole pack); the measurement of the result: the alpha of the way with the nearest neighbour comes out exact (0 of the 138240 pixels differ, 0 of the half alpha), the model with the alpha in the box gives 9.2% of the pixels of a sprite a half alpha; the speed is 0.18 s a picture, the whole pack is about an hour against the 125 hours of the diffusion; the open decisions are the matte of the transparent pixels before the model, the binarization of the alpha after it, and the way of the group SHP (Mavis, 2026-12-14)

- **fix(assets)** — the nodes of the pipeline keep the alpha (`2f4a6115`)
  the node of ComfyUI loses it: it separates the alpha of the picture, gives the RGB to the model and makes the alpha bigger with the bilinear filter, so the transparent parts come black, and the pack of the game has the alpha in 1330 of the 6294 frames of the WSA (21%) and in 10750 of the 11768 members of the SHP (91%); the node of the tree gives the whole picture to the model when the model takes four channels (4x PocketMonsters-Alpha) and keeps the alpha with the nearest neighbour when the model takes three (4x PixelPerfectV4), and it does the tiling of four channels itself (the helper of ComfyUI builds the result with three channels); the measurement of the result: the alpha of a WSA frame comes out exact (0 of the 138240 pixels differ from the nearest, 0 of the half alpha), the model with the alpha in the box gives 7077 of the 77280 pixels of a sprite a half alpha (the halos); the two workflows of the tree go through the new chain, the node of the tree lies in the folder of the pipeline with the script of the install (Mavis, 2026-12-14)

- **feat(assets)** — the pipeline of the ESRGAN of the pixel art (`7502af64`)
  the two workflows of the operator: 4x PixelPerfectV4 (Mutin Choler) for the group CPS and the group WSA through the node of ComfyUI, and 4x PocketMonsters-Alpha (Joey) for the group SHP where the alpha matters, through the two nodes of the package of the tree (Load Image (RGBA) and Upscale Image (using Model, RGBA in one pass)): the node of ComfyUI refuses the model with the alpha in the box (it separates the alpha and gives the RGB to the model, and the helper of the tiling builds the result with three channels), so the package carries the load of the RGBA and the tiling of four channels; the wrapper talks to the server of ComfyUI over its API with the standard library of Python (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.34 holds the decision of the operator about the target of the graphics: the port stays at 320x200, the upscale of the pack is not needed by it (`d3861d43`)
  the host scales the frame of the game (320x200) with the nearest neighbour and the engine composes into the pages of 320x200, so a pack at x4 is not in the serving path of the port; the pilot of the GAN-SR is not run, the state of the stopped run is kept as the reference of the comparison (png_x2 6215 pictures, png_x4 137, png_x8 136), the section of the regeneration of the graphics of the release 0.1.2 says it now, nothing of the build is changed (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.33 holds the decision of the operator: the direct pass of SeedVR2 is stopped (`7f5f1c3f`)
  the diffusion upscalers lean on the prior knowledge of the normal pictures and paint the details, and at 56x96 (the most common size of the sprites of the pack: 56x95 in 2048 pictures, 56x96 in 1664) the prior rewrites the sense of the picture, the Lanczos before it only harms, the diffusion class starts at 256-512 px of the input; the class of the tasks of the pixel art is a GAN-SR trained on the pixel art (4x PixelPerfectV4, 4x PocketMonsters-Alpha, 4x Skyrim Alpha, 2x Gen5 Alpha, 8x Sphax Alpha NN, the models that know the dithering) and the deterministic filters (xBRZ, NXbrz, ScaleFX, HQnx) with the hybrid of the nearest x2 and a light GAN pass; the process of the upscaler is killed, the runner is killed, the queue is cleared, the container of the server is stopped, the state of the run is recorded (png_x2 6215 pictures, png_x4 137, png_x8 136), nothing of the build is changed (Mavis, 2026-12-14)

- **docs(port)** — the notes of the releases 0.1.1 and 0.1.2 keep no notes of the testing (`00fb2e3f`)
  the log of the reports of the tester is moved into the file of its own, HUMAN-TESTS.md, which both notes of the releases point to: the note of the release 0.1.1 (W42.17-RELEASE-0.1.1.md) keeps a link instead of the section of the human tests (the waves of the report and the known item of the report move into the log), the note of the release 0.1.2 (W42.23-RELEASE-0.1.2.md) points to the new name of the log, the log holds 141 lines, nothing of the reports is lost, nothing is changed in the build (Mavis, 2026-12-14)

- **docs(port)** — the log of the human tests of the build 0.1.2 is moved into the file of its own (`81c2ff0b`)
  the log of the reports of the tester is already long and it grows with every report, so it is kept out of the note of the release: the note of the release W42.23-RELEASE-0.1.2.md keeps the section of the human tests as a link to the new file W42.23-HUMAN-TESTS-0.1.2.md, which holds all of the log (the note goes from 9777 to 4425 bytes, the log holds 122 lines), the notes of the waves keep the reports as they came, nothing of the log is lost, nothing is changed in the build (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.32 holds the places of the green skull, the clarification of the operator (`06910d09`)
  the item of the report of the wave W42.29 (the second green skull out of the wood hollow of the Opinwood) is closed: in the Opinwood the green skull is in a tree trunk and it spawns randomly, in the upper Opinwood it is in a chest, and the second green skull of the chest is not a bug but a rare second drop of the item; the note of the wave W42.29 and the section of the human tests of the release 0.1.2 point to the note of the wave, nothing is measured, nothing is changed in the build (Mavis, 2026-12-14)

- **fix(screen)** — the frame of an animation that the screen cuts is drawn the way of 1994 (`92efd8e5`)
  the spell of the lightning had no animation on the first two levels of the spell: the members LITNING1.WSA and LITNING2.WSA carry the offset 15 in their header, the frame of them is 224 pixels wide and it is drawn at x=108, so it goes past the right edge of the screen (320 pixels), and the path of true colour refused such a frame instead of cutting it the way the path of 8 bit of 1994 does; the frame of the pack is now drawn with the cut of the screen and the source of the figure of the pack is moved by the cut (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.30 holds the report of the tester about the animation of the spell Lightnint (`fe4f56ab`)
  the report (14.12.2026, 06:04) as it came: a common bug, the animation of the spell Lightnint works on the level 3, but on the levels 1 and 2 there is no animation at all, the screen only flashes; the item is recorded as it came, nothing is measured, nothing is changed in the build and nothing is looked into during the wave of the tests (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.29 holds the report of the tester about the Opinwood (`88ec67d3`)
  the report (14.12.2026, 05:58) as it came: the Opinwood is completed and no bugs are marked, but a second green skull comes out of the wood hollow, a rare thing but not impossible; the report gives the steps to reproduce it (get the first one from a chest in the upper Opinwood, kill a worm, complete the Opinwood -- the second green skull is there); the report is recorded as it came, nothing is measured, nothing is changed in the build and nothing is looked into during the wave of the tests (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.28 holds the report of the tester about the upper Opinwood (`dc4fa0f5`)
  the report (14.12.2026, 05:32) as it came: the part of the upper Opinwood before the barrier of Scotia is completed and the report marks no bugs; the report is recorded as it came, nothing is measured, nothing is changed in the build and nothing is looked into during the wave of the tests (Mavis, 2026-12-14)

- **docs(repo)** — the human tests of the release 0.1.2 hold the report of the tester about the swamp of Gorkha (`4adb7410`)
  the report (14.12.2026, 04:44) as it came: the swamp of Gorkha is completed, the helm is exchanged for the Ruby of Truth, the animation of the shaman is mostly ok but the first frames of the animation are absent, the weapon dealer is ok, and the two issues of the wave are fixed (one crash and the pit of the swamp); the file of the changelog is made by the tool tools/make_changelog.py out of the history of the repository (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.27 holds the report of the tester about the swamp of Gorkha (`635d4979`)
  the report (14.12.2026, 04:44) as it came: the swamp of Gorkha is completed, the helm is exchanged for the Ruby of Truth, the animation of the shaman is mostly ok but the first frames of the animation are absent, the weapon dealer is ok, and the two issues of the wave are fixed (one crash and the pit of the swamp, the wave W42.26); the report is recorded as it came, nothing is measured, nothing is changed in the build and nothing is looked into during the wave of the tests (Mavis, 2026-12-14)

- **docs(repo)** — the changelog holds the new commits (`bdf298d9`)
  the file is made by the tool tools/make_changelog.py out of the history of the repository, and the note of the wave W42.26 (the pit of the swamp: what it is and why it was not drawn) is in it now (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.26 tells what the pit of the swamp is and why it was not drawn (`4fc20e7d`)
  the pit of the swamp (the level 11) is the set of the blocks whose wall type is one of 61..65 (17 blocks), the decoration of these wall types is the puddle with the lily pads (the records 1, 8, 9, 10 and 11 of SWAMP.DAT, the shapes 1, 4, 5, 10 and 13 of SWAMP.SHP), the script of the level animates them with the call olol_updateBlockAnimations2 and its five frames 61..62..65, and the map draws the symbol 11 of AUTOBUT.SHP (the black X, the legend of the level names it PIT) because the wall types carry the automap 11; the call had lost its list of the frames (the wave W42.25), so the engine set the wall type of the blocks to a garbage value (0 for the pit blocks, 0, 6, 170 and 244 for the torches) - the wall type 0 has no decoration and the automap 63 of it is the symbol 31 (nothing), so the puddle was not in the scene and the cross was not on the map; the save of the operator (saves/lol.042, the save SWAMPBUG of 14.12.2026 02:46) holds the fingerprints of the defect in its state of the walls (17 blocks with the mask 61 and 10 blocks with the masks 27, 29, 177 and 239), and the fix of the wave W42.25 is in the translations of the scripts, so a restart of the game is enough and the save of the operator is good as it is; the measure on the kit: the puddle of the pit is drawn and it animates (the two frames differ in the zone x=164..261, y=80..150 of the screen), the black X of the pit is drawn next to the marker of the party on the map, the legend of the map reads FOREST and PIT, and the warnings of the engine are 0 (Mavis, 2026-12-14)

- **docs(repo)** — the changelog holds the new commits (`31be1e42`)
  the file is made by the tool tools/make_changelog.py out of the history of the repository, and the fix of the frames of the animation (the wave W42.25) is in it now: the translation of the scripts keeps the list of the frames that the call olol_updateBlockAnimations2 reads (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.25 tells the frames of the animation that the translation of the scripts lost (`2924edf7`)
  the call olol_updateBlockAnimations2 reads the frames of the animation at the cell 4 + the number of the frame, and the number of the frames is the fourth argument of the call, so the signature of the call (the constant indexes of the body only) left the frames out of the context of the call; the measure: the translations before the fix warn 14361 times (the line 1890) in one run of the swamp, the translations after the fix warn 0 times, the oracle of the EMC of 1994 warns 0 times, and the gate of the trace of the runtime is ok (5 scripts, 986 runs, 3602288 calls of the engine) (Mavis, 2026-12-14)

- **fix(script)** — the translation of the scripts keeps the list of the frames of the animation (`661b0da6`)
  the signature of the call of the engine counts the cells of the stack by the constant indexes of the body of the call, and the body of olol_updateBlockAnimations2 reads the frames with a variable index (the cell 4 + the number of the frame), so the frames of the animation were left out of the context of the call and the engine read them past the end of the stack (the warning of the line 1890, 14361 times in one run of the swamp, and the wrong type of the wall of the block); the table CALLS_WITH_A_LIST of the tool tools/script_ids.py names the calls of the engine that read a list and says how the length of the list is known (the marker of the end of the list for olol_countSpecificMonsters, the fourth argument of the call for olol_updateBlockAnimations2), and the translator counts the cells of such a call (Mavis, 2026-12-14)

- **docs(repo)** — the changelog holds the new commits (`8eb1c7c2`)
  the file is made by the tool tools/make_changelog.py out of the history of the repository, and the fix of the hang of the swamp (the wave W42.24) is in it now: the translation of the scripts keeps the marker of the end of the list of the types of the monsters, and the engine stops the read of the list at the top of the stack (Mavis, 2026-12-14)

- **docs(port)** — the note of the wave W42.24 tells the cause of the hang of the swamp and the measure of it (`676b4611`)
  the call olol_countSpecificMonsters reads the list of the types of the monsters up to the marker of the end of the list (-1), and the translation of the scripts lost the marker, so the engine read past the top of the stack and spun for ever; the probe of the check puts the call of the engine into the translation of the level (LEVEL11.INF, the function 1024) with a context of one cell (as the broken translation made it) or of two cells (as the EMC of 1994 made it): the binary without the guard hangs with the broken translation (236724236 warnings of the lines 1868 and 1869 in 90 seconds), and the three other runs go on without a warning of the lines 1868 and 1869 (Mavis, 2026-12-14)

- **fix(engine)** — the count of the monsters of a type stops at the end of the stack too (`9bc46e68`)
  the list of the types of the monsters is read out of the stack of the EMC up to the marker of the end of the list (-1), and a translation of the scripts that loses the marker made the engine read past the end of the stack for ever; the read stops at the top of the stack now (the line of the read moved from 1868 to 1874, and the warning of the other defect of the same kind, the call olol_updateBlockAnimations2, moved from 1884 to 1890) (Mavis, 2026-12-14)

- **fix(script)** — the translation of the scripts keeps the marker of the end of the list of the types of the monsters (`914e1b4b`)
  the signature of the call of the engine counts the cells of the stack by the constant indexes of the body of the call, and the body of olol_countSpecificMonsters reads the list with a variable index, so the marker of the end of the list (-1) was left out of the context of the call and the engine read the list past the top of the stack (the safe read of the state of the EMC warns and answers zero, and zero is not the marker, so the engine spun for ever -- the hang of the swamp of the report of the operator of 14.12.2026, 02:25); the table CALLS_WITH_A_LIST names the calls of the engine that read a list, and the translator counts the cells of such a call up to the marker, and the marker is one of the cells of the context (ctx[2] = -1) (Mavis, 2026-12-14)

### 2026-12-13

- **docs(repo)** — the changelog holds the new commits (`916afcd5`)
  the file is made by the tool tools/make_changelog.py out of the history of the repository, and the report of the tester of the cave of Draracle is in it now (Mavis, 2026-12-13)

- **docs(port)** — the release notes 0.1.2 hold the next report of the tester (`a522939c`)
  the report of 14.12.2026 (02:32): the cave of Draracle is completed and the animation of Draracle is ok; all the animations of the scene are preset (the arm, the eyes, the close-up portrait, the cloaked figure); the one item is a minor bug: two frames of the animation of the feet are absent -- accepted by the tester; the report is recorded as it came, nothing is measured and nothing is changed in the build (Mavis, 2026-12-13)

- **docs(repo)** — the changelog holds the new commits (`1d13bb06`)
  the file is made by the tool tools/make_changelog.py out of the history of the repository, and the report of the tester of the forest of the north is in it now (Mavis, 2026-12-13)

- **docs(port)** — the release notes 0.1.2 hold the next report of the tester (`3133e637`)
  the report of 14.12.2026 (02:26): the forest of the north is completed, and the animation of the boatman in the bushes does not really have Victor, only a boat; the animation of the boatman is correct until he speaks; the speaking animation is also absent; the reports of the tester are recorded as they come -- nothing is measured, nothing is changed in the build and nothing is looked into during the wave of the tests (Mavis, 2026-12-13)

- **docs(repo)** — the changelog holds the new commits (`5c260086`)
  the file is made by the tool tools/make_changelog.py out of the history of the repository, and the report of the tester of the cave of Draracle with the state of the gates is in it now (Mavis, 2026-12-13)

- **docs(port)** — the release notes 0.1.2 hold the next report of the tester and the state of the gates as they are measured now (`2f04a4e6`)
  the report of 14.12.2026 (02:21): all the levels of the cave of Draracle are completed, the way of the emerald is taken, the way of the sapphire is blocked as the game intends it, the forest of the north is completed, no bugs, and the one item of the report is the death animation of TIM.WSA (a minor bug, accepted by the tester); TIM.WSA is the movie of the cinematic TIM1.TIM (24 frames of 176x120, the container O02B.PAK, over the background TIM.CPS into the page), and the death of the finale is another member (DEATH.WSA, 58 frames of 320x200, over DEATH.CPS); the gates of the tree are written as they are measured now: the pack is the pack of the reference (18198 pictures, byte for byte, 0 missing, 0 extra, 0 changed) and the gate of the palettes does not know the format of the pack of the release 0.1.1 yet (2952 problems of the size on the pack of the kit, where the note of the wave W42.14 had 34 problems on the pack before the bake) -- the gate has to be taught the new format (Mavis, 2026-12-13)

- **docs(repo)** — the changelog holds the new commits (`eaf6aa69`)
  the file is made by the tool tools/make_changelog.py out of the history of the repository, and the report of the tester of the cave of Draracle (the notes of the release 0.1.2) is in it now (Mavis, 2026-12-13)

- **docs(port)** — the release notes 0.1.2 hold the next report of the tester (`6bd6befe`)
  the report of 14.12.2026 (01:05): 'test report Draracle Cave 1 completed no bugs, Lora obtained'; the cave of Draracle is the level of the pods (the background PODS.CPS of the level 7) and the cave of the witch (the background DRARACLE.CPS of the level 8, the scene with the five movies over one background: DRA_FACE, DRA_HAND, DRA_FOOT, FIRE and TOADY -- the hard case of the analysis of the backgrounds, the wave W42.6), and Lora is the movie LORA_S.WSA over the background of the pods at (280,48) with the member LORA_L.WSA of the same container; the tester reached her and the game kept its state: no bug (Mavis, 2026-12-13)

## v0.1.2 — 2026-12-13

the file is made by the tool tools/make_changelog.py out of the history of the repository, and the notes of the releases 0.1.1 (the report of the tester) and 0.1.2 (the port of the test wave) are in it now (Mavis, 2026-12-13)

### The commits of the release

- **docs(repo)** — the changelog holds the new commits (`a68b46bd`)
- **docs(port)** — the notes of the release 0.1.2 (`14897b58`)
- **docs(port)** — the notes of the release 0.1.1 hold the report of the tester (`4b1d93ab`)
- **docs(repo)** — the changelog holds the new commits (`4b3c6e25`)
- **docs(port)** — the acceptance of the tester (`eee00e16`)
- **docs(repo)** — the changelog holds the new commits (`442ee58b`)
- **docs(port)** — the note of the wave W42.21 and the script of the item on the ground (`cf271215`)
- **fix(port)** — the item on the ground is picked up (`8365643b`)
- **docs(repo)** — the changelog holds the new commits (`4dd5117d`)
- **fix(port)** — the actor of the scene is found by the copy of its container (`8c868683`)
- **docs(repo)** — the changelog holds the new commits (`ec5f0673`)
- **docs(port)** — the note of the wave W42.19 holds the correction of the line of the log and the crash of the tavern (`9bf408d5`)
- **docs(repo)** — the changelog holds the new commits (`d6a39120`)
- **docs(port)** — the note of the segfault of the port (`15dbce49`)
- **docs(repo)** — the changelog holds the new commits (`6a902fc0`)
- **fix(port)** — the figure that the pack did not serve is not drawn by the draw of 1994 (`75db77ef`)
- **docs(repo)** — the changelog holds the new commits (`0c00d266`)
- **feat(tools)** — the viewer of the graphics finds the folders of the upscales and makes tabs of them (`757765f7`)
- **feat(assets)** — the picture of the upscale can be put back into the palette of the original (`ab61e81e`)
- **docs(assets)** — the sharp model of ByteDance Seed is softer, not sharper, on the sprites (`4cc696e2`)
- **feat(assets)** — the model of the upscale is the fattest one of the kit, and it is the same model (`6f7e8928`)
- **docs(assets)** — the measurement of the math x4 before the model is in the README of the pipeline (`e5e41a8f`)
- **feat(assets)** — the picture can be scaled by the math before the model sees it (`ba7d7409`)
- **fix(assets)** — the monster grows by the factor in every direction, the limit of the node squeezes it no more (`7c8cb308`)
- **fix(assets)** — the plan of the upscale counts the even numbers, as the node does (`29cc947a`)
- **feat(assets)** — the neural pipelines of the assets get a folder of their own (`56681c67`)
- **feat(tools)** — the upscale of the graphics of the port with the workflow of ComfyUI (`1893c1db`)
- **docs(repo)** — the changelog of the project is made out of the history of the repository (`9593e713`)
- **fix(port)** — the swap of the tree in the build of the player is checked and it never puts one tree inside another (`ddaaea8d`)
- **docs(port)** — the note of the wave W42.18 and the reference of the pack of the whole sprites of the monsters (`da0b7fc3`)
- **fix(port)** — the pack holds the whole sprites of the subclasses that the game really spawns (`69077571`)
- **build(port)** — the gate of the whole sprites of the monsters is in the gates of the tree (`b690585e`)
- **docs(port)** — the note W42.18 and the reference of the pack of the whole sprites of the monsters (`ccaf56ff`)
- **fix(port)** — the gates of the tree know about the whole sprites of the monsters (`4b5f6ac5`)
- **feat(port)** — the pack holds the whole sprite of every subclass of the monster, and the runtime draws it (`9b536ac2`)

## v0.1.1 — 2026-12-13

the criterion of the waves said "the picture is the same picture": from this release the identity of the pixels with the game of 1994 is sacrificed, in order to regenerate and improve the graphical content of the game -- the palettes are gone from the graphics (the paletted content cannot be passed through the external upscalers or through the neural generation) and the WSA are baked with their backgrounds, for the same purpose; the note W42.17 holds the state of the release and the gates of the tree are green on it (Mavis, 2026-12-13)

### The commits of the release

- **docs(port)** — the release 0.1.1 (`e69939fc`)
- **feat(port)** — the tables of the decoder of the text and the reference of the pack are in the repository (`a72c74b9`)
- **docs(port)** — the note W42.15: the resync after the clean of the repository (`4d8ea726`)
- README, NOTICE and the note of the W40: the research positioning at the order of the operator -- the legal and the trademark disclaimers at the top of the README, the frozen research artifact instead of the playable game, the research purpose at the end of the NOTICE, and the testable criterion of the clean build (`067c3031`)
- README, NOTICE and the notes of the waves: the statement of the licence of the content is removed at the order of the operator -- every mention of CC BY-NC 4.0 is gone from the repository, the code stays under the GPLv3 (`26a8060a`)
- tools/graphics/scene_census.py, docs/port/notes/W42.14-PALETTES.md: the palettes of the review of the operator of 2026-12-13 (13:29) -- the healing of the game of 1994 is drawn with the tables of the transparency that the engine builds from the palette of the effects (LoLEngine::createTransparencyTables reads FXPAL.COL and the picture FXPAL.SHP), and the slots 2..5 of FXPAL.COL are the white, the pale yellow, the yellow and the orange, so HEAL.SHP and HEALI.SHP take col.FXPAL.COL and the healing is not red (the operator); the ice of the spell is drawn on the tinted screen (LoLEngine::processMagicIce, the tint tpal: r = 0, g = the average, b = min(2*average, 63)), and neither the palette of the level nor FXPAL.COL can serve ICE.SHP (the slots 23..27, 41..44 and 75..85 are magenta in both), so ICE.SHP takes ice.ICE.SHP, the palette of the general layer with the tint of the ice; the monster WRAITH.SHP carries a palette of its own (the picture 16 of the shapes, the table of 3x14 of the remap of the slots: 43->70, 44->71, 82->72, 83->73, 84->74, 85->63, 86->64, 87->1, loadMonsterShapes of the upstream), so it takes mon.WRAITH.SHP; the magenta of the glass of the windows of YVEL1.SHP is the slot 104 of the palette of the level 22, the only magenta slot of the thirty levels, and the same glass is in the accepted YID2OPN.WSA, so YVEL1.SHP is not touched; APARITIN.SHP and TCABAL.SHP carry no picture of the palette and take the palette of the level, so they are not touched; the accepted members are not touched: the pack of the tree of the operator (10534 PNG) and the new pack differ in 52 files only (HEAL.SHP 4, HEALI.SHP 28, ICE.SHP 3, WRAITH.SHP 17), and the gates of the tree are the ones of the accepted pack (the palettes: 7646 pictures, the 34 problems in DARK.WSA and TIM.WSA; the page of the WSA: ok; the cinematics: ok) (Mavis, 2026-12-13) (`501d6a43`)
- tools/graphics/scene_census.py, lolcore/game/sound/sound_lol.cpp, docs/port/notes/W42.13-SOUND-AND-PALETTES.md: the sound of the closed way and the palettes of the review of the operator of 2026-12-13 -- the levels ask for the sound of the closed way 69 times (the opcode olol_printMessage with the string 16447 and the sound 19 in the third place of the stack), the tables of the sounds of the game of 1994 carry no file of the voice for the track 19 (the index of the voice is -1: the game of 1994 played it on the tables of the MIDI and of the speaker of the PC, and the port has no MIDI), so the port was silent at this place; the game of 1994 carries the sound of the hit of a wall (the track 135, the file sfx/voc.pak/WALLHIT.wav), and the track 19 plays it now; the palettes of the members of the list: PORTCLLS.WSA -> scn.KEEP (the portcullis lives in O01D.PAK, the pack of the level 1, and LEVEL1.INI names the scenery of the keep, and the key scn.CAVE1 of the wave W42.10 was the palette of the caves of the level 5 that the operator named wrong), FACE01..FACE09 -> scn.CHAR.CPS (the portraits are cut out of the picture of the screen of the choice: the indices of the pixels of FACE01, FACE05, FACE08 and FACE09 are found in CHAR.CPS and not one of the nine faces is in a picture with another palette, and the key pub652 was the palette of that screen in a moment of a fade, so the faces came out dark), AUTOBUT.SHP -> scn.CHAR.CPS (the tips of the arrow of the compass are drawn with the slots 192..195, and the general layer keeps those slots in reserve in magenta, while the picture of the pedestal holds the colours of the arrow), SITEFLAG.WSA -> pub454 (the key of the accepted pack: the census measured the palette of the fade in of the intro, and a build from the tree must not change an accepted member) and DOOR.SHP -> scn.GENERAL (the rule of the 01:37, which the slots of the door confirm: all six of them are in the upper half, the half of the general layer); the census of the scenes is run the way the pipeline of the tree runs it, with the layer of the language (--extra-pak-dir game/_iso/DATA/ENG): without it the palette that RICH1 carries is not measured, the correction of RICHARD1 and RICHARD3 does not resolve and the 51 pictures of those two members come out with the palette of the level; the pack is baked again (521 members, 10534 PNGs, 12086 rows of the manifest, 0 errors) and the diff of the manifest against the accepted pack touches only the members of the review (the portcullis, the nine faces, the button of the pedestal and the door of the finale), Mavis, 2026-12-13 (`be836bd4`)
- tools/graphics/scene_census.py, docs/port/notes/W42.10-PALETTES.md: the main of the repository returns to the tool of the census of 01:37 -- the correction of the operator has to override the key that the census has built for a member (the portraits of the credits RICHARD1/RICHARD3 carry no palette of their own, and the correction gives them the palette of RICH1: own.RICH1.WSA.pal), and without that the fresh build of the tree loses the correction and the pack of the tree differs from the accepted pack in fifty-one pictures of the members of the WSA, so the main keeps the tool of 01:37: the fresh build gives the accepted pack in 12079 of 12086 pictures (the door of the credits of the finale, which the operator called unchanged, takes the palette of the general layer, and the flag of the intro SITEFLAG.WSA keeps the fallback, six pictures) (`9fb62ae2`)
- tools/graphics/scene_census.py, docs/port/notes/W42.10-PALETTES.md: the rollback of the waves of 2026-12-13 on the main of the repository -- the arbiter has rejected the wave of the palettes (the census of the scenes read the listings of the scripts of the levels from the tracked folder of the tree, and that folder holds three of the sixty listings, so the keys of the palettes of the members changed and the baker moved the pixels of the accepted members into the colours of the wrong palettes), and the accepted state of the tree is the wave of the 28 members, so the main goes back to it: the tool of the census and the note of the wave of 01:37 return to the state of 01:06, and the pack that the tree bakes is the accepted pack (12080 of 12086 PNGs are identical to it) (`072260d4`)
- lolcore/game/sound/sound_lol.cpp, tools/graphics/scene_census.py, tools/kyra/run_port.sh, docs/port/notes/W42.12-SOUND-AND-PALETTES.md: the rollback of the wave of the palettes of the report of the operator of 2026-12-13 -- the arbiter has rejected the palettes of the wave and the pack of the wave was a regression over the whole pack and over the accepted WSA: the census of the scenes read the listings of the scripts of the levels from the tracked folder of the tree, and that folder holds three of the sixty listings of the levels, so the keys of the palettes of twenty-seven members changed (the faces, the auto button, the portcullis and the members that the arbiter had accepted: GAMESHP, ITEMICN, ITEMSHP, THROWN, FIREBALL, FXPAL, YID1OPN, YID2OPN), and the baker moved the pixels of them into the colours of the wrong palettes; this commit puts the four files of the wave back to the state that the arbiter has accepted, and the sound of the closed way is patched again on top of it, on the track 19 that the scripts really ask for (`e01e6cc2`)
- lolcore/game/sound/sound_lol.cpp, tools/graphics/scene_census.py, tools/kyra/run_port.sh, docs/port/notes/W42.12-SOUND-AND-PALETTES.md: the sound of the closed way and the palettes of the report of the operator of 2026-12-13 -- the track 2 that the 69 scripts of the levels ask for with the message [You can't go that way!] has no file in the tables of the sounds of the game of 1994 (the index of the voice is -1, the tables of the MIDI and of the speaker of the PC are 255), so the port was silent at this place; the game carries the sound of the hit of a wall (WALLHIT, the track 135, the file sfx/voc.pak/WALLHIT.wav) and the operator has asked for a sound, so the track 2 plays it; the keys of the palettes of the members are a build artefact (the folder of the census is not tracked by git), so a tree that is cleaned has no keys and the pack cannot be baked at all -- that is why the operator could not build and test: the census of the scenes is now a step of the pipeline (the mode census-scenes of run_port.sh), the pack makes the keys again when they are missing or older than the tools that write them, and the census reads the listings of the scripts of the levels from the tree (docs/port/scripts, tracked by git), so the pack of a clean tree is the pack of a full tree; the faces of the heroes (FACE01..FACE09) take the palette of the general layer and not the palette of a moment of a fade: the engine loads them into the page 3 of the screen and draws them with the palette of the screen of the level, and the faces use only the slots of the upper half, which is the half of the interface (PLAYFLD.CPS); the palette that the census measured (pub652) has no colour in common with the palette of the screen (13 colours of 173) and its colours repeat themselves, so the baker had to move 27 thousands of the pixels of a face and the picture carried the colour of the move -- the red and the green pixels of the report of the operator; the auto button takes the palette of the screen of the pedestal: the general layer keeps the slots 192..195 in reserve (they are magenta in the palette of the picture of the interface) and the tips of the arrow of the button are drawn with them (291 magenta pixels and 193 pixels of a slot that the baker has to move; now none of them); the portcullis of the level 1 takes the palette of the keep (LEVEL1.INI names KEEP), not the palette of the caves of the level 5 (CAVE1) that the operator called wrong (Mavis, 2026-12-13) (`f2c9dc10`)
- tools/graphics/scene_census.py, docs/port/notes/W42.10-PALETTES.md: the correction of the operator was dropped silently -- the loop of the corrections asked only the reader of the palettes of the game and the key of the general layer scn.GENERAL is a key the census builds itself, so the correction of the door of the credits of the finale (DOOR.SHP) was lost and the door kept the fallback pub568 (the palette of an arbitrary moment of the screen) and came out with the wrong colours, although the key stood in the table of the keys; now the corrections take the keys the census has built first and a correction whose key does not resolve is reported on the stderr instead of being dropped without a word -- the census of the scenes is run again (the table of the keys of the scenes changes in one row: DOOR.SHP pub568 -> scn.GENERAL), the pack is baked again (521 members, 10534 PNGs, 12086 rows of the manifest, 0 errors) and the gates of the tree are green (the palettes: 7646 pictures, 0 problems; the cinematics: ok); the five colours of the door are now the slots 212..217 of the palette of the general layer (Mavis, 2026-12-13) (`b8ea1d56`)
- the wave W42.10: the palettes of the 28 members of the list of the operator and the viewer of the graphics that does not fall over when the pack is not there (`436156ac`)
- tools/graphics/wsa-viewer/server.py, docs/port/notes/W42.10-PALETTES.md: the viewer of the graphics does not fall over when the pack is not there -- the pack is not tracked by git and a clean of the tree takes it away, so the viewer answered with a traceback instead of the assets of the pack; now it answers 503 with the reason and the recipe, and the pack of the kit is baked again (the census of the scenes writes the palette of every scene into the folder of the palettes that the baker reads, so the new key scn.GENERAL is in it and the colours of the members of the general layer are the colours of the layer, not the palette of an arbitrary moment) (Mavis, 2026-12-13) (`87572ce8`)
- the palettes of the 28 members of the list of the operator (the wave W42.10) and the workstate of the executor session (`0a0ce148`)
- tools/graphics/scene_census.py, docs/port/notes/W42.10-PALETTES.md: the palettes of the 28 members of the list of the operator -- the palette of the screen is built in two halves: the lower half is the half of the scene (the table of the colours of the level, the fourth table of the .VCN, or the palette of the picture of the background) and the upper half is the half of the general layer (the engine copies the table of the level into the lower half only and leaves the upper half of PLAYFLD.CPS alone), so the palette of a level is now the whole palette of the screen of the level and the 17 members of the general layer that the census has never seen drawn (the icons of the items, the shapes of the effects, AUTOBUT, FXPAL) take the palette of the screen of the layer (the new rule R8, the key scn.GENERAL) instead of the fallback pub568 (the palette of an arbitrary moment); the faces of the heroes of the screen of the choice carry no colour table, so they take the palette the census measured when it drew FACE05 (pub652, the operator: the palette of FACE05 is right); PORTCLLS takes the palette of the level 1 (it lives in O01D.PAK and the script of the level 1 plays it) and DOOR the palette of the general layer (the credits of the finale); the pack is baked again (521 members, 10534 PNGs, 12086 rows of the manifest, 0 errors) and the gates of the tree are green (the palettes: 7646 pictures, 0 problems; the cinematics: ok) (Mavis, 2026-12-13) (`ecde5160`)
- docs/port: the workstate of the executor session -- the handoff at the order of the operator, the wave absorbed into main and the tails closed by Mavis (`3752011e`)
- README and NOTICE: the credits of the executor of the asset wave -- Qwen4-35B-A3B, the dirty job of the WSA compositing (`b48d5ed0`)
- build_pack_colours, history_chain, scene_corrections, scene_overlays, check_scene_composites and the note W42.9: the three tails of the operator -- the griffin NORM sits behind the piece of the counter of the atlas of the empty tavern BRUNO_E.CPS (the game copies the piece out of the atlas over the characters, the copyRegion of sub_0E0F of LEVEL22, so the pack lays the piece over the frames of the composite: the new table tools/graphics/scene_overlays.tsv), the member of the scene is the screen area 320x128 of the empty tavern and not its whole 320x192 picture, the members of the histories are drawn over the drawing of the members that came before them (the order of the parts of the executable and the cases of the engine: the part 9 plays the member b of the history 6 over the member a and the part 23 plays the member e of the history 18 over the members a, b, c and d, and neither of the two parts restores the page before them, so the flag of the redraw is 0 for every member of tools/graphics/history_chain.tsv), and the apothecary NATHANL1/NATHANL2 gets his animation back in the game (the runtime binds the composite of a scene by the background, the member and the place, and the index of the graphics of the tree of the game held no composite of a scene at all, so the member was not drawn out of the pack at all and only the static face of the atlas NATHNIAL.CPS was on the screen; the index of the tree of the game holds 160 composites of the scenes now, and the run with the translation of the scripts in Lua draws the 24 frames of NATHANL1 out of the pack at 160,40) (Mavis, 2026-12-12) (`80d2668c`)
- **docs(port)** — the note W42.8: two facts more (`83fa22ce`)
- **merge** — the line of the operator (18f390c1, the revert of the demos analysis on the order of the operator) with the wave W42.8 (8a871bd, 456f9f2) (`aec2905d`)
- docs/port/notes/W42.8-TAILS.md: the note of the wave W42.8 -- the delivery of the work of the two last waves to the tree of the game (the tree of the stand was the tree of the executor: the builder of the executor holds none of the rules of the waves W42.7 and W42.8, the pack of 18:19 was baked by it, and the index of the graphics held no composite of a scene at all, so the game had nothing to draw the scenes from -- that is why only NORM changed in the game), the picture of the page of the history (the members of a history are drawn one after the other over the page of the book and the picture of the page keeps the drawing of the members before, so the pack holds the picture of the page; the last member of a history is a redraw over the parchment), the place of the engine of RETURN1 and RETURN2 (the place of the block of the TIM plus the x_add/y_add of the header, the way of the accepted finale: (136,87) and (52,35)), the empty tavern BRUNO_E.CPS of NORM, the window of the level of NATHANL1 and NATHANL2 (the piece 0,0,176,120 at 112,0) -- the measure: 80 members and 1549 pictures of 12086 changed, the geometry of 3 members, the gates of the stand and of the kit are green (Mavis, 2026-12-12) (`310621d9`)
- build_pack_colours, history_chain, check_scene_composites and scene_corrections: the four tails of the operator -- the members of a history of the game are drawn one after the other over the page of the book and the picture of the page keeps the drawing of the members that came before (the picture of HIST18C, HIST18D and HIST06B alone is a jumble of fragments: the deltas of a member are laid over the picture of the members before it), so the pack holds the picture of the page (the new table tools/graphics/history_chain.tsv: the order of the parts of the history of the executable and the play of the port, the last member of a history is a redraw and lays its deltas over the parchment); RETURN1 and RETURN2 stand at the place of the screen (the place of the block of LOLFINAL.TIM plus the x_add/y_add of the header of the member, the way of the accepted finale members RICHARDF, BLINK, DAWNFIN and GERON), so the composite of the scene is found by the runtime and the member is drawn over the background; NORM lies over the empty tavern BRUNO_E.CPS (the piece of the scene is 320x192, the crop of BRUNO.CPS at 128 rows was the artifact of the crop that the operator saw); NATHANL1 and NATHANL2 lie over the window of the scene (0,0,176,120) put on the screen at (112,0) (the atlas of NATHNIAL.CPS is wider than the window of the level and the window is what the game copies) (`18055c80`)
- **revert** — the demos analysis commit 4a503f0 is gone from git on the operator's order (`430daa5f`)
- demos analysis: three found demos vs production — loredemo 1993-07-14 GENERAL.PAK carries 23 never-released members (4 spell-demo movies + deathbed cutscene, 5 SCENE.CPS incl. the early title, ADTEXT pair, GOLDFONT, LOREDEMO track, 7 voices) decoded with the measured 1993 WSA mode (nf+1 frames, XOR chains, CPS palette), the CD demo is 1352/1366 members byte-identical (14 variants, no new content), the 1997 FTP pack holds the only digital score WAVs (CHASE 236s/KEEP1A 171s/SWAMP 179s/THEME1A 214s, 22050Hz 8bit) and six PATCH.RTP tables (payload format open); no production reference found missing (`bcca792d`)
- build_pack_colours, check_scene_composites, scene_corrections and the note W42.7: the tails of the operator -- the confetti of the history was the palette of the pack (fix_palette moved the slots that the picture uses, so the white of the drawings turned magenta and cyan; the composite path keeps the colours of the slots of the picture, the page path keeps the rule of the reverse lookup), the lay of the long chains follows the runtime of 1994 and the accepted finale (the variant rule of the chains longer than sixteen frames is gone; RETURN1 is the only member of the pack it touched), and NORM is the griffin of the tavern with the blue jug at (176,24) (the place is measured by the alignment of its frames over the background; the method reproduces the places of the scripts for CLIFNORM and FRANK_B exactly) -- the pack is baked again (75 members and 1497 pictures changed, 11 members visibly) and the four gates are green (Mavis, 2026-12-12) (`aed75818`)
- sequences_lol, build_pack_colours, scene_corrections and check_scene_composites: the history bakes frame by frame over the parchment -- the engine marks the movies of the HistoryPlayer as composites, the pack holds the whole picture of 1994 under the palette of the movie, and the variant rule of the long chains spares the chain-encoded history family (RETURN1 keeps the base-relative lay) (`ab4a4d1b`)
- build_pack_colours and check_scene_composites: a delta chain longer than sixteen frames lays every delta over the background alone -- the cumulative lay drifts to a jumble by the last frame (RETURN1, 64 frames: a clean ship at frame 0, a blob of yellow noise by frame 63, the vision verdict), and the short chains keep the cumulative lay (the accepted finale members of 12-14 frames, RETURN2, TAPPING, NORM) (`f26c351e`)
- **scene_corrections** — the place of NORM moves to the patron side of the counter (`14d408a8`)
- build_pack_colours, check_pack_palettes and check_wsa_page: a page member that carries the first frame of its own holds the whole frames of the reconstruction in the pack (TIM, PUMP1-5, DARK), the gates mirror the flip, and the page gate measures the deltas of the history movies (`e892f77e`)
- **scene_corrections** — NORM.WSA is laid over the tavern of BRUNO.CPS at the place of its family (`2442d565`)
- build_pack_colours, wsa_composite and check_pack_palettes: the history menu movies are page members -- the engine opens them with the page bit and XORs the pictures of the pack into the page, so the pack holds their deltas, and the one rule of is_page_member keeps the builder and the gate in sync (`2a3fceeb`)
- **scene_corrections** — NATHANL1 and NATHANL2 take the coordinates of the engine's decode (`5dacc2e4`)
- build_pack_colours and check_scene_composites: a movie that carries no first frame of its own is a chain of deltas over the page, the bake folds it over the picture of the background instead of decoding it over an empty base (`f08c4b2d`)
- **build_pack_colours** — the palette of the key of a member wins over the palette of the picture of its background, the game draws the movie with the palette of the screen (`df8cb8fa`)
- **build_pack_colours** — the re-bake removes the pictures of an older layout, the pack holds the frames of this build only (`c65cd5ee`)
- **scene_corrections** — ACCEPT renders over the pedestal of the level 8 (the operator's ruling), at the place of its call (LEVEL8 0C31, 112, 24) (`168db3d8`)
- **scene_census** — the pumps of the level 12 take the palette of the screen of the level (scn.URBISH), not the palette of PUMP.CPS (`0eaf284a`)
- build_pack_colours and check_scene_composites: a member that carries a palette of its own draws with it in the composite, whatever its first frame (`999c883b`)
- **build_pack_colours** — the history scenes bake with the palette of BACKGND.CPS, not of their grey own (`522ff7ce`)
- **scene_census** — BIGVIC takes the palette of the DARKCOM scene, not TALAMSCA (`f167aa59`)
- **scene_census** — the ruby of the truth takes KING_LAY, the shroud takes LITEPAL3 (`08294344`)
- **scene_census** — the book of the keep takes TALAMSCA, the compass takes TAVERN (`e96c8a83`)
- **scene_census** — the CPS/PAL palette of a scene is the full 256 colour VGA palette (`3729cba1`)
- **scene_census** — SCROLLE/F/G return to TALAMSCA.CPS (the operator: SCROLL.CPS was a regression) (`a7f8966d`)
- tools/graphics/wsa-viewer: the GFX viewer of the pack, transferred from Mavis (`6b19d598`)
- **scene_census** — W1/W2 of the palette hypotheses (`c3dc5ea5`)
- **scene_census** — the palette corrections of the operator (the build review) (`58c63df3`)
- **scene_census** — the col. palettes are the 6 bit VGA of the game, expanded to 8 bit (`6cb80eaa`)
- **scene_census** — the palette of a member from the game data (the section 10) (`9e0f39bb`)
- scene composites: the first_frame rule of the palette of the movie -- a member with a first frame of its own is self-contained and drawn with its own palette; a member without a first frame is deltas over the page of the CPS and drawn with the palette of the CPS. Fixes RICHARDF/BLINK (confetti -> clean), keeps RELEASED/TAPPING/HEAL/VICTOR/HAG2; the acceptance gate uses the same rule (127 composites, 0 problems) (`61745571`)
- **finale** — place the ending members at the engine place (`db7739b6`)
- finale composites: the ending members over their backgrounds (`3602b9e9`)
- finale composite: TAPPING (320x200, full-screen) over its same-name TAPPING.CPS at (0,0) -- the full-screen demon-on-the-steps ending scene, as the engine loads the CPS of the same name (`3b6e01e5`)
- finale composites: RETURN1 at (136,84) and RETURN2 at (48,32) over the full-screen RETURN.CPS -- the places decoded from the opcode-2 (cmd_initWSA: index, filename, x, y, offscreen, wsaFlags) of LOLFINAL.TIM; RETURN1 is the figure on the suspension bridge of the ending scene (`841013d8`)
- NATHNIAL.CPS cut to the painted room (0,0)-(220,118) -- the atlas (plant-tile column right of x=220, potion-bottle row below y=118, both on black) is removed; the room is the background at the screen origin and NATHANL1/NATHANL2 are laid at their opcode-2 places from NATE1/NATE2.TIM, to the right of the painted figure (`eb2edf77`)
- PODS.CPS cut to the cave scene (top 320x128, the atlas band below removed) for POD1/LORA_S/WIGGLE; XEOBTK over XEOBTK.CPS at the scene window; NATHANL1-2 over the room of NATHNIAL.CPS cut to 180x135 -- the torch of NATHANL2 reaches x=224, past the room, flagged (`f72ceeda`)
- **WORKSTATE** — state of the background-attribution wave (machine going down, resume in 30min) (`e9e0d6f1`)
- WATER and WATER2 over the night water of DOM.CPS, WIGGLE over the full screen of PODS.CPS; POD2_L withdrawn to raw -- it is a framed close-up portrait, the engine renders it as it is, the code had laid it over PODS.CPS (`de2dbb1c`)
- LYLE over BIGLYLE.CPS, POD1 and LORA_S over the full screen of PODS.CPS; PUMP1-5 withdrawn -- they are played by olol_playAnimationPart with the page flag, the pack holds their deltas and the runtime draws them over the background, the composite of the scene is not made for them (`99a348ea`)
- DMPOINT over DOM.CPS at the scene window, the analogy of the operator confirmed by the eye -- the man in the boat over the night water; NATHANL1-2 withdrawn: NATHNIAL.CPS is a sprite sheet, the cutting under the scene is yet to be found in the code (`cee3eb35`)
- the name-based family of the TIM-driven: ROLAND1-4 over ROLAND.CPS, LYNN1-2 over LYNN.CPS, PETRICA1 over PETRICIA.CPS at the scene window, TALAMSCA over its own full-screen CPS, the places from the opcode-2 chains of their TIMs (`4718524a`)
- DARKCOM over the CPS of its own name: the full-screen member of level 23 at (0,0), as the engine loads it at wsaFlags bit 4, and not the scene window that gave it the broken offset before (`f1c4dedf`)
- the name-based backgrounds of level 22: YFLETCH, VICSMITH and SADIE over the CPS of their own name, as the engine loads them at wsaFlags bit 4, the picture cut to the window of the scene (`c5835a21`)
- the tavern of level 3 and the tim-driven of level 1: TIMOTHYS over TAVERN.CPS, GERIM2/3 over GERIM.CPS at the places of their TIM chains, VICTOR over the window of VICTOR.CPS (`d526d019`)
- the tavern of level 22: FRANK_B, CLIFNORM and SAM over BRUNO.CPS, the shared function of five scenes of which three load the tavern, and the movie stays raw over the others (`43462c31`)
- the flags of level 22 over BRUNO.CPS: FLAGON1 and FLAGON2 in the tavern, the full-screen picture that the computed load names before their creation (`d1743b5c`)
- the full-screen scenes of the council of level 22: GEREM and the group over COUNCIL.CPS, the picture of 320 wide with the movie at its own place (`125f995a`)
- the review of the whole pack by eye: KNOWLTK1/3/4/5 over KNOWLTK.CPS, TYRUS_L raw as a framed portrait, the palette gate leaves the scene composites to the gate of the composites, and the composite gate clips the frames as the builder clips them (`cb0415bb`)
- the scenes of the window of a level from the computed loads of the scripts, the audit of the members of the pack, the frame clipped to the picture, and the gates of the composites (`d184f372`)
- the rows of the creation of the movies the plays do not hold, the piece of the background in the corrections, and the background of the pak of the movie in the composite (`4dd61789`)
- the pack takes the keys and the palettes at the right path: the variables are absolute, the ROOT is not added twice (`0d3a5838`)
- the pack holds one folder of the member: the composite of the scene is the folder of the movie (`34eb272d`)
- the background of an animation is the background of the scene of its creation, and the game corrects the code (`b8be8068`)
- **tools(graphics)** — the resolver of the creation context of the movies of the scripts (`22a67e0c`)
- the default game palette of the members the census has not seen drawn (`51e7f256`)
- **fix(port)** — the composite of the scene of the king is drawn in a live run (`461dede0`)
- **fix(port)** — the click on a wall that has no shape of its own (`124c6096`)
- **docs(port)** — the handover: the way to the scene trigger (`9d3b7c6e`)
- **docs(port)** — the handover: the summary without the self-moving commit numbers (`ebeca92c`)
- **docs(port)** — the handover: the acceptance of 10.12.2026 and the trigger of the scene (`ba4991dd`)
- **docs(port)** — the handover: the item 4 of the backlog is closed (`3900745a`)
- **docs(port)** — the handover of the project (`aaa680f9`)
- W42.6: the proof of the composites in a run (`1f7eee36`)
- W42.6: the composites of the scenes (`4d42eadc`)
- W42.5: the build makes the full frames of the animations (`0bbadbfd`)
- W42.5: the note of the wave and the bake of the video (`836fb002`)
- W42.5: the full frames of the animations (`329132fa`)
- **fix(build)** — the game stops with a message when a member is not there (`845e238a`)
- **fix(build)** — the copy of the game is checked and the tree is built whole (`81d32bdd`)
- **feat(tools)** — the rebuild of the port bakes the pack with the scenes (`4477f648`)
- **feat(tools)** — the rebuild of the port bakes the pack with the scenes (`181e2813`)
- **feat(tools)** — the census of the scenes of the game (`fa496add`)
- **fix(tools)** — the criterion of the palettes knows the three kinds of the pack (`60136724`)
- **fix(pack)** — the composite of a movie of the first kind is the frame that is asked for (`1eadb7eb`)
- **feat(pack)** — the movies of the first kind are the whole frame of the screen (`9e2f442e`)

## v0.1.0 — 2026-12-10

The state of the branch main is frozen as the release 0.1.0 (pure): the last
version of the port that keeps the pixel identity with the game of 1994 and
the backwards compatibility with ScummVM. Every further change of the
extraction scripts is directed at the management of the content and its
modern regeneration and does not keep the pixel identity.

The release is made in main itself, the other branches of the repository
(w38) are not merged into it.

### The commits of the release

- **docs(port)** — the release 0.1.0 is the pure version of the port (`5c33ae7d`)

## The history before the first release

- **fix(tools)** — the instrument of the finale hides the original delivery in the tree (`c90d0e99`)
- **feat(port)** — the finale of the game is played out of the data of the port (`8ad646bc`)
- **feat(port)** — the finale of the game is measured at the runtime (`3254a52b`)
- **fix(port)** — the pack serves the movies with the flag of the XOR (`fb7f4161`)
- **docs(port)** — the note of the wave W10.14 names the pipeline of the assets (`0541788d`)
- **fix(tools)** — the index of the graphics reads the cinematics of the game (`4e084e15`)
- **fix(port)** — the port asks its own data and not the registry of 1994 (`cb298a82`)
- **fix(pack)** — the deltas of the movies that are drawn into the page (`250971ee`)
- **docs(port)** — the wave W13.1 - the entry points of the functions of a cinematic (`54ee3749`)
- **fix(script)** — the entry points of the functions of a cinematic are the words of the head of its table (`faad043d`)
- **fix(pack)** — the movies that are drawn into the page are baked the way the runtime draws them (`c8d7d2b0`)
- **fix(pack)** — the frames of a WSA movie are the pictures of the frames (`54694f3a`)
- **feat(tools)** — the list of the animation blocks of the cinematics (`037e25a6`)
- **docs(port)** — the build of the tree on the machine of the operator (the wave W10.11) (`1117ea37`)
- **fix(port)** — the host builds without X11 too (the wave W10.11) (`7dca73c4`)
- **docs(port)** — the results of the wave W10.11 are in the tree (`d5c698d2`)
- **chore(port)** — the file of the configuration of the build is not in the tree (the wave W10.11) (`89e48bbd`)
- **feat(port)** — the paths of the dependencies are in one file (the wave W10.11) (`5acf2849`)
- **fix(port)** — the carry over of the source of ScummVM is checked (the wave W10.11) (`c45b8304`)
- **feat(port)** — the build of the tree works on any machine (the wave W10.11) (`419991db`)
- **docs(port)** — the results of the wave W10.10 are in the tree (`514b873a`)
- **feat(port)** — the autosave of the game is measured in the field (the wave W10.10) (`b2422d63`)
- **docs(port)** — the clean clone builds the port with the animations and the sound (the wave W40) (`159b9003`)
- **fix(build)** — the tree of the sound is built aside and takes the place of the old one (`c63764f9`)
- **fix(build)** — the clean clone builds the pack with the animations of the prologue (`2b419dbb`)
- **docs(port)** — the screen of the choice of the hero is played (the wave W39) (`2a6ec677`)
- **docs(port)** — the layer of the language is in the pack of the PNGs (the wave W39) (`515d600c`)
- **fix(graphics)** — the layer of the language is read out of its containers (`f042e862`)
- **fix(repo)** — the cache of the python is not a part of the tree (`1064c350`)
- **fix(repo)** — the copy of the game, the source of ScummVM and the log of the census are not a part of the tree (`41e52fed`)
- **fix(build)** — the folder of the disc and the folder DATA/ are both the copy of the game (`f369eb5a`)
- **docs(notes)** — the rollback of the waves of the palettes (`30316d53`)
- **fix(census)** — the draws of the log are counted once, and the sound of the build (`756ffd9a`)
- **feat(build)** — the tree of the port is built out of the copy of the game in one command (`8db7e367`)
- **fix(port)** — the colour of the text follows the copy of the game (`3f4eb1ef`)
- **feat(port)** — the cinematics of the prologue come out of the pack\n\nThe pack of the PNGs served only the movies that the engine draws into the\nbuffer of the offscreen, and the two movies of the intro of the game (the\nlogo of Westwood and the sun that rises) were read from the file of the\noriginal delivery.  The pack serves them now: the interactive path of the\ngame opens no file of the original delivery.\n\nThe tool of the pack built the picture of a frame of a movie in three ways\nthat the port does not: the LCW stream was decoded into a clean buffer, the\nsource of a back reference was taken from the position that grows while the\ncopy is made, and the applier of a delta stopped the program when the\npicture was full.  The new instrument of the wave\n(tools/graphics/check_wsa_tool.py) compares the tool of the pack with the\nsimulation of the port: the corpus of the WSA (296 members, 6 245 frames)\nis green now.\n\nThe note of the wave (docs/port/notes/W32-CINEMATICS.md) holds the\nmeasurement: the logo of the intro differs in 81 pixels of the screen\nagainst the path of 1994, and the cinematics of the sun differ in no pixel\nby more than 12 of 255.\n (`2c10228b`)
- **feat(port)** — the palette of the game comes out of the data of the port (`aee3ab63`)
- **gitignore** — the delivery of 1994 is not a part of the tree either (`bca9bec8`)
- **gitignore** — the dumps of the fades are not a part of the tree (`b024b132`)
- **docs** — the name of the game is in the title (`83b96779`)
- **gitignore** — the tables of the port are all made by the pipeline (`14f04daf`)
- **sync** — the engine of the kit is the engine of the work (`6a01bee5`)
- **core** — the engine of the port is in the kit (`9a5e762e`)
- **docs** — the goal of the project, the formats we strove for, and the credits (`1362a142`)
- **docs** — the name of the project is the name of the repository (`377e235d`)
- **docs** — the census of the README is only as complete as the playthrough (`41909d84`)
- **docs** — the sound step of the README is the recipe of the pipeline (`c78ea370`)
- **docs** — the note of the wave W28 and the census step of the README (`aa431fd0`)
- **feat** — the kit of the port and of the pipeline of its assets (`6082341a`)
