-- Lands of Lore: the script LEVEL4.INF (the pack L04.PAK)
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
function M.level4_inf_main(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    return RET
end

-- the subroutine at 000C
function M.level4_inf_sub_000C(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(12)
    local c1, c2, c3
    local ctx = {}
    -- 000C
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L0019
        end
    -- 0015
    RET = i16(0)
    do
        return RET
    end
    -- 0019
    ::L0019::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c1 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0136
        end
    -- 0025
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c1) == (72)) and 1 or 0))) ~= 0) or ((((((c1) == (73)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00ED
        end
    -- 0037
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L0083
        end
    -- 003D
    if ((a4) == 0) then
            goto L0076
        end
    -- 0040
    c2 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0062
        end
    -- 0049
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c1) == (72)) and 1 or 0))) == 0) then
            goto L0057
        end
    -- 0051
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 60, ctx))
            goto L005C
    -- 0057
    ::L0057::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 79, ctx))
    -- 005C
    ::L005C::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0071
    -- 0062
    ::L0062::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c2
    ctx[5] = c1
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0071
    ::L0071::
    RET = i16(0)
    do
        return RET
    end
    -- 0076
    ::L0076::
    c2 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0083
    ::L0083::
    if ((((((((((F.l2) == (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00A9
        end
    -- 008C
    c2 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c1) == (72)) and 1 or 0))) == 0) then
            goto L009B
        end
    -- 0095
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 60, ctx))
            goto L00A0
    -- 009B
    ::L009B::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 79, ctx))
    -- 00A0
    ::L00A0::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 00A9
    ::L00A9::
    c2 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L00BD
        end
    -- 00B3
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 00BD
    ::L00BD::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c1) == (72)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00D8
        end
    -- 00CD
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L00DE
    -- 00D8
    ::L00D8::
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    -- 00DE
    ::L00DE::
    if ((((((0) < (c2)) and 1 or 0))) == 0) then
            goto L00E8
        end
    -- 00E3
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 00E8
    ::L00E8::
    RET = i16(0)
    do
        return RET
    end
    -- 00ED
    ::L00ED::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L00FC
        end
    -- 00F2
    c2 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c1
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
    -- 00FC
    ::L00FC::
    c2 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L011D
        end
    -- 0107
    if ((((((c1) == (60)) and 1 or 0))) == 0) then
            goto L0113
        end
    -- 010C
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L0119
    -- 0113
    ::L0113::
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 0119
    ::L0119::
    RET = i16(0)
    do
        return RET
    end
    -- 011D
    ::L011D::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L012A
        end
    -- 0124
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L0131
    -- 012A
    ::L012A::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 0131
    ::L0131::
    RET = i16(R[7])
    do
        return RET
    end
    -- 0136
    ::L0136::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L01A6
        end
    -- 013C
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L01A6
        end
    -- 0145
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L017C
        end
    -- 0152
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    if ((((((c1) == (72)) and 1 or 0))) == 0) then
            goto L0171
        end
    -- 015B
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L016B
        end
    -- 0160
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 79, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0170
    -- 016B
    ::L016B::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 73, ctx))
    -- 0170
    ::L0170::
            goto L017B
    -- 0171
    ::L0171::
    if ((((((c1) == (60)) and 1 or 0))) == 0) then
            goto L017B
        end
    -- 0176
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 79, ctx))
    -- 017B
    ::L017B::
            goto L0188
    -- 017C
    ::L017C::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 0188
    ::L0188::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c3 = ((((RET) ~= (72)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L01A3
        end
    -- 0199
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L01A6
    -- 01A3
    ::L01A3::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 01A6
    ::L01A6::
    RET = i16(0)
    return RET
end

-- the subroutine at 01AC
function M.level4_inf_sub_01AC(bp, sb, ra)
    local F = M.frame(428)
    local c5, p9, v4, v6, v7, v8
    local ctx = {}
    -- 01AC
    v4 = M.level4_inf_sub_000C(9, 2, 166, 1, 10, 1, 1, 3, 992, 547, (bp - 13), bp, 444)
    -- 01BC
    R[7] = i16(v4)
    p9 = (F.l1 or 0)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0201
        end
    -- 01C4
    ctx = {}
    RET = i16(olol_testGameFlag(254, ctx))
    if ((RET) == 0) then
            goto L01D6
        end
    -- 01CB
    R[7] = i16(i16((R[7]) + (1)))
    ctx = {}
    RET = i16(olol_setWallType(992, 0, R[7], ctx))
    p9 = (F.l1 or 0)
            goto L0201
    -- 01D6
    ::L01D6::
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 0, 50, ctx))
    ctx = {}
    RET = i16(olol_getLanguage(ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (0)) and 1 or 0))) == 0) then
            goto L01E8
        end
    -- 01E3
    c5 = F.l1
    v6 = M.level4_inf_main(0, 0, (bp - 5), bp, 487)
    -- 01E7
    -- 01E8
    ::L01E8::
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L01F2
        end
    -- 01ED
    c5 = F.l1
    v7 = M.level4_inf_main(0, 1, (bp - 5), bp, 497)
    -- 01F1
    -- 01F2
    ::L01F2::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L01FC
        end
    -- 01F7
    c5 = F.l1
    v8 = M.level4_inf_main(0, 2, (bp - 5), bp, 507)
    -- 01FB
    -- 01FC
    ::L01FC::
    c5 = F.l1
    ctx = {}
    RET = i16(olol_setGameFlag(254, 1, ctx))
    p9 = c5
    -- 0201
    ::L0201::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0211
        end
    -- 0206
    ctx = {}
    ctx[1] = p9
    RET = i16(olol_playCharacterScriptChat(0, 0, 40, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(200, ctx))
    do
        return RET
    end
    -- 0211
    ::L0211::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L021B
        end
    -- 0216
    ctx = {}
    RET = i16(olol_createHandItem(102, 0, 0, ctx))
    -- 021B
    ::L021B::
    return RET
end

-- the subroutine at 021D
function M.level4_inf_sub_021D(bp, sb, ra)
    local ctx = {}
    -- 021D
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    return RET
end

-- the subroutine at 0223
function M.level4_inf_sub_0223(bp, sb, ra)
    local ctx = {}
    -- 0223
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    return RET
end

-- the subroutine at 0228
function M.level4_inf_sub_0228(bp, sb, ra)
    local ctx = {}
    -- 0228
    R[7] = i16(0)
    -- 022A
    ::L022A::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0234
        end
    -- 022F
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L022A
    -- 0234
    ::L0234::
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    return RET
end

-- the subroutine at 0236
function M.level4_inf_sub_0236(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0236
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (i16((a1) ~ (2)))) and 1 or 0))) == 0) then
            goto L0243
        end
    -- 023E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, a2, ctx))
    -- 0243
    ::L0243::
    return RET
end

-- the subroutine at 0244
function M.level4_inf_sub_0244(bp, sb, ra)
    local v10, v11, v12, v13
    local ctx = {}
    -- 0244
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(2, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L026B
        end
    -- 024C
    v10 = M.level4_inf_sub_021D((bp - 2), bp, 590)
    -- 024E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 34, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 45, -1, -1, ctx))
    v11 = M.level4_inf_sub_0228((bp - 2), bp, 603)
    -- 025B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(2, 1, 35, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 45, -1, -1, ctx))
    v12 = M.level4_inf_sub_0228((bp - 2), bp, 616)
    -- 0268
    v13 = M.level4_inf_sub_0223((bp - 2), bp, 618)
    -- 026A
            goto L0270
    -- 026B
    ::L026B::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 34, ctx))
    -- 0270
    ::L0270::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level4_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 0272
    ctx = {}
    RET = i16(olol_setScriptTimer(0, 15, ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(269, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level4_inf_f1025(bp, sb, ra)
    local ctx = {}
    -- 027C
    ctx = {}
    RET = i16(olol_updateBlockAnimations(97, 2, 59, 78, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(164, 2, 59, 78, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(104, 2, 59, 78, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(170, 2, 59, 78, ctx))
    return RET
end

-- the function 199: the mask of the trigger 0x0083
function M.level4_inf_f199(bp, sb, ra)
    local ctx = {}
    -- 0298
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L02A9
        end
    -- 029E
    ctx = {}
    RET = i16(olol_moveBlockObjects(199, 804, 3, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 02A9
    ::L02A9::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (2)) and 1 or 0))) == 0) then
            goto L02C5
        end
    -- 02AF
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
    RET = i16(olol_setGlobalVar(0, 0, 167, ctx))
            goto L02E7
    -- 02C5
    ::L02C5::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L02D6
        end
    -- 02CA
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(3, 804, 2, ctx))
            goto L02E7
    -- 02D6
    ::L02D6::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L02E7
        end
    -- 02DB
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L02E6
        end
    -- 02E1
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 02E6
    ::L02E6::
    do
        return RET
    end
    -- 02E7
    ::L02E7::
    return RET
end

-- the function 74: the mask of the trigger 0x0040
function M.level4_inf_f74(bp, sb, ra)
    local ctx = {}
    -- 02E9
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(74, -1, 0, ctx))
    return RET
end

-- the function 75: the mask of the trigger 0x0012
function M.level4_inf_f75(bp, sb, ra)
    local c3
    local ctx = {}
    -- 02F3
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c3 = ((((RET) == (3)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(115, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L031A
        end
    -- 0300
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(2, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0311
        end
    -- 030B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(2, 0, 11, ctx))
            goto L0316
    -- 0311
    ::L0311::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 12, ctx))
    -- 0316
    ::L0316::
    ctx = {}
    RET = i16(olol_setGameFlag(115, 1, ctx))
    -- 031A
    ::L031A::
    return RET
end

-- the function 9: the mask of the trigger 0x0040
function M.level4_inf_f9(bp, sb, ra)
    local v14
    local ctx = {}
    -- 031C
    v14 = M.level4_inf_sub_01AC((bp - 2), bp, 798)
    -- 031E
    return RET
end

-- the function 41: the mask of the trigger 0x0452
function M.level4_inf_f41(bp, sb, ra)
    local c3, v15
    local ctx = {}
    -- 0320
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0329
        end
    -- 0326
    v15 = M.level4_inf_sub_01AC((bp - 2), bp, 808)
    -- 0328
    do
        return RET
    end
    -- 0329
    ::L0329::
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0334
        end
    -- 032E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 29, ctx))
    do
        return RET
    end
    -- 0334
    ::L0334::
    ctx = {}
    RET = i16(olol_testGameFlag(29, ctx))
    c3 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c3) ~= 0) and ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0350
        end
    -- 0341
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 73, ctx))
    -- 0350
    ::L0350::
    return RET
end

-- the function 73: the mask of the trigger 0x4001
function M.level4_inf_f73(bp, sb, ra)
    local c3, v16, v17, v18, v19
    local ctx = {}
    -- 0352
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c3 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(29, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03EE
        end
    -- 035F
    ctx = {}
    RET = i16(olol_setGameFlag(29, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(39, 1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(270, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(3, 2, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(270, ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(0, ctx))
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(2, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L03C5
        end
    -- 038F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(2, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 45, -1, -1, ctx))
    v16 = M.level4_inf_sub_0228((bp - 2), bp, 924)
    -- 039C
    ctx = {}
    RET = i16(olol_loadTimScript(0, 4, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(i16((2) | (112)), 1, 5, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 45, -1, -1, ctx))
    v17 = M.level4_inf_sub_0228((bp - 2), bp, 951)
    -- 03B7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 6, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 45, -1, -1, ctx))
    v18 = M.level4_inf_sub_0228((bp - 2), bp, 964)
    -- 03C4
            goto L03DE
    -- 03C5
    ::L03C5::
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 1, 7, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 45, -1, -1, ctx))
    v19 = M.level4_inf_sub_0228((bp - 2), bp, 979)
    -- 03D3
    ctx = {}
    RET = i16(olol_loadTimScript(0, 5, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    -- 03DE
    ::L03DE::
    ctx = {}
    RET = i16(olol_loadSoundFile(269, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(269, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 03EE
    ::L03EE::
    return RET
end

-- the function 76: the mask of the trigger 0x0016
function M.level4_inf_f76(bp, sb, ra)
    local c23, c26, c27, c28, c3, v20, v21, v22, v24, v25
    local ctx = {}
    -- 03F0
    if ((((((((((R[0]) == (4)) and 1 or 0))) ~= 0) and ((((((R[6]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03FA
        end
    -- 03F9
    do
        return RET
    end
    -- 03FA
    ::L03FA::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((R[0]) == (16)) and 1 or 0))) ~= 0) and ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0405
        end
    -- 0404
    do
        return RET
    end
    -- 0405
    ::L0405::
    ctx = {}
    RET = i16(olol_testGameFlag(116, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L04F0
        end
    -- 040D
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04CC
        end
    -- 041B
    ctx = {}
    RET = i16(olol_checkMonsterTypeHostility(2, ctx))
    if ((RET) == 0) then
            goto L0426
        end
    -- 0421
    ctx = {}
    RET = i16(olol_setGameFlag(116, 1, ctx))
    do
        return RET
    end
    -- 0426
    ::L0426::
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(13, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(3, 14, 15, 16, ctx))
    R[7] = i16(0)
    -- 0437
    ::L0437::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0441
        end
    -- 043C
    ctx = {}
    RET = i16(olol_update(ctx))
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
            goto L0437
    -- 0441
    ::L0441::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0453
        end
    -- 0446
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(0, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_delay(15, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    do
        return RET
    end
    -- 0453
    ::L0453::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0468
        end
    -- 0458
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 17, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 45, -1, -1, ctx))
    v20 = M.level4_inf_sub_0228((bp - 2), bp, 1125)
    -- 0465
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(0, ctx))
    -- 0468
    ::L0468::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L04CC
        end
    -- 046D
    ctx = {}
    ctx[1] = 25
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L04B1
        end
    -- 0476
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 49, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 46, -1, -1, ctx))
    v21 = M.level4_inf_sub_0228((bp - 2), bp, 1155)
    -- 0483
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(19, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 45, -1, -1, ctx))
    v22 = M.level4_inf_sub_0228((bp - 2), bp, 1166)
    -- 048E
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(12, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_suspendMonster(RET, ctx))
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(10, ctx))
    c23 = RET
    ctx = {}
    RET = i16(olol_suspendMonster(RET, ctx))
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(11, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L04A8
        end
    -- 04A2
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(11, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_suspendMonster(RET, ctx))
    -- 04A8
    ::L04A8::
    ctx = {}
    RET = i16(olol_setGameFlag(116, 1, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(0, ctx))
    do
        return RET
    end
    -- 04B1
    ::L04B1::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 18, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 46, -1, -1, ctx))
    v24 = M.level4_inf_sub_0228((bp - 2), bp, 1214)
    -- 04BE
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(20, ctx))
    -- 04C1
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 45, -1, -1, ctx))
    v25 = M.level4_inf_sub_0228((bp - 2), bp, 1225)
    -- 04C9
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(0, ctx))
    -- 04CC
    ::L04CC::
    ctx = {}
    RET = i16(olol_setGameFlag(116, 1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(12, ctx))
    c26 = RET
    ctx = {}
    RET = i16(olol_changeMonsterStat(RET, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(10, ctx))
    c27 = RET
    ctx = {}
    RET = i16(olol_changeMonsterStat(RET, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(11, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L04F0
        end
    -- 04E8
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(11, ctx))
    c28 = RET
    ctx = {}
    RET = i16(olol_changeMonsterStat(RET, 0, 7, ctx))
    -- 04F0
    ::L04F0::
    return RET
end

-- the function 259: the mask of the trigger 0x0040
function M.level4_inf_f259(bp, sb, ra)
    local ctx = {}
    -- 04F2
    ctx = {}
    RET = i16(olol_getWallType(259, 0, ctx))
    if ((((((RET) == (75)) and 1 or 0))) == 0) then
            goto L0503
        end
    -- 04FC
    ctx = {}
    RET = i16(olol_setWallType(260, 0, 64, ctx))
            goto L0509
    -- 0503
    ::L0503::
    ctx = {}
    RET = i16(olol_setWallType(260, 0, 61, ctx))
    -- 0509
    ::L0509::
    return RET
end

-- the function 6: the mask of the trigger 0x0040
function M.level4_inf_f6(bp, sb, ra)
    local ctx = {}
    -- 050B
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(174, 60, 230, 95, ctx))
    if ((RET) == 0) then
            goto L053D
        end
    -- 0516
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(9, ctx))
    R[7] = i16(RET)
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, i16((22) + (R[7])), ctx))
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L052D
        end
    -- 0527
    ctx = {}
    RET = i16(olol_createHandItem(240, 0, 0, ctx))
    -- 052D
    ::L052D::
    R[7] = i16(i16((R[7]) + (1)))
    if ((((((2) < (R[7])) and 1 or 0))) == 0) then
            goto L0538
        end
    -- 0536
    R[7] = i16(2)
    -- 0538
    ::L0538::
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(9, R[7], ctx))
    do
        return RET
    end
    -- 053D
    ::L053D::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(153, 36, 247, 103, ctx))
    if ((RET) == 0) then
            goto L054D
        end
    -- 0548
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 21, ctx))
    -- 054D
    ::L054D::
    return RET
end

-- the function 64: the mask of the trigger 0x0040
function M.level4_inf_f64(bp, sb, ra)
    local ctx = {}
    -- 054F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 26, ctx))
    return RET
end

-- the function 257: the mask of the trigger 0x0040
function M.level4_inf_f257(bp, sb, ra)
    local ctx = {}
    -- 0556
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 26, ctx))
    return RET
end

-- the function 12: the mask of the trigger 0x0040
function M.level4_inf_f12(bp, sb, ra)
    local ctx = {}
    -- 055D
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 26, ctx))
    return RET
end

-- the function 267: the mask of the trigger 0x0040
function M.level4_inf_f267(bp, sb, ra)
    local ctx = {}
    -- 0564
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 26, ctx))
    return RET
end

-- the function 141: the mask of the trigger 0x0040
function M.level4_inf_f141(bp, sb, ra)
    local ctx = {}
    -- 056B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 26, ctx))
    return RET
end

-- the function 33: the mask of the trigger 0x0040
function M.level4_inf_f33(bp, sb, ra)
    local ctx = {}
    -- 0572
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 29, ctx))
    return RET
end

-- the function 195: the mask of the trigger 0x0040
function M.level4_inf_f195(bp, sb, ra)
    local ctx = {}
    -- 0579
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 29, ctx))
    return RET
end

-- the function 132: the mask of the trigger 0x0040
function M.level4_inf_f132(bp, sb, ra)
    local ctx = {}
    -- 0580
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 29, ctx))
    return RET
end

-- the function 69: the mask of the trigger 0x0040
function M.level4_inf_f69(bp, sb, ra)
    local ctx = {}
    -- 0587
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 29, ctx))
    return RET
end

-- the function 43: the mask of the trigger 0x0040
function M.level4_inf_f43(bp, sb, ra)
    local ctx = {}
    -- 058E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 29, ctx))
    return RET
end

-- the function 139: the mask of the trigger 0x0040
function M.level4_inf_f139(bp, sb, ra)
    local ctx = {}
    -- 0595
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 29, ctx))
    return RET
end

-- the function 44: the mask of the trigger 0x0040
function M.level4_inf_f44(bp, sb, ra)
    local ctx = {}
    -- 059C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 29, ctx))
    return RET
end

-- the function 2: the mask of the trigger 0x0040
function M.level4_inf_f2(bp, sb, ra)
    local ctx = {}
    -- 05A3
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 32, ctx))
    return RET
end

-- the function 162: the mask of the trigger 0x0040
function M.level4_inf_f162(bp, sb, ra)
    local v29
    local ctx = {}
    -- 05AA
    v29 = M.level4_inf_sub_0236(3, 38, (bp - 4), bp, 1454)
    -- 05AE
    return RET
end

-- the function 165: the mask of the trigger 0x0040
function M.level4_inf_f165(bp, sb, ra)
    local ctx = {}
    -- 05B1
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 37, ctx))
    return RET
end

-- the function 104: the mask of the trigger 0x0040
function M.level4_inf_f104(bp, sb, ra)
    local v30
    local ctx = {}
    -- 05B8
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05C0
        end
    -- 05BE
    v30 = M.level4_inf_sub_0244((bp - 2), bp, 1472)
    -- 05C0
    ::L05C0::
    return RET
end

-- the function 67: the mask of the trigger 0x0040
function M.level4_inf_f67(bp, sb, ra)
    local v31, v32
    local ctx = {}
    -- 05C2
    v31 = M.level4_inf_sub_0236(3, 37, (bp - 4), bp, 1478)
    -- 05C6
    v32 = M.level4_inf_sub_0236(1, 39, (bp - 4), bp, 1483)
    -- 05CB
    return RET
end

-- the function 1: the mask of the trigger 0x0040
function M.level4_inf_f1(bp, sb, ra)
    local ctx = {}
    -- 05CE
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 33, ctx))
    return RET
end

-- the function 163: the mask of the trigger 0x0040
function M.level4_inf_f163(bp, sb, ra)
    local v33
    local ctx = {}
    -- 05D5
    v33 = M.level4_inf_sub_0236(0, 33, (bp - 4), bp, 1497)
    -- 05D9
    return RET
end

-- the function 101: the mask of the trigger 0x0040
function M.level4_inf_f101(bp, sb, ra)
    local v34
    local ctx = {}
    -- 05DC
    v34 = M.level4_inf_sub_0236(0, 33, (bp - 4), bp, 1504)
    -- 05E0
    return RET
end

-- the function 11: the mask of the trigger 0x0040
function M.level4_inf_f11(bp, sb, ra)
    local ctx = {}
    -- 05E3
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 33, ctx))
    return RET
end

-- the function 237: the mask of the trigger 0x0040
function M.level4_inf_f237(bp, sb, ra)
    local ctx = {}
    -- 05EA
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 33, ctx))
    return RET
end

-- the function 197: the mask of the trigger 0x0040
function M.level4_inf_f197(bp, sb, ra)
    local ctx = {}
    -- 05F1
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 39, ctx))
    return RET
end

-- the function 169: the mask of the trigger 0x0040
function M.level4_inf_f169(bp, sb, ra)
    local ctx = {}
    -- 05F8
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 39, ctx))
    return RET
end

-- the function 205: the mask of the trigger 0x0040
function M.level4_inf_f205(bp, sb, ra)
    local ctx = {}
    -- 05FF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 39, ctx))
    return RET
end

-- the function 233: the mask of the trigger 0x0040
function M.level4_inf_f233(bp, sb, ra)
    local ctx = {}
    -- 0606
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 31, ctx))
    return RET
end

-- the function 128: the mask of the trigger 0x0040
function M.level4_inf_f128(bp, sb, ra)
    local ctx = {}
    -- 060D
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 28, ctx))
    return RET
end

-- the function 5: the mask of the trigger 0x0040
function M.level4_inf_f5(bp, sb, ra)
    local ctx = {}
    -- 0614
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 36, ctx))
    return RET
end

-- the function 72: the mask of the trigger 0x0040
function M.level4_inf_f72(bp, sb, ra)
    local v35
    local ctx = {}
    -- 061B
    v35 = M.level4_inf_sub_0236(3, 36, (bp - 4), bp, 1567)
    -- 061F
    return RET
end

-- the function 224: the mask of the trigger 0x0040
function M.level4_inf_f224(bp, sb, ra)
    local v36, v37
    local ctx = {}
    -- 0622
    v36 = M.level4_inf_sub_0236(1, 33, (bp - 4), bp, 1574)
    -- 0626
    v37 = M.level4_inf_sub_0236(3, 28, (bp - 4), bp, 1579)
    -- 062B
    return RET
end

-- the function 164: the mask of the trigger 0x0040
function M.level4_inf_f164(bp, sb, ra)
    local v38
    local ctx = {}
    -- 062E
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L063A
        end
    -- 0634
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 33, ctx))
    do
        return RET
    end
    -- 063A
    ::L063A::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0642
        end
    -- 0640
    v38 = M.level4_inf_sub_0244((bp - 2), bp, 1602)
    -- 0642
    ::L0642::
    return RET
end

-- the function 170: the mask of the trigger 0x0040
function M.level4_inf_f170(bp, sb, ra)
    local v39
    local ctx = {}
    -- 0644
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0650
        end
    -- 064A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 33, ctx))
    do
        return RET
    end
    -- 0650
    ::L0650::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0658
        end
    -- 0656
    v39 = M.level4_inf_sub_0244((bp - 2), bp, 1624)
    -- 0658
    ::L0658::
    return RET
end

-- the function 97: the mask of the trigger 0x0040
function M.level4_inf_f97(bp, sb, ra)
    local v40
    local ctx = {}
    -- 065A
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0666
        end
    -- 0660
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 39, ctx))
    do
        return RET
    end
    -- 0666
    ::L0666::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L066E
        end
    -- 066C
    v40 = M.level4_inf_sub_0244((bp - 2), bp, 1646)
    -- 066E
    ::L066E::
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
    { name = "level4_inf_main", kind = "main", index = -1, formals = 2, frame = 3 },
    { name = "level4_inf_sub_000C", kind = "subroutine", index = 12, formals = 10, frame = 3 },
    { name = "level4_inf_sub_01AC", kind = "subroutine", index = 428, formals = 0, frame = 3 },
    { name = "level4_inf_sub_021D", kind = "subroutine", index = 541, formals = 0, frame = 3 },
    { name = "level4_inf_sub_0223", kind = "subroutine", index = 547, formals = 0, frame = 3 },
    { name = "level4_inf_sub_0228", kind = "subroutine", index = 552, formals = 0, frame = 3 },
    { name = "level4_inf_sub_0236", kind = "subroutine", index = 566, formals = 2, frame = 3 },
    { name = "level4_inf_sub_0244", kind = "subroutine", index = 580, formals = 0, frame = 3 },
    { name = "level4_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level4_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level4_inf_f199", kind = "function", index = 199, formals = 0, frame = 3 },
    { name = "level4_inf_f74", kind = "function", index = 74, formals = 0, frame = 3 },
    { name = "level4_inf_f75", kind = "function", index = 75, formals = 0, frame = 3 },
    { name = "level4_inf_f9", kind = "function", index = 9, formals = 0, frame = 3 },
    { name = "level4_inf_f41", kind = "function", index = 41, formals = 0, frame = 3 },
    { name = "level4_inf_f73", kind = "function", index = 73, formals = 0, frame = 3 },
    { name = "level4_inf_f76", kind = "function", index = 76, formals = 0, frame = 3 },
    { name = "level4_inf_f259", kind = "function", index = 259, formals = 0, frame = 3 },
    { name = "level4_inf_f6", kind = "function", index = 6, formals = 0, frame = 3 },
    { name = "level4_inf_f64", kind = "function", index = 64, formals = 0, frame = 3 },
    { name = "level4_inf_f257", kind = "function", index = 257, formals = 0, frame = 3 },
    { name = "level4_inf_f12", kind = "function", index = 12, formals = 0, frame = 3 },
    { name = "level4_inf_f267", kind = "function", index = 267, formals = 0, frame = 3 },
    { name = "level4_inf_f141", kind = "function", index = 141, formals = 0, frame = 3 },
    { name = "level4_inf_f33", kind = "function", index = 33, formals = 0, frame = 3 },
    { name = "level4_inf_f195", kind = "function", index = 195, formals = 0, frame = 3 },
    { name = "level4_inf_f132", kind = "function", index = 132, formals = 0, frame = 3 },
    { name = "level4_inf_f69", kind = "function", index = 69, formals = 0, frame = 3 },
    { name = "level4_inf_f43", kind = "function", index = 43, formals = 0, frame = 3 },
    { name = "level4_inf_f139", kind = "function", index = 139, formals = 0, frame = 3 },
    { name = "level4_inf_f44", kind = "function", index = 44, formals = 0, frame = 3 },
    { name = "level4_inf_f2", kind = "function", index = 2, formals = 0, frame = 3 },
    { name = "level4_inf_f162", kind = "function", index = 162, formals = 0, frame = 3 },
    { name = "level4_inf_f165", kind = "function", index = 165, formals = 0, frame = 3 },
    { name = "level4_inf_f104", kind = "function", index = 104, formals = 0, frame = 3 },
    { name = "level4_inf_f67", kind = "function", index = 67, formals = 0, frame = 3 },
    { name = "level4_inf_f1", kind = "function", index = 1, formals = 0, frame = 3 },
    { name = "level4_inf_f163", kind = "function", index = 163, formals = 0, frame = 3 },
    { name = "level4_inf_f101", kind = "function", index = 101, formals = 0, frame = 3 },
    { name = "level4_inf_f11", kind = "function", index = 11, formals = 0, frame = 3 },
    { name = "level4_inf_f237", kind = "function", index = 237, formals = 0, frame = 3 },
    { name = "level4_inf_f197", kind = "function", index = 197, formals = 0, frame = 3 },
    { name = "level4_inf_f169", kind = "function", index = 169, formals = 0, frame = 3 },
    { name = "level4_inf_f205", kind = "function", index = 205, formals = 0, frame = 3 },
    { name = "level4_inf_f233", kind = "function", index = 233, formals = 0, frame = 3 },
    { name = "level4_inf_f128", kind = "function", index = 128, formals = 0, frame = 3 },
    { name = "level4_inf_f5", kind = "function", index = 5, formals = 0, frame = 3 },
    { name = "level4_inf_f72", kind = "function", index = 72, formals = 0, frame = 3 },
    { name = "level4_inf_f224", kind = "function", index = 224, formals = 0, frame = 3 },
    { name = "level4_inf_f164", kind = "function", index = 164, formals = 0, frame = 3 },
    { name = "level4_inf_f170", kind = "function", index = 170, formals = 0, frame = 3 },
    { name = "level4_inf_f97", kind = "function", index = 97, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "COMPASSE",
    "COMPASSF",
    "COMPASSG",
    "ROLAND.CPS",
    "ROLAND1",
    "ROLAND2",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [199] = 131,
    [74] = 64,
    [75] = 18,
    [9] = 64,
    [41] = 1106,
    [73] = 16385,
    [76] = 22,
    [259] = 64,
    [6] = 64,
    [64] = 64,
    [257] = 64,
    [12] = 64,
    [267] = 64,
    [141] = 64,
    [33] = 64,
    [195] = 64,
    [132] = 64,
    [69] = 64,
    [43] = 64,
    [139] = 64,
    [44] = 64,
    [2] = 64,
    [162] = 64,
    [165] = 64,
    [104] = 64,
    [67] = 64,
    [1] = 64,
    [163] = 64,
    [101] = 64,
    [11] = 64,
    [237] = 64,
    [197] = 64,
    [169] = 64,
    [205] = 64,
    [233] = 64,
    [128] = 64,
    [5] = 64,
    [72] = 64,
    [224] = 64,
    [164] = 64,
    [170] = 64,
    [97] = 64,
}

return M
