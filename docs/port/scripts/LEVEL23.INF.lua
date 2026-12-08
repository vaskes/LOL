-- Lands of Lore: the script LEVEL23.INF (the pack L23.PAK)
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
function M.level23_inf_main(bp, sb, ra)
    local c1, c2
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_testGameFlag(404, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_testGameFlag(405, ctx))
    c2 = ((((c1) ~= 0) and ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(406, ctx))
    if ((((((c2) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L001A
        end
    -- 0013
    ctx = {}
    RET = i16(olol_setWallType(162, -1, 40, ctx))
            goto L0020
    -- 001A
    ::L001A::
    ctx = {}
    RET = i16(olol_setWallType(162, -1, 0, ctx))
    -- 0020
    ::L0020::
    return RET
end

-- the subroutine at 0021
function M.level23_inf_sub_0021(a1, a2, a3, bp, sb, ra)
    local c3, c4
    local ctx = {}
    -- 0021
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (47)) and 1 or 0))) == 0) then
            goto L0033
        end
    -- 002D
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
            goto L0063
    -- 0033
    ::L0033::
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 47, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L0063
        end
    -- 0049
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c4 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
    -- 0063
    ::L0063::
    return RET
end

-- the subroutine at 0064
function M.level23_inf_sub_0064(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local ctx = {}
    -- 0064
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0073
        end
    -- 006A
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0073
    ::L0073::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0092
        end
    -- 007D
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
            goto L00AB
    -- 0092
    ::L0092::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L00A6
        end
    -- 0097
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a6, ctx))
            goto L00AB
    -- 00A6
    ::L00A6::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 00AB
    ::L00AB::
    return RET
end

-- the subroutine at 00AC
function M.level23_inf_sub_00AC(a1, a2, a3, bp, sb, ra)
    local c5
    local ctx = {}
    -- 00AC
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L00BB
        end
    -- 00B2
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 00BB
    ::L00BB::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L00CE
        end
    -- 00C0
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c5 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
    -- 00CE
    ::L00CE::
    return RET
end

-- the subroutine at 00CF
function M.level23_inf_sub_00CF(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 00CF
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a4, 1, 0, a3, 0, ctx))
    if ((((((a2) == (1)) and 1 or 0))) == 0) then
            goto L00F0
        end
    -- 00EC
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 00F0
    ::L00F0::
    if ((((((a2) == (2)) and 1 or 0))) == 0) then
            goto L00F9
        end
    -- 00F5
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    -- 00F9
    ::L00F9::
    return RET
end

-- the subroutine at 00FA
function M.level23_inf_sub_00FA(a1, bp, sb, ra)
    local ctx = {}
    -- 00FA
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 128, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(1, 1, 1, 0, 0, 0, ctx))
    return RET
end

-- the subroutine at 0114
function M.level23_inf_sub_0114(bp, sb, ra)
    local ctx = {}
    -- 0114
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    return RET
end

-- the subroutine at 011B
function M.level23_inf_sub_011B(a1, a2, a3, bp, sb, ra)
    local F = M.frame(283)
    local p6
    local ctx = {}
    -- 011B
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0129
        end
    -- 0123
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 26, -1, -1, ctx))
    -- 0129
    ::L0129::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0134
        end
    -- 012E
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 27, -1, -1, ctx))
    -- 0134
    ::L0134::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L013C
        end
    -- 0139
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 013C
    ::L013C::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0151
        end
    -- 0141
    ::L0141::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L014E
        end
    -- 0146
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L014D
        end
    -- 014C
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 014D
    ::L014D::
            goto L0141
    -- 014E
    ::L014E::
    F.l1 = i16(R[7])
    p6 = F.l1
            goto L0163
    -- 0151
    ::L0151::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L015D
        end
    -- 015A
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 015D
    ::L015D::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p6 = F.l1
    -- 0163
    ::L0163::
    if ((a3) == 0) then
            goto L0167
        end
    -- 0166
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 0167
    ::L0167::
    RET = i16(p6)
    return RET
end

-- the subroutine at 016D
function M.level23_inf_sub_016D(a1, a2, a3, a4, a5, bp, sb, ra)
    local v7
    local ctx = {}
    -- 016D
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L017A
        end
    -- 0175
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 017A
    ::L017A::
    v7 = M.level23_inf_sub_011B(a1, a2, a3, (bp - 5), bp, 383)
    -- 017F
    RET = i16(v7)
    return RET
end

-- the subroutine at 0184
function M.level23_inf_sub_0184(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(388)
    local c9, v8
    local ctx = {}
    -- 0184
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v8 = M.level23_inf_sub_016D(a4, a1, a5, a3, a6, (bp - 8), bp, 401)
    -- 0191
    F.l1 = i16(v8)
    c9 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c9)
    return RET
end

-- the subroutine at 019D
function M.level23_inf_sub_019D(a1, a2, a3, a4, bp, sb, ra)
    local v10
    local ctx = {}
    -- 019D
    v10 = M.level23_inf_sub_0184(0, a1, a2, a3, 1, a4, (bp - 8), bp, 421)
    -- 01A5
    RET = i16(v10)
    return RET
end

-- the subroutine at 01AA
function M.level23_inf_sub_01AA(a1, a2, a3, a4, bp, sb, ra)
    local v11
    local ctx = {}
    -- 01AA
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L01B9
        end
    -- 01AF
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 01B9
    ::L01B9::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v11 = M.level23_inf_sub_011B(a3, -1, 1, (bp - 5), bp, 453)
    -- 01C5
    RET = i16(v11)
    return RET
end

-- the subroutine at 01CA
function M.level23_inf_sub_01CA(a1, a2, a3, a4, bp, sb, ra)
    local v12
    local ctx = {}
    -- 01CA
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 2, a2, ctx))
    v12 = M.level23_inf_sub_011B(a3, -1, 1, (bp - 5), bp, 470)
    -- 01D6
    RET = i16(v12)
    return RET
end

-- the subroutine at 01DB
function M.level23_inf_sub_01DB(a1, bp, sb, ra)
    local ctx = {}
    -- 01DB
    ctx = {}
    RET = i16(olol_testGameFlag(408, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L01E7
        end
    -- 01E4
    ctx = {}
    RET = i16(olol_deleteMonstersFromBlock(a1, ctx))
    -- 01E7
    ::L01E7::
    return RET
end

-- the subroutine at 01E8
function M.level23_inf_sub_01E8(bp, sb, ra)
    local ctx = {}
    -- 01E8
    R[7] = i16(0)
    ctx = {}
    RET = i16(olol_findAssignedMonster(105, -1, ctx))
    if ((((((RET) ~= (-1)) and 1 or 0))) == 0) then
            goto L01F7
        end
    -- 01F3
    R[7] = i16(i16((R[7]) | (4)))
    -- 01F7
    ::L01F7::
    ctx = {}
    RET = i16(olol_findAssignedMonster(369, -1, ctx))
    if ((((((RET) ~= (-1)) and 1 or 0))) == 0) then
            goto L0205
        end
    -- 0201
    R[7] = i16(i16((R[7]) | (2)))
    -- 0205
    ::L0205::
    ctx = {}
    RET = i16(olol_findAssignedMonster(121, -1, ctx))
    if ((((((RET) ~= (-1)) and 1 or 0))) == 0) then
            goto L0212
        end
    -- 020E
    R[7] = i16(i16((R[7]) | (1)))
    -- 0212
    ::L0212::
    ctx = {}
    RET = i16(olol_setWallType(81, 2, i16((51) + (R[7])), ctx))
    return RET
end

-- the subroutine at 021A
function M.level23_inf_sub_021A(bp, sb, ra)
    local ctx = {}
    -- 021A
    ctx = {}
    RET = i16(olol_setGlobalVar(12, 1, 0, ctx))
    return RET
end

-- the subroutine at 0220
function M.level23_inf_sub_0220(bp, sb, ra)
    local ctx = {}
    -- 0220
    ctx = {}
    RET = i16(olol_setGlobalVar(12, 0, 0, ctx))
    return RET
end

-- the subroutine at 0226
function M.level23_inf_sub_0226(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 0226
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) ~= (40)) and 1 or 0))) == 0) then
            goto L0232
        end
    -- 022F
    RET = i16(0)
    do
        return RET
    end
    -- 0232
    ::L0232::
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0246
        end
    -- 0238
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a2, 23, 1, 0, 1, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0246
    ::L0246::
    ctx = {}
    RET = i16(olol_getItemOnPos(a1, -1, -1, 1, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L025C
        end
    -- 0251
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a2, 23, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    -- 025C
    ::L025C::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0277
        end
    -- 0261
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a3, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a2, ctx))
    ctx = {}
    RET = i16(olol_crossFadeScene(ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0277
    ::L0277::
    RET = i16(0)
    return RET
end

-- the subroutine at 027B
function M.level23_inf_sub_027B(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(635)
    local c13
    local ctx = {}
    -- 027B
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L028D
        end
    -- 0284
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 24, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 028D
    ::L028D::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02A9
        end
    -- 029D
    c13 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c13
    RET = i16(olol_playCharacterScriptChat(1, 0, 23, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 02A9
    ::L02A9::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L02B5
        end
    -- 02AE
    c13 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L02BB
    -- 02B5
    ::L02B5::
    c13 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 02BB
    ::L02BB::
    if ((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L02D6
        end
    -- 02CC
    ctx = {}
    ctx[1] = c13
    RET = i16(olol_playCharacterScriptChat(1, 0, 22, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 02D6
    ::L02D6::
    if ((((((c13) == (245)) and 1 or 0))) == 0) then
            goto L0306
        end
    -- 02DC
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L02EE
        end
    -- 02E1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c13
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 02EE
    ::L02EE::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L0305
        end
    -- 02F7
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c13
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
    -- 0305
    ::L0305::
            goto L0307
    -- 0306
    ::L0306::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 0307
    ::L0307::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L031E
        end
    -- 030C
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L0316
        end
    -- 0311
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L031E
    -- 0316
    ::L0316::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 031E
    ::L031E::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c13) == (a1)) and 1 or 0))) == 0) then
            goto L032B
        end
    -- 0326
    RET = i16(2)
    do
        return RET
    end
    -- 032B
    ::L032B::
    RET = i16(1)
    return RET
end

-- the subroutine at 0331
function M.level23_inf_sub_0331(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(817)
    local c1, c14, c15
    local ctx = {}
    -- 0331
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L033E
        end
    -- 033A
    RET = i16(0)
    do
        return RET
    end
    -- 033E
    ::L033E::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c14 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L045B
        end
    -- 034A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c14) == (32)) and 1 or 0))) ~= 0) or ((((((c14) == (35)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0412
        end
    -- 035C
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L03A8
        end
    -- 0362
    if ((a4) == 0) then
            goto L039B
        end
    -- 0365
    c15 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0387
        end
    -- 036E
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c14) == (32)) and 1 or 0))) == 0) then
            goto L037C
        end
    -- 0376
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
            goto L0381
    -- 037C
    ::L037C::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 0381
    ::L0381::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0396
    -- 0387
    ::L0387::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c15
    ctx[5] = c14
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0396
    ::L0396::
    RET = i16(0)
    do
        return RET
    end
    -- 039B
    ::L039B::
    c15 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c15
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 03A8
    ::L03A8::
    if ((((((((((F.l2) == (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03CE
        end
    -- 03B1
    c15 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c14) == (32)) and 1 or 0))) == 0) then
            goto L03C0
        end
    -- 03BA
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
            goto L03C5
    -- 03C0
    ::L03C0::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 03C5
    ::L03C5::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 03CE
    ::L03CE::
    c15 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L03E2
        end
    -- 03D8
    ctx = {}
    ctx[1] = c15
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 03E2
    ::L03E2::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c14) == (32)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03FD
        end
    -- 03F2
    ctx = {}
    ctx[1] = c15
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0403
    -- 03FD
    ::L03FD::
    ctx = {}
    ctx[1] = c15
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    -- 0403
    ::L0403::
    if ((((((0) < (c15)) and 1 or 0))) == 0) then
            goto L040D
        end
    -- 0408
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 040D
    ::L040D::
    RET = i16(0)
    do
        return RET
    end
    -- 0412
    ::L0412::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0421
        end
    -- 0417
    c15 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c14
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
    -- 0421
    ::L0421::
    c15 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0442
        end
    -- 042C
    if ((((((c14) == (33)) and 1 or 0))) == 0) then
            goto L0438
        end
    -- 0431
    ctx = {}
    ctx[1] = c15
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L043E
    -- 0438
    ::L0438::
    ctx = {}
    ctx[1] = c15
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 043E
    ::L043E::
    RET = i16(0)
    do
        return RET
    end
    -- 0442
    ::L0442::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L044F
        end
    -- 0449
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L0456
    -- 044F
    ::L044F::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 0456
    ::L0456::
    RET = i16(R[7])
    do
        return RET
    end
    -- 045B
    ::L045B::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L04D3
        end
    -- 0461
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L04D3
        end
    -- 046A
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L04A9
        end
    -- 0477
    if ((((((c14) == (32)) and 1 or 0))) == 0) then
            goto L049A
        end
    -- 047C
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L0490
        end
    -- 0481
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0499
    -- 0490
    ::L0490::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 35, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0499
    ::L0499::
            goto L04A8
    -- 049A
    ::L049A::
    if ((((((c14) == (33)) and 1 or 0))) == 0) then
            goto L04A8
        end
    -- 049F
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 04A8
    ::L04A8::
            goto L04B5
    -- 04A9
    ::L04A9::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 04B5
    ::L04B5::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c1 = ((((RET) ~= (32)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04D0
        end
    -- 04C6
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L04D3
    -- 04D0
    ::L04D0::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 04D3
    ::L04D3::
    RET = i16(0)
    return RET
end

-- the subroutine at 04D9
function M.level23_inf_sub_04D9(a1, a2, a3, bp, sb, ra)
    local c3, c4
    local ctx = {}
    -- 04D9
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (47)) and 1 or 0))) == 0) then
            goto L050A
        end
    -- 04E2
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0502
        end
    -- 04E7
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c4 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L050A
    -- 0502
    ::L0502::
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    -- 050A
    ::L050A::
    return RET
end

-- the subroutine at 0547
function M.level23_inf_sub_0547(a1, a2, bp, sb, ra)
    local c1
    local ctx = {}
    -- 0547
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L056B
        end
    -- 0550
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((a2) <= (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0567
        end
    -- 055C
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 28, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 0567
    ::L0567::
    RET = i16(0)
    do
        return RET
    end
    -- 056B
    ::L056B::
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    c1 = ((((((((R[0]) == (8)) and 1 or 0))) ~= 0) and ((((((((((a2) > (RET)) and 1 or 0))) ~= 0) or ((((((a2) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c1) ~= 0) or ((((((((((R[0]) == (256)) and 1 or 0))) ~= 0) and ((((((((((a2) > (RET)) and 1 or 0))) ~= 0) or ((((((a2) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0596
        end
    -- 058B
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 27, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 0596
    ::L0596::
    RET = i16(1)
    return RET
end

-- the function 1028: the mask of the trigger 0xFFFF
function M.level23_inf_f1028(bp, sb, ra)
    local ctx = {}
    -- 059B
    ctx = {}
    RET = i16(olol_setGameFlag(577, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(0, 1, 0, ctx))
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level23_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 05A7
    ctx = {}
    RET = i16(olol_setMusicTrack(268, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((120) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((180) * (60)), ctx))
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level23_inf_f1026(bp, sb, ra)
    local c16, c17, c18, c19
    local ctx = {}
    -- 05BA
    ctx = {}
    RET = i16(olol_testGameFlag(419, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05C4
        end
    -- 05C3
    do
        return RET
    end
    -- 05C4
    ::L05C4::
    ctx = {}
    RET = i16(olol_testGameFlag(408, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0619
        end
    -- 05CD
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c16 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(591, 192, 192, 2, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(591, 64, 64, 2, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c18 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(520, 64, 64, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(520, 192, 192, 1, 1, i16((RET) - (1)), 4, ctx))
    -- 0619
    ::L0619::
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level23_inf_f1025(bp, sb, ra)
    local c16, c17, c18, c19, c20, c21
    local ctx = {}
    -- 061B
    ctx = {}
    RET = i16(olol_testGameFlag(419, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0625
        end
    -- 0624
    do
        return RET
    end
    -- 0625
    ::L0625::
    ctx = {}
    RET = i16(olol_testGameFlag(408, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L06A1
        end
    -- 062E
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c16 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(659, 64, 64, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(659, 194, 194, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c18 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(344, 194, 194, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(344, 64, 64, 3, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c20 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(732, 64, 194, 2, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c21 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(732, 64, 194, 2, 1, i16((RET) - (1)), 4, ctx))
            goto L06C7
    -- 06A1
    ::L06A1::
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c16 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(12, 128, 128, 1, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(22, 128, 128, 3, 2, i16((RET) - (1)), 4, ctx))
    -- 06C7
    ::L06C7::
    return RET
end

-- the function 1009: the mask of the trigger 0x0083
function M.level23_inf_f1009(bp, sb, ra)
    local v22
    local ctx = {}
    -- 06C9
    v22 = M.level23_inf_sub_0064(1009, 977, 2, 22, 59, 2, (bp - 8), bp, 1747)
    -- 06D3
    return RET
end

-- the function 939: the mask of the trigger 0x0040
function M.level23_inf_f939(bp, sb, ra)
    local ctx = {}
    -- 06D6
    ctx = {}
    RET = i16(olol_getWallType(906, 1, ctx))
    if ((((((RET) ~= (31)) and 1 or 0))) == 0) then
            goto L06E9
        end
    -- 06E0
    ctx = {}
    RET = i16(olol_setWallType(906, 1, 31, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 06E9
    ::L06E9::
    return RET
end

-- the function 784: the mask of the trigger 0x0080
function M.level23_inf_f784(bp, sb, ra)
    local ctx = {}
    -- 06EB
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (255)) and 1 or 0))) == 0) then
            goto L0708
        end
    -- 06F5
    ctx = {}
    RET = i16(olol_getWallType(852, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0708
        end
    -- 06FF
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(852, -1, 0, ctx))
    -- 0708
    ::L0708::
    return RET
end

-- the function 780: the mask of the trigger 0x0083
function M.level23_inf_f780(bp, sb, ra)
    local F = M.frame(1802)
    local c32, c33, c34, p36, p37, v23, v24, v25, v26, v27, v28, v29, v30, v31, v35
    local ctx = {}
    -- 070A
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L071D
        end
    -- 0711
    ctx = {}
    RET = i16(olol_moveBlockObjects(780, 812, 23, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 071D
    ::L071D::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0744
        end
    -- 0722
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L073E
        end
    -- 0728
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = (F.l1 or 0)
    ctx[5] = sb
    ctx[6] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 812, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
            goto L0743
    -- 073E
    ::L073E::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0743
    ::L0743::
    p36 = (F.l1 or 0)
            goto L08C5
    -- 0744
    ::L0744::
    ctx = {}
    RET = i16(olol_testGameFlag(419, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L08BC
        end
    -- 074D
    ctx = {}
    RET = i16(olol_setGameFlag(419, 1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(295, ctx))
    v23 = M.level23_inf_sub_00FA(1, (bp - 4), bp, 1881)
    -- 0759
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(2, 0, 0, 0, 8, i16((i16((i16((4) | (32))) | (8))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 5, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 6, 11, 8, ctx))
    F.l1 = i16(3)
    -- 0779
    ::L0779::
    if ((F.l1) == 0) then
            goto L0787
        end
    -- 077C
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 12, 13, 8, ctx))
    F.l1 = i16(i16((F.l1) - (1)))
            goto L0779
    -- 0787
    ::L0787::
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 14, 19, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 20, 32, 8, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(3, 2, 144, 2, 8, i16((i16((8) | (32))) | (128)), ctx))
    v24 = M.level23_inf_sub_019D(2, 0, 1, 0, (bp - 7), bp, 1959)
    -- 07A7
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 31, 32, 1, ctx))
    v25 = M.level23_inf_sub_019D(4, 1, 1, 0, (bp - 7), bp, 1972)
    -- 07B4
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 31, 32, 1, ctx))
    v26 = M.level23_inf_sub_01CA(3, 2, 1, 0, (bp - 7), bp, 1985)
    -- 07C1
    v27 = M.level23_inf_sub_01CA(6, 3, 1, 0, (bp - 7), bp, 1992)
    -- 07C8
    v28 = M.level23_inf_sub_01CA(0, 4, 1, 0, (bp - 7), bp, 1999)
    -- 07CF
    ctx = {}
    RET = i16(olol_initAnimStruct(5, 1, 57, 11, 0, i16((i16((8) | (32))) | (128)), ctx))
    v29 = M.level23_inf_sub_019D(6, 5, 1, 0, (bp - 7), bp, 2019)
    -- 07E3
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 31, 32, 1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    v30 = M.level23_inf_sub_01CA(0, 6, 1, 0, (bp - 7), bp, 2035)
    -- 07F3
    v31 = M.level23_inf_sub_019D(2, 7, 2, 0, (bp - 7), bp, 2042)
    -- 07FA
    ctx = {}
    RET = i16(olol_loadSoundFile(268, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 31, 32, 1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(268, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 844, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 0, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = F.l1
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(812, 192, 192, 2, 1, 1, 7, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = F.l1
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(812, 64, 64, 2, 1, 2, 7, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(7, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(0, 1, 175, 100, 75, 150, 125, 75, 125, 45, 0, 0, 0, 0, 0, 0, 9, 75, 75, 75, 50, 50, 50, 50, 50, 150, 250, i16((16) | (0)), 10, 348, -1, 1, i16((9) | (-32768)), 0, 0, 0, 0, 0, 0, 200, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 200, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 235, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(577, 1, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = F.l1
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(780, 128, 128, 2, 0, i16(shl((1), (5))), 7, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(254, 0, 0, ctx))
    c32 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_makeItem(255, 0, 0, ctx))
    c33 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_makeItem(201, 0, 0, ctx))
    c34 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    ctx[1] = F.l1
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    p36 = F.l1
            goto L08C5
    -- 08BC
    ::L08BC::
    v35 = M.level23_inf_sub_00FA(11, (bp - 4), bp, 2239)
    -- 08BF
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    p36 = (F.l1 or 0)
    -- 08C5
    ::L08C5::
    return RET
end

-- the function 748: the mask of the trigger 0x0040
function M.level23_inf_f748(bp, sb, ra)
    local v38
    local ctx = {}
    -- 08C8
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(262, 112, 321, 130, ctx))
    if ((RET) == 0) then
            goto L08E3
        end
    -- 08D4
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 812, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    do
        return RET
    end
    -- 08E3
    ::L08E3::
    ctx = {}
    RET = i16(olol_testGameFlag(419, ctx))
    if ((RET) == 0) then
            goto L08F1
        end
    -- 08EA
    v38 = M.level23_inf_sub_01CA(0, 33, 1, 0, (bp - 6), bp, 2288)
    -- 08F0
    -- 08F1
    ::L08F1::
    return RET
end

-- the function 809: the mask of the trigger 0x0040
function M.level23_inf_f809(bp, sb, ra)
    local ctx = {}
    -- 08F3
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (254)) and 1 or 0))) == 0) then
            goto L0914
        end
    -- 0900
    ctx = {}
    RET = i16(olol_getWallType(841, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0913
        end
    -- 090A
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(841, -1, 0, ctx))
    -- 0913
    ::L0913::
            goto L0919
    -- 0914
    ::L0914::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 29, ctx))
    -- 0919
    ::L0919::
    return RET
end

-- the function 840: the mask of the trigger 0x0002
function M.level23_inf_f840(bp, sb, ra)
    local ctx = {}
    -- 091B
    ctx = {}
    RET = i16(olol_getWallType(841, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L092E
        end
    -- 0925
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(841, -1, 1, ctx))
    -- 092E
    ::L092E::
    return RET
end

-- the function 964: the mask of the trigger 0x0040
function M.level23_inf_f964(bp, sb, ra)
    local ctx = {}
    -- 0930
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (254)) and 1 or 0))) == 0) then
            goto L0951
        end
    -- 093D
    ctx = {}
    RET = i16(olol_getWallType(996, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0950
        end
    -- 0947
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(996, -1, 0, ctx))
    -- 0950
    ::L0950::
            goto L0956
    -- 0951
    ::L0951::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 29, ctx))
    -- 0956
    ::L0956::
    return RET
end

-- the function 933: the mask of the trigger 0x0040
function M.level23_inf_f933(bp, sb, ra)
    local ctx = {}
    -- 0958
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (254)) and 1 or 0))) == 0) then
            goto L0979
        end
    -- 0965
    ctx = {}
    RET = i16(olol_getWallType(934, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0978
        end
    -- 096F
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(934, -1, 0, ctx))
    -- 0978
    ::L0978::
            goto L097E
    -- 0979
    ::L0979::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 29, ctx))
    -- 097E
    ::L097E::
    return RET
end

-- the function 995: the mask of the trigger 0x0002
function M.level23_inf_f995(bp, sb, ra)
    local ctx = {}
    -- 0980
    ctx = {}
    RET = i16(olol_getWallType(996, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0993
        end
    -- 098A
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(996, -1, 1, ctx))
    -- 0993
    ::L0993::
    return RET
end

-- the function 832: the mask of the trigger 0x0040
function M.level23_inf_f832(bp, sb, ra)
    local ctx = {}
    -- 0995
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(833, 0, ctx))
    return RET
end

-- the function 768: the mask of the trigger 0x0002
function M.level23_inf_f768(bp, sb, ra)
    local v39
    local ctx = {}
    -- 099C
    v39 = M.level23_inf_sub_04D9(768, 25, 768, (bp - 5), bp, 2467)
    -- 09A3
    return RET
end

-- the function 736: the mask of the trigger 0x0002
function M.level23_inf_f736(bp, sb, ra)
    local v40
    local ctx = {}
    -- 09A6
    v40 = M.level23_inf_sub_04D9(736, 25, 736, (bp - 5), bp, 2477)
    -- 09AD
    return RET
end

-- the function 769: the mask of the trigger 0x0002
function M.level23_inf_f769(bp, sb, ra)
    local v41
    local ctx = {}
    -- 09B0
    v41 = M.level23_inf_sub_04D9(769, 25, 769, (bp - 5), bp, 2487)
    -- 09B7
    return RET
end

-- the function 738: the mask of the trigger 0x0002
function M.level23_inf_f738(bp, sb, ra)
    local v42
    local ctx = {}
    -- 09BA
    v42 = M.level23_inf_sub_04D9(738, 25, 738, (bp - 5), bp, 2497)
    -- 09C1
    return RET
end

-- the function 706: the mask of the trigger 0x0002
function M.level23_inf_f706(bp, sb, ra)
    local v43
    local ctx = {}
    -- 09C4
    v43 = M.level23_inf_sub_04D9(706, 25, 706, (bp - 5), bp, 2507)
    -- 09CB
    return RET
end

-- the function 674: the mask of the trigger 0x0002
function M.level23_inf_f674(bp, sb, ra)
    local v44
    local ctx = {}
    -- 09CE
    v44 = M.level23_inf_sub_04D9(674, 25, 674, (bp - 5), bp, 2517)
    -- 09D5
    return RET
end

-- the function 767: the mask of the trigger 0x0040
function M.level23_inf_f767(bp, sb, ra)
    local v45, v46
    local ctx = {}
    -- 09D8
    v45 = M.level23_inf_sub_0021(706, 25, 706, (bp - 5), bp, 2527)
    -- 09DF
    v46 = M.level23_inf_sub_0021(738, 25, 738, (bp - 5), bp, 2535)
    -- 09E7
    return RET
end

-- the function 772: the mask of the trigger 0x0040
function M.level23_inf_f772(bp, sb, ra)
    local v47, v48
    local ctx = {}
    -- 09EA
    v47 = M.level23_inf_sub_0021(736, 25, 736, (bp - 5), bp, 2545)
    -- 09F1
    v48 = M.level23_inf_sub_0021(768, 25, 768, (bp - 5), bp, 2553)
    -- 09F9
    return RET
end

-- the function 739: the mask of the trigger 0x0040
function M.level23_inf_f739(bp, sb, ra)
    local v49, v50
    local ctx = {}
    -- 09FC
    v49 = M.level23_inf_sub_0021(706, 25, 706, (bp - 5), bp, 2563)
    -- 0A03
    v50 = M.level23_inf_sub_0021(674, 25, 674, (bp - 5), bp, 2571)
    -- 0A0B
    return RET
end

-- the function 705: the mask of the trigger 0x0040
function M.level23_inf_f705(bp, sb, ra)
    local v51, v52
    local ctx = {}
    -- 0A0E
    v51 = M.level23_inf_sub_0021(738, 25, 738, (bp - 5), bp, 2581)
    -- 0A15
    v52 = M.level23_inf_sub_0021(674, 25, 674, (bp - 5), bp, 2589)
    -- 0A1D
    return RET
end

-- the function 582: the mask of the trigger 0x018A
function M.level23_inf_f582(bp, sb, ra)
    local v53
    local ctx = {}
    -- 0A20
    v53 = M.level23_inf_sub_0547(582, 1, (bp - 4), bp, 2597)
    -- 0A25
    R[7] = i16(v53)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0A32
        end
    -- 0A2D
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(518, 0, ctx))
    -- 0A32
    ::L0A32::
    return RET
end

-- the function 487: the mask of the trigger 0x018A
function M.level23_inf_f487(bp, sb, ra)
    local v54
    local ctx = {}
    -- 0A34
    v54 = M.level23_inf_sub_0547(487, 1, (bp - 4), bp, 2617)
    -- 0A39
    R[7] = i16(v54)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0A46
        end
    -- 0A41
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(518, 0, ctx))
    -- 0A46
    ::L0A46::
    return RET
end

-- the function 359: the mask of the trigger 0x018A
function M.level23_inf_f359(bp, sb, ra)
    local v55
    local ctx = {}
    -- 0A48
    v55 = M.level23_inf_sub_0547(359, 1, (bp - 4), bp, 2637)
    -- 0A4D
    R[7] = i16(v55)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0A5A
        end
    -- 0A55
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(327, 0, ctx))
    -- 0A5A
    ::L0A5A::
    return RET
end

-- the function 295: the mask of the trigger 0x018A
function M.level23_inf_f295(bp, sb, ra)
    local v56
    local ctx = {}
    -- 0A5C
    v56 = M.level23_inf_sub_0547(295, 1, (bp - 4), bp, 2657)
    -- 0A61
    R[7] = i16(v56)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0A6E
        end
    -- 0A69
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(327, 0, ctx))
    -- 0A6E
    ::L0A6E::
    return RET
end

-- the function 231: the mask of the trigger 0x0040
function M.level23_inf_f231(bp, sb, ra)
    local ctx = {}
    -- 0A70
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (254)) and 1 or 0))) == 0) then
            goto L0A83
        end
    -- 0A7D
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(262, 0, ctx))
            goto L0A88
    -- 0A83
    ::L0A83::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 29, ctx))
    -- 0A88
    ::L0A88::
    return RET
end

-- the function 325: the mask of the trigger 0x0083
function M.level23_inf_f325(bp, sb, ra)
    local v57
    local ctx = {}
    -- 0A8A
    v57 = M.level23_inf_sub_0064(325, 293, 2, 25, 293, 0, (bp - 8), bp, 2709)
    -- 0A95
    return RET
end

-- the function 258: the mask of the trigger 0x0083
function M.level23_inf_f258(bp, sb, ra)
    local v58, v59, v60
    local ctx = {}
    -- 0A98
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0A9E
        end
    -- 0A9D
    do
        return RET
    end
    -- 0A9E
    ::L0A9E::
    v58 = M.level23_inf_main((bp - 2), bp, 2720)
    -- 0AA0
    if ((((((R[6]) == (2)) and 1 or 0))) == 0) then
            goto L0ACF
        end
    -- 0AA5
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 290, ctx))
    R[0] = i16(2)
    v59 = M.level23_inf_sub_0547(290, 0, (bp - 4), bp, 2741)
    -- 0AB5
    R[7] = i16(v59)
    if ((((((((((R[7]) == (2)) and 1 or 0))) ~= 0) or ((((((R[7]) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0ACF
        end
    -- 0AC1
    ctx = {}
    RET = i16(olol_updateBlockAnimations(356, -1, 0, 40, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(354, -1, 0, 40, ctx))
    -- 0ACF
    ::L0ACF::
    if ((((((R[6]) == (0)) and 1 or 0))) == 0) then
            goto L0AEE
        end
    -- 0AD4
    R[0] = i16(2)
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 226, ctx))
    v60 = M.level23_inf_sub_0547(226, 0, (bp - 4), bp, 2788)
    -- 0AE4
    R[7] = i16(v60)
    ctx = {}
    RET = i16(olol_updateBlockAnimations(162, -1, 0, 40, ctx))
    -- 0AEE
    ::L0AEE::
    return RET
end

-- the function 162: the mask of the trigger 0x0082
function M.level23_inf_f162(bp, sb, ra)
    local c1, v61
    local ctx = {}
    -- 0AF0
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    v61 = M.level23_inf_sub_0226(162, 100, c1, (bp - 5), bp, 2807)
    -- 0AF7
    return RET
end

-- the function 354: the mask of the trigger 0x0082
function M.level23_inf_f354(bp, sb, ra)
    local c1, v62
    local ctx = {}
    -- 0AFA
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    v62 = M.level23_inf_sub_0226(354, 449, c1, (bp - 5), bp, 2818)
    -- 0B02
    return RET
end

-- the function 356: the mask of the trigger 0x0082
function M.level23_inf_f356(bp, sb, ra)
    local c1, c16, v63
    local ctx = {}
    -- 0B05
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    v63 = M.level23_inf_sub_0226(356, 453, c1, (bp - 5), bp, 2829)
    -- 0B0D
    if ((v63) == 0) then
            goto L0B2A
        end
    -- 0B11
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0B2A
        end
    -- 0B16
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c16 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(483, 192, 192, 0, 2, i16((RET) - (1)), 4, ctx))
    -- 0B2A
    ::L0B2A::
    return RET
end

-- the function 515: the mask of the trigger 0x0082
function M.level23_inf_f515(bp, sb, ra)
    local c1, c16, v64
    local ctx = {}
    -- 0B2C
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    v64 = M.level23_inf_sub_0226(515, 261, c1, (bp - 5), bp, 2868)
    -- 0B34
    if ((v64) == 0) then
            goto L0B51
        end
    -- 0B38
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0B51
        end
    -- 0B3D
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c16 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(483, 192, 192, 0, 2, i16((RET) - (1)), 4, ctx))
    -- 0B51
    ::L0B51::
    return RET
end

-- the function 481: the mask of the trigger 0x0040
function M.level23_inf_f481(bp, sb, ra)
    local ctx = {}
    -- 0B53
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(450, 0, ctx))
    return RET
end

-- the function 485: the mask of the trigger 0x0040
function M.level23_inf_f485(bp, sb, ra)
    local ctx = {}
    -- 0B5A
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(452, 0, ctx))
    return RET
end

-- the function 227: the mask of the trigger 0x0082
function M.level23_inf_f227(bp, sb, ra)
    local v65
    local ctx = {}
    -- 0B61
    v65 = M.level23_inf_sub_04D9(227, 25, 227, (bp - 5), bp, 2920)
    -- 0B68
    return RET
end

-- the function 291: the mask of the trigger 0x0082
function M.level23_inf_f291(bp, sb, ra)
    local v66
    local ctx = {}
    -- 0B6B
    v66 = M.level23_inf_sub_04D9(291, 25, 291, (bp - 5), bp, 2930)
    -- 0B72
    return RET
end

-- the function 417: the mask of the trigger 0x018A
function M.level23_inf_f417(bp, sb, ra)
    local v67, v68
    local ctx = {}
    -- 0B75
    v67 = M.level23_inf_sub_0547(417, 3, (bp - 4), bp, 2938)
    -- 0B7A
    R[7] = i16(v67)
    ctx = {}
    RET = i16(olol_setGameFlag(404, (((((((((((R[7]) == (3)) and 1 or 0))) ~= 0) or ((((((R[7]) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) and 1 or 0), ctx))
    v68 = M.level23_inf_main((bp - 2), bp, 2955)
    -- 0B8B
    return RET
end

-- the function 419: the mask of the trigger 0x018A
function M.level23_inf_f419(bp, sb, ra)
    local v69, v70
    local ctx = {}
    -- 0B8D
    v69 = M.level23_inf_sub_0547(419, 3, (bp - 4), bp, 2962)
    -- 0B92
    R[7] = i16(v69)
    ctx = {}
    RET = i16(olol_setGameFlag(405, (((((((((((R[7]) == (3)) and 1 or 0))) ~= 0) or ((((((R[7]) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) and 1 or 0), ctx))
    v70 = M.level23_inf_main((bp - 2), bp, 2979)
    -- 0BA3
    return RET
end

-- the function 421: the mask of the trigger 0x018A
function M.level23_inf_f421(bp, sb, ra)
    local v71, v72
    local ctx = {}
    -- 0BA5
    v71 = M.level23_inf_sub_0547(421, 3, (bp - 4), bp, 2986)
    -- 0BAA
    R[7] = i16(v71)
    ctx = {}
    RET = i16(olol_setGameFlag(406, (((((((((((R[7]) == (3)) and 1 or 0))) ~= 0) or ((((((R[7]) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) and 1 or 0), ctx))
    v72 = M.level23_inf_main((bp - 2), bp, 3003)
    -- 0BBB
    return RET
end

-- the function 451: the mask of the trigger 0x0002
function M.level23_inf_f451(bp, sb, ra)
    local ctx = {}
    -- 0BBD
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(450, -1, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(452, -1, ctx))
    return RET
end

-- the function 321: the mask of the trigger 0x0040
function M.level23_inf_f321(bp, sb, ra)
    local c1
    local ctx = {}
    -- 0BC9
    ctx = {}
    RET = i16(olol_testGameFlag(407, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_setGameFlag(407, RET, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(354, -1, 0, 40, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(356, -1, 0, 40, ctx))
    return RET
end

-- the function 226: the mask of the trigger 0x018A
function M.level23_inf_f226(bp, sb, ra)
    local v73
    local ctx = {}
    -- 0BE2
    v73 = M.level23_inf_sub_0547(226, 0, (bp - 4), bp, 3047)
    -- 0BE7
    R[7] = i16(v73)
    if ((((((((((R[7]) == (2)) and 1 or 0))) ~= 0) or ((((((R[7]) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0BFA
        end
    -- 0BF3
    ctx = {}
    RET = i16(olol_updateBlockAnimations(162, -1, 0, 40, ctx))
    -- 0BFA
    ::L0BFA::
    return RET
end

-- the function 290: the mask of the trigger 0x018A
function M.level23_inf_f290(bp, sb, ra)
    local v74
    local ctx = {}
    -- 0BFC
    v74 = M.level23_inf_sub_0547(290, 0, (bp - 4), bp, 3073)
    -- 0C01
    R[7] = i16(v74)
    if ((((((((((R[7]) == (2)) and 1 or 0))) ~= 0) or ((((((R[7]) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C1B
        end
    -- 0C0D
    ctx = {}
    RET = i16(olol_updateBlockAnimations(356, -1, 0, 40, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(354, -1, 0, 40, ctx))
    -- 0C1B
    ::L0C1B::
    return RET
end

-- the function 68: the mask of the trigger 0x0040
function M.level23_inf_f68(bp, sb, ra)
    local ctx = {}
    -- 0C1D
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(131, 0, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(387, 0, ctx))
    return RET
end

-- the function 70: the mask of the trigger 0x0002
function M.level23_inf_f70(bp, sb, ra)
    local v75
    local ctx = {}
    -- 0C29
    v75 = M.level23_inf_sub_0220((bp - 2), bp, 3115)
    -- 0C2B
    return RET
end

-- the function 102: the mask of the trigger 0x0002
function M.level23_inf_f102(bp, sb, ra)
    local v76
    local ctx = {}
    -- 0C2D
    v76 = M.level23_inf_sub_021A((bp - 2), bp, 3119)
    -- 0C2F
    return RET
end

-- the function 269: the mask of the trigger 0x0400
function M.level23_inf_f269(bp, sb, ra)
    local c1, v77
    local ctx = {}
    -- 0C31
    v77 = M.level23_inf_sub_0331(237, 2, -1, 1, -40, 0, 0, 6, 192, -1, (bp - 12), bp, 3135)
    -- 0C3F
    ctx = {}
    RET = i16(olol_getWallType(192, 2, ctx))
    c1 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(400, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C57
        end
    -- 0C52
    ctx = {}
    RET = i16(olol_setGameFlag(400, 1, ctx))
    -- 0C57
    ::L0C57::
    return RET
end

-- the function 237: the mask of the trigger 0x0040
function M.level23_inf_f237(bp, sb, ra)
    local c79, v78
    local ctx = {}
    -- 0C59
    v78 = M.level23_inf_sub_0331(237, 2, -1, 1, -40, 0, 0, 6, 192, -1, (bp - 12), bp, 3175)
    -- 0C67
    R[7] = i16(v78)
    ctx = {}
    RET = i16(olol_getWallType(192, 2, ctx))
    c79 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(400, ctx))
    if ((((((c79) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C81
        end
    -- 0C7C
    ctx = {}
    RET = i16(olol_setGameFlag(400, 1, ctx))
    -- 0C81
    ::L0C81::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0C8B
        end
    -- 0C86
    ctx = {}
    RET = i16(olol_createHandItem(114, 0, 0, ctx))
    -- 0C8B
    ::L0C8B::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0C96
        end
    -- 0C90
    ctx = {}
    RET = i16(olol_createHandItem(218, 0, 0, ctx))
    -- 0C96
    ::L0C96::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0CA1
        end
    -- 0C9B
    ctx = {}
    RET = i16(olol_createHandItem(150, 0, 0, ctx))
    -- 0CA1
    ::L0CA1::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0CAC
        end
    -- 0CA6
    ctx = {}
    RET = i16(olol_createHandItem(215, 0, 0, ctx))
    -- 0CAC
    ::L0CAC::
    if ((((((R[7]) == (5)) and 1 or 0))) == 0) then
            goto L0CB7
        end
    -- 0CB1
    ctx = {}
    RET = i16(olol_createHandItem(188, 0, 0, ctx))
    -- 0CB7
    ::L0CB7::
    if ((((((R[7]) == (6)) and 1 or 0))) == 0) then
            goto L0CC2
        end
    -- 0CBC
    ctx = {}
    RET = i16(olol_createHandItem(238, 0, 0, ctx))
    -- 0CC2
    ::L0CC2::
    return RET
end

-- the function 41: the mask of the trigger 0x0040
function M.level23_inf_f41(bp, sb, ra)
    local ctx = {}
    -- 0CC4
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(10, 0, ctx))
    return RET
end

-- the function 9: the mask of the trigger 0x0002
function M.level23_inf_f9(bp, sb, ra)
    local ctx = {}
    -- 0CCA
    ctx = {}
    RET = i16(olol_setGameFlag(408, 0, ctx))
    return RET
end

-- the function 11: the mask of the trigger 0x0002
function M.level23_inf_f11(bp, sb, ra)
    local ctx = {}
    -- 0CD1
    ctx = {}
    RET = i16(olol_setGameFlag(408, 1, ctx))
    return RET
end

-- the function 23: the mask of the trigger 0x0002
function M.level23_inf_f23(bp, sb, ra)
    local ctx = {}
    -- 0CD8
    ctx = {}
    RET = i16(olol_setGameFlag(408, 1, ctx))
    return RET
end

-- the function 25: the mask of the trigger 0x0002
function M.level23_inf_f25(bp, sb, ra)
    local ctx = {}
    -- 0CDF
    ctx = {}
    RET = i16(olol_setGameFlag(408, 0, ctx))
    return RET
end

-- the function 43: the mask of the trigger 0x0040
function M.level23_inf_f43(bp, sb, ra)
    local ctx = {}
    -- 0CE6
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(10, 0, ctx))
    return RET
end

-- the function 46: the mask of the trigger 0x0040
function M.level23_inf_f46(bp, sb, ra)
    local ctx = {}
    -- 0CEC
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(78, 0, ctx))
    return RET
end

-- the function 79: the mask of the trigger 0x018A
function M.level23_inf_f79(bp, sb, ra)
    local v80
    local ctx = {}
    -- 0CF2
    v80 = M.level23_inf_sub_0547(79, 1, (bp - 4), bp, 3318)
    -- 0CF6
    R[7] = i16(v80)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0D02
        end
    -- 0CFE
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(78, -1, ctx))
    -- 0D02
    ::L0D02::
    return RET
end

-- the function 105: the mask of the trigger 0x0800
function M.level23_inf_f105(bp, sb, ra)
    local v81
    local ctx = {}
    -- 0D04
    ctx = {}
    RET = i16(olol_findAssignedMonster(105, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_playSoundEffect(88, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(87, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 11, ctx))
    v81 = M.level23_inf_sub_01E8((bp - 2), bp, 3351)
    -- 0D17
    ctx = {}
    RET = i16(olol_playSoundEffect(94, ctx))
    return RET
end

-- the function 121: the mask of the trigger 0x0800
function M.level23_inf_f121(bp, sb, ra)
    local v82
    local ctx = {}
    -- 0D1C
    ctx = {}
    RET = i16(olol_findAssignedMonster(121, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_playSoundEffect(88, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(87, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 11, ctx))
    v82 = M.level23_inf_sub_01E8((bp - 2), bp, 3375)
    -- 0D2F
    ctx = {}
    RET = i16(olol_playSoundEffect(94, ctx))
    return RET
end

-- the function 369: the mask of the trigger 0x0800
function M.level23_inf_f369(bp, sb, ra)
    local v83
    local ctx = {}
    -- 0D34
    ctx = {}
    RET = i16(olol_findAssignedMonster(369, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_playSoundEffect(88, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(87, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 11, ctx))
    v83 = M.level23_inf_sub_01E8((bp - 2), bp, 3400)
    -- 0D48
    ctx = {}
    RET = i16(olol_playSoundEffect(94, ctx))
    return RET
end

-- the function 114: the mask of the trigger 0x0040
function M.level23_inf_f114(bp, sb, ra)
    local c1, c84, c85, c86
    local ctx = {}
    -- 0D4D
    ctx = {}
    RET = i16(olol_testGameFlag(579, ctx))
    c1 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(81, 2, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (58)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0D91
        end
    -- 0D5E
    ctx = {}
    RET = i16(olol_getItemOnPos(81, -1, -1, 1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((((((((((0) < (R[7])) and 1 or 0))) ~= 0) and (((((i16((RET) & (4))) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0D91
        end
    -- 0D74
    ctx = {}
    RET = i16(olol_setGameFlag(579, 1, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 5, ctx))
    c84 = RET
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 15, ctx))
    c85 = RET
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    c86 = RET
    ctx = {}
    RET = i16(olol_createLevelItem(RET, c85, c84, 23, 81, 128, 255, 8, ctx))
    -- 0D91
    ::L0D91::
    return RET
end

-- the function 83: the mask of the trigger 0x018A
function M.level23_inf_f83(bp, sb, ra)
    local v87
    local ctx = {}
    -- 0D93
    v87 = M.level23_inf_sub_0547(83, 10, (bp - 4), bp, 3479)
    -- 0D97
    R[7] = i16(v87)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0DA3
        end
    -- 0D9F
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(84, 1, ctx))
    -- 0DA3
    ::L0DA3::
    return RET
end

-- the function 85: the mask of the trigger 0x018A
function M.level23_inf_f85(bp, sb, ra)
    local v88
    local ctx = {}
    -- 0DA5
    v88 = M.level23_inf_sub_0547(85, 10, (bp - 4), bp, 3497)
    -- 0DA9
    R[7] = i16(v88)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0DB5
        end
    -- 0DB1
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(84, -1, ctx))
    -- 0DB5
    ::L0DB5::
    return RET
end

-- the function 55: the mask of the trigger 0x0040
function M.level23_inf_f55(bp, sb, ra)
    local ctx = {}
    -- 0DB7
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (254)) and 1 or 0))) == 0) then
            goto L0DC9
        end
    -- 0DC4
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(24, 0, ctx))
            goto L0DCE
    -- 0DC9
    ::L0DC9::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 29, ctx))
    -- 0DCE
    ::L0DCE::
    return RET
end

-- the function 57: the mask of the trigger 0x0040
function M.level23_inf_f57(bp, sb, ra)
    local ctx = {}
    -- 0DD0
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (254)) and 1 or 0))) == 0) then
            goto L0DE2
        end
    -- 0DDD
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(24, 0, ctx))
            goto L0DE7
    -- 0DE2
    ::L0DE2::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 29, ctx))
    -- 0DE7
    ::L0DE7::
    return RET
end

-- the function 823: the mask of the trigger 0x0040
function M.level23_inf_f823(bp, sb, ra)
    local v89
    local ctx = {}
    -- 0DE9
    v89 = M.level23_inf_sub_027B(188, 750, 0, 0, 0, 0, (bp - 8), bp, 3571)
    -- 0DF3
    R[7] = i16(v89)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0E0E
        end
    -- 0DFB
    ctx = {}
    RET = i16(olol_setGameFlag(402, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(403, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0E0E
        end
    -- 0E09
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(856, 1, ctx))
    -- 0E0E
    ::L0E0E::
    return RET
end

-- the function 887: the mask of the trigger 0x0040
function M.level23_inf_f887(bp, sb, ra)
    local v90
    local ctx = {}
    -- 0E10
    v90 = M.level23_inf_sub_027B(189, 751, 0, 0, 0, 0, (bp - 8), bp, 3610)
    -- 0E1A
    R[7] = i16(v90)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0E35
        end
    -- 0E22
    ctx = {}
    RET = i16(olol_setGameFlag(403, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(402, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0E35
        end
    -- 0E30
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(856, 1, ctx))
    -- 0E35
    ::L0E35::
    return RET
end

-- the subroutine at 0E36
function M.level23_inf_sub_0E36(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(3638)
    local c13, v91
    local ctx = {}
    -- 0E36
    if ((a4) == 0) then
            goto L0E66
        end
    -- 0E3A
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(3, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(4, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(12, 0, i16((112) + (0)), 0, 8, i16((i16((8) | (32))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    -- 0E66
    ::L0E66::
    v91 = M.level23_inf_sub_019D(a1, a2, a3, 0, (bp - 7), bp, 3692)
    -- 0E6C
    F.l1 = i16(v91)
    if ((a5) == 0) then
            goto L0EAF
        end
    -- 0E72
    c13 = F.l1
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(13, 0, i16((112) + (19)), 0, 11, i16((i16((8) | (32))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 10, 13, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 6, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    -- 0EAF
    ::L0EAF::
    c13 = F.l1
    RET = i16(F.l1)
    return RET
end

-- the subroutine at 0EB5
function M.level23_inf_sub_0EB5(a1, a2, a3, bp, sb, ra)
    local F = M.frame(3765)
    local c9, v92
    local ctx = {}
    -- 0EB5
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    v92 = M.level23_inf_sub_019D(a1, a2, a3, 0, (bp - 7), bp, 3775)
    -- 0EBF
    F.l1 = i16(v92)
    c9 = F.l1
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    RET = i16(c9)
    return RET
end

-- the function 857: the mask of the trigger 0x0002
function M.level23_inf_f857(bp, sb, ra)
    local v100, v101, v102, v103, v93, v94, v95, v96, v97, v98, v99
    local ctx = {}
    -- 0ECD
    ctx = {}
    RET = i16(olol_testGameFlag(420, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L10FB
        end
    -- 0ED6
    ctx = {}
    RET = i16(olol_loadSoundFile(324, ctx))
    v93 = M.level23_inf_sub_00CF(14, 0, 1, 1, (bp - 6), bp, 3808)
    -- 0EE0
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(324, ctx))
    ctx = {}
    RET = i16(olol_dummy1(ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 120, 2, 6, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(15, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(112, 0, 0, 0, 176, 120, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(16, 2, i16((112) + (80)), 40, 8, i16((i16((8) | (32))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 4, 0, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 1, 3, 1, 0, 2, i16((60) * (5)), 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 2, 1, 4, 0, 3, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 3, 3, 1, 0, 4, i16((60) * (3)), 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 4, 1, 4, 0, 5, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 5, 3, 1, 0, 0, i16((60) * (4)), 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(17, 3, i16((112) + (34)), 82, 8, i16((i16((8) | (32))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 1, 2, 0, 1, 25, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 1, 2, 1, 0, 2, 30, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 2, 1, 2, 0, 3, 45, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 3, 2, 1, 0, 4, 25, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 4, 1, 2, 0, 5, 25, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 5, 2, 1, 0, 0, 30, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(18, 4, i16((112) + (146)), 23, 8, i16((i16((8) | (32))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 0, 1, 2, 0, 1, 35, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 1, 2, 1, 0, 2, 40, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 2, 1, 2, 0, 3, 25, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 3, 2, 1, 0, 4, 35, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 4, 1, 2, 0, 5, 25, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 5, 2, 1, 0, 0, 20, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(19, 1, i16((112) + (161)), 57, 8, i16((i16((8) | (32))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 2, 0, 1, 35, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 1, 2, 1, 0, 2, 40, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 2, 1, 2, 0, 3, 25, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 3, 2, 1, 0, 4, 35, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 4, 1, 2, 0, 5, 25, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 5, 2, 1, 0, 0, 20, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(13, 0, i16((112) + (19)), 0, 11, i16((i16((8) | (32))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 10, 13, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v94 = M.level23_inf_sub_0EB5(20, 8, 1, (bp - 5), bp, 4253)
    -- 109D
    v95 = M.level23_inf_sub_0E36(21, 9, 1, 1, 0, (bp - 7), bp, 4261)
    -- 10A5
    v96 = M.level23_inf_sub_0E36(21, 10, 1, 0, 1, (bp - 7), bp, 4269)
    -- 10AD
    v97 = M.level23_inf_sub_0EB5(20, 11, 1, (bp - 5), bp, 4275)
    -- 10B3
    v98 = M.level23_inf_sub_0E36(21, 12, 1, 1, 1, (bp - 7), bp, 4283)
    -- 10BB
    v99 = M.level23_inf_sub_01AA(0, 13, 1, 0, (bp - 6), bp, 4290)
    -- 10C2
    v100 = M.level23_inf_sub_0EB5(20, 14, 1, (bp - 5), bp, 4296)
    -- 10C8
    v101 = M.level23_inf_sub_01AA(0, 15, 1, 0, (bp - 6), bp, 4303)
    -- 10CF
    ctx = {}
    RET = i16(olol_setGameFlag(420, 1, ctx))
    v102 = M.level23_inf_sub_0E36(21, 17, 2, 1, 0, (bp - 7), bp, 4316)
    -- 10DC
    ctx = {}
    RET = i16(olol_loadSoundFile(268, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(4, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_dummy1(ctx))
    v103 = M.level23_inf_sub_0114((bp - 2), bp, 4343)
    -- 10F7
    ctx = {}
    RET = i16(olol_playMusicTrack(268, ctx))
    -- 10FB
    ::L10FB::
    return RET
end

-- the function 792: the mask of the trigger 0x0082
function M.level23_inf_f792(bp, sb, ra)
    local v104
    local ctx = {}
    -- 10FD
    ctx = {}
    RET = i16(olol_testGameFlag(583, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L110B
        end
    -- 1106
    ctx = {}
    RET = i16(olol_setGameFlag(582, 1, ctx))
    -- 110B
    ::L110B::
    v104 = M.level23_inf_sub_00AC(792, 26, 910, (bp - 5), bp, 4370)
    -- 1112
    return RET
end

-- the function 920: the mask of the trigger 0x0082
function M.level23_inf_f920(bp, sb, ra)
    local v105
    local ctx = {}
    -- 1115
    ctx = {}
    RET = i16(olol_testGameFlag(582, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1123
        end
    -- 111E
    ctx = {}
    RET = i16(olol_setGameFlag(583, 1, ctx))
    -- 1123
    ::L1123::
    v105 = M.level23_inf_sub_00AC(920, 26, 211, (bp - 5), bp, 4394)
    -- 112A
    return RET
end

-- the function 902: the mask of the trigger 0x0002
function M.level23_inf_f902(bp, sb, ra)
    local ctx = {}
    -- 112D
    ctx = {}
    RET = i16(olol_getWallType(934, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1140
        end
    -- 1137
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(934, -1, 1, ctx))
    -- 1140
    ::L1140::
    return RET
end

-- the function 709: the mask of the trigger 0x018A
function M.level23_inf_f709(bp, sb, ra)
    local v106
    local ctx = {}
    -- 1142
    v106 = M.level23_inf_sub_0547(709, 1, (bp - 4), bp, 4423)
    -- 1147
    R[7] = i16(v106)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L1154
        end
    -- 114F
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(677, 0, ctx))
    -- 1154
    ::L1154::
    return RET
end

-- the function 645: the mask of the trigger 0x018A
function M.level23_inf_f645(bp, sb, ra)
    local v107
    local ctx = {}
    -- 1156
    v107 = M.level23_inf_sub_0547(645, 1, (bp - 4), bp, 4443)
    -- 115B
    R[7] = i16(v107)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L1168
        end
    -- 1163
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(677, 0, ctx))
    -- 1168
    ::L1168::
    return RET
end

-- the function 650: the mask of the trigger 0x0002
function M.level23_inf_f650(bp, sb, ra)
    local ctx = {}
    -- 116A
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 687: the mask of the trigger 0x0002
function M.level23_inf_f687(bp, sb, ra)
    local ctx = {}
    -- 1170
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 586: the mask of the trigger 0x0002
function M.level23_inf_f586(bp, sb, ra)
    local ctx = {}
    -- 1176
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 593: the mask of the trigger 0x0002
function M.level23_inf_f593(bp, sb, ra)
    local ctx = {}
    -- 117F
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 522: the mask of the trigger 0x0002
function M.level23_inf_f522(bp, sb, ra)
    local ctx = {}
    -- 1188
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 494: the mask of the trigger 0x0002
function M.level23_inf_f494(bp, sb, ra)
    local ctx = {}
    -- 1191
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 528: the mask of the trigger 0x0002
function M.level23_inf_f528(bp, sb, ra)
    local ctx = {}
    -- 1197
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 426: the mask of the trigger 0x0002
function M.level23_inf_f426(bp, sb, ra)
    local ctx = {}
    -- 119D
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 430: the mask of the trigger 0x0002
function M.level23_inf_f430(bp, sb, ra)
    local ctx = {}
    -- 11A3
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 465: the mask of the trigger 0x0002
function M.level23_inf_f465(bp, sb, ra)
    local ctx = {}
    -- 11A9
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 532: the mask of the trigger 0x0083
function M.level23_inf_f532(bp, sb, ra)
    local v108
    local ctx = {}
    -- 11AF
    v108 = M.level23_inf_sub_0226(532, 552, 2, (bp - 5), bp, 4534)
    -- 11B6
    return RET
end

-- the function 533: the mask of the trigger 0x0040
function M.level23_inf_f533(bp, sb, ra)
    local ctx = {}
    -- 11B9
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (254)) and 1 or 0))) == 0) then
            goto L11CC
        end
    -- 11C6
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(502, 0, ctx))
            goto L11D1
    -- 11CC
    ::L11CC::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 29, ctx))
    -- 11D1
    ::L11D1::
    return RET
end

-- the function 308: the mask of the trigger 0x0002
function M.level23_inf_f308(bp, sb, ra)
    local v109
    local ctx = {}
    -- 11D3
    v109 = M.level23_inf_sub_0220((bp - 2), bp, 4565)
    -- 11D5
    return RET
end

-- the function 309: the mask of the trigger 0x0002
function M.level23_inf_f309(bp, sb, ra)
    local v110
    local ctx = {}
    -- 11D7
    v110 = M.level23_inf_sub_021A((bp - 2), bp, 4569)
    -- 11D9
    return RET
end

-- the function 154: the mask of the trigger 0x018A
function M.level23_inf_f154(bp, sb, ra)
    local v111
    local ctx = {}
    -- 11DB
    v111 = M.level23_inf_sub_0547(154, 1, (bp - 4), bp, 4576)
    -- 11E0
    R[7] = i16(v111)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L11ED
        end
    -- 11E8
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(186, 0, ctx))
    -- 11ED
    ::L11ED::
    return RET
end

-- the function 218: the mask of the trigger 0x018A
function M.level23_inf_f218(bp, sb, ra)
    local v112
    local ctx = {}
    -- 11EF
    v112 = M.level23_inf_sub_0547(218, 1, (bp - 4), bp, 4596)
    -- 11F4
    R[7] = i16(v112)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L1201
        end
    -- 11FC
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(186, 0, ctx))
    -- 1201
    ::L1201::
    return RET
end

-- the function 312: the mask of the trigger 0x018A
function M.level23_inf_f312(bp, sb, ra)
    local v113
    local ctx = {}
    -- 1203
    v113 = M.level23_inf_sub_0547(312, 1, (bp - 4), bp, 4616)
    -- 1208
    R[7] = i16(v113)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L1215
        end
    -- 1210
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(313, 0, ctx))
    -- 1215
    ::L1215::
    return RET
end

-- the function 314: the mask of the trigger 0x018A
function M.level23_inf_f314(bp, sb, ra)
    local v114
    local ctx = {}
    -- 1217
    v114 = M.level23_inf_sub_0547(314, 1, (bp - 4), bp, 4636)
    -- 121C
    R[7] = i16(v114)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L1229
        end
    -- 1224
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(313, 0, ctx))
    -- 1229
    ::L1229::
    return RET
end

-- the function 341: the mask of the trigger 0x0040
function M.level23_inf_f341(bp, sb, ra)
    local ctx = {}
    -- 122B
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(374, 0, ctx))
    return RET
end

-- the function 405: the mask of the trigger 0x0040
function M.level23_inf_f405(bp, sb, ra)
    local ctx = {}
    -- 1232
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(374, 0, ctx))
    return RET
end

-- the function 412: the mask of the trigger 0x018A
function M.level23_inf_f412(bp, sb, ra)
    local v115
    local ctx = {}
    -- 1239
    v115 = M.level23_inf_sub_0547(412, 1, (bp - 4), bp, 4670)
    -- 123E
    R[7] = i16(v115)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L124B
        end
    -- 1246
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(444, 0, ctx))
    -- 124B
    ::L124B::
    return RET
end

-- the function 476: the mask of the trigger 0x018A
function M.level23_inf_f476(bp, sb, ra)
    local v116
    local ctx = {}
    -- 124D
    v116 = M.level23_inf_sub_0547(476, 1, (bp - 4), bp, 4690)
    -- 1252
    R[7] = i16(v116)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L125F
        end
    -- 125A
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(444, 0, ctx))
    -- 125F
    ::L125F::
    return RET
end

-- the function 474: the mask of the trigger 0x018A
function M.level23_inf_f474(bp, sb, ra)
    local v117
    local ctx = {}
    -- 1261
    v117 = M.level23_inf_sub_0547(474, 1, (bp - 4), bp, 4710)
    -- 1266
    R[7] = i16(v117)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L1273
        end
    -- 126E
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(506, 0, ctx))
    -- 1273
    ::L1273::
    return RET
end

-- the function 538: the mask of the trigger 0x018A
function M.level23_inf_f538(bp, sb, ra)
    local v118
    local ctx = {}
    -- 1275
    v118 = M.level23_inf_sub_0547(538, 1, (bp - 4), bp, 4730)
    -- 127A
    R[7] = i16(v118)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L1287
        end
    -- 1282
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(506, 0, ctx))
    -- 1287
    ::L1287::
    return RET
end

-- the function 604: the mask of the trigger 0x018A
function M.level23_inf_f604(bp, sb, ra)
    local v119
    local ctx = {}
    -- 1289
    v119 = M.level23_inf_sub_0547(604, 1, (bp - 4), bp, 4750)
    -- 128E
    R[7] = i16(v119)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L129B
        end
    -- 1296
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(636, 0, ctx))
    -- 129B
    ::L129B::
    return RET
end

-- the function 668: the mask of the trigger 0x018A
function M.level23_inf_f668(bp, sb, ra)
    local v120
    local ctx = {}
    -- 129D
    v120 = M.level23_inf_sub_0547(668, 1, (bp - 4), bp, 4770)
    -- 12A2
    R[7] = i16(v120)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L12AF
        end
    -- 12AA
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(636, 0, ctx))
    -- 12AF
    ::L12AF::
    return RET
end

-- the function 631: the mask of the trigger 0x018A
function M.level23_inf_f631(bp, sb, ra)
    local v121
    local ctx = {}
    -- 12B1
    v121 = M.level23_inf_sub_0547(631, 1, (bp - 4), bp, 4790)
    -- 12B6
    R[7] = i16(v121)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L12C3
        end
    -- 12BE
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(632, 0, ctx))
    -- 12C3
    ::L12C3::
    return RET
end

-- the function 633: the mask of the trigger 0x018A
function M.level23_inf_f633(bp, sb, ra)
    local v122
    local ctx = {}
    -- 12C5
    v122 = M.level23_inf_sub_0547(633, 1, (bp - 4), bp, 4810)
    -- 12CA
    R[7] = i16(v122)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L12D7
        end
    -- 12D2
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(632, 0, ctx))
    -- 12D7
    ::L12D7::
    return RET
end

-- the function 797: the mask of the trigger 0x0040
function M.level23_inf_f797(bp, sb, ra)
    local ctx = {}
    -- 12D9
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(828, 0, ctx))
    return RET
end

-- the function 861: the mask of the trigger 0x0040
function M.level23_inf_f861(bp, sb, ra)
    local ctx = {}
    -- 12E0
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(828, 0, ctx))
    return RET
end

-- the function 891: the mask of the trigger 0x0400
function M.level23_inf_f891(bp, sb, ra)
    local v123
    local ctx = {}
    -- 12E7
    v123 = M.level23_inf_sub_0331(859, 2, 187, 0, 0, 0, 0, 6, 224, -1, (bp - 12), bp, 4854)
    -- 12F6
    return RET
end

-- the function 859: the mask of the trigger 0x0040
function M.level23_inf_f859(bp, sb, ra)
    local v124
    local ctx = {}
    -- 12F9
    v124 = M.level23_inf_sub_0331(859, 2, 187, 0, 0, 0, 0, 6, 224, -1, (bp - 12), bp, 4872)
    -- 1308
    R[7] = i16(v124)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L1315
        end
    -- 1310
    ctx = {}
    RET = i16(olol_createHandItem(53, 0, 0, ctx))
    -- 1315
    ::L1315::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L1320
        end
    -- 131A
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    -- 1320
    ::L1320::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L132B
        end
    -- 1325
    ctx = {}
    RET = i16(olol_createHandItem(215, 0, 0, ctx))
    -- 132B
    ::L132B::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L1336
        end
    -- 1330
    ctx = {}
    RET = i16(olol_createHandItem(215, 0, 0, ctx))
    -- 1336
    ::L1336::
    if ((((((R[7]) == (5)) and 1 or 0))) == 0) then
            goto L1341
        end
    -- 133B
    ctx = {}
    RET = i16(olol_createHandItem(189, 0, 0, ctx))
    -- 1341
    ::L1341::
    if ((((((R[7]) == (6)) and 1 or 0))) == 0) then
            goto L134C
        end
    -- 1346
    ctx = {}
    RET = i16(olol_createHandItem(269, 3, 0, ctx))
    -- 134C
    ::L134C::
    return RET
end

-- the function 725: the mask of the trigger 0x0002
function M.level23_inf_f725(bp, sb, ra)
    local v125
    local ctx = {}
    -- 134E
    v125 = M.level23_inf_sub_021A((bp - 2), bp, 4944)
    -- 1350
    return RET
end

-- the function 789: the mask of the trigger 0x0002
function M.level23_inf_f789(bp, sb, ra)
    local v126
    local ctx = {}
    -- 1352
    v126 = M.level23_inf_sub_0220((bp - 2), bp, 4948)
    -- 1354
    return RET
end

-- the function 201: the mask of the trigger 0x0800
function M.level23_inf_f201(bp, sb, ra)
    local v127
    local ctx = {}
    -- 1356
    v127 = M.level23_inf_sub_01DB(201, (bp - 3), bp, 4954)
    -- 135A
    return RET
end

-- the function 169: the mask of the trigger 0x0800
function M.level23_inf_f169(bp, sb, ra)
    local v128
    local ctx = {}
    -- 135D
    v128 = M.level23_inf_sub_01DB(169, (bp - 3), bp, 4961)
    -- 1361
    return RET
end

-- the function 408: the mask of the trigger 0x0800
function M.level23_inf_f408(bp, sb, ra)
    local v129
    local ctx = {}
    -- 1364
    v129 = M.level23_inf_sub_01DB(408, (bp - 3), bp, 4968)
    -- 1368
    return RET
end

-- the function 846: the mask of the trigger 0x0800
function M.level23_inf_f846(bp, sb, ra)
    local v130
    local ctx = {}
    -- 136B
    v130 = M.level23_inf_sub_01DB(846, (bp - 3), bp, 4975)
    -- 136F
    return RET
end

-- the function 942: the mask of the trigger 0x0800
function M.level23_inf_f942(bp, sb, ra)
    local v131
    local ctx = {}
    -- 1372
    v131 = M.level23_inf_sub_01DB(942, (bp - 3), bp, 4982)
    -- 1376
    return RET
end

-- the subroutine at 1378
function M.level23_inf_sub_1378(bp, sb, ra)
    local F = M.frame(4984)
    local c132, c9, p133, p134
    local ctx = {}
    -- 1378
    ctx = {}
    RET = i16(olol_rollDice(1, 9, ctx))
    F.l1 = i16(RET)
    -- 1380
    ::L1380::
    if ((((((9) > (F.l1)) and 1 or 0))) == 0) then
            goto L1394
        end
    -- 1385
    c132 = F.l1
    c9 = F.l1
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(F.l1, ctx))
    if ((RET) == 0) then
            goto L138F
        end
    -- 138B
    RET = i16(c9)
    do
        return RET
    end
    -- 138F
    ::L138F::
    F.l1 = i16(i16((c9) + (1)))
            goto L1380
    -- 1394
    ::L1394::
    F.l1 = i16(0)
    -- 1396
    ::L1396::
    if ((((((9) > (F.l1)) and 1 or 0))) == 0) then
            goto L13AA
        end
    -- 139B
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(F.l1, ctx))
    if ((RET) == 0) then
            goto L13A5
        end
    -- 13A1
    RET = i16(F.l1)
    do
        return RET
    end
    -- 13A5
    ::L13A5::
    F.l1 = i16(i16((F.l1) + (1)))
            goto L1396
    -- 13AA
    ::L13AA::
    RET = i16(0)
    return RET
end

-- the function 89: the mask of the trigger 0x0040
function M.level23_inf_f89(bp, sb, ra)
    local c135, c137, v136
    local ctx = {}
    -- 13B1
    ctx = {}
    RET = i16(olol_playSoundEffect(162, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c135 = RET
    v136 = M.level23_inf_sub_1378((bp - 6), bp, 5057)
    -- 13C1
    c137 = v136
    ctx = {}
    RET = i16(olol_inflictDamage(v136, c135, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 30, ctx))
    return RET
end

-- the function 153: the mask of the trigger 0x0040
function M.level23_inf_f153(bp, sb, ra)
    local c135, c137, v138
    local ctx = {}
    -- 13CE
    ctx = {}
    RET = i16(olol_playSoundEffect(162, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c135 = RET
    v138 = M.level23_inf_sub_1378((bp - 6), bp, 5086)
    -- 13DE
    c137 = v138
    ctx = {}
    RET = i16(olol_inflictDamage(v138, c135, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 30, ctx))
    return RET
end

-- the function 368: the mask of the trigger 0x0040
function M.level23_inf_f368(bp, sb, ra)
    local c135, c137, v139
    local ctx = {}
    -- 13EB
    ctx = {}
    RET = i16(olol_playSoundEffect(162, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c135 = RET
    v139 = M.level23_inf_sub_1378((bp - 6), bp, 5115)
    -- 13FB
    c137 = v139
    ctx = {}
    RET = i16(olol_inflictDamage(v139, c135, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 30, ctx))
    return RET
end

-- the function 370: the mask of the trigger 0x0040
function M.level23_inf_f370(bp, sb, ra)
    local c135, c137, v140
    local ctx = {}
    -- 1408
    ctx = {}
    RET = i16(olol_playSoundEffect(162, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c135 = RET
    v140 = M.level23_inf_sub_1378((bp - 6), bp, 5144)
    -- 1418
    c137 = v140
    ctx = {}
    RET = i16(olol_inflictDamage(v140, c135, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 30, ctx))
    return RET
end

-- the function 73: the mask of the trigger 0x0040
function M.level23_inf_f73(bp, sb, ra)
    local c135, c137, v141
    local ctx = {}
    -- 1425
    ctx = {}
    RET = i16(olol_playSoundEffect(162, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c135 = RET
    v141 = M.level23_inf_sub_1378((bp - 6), bp, 5173)
    -- 1435
    c137 = v141
    ctx = {}
    RET = i16(olol_inflictDamage(v141, c135, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 30, ctx))
    return RET
end

-- the function 137: the mask of the trigger 0x0040
function M.level23_inf_f137(bp, sb, ra)
    local c135, c137, v142
    local ctx = {}
    -- 1442
    ctx = {}
    RET = i16(olol_playSoundEffect(162, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c135 = RET
    v142 = M.level23_inf_sub_1378((bp - 6), bp, 5202)
    -- 1452
    c137 = v142
    ctx = {}
    RET = i16(olol_inflictDamage(v142, c135, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 30, ctx))
    return RET
end

-- the function 761: the mask of the trigger 0x0040
function M.level23_inf_f761(bp, sb, ra)
    local ctx = {}
    -- 145F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(6, 0, 31, ctx))
    return RET
end

-- the function 953: the mask of the trigger 0x0040
function M.level23_inf_f953(bp, sb, ra)
    local ctx = {}
    -- 1466
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(i16((3) | (112)), 0, 32, ctx))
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
    { name = "level23_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level23_inf_sub_0021", kind = "subroutine", index = 33, formals = 3, frame = 3 },
    { name = "level23_inf_sub_0064", kind = "subroutine", index = 100, formals = 6, frame = 3 },
    { name = "level23_inf_sub_00AC", kind = "subroutine", index = 172, formals = 3, frame = 3 },
    { name = "level23_inf_sub_00CF", kind = "subroutine", index = 207, formals = 4, frame = 3 },
    { name = "level23_inf_sub_00FA", kind = "subroutine", index = 250, formals = 1, frame = 3 },
    { name = "level23_inf_sub_0114", kind = "subroutine", index = 276, formals = 0, frame = 3 },
    { name = "level23_inf_sub_011B", kind = "subroutine", index = 283, formals = 3, frame = 3 },
    { name = "level23_inf_sub_016D", kind = "subroutine", index = 365, formals = 5, frame = 3 },
    { name = "level23_inf_sub_0184", kind = "subroutine", index = 388, formals = 6, frame = 3 },
    { name = "level23_inf_sub_019D", kind = "subroutine", index = 413, formals = 4, frame = 3 },
    { name = "level23_inf_sub_01AA", kind = "subroutine", index = 426, formals = 4, frame = 3 },
    { name = "level23_inf_sub_01CA", kind = "subroutine", index = 458, formals = 4, frame = 3 },
    { name = "level23_inf_sub_01DB", kind = "subroutine", index = 475, formals = 1, frame = 3 },
    { name = "level23_inf_sub_01E8", kind = "subroutine", index = 488, formals = 0, frame = 3 },
    { name = "level23_inf_sub_021A", kind = "subroutine", index = 538, formals = 0, frame = 3 },
    { name = "level23_inf_sub_0220", kind = "subroutine", index = 544, formals = 0, frame = 3 },
    { name = "level23_inf_sub_0226", kind = "subroutine", index = 550, formals = 3, frame = 3 },
    { name = "level23_inf_sub_027B", kind = "subroutine", index = 635, formals = 6, frame = 3 },
    { name = "level23_inf_sub_0331", kind = "subroutine", index = 817, formals = 10, frame = 3 },
    { name = "level23_inf_sub_04D9", kind = "subroutine", index = 1241, formals = 3, frame = 3 },
    { name = "level23_inf_sub_0547", kind = "subroutine", index = 1351, formals = 2, frame = 3 },
    { name = "level23_inf_f1028", kind = "function", index = 1028, formals = 0, frame = 3 },
    { name = "level23_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level23_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level23_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level23_inf_f1009", kind = "function", index = 1009, formals = 0, frame = 3 },
    { name = "level23_inf_f939", kind = "function", index = 939, formals = 0, frame = 3 },
    { name = "level23_inf_f784", kind = "function", index = 784, formals = 0, frame = 3 },
    { name = "level23_inf_f780", kind = "function", index = 780, formals = 0, frame = 3 },
    { name = "level23_inf_f748", kind = "function", index = 748, formals = 0, frame = 3 },
    { name = "level23_inf_f809", kind = "function", index = 809, formals = 0, frame = 3 },
    { name = "level23_inf_f840", kind = "function", index = 840, formals = 0, frame = 3 },
    { name = "level23_inf_f964", kind = "function", index = 964, formals = 0, frame = 3 },
    { name = "level23_inf_f933", kind = "function", index = 933, formals = 0, frame = 3 },
    { name = "level23_inf_f995", kind = "function", index = 995, formals = 0, frame = 3 },
    { name = "level23_inf_f832", kind = "function", index = 832, formals = 0, frame = 3 },
    { name = "level23_inf_f768", kind = "function", index = 768, formals = 0, frame = 3 },
    { name = "level23_inf_f736", kind = "function", index = 736, formals = 0, frame = 3 },
    { name = "level23_inf_f769", kind = "function", index = 769, formals = 0, frame = 3 },
    { name = "level23_inf_f738", kind = "function", index = 738, formals = 0, frame = 3 },
    { name = "level23_inf_f706", kind = "function", index = 706, formals = 0, frame = 3 },
    { name = "level23_inf_f674", kind = "function", index = 674, formals = 0, frame = 3 },
    { name = "level23_inf_f767", kind = "function", index = 767, formals = 0, frame = 3 },
    { name = "level23_inf_f772", kind = "function", index = 772, formals = 0, frame = 3 },
    { name = "level23_inf_f739", kind = "function", index = 739, formals = 0, frame = 3 },
    { name = "level23_inf_f705", kind = "function", index = 705, formals = 0, frame = 3 },
    { name = "level23_inf_f582", kind = "function", index = 582, formals = 0, frame = 3 },
    { name = "level23_inf_f487", kind = "function", index = 487, formals = 0, frame = 3 },
    { name = "level23_inf_f359", kind = "function", index = 359, formals = 0, frame = 3 },
    { name = "level23_inf_f295", kind = "function", index = 295, formals = 0, frame = 3 },
    { name = "level23_inf_f231", kind = "function", index = 231, formals = 0, frame = 3 },
    { name = "level23_inf_f325", kind = "function", index = 325, formals = 0, frame = 3 },
    { name = "level23_inf_f258", kind = "function", index = 258, formals = 0, frame = 3 },
    { name = "level23_inf_f162", kind = "function", index = 162, formals = 0, frame = 3 },
    { name = "level23_inf_f354", kind = "function", index = 354, formals = 0, frame = 3 },
    { name = "level23_inf_f356", kind = "function", index = 356, formals = 0, frame = 3 },
    { name = "level23_inf_f515", kind = "function", index = 515, formals = 0, frame = 3 },
    { name = "level23_inf_f481", kind = "function", index = 481, formals = 0, frame = 3 },
    { name = "level23_inf_f485", kind = "function", index = 485, formals = 0, frame = 3 },
    { name = "level23_inf_f227", kind = "function", index = 227, formals = 0, frame = 3 },
    { name = "level23_inf_f291", kind = "function", index = 291, formals = 0, frame = 3 },
    { name = "level23_inf_f417", kind = "function", index = 417, formals = 0, frame = 3 },
    { name = "level23_inf_f419", kind = "function", index = 419, formals = 0, frame = 3 },
    { name = "level23_inf_f421", kind = "function", index = 421, formals = 0, frame = 3 },
    { name = "level23_inf_f451", kind = "function", index = 451, formals = 0, frame = 3 },
    { name = "level23_inf_f321", kind = "function", index = 321, formals = 0, frame = 3 },
    { name = "level23_inf_f226", kind = "function", index = 226, formals = 0, frame = 3 },
    { name = "level23_inf_f290", kind = "function", index = 290, formals = 0, frame = 3 },
    { name = "level23_inf_f68", kind = "function", index = 68, formals = 0, frame = 3 },
    { name = "level23_inf_f70", kind = "function", index = 70, formals = 0, frame = 3 },
    { name = "level23_inf_f102", kind = "function", index = 102, formals = 0, frame = 3 },
    { name = "level23_inf_f269", kind = "function", index = 269, formals = 0, frame = 3 },
    { name = "level23_inf_f237", kind = "function", index = 237, formals = 0, frame = 3 },
    { name = "level23_inf_f41", kind = "function", index = 41, formals = 0, frame = 3 },
    { name = "level23_inf_f9", kind = "function", index = 9, formals = 0, frame = 3 },
    { name = "level23_inf_f11", kind = "function", index = 11, formals = 0, frame = 3 },
    { name = "level23_inf_f23", kind = "function", index = 23, formals = 0, frame = 3 },
    { name = "level23_inf_f25", kind = "function", index = 25, formals = 0, frame = 3 },
    { name = "level23_inf_f43", kind = "function", index = 43, formals = 0, frame = 3 },
    { name = "level23_inf_f46", kind = "function", index = 46, formals = 0, frame = 3 },
    { name = "level23_inf_f79", kind = "function", index = 79, formals = 0, frame = 3 },
    { name = "level23_inf_f105", kind = "function", index = 105, formals = 0, frame = 3 },
    { name = "level23_inf_f121", kind = "function", index = 121, formals = 0, frame = 3 },
    { name = "level23_inf_f369", kind = "function", index = 369, formals = 0, frame = 3 },
    { name = "level23_inf_f114", kind = "function", index = 114, formals = 0, frame = 3 },
    { name = "level23_inf_f83", kind = "function", index = 83, formals = 0, frame = 3 },
    { name = "level23_inf_f85", kind = "function", index = 85, formals = 0, frame = 3 },
    { name = "level23_inf_f55", kind = "function", index = 55, formals = 0, frame = 3 },
    { name = "level23_inf_f57", kind = "function", index = 57, formals = 0, frame = 3 },
    { name = "level23_inf_f823", kind = "function", index = 823, formals = 0, frame = 3 },
    { name = "level23_inf_f887", kind = "function", index = 887, formals = 0, frame = 3 },
    { name = "level23_inf_sub_0E36", kind = "subroutine", index = 3638, formals = 5, frame = 3 },
    { name = "level23_inf_sub_0EB5", kind = "subroutine", index = 3765, formals = 3, frame = 3 },
    { name = "level23_inf_f857", kind = "function", index = 857, formals = 0, frame = 3 },
    { name = "level23_inf_f792", kind = "function", index = 792, formals = 0, frame = 3 },
    { name = "level23_inf_f920", kind = "function", index = 920, formals = 0, frame = 3 },
    { name = "level23_inf_f902", kind = "function", index = 902, formals = 0, frame = 3 },
    { name = "level23_inf_f709", kind = "function", index = 709, formals = 0, frame = 3 },
    { name = "level23_inf_f645", kind = "function", index = 645, formals = 0, frame = 3 },
    { name = "level23_inf_f650", kind = "function", index = 650, formals = 0, frame = 3 },
    { name = "level23_inf_f687", kind = "function", index = 687, formals = 0, frame = 3 },
    { name = "level23_inf_f586", kind = "function", index = 586, formals = 0, frame = 3 },
    { name = "level23_inf_f593", kind = "function", index = 593, formals = 0, frame = 3 },
    { name = "level23_inf_f522", kind = "function", index = 522, formals = 0, frame = 3 },
    { name = "level23_inf_f494", kind = "function", index = 494, formals = 0, frame = 3 },
    { name = "level23_inf_f528", kind = "function", index = 528, formals = 0, frame = 3 },
    { name = "level23_inf_f426", kind = "function", index = 426, formals = 0, frame = 3 },
    { name = "level23_inf_f430", kind = "function", index = 430, formals = 0, frame = 3 },
    { name = "level23_inf_f465", kind = "function", index = 465, formals = 0, frame = 3 },
    { name = "level23_inf_f532", kind = "function", index = 532, formals = 0, frame = 3 },
    { name = "level23_inf_f533", kind = "function", index = 533, formals = 0, frame = 3 },
    { name = "level23_inf_f308", kind = "function", index = 308, formals = 0, frame = 3 },
    { name = "level23_inf_f309", kind = "function", index = 309, formals = 0, frame = 3 },
    { name = "level23_inf_f154", kind = "function", index = 154, formals = 0, frame = 3 },
    { name = "level23_inf_f218", kind = "function", index = 218, formals = 0, frame = 3 },
    { name = "level23_inf_f312", kind = "function", index = 312, formals = 0, frame = 3 },
    { name = "level23_inf_f314", kind = "function", index = 314, formals = 0, frame = 3 },
    { name = "level23_inf_f341", kind = "function", index = 341, formals = 0, frame = 3 },
    { name = "level23_inf_f405", kind = "function", index = 405, formals = 0, frame = 3 },
    { name = "level23_inf_f412", kind = "function", index = 412, formals = 0, frame = 3 },
    { name = "level23_inf_f476", kind = "function", index = 476, formals = 0, frame = 3 },
    { name = "level23_inf_f474", kind = "function", index = 474, formals = 0, frame = 3 },
    { name = "level23_inf_f538", kind = "function", index = 538, formals = 0, frame = 3 },
    { name = "level23_inf_f604", kind = "function", index = 604, formals = 0, frame = 3 },
    { name = "level23_inf_f668", kind = "function", index = 668, formals = 0, frame = 3 },
    { name = "level23_inf_f631", kind = "function", index = 631, formals = 0, frame = 3 },
    { name = "level23_inf_f633", kind = "function", index = 633, formals = 0, frame = 3 },
    { name = "level23_inf_f797", kind = "function", index = 797, formals = 0, frame = 3 },
    { name = "level23_inf_f861", kind = "function", index = 861, formals = 0, frame = 3 },
    { name = "level23_inf_f891", kind = "function", index = 891, formals = 0, frame = 3 },
    { name = "level23_inf_f859", kind = "function", index = 859, formals = 0, frame = 3 },
    { name = "level23_inf_f725", kind = "function", index = 725, formals = 0, frame = 3 },
    { name = "level23_inf_f789", kind = "function", index = 789, formals = 0, frame = 3 },
    { name = "level23_inf_f201", kind = "function", index = 201, formals = 0, frame = 3 },
    { name = "level23_inf_f169", kind = "function", index = 169, formals = 0, frame = 3 },
    { name = "level23_inf_f408", kind = "function", index = 408, formals = 0, frame = 3 },
    { name = "level23_inf_f846", kind = "function", index = 846, formals = 0, frame = 3 },
    { name = "level23_inf_f942", kind = "function", index = 942, formals = 0, frame = 3 },
    { name = "level23_inf_sub_1378", kind = "subroutine", index = 4984, formals = 0, frame = 3 },
    { name = "level23_inf_f89", kind = "function", index = 89, formals = 0, frame = 3 },
    { name = "level23_inf_f153", kind = "function", index = 153, formals = 0, frame = 3 },
    { name = "level23_inf_f368", kind = "function", index = 368, formals = 0, frame = 3 },
    { name = "level23_inf_f370", kind = "function", index = 370, formals = 0, frame = 3 },
    { name = "level23_inf_f73", kind = "function", index = 73, formals = 0, frame = 3 },
    { name = "level23_inf_f137", kind = "function", index = 137, formals = 0, frame = 3 },
    { name = "level23_inf_f761", kind = "function", index = 761, formals = 0, frame = 3 },
    { name = "level23_inf_f953", kind = "function", index = 953, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "NECROSAP.SHP",
    "DARKCOM.CPS",
    "DARKCOM",
    "COMNDR2",
    "DARKCOS",
    "BIGVIC",
    "DARKVIC",
    "DRKCMNDR.SHP",
    "ORCLDR1",
    "SWING1",
    "MALEOOF2",
    "DCOM_EMP.CPS",
    "XEOBTK",
    "KNOWLTK1",
    "KNOWLTK.CPS",
    "XEOBTK.CPS",
    "KNOWLTK2",
    "KNOWLTK3",
    "KNOWLTK4",
    "KNOWLTK5",
    "KNOWLE",
    "XEOB",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1028] = 65535,
    [1024] = 65535,
    [1026] = 65535,
    [1025] = 65535,
    [1009] = 131,
    [939] = 64,
    [784] = 128,
    [780] = 131,
    [748] = 64,
    [809] = 64,
    [840] = 2,
    [964] = 64,
    [933] = 64,
    [995] = 2,
    [832] = 64,
    [768] = 2,
    [736] = 2,
    [769] = 2,
    [738] = 2,
    [706] = 2,
    [674] = 2,
    [767] = 64,
    [772] = 64,
    [739] = 64,
    [705] = 64,
    [582] = 394,
    [487] = 394,
    [359] = 394,
    [295] = 394,
    [231] = 64,
    [325] = 131,
    [258] = 131,
    [162] = 130,
    [354] = 130,
    [356] = 130,
    [515] = 130,
    [481] = 64,
    [485] = 64,
    [227] = 130,
    [291] = 130,
    [417] = 394,
    [419] = 394,
    [421] = 394,
    [451] = 2,
    [321] = 64,
    [226] = 394,
    [290] = 394,
    [68] = 64,
    [70] = 2,
    [102] = 2,
    [269] = 1024,
    [237] = 64,
    [41] = 64,
    [9] = 2,
    [11] = 2,
    [23] = 2,
    [25] = 2,
    [43] = 64,
    [46] = 64,
    [79] = 394,
    [105] = 2048,
    [121] = 2048,
    [369] = 2048,
    [114] = 64,
    [83] = 394,
    [85] = 394,
    [55] = 64,
    [57] = 64,
    [823] = 64,
    [887] = 64,
    [857] = 2,
    [792] = 130,
    [920] = 130,
    [902] = 2,
    [709] = 394,
    [645] = 394,
    [650] = 2,
    [687] = 2,
    [586] = 2,
    [593] = 2,
    [522] = 2,
    [494] = 2,
    [528] = 2,
    [426] = 2,
    [430] = 2,
    [465] = 2,
    [532] = 131,
    [533] = 64,
    [308] = 2,
    [309] = 2,
    [154] = 394,
    [218] = 394,
    [312] = 394,
    [314] = 394,
    [341] = 64,
    [405] = 64,
    [412] = 394,
    [476] = 394,
    [474] = 394,
    [538] = 394,
    [604] = 394,
    [668] = 394,
    [631] = 394,
    [633] = 394,
    [797] = 64,
    [861] = 64,
    [891] = 1024,
    [859] = 64,
    [725] = 2,
    [789] = 2,
    [201] = 2048,
    [169] = 2048,
    [408] = 2048,
    [846] = 2048,
    [942] = 2048,
    [89] = 64,
    [153] = 64,
    [368] = 64,
    [370] = 64,
    [73] = 64,
    [137] = 64,
    [761] = 64,
    [953] = 64,
}

return M
