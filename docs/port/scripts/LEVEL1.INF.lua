-- Lands of Lore: the script LEVEL1.INF (the pack L01.PAK)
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
function M.level1_inf_main(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_stopTimScript(a1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(a2, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(a1, 1, ctx))
    return RET
end

-- the subroutine at 000D
function M.level1_inf_sub_000D(bp, sb, ra)
    local ctx = {}
    -- 000D
    ctx = {}
    RET = i16(olol_testGameFlag(18, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0025
        end
    -- 0015
    ctx = {}
    RET = i16(olol_copyRegion(176, 0, i16((112) + (136)), i16((0) + (7)), 12, 57, 6, 0, ctx))
    -- 0025
    ::L0025::
    ctx = {}
    RET = i16(olol_testGameFlag(19, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L003D
        end
    -- 002D
    ctx = {}
    RET = i16(olol_copyRegion(189, 0, i16((112) + (150)), i16((0) + (10)), 11, 40, 6, 0, ctx))
    -- 003D
    ::L003D::
    ctx = {}
    RET = i16(olol_testGameFlag(20, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0055
        end
    -- 0045
    ctx = {}
    RET = i16(olol_copyRegion(201, 0, i16((112) + (164)), i16((0) + (8)), 12, 42, 6, 0, ctx))
    -- 0055
    ::L0055::
    ctx = {}
    RET = i16(olol_testGameFlag(21, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L006D
        end
    -- 005D
    ctx = {}
    RET = i16(olol_copyRegion(214, 0, i16((112) + (147)), i16((0) + (66)), 23, 6, 6, 0, ctx))
    -- 006D
    ::L006D::
    return RET
end

-- the subroutine at 006E
function M.level1_inf_sub_006E(a1, a2, bp, sb, ra)
    local v1
    local ctx = {}
    -- 006E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_giveTakeMoney(a2, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (81)) and 1 or 0))) == 0) then
            goto L0093
        end
    -- 007F
    ctx = {}
    RET = i16(olol_setGameFlag(18, 0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(136, 7, i16((112) + (136)), i16((0) + (7)), 12, 57, 6, 0, ctx))
    -- 0093
    ::L0093::
    if ((((((R[7]) == (90)) and 1 or 0))) == 0) then
            goto L00AC
        end
    -- 0098
    ctx = {}
    RET = i16(olol_setGameFlag(19, 0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(150, 10, i16((112) + (150)), i16((0) + (10)), 11, 40, 6, 0, ctx))
    -- 00AC
    ::L00AC::
    if ((((((R[7]) == (93)) and 1 or 0))) == 0) then
            goto L00C5
        end
    -- 00B1
    ctx = {}
    RET = i16(olol_setGameFlag(20, 0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(164, 8, i16((112) + (164)), i16((0) + (8)), 12, 42, 6, 0, ctx))
    -- 00C5
    ::L00C5::
    if ((((((R[7]) == (44)) and 1 or 0))) == 0) then
            goto L00DE
        end
    -- 00CA
    ctx = {}
    RET = i16(olol_setGameFlag(21, 0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(147, 66, i16((112) + (147)), i16((0) + (66)), 23, 6, 6, 0, ctx))
    -- 00DE
    ::L00DE::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    v1 = M.level1_inf_sub_000D((bp - 2), bp, 225)
    -- 00E1
    return RET
end

-- the subroutine at 00E2
function M.level1_inf_sub_00E2(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 00E2
    R[7] = i16(0)
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L00F6
        end
    -- 00E9
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(a2, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a1, ctx))
    -- 00F6
    ::L00F6::
    ctx = {}
    RET = i16(olol_stopTimScript(a1, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(a1, 1, ctx))
    R[7] = i16(RET)
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    return RET
end

-- the subroutine at 0101
function M.level1_inf_sub_0101(bp, sb, ra)
    local ctx = {}
    -- 0101
    R[7] = i16(0)
    ctx = {}
    RET = i16(olol_stopTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_resetTimDialogueState(1, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(1, 1, ctx))
    R[7] = i16(RET)
    return RET
end

-- the subroutine at 0110
function M.level1_inf_sub_0110(bp, sb, ra)
    local ctx = {}
    -- 0110
    R[7] = i16(0)
    -- 0112
    ::L0112::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L011C
        end
    -- 0117
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0112
    -- 011C
    ::L011C::
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    return RET
end

-- the subroutine at 011E
function M.level1_inf_sub_011E(bp, sb, ra)
    local ctx = {}
    -- 011E
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0137
        end
    -- 0128
    ctx = {}
    RET = i16(olol_copyRegion(216, 112, i16((112) + (136)), 72, 40, 32, 2, 0, ctx))
            goto L0186
    -- 0137
    ::L0137::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L014B
        end
    -- 013C
    ctx = {}
    RET = i16(olol_copyRegion(176, 112, i16((112) + (136)), 72, 40, 32, 2, 0, ctx))
            goto L0186
    -- 014B
    ::L014B::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L015F
        end
    -- 0150
    ctx = {}
    RET = i16(olol_copyRegion(256, 80, i16((112) + (136)), 72, 40, 32, 2, 0, ctx))
            goto L0186
    -- 015F
    ::L015F::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0173
        end
    -- 0164
    ctx = {}
    RET = i16(olol_copyRegion(216, 80, i16((112) + (136)), 72, 40, 32, 2, 0, ctx))
            goto L0186
    -- 0173
    ::L0173::
    if ((((((R[7]) == (5)) and 1 or 0))) == 0) then
            goto L0186
        end
    -- 0178
    ctx = {}
    RET = i16(olol_copyRegion(176, 80, i16((112) + (136)), 72, 40, 32, 2, 0, ctx))
    -- 0186
    ::L0186::
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(1, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L019E
        end
    -- 0190
    ctx = {}
    RET = i16(olol_copyRegion(216, 40, i16((112) + (96)), 80, 40, 40, 2, 0, ctx))
            goto L01E9
    -- 019E
    ::L019E::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L01B1
        end
    -- 01A3
    ctx = {}
    RET = i16(olol_copyRegion(176, 40, i16((112) + (96)), 80, 40, 40, 2, 0, ctx))
            goto L01E9
    -- 01B1
    ::L01B1::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L01C4
        end
    -- 01B6
    ctx = {}
    RET = i16(olol_copyRegion(256, 0, i16((112) + (96)), 80, 40, 40, 2, 0, ctx))
            goto L01E9
    -- 01C4
    ::L01C4::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L01D7
        end
    -- 01C9
    ctx = {}
    RET = i16(olol_copyRegion(216, 0, i16((112) + (96)), 80, 40, 40, 2, 0, ctx))
            goto L01E9
    -- 01D7
    ::L01D7::
    if ((((((R[7]) == (5)) and 1 or 0))) == 0) then
            goto L01E9
        end
    -- 01DC
    ctx = {}
    RET = i16(olol_copyRegion(176, 0, i16((112) + (96)), 80, 40, 40, 2, 0, ctx))
    -- 01E9
    ::L01E9::
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(2, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0201
        end
    -- 01F3
    ctx = {}
    RET = i16(olol_copyRegion(0, 144, i16((112) + (0)), 72, 40, 48, 2, 0, ctx))
            goto L0239
    -- 0201
    ::L0201::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0214
        end
    -- 0206
    ctx = {}
    RET = i16(olol_copyRegion(40, 144, i16((112) + (0)), 72, 40, 48, 2, 0, ctx))
            goto L0239
    -- 0214
    ::L0214::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0227
        end
    -- 0219
    ctx = {}
    RET = i16(olol_copyRegion(80, 144, i16((112) + (0)), 72, 40, 48, 2, 0, ctx))
            goto L0239
    -- 0227
    ::L0227::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0239
        end
    -- 022C
    ctx = {}
    RET = i16(olol_copyRegion(120, 144, i16((112) + (0)), 72, 40, 48, 2, 0, ctx))
    -- 0239
    ::L0239::
    return RET
end

-- the subroutine at 023A
function M.level1_inf_sub_023A(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 023A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L024A
        end
    -- 0243
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 77, ctx))
    do
        return RET
    end
    -- 024A
    ::L024A::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (a3)) and 1 or 0))) == 0) then
            goto L0270
        end
    -- 0253
    ctx = {}
    RET = i16(olol_getWallFlags(a1, a2, ctx))
    R[7] = i16(RET)
    if ((i16((R[7]) & (0))) == 0) then
            goto L0264
        end
    -- 025E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 78, ctx))
    do
        return RET
    end
    -- 0264
    ::L0264::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a1, 1, ctx))
            goto L0278
    -- 0270
    ::L0270::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 79, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    -- 0278
    ::L0278::
    return RET
end

-- the subroutine at 0279
function M.level1_inf_sub_0279(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local ctx = {}
    -- 0279
    ctx = {}
    RET = i16(olol_copyRegion(a5, a6, 0, 0, 128, 96, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(1, a1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(a4, ctx))
    if ((((((((((a4) == (-1)) and 1 or 0))) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02A3
        end
    -- 0295
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L02A2
        end
    -- 029E
    ctx = {}
    RET = i16(olol_setGameFlag(a4, 1, ctx))
    -- 02A2
    ::L02A2::
            goto L02A7
    -- 02A3
    ::L02A3::
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(a3, ctx))
    -- 02A7
    ::L02A7::
    ctx = {}
    RET = i16(olol_runTimScript(1, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, a5, a6, 128, 96, 2, 0, ctx))
    return RET
end

-- the subroutine at 02BA
function M.level1_inf_sub_02BA(bp, sb, ra)
    local ctx = {}
    -- 02BA
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L02C7
        end
    -- 02C2
    ctx = {}
    RET = i16(olol_playMusicTrack(254, ctx))
            goto L02CB
    -- 02C7
    ::L02C7::
    ctx = {}
    RET = i16(olol_playMusicTrack(250, ctx))
    -- 02CB
    ::L02CB::
    return RET
end

-- the subroutine at 02CC
function M.level1_inf_sub_02CC(bp, sb, ra)
    local ctx = {}
    -- 02CC
    ctx = {}
    RET = i16(olol_testGameFlag(88, ctx))
    if ((RET) == 0) then
            goto L02DD
        end
    -- 02D2
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 128, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(88, 0, ctx))
            goto L02E7
    -- 02DD
    ::L02DD::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 129, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(88, 1, ctx))
    -- 02E7
    ::L02E7::
    return RET
end

-- the subroutine at 02E8
function M.level1_inf_sub_02E8(a1, a2, a3, a4, bp, sb, ra)
    local v2
    local ctx = {}
    -- 02E8
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((a1) == (-1)) and 1 or 0))) ~= 0) or ((((((RET) == (i16((a1) ~ (2)))) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L031A
        end
    -- 02F4
    ctx = {}
    RET = i16(olol_testGameFlag(39, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0318
        end
    -- 02FC
    ctx = {}
    RET = i16(olol_testGameFlag(a4, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L030E
        end
    -- 0304
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, a2, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a4, 1, ctx))
            goto L0317
    -- 030E
    ::L030E::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, a3, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a4, 0, ctx))
    -- 0317
    ::L0317::
            goto L031A
    -- 0318
    ::L0318::
    v2 = M.level1_inf_sub_02CC((bp - 2), bp, 794)
    -- 031A
    ::L031A::
    return RET
end

-- the subroutine at 031B
function M.level1_inf_sub_031B(a1, a2, bp, sb, ra)
    local v3
    local ctx = {}
    -- 031B
    ctx = {}
    RET = i16(olol_getGlobalVar(1, 0, ctx))
    if ((((((RET) == (i16((a1) ~ (2)))) and 1 or 0))) == 0) then
            goto L0336
        end
    -- 0326
    ctx = {}
    RET = i16(olol_testGameFlag(39, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0334
        end
    -- 032E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, a2, ctx))
            goto L0336
    -- 0334
    ::L0334::
    v3 = M.level1_inf_sub_02CC((bp - 2), bp, 822)
    -- 0336
    ::L0336::
    return RET
end

-- the subroutine at 0337
function M.level1_inf_sub_0337(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local v4, v5, v6
    local ctx = {}
    -- 0337
    ctx = {}
    RET = i16(olol_getItemPrice(a4, ctx))
    a4 = i16(RET)
    ctx = {}
    RET = i16(olol_testGameFlag(a5, ctx))
    if ((((((((((a5) == (-1)) and 1 or 0))) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0399
        end
    -- 0348
    if ((((((a1) ~= (-1)) and 1 or 0))) == 0) then
            goto L0359
        end
    -- 034D
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(a1, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v4 = M.level1_inf_sub_0101((bp - 2), bp, 857)
    -- 0359
    ::L0359::
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playDialogueTalkText(a2, ctx))
    ctx = {}
    RET = i16(olol_queueSpeech(a4, a6, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(2, 92, 93, -1, ctx))
    v5 = M.level1_inf_sub_0101((bp - 2), bp, 873)
    -- 0369
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0399
        end
    -- 036E
    ctx = {}
    RET = i16(olol_checkMoney(a4, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L038C
        end
    -- 0376
    if ((((((a5) ~= (-1)) and 1 or 0))) == 0) then
            goto L037F
        end
    -- 037B
    ctx = {}
    RET = i16(olol_setGameFlag(a5, 1, ctx))
    -- 037F
    ::L037F::
    ctx = {}
    RET = i16(olol_giveTakeMoney(i16(-(a4)), ctx))
    ctx = {}
    RET = i16(olol_createHandItem(a3, 0, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 038C
    ::L038C::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 87, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v6 = M.level1_inf_sub_0110((bp - 2), bp, 921)
    -- 0399
    ::L0399::
    RET = i16(0)
    return RET
end

-- the subroutine at 039D
function M.level1_inf_sub_039D(bp, sb, ra)
    local v7
    local ctx = {}
    -- 039D
    ctx = {}
    RET = i16(olol_playAnimationPart(2, 1, 4, 5, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v7 = M.level1_inf_sub_00E2(1, 88, (bp - 4), bp, 939)
    -- 03AB
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level1_inf_f1024(bp, sb, ra)
    local c8
    local ctx = {}
    -- 03AE
    ctx = {}
    RET = i16(olol_testGameFlag(1, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L03C2
        end
    -- 03B6
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(2, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(1, 0, ctx))
    -- 03C2
    ::L03C2::
    ctx = {}
    RET = i16(olol_testGameFlag(39, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(40, ctx))
    if ((((((c8) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03E6
        end
    -- 03D1
    ctx = {}
    RET = i16(olol_changeMonsterStat(0, 2, 557, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(0, 3, 2, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(0, 558, 128, 128, 3, ctx))
    -- 03E6
    ::L03E6::
    ctx = {}
    RET = i16(olol_setScriptTimer(0, 15, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, 60, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L03FB
        end
    -- 03F6
    ctx = {}
    RET = i16(olol_setMusicTrack(254, ctx))
            goto L03FF
    -- 03FB
    ::L03FB::
    ctx = {}
    RET = i16(olol_setMusicTrack(250, ctx))
    -- 03FF
    ::L03FF::
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level1_inf_f1025(bp, sb, ra)
    local ctx = {}
    -- 0401
    ctx = {}
    RET = i16(olol_updateBlockAnimations(429, -1, 68, 69, ctx))
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level1_inf_f1026(bp, sb, ra)
    local ctx = {}
    -- 040A
    return RET
end

-- the function 557: the mask of the trigger 0x0012
function M.level1_inf_f557(bp, sb, ra)
    local c10, c8, v11, v12, v9
    local ctx = {}
    -- 040C
    ctx = {}
    RET = i16(olol_testGameFlag(110, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0447
        end
    -- 0414
    ctx = {}
    RET = i16(olol_loadTimScript(1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 0, 112, 0, 8, i16((i16((i16((8) | (1))) | (4))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    v9 = M.level1_inf_main(1, 0, (bp - 4), bp, 1069)
    -- 042D
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(1, 524, 128, 128, 2, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(110, 1, ctx))
    do
        return RET
    end
    -- 0447
    ::L0447::
    ctx = {}
    RET = i16(olol_testGameFlag(11, ctx))
    c8 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c10 = ((((c8) ~= 0) and ((((((RET) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkMonsterTypeHostility(-1, ctx))
    if ((((((c10) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L048E
        end
    -- 045B
    ctx = {}
    RET = i16(olol_loadTimScript(1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 0, 112, 0, 8, i16((i16((i16((8) | (1))) | (4))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(4, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L047E
        end
    -- 0478
    v11 = M.level1_inf_main(1, 1, (bp - 4), bp, 1148)
    -- 047C
            goto L0483
    -- 047E
    ::L047E::
    v12 = M.level1_inf_main(1, 75, (bp - 4), bp, 1154)
    -- 0482
    -- 0483
    ::L0483::
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    do
        return RET
    end
    -- 048E
    ::L048E::
    return RET
end

-- the function 526: the mask of the trigger 0x0002
function M.level1_inf_f526(bp, sb, ra)
    local ctx = {}
    -- 0490
    return RET
end

-- the function 269: the mask of the trigger 0x0002
function M.level1_inf_f269(bp, sb, ra)
    local ctx = {}
    -- 0492
    ctx = {}
    RET = i16(olol_testGameFlag(23, ctx))
    if ((RET) == 0) then
            goto L04AF
        end
    -- 0498
    ctx = {}
    RET = i16(olol_setGameFlag(23, 0, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(2, 271, 128, 64, 3, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(3, 271, 128, 192, 3, ctx))
    -- 04AF
    ::L04AF::
    return RET
end

-- the function 270: the mask of the trigger 0x0012
function M.level1_inf_f270(bp, sb, ra)
    local c8, v13, v14, v15, v16, v17, v18, v19
    local ctx = {}
    -- 04B1
    ctx = {}
    RET = i16(olol_checkMonsterTypeHostility(-1, ctx))
    if ((RET) == 0) then
            goto L04B8
        end
    -- 04B7
    do
        return RET
    end
    -- 04B8
    ::L04B8::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c8 = ((((RET) ~= (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(23, ctx))
    if ((((((c8) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L04C4
        end
    -- 04C3
    do
        return RET
    end
    -- 04C4
    ::L04C4::
    ctx = {}
    RET = i16(olol_testGameFlag(4, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0508
        end
    -- 04CC
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    if ((((((3) > (RET)) and 1 or 0))) == 0) then
            goto L04E5
        end
    -- 04D9
    ctx = {}
    RET = i16(olol_loadTimScript(0, 2, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
            goto L04F0
    -- 04E5
    ::L04E5::
    ctx = {}
    RET = i16(olol_loadTimScript(0, 3, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    -- 04F0
    ::L04F0::
    ctx = {}
    RET = i16(olol_setGameFlag(23, 1, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(2, 239, 128, 192, 2, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(3, 303, 128, 64, 0, ctx))
    do
        return RET
    end
    -- 0508
    ::L0508::
    ctx = {}
    RET = i16(olol_loadTimScript(1, 0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    if ((((((3) > (RET)) and 1 or 0))) == 0) then
            goto L0525
        end
    -- 0516
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 0, 112, 0, 8, i16((i16((i16((8) | (1))) | (4))) | (32)), ctx))
            goto L0533
    -- 0525
    ::L0525::
    ctx = {}
    RET = i16(olol_initAnimStruct(4, 0, 112, 0, 8, i16((i16((i16((8) | (1))) | (4))) | (32)), ctx))
    -- 0533
    ::L0533::
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(39, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0559
        end
    -- 053E
    v13 = M.level1_inf_main(1, 139, (bp - 4), bp, 1347)
    -- 0543
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 140, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 91, -1, -1, ctx))
    v14 = M.level1_inf_sub_0110((bp - 2), bp, 1362)
    -- 0552
    v15 = M.level1_inf_main(1, 141, (bp - 4), bp, 1367)
    -- 0557
            goto L0599
    -- 0559
    ::L0559::
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0593
        end
    -- 0561
    v16 = M.level1_inf_main(1, 142, (bp - 4), bp, 1382)
    -- 0566
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 143, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 91, -1, -1, ctx))
    v17 = M.level1_inf_sub_0110((bp - 2), bp, 1397)
    -- 0575
    v18 = M.level1_inf_main(1, 144, (bp - 4), bp, 1402)
    -- 057A
    ctx = {}
    RET = i16(olol_setGameFlag(23, 1, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(2, 239, 128, 192, 2, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(3, 303, 128, 64, 0, ctx))
            goto L0599
    -- 0593
    ::L0593::
    v19 = M.level1_inf_main(1, 145, (bp - 4), bp, 1432)
    -- 0598
    -- 0599
    ::L0599::
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    return RET
end

-- the function 272: the mask of the trigger 0x0002
function M.level1_inf_f272(bp, sb, ra)
    local ctx = {}
    -- 05A5
    ctx = {}
    RET = i16(olol_testGameFlag(23, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L05C3
        end
    -- 05AC
    ctx = {}
    RET = i16(olol_setGameFlag(23, 1, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(2, 239, 128, 192, 2, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(3, 303, 128, 64, 0, ctx))
    -- 05C3
    ::L05C3::
    return RET
end

-- the function 273: the mask of the trigger 0x0041
function M.level1_inf_f273(bp, sb, ra)
    local ctx = {}
    -- 05C5
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_checkMonsterTypeHostility(-1, ctx))
    if ((RET) == 0) then
            goto L05DC
        end
    -- 05D0
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 272, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 80, ctx))
    do
        return RET
    end
    -- 05DC
    ::L05DC::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L05F3
        end
    -- 05E2
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 272, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    do
        return RET
    end
    -- 05F3
    ::L05F3::
    ctx = {}
    RET = i16(olol_testGameFlag(4, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L060B
        end
    -- 05FB
    ctx = {}
    RET = i16(olol_setGameFlag(4, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 5, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    do
        return RET
    end
    -- 060B
    ::L060B::
    ctx = {}
    RET = i16(olol_testGameFlag(39, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L061F
        end
    -- 0613
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 272, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 76, ctx))
    do
        return RET
    end
    -- 061F
    ::L061F::
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0679
        end
    -- 0627
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 273, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(6, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(i16((1) | (2)), 1, 1, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 7, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(8, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 128, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 9, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(327, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
            goto L068A
    -- 0679
    ::L0679::
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 272, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 135, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 068A
    ::L068A::
    return RET
end

-- the function 274: the mask of the trigger 0x0040
function M.level1_inf_f274(bp, sb, ra)
    local F = M.frame(1676)
    local c10, c32, c34, c37, c38, c39, c40, c8, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v33, v35, v36, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50
    local ctx = {}
    -- 068C
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(262, 112, 321, 130, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0775
        end
    -- 069F
    v20 = M.level1_inf_sub_0279(10, 118, -1, -1, 40, 0, (bp - 9), bp, 1703)
    -- 06A7
    ctx = {}
    RET = i16(olol_testGameFlag(16, ctx))
    if ((RET) == 0) then
            goto L06EB
        end
    -- 06AE
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 119, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v21 = M.level1_inf_sub_0110((bp - 3), bp, 1723)
    -- 06BB
    v22 = M.level1_inf_sub_0279(10, 121, -1, -1, 40, 0, (bp - 9), bp, 1731)
    -- 06C3
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 123, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v23 = M.level1_inf_sub_0110((bp - 3), bp, 1745)
    -- 06D1
    v24 = M.level1_inf_sub_0279(11, 125, -1, -1, 0, 0, (bp - 9), bp, 1753)
    -- 06D9
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(i16((2) | (112)), 2, 126, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v25 = M.level1_inf_sub_0110((bp - 3), bp, 1770)
    -- 06EA
            goto L0721
    -- 06EB
    ::L06EB::
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 120, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v26 = M.level1_inf_sub_0110((bp - 3), bp, 1784)
    -- 06F8
    v27 = M.level1_inf_sub_0279(10, 122, -1, -1, 40, 0, (bp - 9), bp, 1792)
    -- 0700
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 124, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v28 = M.level1_inf_sub_0110((bp - 3), bp, 1806)
    -- 070E
    v29 = M.level1_inf_sub_0279(11, 125, -1, -1, 0, 0, (bp - 9), bp, 1814)
    -- 0716
    v30 = M.level1_inf_sub_0279(10, 136, -1, -1, 40, 0, (bp - 9), bp, 1824)
    -- 0720
    -- 0721
    ::L0721::
    v31 = M.level1_inf_sub_0279(10, 127, -1, -1, 40, 0, (bp - 9), bp, 1833)
    -- 0729
    ctx = {}
    RET = i16(olol_addRemoveCharacter(-2, ctx))
    ctx = {}
    RET = i16(olol_addRemoveCharacter(3, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(41, 1, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 272, ctx))
    ctx = {}
    RET = i16(olol_redrawPlayfield(ctx))
    ctx = {}
    RET = i16(olol_getLanguage(ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (0)) and 1 or 0))) == 0) then
            goto L074F
        end
    -- 074B
    c32 = F.l1
    ctx = {}
    RET = i16(olol_loadTimScript(0, 12, ctx))
    -- 074F
    ::L074F::
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L0758
        end
    -- 0754
    c32 = F.l1
    ctx = {}
    RET = i16(olol_loadTimScript(0, 13, ctx))
    -- 0758
    ::L0758::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L0761
        end
    -- 075D
    c32 = F.l1
    ctx = {}
    RET = i16(olol_loadTimScript(0, 14, ctx))
    -- 0761
    ::L0761::
    c32 = F.l1
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(253, 1, ctx))
    ctx = {}
    RET = i16(olol_addSpellToScroll(1, 0, ctx))
    v33 = M.level1_inf_sub_02BA((bp - 3), bp, 1907)
    -- 0773
    do
        return RET
    end
    -- 0775
    ::L0775::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(105, 51, 115, 58, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(129, 55, 141, 63, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(183, 43, 191, 49, ctx))
    c34 = ((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(214, 47, 222, 53, ctx))
    if ((((((c34) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L07C1
        end
    -- 07A4
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) > (RET)) and 1 or 0))) == 0) then
            goto L07B8
        end
    -- 07AE
    v35 = M.level1_inf_sub_0279(10, 106, -1, -1, 40, 0, (bp - 9), bp, 1974)
    -- 07B6
            goto L07C1
    -- 07B8
    ::L07B8::
    v36 = M.level1_inf_sub_0279(10, 107, -1, -1, 40, 0, (bp - 9), bp, 1984)
    -- 07C0
    -- 07C1
    ::L07C1::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(123, 51, 152, 55, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(152, 48, 209, 55, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(209, 50, 227, 55, ctx))
    c34 = ((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(98, 55, 133, 91, ctx))
    c37 = ((((c34) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(133, 55, 159, 90, ctx))
    c38 = ((((c37) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(160, 55, 187, 85, ctx))
    c39 = ((((c38) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(187, 55, 212, 81, ctx))
    c40 = ((((c39) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(212, 55, 227, 76, ctx))
    if ((((((c40) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0841
        end
    -- 0820
    ctx = {}
    RET = i16(olol_testGameFlag(195, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0838
        end
    -- 0829
    ctx = {}
    RET = i16(olol_setGameFlag(195, 1, ctx))
    v41 = M.level1_inf_sub_0279(10, 104, -1, -1, 40, 0, (bp - 9), bp, 2102)
    -- 0836
            goto L0841
    -- 0838
    ::L0838::
    v42 = M.level1_inf_sub_0279(10, 105, -1, -1, 40, 0, (bp - 9), bp, 2112)
    -- 0840
    -- 0841
    ::L0841::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(102, 22, 125, 35, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(94, 35, 125, 54, ctx))
    if ((((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L085F
        end
    -- 0856
    v43 = M.level1_inf_sub_0279(10, 103, -1, -1, 40, 0, (bp - 9), bp, 2142)
    -- 085E
    -- 085F
    ::L085F::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(12, 6, 31, 22, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(5, 22, 44, 86, ctx))
    if ((((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L087E
        end
    -- 0874
    v44 = M.level1_inf_sub_0279(11, 108, 109, 197, 0, 0, (bp - 9), bp, 2173)
    -- 087D
    -- 087E
    ::L087E::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(273, 41, 297, 55, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(272, 56, 303, 80, ctx))
    if ((((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08A2
        end
    -- 0897
    v45 = M.level1_inf_sub_0279(15, 116, 117, 200, 192, 16, (bp - 9), bp, 2209)
    -- 08A1
    -- 08A2
    ::L08A2::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 12, 201, 27, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(174, 27, 211, 36, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(168, 36, 217, 49, ctx))
    if ((((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08D1
        end
    -- 08C7
    v46 = M.level1_inf_sub_0279(16, 114, 115, 199, 120, 0, (bp - 9), bp, 2256)
    -- 08D0
    -- 08D1
    ::L08D1::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(215, 5, 232, 18, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(206, 18, 240, 60, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(240, 21, 246, 53, ctx))
    c34 = ((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(247, 26, 254, 48, ctx))
    if ((((((c34) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0938
        end
    -- 0902
    ctx = {}
    RET = i16(olol_testGameFlag(198, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L092E
        end
    -- 090B
    ctx = {}
    RET = i16(olol_setGameFlag(198, 1, ctx))
    v47 = M.level1_inf_sub_0279(17, 110, -1, -1, 160, 0, (bp - 9), bp, 2329)
    -- 0919
    v48 = M.level1_inf_sub_0279(10, 111, -1, -1, 40, 0, (bp - 9), bp, 2338)
    -- 0922
    v49 = M.level1_inf_sub_0279(17, 112, -1, -1, 160, 0, (bp - 9), bp, 2348)
    -- 092C
            goto L0938
    -- 092E
    ::L092E::
    v50 = M.level1_inf_sub_0279(17, 113, -1, -1, 160, 0, (bp - 9), bp, 2359)
    -- 0937
    -- 0938
    ::L0938::
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    return RET
end

-- the function 426: the mask of the trigger 0x0041
function M.level1_inf_f426(bp, sb, ra)
    local c10, c51, c52, c53, c54, c8, v55, v56, v57
    local ctx = {}
    -- 093F
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (3)) and 1 or 0))) == 0) then
            goto L095B
        end
    -- 094A
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 427, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    do
        return RET
    end
    -- 095B
    ::L095B::
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(4, ctx))
    c51 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(39, ctx))
    c52 = ((((c51) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkMonsterTypeHostility(-1, ctx))
    if ((((((c52) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L097C
        end
    -- 0970
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 427, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 80, ctx))
    do
        return RET
    end
    -- 097C
    ::L097C::
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0987
        end
    -- 0981
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 426, ctx))
    -- 0987
    ::L0987::
    ctx = {}
    RET = i16(olol_loadTimScript(0, 18, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(104, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(251, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(19, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(11, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L09FE
        end
    -- 09B8
    ctx = {}
    RET = i16(olol_testGameFlag(15, ctx))
    c8 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(25, ctx))
    c10 = ((((c8) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(201, ctx))
    if ((((((c10) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L09DB
        end
    -- 09CF
    ctx = {}
    RET = i16(olol_loadTimScript(0, 20, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
            goto L09FD
    -- 09DB
    ::L09DB::
    ctx = {}
    RET = i16(olol_initAnimStruct(20, 1, 184, 35, 0, i16((i16((i16((8) | (1))) | (4))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(16, 4, 112, 23, 4, i16((i16((8) | (32))) | (4)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(4, 2, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    -- 09FD
    ::L09FD::
            goto L0A13
    -- 09FE
    ::L09FE::
    ctx = {}
    RET = i16(olol_loadTimScript(0, 21, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(0, 558, 128, 128, 0, ctx))
    -- 0A13
    ::L0A13::
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 0, 4, 7, 0, 1, 350, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 1, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(1, 22, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(15, ctx))
    c53 = RET
    ctx = {}
    RET = i16(olol_testGameFlag(25, ctx))
    c54 = ((((c53) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(201, ctx))
    if ((((((c54) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0A74
        end
    -- 0A49
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(133, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 91, -1, -1, ctx))
    v55 = M.level1_inf_sub_0101((bp - 2), bp, 2645)
    -- 0A55
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 130, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 91, -1, -1, ctx))
    v56 = M.level1_inf_sub_0110((bp - 2), bp, 2659)
    -- 0A63
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(134, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 91, -1, -1, ctx))
    v57 = M.level1_inf_sub_0101((bp - 2), bp, 2671)
    -- 0A6F
    ctx = {}
    RET = i16(olol_setGameFlag(201, 1, ctx))
    -- 0A74
    ::L0A74::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 425: the mask of the trigger 0x0040
function M.level1_inf_f425(bp, sb, ra)
    local c10, c8, v58, v59, v60, v61, v62, v63
    local ctx = {}
    -- 0A7A
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0AC0
        end
    -- 0A8B
    ctx = {}
    RET = i16(olol_testGameFlag(11, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0A98
        end
    -- 0A93
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(137, ctx))
            goto L0A9F
    -- 0A98
    ::L0A98::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(18, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(11, 1, ctx))
    -- 0A9F
    ::L0A9F::
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 427, ctx))
    v58 = M.level1_inf_sub_0101((bp - 2), bp, 2733)
    -- 0AAD
    ctx = {}
    RET = i16(olol_loadSoundFile(250, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(4, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    v59 = M.level1_inf_sub_02BA((bp - 2), bp, 2751)
    -- 0ABF
    do
        return RET
    end
    -- 0AC0
    ::L0AC0::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0AD2
        end
    -- 0AC8
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v60 = M.level1_inf_sub_00E2(1, 84, (bp - 4), bp, 2768)
    -- 0AD0
    do
        return RET
    end
    -- 0AD2
    ::L0AD2::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(184, 34, 212, 50, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(179, 50, 219, 60, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(175, 60, 224, 72, ctx))
    if ((((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0B01
        end
    -- 0AF7
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v61 = M.level1_inf_sub_00E2(1, 17, (bp - 4), bp, 2815)
    -- 0AFF
    do
        return RET
    end
    -- 0B01
    ::L0B01::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(265, 88, 257, 95, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(257, 95, 281, 119, ctx))
    if ((((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0B24
        end
    -- 0B1A
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v62 = M.level1_inf_sub_00E2(1, 86, (bp - 4), bp, 2850)
    -- 0B22
    do
        return RET
    end
    -- 0B24
    ::L0B24::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(152, 46, 261, 120, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B3B
        end
    -- 0B31
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v63 = M.level1_inf_sub_00E2(1, 16, (bp - 4), bp, 2873)
    -- 0B39
    do
        return RET
    end
    -- 0B3B
    ::L0B3B::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 400: the mask of the trigger 0x0041
function M.level1_inf_f400(bp, sb, ra)
    local F = M.frame(2881)
    local c34, c37, c38, p64, v65, v66, v67
    local ctx = {}
    -- 0B41
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_checkMonsterTypeHostility(-1, ctx))
    if ((RET) == 0) then
            goto L0B5A
        end
    -- 0B4D
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 399, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 0, 80, ctx))
    do
        return RET
    end
    -- 0B5A
    ::L0B5A::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L0B72
        end
    -- 0B60
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 1, 399, ctx))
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
    -- 0B72
    ::L0B72::
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0B7D
        end
    -- 0B77
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 400, ctx))
    -- 0B7D
    ::L0B7D::
    ctx = {}
    RET = i16(olol_loadTimScript(0, 23, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((RET) == 0) then
            goto L0B8B
        end
    -- 0B87
    F.l1 = i16(327)
    p64 = F.l1
            goto L0B8E
    -- 0B8B
    ::L0B8B::
    F.l1 = i16(255)
    p64 = F.l1
    -- 0B8E
    ::L0B8E::
    ctx = {}
    RET = i16(olol_loadSoundFile(p64, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(p64, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(24, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 120, 2, 6, ctx))
    v65 = M.level1_inf_sub_000D((bp - 3), bp, 3003)
    -- 0BBB
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(12, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0BDB
        end
    -- 0BCB
    ctx = {}
    RET = i16(olol_setGameFlag(12, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 25, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
            goto L0BE6
    -- 0BDB
    ::L0BDB::
    ctx = {}
    RET = i16(olol_loadTimScript(0, 26, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    -- 0BE6
    ::L0BE6::
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 5, 10, 0, 1, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 1, 10, 5, 0, 0, 100, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(1, 27, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(15, ctx))
    c34 = RET
    ctx = {}
    RET = i16(olol_testGameFlag(25, ctx))
    c37 = ((((c34) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(201, ctx))
    c38 = ((((c37) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(203, ctx))
    if ((((((c38) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C3E
        end
    -- 0C1F
    ctx = {}
    ctx[1] = p64
    RET = i16(olol_playCharacterScriptChat(0, 1, 130, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 91, -1, -1, ctx))
    v66 = M.level1_inf_sub_0110((bp - 3), bp, 3117)
    -- 0C2D
    ctx = {}
    ctx[1] = p64
    RET = i16(olol_playDialogueTalkText(131, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 91, -1, -1, ctx))
    v67 = M.level1_inf_sub_0101((bp - 3), bp, 3129)
    -- 0C39
    ctx = {}
    RET = i16(olol_setGameFlag(203, 1, ctx))
    -- 0C3E
    ::L0C3E::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 401: the mask of the trigger 0x0040
function M.level1_inf_f401(bp, sb, ra)
    local F = M.frame(3145)
    local c10, c34, c70, c71, c76, c77, c8, p81, p83, p85, p88, p91, p94, p97, p99, v100, v68, v69, v72, v73, v74, v75, v78, v79, v80, v82, v84, v86, v87, v89, v90, v92, v93, v95, v96, v98
    local ctx = {}
    -- 0C49
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 5, 1, 5, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0C8E
        end
    -- 0C66
    ctx = {}
    ctx[1] = (F.l2 or 0)
    RET = i16(olol_playDialogueTalkText(43, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v68 = M.level1_inf_sub_0101((bp - 4), bp, 3185)
    -- 0C71
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 5, 5, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(250, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 1, 399, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(1, ctx))
    v69 = M.level1_inf_sub_02BA((bp - 4), bp, 3212)
    -- 0C8C
    do
        return RET
    end
    -- 0C8E
    ::L0C8E::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0D8C
        end
    -- 0C96
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    c8 = ((((RET) == (93)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (44)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    c34 = ((((c10) ~= 0) or ((((((RET) == (90)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((c34) ~= 0) or ((((((RET) == (81)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0CEB
        end
    -- 0CB7
    ctx = {}
    ctx[1] = (F.l2 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 14, ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_getItemPrice(RET, ctx))
    F.l2 = i16(RET)
    c70 = F.l2
    c71 = F.l2
    ctx = {}
    ctx[1] = F.l2
    RET = i16(olol_playDialogueTalkText(40, ctx))
    ctx = {}
    RET = i16(olol_queueSpeech(c71, 86, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(2, 92, 93, -1, ctx))
    v72 = M.level1_inf_sub_0101((bp - 4), bp, 3281)
    -- 0CD1
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0CDB
        end
    -- 0CD6
    v73 = M.level1_inf_sub_006E(1, c71, (bp - 6), bp, 3290)
    -- 0CDA
    -- 0CDB
    ::L0CDB::
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 5, 5, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    do
        return RET
    end
    -- 0CEB
    ::L0CEB::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    c8 = i16((RET) & (2))
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    c10 = ((((c8) ~= 0) and ((i16((RET) & (8))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 14, ctx))
    if ((((((c10) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0D38
        end
    -- 0D02
    ctx = {}
    ctx[1] = (F.l2 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 14, ctx))
    c10 = i16(asr((RET), (1)))
    ctx = {}
    RET = i16(olol_getItemPrice(i16(asr((RET), (1))), ctx))
    F.l2 = i16(RET)
    c70 = F.l2
    c71 = F.l2
    ctx = {}
    ctx[1] = F.l2
    RET = i16(olol_playDialogueTalkText(41, ctx))
    ctx = {}
    RET = i16(olol_queueSpeech(c71, 86, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(2, 92, 93, -1, ctx))
    v74 = M.level1_inf_sub_0101((bp - 4), bp, 3358)
    -- 0D1E
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0D28
        end
    -- 0D23
    v75 = M.level1_inf_sub_006E(0, c71, (bp - 6), bp, 3367)
    -- 0D27
    -- 0D28
    ::L0D28::
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 5, 5, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    do
        return RET
    end
    -- 0D38
    ::L0D38::
    ctx = {}
    ctx[1] = (F.l2 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 14, ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((((((c10) ~= 0) and (((((i16((RET) & (4))) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0D6F
        end
    -- 0D49
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 14, ctx))
    c8 = i16(asr((RET), (1)))
    ctx = {}
    RET = i16(olol_getItemPrice(i16(asr((RET), (1))), ctx))
    F.l2 = i16(RET)
    c76 = F.l2
    c77 = F.l2
    ctx = {}
    ctx[1] = F.l2
    RET = i16(olol_playDialogueTalkText(42, ctx))
    ctx = {}
    RET = i16(olol_queueSpeech(c77, 86, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(2, 92, 93, -1, ctx))
    v78 = M.level1_inf_sub_0101((bp - 4), bp, 3428)
    -- 0D64
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0D6E
        end
    -- 0D69
    v79 = M.level1_inf_sub_006E(0, c77, (bp - 6), bp, 3437)
    -- 0D6D
    -- 0D6E
    ::L0D6E::
    p81 = c77
            goto L0D7C
    -- 0D6F
    ::L0D6F::
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(146, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v80 = M.level1_inf_sub_0101((bp - 4), bp, 3452)
    p81 = (F.l2 or 0)
    -- 0D7C
    ::L0D7C::
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 5, 5, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    do
        return RET
    end
    -- 0D8C
    ::L0D8C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(158, 33, 192, 50, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(143, 38, 181, 70, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(134, 42, 165, 91, ctx))
    c34 = ((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(128, 51, 133, 84, ctx))
    p83 = F.l1
    if ((((((c34) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0DC8
        end
    -- 0DBD
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v82 = M.level1_inf_sub_00E2(1, 37, (bp - 6), bp, 3525)
    -- 0DC5
    F.l1 = i16(1)
    p83 = F.l1
    -- 0DC8
    ::L0DC8::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(217, 20, 229, 30, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(182, 36, 213, 64, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(166, 71, 176, 84, ctx))
    p85 = p83
    if ((((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0DF8
        end
    -- 0DED
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v84 = M.level1_inf_sub_00E2(1, 89, (bp - 6), bp, 3573)
    -- 0DF5
    F.l1 = i16(1)
    p85 = F.l1
    -- 0DF8
    ::L0DF8::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(247, 5, 260, 64, ctx))
    p88 = p85
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0E12
        end
    -- 0E05
    v86 = M.level1_inf_sub_0337(-1, 39, 81, 125, 18, 86, (bp - 10), bp, 3597)
    -- 0E0D
    v87 = M.level1_inf_sub_000D((bp - 4), bp, 3600)
    -- 0E10
    F.l1 = i16(1)
    p88 = F.l1
    -- 0E12
    ::L0E12::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(260, 5, 274, 51, ctx))
    p91 = p88
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0E2C
        end
    -- 0E1F
    v89 = M.level1_inf_sub_0337(-1, 34, 90, 40, 19, 86, (bp - 10), bp, 3623)
    -- 0E27
    v90 = M.level1_inf_sub_000D((bp - 4), bp, 3626)
    -- 0E2A
    F.l1 = i16(1)
    p91 = F.l1
    -- 0E2C
    ::L0E2C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(274, 5, 284, 51, ctx))
    p94 = p91
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0E46
        end
    -- 0E39
    v92 = M.level1_inf_sub_0337(-1, 36, 93, 60, 20, 86, (bp - 10), bp, 3649)
    -- 0E41
    v93 = M.level1_inf_sub_000D((bp - 4), bp, 3652)
    -- 0E44
    F.l1 = i16(1)
    p94 = F.l1
    -- 0E46
    ::L0E46::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(258, 64, 281, 71, ctx))
    p97 = p94
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0E60
        end
    -- 0E53
    v95 = M.level1_inf_sub_0337(-1, 35, 44, 10, 21, 86, (bp - 10), bp, 3675)
    -- 0E5B
    v96 = M.level1_inf_sub_000D((bp - 4), bp, 3678)
    -- 0E5E
    F.l1 = i16(1)
    p97 = F.l1
    -- 0E60
    ::L0E60::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 63, 253, 118, ctx))
    p99 = p97
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0E78
        end
    -- 0E6D
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v98 = M.level1_inf_sub_00E2(1, 85, (bp - 6), bp, 3701)
    -- 0E75
    F.l1 = i16(1)
    p99 = F.l1
    -- 0E78
    ::L0E78::
    if (((((p99) == 0) and 1 or 0)) == 0) then
            goto L0E85
        end
    -- 0E7C
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v100 = M.level1_inf_sub_00E2(1, 38, (bp - 6), bp, 3716)
    -- 0E84
    -- 0E85
    ::L0E85::
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 5, 5, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 464: the mask of the trigger 0x0041
function M.level1_inf_f464(bp, sb, ra)
    local c34, c37, c38, c51, v101, v102, v103
    local ctx = {}
    -- 0E96
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    c51 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkMonsterTypeHostility(-1, ctx))
    if ((((((c51) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0EB4
        end
    -- 0EA8
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 463, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 80, ctx))
    do
        return RET
    end
    -- 0EB4
    ::L0EB4::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L0ECB
        end
    -- 0EBA
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 1, 463, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    do
        return RET
    end
    -- 0ECB
    ::L0ECB::
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0ED6
        end
    -- 0ED0
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 464, ctx))
    -- 0ED6
    ::L0ED6::
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 28, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(104, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(253, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(29, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    v101 = M.level1_inf_sub_011E((bp - 2), bp, 3839)
    -- 0EFF
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(13, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F1B
        end
    -- 0F0B
    ctx = {}
    RET = i16(olol_setGameFlag(13, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 30, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
            goto L0F26
    -- 0F1B
    ::L0F1B::
    ctx = {}
    RET = i16(olol_loadTimScript(0, 31, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    -- 0F26
    ::L0F26::
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 5, 0, 1, 175, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 1, 6, 16, 0, 0, 100, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(1, 32, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(15, ctx))
    c34 = RET
    ctx = {}
    RET = i16(olol_testGameFlag(25, ctx))
    c37 = ((((c34) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(201, ctx))
    c38 = ((((c37) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(202, ctx))
    if ((((((c38) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0F7F
        end
    -- 0F60
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 130, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 91, -1, -1, ctx))
    v102 = M.level1_inf_sub_0110((bp - 2), bp, 3950)
    -- 0F6E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(132, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 91, -1, -1, ctx))
    v103 = M.level1_inf_sub_0101((bp - 2), bp, 3962)
    -- 0F7A
    ctx = {}
    RET = i16(olol_setGameFlag(202, 1, ctx))
    -- 0F7F
    ::L0F7F::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 465: the mask of the trigger 0x0040
function M.level1_inf_f465(bp, sb, ra)
    local c10, c34, c8, v104, v105, v106, v107, v108, v109, v110, v111, v112, v113, v114, v115, v116, v117, v118
    local ctx = {}
    -- 0F85
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0FB5
        end
    -- 0F96
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(31, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v104 = M.level1_inf_sub_0101((bp - 2), bp, 4001)
    -- 0FA1
    ctx = {}
    RET = i16(olol_loadSoundFile(250, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 1, 463, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(1, ctx))
    v105 = M.level1_inf_sub_02BA((bp - 2), bp, 4020)
    -- 0FB4
    do
        return RET
    end
    -- 0FB5
    ::L0FB5::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0FD7
        end
    -- 0FBD
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 10, ctx))
    if ((((((RET) == (4)) and 1 or 0))) == 0) then
            goto L0FD1
        end
    -- 0FCB
    v106 = M.level1_inf_sub_00E2(1, 30, (bp - 4), bp, 4047)
    -- 0FCF
            goto L0FD6
    -- 0FD1
    ::L0FD1::
    v107 = M.level1_inf_sub_00E2(1, 29, (bp - 4), bp, 4053)
    -- 0FD5
    -- 0FD6
    ::L0FD6::
    do
        return RET
    end
    -- 0FD7
    ::L0FD7::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(117, 73, 129, 87, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(111, 84, 137, 115, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(137, 88, 146, 113, ctx))
    if ((((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1020
        end
    -- 0FFA
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(2, ctx))
    if ((((((RET) ~= (4)) and 1 or 0))) == 0) then
            goto L101D
        end
    -- 1002
    v108 = M.level1_inf_sub_0337(-1, 26, 216, 20, -1, 78, (bp - 8), bp, 4107)
    -- 100B
    if ((((((v108) ~= (0)) and 1 or 0))) == 0) then
            goto L101C
        end
    -- 1011
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(2, ctx))
    c8 = i16((RET) + (1))
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(2, i16((RET) + (1)), ctx))
    v109 = M.level1_inf_sub_011E((bp - 2), bp, 4124)
    -- 101C
    ::L101C::
            goto L1020
    -- 101D
    ::L101D::
    v110 = M.level1_inf_sub_039D((bp - 2), bp, 4127)
    -- 101F
    do
        return RET
    end
    -- 1020
    ::L1020::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(220, 82, 236, 89, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(210, 89, 238, 118, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(238, 89, 245, 99, ctx))
    if ((((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L106B
        end
    -- 1045
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(1, ctx))
    if ((((((RET) ~= (5)) and 1 or 0))) == 0) then
            goto L1068
        end
    -- 104D
    v111 = M.level1_inf_sub_0337(-1, 25, 218, 10, -1, 78, (bp - 8), bp, 4182)
    -- 1056
    if ((((((v111) ~= (0)) and 1 or 0))) == 0) then
            goto L1067
        end
    -- 105C
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(1, ctx))
    c8 = i16((RET) + (1))
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(1, i16((RET) + (1)), ctx))
    v112 = M.level1_inf_sub_011E((bp - 2), bp, 4199)
    -- 1067
    ::L1067::
            goto L106B
    -- 1068
    ::L1068::
    v113 = M.level1_inf_sub_039D((bp - 2), bp, 4202)
    -- 106A
    do
        return RET
    end
    -- 106B
    ::L106B::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(154, 64, 207, 91, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(166, 41, 192, 65, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(162, 90, 197, 119, ctx))
    c34 = ((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(146, 79, 154, 91, ctx))
    if ((((((c34) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L10A6
        end
    -- 109C
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v114 = M.level1_inf_sub_00E2(1, 27, (bp - 4), bp, 4260)
    -- 10A4
    do
        return RET
    end
    -- 10A6
    ::L10A6::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(248, 73, 287, 117, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L10EB
        end
    -- 10B3
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(0, ctx))
    if ((((((RET) ~= (5)) and 1 or 0))) == 0) then
            goto L10DB
        end
    -- 10BB
    v115 = M.level1_inf_sub_0337(-1, 24, 217, 5, -1, 78, (bp - 8), bp, 4292)
    -- 10C4
    if ((((((v115) ~= (0)) and 1 or 0))) == 0) then
            goto L10DA
        end
    -- 10CA
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(0, ctx))
    c8 = i16((RET) + (1))
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(0, i16((RET) + (1)), ctx))
    v116 = M.level1_inf_sub_011E((bp - 2), bp, 4309)
    -- 10D5
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 10DA
    ::L10DA::
            goto L10EB
    -- 10DB
    ::L10DB::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(257, 97, 283, 109, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L10EB
        end
    -- 10E8
    v117 = M.level1_inf_sub_039D((bp - 2), bp, 4330)
    -- 10EA
    do
        return RET
    end
    -- 10EB
    ::L10EB::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(240, 44, 280, 101, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 14, 140, 24, ctx))
    c10 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 24, 158, 86, ctx))
    if ((((((c10) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1118
        end
    -- 110E
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v118 = M.level1_inf_sub_00E2(1, 28, (bp - 4), bp, 4374)
    -- 1116
    do
        return RET
    end
    -- 1118
    ::L1118::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 429: the mask of the trigger 0x0040
function M.level1_inf_f429(bp, sb, ra)
    local v119, v120
    local ctx = {}
    -- 111E
    ctx = {}
    RET = i16(olol_testGameFlag(39, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1143
        end
    -- 1126
    ctx = {}
    RET = i16(olol_testGameFlag(108, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1136
        end
    -- 112E
    v119 = M.level1_inf_sub_02E8(-1, 44, 45, 109, (bp - 6), bp, 4404)
    -- 1134
            goto L1142
    -- 1136
    ::L1136::
    ctx = {}
    RET = i16(olol_giveTakeMoney(1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 46, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(108, 0, ctx))
    -- 1142
    ::L1142::
            goto L1145
    -- 1143
    ::L1143::
    v120 = M.level1_inf_sub_02CC((bp - 2), bp, 4421)
    -- 1145
    ::L1145::
    return RET
end

-- the function 201: the mask of the trigger 0x0040
function M.level1_inf_f201(bp, sb, ra)
    local v121
    local ctx = {}
    -- 1147
    v121 = M.level1_inf_sub_02E8(2, 49, 50, 90, (bp - 6), bp, 4429)
    -- 114D
    return RET
end

-- the function 264: the mask of the trigger 0x0040
function M.level1_inf_f264(bp, sb, ra)
    local v122
    local ctx = {}
    -- 1150
    v122 = M.level1_inf_sub_02E8(1, 51, 52, 91, (bp - 6), bp, 4438)
    -- 1156
    return RET
end

-- the function 237: the mask of the trigger 0x0040
function M.level1_inf_f237(bp, sb, ra)
    local v123
    local ctx = {}
    -- 1159
    v123 = M.level1_inf_sub_02E8(2, 49, 50, 92, (bp - 6), bp, 4447)
    -- 115F
    return RET
end

-- the function 334: the mask of the trigger 0x0040
function M.level1_inf_f334(bp, sb, ra)
    local v124
    local ctx = {}
    -- 1162
    v124 = M.level1_inf_sub_02E8(3, 51, 52, 93, (bp - 6), bp, 4456)
    -- 1168
    return RET
end

-- the function 327: the mask of the trigger 0x0040
function M.level1_inf_f327(bp, sb, ra)
    local v125
    local ctx = {}
    -- 116B
    v125 = M.level1_inf_sub_02E8(2, 49, 50, 94, (bp - 6), bp, 4465)
    -- 1171
    return RET
end

-- the function 390: the mask of the trigger 0x0040
function M.level1_inf_f390(bp, sb, ra)
    local v126
    local ctx = {}
    -- 1174
    v126 = M.level1_inf_sub_02E8(1, 51, 52, 95, (bp - 6), bp, 4474)
    -- 117A
    return RET
end

-- the function 424: the mask of the trigger 0x0040
function M.level1_inf_f424(bp, sb, ra)
    local v127
    local ctx = {}
    -- 117D
    v127 = M.level1_inf_sub_02E8(0, 49, 50, 96, (bp - 6), bp, 4483)
    -- 1183
    return RET
end

-- the function 555: the mask of the trigger 0x0040
function M.level1_inf_f555(bp, sb, ra)
    local v128
    local ctx = {}
    -- 1186
    v128 = M.level1_inf_sub_02E8(1, 51, 52, 97, (bp - 6), bp, 4492)
    -- 118C
    return RET
end

-- the function 527: the mask of the trigger 0x0040
function M.level1_inf_f527(bp, sb, ra)
    local v129
    local ctx = {}
    -- 118F
    v129 = M.level1_inf_sub_02E8(3, 49, 50, 98, (bp - 6), bp, 4501)
    -- 1195
    return RET
end

-- the function 238: the mask of the trigger 0x0040
function M.level1_inf_f238(bp, sb, ra)
    local v130
    local ctx = {}
    -- 1198
    v130 = M.level1_inf_sub_02E8(2, 59, 60, 99, (bp - 6), bp, 4510)
    -- 119E
    return RET
end

-- the function 302: the mask of the trigger 0x0040
function M.level1_inf_f302(bp, sb, ra)
    local v131
    local ctx = {}
    -- 11A1
    v131 = M.level1_inf_sub_02E8(0, 59, 60, 100, (bp - 6), bp, 4519)
    -- 11A7
    return RET
end

-- the function 300: the mask of the trigger 0x0040
function M.level1_inf_f300(bp, sb, ra)
    local v132
    local ctx = {}
    -- 11AA
    v132 = M.level1_inf_sub_02E8(2, 57, 58, 101, (bp - 6), bp, 4528)
    -- 11B0
    return RET
end

-- the function 459: the mask of the trigger 0x0040
function M.level1_inf_f459(bp, sb, ra)
    local v133
    local ctx = {}
    -- 11B3
    v133 = M.level1_inf_sub_02E8(1, 53, 54, 102, (bp - 6), bp, 4537)
    -- 11B9
    return RET
end

-- the function 329: the mask of the trigger 0x0040
function M.level1_inf_f329(bp, sb, ra)
    local v134
    local ctx = {}
    -- 11BC
    v134 = M.level1_inf_sub_02E8(1, 61, 62, 103, (bp - 6), bp, 4546)
    -- 11C2
    return RET
end

-- the function 202: the mask of the trigger 0x0040
function M.level1_inf_f202(bp, sb, ra)
    local v135
    local ctx = {}
    -- 11C5
    v135 = M.level1_inf_sub_02E8(2, 63, 64, 104, (bp - 6), bp, 4555)
    -- 11CB
    return RET
end

-- the function 431: the mask of the trigger 0x0040
function M.level1_inf_f431(bp, sb, ra)
    local v136
    local ctx = {}
    -- 11CE
    v136 = M.level1_inf_sub_02E8(3, 65, 66, 105, (bp - 6), bp, 4564)
    -- 11D4
    return RET
end

-- the function 492: the mask of the trigger 0x0040
function M.level1_inf_f492(bp, sb, ra)
    local v137
    local ctx = {}
    -- 11D7
    v137 = M.level1_inf_sub_02E8(2, 82, 83, 88, (bp - 6), bp, 4573)
    -- 11DD
    return RET
end

-- the function 494: the mask of the trigger 0x0040
function M.level1_inf_f494(bp, sb, ra)
    local v138
    local ctx = {}
    -- 11E0
    v138 = M.level1_inf_sub_02E8(2, 82, 83, 89, (bp - 6), bp, 4582)
    -- 11E6
    return RET
end

-- the function 395: the mask of the trigger 0x0040
function M.level1_inf_f395(bp, sb, ra)
    local v139
    local ctx = {}
    -- 11E9
    v139 = M.level1_inf_sub_031B(2, 69, (bp - 4), bp, 4589)
    -- 11ED
    return RET
end

-- the function 367: the mask of the trigger 0x0040
function M.level1_inf_f367(bp, sb, ra)
    local v140
    local ctx = {}
    -- 11F0
    v140 = M.level1_inf_sub_031B(2, 68, (bp - 4), bp, 4596)
    -- 11F4
    return RET
end

-- the function 495: the mask of the trigger 0x0040
function M.level1_inf_f495(bp, sb, ra)
    local v141
    local ctx = {}
    -- 11F7
    v141 = M.level1_inf_sub_031B(0, 67, (bp - 4), bp, 4603)
    -- 11FB
    return RET
end

-- the function 397: the mask of the trigger 0x0040
function M.level1_inf_f397(bp, sb, ra)
    local ctx = {}
    -- 11FE
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L1226
        end
    -- 1204
    ctx = {}
    RET = i16(olol_testGameFlag(107, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1216
        end
    -- 120C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 47, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(107, 1, ctx))
            goto L1226
    -- 1216
    ::L1216::
    ctx = {}
    RET = i16(olol_inflictDamage(0, 1, -32768, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_delay(10, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 48, ctx))
    -- 1226
    ::L1226::
    return RET
end

-- the function 394: the mask of the trigger 0x0040
function M.level1_inf_f394(bp, sb, ra)
    local v142
    local ctx = {}
    -- 1228
    v142 = M.level1_inf_sub_023A(361, 1, 185, (bp - 5), bp, 4655)
    -- 122F
    return RET
end

-- the function 393: the mask of the trigger 0x0040
function M.level1_inf_f393(bp, sb, ra)
    local c8
    local ctx = {}
    -- 1232
    ctx = {}
    RET = i16(olol_getWallType(393, 3, ctx))
    if ((((((RET) == (71)) and 1 or 0))) == 0) then
            goto L1258
        end
    -- 123C
    ctx = {}
    RET = i16(olol_setWallType(393, 3, 58, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(252, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(1, 33, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(1, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 74, ctx))
            goto L1272
    -- 1258
    ::L1258::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(189, 62, 209, 69, ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(193, 69, 206, 102, ctx))
    if ((((((c8) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1272
        end
    -- 126D
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 81, ctx))
    -- 1272
    ::L1272::
    return RET
end

-- the subroutine at 1273
function M.level1_inf_sub_1273(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(4723)
    local c145, p143, p146, v144
    local ctx = {}
    -- 1273
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(i16((6) + (a2)), ctx))
    F.l1 = i16(RET)
    p143 = F.l1
    if (((((F.l1) == 0) and 1 or 0)) == 0) then
            goto L1281
        end
    -- 127F
    F.l1 = i16(a3)
    p143 = F.l1
    -- 1281
    ::L1281::
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    ctx[1] = p143
    RET = i16(olol_playCharacterScriptChat(8, 0, p143, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 90, -1, -1, ctx))
    v144 = M.level1_inf_sub_0110((bp - 3), bp, 4754)
    -- 1292
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    F.l1 = i16(i16((p143) + (1)))
    p146 = F.l1
    if ((((((a4) < (F.l1)) and 1 or 0))) == 0) then
            goto L12A0
        end
    -- 129E
    c145 = F.l1
    F.l1 = i16(a3)
    p146 = F.l1
    -- 12A0
    ::L12A0::
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(i16((6) + (a2)), p146, ctx))
    return RET
end

-- the function 328: the mask of the trigger 0x0040
function M.level1_inf_f328(bp, sb, ra)
    local v147
    local ctx = {}
    -- 12A9
    ctx = {}
    RET = i16(olol_playSoundEffect(105, ctx))
    v147 = M.level1_inf_sub_1273(2, 0, 149, 152, (bp - 6), bp, 4788)
    -- 12B4
    return RET
end

-- the function 358: the mask of the trigger 0x0040
function M.level1_inf_f358(bp, sb, ra)
    local v148
    local ctx = {}
    -- 12B7
    ctx = {}
    RET = i16(olol_playSoundEffect(105, ctx))
    v148 = M.level1_inf_sub_1273(1, 1, 153, 158, (bp - 6), bp, 4802)
    -- 12C2
    return RET
end

-- the function 423: the mask of the trigger 0x0040
function M.level1_inf_f423(bp, sb, ra)
    local v149
    local ctx = {}
    -- 12C5
    ctx = {}
    RET = i16(olol_playSoundEffect(105, ctx))
    v149 = M.level1_inf_sub_1273(0, 2, 159, 162, (bp - 6), bp, 4816)
    -- 12D0
    return RET
end

-- the function 621: the mask of the trigger 0x0041
function M.level1_inf_f621(bp, sb, ra)
    local ctx = {}
    -- 12D3
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_checkMonsterTypeHostility(-1, ctx))
    if ((RET) == 0) then
            goto L12EA
        end
    -- 12DE
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 589, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 80, ctx))
    do
        return RET
    end
    -- 12EA
    ::L12EA::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L130F
        end
    -- 12F0
    ctx = {}
    RET = i16(olol_initAnimStruct(34, 0, i16((112) + (65)), 23, 0, i16((32) | (8)), ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(109, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 12, 5, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(2, 106, 2, ctx))
            goto L131F
    -- 130F
    ::L130F::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 589, ctx))
    -- 131F
    ::L131F::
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
    { name = "level1_inf_main", kind = "main", index = -1, formals = 2, frame = 3 },
    { name = "level1_inf_sub_000D", kind = "subroutine", index = 13, formals = 0, frame = 3 },
    { name = "level1_inf_sub_006E", kind = "subroutine", index = 110, formals = 2, frame = 3 },
    { name = "level1_inf_sub_00E2", kind = "subroutine", index = 226, formals = 2, frame = 3 },
    { name = "level1_inf_sub_0101", kind = "subroutine", index = 257, formals = 0, frame = 3 },
    { name = "level1_inf_sub_0110", kind = "subroutine", index = 272, formals = 0, frame = 3 },
    { name = "level1_inf_sub_011E", kind = "subroutine", index = 286, formals = 0, frame = 3 },
    { name = "level1_inf_sub_023A", kind = "subroutine", index = 570, formals = 3, frame = 3 },
    { name = "level1_inf_sub_0279", kind = "subroutine", index = 633, formals = 6, frame = 3 },
    { name = "level1_inf_sub_02BA", kind = "subroutine", index = 698, formals = 0, frame = 3 },
    { name = "level1_inf_sub_02CC", kind = "subroutine", index = 716, formals = 0, frame = 3 },
    { name = "level1_inf_sub_02E8", kind = "subroutine", index = 744, formals = 4, frame = 3 },
    { name = "level1_inf_sub_031B", kind = "subroutine", index = 795, formals = 2, frame = 3 },
    { name = "level1_inf_sub_0337", kind = "subroutine", index = 823, formals = 6, frame = 3 },
    { name = "level1_inf_sub_039D", kind = "subroutine", index = 925, formals = 0, frame = 3 },
    { name = "level1_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level1_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level1_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level1_inf_f557", kind = "function", index = 557, formals = 0, frame = 3 },
    { name = "level1_inf_f526", kind = "function", index = 526, formals = 0, frame = 3 },
    { name = "level1_inf_f269", kind = "function", index = 269, formals = 0, frame = 3 },
    { name = "level1_inf_f270", kind = "function", index = 270, formals = 0, frame = 3 },
    { name = "level1_inf_f272", kind = "function", index = 272, formals = 0, frame = 3 },
    { name = "level1_inf_f273", kind = "function", index = 273, formals = 0, frame = 3 },
    { name = "level1_inf_f274", kind = "function", index = 274, formals = 0, frame = 3 },
    { name = "level1_inf_f426", kind = "function", index = 426, formals = 0, frame = 3 },
    { name = "level1_inf_f425", kind = "function", index = 425, formals = 0, frame = 3 },
    { name = "level1_inf_f400", kind = "function", index = 400, formals = 0, frame = 3 },
    { name = "level1_inf_f401", kind = "function", index = 401, formals = 0, frame = 3 },
    { name = "level1_inf_f464", kind = "function", index = 464, formals = 0, frame = 3 },
    { name = "level1_inf_f465", kind = "function", index = 465, formals = 0, frame = 3 },
    { name = "level1_inf_f429", kind = "function", index = 429, formals = 0, frame = 3 },
    { name = "level1_inf_f201", kind = "function", index = 201, formals = 0, frame = 3 },
    { name = "level1_inf_f264", kind = "function", index = 264, formals = 0, frame = 3 },
    { name = "level1_inf_f237", kind = "function", index = 237, formals = 0, frame = 3 },
    { name = "level1_inf_f334", kind = "function", index = 334, formals = 0, frame = 3 },
    { name = "level1_inf_f327", kind = "function", index = 327, formals = 0, frame = 3 },
    { name = "level1_inf_f390", kind = "function", index = 390, formals = 0, frame = 3 },
    { name = "level1_inf_f424", kind = "function", index = 424, formals = 0, frame = 3 },
    { name = "level1_inf_f555", kind = "function", index = 555, formals = 0, frame = 3 },
    { name = "level1_inf_f527", kind = "function", index = 527, formals = 0, frame = 3 },
    { name = "level1_inf_f238", kind = "function", index = 238, formals = 0, frame = 3 },
    { name = "level1_inf_f302", kind = "function", index = 302, formals = 0, frame = 3 },
    { name = "level1_inf_f300", kind = "function", index = 300, formals = 0, frame = 3 },
    { name = "level1_inf_f459", kind = "function", index = 459, formals = 0, frame = 3 },
    { name = "level1_inf_f329", kind = "function", index = 329, formals = 0, frame = 3 },
    { name = "level1_inf_f202", kind = "function", index = 202, formals = 0, frame = 3 },
    { name = "level1_inf_f431", kind = "function", index = 431, formals = 0, frame = 3 },
    { name = "level1_inf_f492", kind = "function", index = 492, formals = 0, frame = 3 },
    { name = "level1_inf_f494", kind = "function", index = 494, formals = 0, frame = 3 },
    { name = "level1_inf_f395", kind = "function", index = 395, formals = 0, frame = 3 },
    { name = "level1_inf_f367", kind = "function", index = 367, formals = 0, frame = 3 },
    { name = "level1_inf_f495", kind = "function", index = 495, formals = 0, frame = 3 },
    { name = "level1_inf_f397", kind = "function", index = 397, formals = 0, frame = 3 },
    { name = "level1_inf_f394", kind = "function", index = 394, formals = 0, frame = 3 },
    { name = "level1_inf_f393", kind = "function", index = 393, formals = 0, frame = 3 },
    { name = "level1_inf_sub_1273", kind = "subroutine", index = 4723, formals = 4, frame = 3 },
    { name = "level1_inf_f328", kind = "function", index = 328, formals = 0, frame = 3 },
    { name = "level1_inf_f358", kind = "function", index = 358, formals = 0, frame = 3 },
    { name = "level1_inf_f423", kind = "function", index = 423, formals = 0, frame = 3 },
    { name = "level1_inf_f621", kind = "function", index = 621, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "GUARD6",
    "GUARD",
    "GUARD1",
    "GUARD2",
    "CLEANGD",
    "KING1",
    "CONFRONT.CPS",
    "CONFRONT",
    "TALAMSCA.CPS",
    "TALAMSCA",
    "DAWN1",
    "WILL1",
    "SPELLBKE",
    "SPELLBKF",
    "SPELLBKG",
    "NATE4",
    "GERIM4",
    "PAUL1",
    "DRGERIM",
    "GERIM.CPS",
    "GERIM1",
    "GERIM2",
    "GERIM3",
    "DRVICTOR",
    "VICTOR.CPS",
    "VICTOR1",
    "VICTOR2",
    "VICTOR3",
    "DRNATHAN",
    "Nathnial.CPS",
    "NATE1",
    "NATE2",
    "NATE3",
    "AUTOMAP",
    "PORTCLLS",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [1026] = 65535,
    [557] = 18,
    [526] = 2,
    [269] = 2,
    [270] = 18,
    [272] = 2,
    [273] = 65,
    [274] = 64,
    [426] = 65,
    [425] = 64,
    [400] = 65,
    [401] = 64,
    [464] = 65,
    [465] = 64,
    [429] = 64,
    [201] = 64,
    [264] = 64,
    [237] = 64,
    [334] = 64,
    [327] = 64,
    [390] = 64,
    [424] = 64,
    [555] = 64,
    [527] = 64,
    [238] = 64,
    [302] = 64,
    [300] = 64,
    [459] = 64,
    [329] = 64,
    [202] = 64,
    [431] = 64,
    [492] = 64,
    [494] = 64,
    [395] = 64,
    [367] = 64,
    [495] = 64,
    [397] = 64,
    [394] = 64,
    [393] = 64,
    [328] = 64,
    [358] = 64,
    [423] = 64,
    [621] = 65,
}

return M
