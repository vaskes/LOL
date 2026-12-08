-- Lands of Lore: the script LEVEL24.INF (the pack L24.PAK)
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
function M.level24_inf_main(a1, a2, a3, bp, sb, ra)
    local F = M.frame(0)
    local p1
    local ctx = {}
    -- 0000
    R[7] = i16(0)
    if ((((((a1) == (4)) and 1 or 0))) == 0) then
            goto L000E
        end
    -- 0008
    ctx = {}
    RET = i16(olol_setupDialogueButtons(3, 24, 23, 22, ctx))
    -- 000E
    ::L000E::
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0019
        end
    -- 0013
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 5, -1, -1, ctx))
    -- 0019
    ::L0019::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0024
        end
    -- 001E
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 6, -1, -1, ctx))
    -- 0024
    ::L0024::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L002C
        end
    -- 0029
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 002C
    ::L002C::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0041
        end
    -- 0031
    ::L0031::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L003E
        end
    -- 0036
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L003D
        end
    -- 003C
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 003D
    ::L003D::
            goto L0031
    -- 003E
    ::L003E::
    F.l1 = i16(R[7])
    p1 = F.l1
            goto L0053
    -- 0041
    ::L0041::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L004D
        end
    -- 004A
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 004D
    ::L004D::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p1 = F.l1
    -- 0053
    ::L0053::
    if ((a3) == 0) then
            goto L0057
        end
    -- 0056
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 0057
    ::L0057::
    RET = i16(p1)
    return RET
end

-- the subroutine at 005D
function M.level24_inf_sub_005D(a1, a2, a3, a4, a5, bp, sb, ra)
    local v2
    local ctx = {}
    -- 005D
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L006A
        end
    -- 0065
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 006A
    ::L006A::
    v2 = M.level24_inf_main(a1, a2, a3, (bp - 5), bp, 111)
    -- 006F
    RET = i16(v2)
    return RET
end

-- the subroutine at 0074
function M.level24_inf_sub_0074(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(116)
    local c4, v3
    local ctx = {}
    -- 0074
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v3 = M.level24_inf_sub_005D(a4, a1, a5, a3, a6, (bp - 8), bp, 129)
    -- 0081
    F.l1 = i16(v3)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c4)
    return RET
end

-- the subroutine at 008D
function M.level24_inf_sub_008D(a1, a2, a3, a4, bp, sb, ra)
    local v5
    local ctx = {}
    -- 008D
    v5 = M.level24_inf_sub_0074(0, a1, a2, a3, 1, a4, (bp - 8), bp, 149)
    -- 0095
    RET = i16(v5)
    return RET
end

-- the subroutine at 009A
function M.level24_inf_sub_009A(a1, a2, a3, a4, bp, sb, ra)
    local c6
    local ctx = {}
    -- 009A
    ctx = {}
    RET = i16(olol_testGameFlag(a1, ctx))
    c6 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c6) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L00B0
        end
    -- 00A5
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L00AA
        end
    -- 00A9
    do
        return RET
    end
    -- 00AA
    ::L00AA::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 9, ctx))
    do
        return RET
    end
    -- 00B0
    ::L00B0::
    ctx = {}
    RET = i16(olol_setGameFlag(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((a2) >= (RET)) and 1 or 0))) == 0) then
            goto L00C4
        end
    -- 00BE
    ctx = {}
    RET = i16(olol_createHandItem(a3, a4, 0, ctx))
            goto L00C9
    -- 00C4
    ::L00C4::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 9, ctx))
    -- 00C9
    ::L00C9::
    return RET
end

-- the subroutine at 00CA
function M.level24_inf_sub_00CA(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 00CA
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L00D9
        end
    -- 00D0
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 00D9
    ::L00D9::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00F8
        end
    -- 00E3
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
            goto L0111
    -- 00F8
    ::L00F8::
    if ((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (64)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L010C
        end
    -- 0101
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L0111
    -- 010C
    ::L010C::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0111
    ::L0111::
    return RET
end

-- the subroutine at 0112
function M.level24_inf_sub_0112(a1, a2, a3, a4, bp, sb, ra)
    local v7
    local ctx = {}
    -- 0112
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L0121
        end
    -- 0117
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0121
    ::L0121::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v7 = M.level24_inf_main(a3, -1, 1, (bp - 5), bp, 301)
    -- 012D
    RET = i16(v7)
    return RET
end

-- the subroutine at 0132
function M.level24_inf_sub_0132(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 0132
    ctx = {}
    RET = i16(olol_testGameFlag(a3, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L014D
        end
    -- 013A
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((a1) == (-1)) and 1 or 0))) ~= 0) or ((((((RET) == (a1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L014D
        end
    -- 0144
    ctx = {}
    RET = i16(olol_setGameFlag(a3, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(a4, 0, a2, ctx))
    -- 014D
    ::L014D::
    return RET
end

-- the subroutine at 014E
function M.level24_inf_sub_014E(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 014E
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a4, 1, 0, a3, 0, ctx))
    if ((((((a2) == (1)) and 1 or 0))) == 0) then
            goto L016F
        end
    -- 016B
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 016F
    ::L016F::
    if ((((((a2) == (2)) and 1 or 0))) == 0) then
            goto L0178
        end
    -- 0174
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    -- 0178
    ::L0178::
    return RET
end

-- the subroutine at 0179
function M.level24_inf_sub_0179(bp, sb, ra)
    local ctx = {}
    -- 0179
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    return RET
end

-- the subroutine at 0180
function M.level24_inf_sub_0180(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(384)
    local c6, c8, c9
    local ctx = {}
    -- 0180
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L018D
        end
    -- 0189
    RET = i16(0)
    do
        return RET
    end
    -- 018D
    ::L018D::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c8 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L02AA
        end
    -- 0199
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c8) == (69)) and 1 or 0))) ~= 0) or ((((((c8) == (72)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0261
        end
    -- 01AB
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L01F7
        end
    -- 01B1
    if ((a4) == 0) then
            goto L01EA
        end
    -- 01B4
    c9 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L01D6
        end
    -- 01BD
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c8) == (69)) and 1 or 0))) == 0) then
            goto L01CB
        end
    -- 01C5
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
            goto L01D0
    -- 01CB
    ::L01CB::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    -- 01D0
    ::L01D0::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L01E5
    -- 01D6
    ::L01D6::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c9
    ctx[5] = c8
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 01E5
    ::L01E5::
    RET = i16(0)
    do
        return RET
    end
    -- 01EA
    ::L01EA::
    c9 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 01F7
    ::L01F7::
    if ((((((((((F.l2) == (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L021D
        end
    -- 0200
    c9 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c8) == (69)) and 1 or 0))) == 0) then
            goto L020F
        end
    -- 0209
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
            goto L0214
    -- 020F
    ::L020F::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    -- 0214
    ::L0214::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 021D
    ::L021D::
    c9 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L0231
        end
    -- 0227
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0231
    ::L0231::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c8) == (69)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L024C
        end
    -- 0241
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0252
    -- 024C
    ::L024C::
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    -- 0252
    ::L0252::
    if ((((((0) < (c9)) and 1 or 0))) == 0) then
            goto L025C
        end
    -- 0257
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 025C
    ::L025C::
    RET = i16(0)
    do
        return RET
    end
    -- 0261
    ::L0261::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0270
        end
    -- 0266
    c9 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c8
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
    -- 0270
    ::L0270::
    c9 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0291
        end
    -- 027B
    if ((((((c8) == (70)) and 1 or 0))) == 0) then
            goto L0287
        end
    -- 0280
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L028D
    -- 0287
    ::L0287::
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 028D
    ::L028D::
    RET = i16(0)
    do
        return RET
    end
    -- 0291
    ::L0291::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L029E
        end
    -- 0298
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L02A5
    -- 029E
    ::L029E::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 02A5
    ::L02A5::
    RET = i16(R[7])
    do
        return RET
    end
    -- 02AA
    ::L02AA::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0322
        end
    -- 02B0
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0322
        end
    -- 02B9
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L02F8
        end
    -- 02C6
    if ((((((c8) == (69)) and 1 or 0))) == 0) then
            goto L02E9
        end
    -- 02CB
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L02DF
        end
    -- 02D0
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L02E8
    -- 02DF
    ::L02DF::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 02E8
    ::L02E8::
            goto L02F7
    -- 02E9
    ::L02E9::
    if ((((((c8) == (70)) and 1 or 0))) == 0) then
            goto L02F7
        end
    -- 02EE
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 02F7
    ::L02F7::
            goto L0304
    -- 02F8
    ::L02F8::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 0304
    ::L0304::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c6 = ((((RET) ~= (69)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c6) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L031F
        end
    -- 0315
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L0322
    -- 031F
    ::L031F::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 0322
    ::L0322::
    RET = i16(0)
    return RET
end

-- the subroutine at 0328
function M.level24_inf_sub_0328(bp, sb, ra)
    local F = M.frame(808)
    local c10, c8, p11, p12, p13, p14, p15, p16
    local ctx = {}
    -- 0328
    ctx = {}
    RET = i16(olol_findInventoryItem(1, -1, 139, ctx))
    F.l1 = i16(RET)
    c8 = F.l1
    ctx = {}
    RET = i16(olol_findInventoryItem(1, -1, 161, ctx))
    F.l2 = i16(RET)
    c10 = F.l2
    ctx = {}
    RET = i16(olol_findInventoryItem(1, -1, 132, ctx))
    F.l3 = i16(RET)
    p11 = c10
    if ((((((c8) == (c10)) and 1 or 0))) == 0) then
            goto L0348
        end
    -- 0346
    F.l2 = i16(-1)
    p11 = F.l2
    -- 0348
    ::L0348::
    p12 = F.l3
    if ((((((c8) == (F.l3)) and 1 or 0))) == 0) then
            goto L034F
        end
    -- 034D
    F.l3 = i16(-1)
    p12 = F.l3
    -- 034F
    ::L034F::
    p13 = p12
    if ((((((p11) == (p12)) and 1 or 0))) == 0) then
            goto L0356
        end
    -- 0354
    F.l3 = i16(-1)
    p13 = F.l3
    -- 0356
    ::L0356::
    F.l4 = i16(0)
    p14 = F.l4
    if ((((((c8) ~= (-1)) and 1 or 0))) == 0) then
            goto L035F
        end
    -- 035D
    F.l4 = i16(1)
    p14 = F.l4
    -- 035F
    ::L035F::
    p15 = p14
    if ((((((p11) ~= (-1)) and 1 or 0))) == 0) then
            goto L0368
        end
    -- 0364
    F.l4 = i16(i16((p14) + (1)))
    p15 = F.l4
    -- 0368
    ::L0368::
    p16 = p15
    if ((((((p13) ~= (-1)) and 1 or 0))) == 0) then
            goto L0371
        end
    -- 036D
    F.l4 = i16(i16((p15) + (1)))
    p16 = F.l4
    -- 0371
    ::L0371::
    RET = i16(p16)
    return RET
end

-- the subroutine at 0377
function M.level24_inf_sub_0377(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0377
    ctx = {}
    RET = i16(olol_findAssignedMonster(a1, -1, ctx))
    R[7] = i16(RET)
    -- 037D
    ::L037D::
    if ((((((R[7]) ~= (-1)) and 1 or 0))) == 0) then
            goto L0393
        end
    -- 0382
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 3, a2, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    ctx = {}
    RET = i16(olol_findAssignedMonster(a1, R[7], ctx))
    R[7] = i16(RET)
            goto L037D
    -- 0393
    ::L0393::
    return RET
end

-- the function 1028: the mask of the trigger 0xFFFF
function M.level24_inf_f1028(bp, sb, ra)
    local ctx = {}
    -- 0395
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[2], 6, 0, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(R[2], ctx))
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

-- the function 1024: the mask of the trigger 0xFFFF
function M.level24_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 03AC
    ctx = {}
    RET = i16(olol_setMusicTrack(329, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((240) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((240) * (60)), ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level24_inf_f1025(bp, sb, ra)
    local c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30
    local ctx = {}
    -- 03C0
    ctx = {}
    RET = i16(olol_testGameFlag(356, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L04D3
        end
    -- 03C9
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(905, 64, 192, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c18 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(905, 192, 64, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(753, 64, 192, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c20 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(753, 192, 192, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c21 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(734, 64, 192, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c22 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(734, 192, 64, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c23 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(473, 192, 64, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c24 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(473, 64, 64, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c25 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(414, 192, 64, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c26 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(414, 64, 64, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c27 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(221, 192, 64, 2, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c28 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(221, 192, 192, 2, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c29 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(213, 192, 64, 2, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c30 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(213, 64, 64, 2, 1, i16((RET) - (1)), 4, ctx))
            goto L0542
    -- 04D3
    ::L04D3::
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(329, 64, 64, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c18 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(329, 64, 192, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(430, 64, 64, 0, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c20 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(430, 192, 64, 0, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c21 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(336, 64, 192, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c22 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(336, 64, 64, 3, 1, i16((RET) - (1)), 4, ctx))
    -- 0542
    ::L0542::
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level24_inf_f1026(bp, sb, ra)
    local c17, c18, c19, c20
    local ctx = {}
    -- 0544
    ctx = {}
    RET = i16(olol_testGameFlag(356, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0599
        end
    -- 054D
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(373, 192, 64, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c18 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(373, 192, 192, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(209, 192, 64, 0, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c20 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(209, 64, 64, 0, 1, i16((RET) - (1)), 4, ctx))
    -- 0599
    ::L0599::
    return RET
end

-- the function 721: the mask of the trigger 0x0001
function M.level24_inf_f721(bp, sb, ra)
    local v31
    local ctx = {}
    -- 059B
    v31 = M.level24_inf_sub_0179((bp - 2), bp, 1437)
    -- 059D
    return RET
end

-- the function 689: the mask of the trigger 0x4003
function M.level24_inf_f689(bp, sb, ra)
    local v32, v33, v34
    local ctx = {}
    -- 05A0
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L05B1
        end
    -- 05A5
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05B0
        end
    -- 05AB
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 05B0
    ::L05B0::
    do
        return RET
    end
    -- 05B1
    ::L05B1::
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L05B8
        end
    -- 05B5
    v32 = M.level24_inf_sub_0179((bp - 2), bp, 1463)
    -- 05B7
    do
        return RET
    end
    -- 05B8
    ::L05B8::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05D0
        end
    -- 05BE
    v33 = M.level24_inf_sub_014E(1, 0, i16((1) | (2)), 0, (bp - 6), bp, 1478)
    -- 05C6
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v34 = M.level24_inf_sub_0132(0, 15, 320, 0, (bp - 6), bp, 1487)
    -- 05CF
    -- 05D0
    ::L05D0::
    return RET
end

-- the function 657: the mask of the trigger 0x0043
function M.level24_inf_f657(bp, sb, ra)
    local F = M.frame(1490)
    local c36, c6, p38, p39, v35, v37, v40
    local ctx = {}
    -- 05D2
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0622
        end
    -- 05D8
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(174, 97, 199, 119, ctx))
    if ((RET) == 0) then
            goto L05E9
        end
    -- 05E5
    F.l1 = i16(689)
    p38 = F.l1
            goto L0621
    -- 05E9
    ::L05E9::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(218, 26, 239, 42, ctx))
    if ((RET) == 0) then
            goto L05FC
        end
    -- 05F4
    v35 = M.level24_inf_sub_0112(0, 16, 0, 0, (bp - 7), bp, 1530)
    -- 05FA
    p38 = F.l1
            goto L0621
    -- 05FC
    ::L05FC::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(218, 48, 260, 83, ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(162, 69, 287, 89, ctx))
    c36 = ((((c6) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(124, 89, 234, 119, ctx))
    p38 = F.l1
    if ((((((c36) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0621
        end
    -- 061A
    v37 = M.level24_inf_sub_0112(0, 17, 0, 0, (bp - 7), bp, 1568)
    -- 0620
    p38 = F.l1
    -- 0621
    ::L0621::
    p39 = p38
            goto L0625
    -- 0622
    ::L0622::
    F.l1 = i16(657)
    p39 = F.l1
    -- 0625
    ::L0625::
    if ((p39) == 0) then
            goto L063F
        end
    -- 0628
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0635
        end
    -- 062E
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 0, 1, 0, ctx))
    -- 0635
    ::L0635::
    v40 = M.level24_inf_sub_00CA(p39, 689, 0, 18, 588, (bp - 8), bp, 1598)
    -- 063E
    -- 063F
    ::L063F::
    return RET
end

-- the function 942: the mask of the trigger 0x0083
function M.level24_inf_f942(bp, sb, ra)
    local v41
    local ctx = {}
    -- 0642
    v41 = M.level24_inf_sub_00CA(942, 910, 2, 17, 110, (bp - 7), bp, 1611)
    -- 064B
    return RET
end

-- the function 610: the mask of the trigger 0x0080
function M.level24_inf_f610(bp, sb, ra)
    local ctx = {}
    -- 064E
    ctx = {}
    RET = i16(olol_moveBlockObjects(610, 971, 22, 0, 0, 1, ctx))
    return RET
end

-- the function 642: the mask of the trigger 0x0083
function M.level24_inf_f642(bp, sb, ra)
    local ctx = {}
    -- 065A
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L066A
        end
    -- 0660
    ctx = {}
    RET = i16(olol_moveBlockObjects(610, 971, 22, 0, 0, 1, ctx))
    -- 066A
    ::L066A::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0690
        end
    -- 066F
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L068B
        end
    -- 0675
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 674, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
            goto L0690
    -- 068B
    ::L068B::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0690
    ::L0690::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L069B
        end
    -- 0695
    ctx = {}
    RET = i16(olol_loadNewLevel(22, 971, 0, ctx))
    -- 069B
    ::L069B::
    return RET
end

-- the function 276: the mask of the trigger 0x0002
function M.level24_inf_f276(bp, sb, ra)
    local v42, v43, v44
    local ctx = {}
    -- 069D
    v42 = M.level24_inf_sub_0328((bp - 2), bp, 1695)
    -- 069F
    if ((((((v42) == (0)) and 1 or 0))) == 0) then
            goto L06B6
        end
    -- 06A4
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((60) * (60)), ctx))
    v43 = M.level24_inf_sub_0377(210, 2, (bp - 4), bp, 1711)
    -- 06AF
    v44 = M.level24_inf_sub_0377(338, 0, (bp - 4), bp, 1717)
    -- 06B5
    -- 06B6
    ::L06B6::
    return RET
end

-- the function 274: the mask of the trigger 0x0002
function M.level24_inf_f274(bp, sb, ra)
    local v45, v46, v47
    local ctx = {}
    -- 06B8
    v45 = M.level24_inf_sub_0328((bp - 2), bp, 1722)
    -- 06BA
    R[7] = i16(v45)
    if ((((((1) >= (R[7])) and 1 or 0))) == 0) then
            goto L06C7
        end
    -- 06C1
    v46 = M.level24_inf_sub_0377(338, 0, (bp - 4), bp, 1734)
    -- 06C6
    -- 06C7
    ::L06C7::
    if ((((((2) >= (R[7])) and 1 or 0))) == 0) then
            goto L06D2
        end
    -- 06CC
    v47 = M.level24_inf_sub_0377(210, 2, (bp - 4), bp, 1745)
    -- 06D1
    -- 06D2
    ::L06D2::
    ctx = {}
    RET = i16(olol_testGameFlag(421, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L06E0
        end
    -- 06DB
    ctx = {}
    RET = i16(olol_setWallType(32, 0, 2, ctx))
    -- 06E0
    ::L06E0::
    return RET
end

-- the function 395: the mask of the trigger 0x0080
function M.level24_inf_f395(bp, sb, ra)
    local ctx = {}
    -- 06E2
    ctx = {}
    RET = i16(olol_getItemOnPos(395, -1, -1, 1, ctx))
    R[7] = i16(RET)
    -- 06EB
    ::L06EB::
    if ((((((R[7]) ~= (0)) and 1 or 0))) == 0) then
            goto L06FD
        end
    -- 06F0
    ctx = {}
    RET = i16(olol_deleteLevelItem(R[7], ctx))
    ctx = {}
    RET = i16(olol_getItemOnPos(395, -1, -1, 0, ctx))
    R[7] = i16(RET)
            goto L06EB
    -- 06FD
    ::L06FD::
    ctx = {}
    RET = i16(olol_setWallType(395, -1, 0, ctx))
    return RET
end

-- the function 427: the mask of the trigger 0x82C2
function M.level24_inf_f427(bp, sb, ra)
    local c48, c49
    local ctx = {}
    -- 0705
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L072C
        end
    -- 070A
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L071B
        end
    -- 0710
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(26, 427, 2, ctx))
    do
        return RET
    end
    -- 071B
    ::L071B::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 395, ctx))
            goto L073D
    -- 072C
    ::L072C::
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 2, ctx))
    c48 = RET
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 1, ctx))
    c49 = RET
    ctx = {}
    RET = i16(olol_placeMoveLevelItem(R[2], 26, 427, RET, c48, 0, ctx))
    -- 073D
    ::L073D::
    return RET
end

-- the function 715: the mask of the trigger 0x0040
function M.level24_inf_f715(bp, sb, ra)
    local v50
    local ctx = {}
    -- 073F
    v50 = M.level24_inf_sub_0180(715, 0, -1, 1, -40, 0, -1, 2, 0, -1, (bp - 12), bp, 1868)
    -- 074C
    R[7] = i16(v50)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L075A
        end
    -- 0754
    ctx = {}
    RET = i16(olol_createHandItem(132, 0, 0, ctx))
    -- 075A
    ::L075A::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0764
        end
    -- 075F
    ctx = {}
    RET = i16(olol_createHandItem(25, 0, 0, ctx))
    -- 0764
    ::L0764::
    return RET
end

-- the function 683: the mask of the trigger 0x0400
function M.level24_inf_f683(bp, sb, ra)
    local v51
    local ctx = {}
    -- 0766
    v51 = M.level24_inf_sub_0180(715, 0, -1, 1, -40, 0, -1, 2, 0, -1, (bp - 12), bp, 1907)
    -- 0773
    R[7] = i16(v51)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0781
        end
    -- 077B
    ctx = {}
    RET = i16(olol_createHandItem(132, 0, 0, ctx))
    -- 0781
    ::L0781::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L078B
        end
    -- 0786
    ctx = {}
    RET = i16(olol_createHandItem(25, 0, 0, ctx))
    -- 078B
    ::L078B::
    return RET
end

-- the function 273: the mask of the trigger 0x4047
function M.level24_inf_f273(bp, sb, ra)
    local F = M.frame(1933)
    local v52, v53
    local ctx = {}
    -- 078D
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L07A0
        end
    -- 0793
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L079E
        end
    -- 0799
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 079E
    ::L079E::
    do
        return RET
    end
    -- 07A0
    ::L07A0::
    if ((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16384)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0856
        end
    -- 07AA
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L0856
        end
    -- 07B0
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(294, ctx))
    v52 = M.level24_inf_sub_014E(2, 0, i16((2) | (1)), 0, (bp - 7), bp, 1981)
    -- 07BD
    ctx = {}
    RET = i16(olol_playMusicTrack(294, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(3, 1, i16((112) + (0)), 0, 8, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 62, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(4, 2, i16((112) + (128)), 0, 8, i16((128) | (8)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 8, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_getWallType(32, 0, ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L081C
        end
    -- 07FE
    ctx = {}
    RET = i16(olol_initAnimStruct(5, 3, i16((112) + (48)), 88, 8, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 1, 4, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
            goto L0832
    -- 081C
    ::L081C::
    ctx = {}
    RET = i16(olol_initAnimStruct(6, 3, i16((112) + (0)), 68, 8, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(3, 1, 2, 6, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    -- 0832
    ::L0832::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(421, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L084F
        end
    -- 0844
    ctx = {}
    RET = i16(olol_setGameFlag(421, 1, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 0, 0, ctx))
    -- 084F
    ::L084F::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    do
        return RET
    end
    -- 0856
    ::L0856::
    if ((((((((((R[0]) == (4)) and 1 or 0))) ~= 0) and ((((((R[6]) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0887
        end
    -- 085F
    ctx = {}
    RET = i16(olol_getWallType(32, 0, ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0870
        end
    -- 0868
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    do
        return RET
    end
    -- 0870
    ::L0870::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 273, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = (F.l1 or 0)
    ctx[5] = sb
    ctx[6] = ra
    RET = i16(olol_printMessage(ctx))
    do
        return RET
    end
    -- 0887
    ::L0887::
    if ((((((((((R[0]) == (4)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16384)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08A8
        end
    -- 0891
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L08A8
        end
    -- 0895
    ctx = {}
    RET = i16(olol_loadSoundFile(329, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    v53 = M.level24_inf_sub_0179((bp - 3), bp, 2204)
    -- 089C
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(329, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 08A8
    ::L08A8::
    return RET
end

-- the function 272: the mask of the trigger 0x0043
function M.level24_inf_f272(bp, sb, ra)
    local F = M.frame(2219)
    local c48, c55, c57, c6, p56, p58, p59, p60, v54
    local ctx = {}
    -- 08AB
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0913
        end
    -- 08B1
    ctx = {}
    RET = i16(olol_getWallType(32, 0, ctx))
    c6 = ((((RET) == (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c6) ~= 0) and ((((((RET) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08FC
        end
    -- 08BF
    ctx = {}
    RET = i16(olol_setWallType(32, 0, 4, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(32, 0, 4, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 273, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(6, 3, i16((112) + (0)), 68, 8, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(3, 1, 2, 6, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    v54 = M.level24_inf_sub_0112(3, 20, 2, 0, (bp - 8), bp, 2295)
    -- 08F7
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
            goto L0911
    -- 08FC
    ::L08FC::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 273, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = (F.l2 or 0)
    ctx[5] = (F.l1 or 0)
    ctx[6] = sb
    ctx[7] = ra
    RET = i16(olol_printMessage(ctx))
    -- 0911
    ::L0911::
    do
        return RET
    end
    -- 0913
    ::L0913::
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L09C2
        end
    -- 0918
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (109)), 14, i16((112) + (127)), 56, ctx))
    c55 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (83)), 47, i16((112) + (122)), 57, ctx))
    p56 = F.l1
    if (((((((((F.l1) == 0) and 1 or 0)) ~= 0) and ((((((c55) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L093E
        end
    -- 0936
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(6, 0, 1, ctx))
    F.l1 = i16(1)
    p56 = F.l1
    -- 093E
    ::L093E::
    ctx = {}
    RET = i16(olol_getWallType(32, 0, ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L097B
        end
    -- 0947
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (24)), 67, i16((112) + (63)), 80, ctx))
    c48 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (50)), 81, i16((112) + (128)), 93, ctx))
    c57 = ((((c48) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (123)), 20, i16((112) + (150)), 208, ctx))
    p58 = p56
    if (((((((((p56) == 0) and 1 or 0)) ~= 0) and ((((((c57) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L097A
        end
    -- 0972
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(3, 0, 2, ctx))
    F.l1 = i16(1)
    p58 = F.l1
    -- 097A
    ::L097A::
    p59 = p58
            goto L09A7
    -- 097B
    ::L097B::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (53)), i16((25) + (68)), i16((112) + (75)), i16((51) + (68)), ctx))
    c48 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (142)), 68, i16((112) + (150)), i16((37) + (68)), ctx))
    p59 = p56
    if (((((((((p56) == 0) and 1 or 0)) ~= 0) and ((((((c48) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L09A7
        end
    -- 099F
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 0, 21, ctx))
    F.l1 = i16(1)
    p59 = F.l1
    -- 09A7
    ::L09A7::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (125)), 58, i16((112) + (175)), 63, ctx))
    p60 = p59
    if (((((((((p59) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L09C0
        end
    -- 09B8
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 0, 3, ctx))
    F.l1 = i16(1)
    p60 = F.l1
    -- 09C0
    ::L09C0::
    do
        return RET
    end
    -- 09C2
    ::L09C2::
    return RET
end

-- the function 337: the mask of the trigger 0x0040
function M.level24_inf_f337(bp, sb, ra)
    local v61
    local ctx = {}
    -- 09C5
    v61 = M.level24_inf_sub_009A(519, 25, 267, 0, (bp - 6), bp, 2509)
    -- 09CD
    return RET
end

-- the function 538: the mask of the trigger 0x0040
function M.level24_inf_f538(bp, sb, ra)
    local v62
    local ctx = {}
    -- 09D0
    v62 = M.level24_inf_sub_009A(520, 25, 216, 0, (bp - 6), bp, 2520)
    -- 09D8
    return RET
end

-- the function 302: the mask of the trigger 0x0040
function M.level24_inf_f302(bp, sb, ra)
    local v63
    local ctx = {}
    -- 09DB
    v63 = M.level24_inf_sub_009A(521, 25, 272, 3, (bp - 6), bp, 2531)
    -- 09E3
    return RET
end

-- the function 284: the mask of the trigger 0x0040
function M.level24_inf_f284(bp, sb, ra)
    local v64
    local ctx = {}
    -- 09E6
    v64 = M.level24_inf_sub_009A(522, 25, 233, 3, (bp - 6), bp, 2542)
    -- 09EE
    return RET
end

-- the function 176: the mask of the trigger 0x0040
function M.level24_inf_f176(bp, sb, ra)
    local v65
    local ctx = {}
    -- 09F1
    v65 = M.level24_inf_sub_009A(523, 25, 218, 0, (bp - 6), bp, 2553)
    -- 09F9
    return RET
end

-- the function 575: the mask of the trigger 0x0040
function M.level24_inf_f575(bp, sb, ra)
    local v66
    local ctx = {}
    -- 09FC
    v66 = M.level24_inf_sub_009A(524, 25, 248, 0, (bp - 6), bp, 2564)
    -- 0A04
    return RET
end

-- the function 232: the mask of the trigger 0x0040
function M.level24_inf_f232(bp, sb, ra)
    local v67
    local ctx = {}
    -- 0A07
    v67 = M.level24_inf_sub_009A(525, 25, 232, 3, (bp - 6), bp, 2575)
    -- 0A0F
    return RET
end

-- the function 695: the mask of the trigger 0x0040
function M.level24_inf_f695(bp, sb, ra)
    local c6, v68
    local ctx = {}
    -- 0A12
    ctx = {}
    RET = i16(olol_rollDice(1, 11, ctx))
    c6 = i16((RET) + (9))
    v68 = M.level24_inf_sub_009A(527, 25, 243, c6, (bp - 6), bp, 2593)
    -- 0A21
    return RET
end

-- the function 328: the mask of the trigger 0x0040
function M.level24_inf_f328(bp, sb, ra)
    local c6, v69
    local ctx = {}
    -- 0A24
    ctx = {}
    RET = i16(olol_rollDice(1, 11, ctx))
    c6 = i16((RET) + (9))
    v69 = M.level24_inf_sub_009A(528, 25, 243, c6, (bp - 6), bp, 2611)
    -- 0A33
    return RET
end

-- the function 141: the mask of the trigger 0x0040
function M.level24_inf_f141(bp, sb, ra)
    local c6, v70
    local ctx = {}
    -- 0A36
    ctx = {}
    RET = i16(olol_rollDice(1, 11, ctx))
    c6 = i16((RET) + (9))
    v70 = M.level24_inf_sub_009A(529, 25, 243, c6, (bp - 6), bp, 2629)
    -- 0A45
    return RET
end

-- the function 185: the mask of the trigger 0x0040
function M.level24_inf_f185(bp, sb, ra)
    local c6, v71
    local ctx = {}
    -- 0A48
    ctx = {}
    RET = i16(olol_rollDice(1, 11, ctx))
    c6 = i16((RET) + (9))
    v71 = M.level24_inf_sub_009A(530, 25, 243, c6, (bp - 6), bp, 2647)
    -- 0A57
    return RET
end

-- the function 189: the mask of the trigger 0x0040
function M.level24_inf_f189(bp, sb, ra)
    local c6, v72
    local ctx = {}
    -- 0A5A
    ctx = {}
    RET = i16(olol_rollDice(1, 11, ctx))
    c6 = i16((RET) + (9))
    v72 = M.level24_inf_sub_009A(531, 25, 243, c6, (bp - 6), bp, 2665)
    -- 0A69
    return RET
end

-- the subroutine at 0A6B
function M.level24_inf_sub_0A6B(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 0A6B
    if ((((((a1) <= (a2)) and 1 or 0))) == 0) then
            goto L0A74
        end
    -- 0A70
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a3, ctx))
    -- 0A74
    ::L0A74::
    return RET
end

-- the subroutine at 0A75
function M.level24_inf_sub_0A75(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0A75
    if ((((((a1) <= (a2)) and 1 or 0))) == 0) then
            goto L0A84
        end
    -- 0A7A
    ctx = {}
    RET = i16(olol_runTimScript(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0A84
    ::L0A84::
    RET = i16(0)
    return RET
end

-- the subroutine at 0A88
function M.level24_inf_sub_0A88(bp, sb, ra)
    local F = M.frame(2696)
    local c36, c6, p73, p74, v75, v76, v77, v78, v79, v80
    local ctx = {}
    -- 0A88
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c6 = ((((RET) ~= (778)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c36 = ((((c6) ~= 0) or ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(746, 2, ctx))
    if ((((((c36) ~= 0) or ((((((RET) ~= (47)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0AA3
        end
    -- 0AA1
    do
        return RET
    end
    -- 0AA3
    ::L0AA3::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0AB8
        end
    -- 0AA9
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    F.l1 = i16(RET)
    p73 = F.l1
    if ((((((F.l1) ~= (263)) and 1 or 0))) == 0) then
            goto L0AB7
        end
    -- 0AB5
    F.l1 = i16(0)
    p73 = F.l1
    -- 0AB7
    ::L0AB7::
    p74 = p73
            goto L0ABA
    -- 0AB8
    ::L0AB8::
    F.l1 = i16(0)
    p74 = F.l1
    -- 0ABA
    ::L0ABA::
    if ((((((p74) ~= (0)) and 1 or 0))) == 0) then
            goto L0B24
        end
    -- 0ABF
    ctx = {}
    RET = i16(olol_getWallType(746, 3, ctx))
    R[7] = i16(i16((RET) + (1)))
    ctx = {}
    RET = i16(olol_setWallType(746, 3, R[7], ctx))
    ctx = {}
    RET = i16(olol_setWallType(746, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(7, 1, 112, 0, 0, i16((i16((16384) | (8))) | (128)), ctx))
    v75 = M.level24_inf_sub_0A6B(1, R[7], 8, (bp - 6), bp, 2798)
    -- 0AEE
    v76 = M.level24_inf_sub_0A6B(2, R[7], 9, (bp - 6), bp, 2804)
    -- 0AF4
    v77 = M.level24_inf_sub_0A75(1, R[7], (bp - 5), bp, 2809)
    -- 0AF9
    v78 = M.level24_inf_sub_0A75(2, R[7], (bp - 5), bp, 2814)
    -- 0AFE
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0B1C
        end
    -- 0B08
    v79 = M.level24_inf_sub_0112(0, 19, 0, 0, (bp - 7), bp, 2830)
    -- 0B0E
    ctx = {}
    RET = i16(olol_setWallType(746, 2, 47, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
            goto L0B23
    -- 0B1C
    ::L0B1C::
    ctx = {}
    RET = i16(olol_setWallType(746, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 0B23
    ::L0B23::
            goto L0B3B
    -- 0B24
    ::L0B24::
    ctx = {}
    RET = i16(olol_getWallType(746, 1, ctx))
    if ((((((RET) ~= (47)) and 1 or 0))) == 0) then
            goto L0B3B
        end
    -- 0B2E
    ctx = {}
    RET = i16(olol_setWallType(746, 1, 47, ctx))
    v80 = M.level24_inf_sub_0112(3, 18, 0, 0, (bp - 7), bp, 2874)
    -- 0B3A
    -- 0B3B
    ::L0B3B::
    return RET
end

-- the function 778: the mask of the trigger 0x0412
function M.level24_inf_f778(bp, sb, ra)
    local v81
    local ctx = {}
    -- 0B3E
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0B47
        end
    -- 0B44
    v81 = M.level24_inf_sub_0A88((bp - 2), bp, 2886)
    -- 0B46
    do
        return RET
    end
    -- 0B47
    ::L0B47::
    ctx = {}
    RET = i16(olol_testGameFlag(581, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B67
        end
    -- 0B50
    ctx = {}
    RET = i16(olol_setWallType(746, 2, 47, ctx))
    ctx = {}
    RET = i16(olol_setWallType(746, 3, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(746, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(581, 1, ctx))
    -- 0B67
    ::L0B67::
    return RET
end

-- the function 846: the mask of the trigger 0x0012
function M.level24_inf_f846(bp, sb, ra)
    local F = M.frame(2921)
    local c6, c85, v82, v83, v84, v86, v87, v88, v89, v90, v91
    local ctx = {}
    -- 0B69
    ctx = {}
    RET = i16(olol_testGameFlag(586, ctx))
    c6 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(312, ctx))
    if ((((((c6) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0B7B
        end
    -- 0B79
    do
        return RET
    end
    -- 0B7B
    ::L0B7B::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (2)) and 1 or 0))) == 0) then
            goto L0B83
        end
    -- 0B81
    do
        return RET
    end
    -- 0B83
    ::L0B83::
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 198, 0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0B94
        end
    -- 0B8D
    ctx = {}
    RET = i16(olol_setGameFlag(312, 1, ctx))
    do
        return RET
    end
    -- 0B94
    ::L0B94::
    ctx = {}
    RET = i16(olol_setGameFlag(312, 1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(313, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(313, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(10, 0, 112, 0, 0, i16((i16((32) | (4))) | (8)), ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 1, 1, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 5, ctx))
    v82 = M.level24_inf_sub_008D(10, 25, 1, 0, (bp - 7), bp, 3010)
    -- 0BC2
    v83 = M.level24_inf_sub_0112(0, 26, 1, 0, (bp - 7), bp, 3017)
    -- 0BC9
    v84 = M.level24_inf_sub_008D(10, 27, 4, 0, (bp - 7), bp, 3024)
    -- 0BD0
    F.l1 = i16(v84)
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L0C16
        end
    -- 0BD8
    c85 = F.l1
    v86 = M.level24_inf_sub_0112(0, 28, 1, 0, (bp - 7), bp, 3038)
    -- 0BDE
    v87 = M.level24_inf_sub_008D(10, 30, 2, 0, (bp - 7), bp, 3045)
    -- 0BE5
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 11, 12, 2, ctx))
    ctx = {}
    RET = i16(olol_delay(60, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 12, 18, 4, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(329, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_removeInventoryItem(198, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(198, 0, 0, 29, 1021, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(329, ctx))
    do
        return RET
    end
    -- 0C16
    ::L0C16::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L0C30
        end
    -- 0C1B
    c85 = F.l1
    v88 = M.level24_inf_sub_0112(0, 31, 1, 0, (bp - 7), bp, 3105)
    -- 0C21
    v89 = M.level24_inf_sub_0112(0, 32, 1, 0, (bp - 7), bp, 3112)
    -- 0C28
    v90 = M.level24_inf_sub_008D(10, 33, 2, 0, (bp - 7), bp, 3119)
    -- 0C2F
    -- 0C30
    ::L0C30::
    if ((((((F.l1) == (3)) and 1 or 0))) == 0) then
            goto L0C3C
        end
    -- 0C35
    c85 = F.l1
    v91 = M.level24_inf_sub_008D(10, 34, 2, 0, (bp - 7), bp, 3131)
    -- 0C3B
    -- 0C3C
    ::L0C3C::
    c85 = F.l1
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 11, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(329, ctx))
    ctx = {}
    RET = i16(olol_updateDrawPage2(ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(552, 1, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = 0
    RET = i16(olol_initMonster(878, 128, 128, 0, 3, i16(shl((1), (5))), 7, ctx))
    ctx = {}
    RET = i16(olol_updateDrawPage2(ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(329, ctx))
    return RET
end

-- the function 878: the mask of the trigger 0x0001
function M.level24_inf_f878(bp, sb, ra)
    local c6
    local ctx = {}
    -- 0C7C
    ctx = {}
    RET = i16(olol_testGameFlag(586, ctx))
    c6 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(312, ctx))
    if ((((((c6) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0C8C
        end
    -- 0C8B
    do
        return RET
    end
    -- 0C8C
    ::L0C8C::
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 198, 0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0C97
        end
    -- 0C96
    do
        return RET
    end
    -- 0C97
    ::L0C97::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 846, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    return RET
end

-- the function 566: the mask of the trigger 0x0040
function M.level24_inf_f566(bp, sb, ra)
    local ctx = {}
    -- 0CAE
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0CC4
        end
    -- 0CB4
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0CC4
        end
    -- 0CBF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 37, ctx))
    -- 0CC4
    ::L0CC4::
    return RET
end

-- the function 824: the mask of the trigger 0x0040
function M.level24_inf_f824(bp, sb, ra)
    local ctx = {}
    -- 0CC6
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0CDC
        end
    -- 0CCC
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0CDC
        end
    -- 0CD7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 37, ctx))
    -- 0CDC
    ::L0CDC::
    return RET
end

-- the function 828: the mask of the trigger 0x0040
function M.level24_inf_f828(bp, sb, ra)
    local ctx = {}
    -- 0CDE
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0CF4
        end
    -- 0CE4
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0CF4
        end
    -- 0CEF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 37, ctx))
    -- 0CF4
    ::L0CF4::
    return RET
end

-- the function 730: the mask of the trigger 0x0040
function M.level24_inf_f730(bp, sb, ra)
    local ctx = {}
    -- 0CF6
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D0C
        end
    -- 0CFC
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0D0C
        end
    -- 0D07
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 37, ctx))
    -- 0D0C
    ::L0D0C::
    return RET
end

-- the function 877: the mask of the trigger 0x0040
function M.level24_inf_f877(bp, sb, ra)
    local ctx = {}
    -- 0D0E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D24
        end
    -- 0D14
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 105, ctx))
    if ((RET) == 0) then
            goto L0D24
        end
    -- 0D1F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 36, ctx))
    -- 0D24
    ::L0D24::
    return RET
end

-- the function 724: the mask of the trigger 0x0040
function M.level24_inf_f724(bp, sb, ra)
    local ctx = {}
    -- 0D26
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D3C
        end
    -- 0D2C
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 105, ctx))
    if ((RET) == 0) then
            goto L0D3C
        end
    -- 0D37
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 36, ctx))
    -- 0D3C
    ::L0D3C::
    return RET
end

-- the function 659: the mask of the trigger 0x0040
function M.level24_inf_f659(bp, sb, ra)
    local ctx = {}
    -- 0D3E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D54
        end
    -- 0D44
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 105, ctx))
    if ((RET) == 0) then
            goto L0D54
        end
    -- 0D4F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 36, ctx))
    -- 0D54
    ::L0D54::
    return RET
end

-- the function 443: the mask of the trigger 0x0040
function M.level24_inf_f443(bp, sb, ra)
    local ctx = {}
    -- 0D56
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D6C
        end
    -- 0D5C
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 105, ctx))
    if ((RET) == 0) then
            goto L0D6C
        end
    -- 0D67
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 36, ctx))
    -- 0D6C
    ::L0D6C::
    return RET
end

-- the function 739: the mask of the trigger 0x0040
function M.level24_inf_f739(bp, sb, ra)
    local ctx = {}
    -- 0D6E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D84
        end
    -- 0D74
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 105, ctx))
    if ((RET) == 0) then
            goto L0D84
        end
    -- 0D7F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 36, ctx))
    -- 0D84
    ::L0D84::
    return RET
end

-- the function 873: the mask of the trigger 0x0040
function M.level24_inf_f873(bp, sb, ra)
    local ctx = {}
    -- 0D86
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D9C
        end
    -- 0D8C
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 71, 233, 102, ctx))
    if ((RET) == 0) then
            goto L0D9C
        end
    -- 0D97
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 35, ctx))
    -- 0D9C
    ::L0D9C::
    return RET
end

-- the function 847: the mask of the trigger 0x0040
function M.level24_inf_f847(bp, sb, ra)
    local ctx = {}
    -- 0D9E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0DB4
        end
    -- 0DA4
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 71, 233, 102, ctx))
    if ((RET) == 0) then
            goto L0DB4
        end
    -- 0DAF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 35, ctx))
    -- 0DB4
    ::L0DB4::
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
    { name = "level24_inf_main", kind = "main", index = -1, formals = 3, frame = 3 },
    { name = "level24_inf_sub_005D", kind = "subroutine", index = 93, formals = 5, frame = 3 },
    { name = "level24_inf_sub_0074", kind = "subroutine", index = 116, formals = 6, frame = 3 },
    { name = "level24_inf_sub_008D", kind = "subroutine", index = 141, formals = 4, frame = 3 },
    { name = "level24_inf_sub_009A", kind = "subroutine", index = 154, formals = 4, frame = 3 },
    { name = "level24_inf_sub_00CA", kind = "subroutine", index = 202, formals = 5, frame = 3 },
    { name = "level24_inf_sub_0112", kind = "subroutine", index = 274, formals = 4, frame = 3 },
    { name = "level24_inf_sub_0132", kind = "subroutine", index = 306, formals = 4, frame = 3 },
    { name = "level24_inf_sub_014E", kind = "subroutine", index = 334, formals = 4, frame = 3 },
    { name = "level24_inf_sub_0179", kind = "subroutine", index = 377, formals = 0, frame = 3 },
    { name = "level24_inf_sub_0180", kind = "subroutine", index = 384, formals = 10, frame = 3 },
    { name = "level24_inf_sub_0328", kind = "subroutine", index = 808, formals = 0, frame = 3 },
    { name = "level24_inf_sub_0377", kind = "subroutine", index = 887, formals = 2, frame = 3 },
    { name = "level24_inf_f1028", kind = "function", index = 1028, formals = 0, frame = 3 },
    { name = "level24_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level24_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level24_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level24_inf_f721", kind = "function", index = 721, formals = 0, frame = 3 },
    { name = "level24_inf_f689", kind = "function", index = 689, formals = 0, frame = 3 },
    { name = "level24_inf_f657", kind = "function", index = 657, formals = 0, frame = 3 },
    { name = "level24_inf_f942", kind = "function", index = 942, formals = 0, frame = 3 },
    { name = "level24_inf_f610", kind = "function", index = 610, formals = 0, frame = 3 },
    { name = "level24_inf_f642", kind = "function", index = 642, formals = 0, frame = 3 },
    { name = "level24_inf_f276", kind = "function", index = 276, formals = 0, frame = 3 },
    { name = "level24_inf_f274", kind = "function", index = 274, formals = 0, frame = 3 },
    { name = "level24_inf_f395", kind = "function", index = 395, formals = 0, frame = 3 },
    { name = "level24_inf_f427", kind = "function", index = 427, formals = 0, frame = 3 },
    { name = "level24_inf_f715", kind = "function", index = 715, formals = 0, frame = 3 },
    { name = "level24_inf_f683", kind = "function", index = 683, formals = 0, frame = 3 },
    { name = "level24_inf_f273", kind = "function", index = 273, formals = 0, frame = 3 },
    { name = "level24_inf_f272", kind = "function", index = 272, formals = 0, frame = 3 },
    { name = "level24_inf_f337", kind = "function", index = 337, formals = 0, frame = 3 },
    { name = "level24_inf_f538", kind = "function", index = 538, formals = 0, frame = 3 },
    { name = "level24_inf_f302", kind = "function", index = 302, formals = 0, frame = 3 },
    { name = "level24_inf_f284", kind = "function", index = 284, formals = 0, frame = 3 },
    { name = "level24_inf_f176", kind = "function", index = 176, formals = 0, frame = 3 },
    { name = "level24_inf_f575", kind = "function", index = 575, formals = 0, frame = 3 },
    { name = "level24_inf_f232", kind = "function", index = 232, formals = 0, frame = 3 },
    { name = "level24_inf_f695", kind = "function", index = 695, formals = 0, frame = 3 },
    { name = "level24_inf_f328", kind = "function", index = 328, formals = 0, frame = 3 },
    { name = "level24_inf_f141", kind = "function", index = 141, formals = 0, frame = 3 },
    { name = "level24_inf_f185", kind = "function", index = 185, formals = 0, frame = 3 },
    { name = "level24_inf_f189", kind = "function", index = 189, formals = 0, frame = 3 },
    { name = "level24_inf_sub_0A6B", kind = "subroutine", index = 2667, formals = 3, frame = 3 },
    { name = "level24_inf_sub_0A75", kind = "subroutine", index = 2677, formals = 2, frame = 3 },
    { name = "level24_inf_sub_0A88", kind = "subroutine", index = 2696, formals = 0, frame = 3 },
    { name = "level24_inf_f778", kind = "function", index = 778, formals = 0, frame = 3 },
    { name = "level24_inf_f846", kind = "function", index = 846, formals = 0, frame = 3 },
    { name = "level24_inf_f878", kind = "function", index = 878, formals = 0, frame = 3 },
    { name = "level24_inf_f566", kind = "function", index = 566, formals = 0, frame = 3 },
    { name = "level24_inf_f824", kind = "function", index = 824, formals = 0, frame = 3 },
    { name = "level24_inf_f828", kind = "function", index = 828, formals = 0, frame = 3 },
    { name = "level24_inf_f730", kind = "function", index = 730, formals = 0, frame = 3 },
    { name = "level24_inf_f877", kind = "function", index = 877, formals = 0, frame = 3 },
    { name = "level24_inf_f724", kind = "function", index = 724, formals = 0, frame = 3 },
    { name = "level24_inf_f659", kind = "function", index = 659, formals = 0, frame = 3 },
    { name = "level24_inf_f443", kind = "function", index = 443, formals = 0, frame = 3 },
    { name = "level24_inf_f739", kind = "function", index = 739, formals = 0, frame = 3 },
    { name = "level24_inf_f873", kind = "function", index = 873, formals = 0, frame = 3 },
    { name = "level24_inf_f847", kind = "function", index = 847, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "LIZ_BIRD",
    "WHITOWER.CPS",
    "BRIDGE.CPS",
    "BRIDGE1",
    "BRIDGE2",
    "BRIDGE3",
    "COLAPSE",
    "UNBARIER",
    "UNBAR1",
    "UNBAR2",
    "DAWN_SCO",
    "DAWN_LIZ",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1028] = 65535,
    [1024] = 65535,
    [1025] = 65535,
    [1026] = 65535,
    [721] = 1,
    [689] = 16387,
    [657] = 67,
    [942] = 131,
    [610] = 128,
    [642] = 131,
    [276] = 2,
    [274] = 2,
    [395] = 128,
    [427] = 33474,
    [715] = 64,
    [683] = 1024,
    [273] = 16455,
    [272] = 67,
    [337] = 64,
    [538] = 64,
    [302] = 64,
    [284] = 64,
    [176] = 64,
    [575] = 64,
    [232] = 64,
    [695] = 64,
    [328] = 64,
    [141] = 64,
    [185] = 64,
    [189] = 64,
    [778] = 1042,
    [846] = 18,
    [878] = 1,
    [566] = 64,
    [824] = 64,
    [828] = 64,
    [730] = 64,
    [877] = 64,
    [724] = 64,
    [659] = 64,
    [443] = 64,
    [739] = 64,
    [873] = 64,
    [847] = 64,
}

return M
