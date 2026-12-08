-- Lands of Lore: the script LEVEL6.INF (the pack L06.PAK)
--
-- The translation of the EMC of the script into Lua.
-- The tool: tools/script_lua.py
-- The model of the translation: the digest of the tool that made
-- this file (sha256): 3b77708f874454109b9558d9a2b42dd56e8066bd4d6113b166cd4389e665bbcf
--
-- The names of the calls of the engine are the names of the table
-- setupOpcodeTable() of lolcore/game/script/script_lol.cpp: the bridge
-- of the port calls them by these names.

local M = {}

local R = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }  -- the registers of the engine
local RET = 0          -- the value of the last call

-- the helpers of the arithmetic of the EMC: the values of the EMC are the
-- integers of 16 bits, and the division is toward zero

-- the value of the EMC: the integer of 16 bits
local function i16(v)
    v = v % 65536
    if v >= 32768 then
        v = v - 65536
    end
    return v
end

-- the integer division, toward zero
local function idiv(a, b)
    local q = a // b
    if (a < 0) ~= (b < 0) and q * b ~= a then
        q = q + 1
    end
    return q
end

-- the remainder, with the sign of the dividend
local function imod(a, b)
    return a - idiv(a, b) * b
end

-- the shift right, with the sign kept
local function asr(a, b)
    return math.floor(a / 2 ^ (b & 31))
end

-- the shift left
local function shl(a, b)
    return a << (b & 31)
end

-- the main code of the script
function M.level6_inf_main(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 0000
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L000F
        end
    -- 0006
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 000F
    ::L000F::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L002E
        end
    -- 0019
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    ctx[6] = a1
    ctx[7] = a2
    ctx[8] = a3
    ctx[9] = a4
    ctx[10] = a5
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a2, ctx))
            goto L0047
    -- 002E
    ::L002E::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0042
        end
    -- 0033
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L0047
    -- 0042
    ::L0042::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0047
    ::L0047::
    return RET
end

-- the subroutine at 0048
function M.level6_inf_sub_0048(a1, a2, a3, a4, bp, sb, ra)
    local c1, c2
    local ctx = {}
    -- 0048
    if ((a4) == 0) then
            goto L004E
        end
    -- 004B
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    -- 004E
    ::L004E::
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L005D
        end
    -- 0057
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
            goto L008D
    -- 005D
    ::L005D::
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 38, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L008D
        end
    -- 0073
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
    -- 008D
    ::L008D::
    return RET
end

-- the subroutine at 008E
function M.level6_inf_sub_008E(bp, sb, ra)
    local v3, v4, v5, v6, v7
    local ctx = {}
    -- 008E
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) ~= (455)) and 1 or 0))) == 0) then
            goto L0109
        end
    -- 0098
    ctx = {}
    RET = i16(olol_setWallType(289, 0, 54, ctx))
    ctx = {}
    RET = i16(olol_setWallType(256, 1, 58, ctx))
    ctx = {}
    RET = i16(olol_setWallType(258, 3, 56, ctx))
    ctx = {}
    RET = i16(olol_getWallType(225, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L00BD
        end
    -- 00B4
    v3 = M.level6_inf_sub_0048(225, 7, 225, 0, (bp - 6), bp, 188)
    -- 00BC
    -- 00BD
    ::L00BD::
    ctx = {}
    RET = i16(olol_getWallType(162, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L00D0
        end
    -- 00C7
    v4 = M.level6_inf_sub_0048(162, 7, 162, 0, (bp - 6), bp, 207)
    -- 00CF
    -- 00D0
    ::L00D0::
    ctx = {}
    RET = i16(olol_getWallType(194, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L00E3
        end
    -- 00DA
    v5 = M.level6_inf_sub_0048(194, 7, 194, 0, (bp - 6), bp, 226)
    -- 00E2
    -- 00E3
    ::L00E3::
    ctx = {}
    RET = i16(olol_getWallType(163, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L00F6
        end
    -- 00ED
    v6 = M.level6_inf_sub_0048(163, 7, 163, 0, (bp - 6), bp, 245)
    -- 00F5
    -- 00F6
    ::L00F6::
    ctx = {}
    RET = i16(olol_getWallType(195, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0109
        end
    -- 0100
    v7 = M.level6_inf_sub_0048(195, 7, 195, 0, (bp - 6), bp, 264)
    -- 0108
    -- 0109
    ::L0109::
    return RET
end

-- the subroutine at 010A
function M.level6_inf_sub_010A(a1, a2, a3, bp, sb, ra)
    local c1, c9, v8
    local ctx = {}
    -- 010A
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L013D
        end
    -- 0113
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0135
        end
    -- 0118
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    v8 = M.level6_inf_sub_008E((bp - 2), bp, 302)
    -- 012E
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c9 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L013D
    -- 0135
    ::L0135::
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    -- 013D
    ::L013D::
    return RET
end

-- the subroutine at 013E
function M.level6_inf_sub_013E(a1, bp, sb, ra)
    local ctx = {}
    -- 013E
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 0, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    return RET
end

-- the subroutine at 0154
function M.level6_inf_sub_0154(bp, sb, ra)
    local v10
    local ctx = {}
    -- 0154
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (59)) and 1 or 0))) == 0) then
            goto L0196
        end
    -- 015D
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(13, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_playSoundEffect(135, ctx))
    -- 0166
    ::L0166::
    ctx = {}
    RET = i16(olol_characterSays(-2, -1, -1, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L0172
        end
    -- 0170
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0166
    -- 0172
    ::L0172::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0183
        end
    -- 0177
    ctx = {}
    RET = i16(olol_setWallType(264, 0, 64, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 12, ctx))
            goto L0190
    -- 0183
    ::L0183::
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    v10 = M.level6_inf_sub_013E(264, (bp - 3), bp, 394)
    -- 018A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 13, ctx))
    -- 0190
    ::L0190::
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(13, i16((R[7]) + (1)), ctx))
    -- 0196
    ::L0196::
    return RET
end

-- the subroutine at 0197
function M.level6_inf_sub_0197(bp, sb, ra)
    local v11
    local ctx = {}
    -- 0197
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (59)) and 1 or 0))) == 0) then
            goto L01EA
        end
    -- 01A0
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(14, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_playSoundEffect(135, ctx))
    -- 01A9
    ::L01A9::
    ctx = {}
    RET = i16(olol_characterSays(-2, -1, -1, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L01B5
        end
    -- 01B3
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L01A9
    -- 01B5
    ::L01B5::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L01C6
        end
    -- 01BA
    ctx = {}
    RET = i16(olol_setWallType(459, 0, 63, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 15, ctx))
            goto L01E4
    -- 01C6
    ::L01C6::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L01D7
        end
    -- 01CB
    ctx = {}
    RET = i16(olol_setWallType(459, 0, 64, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 16, ctx))
            goto L01E4
    -- 01D7
    ::L01D7::
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    v11 = M.level6_inf_sub_013E(459, (bp - 3), bp, 478)
    -- 01DE
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 17, ctx))
    -- 01E4
    ::L01E4::
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(14, i16((R[7]) + (1)), ctx))
    -- 01EA
    ::L01EA::
    return RET
end

-- the subroutine at 01EB
function M.level6_inf_sub_01EB(bp, sb, ra)
    local ctx = {}
    -- 01EB
    R[7] = i16(0)
    -- 01ED
    ::L01ED::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L01F7
        end
    -- 01F2
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L01ED
    -- 01F7
    ::L01F7::
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    return RET
end

-- the subroutine at 01F9
function M.level6_inf_sub_01F9(a1, a2, bp, sb, ra)
    local c9
    local ctx = {}
    -- 01F9
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c9 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c9) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L021E
        end
    -- 0209
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (35)) and 1 or 0))) == 0) then
            goto L021A
        end
    -- 0212
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 36, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    -- 021A
    ::L021A::
    RET = i16(1)
    do
        return RET
    end
    -- 021E
    ::L021E::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (36)) and 1 or 0))) == 0) then
            goto L022F
        end
    -- 0227
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 35, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    -- 022F
    ::L022F::
    RET = i16(0)
    return RET
end

-- the subroutine at 0233
function M.level6_inf_sub_0233(bp, sb, ra)
    local c12, c9
    local ctx = {}
    -- 0233
    ctx = {}
    RET = i16(olol_getWallType(162, 0, ctx))
    c9 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(194, 0, ctx))
    c12 = ((((c9) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(225, 0, ctx))
    if ((((((c12) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0266
        end
    -- 024F
    ctx = {}
    RET = i16(olol_testGameFlag(165, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0265
        end
    -- 0258
    ctx = {}
    RET = i16(olol_playSoundEffect(94, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(165, 1, ctx))
    -- 0265
    ::L0265::
    do
        return RET
    end
    -- 0266
    ::L0266::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level6_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 0268
    ctx = {}
    RET = i16(olol_testGameFlag(125, ctx))
    if ((RET) == 0) then
            goto L0274
        end
    -- 026E
    ctx = {}
    RET = i16(olol_setWallType(258, 2, 70, ctx))
    -- 0274
    ::L0274::
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(272, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level6_inf_f1025(bp, sb, ra)
    local c13
    local ctx = {}
    -- 0280
    ctx = {}
    RET = i16(olol_countAllMonsters(ctx))
    if ((((((12) > (RET)) and 1 or 0))) == 0) then
            goto L029A
        end
    -- 0286
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c13 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(262, 128, 128, 2, 3, i16((RET) - (1)), 4, ctx))
    -- 029A
    ::L029A::
    return RET
end

-- the function 449: the mask of the trigger 0x0002
function M.level6_inf_f449(bp, sb, ra)
    local v14, v15
    local ctx = {}
    -- 029C
    ctx = {}
    RET = i16(olol_testGameFlag(120, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L02C8
        end
    -- 02A4
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 23, -1, -1, ctx))
    v14 = M.level6_inf_sub_01EB((bp - 2), bp, 692)
    -- 02B4
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 22, -1, -1, ctx))
    v15 = M.level6_inf_sub_01EB((bp - 2), bp, 705)
    -- 02C1
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(120, 1, ctx))
    -- 02C8
    ::L02C8::
    return RET
end

-- the function 481: the mask of the trigger 0x0083
function M.level6_inf_f481(bp, sb, ra)
    local ctx = {}
    -- 02CA
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L02DA
        end
    -- 02D0
    ctx = {}
    RET = i16(olol_moveBlockObjects(481, 45, 2, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 02DA
    ::L02DA::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (2)) and 1 or 0))) == 0) then
            goto L02F6
        end
    -- 02E0
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 449, ctx))
            goto L0316
    -- 02F6
    ::L02F6::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0307
        end
    -- 02FB
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0306
        end
    -- 0301
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0306
    ::L0306::
    do
        return RET
    end
    -- 0307
    ::L0307::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0316
        end
    -- 030C
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(2, 45, 2, ctx))
    -- 0316
    ::L0316::
    return RET
end

-- the function 452: the mask of the trigger 0x0012
function M.level6_inf_f452(bp, sb, ra)
    local c9
    local ctx = {}
    -- 0318
    ctx = {}
    RET = i16(olol_testGameFlag(137, ctx))
    c9 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c9) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0331
        end
    -- 0326
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 4, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(137, 1, ctx))
    -- 0331
    ::L0331::
    return RET
end

-- the function 453: the mask of the trigger 0x0040
function M.level6_inf_f453(bp, sb, ra)
    local ctx = {}
    -- 0333
    ctx = {}
    RET = i16(olol_testGameFlag(126, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0345
        end
    -- 033B
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 3, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(126, 1, ctx))
    -- 0345
    ::L0345::
    ctx = {}
    RET = i16(olol_updateBlockAnimations(422, -1, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    return RET
end

-- the function 422: the mask of the trigger 0x0012
function M.level6_inf_f422(bp, sb, ra)
    local c9
    local ctx = {}
    -- 0351
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c9 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(127, ctx))
    if ((((((c9) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L036D
        end
    -- 035E
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 6, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(10, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(127, 1, ctx))
    -- 036D
    ::L036D::
    return RET
end

-- the function 390: the mask of the trigger 0x0002
function M.level6_inf_f390(bp, sb, ra)
    local ctx = {}
    -- 036F
    ctx = {}
    RET = i16(olol_testGameFlag(127, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0387
        end
    -- 0377
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 422, ctx))
    -- 0387
    ::L0387::
    return RET
end

-- the function 256: the mask of the trigger 0x0040
function M.level6_inf_f256(bp, sb, ra)
    local v16, v17, v18
    local ctx = {}
    -- 0389
    v16 = M.level6_inf_sub_0048(194, 7, 194, 1, (bp - 6), bp, 913)
    -- 0391
    ctx = {}
    RET = i16(olol_playSoundEffect(29, ctx))
    v17 = M.level6_inf_sub_0048(225, 7, 225, 1, (bp - 6), bp, 925)
    -- 039D
    v18 = M.level6_inf_sub_0233((bp - 2), bp, 928)
    -- 03A0
    return RET
end

-- the function 289: the mask of the trigger 0x0040
function M.level6_inf_f289(bp, sb, ra)
    local v19, v20, v21
    local ctx = {}
    -- 03A2
    v19 = M.level6_inf_sub_0048(162, 7, 162, 1, (bp - 6), bp, 938)
    -- 03AA
    ctx = {}
    RET = i16(olol_playSoundEffect(29, ctx))
    v20 = M.level6_inf_sub_0048(194, 7, 194, 1, (bp - 6), bp, 950)
    -- 03B6
    v21 = M.level6_inf_sub_0233((bp - 2), bp, 953)
    -- 03B9
    return RET
end

-- the function 258: the mask of the trigger 0x00C3
function M.level6_inf_f258(bp, sb, ra)
    local v22, v23, v24, v25, v26
    local ctx = {}
    -- 03BB
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L03E1
        end
    -- 03C0
    v22 = M.level6_inf_sub_0048(163, 7, 163, 1, (bp - 6), bp, 968)
    -- 03C8
    ctx = {}
    RET = i16(olol_playSoundEffect(29, ctx))
    v23 = M.level6_inf_sub_0048(195, 7, 195, 1, (bp - 6), bp, 980)
    -- 03D4
    v24 = M.level6_inf_sub_0048(225, 7, 225, 1, (bp - 6), bp, 989)
    -- 03DD
    v25 = M.level6_inf_sub_0233((bp - 2), bp, 992)
    -- 03E0
    do
        return RET
    end
    -- 03E1
    ::L03E1::
    ctx = {}
    RET = i16(olol_testGameFlag(125, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L03F4
        end
    -- 03E9
    v26 = M.level6_inf_main(258, 290, 0, 7, 258, (bp - 7), bp, 1011)
    -- 03F3
    -- 03F4
    ::L03F4::
    return RET
end

-- the function 225: the mask of the trigger 0x0082
function M.level6_inf_f225(bp, sb, ra)
    local v27
    local ctx = {}
    -- 03F6
    v27 = M.level6_inf_sub_010A(225, 7, 225, (bp - 5), bp, 1021)
    -- 03FD
    return RET
end

-- the function 162: the mask of the trigger 0x0082
function M.level6_inf_f162(bp, sb, ra)
    local v28
    local ctx = {}
    -- 0400
    v28 = M.level6_inf_sub_010A(162, 7, 162, (bp - 5), bp, 1031)
    -- 0407
    return RET
end

-- the function 194: the mask of the trigger 0x0082
function M.level6_inf_f194(bp, sb, ra)
    local v29
    local ctx = {}
    -- 040A
    v29 = M.level6_inf_sub_010A(194, 7, 194, (bp - 5), bp, 1041)
    -- 0411
    return RET
end

-- the function 163: the mask of the trigger 0x0082
function M.level6_inf_f163(bp, sb, ra)
    local v30
    local ctx = {}
    -- 0414
    v30 = M.level6_inf_sub_010A(163, 7, 163, (bp - 5), bp, 1051)
    -- 041B
    return RET
end

-- the function 195: the mask of the trigger 0x0082
function M.level6_inf_f195(bp, sb, ra)
    local v31
    local ctx = {}
    -- 041E
    v31 = M.level6_inf_sub_010A(195, 7, 195, (bp - 5), bp, 1061)
    -- 0425
    return RET
end

-- the function 133: the mask of the trigger 0x0012
function M.level6_inf_f133(bp, sb, ra)
    local c9, v32
    local ctx = {}
    -- 0428
    ctx = {}
    RET = i16(olol_testGameFlag(129, ctx))
    c9 = ((((RET) == (0)) and 1 or 0))
    v32 = M.level6_inf_sub_01F9(132, 0, (bp - 5), bp, 1076)
    -- 0434
    if ((((((c9) ~= 0) and ((((((v32) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0456
        end
    -- 043B
    ctx = {}
    RET = i16(olol_changeMonsterStat(0, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(1, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(129, 1, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0456
        end
    -- 0450
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 9, ctx))
    -- 0456
    ::L0456::
    return RET
end

-- the function 259: the mask of the trigger 0x0002
function M.level6_inf_f259(bp, sb, ra)
    local ctx = {}
    -- 0458
    ctx = {}
    RET = i16(olol_setGameFlag(64, 1, ctx))
    return RET
end

-- the function 129: the mask of the trigger 0x0002
function M.level6_inf_f129(bp, sb, ra)
    local ctx = {}
    -- 045E
    ctx = {}
    RET = i16(olol_setGameFlag(64, 0, ctx))
    return RET
end

-- the function 161: the mask of the trigger 0x0002
function M.level6_inf_f161(bp, sb, ra)
    local v33, v34, v35, v36
    local ctx = {}
    -- 0464
    ctx = {}
    RET = i16(olol_getWallType(172, 1, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L04BE
        end
    -- 046E
    ctx = {}
    RET = i16(olol_setGameFlag(64, 1, ctx))
    ctx = {}
    RET = i16(olol_getWallType(194, 0, ctx))
    if ((((((RET) ~= (38)) and 1 or 0))) == 0) then
            goto L0485
        end
    -- 047C
    v33 = M.level6_inf_sub_0048(194, 7, 194, 1, (bp - 6), bp, 1156)
    -- 0484
    -- 0485
    ::L0485::
    ctx = {}
    RET = i16(olol_getWallType(162, 0, ctx))
    if ((((((RET) ~= (38)) and 1 or 0))) == 0) then
            goto L0498
        end
    -- 048F
    v34 = M.level6_inf_sub_0048(162, 7, 162, 1, (bp - 6), bp, 1175)
    -- 0497
    -- 0498
    ::L0498::
    ctx = {}
    RET = i16(olol_getWallType(163, 0, ctx))
    if ((((((RET) ~= (38)) and 1 or 0))) == 0) then
            goto L04AB
        end
    -- 04A2
    v35 = M.level6_inf_sub_0048(163, 7, 163, 1, (bp - 6), bp, 1194)
    -- 04AA
    -- 04AB
    ::L04AB::
    ctx = {}
    RET = i16(olol_getWallType(195, 0, ctx))
    if ((((((RET) ~= (38)) and 1 or 0))) == 0) then
            goto L04BE
        end
    -- 04B5
    v36 = M.level6_inf_sub_0048(195, 7, 195, 1, (bp - 6), bp, 1213)
    -- 04BD
    -- 04BE
    ::L04BE::
    return RET
end

-- the function 132: the mask of the trigger 0x018A
function M.level6_inf_f132(bp, sb, ra)
    local v37
    local ctx = {}
    -- 04C0
    v37 = M.level6_inf_sub_01F9(132, 0, (bp - 4), bp, 1221)
    -- 04C5
    if ((v37) == 0) then
            goto L04E3
        end
    -- 04C9
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(165, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(128, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L04E2
        end
    -- 04D7
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(128, 1, ctx))
    -- 04E2
    ::L04E2::
            goto L04E8
    -- 04E3
    ::L04E3::
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(165, -1, ctx))
    -- 04E8
    ::L04E8::
    return RET
end

-- the function 103: the mask of the trigger 0x0002
function M.level6_inf_f103(bp, sb, ra)
    local c9
    local ctx = {}
    -- 04EA
    ctx = {}
    RET = i16(olol_testGameFlag(124, ctx))
    c9 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c9) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L050A
        end
    -- 04F7
    ctx = {}
    RET = i16(olol_setGameFlag(124, 1, ctx))
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L050A
        end
    -- 0504
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 10, ctx))
    -- 050A
    ::L050A::
    return RET
end

-- the function 104: the mask of the trigger 0x018A
function M.level6_inf_f104(bp, sb, ra)
    local F = M.frame(1292)
    local c38, v39
    local ctx = {}
    -- 050C
    ctx = {}
    RET = i16(olol_getWallType(104, 2, ctx))
    F.l1 = i16(RET)
    c38 = F.l1
    v39 = M.level6_inf_sub_01F9(104, 0, (bp - 5), bp, 1303)
    -- 0517
    ctx = {}
    RET = i16(olol_getWallType(104, 2, ctx))
    if ((((((c38) ~= (RET)) and 1 or 0))) == 0) then
            goto L054C
        end
    -- 0521
    ctx = {}
    RET = i16(olol_makeItem(5, 6, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 107, 192, 64, 12, 3, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_makeItem(5, 6, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 107, 192, 192, 12, 3, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(133, ctx))
    -- 054C
    ::L054C::
    return RET
end

-- the function 108: the mask of the trigger 0x0040
function M.level6_inf_f108(bp, sb, ra)
    local ctx = {}
    -- 054F
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(4, ctx))
    if ((RET) == 0) then
            goto L055B
        end
    -- 0555
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 21, ctx))
            goto L0560
    -- 055B
    ::L055B::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 21, ctx))
    -- 0560
    ::L0560::
    return RET
end

-- the function 232: the mask of the trigger 0x0412
function M.level6_inf_f232(bp, sb, ra)
    local c12, c9, v40
    local ctx = {}
    -- 0562
    ctx = {}
    RET = i16(olol_getWallType(264, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L059A
        end
    -- 056C
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L057B
        end
    -- 0572
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L057A
        end
    -- 0578
    v40 = M.level6_inf_sub_0154((bp - 2), bp, 1402)
    -- 057A
    ::L057A::
            goto L059A
    -- 057B
    ::L057B::
    ctx = {}
    RET = i16(olol_testGameFlag(121, ctx))
    c9 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(4, ctx))
    c12 = ((((c9) ~= 0) and ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    ctx[1] = -5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((c12) ~= 0) and ((((((-1) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0596
        end
    -- 0590
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 11, ctx))
    -- 0596
    ::L0596::
    ctx = {}
    RET = i16(olol_setGameFlag(121, 1, ctx))
    -- 059A
    ::L059A::
    return RET
end

-- the function 427: the mask of the trigger 0x0412
function M.level6_inf_f427(bp, sb, ra)
    local c12, c9, v41
    local ctx = {}
    -- 059C
    ctx = {}
    RET = i16(olol_getWallType(459, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L05D4
        end
    -- 05A6
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L05B5
        end
    -- 05AC
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L05B4
        end
    -- 05B2
    v41 = M.level6_inf_sub_0197((bp - 2), bp, 1460)
    -- 05B4
    ::L05B4::
            goto L05D4
    -- 05B5
    ::L05B5::
    ctx = {}
    RET = i16(olol_testGameFlag(122, ctx))
    c9 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(4, ctx))
    c12 = ((((c9) ~= 0) and ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    ctx[1] = 20
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((c12) ~= 0) and ((((((-1) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L05D0
        end
    -- 05CA
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 14, ctx))
    -- 05D0
    ::L05D0::
    ctx = {}
    RET = i16(olol_setGameFlag(122, 1, ctx))
    -- 05D4
    ::L05D4::
    return RET
end

-- the function 458: the mask of the trigger 0x0040
function M.level6_inf_f458(bp, sb, ra)
    local ctx = {}
    -- 05D6
    ctx = {}
    RET = i16(olol_updateBlockAnimations(487, -1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(486, -1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(123, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05F9
        end
    -- 05EF
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 18, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(123, 1, ctx))
    -- 05F9
    ::L05F9::
    return RET
end

-- the function 455: the mask of the trigger 0x0082
function M.level6_inf_f455(bp, sb, ra)
    local v42
    local ctx = {}
    -- 05FB
    v42 = M.level6_inf_sub_010A(455, 7, 455, (bp - 5), bp, 1538)
    -- 0602
    return RET
end

-- the function 141: the mask of the trigger 0x0040
function M.level6_inf_f141(bp, sb, ra)
    local ctx = {}
    -- 0605
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(203, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(170, -1, 2, ctx))
    ctx = {}
    RET = i16(olol_setWallType(172, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(162, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(163, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(194, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(195, -1, 0, ctx))
    return RET
end

-- the function 118: the mask of the trigger 0x0083
function M.level6_inf_f118(bp, sb, ra)
    local v43
    local ctx = {}
    -- 0634
    v43 = M.level6_inf_main(118, 150, 0, 7, 86, (bp - 7), bp, 1596)
    -- 063C
    return RET
end

-- the function 290: the mask of the trigger 0x0002
function M.level6_inf_f290(bp, sb, ra)
    local c9
    local ctx = {}
    -- 063F
    ctx = {}
    RET = i16(olol_testGameFlag(125, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0668
        end
    -- 0647
    ctx = {}
    RET = i16(olol_testGameFlag(164, ctx))
    c9 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((c9) ~= 0) and ((((((-1) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0663
        end
    -- 0658
    ctx = {}
    RET = i16(olol_setGameFlag(164, 1, ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 2, ctx))
    -- 0663
    ::L0663::
    ctx = {}
    RET = i16(olol_setGameFlag(164, 1, ctx))
    -- 0668
    ::L0668::
    return RET
end

-- the function 261: the mask of the trigger 0x0040
function M.level6_inf_f261(bp, sb, ra)
    local ctx = {}
    -- 066A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 29, ctx))
    return RET
end

-- the function 200: the mask of the trigger 0x0040
function M.level6_inf_f200(bp, sb, ra)
    local ctx = {}
    -- 0671
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 29, ctx))
    return RET
end

-- the state of the script: the registers and the value of the last call
M.R = R

-- the zero of the state: the registers of the engine and the value
-- of the last call
function M.reset(clear)
    for i = 0, 29 do
        R[i] = 0
    end
    RET = 0
    if clear then
        M.frames = {}
    end
end

-- The frames of the functions: the cells of the stack of the EMC
-- that the functions do not fill keep the values that the run
-- before has left in them.
function M.frame(id)
    M.frames = M.frames or {}
    local F = M.frames[id]
    if F == nil then
        F = {}
        M.frames[id] = F
    end
    return F
end

-- the value of the last call
function M.ret()
    return RET
end

-- the value of the last call, set from outside: a run that happens
-- inside another run gives the state of the run below back
function M.set_ret(v)
    RET = i16(v)
end

-- the entries of the code: the functions of the table ORDR, the main
-- code of the script and the subroutines that the code calls
M.entries = {
    { name = "level6_inf_main", kind = "main", index = -1, formals = 5, frame = 3 },
    { name = "level6_inf_sub_0048", kind = "subroutine", index = 72, formals = 4, frame = 3 },
    { name = "level6_inf_sub_008E", kind = "subroutine", index = 142, formals = 0, frame = 3 },
    { name = "level6_inf_sub_010A", kind = "subroutine", index = 266, formals = 3, frame = 3 },
    { name = "level6_inf_sub_013E", kind = "subroutine", index = 318, formals = 1, frame = 3 },
    { name = "level6_inf_sub_0154", kind = "subroutine", index = 340, formals = 0, frame = 3 },
    { name = "level6_inf_sub_0197", kind = "subroutine", index = 407, formals = 0, frame = 3 },
    { name = "level6_inf_sub_01EB", kind = "subroutine", index = 491, formals = 0, frame = 3 },
    { name = "level6_inf_sub_01F9", kind = "subroutine", index = 505, formals = 2, frame = 3 },
    { name = "level6_inf_sub_0233", kind = "subroutine", index = 563, formals = 0, frame = 3 },
    { name = "level6_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level6_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level6_inf_f449", kind = "function", index = 449, formals = 0, frame = 3 },
    { name = "level6_inf_f481", kind = "function", index = 481, formals = 0, frame = 3 },
    { name = "level6_inf_f452", kind = "function", index = 452, formals = 0, frame = 3 },
    { name = "level6_inf_f453", kind = "function", index = 453, formals = 0, frame = 3 },
    { name = "level6_inf_f422", kind = "function", index = 422, formals = 0, frame = 3 },
    { name = "level6_inf_f390", kind = "function", index = 390, formals = 0, frame = 3 },
    { name = "level6_inf_f256", kind = "function", index = 256, formals = 0, frame = 3 },
    { name = "level6_inf_f289", kind = "function", index = 289, formals = 0, frame = 3 },
    { name = "level6_inf_f258", kind = "function", index = 258, formals = 0, frame = 3 },
    { name = "level6_inf_f225", kind = "function", index = 225, formals = 0, frame = 3 },
    { name = "level6_inf_f162", kind = "function", index = 162, formals = 0, frame = 3 },
    { name = "level6_inf_f194", kind = "function", index = 194, formals = 0, frame = 3 },
    { name = "level6_inf_f163", kind = "function", index = 163, formals = 0, frame = 3 },
    { name = "level6_inf_f195", kind = "function", index = 195, formals = 0, frame = 3 },
    { name = "level6_inf_f133", kind = "function", index = 133, formals = 0, frame = 3 },
    { name = "level6_inf_f259", kind = "function", index = 259, formals = 0, frame = 3 },
    { name = "level6_inf_f129", kind = "function", index = 129, formals = 0, frame = 3 },
    { name = "level6_inf_f161", kind = "function", index = 161, formals = 0, frame = 3 },
    { name = "level6_inf_f132", kind = "function", index = 132, formals = 0, frame = 3 },
    { name = "level6_inf_f103", kind = "function", index = 103, formals = 0, frame = 3 },
    { name = "level6_inf_f104", kind = "function", index = 104, formals = 0, frame = 3 },
    { name = "level6_inf_f108", kind = "function", index = 108, formals = 0, frame = 3 },
    { name = "level6_inf_f232", kind = "function", index = 232, formals = 0, frame = 3 },
    { name = "level6_inf_f427", kind = "function", index = 427, formals = 0, frame = 3 },
    { name = "level6_inf_f458", kind = "function", index = 458, formals = 0, frame = 3 },
    { name = "level6_inf_f455", kind = "function", index = 455, formals = 0, frame = 3 },
    { name = "level6_inf_f141", kind = "function", index = 141, formals = 0, frame = 3 },
    { name = "level6_inf_f118", kind = "function", index = 118, formals = 0, frame = 3 },
    { name = "level6_inf_f290", kind = "function", index = 290, formals = 0, frame = 3 },
    { name = "level6_inf_f261", kind = "function", index = 261, formals = 0, frame = 3 },
    { name = "level6_inf_f200", kind = "function", index = 200, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "SMSHWL1",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [449] = 2,
    [481] = 131,
    [452] = 18,
    [453] = 64,
    [422] = 18,
    [390] = 2,
    [256] = 64,
    [289] = 64,
    [258] = 195,
    [225] = 130,
    [162] = 130,
    [194] = 130,
    [163] = 130,
    [195] = 130,
    [133] = 18,
    [259] = 2,
    [129] = 2,
    [161] = 2,
    [132] = 394,
    [103] = 2,
    [104] = 394,
    [108] = 64,
    [232] = 1042,
    [427] = 1042,
    [458] = 64,
    [455] = 130,
    [141] = 64,
    [118] = 131,
    [290] = 2,
    [261] = 64,
    [200] = 64,
}

return M
