# White Tower: the web of the Mystic Keys and the locks

Triage note (acting architect, 2026-12-18) — the operator report «the mystic key does not fit the door» (the save lol.213 "KEY", level 21, block 71). The verdict: not a port defect — the key in the inventory is not the one the script checks for that lock. Sources: `docs/port/scripts/LEVEL18–21.INF/INI.lua` (the translations of the original EMC; cross-checked with the save — the spawn coordinates match the saved items exactly), `docs/port/scripts/ONETIME.INF.asm`, `lore/cluebook/route.json`.

## The engine mechanism (verified in the code)

- `getItemInHand` (script_lol.cpp:1377) returns `_itemInHand` — it is set when an item is taken into the hand (items_lol.cpp:381, the cursor icon changes); saved and loaded (saveload_lol.cpp:161).
- `getItemPara(item, 4)` = `itemPropertyIndex` (script_lol.cpp:417) — the item type; the save field `property` = the same field (saveload_lol_json.cpp:466).
- The lock check (L21 `sub_0102`, L20 `sub_0142`, L18 `sub_03C6`, L19 `sub_015B`): the type of the item in hand == a1 or == 245 (the lockpicks also pass the filter, but then `characterSkillTest`; on the mystic locks a5=0 → the lockpicks are rejected, chat 16485). On success — `deleteHandItem` (the key is consumed! the lockpicks are not), `setWallType`/`triggerDoorSwitch`, return 1/2. On failure: empty hand — chat 13; wrong item — sound 41 + chat 12; wrong wall state — chat 11.

## The items (ONETIME.INF.asm)

192–197 — 6× «Mystic Key» (shapes 86–91, one name string 16824); 184 — «Ivory Key»; 245 — «Lockpicks»; 226 — «Amber Ring»; 260 — «Crucible of Faith»; 130 — «Dwarvish boots»; 112 — Staff «Tarsal»; 82 — Long sword «Entropy»; 18 — Saber «Cougar»; 36 — Bow «Gemini»; 215 — Bannon's reserve; 216 — Salve.

## The locks and the keys (spawns — the INI scripts; checks — the INF scripts)

| Level | Map | The lock (wall ← key) | The key spawns |
|---|---|---|---|
| 18 | White Tower L1 | 205←192, 64←192, 485←193, 136←197 | 192@548, 196@393 (LEVEL18.INI:281–283) |
| 19 | Sub-Level | 138←194 | — |
| 20 | White Tower L2 | 423←195, 493←196, 582←197 | 195@335, 196@398, 197@300, 197@321 (LEVEL20.INI:150–160) |
| 21 | White Tower L3 | 70←196 (opens 103), 523←195 (opens 524), 76←lockpicks | 195@591, 184@37, 18@525, 36@399, 216@525, 215@525 (LEVEL21.INI:192–203, unconditional); chests 449 = cluebook ref 5 (130/112/194 — createHandItem on take), 291 = ref 4 (82 + 8 silver) |

The level identification is confirmed by the cross-floor key checks: L18:136←197 = the cluebook WT L1[18] «the key from WT L2 ref 2/4»; L19:138←194 = the WT L3[5] «Blue Mystic Key» → Sub-Level[3]; the composition of the L21 chest 449 (130/112) = the WT L3[5].

## The save lol.213 "KEY" (2026-12-18 04:20, level 21, block 71)

- In the inventory: 194 (h114 — from the chest 449), 245×2, 215×3, 216×2, … 38 items in total.
- On the ground: 196 @ L18 blk 393 (h53) — the key for the L21 lock 70; 184 Ivory Key @ L21 blk 37 (h66) — for WT L1[12] → Sub-Level; 226 Amber Ring @ L18 blk 73 (h24) — the cluebook WT L1[13]: placed in the niche, it opens the way to Jana's room.
- 195 is nowhere: the spawn is unconditional, the other 5 spawns of the same block are accounted for → most likely consumed at the lock 523 (the door 524 is open) or lost (the pit). The respawn on the level re-entry — not measured.

## The conclusion

The door at block 70 (adjacent to the save's block 71) requires 196 — it lies on the ground on WT L1 (L18, blk 393). The cluebook WT L3[20] «the west door opens with the key from 5» contradicts the script (194 is not checked on L21); the parenthetical of WT L3[5] «(opens Sub-Level[3])» matches the script. The walkthroughs (landsoflore.ru §54–61, captures/rpggamers) use their own position numbering and do not name the item types — the source of the operator's confusion. The «You Have No Faith» door (L21, the script checks 260) — it opens with the Crucible of Faith, not with any key.

Sync status: gitea main e1a9fd9e0 (includes review R027 8203e4ab1); push to origin (GitHub) refused from the sandbox for lack of credentials — gh-sync-pending e1a9fd9e0 (GitHub main remains at dc374e582).
