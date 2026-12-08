-- Lands of Lore: the script LEVEL21.INF (the pack L21.PAK)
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
function M.level21_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    return RET
end

-- the subroutine at 0007
function M.level21_inf_sub_0007(a1, a2, a3, bp, sb, ra)
    local F = M.frame(7)
    local p1
    local ctx = {}
    -- 0007
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0015
        end
    -- 000F
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 5, -1, -1, ctx))
    -- 0015
    ::L0015::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0020
        end
    -- 001A
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 6, -1, -1, ctx))
    -- 0020
    ::L0020::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L0028
        end
    -- 0025
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 0028
    ::L0028::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L003D
        end
    -- 002D
    ::L002D::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L003A
        end
    -- 0032
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L0039
        end
    -- 0038
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0039
    ::L0039::
            goto L002D
    -- 003A
    ::L003A::
    F.l1 = i16(R[7])
    p1 = F.l1
            goto L004F
    -- 003D
    ::L003D::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0049
        end
    -- 0046
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 0049
    ::L0049::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p1 = F.l1
    -- 004F
    ::L004F::
    if ((a3) == 0) then
            goto L0053
        end
    -- 0052
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 0053
    ::L0053::
    RET = i16(p1)
    return RET
end

-- the subroutine at 0059
function M.level21_inf_sub_0059(a1, a2, a3, a4, a5, bp, sb, ra)
    local v2
    local ctx = {}
    -- 0059
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L0066
        end
    -- 0061
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 0066
    ::L0066::
    v2 = M.level21_inf_sub_0007(a1, a2, a3, (bp - 5), bp, 107)
    -- 006B
    RET = i16(v2)
    return RET
end

-- the subroutine at 0070
function M.level21_inf_sub_0070(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(112)
    local c4, v3
    local ctx = {}
    -- 0070
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v3 = M.level21_inf_sub_0059(a4, a1, a5, a3, a6, (bp - 8), bp, 125)
    -- 007D
    F.l1 = i16(v3)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c4)
    return RET
end

-- the subroutine at 0089
function M.level21_inf_sub_0089(a1, a2, a3, a4, bp, sb, ra)
    local v5
    local ctx = {}
    -- 0089
    v5 = M.level21_inf_sub_0070(0, a1, a2, a3, 1, a4, (bp - 8), bp, 145)
    -- 0091
    RET = i16(v5)
    return RET
end

-- the subroutine at 0096
function M.level21_inf_sub_0096(a1, a2, a3, a4, bp, sb, ra)
    local v6
    local ctx = {}
    -- 0096
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L00A5
        end
    -- 009B
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 00A5
    ::L00A5::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v6 = M.level21_inf_sub_0007(a3, -1, 1, (bp - 5), bp, 177)
    -- 00B1
    RET = i16(v6)
    return RET
end

-- the subroutine at 00B6
function M.level21_inf_sub_00B6(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 00B6
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L00C6
        end
    -- 00BC
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, 992, 21, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 00C6
    ::L00C6::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00E8
        end
    -- 00D0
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
    RET = i16(0)
    do
        return RET
    end
    -- 00E8
    ::L00E8::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L00FC
        end
    -- 00ED
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L0101
    -- 00FC
    ::L00FC::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0101
    ::L0101::
    return RET
end

-- the subroutine at 0102
function M.level21_inf_sub_0102(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(258)
    local c7
    local ctx = {}
    -- 0102
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0114
        end
    -- 010B
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 13, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0114
    ::L0114::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0130
        end
    -- 0124
    c7 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c7
    RET = i16(olol_playCharacterScriptChat(1, 0, 12, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0130
    ::L0130::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L013C
        end
    -- 0135
    c7 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L0142
    -- 013C
    ::L013C::
    c7 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 0142
    ::L0142::
    if ((((((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) and ((((((a4) ~= (-2)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0161
        end
    -- 0157
    ctx = {}
    ctx[1] = c7
    RET = i16(olol_playCharacterScriptChat(1, 0, 11, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0161
    ::L0161::
    if ((((((c7) == (245)) and 1 or 0))) == 0) then
            goto L0191
        end
    -- 0167
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L0179
        end
    -- 016C
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c7
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0179
    ::L0179::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L0190
        end
    -- 0182
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c7
    ctx[5] = sb
    ctx[6] = ra
    ctx[7] = a1
    ctx[8] = a2
    ctx[9] = a3
    ctx[10] = a4
    RET = i16(olol_printMessage(ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0190
    ::L0190::
            goto L0192
    -- 0191
    ::L0191::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 0192
    ::L0192::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L01A9
        end
    -- 0197
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L01A1
        end
    -- 019C
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L01A9
    -- 01A1
    ::L01A1::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 01A9
    ::L01A9::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c7) == (a1)) and 1 or 0))) == 0) then
            goto L01B6
        end
    -- 01B1
    RET = i16(2)
    do
        return RET
    end
    -- 01B6
    ::L01B6::
    RET = i16(1)
    return RET
end

-- the subroutine at 01BC
function M.level21_inf_sub_01BC(a1, a2, a3, a4, a5, bp, sb, ra)
    local c8
    local ctx = {}
    -- 01BC
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c8 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, i16((RET) - (1)), a5, ctx))
    return RET
end

-- the subroutine at 01CF
function M.level21_inf_sub_01CF(a1, a2, a3, a4, a5, bp, sb, ra)
    local c8
    local ctx = {}
    -- 01CF
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    c8 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, i16((RET) - (1)), a5, ctx))
    return RET
end

-- the subroutine at 01E2
function M.level21_inf_sub_01E2(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(482)
    local c10, c11, c9
    local ctx = {}
    -- 01E2
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L01EF
        end
    -- 01EB
    RET = i16(0)
    do
        return RET
    end
    -- 01EF
    ::L01EF::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c9 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L02F6
        end
    -- 01FB
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c9) == (31)) and 1 or 0))) ~= 0) or ((((((c9) == (34)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02AF
        end
    -- 020D
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L025E
        end
    -- 0213
    if ((a4) == 0) then
            goto L0251
        end
    -- 0216
    c10 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L023D
        end
    -- 021F
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c9) == (31)) and 1 or 0))) == 0) then
            goto L022D
        end
    -- 0227
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 32, ctx))
            goto L0232
    -- 022D
    ::L022D::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    -- 0232
    ::L0232::
    ctx = {}
    RET = i16(olol_setGameFlag(343, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L024C
    -- 023D
    ::L023D::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c10
    ctx[5] = c9
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 024C
    ::L024C::
    RET = i16(0)
    do
        return RET
    end
    -- 0251
    ::L0251::
    c10 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 025E
    ::L025E::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L0285
        end
    -- 0263
    c10 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c9) == (31)) and 1 or 0))) == 0) then
            goto L0272
        end
    -- 026C
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 32, ctx))
            goto L0277
    -- 0272
    ::L0272::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    -- 0277
    ::L0277::
    ctx = {}
    RET = i16(olol_setGameFlag(343, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0285
    ::L0285::
    c10 = F.l2
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((c9) == (31)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L029B
        end
    -- 0291
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L02A0
    -- 029B
    ::L029B::
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 8, ctx))
    -- 02A0
    ::L02A0::
    if ((((((0) < (c10)) and 1 or 0))) == 0) then
            goto L02AA
        end
    -- 02A5
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 02AA
    ::L02AA::
    RET = i16(0)
    do
        return RET
    end
    -- 02AF
    ::L02AF::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L02BE
        end
    -- 02B4
    c10 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c9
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
    -- 02BE
    ::L02BE::
    c10 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L02DD
        end
    -- 02C9
    if ((((((c9) == (32)) and 1 or 0))) == 0) then
            goto L02D4
        end
    -- 02CE
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 9, ctx))
            goto L02D9
    -- 02D4
    ::L02D4::
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 10, ctx))
    -- 02D9
    ::L02D9::
    RET = i16(0)
    do
        return RET
    end
    -- 02DD
    ::L02DD::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L02EA
        end
    -- 02E4
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L02F1
    -- 02EA
    ::L02EA::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 02F1
    ::L02F1::
    RET = i16(R[7])
    do
        return RET
    end
    -- 02F6
    ::L02F6::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L036E
        end
    -- 02FC
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L036E
        end
    -- 0305
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L0349
        end
    -- 0312
    if ((((((c9) == (31)) and 1 or 0))) == 0) then
            goto L033A
        end
    -- 0317
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L0330
        end
    -- 031C
    ctx = {}
    RET = i16(olol_setGameFlag(343, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0339
    -- 0330
    ::L0330::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0339
    ::L0339::
            goto L0348
    -- 033A
    ::L033A::
    if ((((((c9) == (32)) and 1 or 0))) == 0) then
            goto L0348
        end
    -- 033F
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0348
    ::L0348::
            goto L0350
    -- 0349
    ::L0349::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    -- 0350
    ::L0350::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c11 = ((((RET) ~= (31)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c11) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L036B
        end
    -- 0361
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L036E
    -- 036B
    ::L036B::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 036E
    ::L036E::
    RET = i16(0)
    return RET
end

-- the subroutine at 0374
function M.level21_inf_sub_0374(bp, sb, ra)
    local v12
    local ctx = {}
    -- 0374
    v12 = M.level21_inf_sub_01E2(485, 1, -1, 1, -30, 0, 5, 3, 992, 336, (bp - 12), bp, 899)
    -- 0383
    R[7] = i16(v12)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0391
        end
    -- 038B
    ctx = {}
    RET = i16(olol_createHandItem(48, 0, 0, ctx))
    do
        return RET
    end
    -- 0391
    ::L0391::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L03B4
        end
    -- 0396
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L03A7
        end
    -- 03A0
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L03AD
    -- 03A7
    ::L03A7::
    ctx = {}
    RET = i16(olol_createHandItem(216, 0, 0, ctx))
    -- 03AD
    ::L03AD::
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    do
        return RET
    end
    -- 03B4
    ::L03B4::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L03C1
        end
    -- 03B9
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 14, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(4, ctx))
    -- 03C1
    ::L03C1::
    return RET
end

-- the subroutine at 03C2
function M.level21_inf_sub_03C2(bp, sb, ra)
    local v13
    local ctx = {}
    -- 03C2
    v13 = M.level21_inf_sub_01E2(459, 0, -1, 1, -40, 0, 4, 1, 993, 337, (bp - 12), bp, 977)
    -- 03D1
    R[7] = i16(v13)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L03DF
        end
    -- 03D9
    ctx = {}
    RET = i16(olol_createHandItem(83, 0, 0, ctx))
    do
        return RET
    end
    -- 03DF
    ::L03DF::
    return RET
end

-- the subroutine at 03E0
function M.level21_inf_sub_03E0(bp, sb, ra)
    local v14
    local ctx = {}
    -- 03E0
    v14 = M.level21_inf_sub_01E2(291, 0, -1, 1, -10, 0, 3, 2, 994, 338, (bp - 12), bp, 1007)
    -- 03EF
    R[7] = i16(v14)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0400
        end
    -- 03F7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 15, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(8, ctx))
    do
        return RET
    end
    -- 0400
    ::L0400::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L040A
        end
    -- 0405
    ctx = {}
    RET = i16(olol_createHandItem(82, 0, 0, ctx))
    -- 040A
    ::L040A::
    return RET
end

-- the subroutine at 040B
function M.level21_inf_sub_040B(bp, sb, ra)
    local v15
    local ctx = {}
    -- 040B
    v15 = M.level21_inf_sub_01E2(449, 0, -1, 1, -33, 1, 3, 3, 995, 339, (bp - 12), bp, 1050)
    -- 041A
    R[7] = i16(v15)
    ctx = {}
    RET = i16(olol_getWallType(995, 2, ctx))
    if ((((((RET) == (-1)) and 1 or 0))) == 0) then
            goto L042E
        end
    -- 0427
    ctx = {}
    RET = i16(olol_setWallType(995, 2, 0, ctx))
    do
        return RET
    end
    -- 042E
    ::L042E::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L043A
        end
    -- 0433
    ctx = {}
    RET = i16(olol_createHandItem(130, 0, 0, ctx))
    do
        return RET
    end
    -- 043A
    ::L043A::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0445
        end
    -- 043F
    ctx = {}
    RET = i16(olol_createHandItem(112, 0, 0, ctx))
    do
        return RET
    end
    -- 0445
    ::L0445::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0450
        end
    -- 044A
    ctx = {}
    RET = i16(olol_createHandItem(194, 0, 0, ctx))
    -- 0450
    ::L0450::
    return RET
end

-- the subroutine at 0451
function M.level21_inf_sub_0451(bp, sb, ra)
    local v16
    local ctx = {}
    -- 0451
    ctx = {}
    RET = i16(olol_getWallType(144, 2, ctx))
    if ((((((RET) == (74)) and 1 or 0))) == 0) then
            goto L045C
        end
    -- 045B
    do
        return RET
    end
    -- 045C
    ::L045C::
    ctx = {}
    RET = i16(olol_setGameFlag(343, 0, ctx))
    v16 = M.level21_inf_sub_01E2(144, 2, -1, 1, -25, 1, 2, 3, 996, 340, (bp - 12), bp, 1136)
    -- 0470
    R[7] = i16(v16)
    ctx = {}
    RET = i16(olol_testGameFlag(343, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0485
        end
    -- 047C
    ctx = {}
    RET = i16(olol_playSoundEffect(98, ctx))
    ctx = {}
    RET = i16(olol_setWallType(210, 3, 74, ctx))
    -- 0485
    ::L0485::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0491
        end
    -- 048A
    ctx = {}
    RET = i16(olol_createHandItem(135, 0, 0, ctx))
    do
        return RET
    end
    -- 0491
    ::L0491::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L049C
        end
    -- 0496
    ctx = {}
    RET = i16(olol_createHandItem(97, 0, 0, ctx))
    do
        return RET
    end
    -- 049C
    ::L049C::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L04A6
        end
    -- 04A1
    ctx = {}
    RET = i16(olol_createHandItem(119, 0, 0, ctx))
    -- 04A6
    ::L04A6::
    return RET
end

-- the subroutine at 04A7
function M.level21_inf_sub_04A7(bp, sb, ra)
    local v17
    local ctx = {}
    -- 04A7
    ctx = {}
    RET = i16(olol_getWallType(210, 3, ctx))
    if ((((((RET) == (74)) and 1 or 0))) == 0) then
            goto L04B2
        end
    -- 04B1
    do
        return RET
    end
    -- 04B2
    ::L04B2::
    ctx = {}
    RET = i16(olol_setGameFlag(343, 0, ctx))
    v17 = M.level21_inf_sub_01E2(210, 3, -1, 1, -25, 1, 2, 3, 997, 341, (bp - 12), bp, 1222)
    -- 04C6
    R[7] = i16(v17)
    ctx = {}
    RET = i16(olol_testGameFlag(343, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L04DB
        end
    -- 04D2
    ctx = {}
    RET = i16(olol_playSoundEffect(98, ctx))
    ctx = {}
    RET = i16(olol_setWallType(144, 2, 74, ctx))
    -- 04DB
    ::L04DB::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L04E7
        end
    -- 04E0
    ctx = {}
    RET = i16(olol_createHandItem(157, 0, 0, ctx))
    do
        return RET
    end
    -- 04E7
    ::L04E7::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L04F2
        end
    -- 04EC
    ctx = {}
    RET = i16(olol_createHandItem(24, 0, 0, ctx))
    do
        return RET
    end
    -- 04F2
    ::L04F2::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L04FC
        end
    -- 04F7
    ctx = {}
    RET = i16(olol_createHandItem(55, 0, 0, ctx))
    -- 04FC
    ::L04FC::
    return RET
end

-- the subroutine at 04FD
function M.level21_inf_sub_04FD(bp, sb, ra)
    local v18
    local ctx = {}
    -- 04FD
    v18 = M.level21_inf_sub_01E2(396, 1, -1, 1, -35, 1, 3, 4, 998, 342, (bp - 12), bp, 1292)
    -- 050C
    R[7] = i16(v18)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L051B
        end
    -- 0514
    ctx = {}
    RET = i16(olol_createHandItem(233, 4, 0, ctx))
    do
        return RET
    end
    -- 051B
    ::L051B::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0527
        end
    -- 0520
    ctx = {}
    RET = i16(olol_createHandItem(215, 0, 0, ctx))
    do
        return RET
    end
    -- 0527
    ::L0527::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0535
        end
    -- 052C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 16, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(400, ctx))
    -- 0535
    ::L0535::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0541
        end
    -- 053A
    ctx = {}
    RET = i16(olol_createHandItem(215, 0, 0, ctx))
    do
        return RET
    end
    -- 0541
    ::L0541::
    return RET
end

-- the subroutine at 0542
function M.level21_inf_sub_0542(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(1346)
    local c19, c20, c7
    local ctx = {}
    -- 0542
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (57)) and 1 or 0))) == 0) then
            goto L055C
        end
    -- 054E
    c7 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(31, ctx))
    ctx = {}
    RET = i16(olol_getWallType(a3, 0, ctx))
    c19 = RET
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, RET, ctx))
    do
        return RET
    end
    -- 055C
    ::L055C::
    c7 = F.l1
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(157, 47, 178, 75, ctx))
    c20 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(220, 47, 243, 75, ctx))
    if ((((((c20) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L057B
        end
    -- 0571
    ctx = {}
    RET = i16(olol_playSoundEffect(33, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 57, ctx))
    do
        return RET
    end
    -- 057B
    ::L057B::
    ctx = {}
    RET = i16(olol_playSoundEffect(29, ctx))
    if ((((((c7) == (29)) and 1 or 0))) == 0) then
            goto L0593
        end
    -- 0583
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a4, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 28, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a3, 0, 28, ctx))
    do
        return RET
    end
    -- 0593
    ::L0593::
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a4, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 29, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a3, 0, 29, ctx))
    return RET
end

-- the subroutine at 05A3
function M.level21_inf_sub_05A3(bp, sb, ra)
    local c11
    local ctx = {}
    -- 05A3
    ctx = {}
    RET = i16(olol_getWallType(197, 1, ctx))
    c11 = ((((RET) == (27)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(201, 3, ctx))
    if ((((((c11) ~= 0) and ((((((RET) == (47)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L05C0
        end
    -- 05B6
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(199, -1, 0, ctx))
            goto L05DD
    -- 05C0
    ::L05C0::
    ctx = {}
    RET = i16(olol_getWallType(199, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05DD
        end
    -- 05CA
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_setWallType(199, -1, 38, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(199, 199, 20, 1, 0, 1, ctx))
    -- 05DD
    ::L05DD::
    return RET
end

-- the subroutine at 05DE
function M.level21_inf_sub_05DE(a1, a2, bp, sb, ra)
    local c11
    local ctx = {}
    -- 05DE
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c11 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c11) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0606
        end
    -- 05EE
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (35)) and 1 or 0))) == 0) then
            goto L0602
        end
    -- 05F7
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 36, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 0602
    ::L0602::
    RET = i16(1)
    do
        return RET
    end
    -- 0606
    ::L0606::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (36)) and 1 or 0))) == 0) then
            goto L061A
        end
    -- 060F
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 35, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 061A
    ::L061A::
    RET = i16(0)
    return RET
end

-- the subroutine at 061E
function M.level21_inf_sub_061E(a1, bp, sb, ra)
    local F = M.frame(1566)
    local c10, c9, p21
    local ctx = {}
    -- 061E
    ctx = {}
    RET = i16(olol_getWallType(301, 0, ctx))
    F.l1 = i16(RET)
    c9 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(304, 0, ctx))
    F.l2 = i16(RET)
    if ((((((((((c9) == (36)) and 1 or 0))) ~= 0) and ((((((F.l2) == (36)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L063A
        end
    -- 0636
    F.l3 = i16(399)
    p21 = F.l3
            goto L0655
    -- 063A
    ::L063A::
    if ((((((a1) == (301)) and 1 or 0))) == 0) then
            goto L064B
        end
    -- 0640
    if ((((((c9) == (35)) and 1 or 0))) == 0) then
            goto L0647
        end
    -- 0645
    do
        return RET
    end
    -- 0647
    ::L0647::
    F.l3 = i16(397)
    p21 = F.l3
            goto L0655
    -- 064B
    ::L064B::
    if ((((((F.l2) == (35)) and 1 or 0))) == 0) then
            goto L0652
        end
    -- 0650
    do
        return RET
    end
    -- 0652
    ::L0652::
    F.l3 = i16(398)
    p21 = F.l3
    -- 0655
    ::L0655::
    c10 = F.l2
    ctx = {}
    RET = i16(olol_testGameFlag(334, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L066D
        end
    -- 065E
    ctx = {}
    RET = i16(olol_changeMonsterStat(21, 0, 4, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(22, 0, 4, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(334, 1, ctx))
    -- 066D
    ::L066D::
    ctx = {}
    RET = i16(olol_getWallType(p21, 0, ctx))
    if ((((((RET) ~= (71)) and 1 or 0))) == 0) then
            goto L069A
        end
    -- 0676
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(397, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(398, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(399, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(p21, 0, 71, ctx))
    ctx = {}
    RET = i16(olol_setWallType(p21, 1, 77, ctx))
    ctx = {}
    RET = i16(olol_setWallType(p21, 3, 79, ctx))
    -- 069A
    ::L069A::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level21_inf_f1024(bp, sb, ra)
    local v22, v23, v24
    local ctx = {}
    -- 069D
    ctx = {}
    RET = i16(olol_testGameFlag(360, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L06FA
        end
    -- 06A6
    ctx = {}
    RET = i16(olol_setMouseCursor(0, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(292, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(0, 0, 112, 0, 8, i16((i16((32) | (4))) | (1)), ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(292, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 10, 6, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 1, 1, 0, 0, 0, ctx))
    v22 = M.level21_inf_sub_0089(0, 0, 1, 0, (bp - 6), bp, 1746)
    -- 06D2
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 8, 1, 6, ctx))
    v23 = M.level21_inf_sub_0096(3, 1, 1, 0, (bp - 6), bp, 1759)
    -- 06DF
    v24 = M.level21_inf_sub_0096(6, 2, 2, 0, (bp - 6), bp, 1766)
    -- 06E6
    ctx = {}
    RET = i16(olol_loadSoundFile(291, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(360, 1, ctx))
    ctx = {}
    RET = i16(olol_setMouseCursor(1, ctx))
    -- 06FA
    ::L06FA::
    ctx = {}
    RET = i16(olol_setMusicTrack(291, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(343, 0, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((90) * (60)), ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level21_inf_f1025(bp, sb, ra)
    local v25, v26, v27, v28, v29, v30, v31
    local ctx = {}
    -- 0711
    ctx = {}
    RET = i16(olol_testGameFlag(130, ctx))
    if ((RET) == 0) then
            goto L074F
        end
    -- 0718
    v25 = M.level21_inf_sub_01CF(100, 64, 192, 2, 4, (bp - 7), bp, 1824)
    -- 0720
    v26 = M.level21_inf_sub_01CF(100, 192, 192, 2, 4, (bp - 7), bp, 1834)
    -- 072A
    v27 = M.level21_inf_sub_01BC(273, 64, 64, 3, 4, (bp - 7), bp, 1843)
    -- 0733
    v28 = M.level21_inf_sub_01BC(273, 64, 192, 3, 4, (bp - 7), bp, 1853)
    -- 073D
    v29 = M.level21_inf_sub_01BC(273, 192, 128, 3, 4, (bp - 7), bp, 1864)
    -- 0748
    ctx = {}
    RET = i16(olol_setGameFlag(130, 0, ctx))
            goto L0754
    -- 074F
    ::L074F::
    ctx = {}
    RET = i16(olol_setGameFlag(130, 1, ctx))
    -- 0754
    ::L0754::
    v30 = M.level21_inf_sub_01BC(324, 64, 64, 3, 4, (bp - 7), bp, 1884)
    -- 075C
    v31 = M.level21_inf_sub_01BC(324, 192, 192, 1, 4, (bp - 7), bp, 1895)
    -- 0767
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level21_inf_f1026(bp, sb, ra)
    local v32, v33
    local ctx = {}
    -- 076A
    v32 = M.level21_inf_sub_01CF(261, 64, 192, 0, 4, (bp - 7), bp, 1907)
    -- 0773
    v33 = M.level21_inf_sub_01CF(261, 192, 192, 0, 4, (bp - 7), bp, 1918)
    -- 077E
    return RET
end

-- the function 585: the mask of the trigger 0x0083
function M.level21_inf_f585(bp, sb, ra)
    local v34
    local ctx = {}
    -- 0781
    v34 = M.level21_inf_sub_00B6(585, 586, 3, 20, 583, (bp - 7), bp, 1931)
    -- 078B
    return RET
end

-- the function 590: the mask of the trigger 0x0040
function M.level21_inf_f590(bp, sb, ra)
    local ctx = {}
    -- 078E
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(591, 3, 30, 76, ctx))
    return RET
end

-- the function 356: the mask of the trigger 0x0040
function M.level21_inf_f356(bp, sb, ra)
    local ctx = {}
    -- 079D
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(358, 3, 0, 75, ctx))
    return RET
end

-- the function 197: the mask of the trigger 0x8040
function M.level21_inf_f197(bp, sb, ra)
    local v35
    local ctx = {}
    -- 07AC
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(197, 1, 27, 26, ctx))
    v35 = M.level21_inf_sub_05A3((bp - 2), bp, 1976)
    -- 07B8
    return RET
end

-- the function 201: the mask of the trigger 0x0040
function M.level21_inf_f201(bp, sb, ra)
    local v36
    local ctx = {}
    -- 07BA
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    v36 = M.level21_inf_sub_05A3((bp - 2), bp, 1983)
    -- 07BF
    return RET
end

-- the function 524: the mask of the trigger 0x0040
function M.level21_inf_f524(bp, sb, ra)
    local v37
    local ctx = {}
    -- 07C1
    v37 = M.level21_inf_sub_0102(195, 523, 0, -2, 0, -1, (bp - 8), bp, 1995)
    -- 07CB
    if ((v37) == 0) then
            goto L07D5
        end
    -- 07CF
    ctx = {}
    RET = i16(olol_setWallType(524, 2, 68, ctx))
    -- 07D5
    ::L07D5::
    return RET
end

-- the function 103: the mask of the trigger 0x0040
function M.level21_inf_f103(bp, sb, ra)
    local v38
    local ctx = {}
    -- 07D7
    v38 = M.level21_inf_sub_0102(196, 70, 1, -2, 0, -1, (bp - 8), bp, 2016)
    -- 07E0
    if ((v38) == 0) then
            goto L07E9
        end
    -- 07E4
    ctx = {}
    RET = i16(olol_setWallType(103, 0, 67, ctx))
    -- 07E9
    ::L07E9::
    return RET
end

-- the function 107: the mask of the trigger 0x0040
function M.level21_inf_f107(bp, sb, ra)
    local v39
    local ctx = {}
    -- 07EB
    v39 = M.level21_inf_sub_0102(-1, 76, 3, -2, 1, -25, (bp - 8), bp, 2035)
    -- 07F3
    return RET
end

-- the function 485: the mask of the trigger 0x0040
function M.level21_inf_f485(bp, sb, ra)
    local v40
    local ctx = {}
    -- 07F6
    v40 = M.level21_inf_sub_0374((bp - 2), bp, 2040)
    -- 07F8
    return RET
end

-- the function 486: the mask of the trigger 0x0400
function M.level21_inf_f486(bp, sb, ra)
    local v41
    local ctx = {}
    -- 07FA
    v41 = M.level21_inf_sub_0374((bp - 2), bp, 2044)
    -- 07FC
    return RET
end

-- the function 459: the mask of the trigger 0x0040
function M.level21_inf_f459(bp, sb, ra)
    local v42
    local ctx = {}
    -- 07FE
    v42 = M.level21_inf_sub_03C2((bp - 2), bp, 2048)
    -- 0800
    return RET
end

-- the function 427: the mask of the trigger 0x0400
function M.level21_inf_f427(bp, sb, ra)
    local v43
    local ctx = {}
    -- 0802
    v43 = M.level21_inf_sub_03C2((bp - 2), bp, 2052)
    -- 0804
    return RET
end

-- the function 291: the mask of the trigger 0x0040
function M.level21_inf_f291(bp, sb, ra)
    local v44
    local ctx = {}
    -- 0806
    v44 = M.level21_inf_sub_03E0((bp - 2), bp, 2056)
    -- 0808
    return RET
end

-- the function 259: the mask of the trigger 0x0400
function M.level21_inf_f259(bp, sb, ra)
    local v45
    local ctx = {}
    -- 080A
    v45 = M.level21_inf_sub_03E0((bp - 2), bp, 2060)
    -- 080C
    return RET
end

-- the function 449: the mask of the trigger 0x0040
function M.level21_inf_f449(bp, sb, ra)
    local v46
    local ctx = {}
    -- 080E
    v46 = M.level21_inf_sub_040B((bp - 2), bp, 2064)
    -- 0810
    return RET
end

-- the function 417: the mask of the trigger 0x0400
function M.level21_inf_f417(bp, sb, ra)
    local v47
    local ctx = {}
    -- 0812
    v47 = M.level21_inf_sub_040B((bp - 2), bp, 2068)
    -- 0814
    return RET
end

-- the function 144: the mask of the trigger 0x0040
function M.level21_inf_f144(bp, sb, ra)
    local v48
    local ctx = {}
    -- 0816
    v48 = M.level21_inf_sub_0451((bp - 2), bp, 2072)
    -- 0818
    return RET
end

-- the function 176: the mask of the trigger 0x0400
function M.level21_inf_f176(bp, sb, ra)
    local v49
    local ctx = {}
    -- 081A
    v49 = M.level21_inf_sub_0451((bp - 2), bp, 2076)
    -- 081C
    return RET
end

-- the function 210: the mask of the trigger 0x0040
function M.level21_inf_f210(bp, sb, ra)
    local v50
    local ctx = {}
    -- 081E
    v50 = M.level21_inf_sub_04A7((bp - 2), bp, 2080)
    -- 0820
    return RET
end

-- the function 209: the mask of the trigger 0x0400
function M.level21_inf_f209(bp, sb, ra)
    local v51
    local ctx = {}
    -- 0822
    v51 = M.level21_inf_sub_04A7((bp - 2), bp, 2084)
    -- 0824
    return RET
end

-- the function 396: the mask of the trigger 0x0040
function M.level21_inf_f396(bp, sb, ra)
    local v52
    local ctx = {}
    -- 0826
    v52 = M.level21_inf_sub_04FD((bp - 2), bp, 2088)
    -- 0828
    return RET
end

-- the function 397: the mask of the trigger 0x0400
function M.level21_inf_f397(bp, sb, ra)
    local v53
    local ctx = {}
    -- 082A
    v53 = M.level21_inf_sub_04FD((bp - 2), bp, 2092)
    -- 082C
    return RET
end

-- the function 455: the mask of the trigger 0x0040
function M.level21_inf_f455(bp, sb, ra)
    local v54
    local ctx = {}
    -- 082E
    v54 = M.level21_inf_sub_0542(455, 0, 999, 424, (bp - 6), bp, 2103)
    -- 0837
    return RET
end

-- the function 263: the mask of the trigger 0x0040
function M.level21_inf_f263(bp, sb, ra)
    local v55
    local ctx = {}
    -- 083A
    v55 = M.level21_inf_sub_0542(263, 2, 1000, 296, (bp - 6), bp, 2115)
    -- 0843
    return RET
end

-- the function 298: the mask of the trigger 0x0002
function M.level21_inf_f298(bp, sb, ra)
    local ctx = {}
    -- 0846
    ctx = {}
    RET = i16(olol_setWallType(298, -1, 40, ctx))
    return RET
end

-- the function 321: the mask of the trigger 0x0002
function M.level21_inf_f321(bp, sb, ra)
    local ctx = {}
    -- 084E
    ctx = {}
    RET = i16(olol_testGameFlag(335, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L086B
        end
    -- 0857
    ctx = {}
    RET = i16(olol_changeMonsterStat(16, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(17, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(18, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(335, 1, ctx))
    -- 086B
    ::L086B::
    return RET
end

-- the function 385: the mask of the trigger 0x0080
function M.level21_inf_f385(bp, sb, ra)
    local ctx = {}
    -- 086D
    ctx = {}
    RET = i16(olol_testGameFlag(335, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L088A
        end
    -- 0876
    ctx = {}
    RET = i16(olol_changeMonsterStat(16, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(17, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(18, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(335, 1, ctx))
    -- 088A
    ::L088A::
    return RET
end

-- the function 239: the mask of the trigger 0x0040
function M.level21_inf_f239(bp, sb, ra)
    local v56, v57
    local ctx = {}
    -- 088C
    ctx = {}
    RET = i16(olol_testGameFlag(361, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0903
        end
    -- 0895
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 0, 160, 17, 8, i16((i16((32) | (4))) | (8)), ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 1, 0, 0, i16((1) | (2)), 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(158, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 11, 8, ctx))
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 260, 0, ctx))
    if ((((((RET) ~= 0) or ((((((R[7]) == (260)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08DA
        end
    -- 08CD
    v56 = M.level21_inf_sub_0089(1, 4, 2, 0, (bp - 6), bp, 2259)
    -- 08D3
    ctx = {}
    RET = i16(olol_setGameFlag(361, 1, ctx))
            goto L08F3
    -- 08DA
    ::L08DA::
    v57 = M.level21_inf_sub_0089(1, 3, 2, 0, (bp - 6), bp, 2272)
    -- 08E0
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 24, 25, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(116, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 26, 33, 8, ctx))
    ctx = {}
    RET = i16(olol_blockDoor(1, ctx))
    -- 08F3
    ::L08F3::
    ctx = {}
    RET = i16(olol_playSoundEffect(158, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 11, 1, 8, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 0, ctx))
    -- 0903
    ::L0903::
    return RET
end

-- the function 199: the mask of the trigger 0x0082
function M.level21_inf_f199(bp, sb, ra)
    local c58, c59
    local ctx = {}
    -- 0905
    ctx = {}
    RET = i16(olol_getWallType(199, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L093A
        end
    -- 090F
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0930
        end
    -- 0914
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c58 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c59 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(20, 199, RET, ctx))
            goto L093A
    -- 0930
    ::L0930::
    ctx = {}
    RET = i16(olol_moveBlockObjects(199, 199, 20, 1, 0, 1, ctx))
    -- 093A
    ::L093A::
    return RET
end

-- the function 301: the mask of the trigger 0x018A
function M.level21_inf_f301(bp, sb, ra)
    local v60, v61
    local ctx = {}
    -- 093C
    v60 = M.level21_inf_sub_05DE(301, 0, (bp - 4), bp, 2369)
    -- 0941
    if ((((((1) < (v60)) and 1 or 0))) == 0) then
            goto L094C
        end
    -- 0947
    v61 = M.level21_inf_sub_061E(301, (bp - 3), bp, 2379)
    -- 094B
    -- 094C
    ::L094C::
    return RET
end

-- the function 304: the mask of the trigger 0x018A
function M.level21_inf_f304(bp, sb, ra)
    local v62, v63
    local ctx = {}
    -- 094E
    v62 = M.level21_inf_sub_05DE(304, 0, (bp - 4), bp, 2387)
    -- 0953
    if ((((((1) < (v62)) and 1 or 0))) == 0) then
            goto L095E
        end
    -- 0959
    v63 = M.level21_inf_sub_061E(304, (bp - 3), bp, 2397)
    -- 095D
    -- 095E
    ::L095E::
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
    { name = "level21_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level21_inf_sub_0007", kind = "subroutine", index = 7, formals = 3, frame = 3 },
    { name = "level21_inf_sub_0059", kind = "subroutine", index = 89, formals = 5, frame = 3 },
    { name = "level21_inf_sub_0070", kind = "subroutine", index = 112, formals = 6, frame = 3 },
    { name = "level21_inf_sub_0089", kind = "subroutine", index = 137, formals = 4, frame = 3 },
    { name = "level21_inf_sub_0096", kind = "subroutine", index = 150, formals = 4, frame = 3 },
    { name = "level21_inf_sub_00B6", kind = "subroutine", index = 182, formals = 5, frame = 3 },
    { name = "level21_inf_sub_0102", kind = "subroutine", index = 258, formals = 6, frame = 3 },
    { name = "level21_inf_sub_01BC", kind = "subroutine", index = 444, formals = 5, frame = 3 },
    { name = "level21_inf_sub_01CF", kind = "subroutine", index = 463, formals = 5, frame = 3 },
    { name = "level21_inf_sub_01E2", kind = "subroutine", index = 482, formals = 10, frame = 3 },
    { name = "level21_inf_sub_0374", kind = "subroutine", index = 884, formals = 0, frame = 3 },
    { name = "level21_inf_sub_03C2", kind = "subroutine", index = 962, formals = 0, frame = 3 },
    { name = "level21_inf_sub_03E0", kind = "subroutine", index = 992, formals = 0, frame = 3 },
    { name = "level21_inf_sub_040B", kind = "subroutine", index = 1035, formals = 0, frame = 3 },
    { name = "level21_inf_sub_0451", kind = "subroutine", index = 1105, formals = 0, frame = 3 },
    { name = "level21_inf_sub_04A7", kind = "subroutine", index = 1191, formals = 0, frame = 3 },
    { name = "level21_inf_sub_04FD", kind = "subroutine", index = 1277, formals = 0, frame = 3 },
    { name = "level21_inf_sub_0542", kind = "subroutine", index = 1346, formals = 4, frame = 3 },
    { name = "level21_inf_sub_05A3", kind = "subroutine", index = 1443, formals = 0, frame = 3 },
    { name = "level21_inf_sub_05DE", kind = "subroutine", index = 1502, formals = 2, frame = 3 },
    { name = "level21_inf_sub_061E", kind = "subroutine", index = 1566, formals = 1, frame = 3 },
    { name = "level21_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level21_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level21_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level21_inf_f585", kind = "function", index = 585, formals = 0, frame = 3 },
    { name = "level21_inf_f590", kind = "function", index = 590, formals = 0, frame = 3 },
    { name = "level21_inf_f356", kind = "function", index = 356, formals = 0, frame = 3 },
    { name = "level21_inf_f197", kind = "function", index = 197, formals = 0, frame = 3 },
    { name = "level21_inf_f201", kind = "function", index = 201, formals = 0, frame = 3 },
    { name = "level21_inf_f524", kind = "function", index = 524, formals = 0, frame = 3 },
    { name = "level21_inf_f103", kind = "function", index = 103, formals = 0, frame = 3 },
    { name = "level21_inf_f107", kind = "function", index = 107, formals = 0, frame = 3 },
    { name = "level21_inf_f485", kind = "function", index = 485, formals = 0, frame = 3 },
    { name = "level21_inf_f486", kind = "function", index = 486, formals = 0, frame = 3 },
    { name = "level21_inf_f459", kind = "function", index = 459, formals = 0, frame = 3 },
    { name = "level21_inf_f427", kind = "function", index = 427, formals = 0, frame = 3 },
    { name = "level21_inf_f291", kind = "function", index = 291, formals = 0, frame = 3 },
    { name = "level21_inf_f259", kind = "function", index = 259, formals = 0, frame = 3 },
    { name = "level21_inf_f449", kind = "function", index = 449, formals = 0, frame = 3 },
    { name = "level21_inf_f417", kind = "function", index = 417, formals = 0, frame = 3 },
    { name = "level21_inf_f144", kind = "function", index = 144, formals = 0, frame = 3 },
    { name = "level21_inf_f176", kind = "function", index = 176, formals = 0, frame = 3 },
    { name = "level21_inf_f210", kind = "function", index = 210, formals = 0, frame = 3 },
    { name = "level21_inf_f209", kind = "function", index = 209, formals = 0, frame = 3 },
    { name = "level21_inf_f396", kind = "function", index = 396, formals = 0, frame = 3 },
    { name = "level21_inf_f397", kind = "function", index = 397, formals = 0, frame = 3 },
    { name = "level21_inf_f455", kind = "function", index = 455, formals = 0, frame = 3 },
    { name = "level21_inf_f263", kind = "function", index = 263, formals = 0, frame = 3 },
    { name = "level21_inf_f298", kind = "function", index = 298, formals = 0, frame = 3 },
    { name = "level21_inf_f321", kind = "function", index = 321, formals = 0, frame = 3 },
    { name = "level21_inf_f385", kind = "function", index = 385, formals = 0, frame = 3 },
    { name = "level21_inf_f239", kind = "function", index = 239, formals = 0, frame = 3 },
    { name = "level21_inf_f199", kind = "function", index = 199, formals = 0, frame = 3 },
    { name = "level21_inf_f301", kind = "function", index = 301, formals = 0, frame = 3 },
    { name = "level21_inf_f304", kind = "function", index = 304, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "WARNING",
    "FAITH",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [1026] = 65535,
    [585] = 131,
    [590] = 64,
    [356] = 64,
    [197] = 32832,
    [201] = 64,
    [524] = 64,
    [103] = 64,
    [107] = 64,
    [485] = 64,
    [486] = 1024,
    [459] = 64,
    [427] = 1024,
    [291] = 64,
    [259] = 1024,
    [449] = 64,
    [417] = 1024,
    [144] = 64,
    [176] = 1024,
    [210] = 64,
    [209] = 1024,
    [396] = 64,
    [397] = 1024,
    [455] = 64,
    [263] = 64,
    [298] = 2,
    [321] = 2,
    [385] = 128,
    [239] = 64,
    [199] = 130,
    [301] = 394,
    [304] = 394,
}

return M
