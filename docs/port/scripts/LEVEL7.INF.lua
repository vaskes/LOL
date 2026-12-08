-- Lands of Lore: the script LEVEL7.INF (the pack L07.PAK)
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
function M.level7_inf_main(a1, bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(-1, 0, a1, ctx))
    return RET
end

-- the subroutine at 0006
function M.level7_inf_sub_0006(a1, bp, sb, ra)
    local c1
    local ctx = {}
    -- 0006
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(4, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    if ((((((c1) ~= 0) and ((i16((RET) - (1))) ~= 0)) and 1 or 0)) == 0) then
            goto L001B
        end
    -- 0015
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, a1, ctx))
            goto L0020
    -- 001B
    ::L001B::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, a1, ctx))
    -- 0020
    ::L0020::
    return RET
end

-- the subroutine at 0021
function M.level7_inf_sub_0021(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 0021
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0030
        end
    -- 0027
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0030
    ::L0030::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L004F
        end
    -- 003A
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
            goto L0068
    -- 004F
    ::L004F::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0063
        end
    -- 0054
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L0068
    -- 0063
    ::L0063::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0068
    ::L0068::
    return RET
end

-- the subroutine at 0069
function M.level7_inf_sub_0069(bp, sb, ra)
    local ctx = {}
    -- 0069
    R[7] = i16(0)
    -- 006B
    ::L006B::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0075
        end
    -- 0070
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L006B
    -- 0075
    ::L0075::
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    return RET
end

-- the subroutine at 0077
function M.level7_inf_sub_0077(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(119)
    local c2, c3, c4, c5, c6, c7
    local ctx = {}
    -- 0077
    ctx = {}
    RET = i16(olol_calcCoordinatesAddDirectionOffset(128, 255, i16((a2) ~ (2)), 1, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_calcCoordinatesAddDirectionOffset(128, 255, i16((a2) ~ (2)), 0, ctx))
    F.l2 = i16(RET)
    c3 = F.l2
    ctx = {}
    RET = i16(olol_calcCoordinatesAddDirectionOffset(128, 255, i16((a5) ~ (2)), 1, ctx))
    F.l3 = i16(RET)
    c4 = F.l3
    ctx = {}
    RET = i16(olol_calcCoordinatesAddDirectionOffset(128, 255, i16((a5) ~ (2)), 0, ctx))
    F.l4 = i16(RET)
    c5 = F.l4
    ctx = {}
    RET = i16(olol_getItemOnPos(a1, c2, c3, 1, ctx))
    F.l5 = i16(RET)
    -- 00B0
    ::L00B0::
    if ((((((F.l5) ~= (0)) and 1 or 0))) == 0) then
            goto L00CA
        end
    -- 00B5
    c6 = F.l5
    c7 = F.l5
    ctx = {}
    RET = i16(olol_removeLevelItem(F.l5, a1, ctx))
    ctx = {}
    RET = i16(olol_placeMoveLevelItem(c7, a3, a4, c4, c5, 8, ctx))
    ctx = {}
    RET = i16(olol_getItemOnPos(a1, c2, c3, 1, ctx))
    F.l5 = i16(RET)
            goto L00B0
    -- 00CA
    ::L00CA::
    return RET
end

-- the subroutine at 00CC
function M.level7_inf_sub_00CC(bp, sb, ra)
    local ctx = {}
    -- 00CC
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(2, ctx))
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(2, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(2, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the subroutine at 00E9
function M.level7_inf_sub_00E9(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local ctx = {}
    -- 00E9
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    if ((((((a1) == (0)) and 1 or 0))) == 0) then
            goto L0140
        end
    -- 00F4
    if ((((((R[7]) == (66)) and 1 or 0))) == 0) then
            goto L011C
        end
    -- 00F9
    ctx = {}
    RET = i16(olol_testGameFlag(a6, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0116
        end
    -- 0101
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L010C
        end
    -- 0106
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 2, ctx))
            goto L0111
    -- 010C
    ::L010C::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 4, ctx))
    -- 0111
    ::L0111::
    ctx = {}
    RET = i16(olol_setGameFlag(a6, 1, ctx))
            goto L011B
    -- 0116
    ::L0116::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 26, ctx))
    -- 011B
    ::L011B::
    do
        return RET
    end
    -- 011C
    ::L011C::
    if ((((((R[7]) == (67)) and 1 or 0))) == 0) then
            goto L0125
        end
    -- 0121
    a1 = i16(222)
            goto L012D
    -- 0125
    ::L0125::
    if ((((((R[7]) == (68)) and 1 or 0))) == 0) then
            goto L012D
        end
    -- 012A
    a1 = i16(223)
    -- 012D
    ::L012D::
    if ((((((0) < (a1)) and 1 or 0))) == 0) then
            goto L013F
        end
    -- 0132
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, 66, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_createHandItem(a1, 0, 0, ctx))
    -- 013F
    ::L013F::
    do
        return RET
    end
    -- 0140
    ::L0140::
    if ((((((66) < (R[7])) and 1 or 0))) == 0) then
            goto L014B
        end
    -- 0145
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 27, ctx))
    do
        return RET
    end
    -- 014B
    ::L014B::
    R[7] = i16(0)
    ctx = {}
    RET = i16(olol_getItemPara(a1, 4, ctx))
    if ((((((RET) == (222)) and 1 or 0))) == 0) then
            goto L0160
        end
    -- 0157
    R[7] = i16(67)
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, R[7], ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
            goto L0178
    -- 0160
    ::L0160::
    ctx = {}
    RET = i16(olol_getItemPara(a1, 4, ctx))
    if ((((((RET) == (223)) and 1 or 0))) == 0) then
            goto L0173
        end
    -- 016A
    R[7] = i16(68)
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, R[7], ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
            goto L0178
    -- 0173
    ::L0173::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 27, ctx))
    -- 0178
    ::L0178::
    if ((((((R[7]) == (a4)) and 1 or 0))) == 0) then
            goto L01A1
        end
    -- 017D
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L018B
        end
    -- 0182
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 3, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(95, ctx))
            goto L0193
    -- 018B
    ::L018B::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 5, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(95, ctx))
    -- 0193
    ::L0193::
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a2, -1, 0, ctx))
    -- 01A1
    ::L01A1::
    return RET
end

-- the subroutine at 01A2
function M.level7_inf_sub_01A2(a1, a2, a3, bp, sb, ra)
    local c8, c9
    local ctx = {}
    -- 01A2
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 38, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L01D5
        end
    -- 01BB
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c9 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
    -- 01D5
    ::L01D5::
    return RET
end

-- the subroutine at 01D6
function M.level7_inf_sub_01D6(a1, a2, a3, bp, sb, ra)
    local c8, c9, v10
    local ctx = {}
    -- 01D6
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L021F
        end
    -- 01DF
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L01EE
        end
    -- 01E5
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 01EE
    ::L01EE::
    if ((((((((((a1) == (430)) and 1 or 0))) ~= 0) or ((((((a1) == (431)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0205
        end
    -- 01F9
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
    v10 = M.level7_inf_sub_01A2(432, a2, a3, (bp - 5), bp, 516)
    -- 0204
    -- 0205
    ::L0205::
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c9 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
    -- 021F
    ::L021F::
    return RET
end

-- the subroutine at 0220
function M.level7_inf_sub_0220(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0220
    ctx = {}
    RET = i16(olol_testGameFlag(56, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0233
        end
    -- 0228
    ctx = {}
    RET = i16(olol_copyRegion(80, 128, 40, 48, 64, 64, 2, 2, ctx))
    -- 0233
    ::L0233::
    ctx = {}
    RET = i16(olol_testGameFlag(57, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0247
        end
    -- 023B
    ctx = {}
    RET = i16(olol_copyRegion(0, 128, 143, 24, 24, 41, 2, 2, ctx))
    -- 0247
    ::L0247::
    ctx = {}
    RET = i16(olol_testGameFlag(58, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L025B
        end
    -- 024F
    ctx = {}
    RET = i16(olol_copyRegion(24, 128, 240, 40, 56, 72, 2, 2, ctx))
    -- 025B
    ::L025B::
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 129, 2, 0, ctx))
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0270
        end
    -- 026C
    ctx = {}
    RET = i16(olol_drawExitButton(1, a2, ctx))
    -- 0270
    ::L0270::
    return RET
end

-- the subroutine at 0271
function M.level7_inf_sub_0271(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(625)
    local c1, c11, c2
    local ctx = {}
    -- 0271
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L027E
        end
    -- 027A
    RET = i16(0)
    do
        return RET
    end
    -- 027E
    ::L027E::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L039B
        end
    -- 028A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c2) == (53)) and 1 or 0))) ~= 0) or ((((((c2) == (73)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0352
        end
    -- 029C
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L02E8
        end
    -- 02A2
    if ((a4) == 0) then
            goto L02DB
        end
    -- 02A5
    c11 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L02C7
        end
    -- 02AE
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c2) == (53)) and 1 or 0))) == 0) then
            goto L02BC
        end
    -- 02B6
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
            goto L02C1
    -- 02BC
    ::L02BC::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    -- 02C1
    ::L02C1::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L02D6
    -- 02C7
    ::L02C7::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c11
    ctx[5] = c2
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 02D6
    ::L02D6::
    RET = i16(0)
    do
        return RET
    end
    -- 02DB
    ::L02DB::
    c11 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 02E8
    ::L02E8::
    if ((((((((((F.l2) == (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L030E
        end
    -- 02F1
    c11 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c2) == (53)) and 1 or 0))) == 0) then
            goto L0300
        end
    -- 02FA
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
            goto L0305
    -- 0300
    ::L0300::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    -- 0305
    ::L0305::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 030E
    ::L030E::
    c11 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L0322
        end
    -- 0318
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0322
    ::L0322::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c2) == (53)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L033D
        end
    -- 0332
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0343
    -- 033D
    ::L033D::
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(0, 0, 16512, ctx))
    -- 0343
    ::L0343::
    if ((((((0) < (c11)) and 1 or 0))) == 0) then
            goto L034D
        end
    -- 0348
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 034D
    ::L034D::
    RET = i16(0)
    do
        return RET
    end
    -- 0352
    ::L0352::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0361
        end
    -- 0357
    c11 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c2
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0361
    ::L0361::
    c11 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0382
        end
    -- 036C
    if ((((((c2) == (72)) and 1 or 0))) == 0) then
            goto L0378
        end
    -- 0371
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(0, 0, 16514, ctx))
            goto L037E
    -- 0378
    ::L0378::
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(0, 0, 16515, ctx))
    -- 037E
    ::L037E::
    RET = i16(0)
    do
        return RET
    end
    -- 0382
    ::L0382::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L038F
        end
    -- 0389
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L0396
    -- 038F
    ::L038F::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 0396
    ::L0396::
    RET = i16(R[7])
    do
        return RET
    end
    -- 039B
    ::L039B::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L040B
        end
    -- 03A1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L040B
        end
    -- 03AA
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L03E1
        end
    -- 03B7
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    if ((((((c2) == (53)) and 1 or 0))) == 0) then
            goto L03D6
        end
    -- 03C0
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L03D0
        end
    -- 03C5
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L03D5
    -- 03D0
    ::L03D0::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 73, ctx))
    -- 03D5
    ::L03D5::
            goto L03E0
    -- 03D6
    ::L03D6::
    if ((((((c2) == (72)) and 1 or 0))) == 0) then
            goto L03E0
        end
    -- 03DB
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    -- 03E0
    ::L03E0::
            goto L03ED
    -- 03E1
    ::L03E1::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 03ED
    ::L03ED::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c1 = ((((RET) ~= (53)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0408
        end
    -- 03FE
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L040B
    -- 0408
    ::L0408::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 040B
    ::L040B::
    RET = i16(0)
    return RET
end

-- the subroutine at 0411
function M.level7_inf_sub_0411(bp, sb, ra)
    local v12
    local ctx = {}
    -- 0411
    v12 = M.level7_inf_sub_0271(361, 3, -1, 1, 0, 1, 2, 4, 992, -1, (bp - 12), bp, 1055)
    -- 041F
    R[7] = i16(v12)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0445
        end
    -- 0427
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L0438
        end
    -- 0431
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L043E
    -- 0438
    ::L0438::
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    -- 043E
    ::L043E::
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    do
        return RET
    end
    -- 0445
    ::L0445::
    if ((((((((((R[7]) == (2)) and 1 or 0))) ~= 0) or ((((((R[7]) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0454
        end
    -- 044E
    ctx = {}
    RET = i16(olol_createHandItem(115, 0, 0, ctx))
    do
        return RET
    end
    -- 0454
    ::L0454::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L045F
        end
    -- 0459
    ctx = {}
    RET = i16(olol_createHandItem(223, 0, 0, ctx))
    -- 045F
    ::L045F::
    return RET
end

-- the subroutine at 0460
function M.level7_inf_sub_0460(bp, sb, ra)
    local v13
    local ctx = {}
    -- 0460
    v13 = M.level7_inf_sub_0271(265, 0, -1, 1, 0, 1, 2, 3, 993, -1, (bp - 12), bp, 1134)
    -- 046E
    R[7] = i16(v13)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L047D
        end
    -- 0476
    ctx = {}
    RET = i16(olol_createHandItem(243, 10, 0, ctx))
    do
        return RET
    end
    -- 047D
    ::L047D::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L04A0
        end
    -- 0482
    ctx = {}
    RET = i16(olol_getWallType(993, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L0493
        end
    -- 048C
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L0499
    -- 0493
    ::L0493::
    ctx = {}
    RET = i16(olol_createHandItem(216, 0, 0, ctx))
    -- 0499
    ::L0499::
    ctx = {}
    RET = i16(olol_setWallType(993, 3, 0, ctx))
    do
        return RET
    end
    -- 04A0
    ::L04A0::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L04AA
        end
    -- 04A5
    ctx = {}
    RET = i16(olol_createHandItem(122, 0, 0, ctx))
    -- 04AA
    ::L04AA::
    return RET
end

-- the subroutine at 04AB
function M.level7_inf_sub_04AB(bp, sb, ra)
    local ctx = {}
    -- 04AB
    return RET
end

-- the subroutine at 04CF
function M.level7_inf_sub_04CF(bp, sb, ra)
    local F = M.frame(1231)
    local c16, c2, v14, v15
    local ctx = {}
    -- 04CF
    ctx = {}
    RET = i16(olol_getWallType(994, 2, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    v14 = M.level7_inf_sub_0271(265, 1, -1, 1, -65, 1, 2, 3, 994, 545, (bp - 13), bp, 1254)
    -- 04E6
    R[7] = i16(v14)
    ctx = {}
    RET = i16(olol_getWallType(994, 2, ctx))
    if ((((((((((c2) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0508
        end
    -- 04F7
    v15 = M.level7_inf_sub_04AB((bp - 3), bp, 1273)
    -- 04F9
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c16 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 0508
    ::L0508::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0515
        end
    -- 050D
    ctx = {}
    RET = i16(olol_createHandItem(145, 0, 0, ctx))
    do
        return RET
    end
    -- 0515
    ::L0515::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0522
        end
    -- 051A
    ctx = {}
    RET = i16(olol_createHandItem(234, 0, 0, ctx))
    do
        return RET
    end
    -- 0522
    ::L0522::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L052C
        end
    -- 0527
    ctx = {}
    RET = i16(olol_createHandItem(51, 0, 0, ctx))
    -- 052C
    ::L052C::
    return RET
end

-- the subroutine at 052E
function M.level7_inf_sub_052E(bp, sb, ra)
    local F = M.frame(1326)
    local c16, c2, v17, v18
    local ctx = {}
    -- 052E
    ctx = {}
    RET = i16(olol_getWallType(995, 2, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    v17 = M.level7_inf_sub_0271(275, 3, -1, 1, -15, 1, 2, 4, 995, 546, (bp - 13), bp, 1349)
    -- 0545
    R[7] = i16(v17)
    ctx = {}
    RET = i16(olol_getWallType(995, 2, ctx))
    if ((((((((((c2) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0567
        end
    -- 0556
    v18 = M.level7_inf_sub_04AB((bp - 3), bp, 1368)
    -- 0558
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c16 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 0567
    ::L0567::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0574
        end
    -- 056C
    ctx = {}
    RET = i16(olol_createHandItem(217, 0, 0, ctx))
    do
        return RET
    end
    -- 0574
    ::L0574::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0580
        end
    -- 0579
    ctx = {}
    RET = i16(olol_createHandItem(91, 0, 0, ctx))
    do
        return RET
    end
    -- 0580
    ::L0580::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L058D
        end
    -- 0585
    ctx = {}
    RET = i16(olol_createHandItem(234, 0, 0, ctx))
    do
        return RET
    end
    -- 058D
    ::L058D::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0598
        end
    -- 0592
    ctx = {}
    RET = i16(olol_createHandItem(246, 0, 0, ctx))
    -- 0598
    ::L0598::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level7_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 059B
    ctx = {}
    RET = i16(olol_testGameFlag(46, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L05AA
        end
    -- 05A3
    ctx = {}
    RET = i16(olol_pitDrop(1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(46, 0, ctx))
    -- 05AA
    ::L05AA::
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(273, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level7_inf_f1025(bp, sb, ra)
    local c19, c20, c21, c22
    local ctx = {}
    -- 05B6
    ctx = {}
    RET = i16(olol_testGameFlag(130, ctx))
    if ((RET) == 0) then
            goto L0611
        end
    -- 05BD
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(203, 128, 64, 2, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c20 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(203, 128, 192, 2, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c21 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(271, 128, 64, 1, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c22 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(271, 128, 192, 1, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(130, 0, ctx))
            goto L0616
    -- 0611
    ::L0611::
    ctx = {}
    RET = i16(olol_setGameFlag(130, 1, ctx))
    -- 0616
    ::L0616::
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(302, 128, 128, 1, 3, i16((RET) - (1)), 4, ctx))
    return RET
end

-- the function 455: the mask of the trigger 0x0002
function M.level7_inf_f455(bp, sb, ra)
    local ctx = {}
    -- 062C
    ctx = {}
    RET = i16(olol_testGameFlag(138, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0639
        end
    -- 0634
    ctx = {}
    RET = i16(olol_setGameFlag(138, 1, ctx))
    -- 0639
    ::L0639::
    return RET
end

-- the function 237: the mask of the trigger 0x0040
function M.level7_inf_f237(bp, sb, ra)
    local F = M.frame(1595)
    local c23, c24, c25, c26, c27, c32, c33, c34, p35, p36, v28, v29, v30, v31
    local ctx = {}
    -- 063B
    ctx = {}
    RET = i16(olol_getWallType(268, 1, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0648
        end
    -- 0646
    do
        return RET
    end
    -- 0648
    ::L0648::
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(15, ctx))
    F.l1 = i16(RET)
    F.l2 = i16(i16((F.l1) + (1)))
    F.l3 = i16(i16((F.l2) + (4)))
    -- 0655
    ::L0655::
    if ((((((F.l3) > (F.l2)) and 1 or 0))) == 0) then
            goto L06D2
        end
    -- 065A
    F.l4 = i16(i16((F.l2) & (3)))
    c23 = i16((142) + (F.l4))
    c24 = F.l1
    c25 = F.l2
    c26 = F.l3
    c27 = F.l4
    ctx = {}
    RET = i16(olol_testGameFlag(i16((142) + (F.l4)), ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L06CD
        end
    -- 0669
    if ((((((c24) == (0)) and 1 or 0))) == 0) then
            goto L0678
        end
    -- 066E
    v28 = M.level7_inf_sub_0077(268, 1, 7, 992, 1, (bp - 11), bp, 1655)
    -- 0677
    -- 0678
    ::L0678::
    if ((((((c24) == (3)) and 1 or 0))) == 0) then
            goto L0687
        end
    -- 067D
    v29 = M.level7_inf_sub_0077(268, 1, 7, 993, 1, (bp - 11), bp, 1670)
    -- 0686
    -- 0687
    ::L0687::
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(15, c27, ctx))
    if ((((((c27) == (0)) and 1 or 0))) == 0) then
            goto L06A0
        end
    -- 0690
    v30 = M.level7_inf_sub_0077(992, 1, 7, 268, 1, (bp - 11), bp, 1689)
    -- 0699
    ctx = {}
    RET = i16(olol_setWallType(268, 1, 45, ctx))
    -- 06A0
    ::L06A0::
    if ((((((c27) == (1)) and 1 or 0))) == 0) then
            goto L06AB
        end
    -- 06A5
    ctx = {}
    RET = i16(olol_setWallType(268, 1, 31, ctx))
    -- 06AB
    ::L06AB::
    if ((((((c27) == (2)) and 1 or 0))) == 0) then
            goto L06B6
        end
    -- 06B0
    ctx = {}
    RET = i16(olol_setWallType(268, 1, 47, ctx))
    -- 06B6
    ::L06B6::
    if ((((((c27) == (3)) and 1 or 0))) == 0) then
            goto L06CB
        end
    -- 06BB
    v31 = M.level7_inf_sub_0077(993, 1, 7, 268, 1, (bp - 11), bp, 1732)
    -- 06C4
    ctx = {}
    RET = i16(olol_setWallType(268, 1, 45, ctx))
    -- 06CB
    ::L06CB::
    do
        return RET
    end
    -- 06CD
    ::L06CD::
    F.l2 = i16(i16((c25) + (1)))
            goto L0655
    -- 06D2
    ::L06D2::
    c32 = F.l1
    c33 = F.l2
    c34 = F.l3
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_setWallType(268, -1, 0, ctx))
    return RET
end

-- the function 268: the mask of the trigger 0x00C0
function M.level7_inf_f268(bp, sb, ra)
    local F = M.frame(1758)
    local c1, c25, c32, c38, c6, p39, v37, v40
    local ctx = {}
    -- 06DE
    ctx = {}
    RET = i16(olol_getWallType(268, 1, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(268, 1, ctx))
    if ((((((c1) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L06F4
        end
    -- 06F2
    do
        return RET
    end
    -- 06F4
    ::L06F4::
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(15, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) == (0)) and 1 or 0))) ~= 0) and ((((((R[0]) == (128)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0736
        end
    -- 0703
    c32 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 16, ctx))
    if ((i16((RET) & (2048))) == 0) then
            goto L0736
        end
    -- 070D
    v37 = M.level7_inf_sub_0077(268, 1, 9, 219, 1, (bp - 9), bp, 1814)
    -- 0716
    ctx = {}
    RET = i16(olol_setGameFlag(i16((142) + (c32)), 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(268, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_crossFadeRegion(112, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    -- 0736
    ::L0736::
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L0760
        end
    -- 073B
    c6 = i16((142) + (F.l1))
    c38 = F.l1
    ctx = {}
    RET = i16(olol_setGameFlag(i16((142) + (F.l1)), 1, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(10, ctx))
    ctx = {}
    RET = i16(olol_setWallType(268, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_crossFadeRegion(112, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    -- 0760
    ::L0760::
    p39 = (F.l2 or 0)
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L07C8
        end
    -- 0765
    c32 = F.l1
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0775
        end
    -- 076D
    ctx = {}
    ctx[1] = (F.l2 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 33, ctx))
    do
        return RET
    end
    -- 0775
    ::L0775::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    c25 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L078F
        end
    -- 0785
    ctx = {}
    ctx[1] = c25
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    p39 = c25
            goto L07C8
    -- 078F
    ::L078F::
    ctx = {}
    ctx[1] = 20
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((((((c25) == (245)) and 1 or 0))) ~= 0) and ((((((-1) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L07C0
        end
    -- 079D
    ctx = {}
    RET = i16(olol_setGameFlag(i16((142) + (c32)), 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(268, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_crossFadeRegion(112, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    p39 = c25
            goto L07C8
    -- 07C0
    ::L07C0::
    ctx = {}
    ctx[1] = c25
    RET = i16(olol_playCharacterScriptChat(1, 0, 34, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    p39 = c25
    -- 07C8
    ::L07C8::
    if ((((((((((F.l1) == (3)) and 1 or 0))) ~= 0) and ((((((R[0]) == (128)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0805
        end
    -- 07D2
    c32 = F.l1
    v40 = M.level7_inf_sub_0077(268, 1, 9, 219, 1, (bp - 9), bp, 2011)
    -- 07DB
    ctx = {}
    RET = i16(olol_setGameFlag(i16((142) + (c32)), 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(268, 219, 9, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(268, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_crossFadeRegion(112, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    -- 0805
    ::L0805::
    return RET
end

-- the function 420: the mask of the trigger 0x0002
function M.level7_inf_f420(bp, sb, ra)
    local c19, c20, v41
    local ctx = {}
    -- 0808
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    v41 = M.level7_inf_sub_00CC((bp - 2), bp, 2064)
    -- 0810
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(321, 192, 64, 2, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c20 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(321, 192, 192, 2, 2, i16((RET) - (1)), 4, ctx))
    return RET
end

-- the function 361: the mask of the trigger 0x0040
function M.level7_inf_f361(bp, sb, ra)
    local v42, v43
    local ctx = {}
    -- 0839
    v42 = M.level7_inf_sub_0411((bp - 2), bp, 2107)
    -- 083B
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0845
        end
    -- 0841
    v43 = M.level7_inf_sub_0006(37, (bp - 3), bp, 2116)
    -- 0844
    -- 0845
    ::L0845::
    return RET
end

-- the function 360: the mask of the trigger 0x0400
function M.level7_inf_f360(bp, sb, ra)
    local v44
    local ctx = {}
    -- 0847
    v44 = M.level7_inf_sub_0411((bp - 2), bp, 2121)
    -- 0849
    return RET
end

-- the function 261: the mask of the trigger 0x0040
function M.level7_inf_f261(bp, sb, ra)
    local ctx = {}
    -- 084B
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(293, 0, ctx))
    return RET
end

-- the function 262: the mask of the trigger 0x0040
function M.level7_inf_f262(bp, sb, ra)
    local c45, v46
    local ctx = {}
    -- 0852
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c45 = RET
    v46 = M.level7_inf_sub_00E9(c45, 262, 2, 68, 0, 141, (bp - 8), bp, 2141)
    -- 085D
    return RET
end

-- the function 295: the mask of the trigger 0x0040
function M.level7_inf_f295(bp, sb, ra)
    local c45, v47
    local ctx = {}
    -- 0860
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c45 = RET
    v47 = M.level7_inf_sub_00E9(c45, 295, 3, 67, 1, 140, (bp - 8), bp, 2155)
    -- 086B
    return RET
end

-- the function 169: the mask of the trigger 0x0002
function M.level7_inf_f169(bp, sb, ra)
    local c19, c20, v48
    local ctx = {}
    -- 086E
    v48 = M.level7_inf_sub_00CC((bp - 2), bp, 2160)
    -- 0870
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(139, 128, 128, 0, 3, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c20 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(107, 128, 128, 1, 3, i16((RET) - (1)), 4, ctx))
    return RET
end

-- the function 265: the mask of the trigger 0x0040
function M.level7_inf_f265(bp, sb, ra)
    local v49, v50
    local ctx = {}
    -- 0899
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L08A2
        end
    -- 089F
    v49 = M.level7_inf_sub_0460((bp - 2), bp, 2209)
    -- 08A1
            goto L08A4
    -- 08A2
    ::L08A2::
    v50 = M.level7_inf_sub_04CF((bp - 2), bp, 2212)
    -- 08A4
    ::L08A4::
    return RET
end

-- the function 233: the mask of the trigger 0x0400
function M.level7_inf_f233(bp, sb, ra)
    local v51
    local ctx = {}
    -- 08A6
    v51 = M.level7_inf_sub_0460((bp - 2), bp, 2216)
    -- 08A8
    return RET
end

-- the function 296: the mask of the trigger 0x0002
function M.level7_inf_f296(bp, sb, ra)
    local ctx = {}
    -- 08AA
    ctx = {}
    RET = i16(olol_setWallType(108, -1, 1, ctx))
    return RET
end

-- the function 109: the mask of the trigger 0x0002
function M.level7_inf_f109(bp, sb, ra)
    local ctx = {}
    -- 08B1
    ctx = {}
    RET = i16(olol_setWallType(295, -1, 1, ctx))
    return RET
end

-- the function 266: the mask of the trigger 0x0400
function M.level7_inf_f266(bp, sb, ra)
    local v52
    local ctx = {}
    -- 08B9
    v52 = M.level7_inf_sub_04CF((bp - 2), bp, 2235)
    -- 08BB
    return RET
end

-- the function 524: the mask of the trigger 0x0040
function M.level7_inf_f524(bp, sb, ra)
    local F = M.frame(2237)
    local c2, p53
    local ctx = {}
    -- 08BD
    ctx = {}
    RET = i16(olol_getWallType(524, 0, ctx))
    p53 = (F.l1 or 0)
    if ((((((RET) == (32)) and 1 or 0))) == 0) then
            goto L08E2
        end
    -- 08C8
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 490, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 490, 128, 128, 8, 1, -1, -1, ctx))
    p53 = c2
    -- 08E2
    ::L08E2::
    return RET
end

-- the function 522: the mask of the trigger 0x0040
function M.level7_inf_f522(bp, sb, ra)
    local ctx = {}
    -- 08E5
    ctx = {}
    RET = i16(olol_getWallType(522, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L08F8
        end
    -- 08EF
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(522, -1, 0, ctx))
    -- 08F8
    ::L08F8::
    return RET
end

-- the function 554: the mask of the trigger 0x0002
function M.level7_inf_f554(bp, sb, ra)
    local F = M.frame(2298)
    local c54, c55, c56, p57
    local ctx = {}
    -- 08FA
    ctx = {}
    RET = i16(olol_getWallType(522, 0, ctx))
    p57 = (F.l1 or 0)
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L093D
        end
    -- 0905
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(522, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c54 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = (F.l1 or 0)
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(616, 64, 64, 0, 2, i16((RET) - (1)), 7, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c55 = F.l1
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c56 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = c55
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(580, 192, 192, 0, 2, i16((RET) - (1)), 7, ctx))
    p57 = c55
    -- 093D
    ::L093D::
    return RET
end

-- the function 513: the mask of the trigger 0x0040
function M.level7_inf_f513(bp, sb, ra)
    local ctx = {}
    -- 0940
    ctx = {}
    RET = i16(olol_getWallType(513, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0953
        end
    -- 094A
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(513, -1, 0, ctx))
    -- 0953
    ::L0953::
    return RET
end

-- the function 425: the mask of the trigger 0x0002
function M.level7_inf_f425(bp, sb, ra)
    local v58
    local ctx = {}
    -- 0955
    v58 = M.level7_inf_sub_00CC((bp - 2), bp, 2391)
    -- 0957
    return RET
end

-- the function 392: the mask of the trigger 0x0040
function M.level7_inf_f392(bp, sb, ra)
    local ctx = {}
    -- 0959
    ctx = {}
    RET = i16(olol_getWallType(423, 1, ctx))
    if ((((((RET) ~= (45)) and 1 or 0))) == 0) then
            goto L097A
        end
    -- 0963
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(423, 1, 45, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(218, 0, 0, 7, 423, 255, 128, 8, ctx))
    -- 097A
    ::L097A::
    return RET
end

-- the function 433: the mask of the trigger 0x8040
function M.level7_inf_f433(bp, sb, ra)
    local v59, v60, v61
    local ctx = {}
    -- 097C
    if ((((((R[0]) == (-32768)) and 1 or 0))) == 0) then
            goto L0989
        end
    -- 0982
    ctx = {}
    RET = i16(olol_updateBlockAnimations(433, 3, 27, 28, ctx))
    -- 0989
    ::L0989::
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_getWallType(430, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L09A5
        end
    -- 0996
    ctx = {}
    RET = i16(olol_setWallType(430, -1, 0, ctx))
    v59 = M.level7_inf_sub_01A2(431, 8, 431, (bp - 5), bp, 2467)
    -- 09A3
    do
        return RET
    end
    -- 09A5
    ::L09A5::
    ctx = {}
    RET = i16(olol_getWallType(431, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L09BE
        end
    -- 09AF
    ctx = {}
    RET = i16(olol_setWallType(431, -1, 0, ctx))
    v60 = M.level7_inf_sub_01A2(432, 8, 432, (bp - 5), bp, 2492)
    -- 09BC
    do
        return RET
    end
    -- 09BE
    ::L09BE::
    ctx = {}
    RET = i16(olol_getWallType(432, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L09D7
        end
    -- 09C8
    ctx = {}
    RET = i16(olol_setWallType(432, -1, 0, ctx))
    v61 = M.level7_inf_sub_01A2(430, 8, 430, (bp - 5), bp, 2517)
    -- 09D5
    do
        return RET
    end
    -- 09D7
    ::L09D7::
    return RET
end

-- the function 426: the mask of the trigger 0x0002
function M.level7_inf_f426(bp, sb, ra)
    local ctx = {}
    -- 09D9
    ctx = {}
    RET = i16(olol_getWallType(427, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L09EC
        end
    -- 09E3
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(427, -1, 46, ctx))
    -- 09EC
    ::L09EC::
    return RET
end

-- the function 495: the mask of the trigger 0x0083
function M.level7_inf_f495(bp, sb, ra)
    local v62
    local ctx = {}
    -- 09EE
    v62 = M.level7_inf_sub_0021(495, 463, 2, 8, 527, (bp - 7), bp, 2552)
    -- 09F8
    return RET
end

-- the function 207: the mask of the trigger 0x0083
function M.level7_inf_f207(bp, sb, ra)
    local v63
    local ctx = {}
    -- 09FB
    v63 = M.level7_inf_sub_0021(207, 206, 1, 8, 208, (bp - 7), bp, 2565)
    -- 0A05
    return RET
end

-- the function 118: the mask of the trigger 0x0083
function M.level7_inf_f118(bp, sb, ra)
    local v64
    local ctx = {}
    -- 0A08
    v64 = M.level7_inf_sub_0021(118, 86, 2, 6, 150, (bp - 7), bp, 2576)
    -- 0A10
    return RET
end

-- the function 124: the mask of the trigger 0x0083
function M.level7_inf_f124(bp, sb, ra)
    local v65
    local ctx = {}
    -- 0A13
    v65 = M.level7_inf_sub_0021(124, 92, 2, 8, 156, (bp - 7), bp, 2587)
    -- 0A1B
    return RET
end

-- the function 274: the mask of the trigger 0x0400
function M.level7_inf_f274(bp, sb, ra)
    local v66
    local ctx = {}
    -- 0A1E
    v66 = M.level7_inf_sub_052E((bp - 2), bp, 2592)
    -- 0A20
    return RET
end

-- the function 275: the mask of the trigger 0x0040
function M.level7_inf_f275(bp, sb, ra)
    local v67
    local ctx = {}
    -- 0A22
    v67 = M.level7_inf_sub_052E((bp - 2), bp, 2596)
    -- 0A24
    return RET
end

-- the function 371: the mask of the trigger 0x0040
function M.level7_inf_f371(bp, sb, ra)
    local F = M.frame(2598)
    local c2, p68
    local ctx = {}
    -- 0A26
    ctx = {}
    RET = i16(olol_getWallType(371, 3, ctx))
    p68 = (F.l1 or 0)
    if ((((((RET) == (32)) and 1 or 0))) == 0) then
            goto L0A49
        end
    -- 0A31
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(69, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 274, 128, 128, 8, 2, -1, -1, ctx))
    p68 = c2
    -- 0A49
    ::L0A49::
    return RET
end

-- the function 366: the mask of the trigger 0x8040
function M.level7_inf_f366(bp, sb, ra)
    local v69
    local ctx = {}
    -- 0A4C
    ctx = {}
    RET = i16(olol_getWallType(367, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0A72
        end
    -- 0A56
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_getWallType(367, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A6C
        end
    -- 0A63
    v69 = M.level7_inf_sub_01A2(367, 8, 367, (bp - 5), bp, 2666)
    -- 0A6A
            goto L0A72
    -- 0A6C
    ::L0A6C::
    ctx = {}
    RET = i16(olol_setWallType(367, -1, 0, ctx))
    -- 0A72
    ::L0A72::
    return RET
end

-- the function 367: the mask of the trigger 0x0082
function M.level7_inf_f367(bp, sb, ra)
    local v70
    local ctx = {}
    -- 0A74
    v70 = M.level7_inf_sub_01D6(367, 8, 367, (bp - 5), bp, 2683)
    -- 0A7B
    return RET
end

-- the function 430: the mask of the trigger 0x0082
function M.level7_inf_f430(bp, sb, ra)
    local v71
    local ctx = {}
    -- 0A7E
    v71 = M.level7_inf_sub_01D6(430, 8, 430, (bp - 5), bp, 2693)
    -- 0A85
    return RET
end

-- the function 431: the mask of the trigger 0x0082
function M.level7_inf_f431(bp, sb, ra)
    local v72
    local ctx = {}
    -- 0A88
    v72 = M.level7_inf_sub_01D6(431, 8, 431, (bp - 5), bp, 2703)
    -- 0A8F
    return RET
end

-- the function 432: the mask of the trigger 0x0082
function M.level7_inf_f432(bp, sb, ra)
    local v73
    local ctx = {}
    -- 0A92
    v73 = M.level7_inf_sub_01D6(432, 8, 432, (bp - 5), bp, 2713)
    -- 0A99
    return RET
end

-- the function 227: the mask of the trigger 0x0040
function M.level7_inf_f227(bp, sb, ra)
    local ctx = {}
    -- 0A9C
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(258, -1, 0, 1, ctx))
    return RET
end

-- the function 290: the mask of the trigger 0x0083
function M.level7_inf_f290(bp, sb, ra)
    local c1, v74
    local ctx = {}
    -- 0AA8
    ctx = {}
    RET = i16(olol_testGameFlag(125, ctx))
    c1 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0ACA
        end
    -- 0AB5
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 20, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(125, 1, ctx))
    -- 0ABE
    ::L0ABE::
    ctx = {}
    RET = i16(olol_characterSays(-2, -1, -1, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L0ACA
        end
    -- 0AC8
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0ABE
    -- 0ACA
    ::L0ACA::
    v74 = M.level7_inf_sub_0021(290, 258, 2, 6, 322, (bp - 7), bp, 2772)
    -- 0AD4
    return RET
end

-- the function 130: the mask of the trigger 0x0040
function M.level7_inf_f130(bp, sb, ra)
    local ctx = {}
    -- 0AD7
    ctx = {}
    RET = i16(olol_testGameFlag(588, ctx))
    if ((RET) == 0) then
            goto L0AE3
        end
    -- 0ADE
    ctx = {}
    RET = i16(olol_setWallType(98, -1, 1, ctx))
    -- 0AE3
    ::L0AE3::
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(130, -1, 0, ctx))
    return RET
end

-- the function 98: the mask of the trigger 0x0003
function M.level7_inf_f98(bp, sb, ra)
    local v75
    local ctx = {}
    -- 0AEE
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0B0A
        end
    -- 0AF4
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
    RET = i16(olol_setGlobalVar(0, 0, 130, ctx))
    do
        return RET
    end
    -- 0B0A
    ::L0B0A::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0B1B
        end
    -- 0B0F
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B1A
        end
    -- 0B15
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0B1A
    ::L0B1A::
    do
        return RET
    end
    -- 0B1B
    ::L0B1B::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0B7A
        end
    -- 0B20
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(58, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B46
        end
    -- 0B2E
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 0, 256, 56, 30, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 8, 0, 0, 100, 1, -1, 0, ctx))
    -- 0B46
    ::L0B46::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(2, 2, ctx))
    v75 = M.level7_inf_sub_0220(1, 0, (bp - 4), bp, 2895)
    -- 0B4F
    ctx = {}
    RET = i16(olol_prepareSpecialScene(1, 1, 1, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(58, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B69
        end
    -- 0B61
    ctx = {}
    RET = i16(olol_playMusicTrack(279, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    -- 0B69
    ::L0B69::
    ctx = {}
    RET = i16(olol_testGameFlag(59, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B7A
        end
    -- 0B71
    ctx = {}
    RET = i16(olol_setGameFlag(59, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 2, 7, ctx))
    -- 0B7A
    ::L0B7A::
    return RET
end

-- the function 66: the mask of the trigger 0x0040
function M.level7_inf_f66(bp, sb, ra)
    local c76, v77, v78, v79, v80
    local ctx = {}
    -- 0B7C
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(262, 112, 321, 130, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0BC5
        end
    -- 0B8C
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 130, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(58, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0BA9
        end
    -- 0BA5
    ctx = {}
    RET = i16(olol_playMusicTrack(273, ctx))
    -- 0BA9
    ::L0BA9::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(4, ctx))
    c76 = (((RET) == 0) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(9, ctx))
    if ((((((c76) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0BC4
        end
    -- 0BBC
    ctx = {}
    RET = i16(olol_addRemoveCharacter(4, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 19, ctx))
    -- 0BC4
    ::L0BC4::
    do
        return RET
    end
    -- 0BC5
    ::L0BC5::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(47, 57, 89, 101, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0C16
        end
    -- 0BD0
    ctx = {}
    RET = i16(olol_playSoundEffect(112, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(56, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0C10
        end
    -- 0BDB
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(56, 1, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(3, 1, 40, 40, 8, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 4, 8, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(276, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 5, 12, 8, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 2, 8, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(2, 2, ctx))
    v77 = M.level7_inf_sub_0220(1, 0, (bp - 4), bp, 3086)
    -- 0C0E
            goto L0C15
    -- 0C10
    ::L0C10::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 2, 28, ctx))
    -- 0C15
    ::L0C15::
    do
        return RET
    end
    -- 0C16
    ::L0C16::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(135, 18, 185, 70, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0C6E
        end
    -- 0C23
    ctx = {}
    RET = i16(olol_testGameFlag(57, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0C68
        end
    -- 0C2B
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(57, 1, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(4, 1, 96, 8, 8, i16((i16((8) | (128))) | (4)), ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(115, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 2, 7, 10, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(277, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 8, 9, 10, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 2, 9, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(2, 2, ctx))
    v78 = M.level7_inf_sub_0220(1, 0, (bp - 4), bp, 3174)
    -- 0C66
            goto L0C6D
    -- 0C68
    ::L0C68::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 2, 8, ctx))
    -- 0C6D
    ::L0C6D::
    do
        return RET
    end
    -- 0C6E
    ::L0C6E::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(257, 60, 289, 93, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0CCF
        end
    -- 0C7B
    ctx = {}
    RET = i16(olol_testGameFlag(139, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0C8F
        end
    -- 0C84
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 2, 10, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(139, 1, ctx))
    do
        return RET
    end
    -- 0C8F
    ::L0C8F::
    ctx = {}
    RET = i16(olol_testGameFlag(58, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0CCF
        end
    -- 0C97
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(58, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 3, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    v79 = M.level7_inf_sub_0220(0, 0, (bp - 4), bp, 3249)
    -- 0CB1
    ctx = {}
    RET = i16(olol_loadTimScript(0, 5, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(2, 2, ctx))
    v80 = M.level7_inf_sub_0220(1, 0, (bp - 4), bp, 3269)
    -- 0CC5
    ctx = {}
    RET = i16(olol_playMusicTrack(273, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(9, 1, ctx))
    do
        return RET
    end
    -- 0CCF
    ::L0CCF::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 2, 30, ctx))
    return RET
end

-- the function 58: the mask of the trigger 0x0002
function M.level7_inf_f58(bp, sb, ra)
    local v81, v82
    local ctx = {}
    -- 0CD6
    ctx = {}
    RET = i16(olol_getWallType(999, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D09
        end
    -- 0CE0
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 1, 21, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 31, -1, -1, ctx))
    v81 = M.level7_inf_sub_0069((bp - 2), bp, 3315)
    -- 0CF3
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 22, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 32, -1, -1, ctx))
    v82 = M.level7_inf_sub_0069((bp - 2), bp, 3328)
    -- 0D00
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(999, 0, 1, ctx))
    -- 0D09
    ::L0D09::
    return RET
end

-- the function 489: the mask of the trigger 0x0040
function M.level7_inf_f489(bp, sb, ra)
    local ctx = {}
    -- 0D0B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 26, ctx))
    return RET
end

-- the function 161: the mask of the trigger 0x0040
function M.level7_inf_f161(bp, sb, ra)
    local v83
    local ctx = {}
    -- 0D12
    v83 = M.level7_inf_sub_0006(36, (bp - 3), bp, 3349)
    -- 0D15
    return RET
end

-- the function 289: the mask of the trigger 0x0040
function M.level7_inf_f289(bp, sb, ra)
    local v84
    local ctx = {}
    -- 0D18
    v84 = M.level7_inf_sub_0006(36, (bp - 3), bp, 3355)
    -- 0D1B
    return RET
end

-- the function 482: the mask of the trigger 0x0040
function M.level7_inf_f482(bp, sb, ra)
    local v85
    local ctx = {}
    -- 0D1E
    v85 = M.level7_inf_sub_0006(36, (bp - 3), bp, 3361)
    -- 0D21
    return RET
end

-- the function 171: the mask of the trigger 0x0040
function M.level7_inf_f171(bp, sb, ra)
    local v86
    local ctx = {}
    -- 0D24
    v86 = M.level7_inf_sub_0006(36, (bp - 3), bp, 3367)
    -- 0D27
    return RET
end

-- the function 270: the mask of the trigger 0x0040
function M.level7_inf_f270(bp, sb, ra)
    local v87
    local ctx = {}
    -- 0D2A
    v87 = M.level7_inf_sub_0006(37, (bp - 3), bp, 3373)
    -- 0D2D
    return RET
end

-- the function 162: the mask of the trigger 0x0002
function M.level7_inf_f162(bp, sb, ra)
    local ctx = {}
    -- 0D30
    ctx = {}
    RET = i16(olol_testGameFlag(548, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D43
        end
    -- 0D39
    ctx = {}
    RET = i16(olol_setGameFlag(548, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 40, ctx))
    -- 0D43
    ::L0D43::
    ctx = {}
    RET = i16(olol_testGameFlag(588, ctx))
    if ((RET) == 0) then
            goto L0D4F
        end
    -- 0D4A
    ctx = {}
    RET = i16(olol_setWallType(98, -1, 1, ctx))
    -- 0D4F
    ::L0D4F::
    return RET
end

-- the function 242: the mask of the trigger 0x0040
function M.level7_inf_f242(bp, sb, ra)
    local ctx = {}
    -- 0D51
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 41, ctx))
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
    { name = "level7_inf_main", kind = "main", index = -1, formals = 1, frame = 3 },
    { name = "level7_inf_sub_0006", kind = "subroutine", index = 6, formals = 1, frame = 3 },
    { name = "level7_inf_sub_0021", kind = "subroutine", index = 33, formals = 5, frame = 3 },
    { name = "level7_inf_sub_0069", kind = "subroutine", index = 105, formals = 0, frame = 3 },
    { name = "level7_inf_sub_0077", kind = "subroutine", index = 119, formals = 5, frame = 3 },
    { name = "level7_inf_sub_00CC", kind = "subroutine", index = 204, formals = 0, frame = 3 },
    { name = "level7_inf_sub_00E9", kind = "subroutine", index = 233, formals = 6, frame = 3 },
    { name = "level7_inf_sub_01A2", kind = "subroutine", index = 418, formals = 3, frame = 3 },
    { name = "level7_inf_sub_01D6", kind = "subroutine", index = 470, formals = 3, frame = 3 },
    { name = "level7_inf_sub_0220", kind = "subroutine", index = 544, formals = 2, frame = 3 },
    { name = "level7_inf_sub_0271", kind = "subroutine", index = 625, formals = 10, frame = 3 },
    { name = "level7_inf_sub_0411", kind = "subroutine", index = 1041, formals = 0, frame = 3 },
    { name = "level7_inf_sub_0460", kind = "subroutine", index = 1120, formals = 0, frame = 3 },
    { name = "level7_inf_sub_04AB", kind = "subroutine", index = 1195, formals = 0, frame = 3 },
    { name = "level7_inf_sub_04CF", kind = "subroutine", index = 1231, formals = 0, frame = 3 },
    { name = "level7_inf_sub_052E", kind = "subroutine", index = 1326, formals = 0, frame = 3 },
    { name = "level7_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level7_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level7_inf_f455", kind = "function", index = 455, formals = 0, frame = 3 },
    { name = "level7_inf_f237", kind = "function", index = 237, formals = 0, frame = 3 },
    { name = "level7_inf_f268", kind = "function", index = 268, formals = 0, frame = 3 },
    { name = "level7_inf_f420", kind = "function", index = 420, formals = 0, frame = 3 },
    { name = "level7_inf_f361", kind = "function", index = 361, formals = 0, frame = 3 },
    { name = "level7_inf_f360", kind = "function", index = 360, formals = 0, frame = 3 },
    { name = "level7_inf_f261", kind = "function", index = 261, formals = 0, frame = 3 },
    { name = "level7_inf_f262", kind = "function", index = 262, formals = 0, frame = 3 },
    { name = "level7_inf_f295", kind = "function", index = 295, formals = 0, frame = 3 },
    { name = "level7_inf_f169", kind = "function", index = 169, formals = 0, frame = 3 },
    { name = "level7_inf_f265", kind = "function", index = 265, formals = 0, frame = 3 },
    { name = "level7_inf_f233", kind = "function", index = 233, formals = 0, frame = 3 },
    { name = "level7_inf_f296", kind = "function", index = 296, formals = 0, frame = 3 },
    { name = "level7_inf_f109", kind = "function", index = 109, formals = 0, frame = 3 },
    { name = "level7_inf_f266", kind = "function", index = 266, formals = 0, frame = 3 },
    { name = "level7_inf_f524", kind = "function", index = 524, formals = 0, frame = 3 },
    { name = "level7_inf_f522", kind = "function", index = 522, formals = 0, frame = 3 },
    { name = "level7_inf_f554", kind = "function", index = 554, formals = 0, frame = 3 },
    { name = "level7_inf_f513", kind = "function", index = 513, formals = 0, frame = 3 },
    { name = "level7_inf_f425", kind = "function", index = 425, formals = 0, frame = 3 },
    { name = "level7_inf_f392", kind = "function", index = 392, formals = 0, frame = 3 },
    { name = "level7_inf_f433", kind = "function", index = 433, formals = 0, frame = 3 },
    { name = "level7_inf_f426", kind = "function", index = 426, formals = 0, frame = 3 },
    { name = "level7_inf_f495", kind = "function", index = 495, formals = 0, frame = 3 },
    { name = "level7_inf_f207", kind = "function", index = 207, formals = 0, frame = 3 },
    { name = "level7_inf_f118", kind = "function", index = 118, formals = 0, frame = 3 },
    { name = "level7_inf_f124", kind = "function", index = 124, formals = 0, frame = 3 },
    { name = "level7_inf_f274", kind = "function", index = 274, formals = 0, frame = 3 },
    { name = "level7_inf_f275", kind = "function", index = 275, formals = 0, frame = 3 },
    { name = "level7_inf_f371", kind = "function", index = 371, formals = 0, frame = 3 },
    { name = "level7_inf_f366", kind = "function", index = 366, formals = 0, frame = 3 },
    { name = "level7_inf_f367", kind = "function", index = 367, formals = 0, frame = 3 },
    { name = "level7_inf_f430", kind = "function", index = 430, formals = 0, frame = 3 },
    { name = "level7_inf_f431", kind = "function", index = 431, formals = 0, frame = 3 },
    { name = "level7_inf_f432", kind = "function", index = 432, formals = 0, frame = 3 },
    { name = "level7_inf_f227", kind = "function", index = 227, formals = 0, frame = 3 },
    { name = "level7_inf_f290", kind = "function", index = 290, formals = 0, frame = 3 },
    { name = "level7_inf_f130", kind = "function", index = 130, formals = 0, frame = 3 },
    { name = "level7_inf_f98", kind = "function", index = 98, formals = 0, frame = 3 },
    { name = "level7_inf_f66", kind = "function", index = 66, formals = 0, frame = 3 },
    { name = "level7_inf_f58", kind = "function", index = 58, formals = 0, frame = 3 },
    { name = "level7_inf_f489", kind = "function", index = 489, formals = 0, frame = 3 },
    { name = "level7_inf_f161", kind = "function", index = 161, formals = 0, frame = 3 },
    { name = "level7_inf_f289", kind = "function", index = 289, formals = 0, frame = 3 },
    { name = "level7_inf_f482", kind = "function", index = 482, formals = 0, frame = 3 },
    { name = "level7_inf_f171", kind = "function", index = 171, formals = 0, frame = 3 },
    { name = "level7_inf_f270", kind = "function", index = 270, formals = 0, frame = 3 },
    { name = "level7_inf_f162", kind = "function", index = 162, formals = 0, frame = 3 },
    { name = "level7_inf_f242", kind = "function", index = 242, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "PGAS",
    "WIGGLE",
    "PODS.CPS",
    "POD1",
    "POD2_L",
    "POD2",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [455] = 2,
    [237] = 64,
    [268] = 192,
    [420] = 2,
    [361] = 64,
    [360] = 1024,
    [261] = 64,
    [262] = 64,
    [295] = 64,
    [169] = 2,
    [265] = 64,
    [233] = 1024,
    [296] = 2,
    [109] = 2,
    [266] = 1024,
    [524] = 64,
    [522] = 64,
    [554] = 2,
    [513] = 64,
    [425] = 2,
    [392] = 64,
    [433] = 32832,
    [426] = 2,
    [495] = 131,
    [207] = 131,
    [118] = 131,
    [124] = 131,
    [274] = 1024,
    [275] = 64,
    [371] = 64,
    [366] = 32832,
    [367] = 130,
    [430] = 130,
    [431] = 130,
    [432] = 130,
    [227] = 64,
    [290] = 131,
    [130] = 64,
    [98] = 3,
    [66] = 64,
    [58] = 2,
    [489] = 64,
    [161] = 64,
    [289] = 64,
    [482] = 64,
    [171] = 64,
    [270] = 64,
    [162] = 2,
    [242] = 64,
}

return M
