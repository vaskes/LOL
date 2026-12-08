-- Lands of Lore: the script LEVEL19.INF (the pack L19.PAK)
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
function M.level19_inf_main(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a4, 1, 0, a3, 0, ctx))
    if ((((((a2) == (1)) and 1 or 0))) == 0) then
            goto L0021
        end
    -- 001D
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0021
    ::L0021::
    if ((((((a2) == (2)) and 1 or 0))) == 0) then
            goto L002A
        end
    -- 0026
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    -- 002A
    ::L002A::
    return RET
end

-- the subroutine at 002B
function M.level19_inf_sub_002B(bp, sb, ra)
    local ctx = {}
    -- 002B
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    return RET
end

-- the subroutine at 0032
function M.level19_inf_sub_0032(a1, a2, a3, bp, sb, ra)
    local F = M.frame(50)
    local p1
    local ctx = {}
    -- 0032
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0040
        end
    -- 003A
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 6, -1, -1, ctx))
    -- 0040
    ::L0040::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L004B
        end
    -- 0045
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 7, -1, -1, ctx))
    -- 004B
    ::L004B::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L0053
        end
    -- 0050
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 0053
    ::L0053::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0068
        end
    -- 0058
    ::L0058::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0065
        end
    -- 005D
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L0064
        end
    -- 0063
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0064
    ::L0064::
            goto L0058
    -- 0065
    ::L0065::
    F.l1 = i16(R[7])
    p1 = F.l1
            goto L007A
    -- 0068
    ::L0068::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0074
        end
    -- 0071
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 0074
    ::L0074::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p1 = F.l1
    -- 007A
    ::L007A::
    if ((a3) == 0) then
            goto L007E
        end
    -- 007D
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 007E
    ::L007E::
    RET = i16(p1)
    return RET
end

-- the subroutine at 0084
function M.level19_inf_sub_0084(a1, a2, a3, a4, a5, bp, sb, ra)
    local v2
    local ctx = {}
    -- 0084
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L0091
        end
    -- 008C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 0091
    ::L0091::
    v2 = M.level19_inf_sub_0032(a1, a2, a3, (bp - 5), bp, 150)
    -- 0096
    RET = i16(v2)
    return RET
end

-- the subroutine at 009B
function M.level19_inf_sub_009B(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(155)
    local c4, v3
    local ctx = {}
    -- 009B
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v3 = M.level19_inf_sub_0084(a4, a1, a5, a3, a6, (bp - 8), bp, 168)
    -- 00A8
    F.l1 = i16(v3)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c4)
    return RET
end

-- the subroutine at 00B4
function M.level19_inf_sub_00B4(a1, a2, a3, a4, bp, sb, ra)
    local v5
    local ctx = {}
    -- 00B4
    v5 = M.level19_inf_sub_009B(0, a1, a2, a3, 1, a4, (bp - 8), bp, 188)
    -- 00BC
    RET = i16(v5)
    return RET
end

-- the subroutine at 00C1
function M.level19_inf_sub_00C1(a1, a2, a3, a4, bp, sb, ra)
    local v6
    local ctx = {}
    -- 00C1
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L00D0
        end
    -- 00C6
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 00D0
    ::L00D0::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v6 = M.level19_inf_sub_0032(a3, -1, 1, (bp - 5), bp, 220)
    -- 00DC
    RET = i16(v6)
    return RET
end

-- the subroutine at 00E1
function M.level19_inf_sub_00E1(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 00E1
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L00F0
        end
    -- 00E7
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 00F0
    ::L00F0::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L010F
        end
    -- 00FA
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
            goto L0128
    -- 010F
    ::L010F::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0123
        end
    -- 0114
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L0128
    -- 0123
    ::L0123::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0128
    ::L0128::
    return RET
end

-- the subroutine at 0129
function M.level19_inf_sub_0129(a1, a2, a3, a4, bp, sb, ra)
    local c7
    local ctx = {}
    -- 0129
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L013B
        end
    -- 012F
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 013B
    ::L013B::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L015A
        end
    -- 0140
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    if ((((((a2) ~= (19)) and 1 or 0))) == 0) then
            goto L014F
        end
    -- 0148
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c7 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L015A
    -- 014F
    ::L014F::
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a4, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a3, ctx))
    ctx = {}
    RET = i16(olol_crossFadeScene(ctx))
    -- 015A
    ::L015A::
    return RET
end

-- the subroutine at 015B
function M.level19_inf_sub_015B(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(347)
    local c8
    local ctx = {}
    -- 015B
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L016D
        end
    -- 0164
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 5, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 016D
    ::L016D::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0189
        end
    -- 017D
    c8 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c8
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0189
    ::L0189::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L0195
        end
    -- 018E
    c8 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L019B
    -- 0195
    ::L0195::
    c8 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 019B
    ::L019B::
    if ((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L01B6
        end
    -- 01AC
    ctx = {}
    ctx[1] = c8
    RET = i16(olol_playCharacterScriptChat(1, 0, 3, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 01B6
    ::L01B6::
    if ((((((c8) == (245)) and 1 or 0))) == 0) then
            goto L01E6
        end
    -- 01BC
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L01CE
        end
    -- 01C1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c8
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 01CE
    ::L01CE::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L01E5
        end
    -- 01D7
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c8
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
    -- 01E5
    ::L01E5::
            goto L01E7
    -- 01E6
    ::L01E6::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 01E7
    ::L01E7::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L01FE
        end
    -- 01EC
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L01F6
        end
    -- 01F1
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L01FE
    -- 01F6
    ::L01F6::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 01FE
    ::L01FE::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c8) == (a1)) and 1 or 0))) == 0) then
            goto L020B
        end
    -- 0206
    RET = i16(2)
    do
        return RET
    end
    -- 020B
    ::L020B::
    RET = i16(1)
    return RET
end

-- the subroutine at 0211
function M.level19_inf_sub_0211(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local ctx = {}
    -- 0211
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, a5, a6, ctx))
    return RET
end

-- the subroutine at 021D
function M.level19_inf_sub_021D(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local ctx = {}
    -- 021D
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, a5, a6, ctx))
    return RET
end

-- the subroutine at 0229
function M.level19_inf_sub_0229(bp, sb, ra)
    local F = M.frame(553)
    local c11, c12, p14, v10, v13, v15, v9
    local ctx = {}
    -- 0229
    ctx = {}
    RET = i16(olol_suspendMonster(0, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(1, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(2, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(3, ctx))
    v9 = M.level19_inf_sub_021D(116, 192, 64, 3, 0, 3, (bp - 9), bp, 575)
    -- 023F
    v10 = M.level19_inf_sub_021D(116, 192, 192, 3, 1, 3, (bp - 9), bp, 586)
    -- 024A
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c11 = F.l1
    c12 = F.l1
    v13 = M.level19_inf_sub_0211(147, 64, 192, 0, c11, 3, (bp - 9), bp, 606)
    -- 025E
    p14 = c12
    if ((((((c12) == (2)) and 1 or 0))) == 0) then
            goto L0266
        end
    -- 0264
    F.l1 = i16(-1)
    p14 = F.l1
    -- 0266
    ::L0266::
    v15 = M.level19_inf_sub_0211(147, 192, 192, 0, i16((p14) + (1)), 3, (bp - 9), bp, 627)
    -- 0273
    ctx = {}
    RET = i16(olol_setWallType(117, 3, 56, ctx))
    return RET
end

-- the subroutine at 027B
function M.level19_inf_sub_027B(bp, sb, ra)
    local ctx = {}
    -- 027B
    ctx = {}
    RET = i16(olol_moveBlockObjects(38, 37, 19, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(39, 38, 19, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(71, 39, 19, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(103, 71, 19, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(102, 103, 19, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(101, 102, 19, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(69, 101, 19, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(37, 69, 19, 0, 0, 1, ctx))
    return RET
end

-- the subroutine at 02BC
function M.level19_inf_sub_02BC(bp, sb, ra)
    local ctx = {}
    -- 02BC
    return RET
end

-- the subroutine at 02BD
function M.level19_inf_sub_02BD(a1, bp, sb, ra)
    local F = M.frame(701)
    local c16, c4
    local ctx = {}
    -- 02BD
    ctx = {}
    RET = i16(olol_getItemOnPos(a1, -1, -1, 1, ctx))
    F.l1 = i16(RET)
    -- 02C6
    ::L02C6::
    if ((((((F.l1) ~= (0)) and 1 or 0))) == 0) then
            goto L02DE
        end
    -- 02CB
    c16 = F.l1
    c4 = F.l1
    ctx = {}
    RET = i16(olol_placeMoveLevelItem(F.l1, 19, 165, 0, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_getItemOnPos(a1, -1, -1, 1, ctx))
    F.l1 = i16(RET)
            goto L02C6
    -- 02DE
    ::L02DE::
    return RET
end

-- the subroutine at 02E2
function M.level19_inf_sub_02E2(a1, bp, sb, ra)
    local ctx = {}
    -- 02E2
    ctx = {}
    RET = i16(olol_getItemPara(a1, 4, ctx))
    a1 = i16(RET)
    if ((((((((((((((((((a1) == (16)) and 1 or 0))) ~= 0) or ((((((a1) == (17)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((a1) == (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((a1) == (19)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02FC
        end
    -- 02F9
    RET = i16(1)
    do
        return RET
    end
    -- 02FC
    ::L02FC::
    RET = i16(0)
    return RET
end

-- the subroutine at 0300
function M.level19_inf_sub_0300(bp, sb, ra)
    local v17, v18, v19, v20, v21, v22, v23, v24
    local ctx = {}
    -- 0300
    ctx = {}
    RET = i16(olol_getItemOnPos(134, -1, -1, 1, ctx))
    R[7] = i16(RET)
    v17 = M.level19_inf_sub_02E2(R[7], (bp - 3), bp, 780)
    -- 030C
    if ((v17) == 0) then
            goto L036D
        end
    -- 0310
    ctx = {}
    RET = i16(olol_getItemOnPos(70, -1, -1, 1, ctx))
    R[7] = i16(RET)
    v18 = M.level19_inf_sub_02E2(R[7], (bp - 3), bp, 795)
    -- 031B
    if ((v18) == 0) then
            goto L036D
        end
    -- 031F
    ctx = {}
    RET = i16(olol_getItemOnPos(68, -1, -1, 1, ctx))
    R[7] = i16(RET)
    v19 = M.level19_inf_sub_02E2(R[7], (bp - 3), bp, 810)
    -- 032A
    if ((v19) == 0) then
            goto L036D
        end
    -- 032E
    ctx = {}
    RET = i16(olol_getItemOnPos(6, -1, -1, 1, ctx))
    R[7] = i16(RET)
    v20 = M.level19_inf_sub_02E2(R[7], (bp - 3), bp, 825)
    -- 0339
    if ((v20) == 0) then
            goto L036D
        end
    -- 033D
    ctx = {}
    RET = i16(olol_setWallType(134, 0, 76, ctx))
    ctx = {}
    RET = i16(olol_setWallType(68, 1, 77, ctx))
    ctx = {}
    RET = i16(olol_setWallType(6, 2, 78, ctx))
    ctx = {}
    RET = i16(olol_setWallType(70, 1, 79, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(329, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(330, 1, ctx))
    v21 = M.level19_inf_sub_02BD(6, (bp - 3), bp, 863)
    -- 035F
    v22 = M.level19_inf_sub_02BD(70, (bp - 3), bp, 867)
    -- 0363
    v23 = M.level19_inf_sub_02BD(134, (bp - 3), bp, 872)
    -- 0368
    v24 = M.level19_inf_sub_02BD(68, (bp - 3), bp, 876)
    -- 036C
    -- 036D
    ::L036D::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level19_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 036F
    ctx = {}
    RET = i16(olol_setMusicTrack(290, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, 70, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level19_inf_f1025(bp, sb, ra)
    local v25
    local ctx = {}
    -- 0379
    ctx = {}
    RET = i16(olol_setGameFlag(331, 1, ctx))
    v25 = M.level19_inf_sub_027B((bp - 2), bp, 896)
    -- 0380
    return RET
end

-- the function 166: the mask of the trigger 0x0083
function M.level19_inf_f166(bp, sb, ra)
    local v26
    local ctx = {}
    -- 0382
    v26 = M.level19_inf_sub_00E1(166, 198, 0, 18, 417, (bp - 7), bp, 908)
    -- 038C
    return RET
end

-- the function 137: the mask of the trigger 0x0040
function M.level19_inf_f137(bp, sb, ra)
    local v27
    local ctx = {}
    -- 038F
    v27 = M.level19_inf_sub_015B(194, 138, 0, -2, 0, -1, (bp - 8), bp, 921)
    -- 0399
    if ((((((v27) == (2)) and 1 or 0))) == 0) then
            goto L03A5
        end
    -- 039F
    ctx = {}
    RET = i16(olol_setWallType(137, 0, 66, ctx))
    -- 03A5
    ::L03A5::
    return RET
end

-- the subroutine at 03A6
function M.level19_inf_sub_03A6(a1, bp, sb, ra)
    local F = M.frame(934)
    local v28, v29
    local ctx = {}
    -- 03A6
    ctx = {}
    RET = i16(olol_testGameFlag(359, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0417
        end
    -- 03B0
    if ((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03FF
        end
    -- 03B9
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L03FF
        end
    -- 03BF
    ctx = {}
    RET = i16(olol_loadSoundFile(-1, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 1, 1, 0, i16((1) | (2)), 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(0, 0, 112, 0, 8, i16((i16((i16((32) | (4))) | (1))) | (8)), ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(-1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(128, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 5, 8, ctx))
    v28 = M.level19_inf_sub_00B4(0, 0, 2, 0, (bp - 7), bp, 1007)
    -- 03EF
    ctx = {}
    RET = i16(olol_playSoundEffect(94, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 14, 29, 8, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    -- 03FF
    ::L03FF::
    if ((((((((((R[0]) == (4)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16384)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0417
        end
    -- 0409
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L0417
        end
    -- 040D
    ctx = {}
    RET = i16(olol_loadSoundFile(290, ctx))
    v29 = M.level19_inf_sub_002B((bp - 3), bp, 1043)
    -- 0413
    ctx = {}
    RET = i16(olol_playMusicTrack(290, ctx))
    -- 0417
    ::L0417::
    return RET
end

-- the subroutine at 0419
function M.level19_inf_sub_0419(bp, sb, ra)
    local v30, v31, v32
    local ctx = {}
    -- 0419
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L044F
        end
    -- 041D
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(114, 66, 165, 104, ctx))
    if ((RET) == 0) then
            goto L044F
        end
    -- 0427
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L0433
        end
    -- 042B
    v30 = M.level19_inf_sub_00C1(0, 9, 0, 0, (bp - 6), bp, 1073)
    -- 0431
            goto L044F
    -- 0433
    ::L0433::
    ctx = {}
    RET = i16(olol_loadSoundFile(290, ctx))
    ctx = {}
    RET = i16(olol_createHandItem(260, 0, 0, ctx))
    v31 = M.level19_inf_sub_002B((bp - 2), bp, 1087)
    -- 043F
    v32 = M.level19_inf_sub_00C1(0, 1, 0, 0, (bp - 6), bp, 1093)
    -- 0445
    ctx = {}
    RET = i16(olol_playMusicTrack(290, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(359, 1, ctx))
    -- 044F
    ::L044F::
    return RET
end

-- the function 170: the mask of the trigger 0x4016
function M.level19_inf_f170(bp, sb, ra)
    local v33
    local ctx = {}
    -- 0451
    v33 = M.level19_inf_sub_03A6(2, (bp - 3), bp, 1108)
    -- 0454
    return RET
end

-- the function 202: the mask of the trigger 0x0040
function M.level19_inf_f202(bp, sb, ra)
    local v34
    local ctx = {}
    -- 0457
    v34 = M.level19_inf_sub_0419((bp - 2), bp, 1113)
    -- 0459
    return RET
end

-- the function 204: the mask of the trigger 0x4016
function M.level19_inf_f204(bp, sb, ra)
    local v35
    local ctx = {}
    -- 045B
    v35 = M.level19_inf_sub_03A6(1, (bp - 3), bp, 1118)
    -- 045E
    return RET
end

-- the function 205: the mask of the trigger 0x0040
function M.level19_inf_f205(bp, sb, ra)
    local v36
    local ctx = {}
    -- 0461
    v36 = M.level19_inf_sub_0419((bp - 2), bp, 1123)
    -- 0463
    return RET
end

-- the function 172: the mask of the trigger 0x4016
function M.level19_inf_f172(bp, sb, ra)
    local v37
    local ctx = {}
    -- 0465
    v37 = M.level19_inf_sub_03A6(0, (bp - 3), bp, 1128)
    -- 0468
    return RET
end

-- the function 140: the mask of the trigger 0x0040
function M.level19_inf_f140(bp, sb, ra)
    local v38
    local ctx = {}
    -- 046B
    v38 = M.level19_inf_sub_0419((bp - 2), bp, 1133)
    -- 046D
    return RET
end

-- the function 229: the mask of the trigger 0x0002
function M.level19_inf_f229(bp, sb, ra)
    local ctx = {}
    -- 046F
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(328, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0484
        end
    -- 047B
    ctx = {}
    RET = i16(olol_setGameFlag(328, 1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(179, ctx))
    -- 0484
    ::L0484::
    return RET
end

-- the function 117: the mask of the trigger 0x0040
function M.level19_inf_f117(bp, sb, ra)
    local ctx = {}
    -- 0486
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_setWallType(117, 3, 0, ctx))
    return RET
end

-- the function 118: the mask of the trigger 0x0083
function M.level19_inf_f118(bp, sb, ra)
    local c7, v39, v40
    local ctx = {}
    -- 0490
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0497
        end
    -- 0495
    v39 = M.level19_inf_sub_0229((bp - 2), bp, 1175)
    -- 0497
    ::L0497::
    v40 = M.level19_inf_sub_0129(118, 19, 198, 2, (bp - 6), bp, 1182)
    -- 049E
    ctx = {}
    RET = i16(olol_testGameFlag(332, ctx))
    c7 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(333, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04BA
        end
    -- 04B0
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(-1, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(332, 1, ctx))
    -- 04BA
    ::L04BA::
    return RET
end

-- the function 73: the mask of the trigger 0x0083
function M.level19_inf_f73(bp, sb, ra)
    local c7, v41
    local ctx = {}
    -- 04BC
    ctx = {}
    RET = i16(olol_testGameFlag(329, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L04CD
        end
    -- 04C5
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c7 = RET
    v41 = M.level19_inf_sub_0129(73, 19, 115, c7, (bp - 6), bp, 1228)
    -- 04CC
    -- 04CD
    ::L04CD::
    return RET
end

-- the function 37: the mask of the trigger 0x0108
function M.level19_inf_f37(bp, sb, ra)
    local v42
    local ctx = {}
    -- 04CF
    v42 = M.level19_inf_sub_02BC((bp - 2), bp, 1233)
    -- 04D1
    return RET
end

-- the function 69: the mask of the trigger 0x0118
function M.level19_inf_f69(bp, sb, ra)
    local v43
    local ctx = {}
    -- 04D3
    v43 = M.level19_inf_sub_02BC((bp - 2), bp, 1237)
    -- 04D5
    return RET
end

-- the function 101: the mask of the trigger 0x0108
function M.level19_inf_f101(bp, sb, ra)
    local v44
    local ctx = {}
    -- 04D7
    v44 = M.level19_inf_sub_02BC((bp - 2), bp, 1241)
    -- 04D9
    return RET
end

-- the function 6: the mask of the trigger 0x0180
function M.level19_inf_f6(bp, sb, ra)
    local v45
    local ctx = {}
    -- 04DB
    v45 = M.level19_inf_sub_0300((bp - 2), bp, 1245)
    -- 04DD
    return RET
end

-- the function 38: the mask of the trigger 0x0118
function M.level19_inf_f38(bp, sb, ra)
    local v46
    local ctx = {}
    -- 04DF
    v46 = M.level19_inf_sub_02BC((bp - 2), bp, 1249)
    -- 04E1
    return RET
end

-- the function 70: the mask of the trigger 0x0180
function M.level19_inf_f70(bp, sb, ra)
    local v47
    local ctx = {}
    -- 04E3
    v47 = M.level19_inf_sub_0300((bp - 2), bp, 1253)
    -- 04E5
    return RET
end

-- the function 102: the mask of the trigger 0x0118
function M.level19_inf_f102(bp, sb, ra)
    local v48
    local ctx = {}
    -- 04E7
    v48 = M.level19_inf_sub_02BC((bp - 2), bp, 1257)
    -- 04E9
    return RET
end

-- the function 134: the mask of the trigger 0x0180
function M.level19_inf_f134(bp, sb, ra)
    local v49
    local ctx = {}
    -- 04EB
    v49 = M.level19_inf_sub_0300((bp - 2), bp, 1261)
    -- 04ED
    return RET
end

-- the function 39: the mask of the trigger 0x0108
function M.level19_inf_f39(bp, sb, ra)
    local v50
    local ctx = {}
    -- 04EF
    v50 = M.level19_inf_sub_02BC((bp - 2), bp, 1265)
    -- 04F1
    return RET
end

-- the function 103: the mask of the trigger 0x0108
function M.level19_inf_f103(bp, sb, ra)
    local v51
    local ctx = {}
    -- 04F3
    v51 = M.level19_inf_sub_02BC((bp - 2), bp, 1269)
    -- 04F5
    return RET
end

-- the function 71: the mask of the trigger 0x0118
function M.level19_inf_f71(bp, sb, ra)
    local v52
    local ctx = {}
    -- 04F7
    v52 = M.level19_inf_sub_02BC((bp - 2), bp, 1273)
    -- 04F9
    return RET
end

-- the function 68: the mask of the trigger 0x01C0
function M.level19_inf_f68(bp, sb, ra)
    local v53
    local ctx = {}
    -- 04FB
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0506
        end
    -- 0500
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 2, ctx))
            goto L0508
    -- 0506
    ::L0506::
    v53 = M.level19_inf_sub_0300((bp - 2), bp, 1288)
    -- 0508
    ::L0508::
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
    { name = "level19_inf_main", kind = "main", index = -1, formals = 4, frame = 3 },
    { name = "level19_inf_sub_002B", kind = "subroutine", index = 43, formals = 0, frame = 3 },
    { name = "level19_inf_sub_0032", kind = "subroutine", index = 50, formals = 3, frame = 3 },
    { name = "level19_inf_sub_0084", kind = "subroutine", index = 132, formals = 5, frame = 3 },
    { name = "level19_inf_sub_009B", kind = "subroutine", index = 155, formals = 6, frame = 3 },
    { name = "level19_inf_sub_00B4", kind = "subroutine", index = 180, formals = 4, frame = 3 },
    { name = "level19_inf_sub_00C1", kind = "subroutine", index = 193, formals = 4, frame = 3 },
    { name = "level19_inf_sub_00E1", kind = "subroutine", index = 225, formals = 5, frame = 3 },
    { name = "level19_inf_sub_0129", kind = "subroutine", index = 297, formals = 4, frame = 3 },
    { name = "level19_inf_sub_015B", kind = "subroutine", index = 347, formals = 6, frame = 3 },
    { name = "level19_inf_sub_0211", kind = "subroutine", index = 529, formals = 6, frame = 3 },
    { name = "level19_inf_sub_021D", kind = "subroutine", index = 541, formals = 6, frame = 3 },
    { name = "level19_inf_sub_0229", kind = "subroutine", index = 553, formals = 0, frame = 3 },
    { name = "level19_inf_sub_027B", kind = "subroutine", index = 635, formals = 0, frame = 3 },
    { name = "level19_inf_sub_02BC", kind = "subroutine", index = 700, formals = 0, frame = 3 },
    { name = "level19_inf_sub_02BD", kind = "subroutine", index = 701, formals = 1, frame = 3 },
    { name = "level19_inf_sub_02E2", kind = "subroutine", index = 738, formals = 1, frame = 3 },
    { name = "level19_inf_sub_0300", kind = "subroutine", index = 768, formals = 0, frame = 3 },
    { name = "level19_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level19_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level19_inf_f166", kind = "function", index = 166, formals = 0, frame = 3 },
    { name = "level19_inf_f137", kind = "function", index = 137, formals = 0, frame = 3 },
    { name = "level19_inf_sub_03A6", kind = "subroutine", index = 934, formals = 1, frame = 3 },
    { name = "level19_inf_sub_0419", kind = "subroutine", index = 1049, formals = 0, frame = 3 },
    { name = "level19_inf_f170", kind = "function", index = 170, formals = 0, frame = 3 },
    { name = "level19_inf_f202", kind = "function", index = 202, formals = 0, frame = 3 },
    { name = "level19_inf_f204", kind = "function", index = 204, formals = 0, frame = 3 },
    { name = "level19_inf_f205", kind = "function", index = 205, formals = 0, frame = 3 },
    { name = "level19_inf_f172", kind = "function", index = 172, formals = 0, frame = 3 },
    { name = "level19_inf_f140", kind = "function", index = 140, formals = 0, frame = 3 },
    { name = "level19_inf_f229", kind = "function", index = 229, formals = 0, frame = 3 },
    { name = "level19_inf_f117", kind = "function", index = 117, formals = 0, frame = 3 },
    { name = "level19_inf_f118", kind = "function", index = 118, formals = 0, frame = 3 },
    { name = "level19_inf_f73", kind = "function", index = 73, formals = 0, frame = 3 },
    { name = "level19_inf_f37", kind = "function", index = 37, formals = 0, frame = 3 },
    { name = "level19_inf_f69", kind = "function", index = 69, formals = 0, frame = 3 },
    { name = "level19_inf_f101", kind = "function", index = 101, formals = 0, frame = 3 },
    { name = "level19_inf_f6", kind = "function", index = 6, formals = 0, frame = 3 },
    { name = "level19_inf_f38", kind = "function", index = 38, formals = 0, frame = 3 },
    { name = "level19_inf_f70", kind = "function", index = 70, formals = 0, frame = 3 },
    { name = "level19_inf_f102", kind = "function", index = 102, formals = 0, frame = 3 },
    { name = "level19_inf_f134", kind = "function", index = 134, formals = 0, frame = 3 },
    { name = "level19_inf_f39", kind = "function", index = 39, formals = 0, frame = 3 },
    { name = "level19_inf_f103", kind = "function", index = 103, formals = 0, frame = 3 },
    { name = "level19_inf_f71", kind = "function", index = 71, formals = 0, frame = 3 },
    { name = "level19_inf_f68", kind = "function", index = 68, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "CRUCIBLE",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [166] = 131,
    [137] = 64,
    [170] = 16406,
    [202] = 64,
    [204] = 16406,
    [205] = 64,
    [172] = 16406,
    [140] = 64,
    [229] = 2,
    [117] = 64,
    [118] = 131,
    [73] = 131,
    [37] = 264,
    [69] = 280,
    [101] = 264,
    [6] = 384,
    [38] = 280,
    [70] = 384,
    [102] = 280,
    [134] = 384,
    [39] = 264,
    [103] = 264,
    [71] = 280,
    [68] = 448,
}

return M
