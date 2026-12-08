-- Lands of Lore: the script LEVEL22.INF (the pack L22.PAK)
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
function M.level22_inf_main(a1, a2, bp, sb, ra)
    local F = M.frame(0)
    local c1, c2
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16((((RET) == 0) and 1 or 0))
    c1 = F.l1
    c2 = F.l1
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, F.l1, ctx))
    RET = i16(c2)
    return RET
end

-- the subroutine at 0013
function M.level22_inf_sub_0013(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 0013
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a4, 1, 0, a3, 0, ctx))
    if ((((((a2) == (1)) and 1 or 0))) == 0) then
            goto L0034
        end
    -- 0030
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0034
    ::L0034::
    if ((((((a2) == (2)) and 1 or 0))) == 0) then
            goto L003D
        end
    -- 0039
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    -- 003D
    ::L003D::
    return RET
end

-- the subroutine at 003E
function M.level22_inf_sub_003E(a1, bp, sb, ra)
    local ctx = {}
    -- 003E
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

-- the subroutine at 0058
function M.level22_inf_sub_0058(a1, bp, sb, ra)
    local ctx = {}
    -- 0058
    ctx = {}
    RET = i16(olol_copyRegion(0, a1, 0, 0, 320, 120, 0, 6, ctx))
    return RET
end

-- the subroutine at 0064
function M.level22_inf_sub_0064(a1, bp, sb, ra)
    local ctx = {}
    -- 0064
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, a1, 320, 120, 6, 0, ctx))
    return RET
end

-- the subroutine at 0070
function M.level22_inf_sub_0070(a1, a2, a3, bp, sb, ra)
    local F = M.frame(112)
    local p3
    local ctx = {}
    -- 0070
    R[7] = i16(0)
    if ((((((a1) == (5)) and 1 or 0))) == 0) then
            goto L0080
        end
    -- 0078
    ctx = {}
    RET = i16(olol_setupDialogueButtons(2, 174, 139, -1, ctx))
    -- 0080
    ::L0080::
    if ((((((a1) == (4)) and 1 or 0))) == 0) then
            goto L008B
        end
    -- 0085
    ctx = {}
    RET = i16(olol_setupDialogueButtons(2, 12, 13, -1, ctx))
    -- 008B
    ::L008B::
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0097
        end
    -- 0090
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 139, -1, -1, ctx))
    -- 0097
    ::L0097::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L00A3
        end
    -- 009C
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 140, -1, -1, ctx))
    -- 00A3
    ::L00A3::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L00AB
        end
    -- 00A8
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 00AB
    ::L00AB::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L00C0
        end
    -- 00B0
    ::L00B0::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L00BD
        end
    -- 00B5
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L00BC
        end
    -- 00BB
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 00BC
    ::L00BC::
            goto L00B0
    -- 00BD
    ::L00BD::
    F.l1 = i16(R[7])
    p3 = F.l1
            goto L00D2
    -- 00C0
    ::L00C0::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00CC
        end
    -- 00C9
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 00CC
    ::L00CC::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p3 = F.l1
    -- 00D2
    ::L00D2::
    if ((a3) == 0) then
            goto L00D6
        end
    -- 00D5
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 00D6
    ::L00D6::
    RET = i16(p3)
    return RET
end

-- the subroutine at 00DC
function M.level22_inf_sub_00DC(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(220)
    local c4, c5, p6, v7
    local ctx = {}
    -- 00DC
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    p6 = (F.l1 or 0)
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L00F8
        end
    -- 00E5
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    ctx = {}
    RET = i16(olol_getWallType(416, 0, ctx))
    F.l1 = i16(RET)
    p6 = F.l1
    if ((F.l1) == 0) then
            goto L00F8
        end
    -- 00F4
    c4 = F.l1
    c5 = F.l1
    ctx = {}
    RET = i16(olol_queueSpeech(a5, F.l1, ctx))
    p6 = c5
    -- 00F8
    ::L00F8::
    v7 = M.level22_inf_sub_0070(a1, a2, a3, (bp - 6), bp, 253)
    -- 00FD
    RET = i16(v7)
    return RET
end

-- the subroutine at 0104
function M.level22_inf_sub_0104(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(260)
    local c5, v8
    local ctx = {}
    -- 0104
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v8 = M.level22_inf_sub_00DC(a4, a1, a5, a3, a6, (bp - 8), bp, 273)
    -- 0111
    F.l1 = i16(v8)
    c5 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c5)
    return RET
end

-- the subroutine at 011D
function M.level22_inf_sub_011D(a1, a2, a3, a4, bp, sb, ra)
    local v9
    local ctx = {}
    -- 011D
    v9 = M.level22_inf_sub_0104(0, a1, a2, a3, 1, a4, (bp - 8), bp, 293)
    -- 0125
    RET = i16(v9)
    return RET
end

-- the subroutine at 012A
function M.level22_inf_sub_012A(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(298)
    local c5, v10
    local ctx = {}
    -- 012A
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    v10 = M.level22_inf_sub_011D(a1, a2, a3, a4, (bp - 7), bp, 308)
    -- 0134
    F.l1 = i16(v10)
    c5 = F.l1
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 5, ctx))
    RET = i16(c5)
    return RET
end

-- the subroutine at 0141
function M.level22_inf_sub_0141(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(321)
    local c5, v11
    local ctx = {}
    -- 0141
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    v11 = M.level22_inf_sub_011D(a1, a2, a3, a4, (bp - 7), bp, 331)
    -- 014B
    F.l1 = i16(v11)
    c5 = F.l1
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    RET = i16(c5)
    return RET
end

-- the subroutine at 0158
function M.level22_inf_sub_0158(bp, sb, ra)
    local ctx = {}
    -- 0158
    ctx = {}
    RET = i16(olol_getAnimationLastPart(0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L016A
        end
    -- 0160
    ::L0160::
    ctx = {}
    RET = i16(olol_getAnimationLastPart(0, ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L016A
        end
    -- 0168
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0160
    -- 016A
    ::L016A::
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    return RET
end

-- the subroutine at 016E
function M.level22_inf_sub_016E(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(366)
    local c5, v12, v13
    local ctx = {}
    -- 016E
    v12 = M.level22_inf_sub_0158((bp - 3), bp, 369)
    -- 0171
    v13 = M.level22_inf_sub_011D(a1, a2, a3, a4, (bp - 7), bp, 375)
    -- 0177
    F.l1 = i16(v13)
    c5 = F.l1
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    RET = i16(c5)
    return RET
end

-- the subroutine at 0184
function M.level22_inf_sub_0184(a1, a2, a3, a4, bp, sb, ra)
    local v14
    local ctx = {}
    -- 0184
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L0193
        end
    -- 0189
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0193
    ::L0193::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v14 = M.level22_inf_sub_0070(a3, -1, 1, (bp - 5), bp, 415)
    -- 019F
    RET = i16(v14)
    return RET
end

-- the subroutine at 01A4
function M.level22_inf_sub_01A4(a1, a2, a3, a4, bp, sb, ra)
    local v15
    local ctx = {}
    -- 01A4
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 2, a2, ctx))
    v15 = M.level22_inf_sub_0070(a3, -1, 1, (bp - 5), bp, 432)
    -- 01B0
    RET = i16(v15)
    return RET
end

-- the subroutine at 01B5
function M.level22_inf_sub_01B5(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(437)
    local c22, p17, p19, p21, v16, v18, v20, v23, v24
    local ctx = {}
    -- 01B5
    ctx = {}
    RET = i16(olol_testGameFlag(a2, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0244
        end
    -- 01BE
    ctx = {}
    RET = i16(olol_getItemPrice(a4, ctx))
    a4 = i16(RET)
    ctx = {}
    RET = i16(olol_setWallType(416, 0, a1, ctx))
    p17 = (F.l1 or 0)
    if ((((((a1) == (86)) and 1 or 0))) == 0) then
            goto L01D7
        end
    -- 01CE
    v16 = M.level22_inf_sub_0141(a5, a6, 4, a4, (bp - 7), bp, 468)
    -- 01D4
    F.l1 = i16(v16)
    p17 = F.l1
    -- 01D7
    ::L01D7::
    p19 = p17
    if ((((((a1) == (83)) and 1 or 0))) == 0) then
            goto L01EB
        end
    -- 01DC
    ctx = {}
    RET = i16(olol_setWallType(416, 0, 0, ctx))
    v18 = M.level22_inf_sub_011D(a5, a6, 4, a4, (bp - 7), bp, 488)
    -- 01E8
    F.l1 = i16(v18)
    p19 = F.l1
    -- 01EB
    ::L01EB::
    p21 = p19
    if ((((((a1) == (80)) and 1 or 0))) == 0) then
            goto L01F9
        end
    -- 01F0
    v20 = M.level22_inf_sub_016E(a5, a6, 4, a4, (bp - 7), bp, 502)
    -- 01F6
    F.l1 = i16(v20)
    p21 = F.l1
    -- 01F9
    ::L01F9::
    ctx = {}
    RET = i16(olol_setWallType(416, 0, 0, ctx))
    if ((((((p21) == (1)) and 1 or 0))) == 0) then
            goto L0244
        end
    -- 0204
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    c22 = RET
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c22) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0214
        end
    -- 020B
    v23 = M.level22_inf_sub_0184(0, 149, 2, 0, (bp - 7), bp, 530)
    -- 0212
            goto L0244
    -- 0214
    ::L0214::
    ctx = {}
    RET = i16(olol_checkMoney(a4, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0225
        end
    -- 021C
    v24 = M.level22_inf_sub_0184(0, 150, 2, 0, (bp - 7), bp, 547)
    -- 0223
            goto L0244
    -- 0225
    ::L0225::
    ctx = {}
    RET = i16(olol_setGameFlag(a2, 1, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(i16(-(a4)), ctx))
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L023B
        end
    -- 0231
    ctx = {}
    RET = i16(olol_giveItem(a3, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(a3, 1, ctx))
            goto L0240
    -- 023B
    ::L023B::
    ctx = {}
    RET = i16(olol_createHandItem(a3, 0, 0, ctx))
    -- 0240
    ::L0240::
    RET = i16(1)
    do
        return RET
    end
    -- 0244
    ::L0244::
    RET = i16(0)
    return RET
end

-- the subroutine at 024A
function M.level22_inf_sub_024A(a1, a2, a3, a4, a5, a6, a7, bp, sb, ra)
    local F = M.frame(586)
    local c25, c26, c27, c29, c30, c31, c33, p34, p35, v28, v32
    local ctx = {}
    -- 024A
    ctx = {}
    RET = i16(olol_getItemPara(a2, 4, ctx))
    F.l1 = i16(RET)
    c25 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(a2, 16, ctx))
    F.l2 = i16(RET)
    c26 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(a2, 14, ctx))
    F.l3 = i16(RET)
    if ((((((i16((c26) & (4))) ~= 0) or ((((((F.l3) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L026E
        end
    -- 0266
    c27 = F.l3
    v28 = M.level22_inf_sub_011D(a4, a6, 2, 0, (bp - 10), bp, 620)
    -- 026C
    p34 = c27
    p35 = (F.l4 or 0)
            goto L02A2
    -- 026E
    ::L026E::
    F.l3 = i16(i16(idiv((F.l3), (a3))))
    c29 = F.l3
    c30 = F.l3
    ctx = {}
    RET = i16(olol_getItemPrice(F.l3, ctx))
    F.l3 = i16(RET)
    c31 = F.l3
    ctx = {}
    RET = i16(olol_setWallType(416, 0, a7, ctx))
    v32 = M.level22_inf_sub_011D(a4, a5, 4, c31, (bp - 10), bp, 643)
    -- 0283
    F.l4 = i16(v32)
    c33 = F.l4
    ctx = {}
    RET = i16(olol_setWallType(416, 0, 0, ctx))
    p34 = c31
    p35 = c33
    if ((((((c33) == (1)) and 1 or 0))) == 0) then
            goto L02A2
        end
    -- 0291
    if ((((((a1) ~= (-1)) and 1 or 0))) == 0) then
            goto L029A
        end
    -- 0296
    ctx = {}
    RET = i16(olol_setGameFlag(a1, 0, ctx))
    -- 029A
    ::L029A::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(c31, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 02A2
    ::L02A2::
    RET = i16(0)
    return RET
end

-- the subroutine at 02A8
function M.level22_inf_sub_02A8(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 02A8
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L02B7
        end
    -- 02AE
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 02B7
    ::L02B7::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02D6
        end
    -- 02C1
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
            goto L02F3
    -- 02D6
    ::L02D6::
    if ((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (64)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02EE
        end
    -- 02DF
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L02F3
    -- 02EE
    ::L02EE::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 02F3
    ::L02F3::
    return RET
end

-- the subroutine at 02F4
function M.level22_inf_sub_02F4(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(756)
    local c36
    local ctx = {}
    -- 02F4
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0307
        end
    -- 02FD
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 147, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0307
    ::L0307::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0324
        end
    -- 0317
    c36 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c36
    RET = i16(olol_playCharacterScriptChat(1, 0, 146, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0324
    ::L0324::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L0330
        end
    -- 0329
    c36 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L0336
    -- 0330
    ::L0330::
    c36 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 0336
    ::L0336::
    if ((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0352
        end
    -- 0347
    ctx = {}
    ctx[1] = c36
    RET = i16(olol_playCharacterScriptChat(1, 0, 145, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0352
    ::L0352::
    if ((((((c36) == (245)) and 1 or 0))) == 0) then
            goto L0382
        end
    -- 0358
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L036A
        end
    -- 035D
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c36
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 036A
    ::L036A::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L0381
        end
    -- 0373
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c36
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
    -- 0381
    ::L0381::
            goto L0383
    -- 0382
    ::L0382::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 0383
    ::L0383::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L0397
        end
    -- 0388
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L0392
        end
    -- 038D
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L0397
    -- 0392
    ::L0392::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    -- 0397
    ::L0397::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c36) == (a1)) and 1 or 0))) == 0) then
            goto L03A4
        end
    -- 039F
    RET = i16(2)
    do
        return RET
    end
    -- 03A4
    ::L03A4::
    RET = i16(1)
    return RET
end

-- the subroutine at 03AA
function M.level22_inf_sub_03AA(a1, a2, a3, a4, a5, bp, sb, ra)
    local v37
    local ctx = {}
    -- 03AA
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (a4)) and 1 or 0))) == 0) then
            goto L03E0
        end
    -- 03B0
    ctx = {}
    RET = i16(olol_initAnimStruct(a1, 1, i16((56) + (112)), 16, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(104, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 5, 10, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a3, ctx))
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L03DC
        end
    -- 03D2
    ctx = {}
    RET = i16(olol_delay(25, ctx))
    v37 = M.level22_inf_sub_0013(a2, 2, 1, 1, (bp - 6), bp, 987)
    -- 03DB
    -- 03DC
    ::L03DC::
    RET = i16(1)
    do
        return RET
    end
    -- 03E0
    ::L03E0::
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
    RET = i16(olol_setGlobalVar(0, 0, a5, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    RET = i16(0)
    return RET
end

-- the subroutine at 03F8
function M.level22_inf_sub_03F8(a1, a2, a3, bp, sb, ra)
    local F = M.frame(1016)
    local p38
    local ctx = {}
    -- 03F8
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    if ((RET) == 0) then
            goto L0404
        end
    -- 0400
    F.l1 = i16(297)
    p38 = F.l1
            goto L0407
    -- 0404
    ::L0404::
    F.l1 = i16(328)
    p38 = F.l1
    -- 0407
    ::L0407::
    ctx = {}
    RET = i16(olol_loadSoundFile(p38, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a3, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(358, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(357, 0, ctx))
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(p38, ctx))
    return RET
end

-- the subroutine at 0428
function M.level22_inf_sub_0428(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0428
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0445
        end
    -- 042D
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_calcNewBlockPosition(a1, i16((a2) ~ (2)), ctx))
    a1 = i16(RET)
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 148, ctx))
    -- 0445
    ::L0445::
    return RET
end

-- the subroutine at 0446
function M.level22_inf_sub_0446(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0446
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
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_calcNewBlockPosition(a1, i16((a2) ~ (2)), ctx))
    a1 = i16(RET)
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a1, ctx))
    return RET
end

-- the subroutine at 0463
function M.level22_inf_sub_0463(a1, a2, bp, sb, ra)
    local F = M.frame(1123)
    local c22, c42, c43, p41, p44, v39, v40
    local ctx = {}
    -- 0463
    ctx = {}
    RET = i16(olol_updateDrawPage2(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(357, ctx))
    if ((RET) == 0) then
            goto L0485
        end
    -- 046C
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L0482
        end
    -- 0474
    v39 = M.level22_inf_sub_0446(a1, i16((a2) ~ (2)), (bp - 7), bp, 1146)
    -- 047A
    ctx = {}
    RET = i16(olol_setGameFlag(585, 1, ctx))
    do
        return RET
    end
    -- 0482
    ::L0482::
    F.l1 = i16(0)
    p41 = F.l1
            goto L0499
    -- 0485
    ::L0485::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (a2)) and 1 or 0))) == 0) then
            goto L0497
        end
    -- 048B
    v40 = M.level22_inf_sub_0446(a1, a2, (bp - 7), bp, 1167)
    -- 048F
    ctx = {}
    RET = i16(olol_setGameFlag(585, 1, ctx))
    do
        return RET
    end
    -- 0497
    ::L0497::
    F.l1 = i16(1)
    p41 = F.l1
    -- 0499
    ::L0499::
    ctx = {}
    RET = i16(olol_testGameFlag(358, ctx))
    c22 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c42 = ((((((((RET) == (i16((a2) ~ (2)))) and 1 or 0))) ~= 0) and (((((p41) == 0) and 1 or 0)) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    p44 = (F.l2 or 0)
    if ((((((c22) ~= 0) and ((((((c42) ~= 0) or ((((((((((RET) == (a2)) and 1 or 0))) ~= 0) and ((p41) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L056F
        end
    -- 04B3
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c22 = i16((RET) ~ (2))
    ctx = {}
    RET = i16(olol_getWallType(a1, i16((RET) ~ (2)), ctx))
    R[7] = i16(RET)
    if ((((((((((R[7]) == (62)) and 1 or 0))) ~= 0) or ((((((R[7]) == (63)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04CD
        end
    -- 04C5
    ctx = {}
    ctx[1] = (F.l3 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 148, ctx))
    do
        return RET
    end
    -- 04CD
    ::L04CD::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c22 = RET
    ctx = {}
    RET = i16(olol_calcNewBlockPosition(a1, RET, ctx))
    F.l2 = i16(RET)
    c43 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(112, 0, 112, 0, 176, 120, 0, 6, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    if ((p41) == 0) then
            goto L0508
        end
    -- 04E3
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    if ((((((RET) == (60)) and 1 or 0))) == 0) then
            goto L04FA
        end
    -- 04EC
    ctx = {}
    RET = i16(olol_initAnimStruct(0, 1, i16((56) + (112)), 16, 0, i16((8) | (128)), ctx))
            goto L0507
    -- 04FA
    ::L04FA::
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 1, i16((61) + (112)), 23, 0, i16((8) | (128)), ctx))
    -- 0507
    ::L0507::
            goto L0532
    -- 0508
    ::L0508::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    if ((((((RET) == (60)) and 1 or 0))) == 0) then
            goto L0522
        end
    -- 0511
    ctx = {}
    RET = i16(olol_initAnimStruct(2, 1, i16((64) + (112)), 13, 0, i16((i16((8) | (16384))) | (128)), ctx))
            goto L0532
    -- 0522
    ::L0522::
    ctx = {}
    RET = i16(olol_initAnimStruct(3, 1, i16((64) + (112)), 20, 0, i16((i16((8) | (16384))) | (128)), ctx))
    -- 0532
    ::L0532::
    ctx = {}
    RET = i16(olol_playSoundEffect(104, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 5, 10, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(357, p41, ctx))
    if ((p41) == 0) then
            goto L0553
        end
    -- 0548
    ctx = {}
    RET = i16(olol_loadLevelGraphics(4, 102, 12, -15536, 4500, -1, ctx))
            goto L055D
    -- 0553
    ::L0553::
    ctx = {}
    RET = i16(olol_loadLevelGraphics(5, 102, 12, -15536, 4500, -1, ctx))
    -- 055D
    ::L055D::
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, c43, ctx))
    ctx = {}
    RET = i16(olol_updateDrawPage2(ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_restoreFadePalette(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    p44 = c43
    -- 056F
    ::L056F::
    return RET
end

-- the subroutine at 0571
function M.level22_inf_sub_0571(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(1393)
    local c22, c25, c45
    local ctx = {}
    -- 0571
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L057E
        end
    -- 057A
    RET = i16(0)
    do
        return RET
    end
    -- 057E
    ::L057E::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c25 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L069B
        end
    -- 058A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c25) == (31)) and 1 or 0))) ~= 0) or ((((((c25) == (34)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0652
        end
    -- 059C
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L05E8
        end
    -- 05A2
    if ((a4) == 0) then
            goto L05DB
        end
    -- 05A5
    c45 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L05C7
        end
    -- 05AE
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c25) == (31)) and 1 or 0))) == 0) then
            goto L05BC
        end
    -- 05B6
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 32, ctx))
            goto L05C1
    -- 05BC
    ::L05BC::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    -- 05C1
    ::L05C1::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L05D6
    -- 05C7
    ::L05C7::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c45
    ctx[5] = c25
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 05D6
    ::L05D6::
    RET = i16(0)
    do
        return RET
    end
    -- 05DB
    ::L05DB::
    c45 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c45
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 05E8
    ::L05E8::
    if ((((((((((F.l2) == (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L060E
        end
    -- 05F1
    c45 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c25) == (31)) and 1 or 0))) == 0) then
            goto L0600
        end
    -- 05FA
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 32, ctx))
            goto L0605
    -- 0600
    ::L0600::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    -- 0605
    ::L0605::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 060E
    ::L060E::
    c45 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L0622
        end
    -- 0618
    ctx = {}
    ctx[1] = c45
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0622
    ::L0622::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c25) == (31)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L063D
        end
    -- 0632
    ctx = {}
    ctx[1] = c45
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0643
    -- 063D
    ::L063D::
    ctx = {}
    ctx[1] = c45
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    -- 0643
    ::L0643::
    if ((((((0) < (c45)) and 1 or 0))) == 0) then
            goto L064D
        end
    -- 0648
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 064D
    ::L064D::
    RET = i16(0)
    do
        return RET
    end
    -- 0652
    ::L0652::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0661
        end
    -- 0657
    c45 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c25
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
    -- 0661
    ::L0661::
    c45 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0682
        end
    -- 066C
    if ((((((c25) == (32)) and 1 or 0))) == 0) then
            goto L0678
        end
    -- 0671
    ctx = {}
    ctx[1] = c45
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L067E
    -- 0678
    ::L0678::
    ctx = {}
    ctx[1] = c45
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 067E
    ::L067E::
    RET = i16(0)
    do
        return RET
    end
    -- 0682
    ::L0682::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L068F
        end
    -- 0689
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L0696
    -- 068F
    ::L068F::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 0696
    ::L0696::
    RET = i16(R[7])
    do
        return RET
    end
    -- 069B
    ::L069B::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0713
        end
    -- 06A1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0713
        end
    -- 06AA
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L06E9
        end
    -- 06B7
    if ((((((c25) == (31)) and 1 or 0))) == 0) then
            goto L06DA
        end
    -- 06BC
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L06D0
        end
    -- 06C1
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L06D9
    -- 06D0
    ::L06D0::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 06D9
    ::L06D9::
            goto L06E8
    -- 06DA
    ::L06DA::
    if ((((((c25) == (32)) and 1 or 0))) == 0) then
            goto L06E8
        end
    -- 06DF
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 06E8
    ::L06E8::
            goto L06F5
    -- 06E9
    ::L06E9::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 06F5
    ::L06F5::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c22 = ((((RET) ~= (31)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c22) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0710
        end
    -- 0706
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L0713
    -- 0710
    ::L0710::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 0713
    ::L0713::
    RET = i16(0)
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level22_inf_f1024(bp, sb, ra)
    local F = M.frame(1818)
    local p46
    local ctx = {}
    -- 071A
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    if ((RET) == 0) then
            goto L0726
        end
    -- 0722
    F.l1 = i16(297)
    p46 = F.l1
            goto L0729
    -- 0726
    ::L0726::
    F.l1 = i16(328)
    p46 = F.l1
    -- 0729
    ::L0729::
    ctx = {}
    RET = i16(olol_loadSoundFile(p46, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (30)), ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(p46, ctx))
    return RET
end

-- the function 1028: the mask of the trigger 0xFFFF
function M.level22_inf_f1028(bp, sb, ra)
    local v47
    local ctx = {}
    -- 0738
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0781
        end
    -- 0741
    ctx = {}
    RET = i16(olol_getWallType(43, 0, ctx))
    R[7] = i16(i16((RET) + (1)))
    ctx = {}
    RET = i16(olol_setWallType(43, 0, R[7], ctx))
    if ((((((R[7]) == (50)) and 1 or 0))) == 0) then
            goto L0781
        end
    -- 0753
    ctx = {}
    RET = i16(olol_loadSoundFile(328, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(352, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(145, 2, 46, ctx))
    ctx = {}
    RET = i16(olol_setWallType(145, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(328, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    v47 = M.level22_inf_sub_0184(0, 178, 2, 0, (bp - 6), bp, 1916)
    -- 077C
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    -- 0781
    ::L0781::
    return RET
end

-- the subroutine at 0782
function M.level22_inf_sub_0782(a1, a2, a3, a4, a5, a6, a7, a8, bp, sb, ra)
    local ctx = {}
    -- 0782
    ctx = {}
    ctx[1] = a8
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, a5, i16((i16(shl((1), (5)))) | (a6)), a7, ctx))
    return RET
end

-- the subroutine at 0791
function M.level22_inf_sub_0791(bp, sb, ra)
    local c48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63, v64, v65, v66, v67, v68
    local ctx = {}
    -- 0791
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0922
        end
    -- 079A
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c48 = i16((RET) - (1))
    v49 = M.level22_inf_sub_0782(76, 64, 192, 0, 1, c48, 4, 0, (bp - 10), bp, 1964)
    -- 07AC
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c48 = i16((RET) - (1))
    v50 = M.level22_inf_sub_0782(76, 192, 64, 0, 1, c48, 4, 0, (bp - 10), bp, 1983)
    -- 07BF
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v51 = M.level22_inf_sub_0782(52, 64, 192, 0, 2, c48, 4, 0, (bp - 10), bp, 2002)
    -- 07D2
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v52 = M.level22_inf_sub_0782(52, 192, 64, 0, 2, c48, 4, 0, (bp - 10), bp, 2021)
    -- 07E5
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c48 = i16((RET) - (1))
    v53 = M.level22_inf_sub_0782(217, 64, 192, 0, 1, c48, 4, 0, (bp - 10), bp, 2041)
    -- 07F9
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c48 = i16((RET) - (1))
    v54 = M.level22_inf_sub_0782(217, 192, 64, 0, 1, c48, 4, 0, (bp - 10), bp, 2061)
    -- 080D
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v55 = M.level22_inf_sub_0782(474, 64, 64, 0, 2, c48, 4, 0, (bp - 10), bp, 2080)
    -- 0820
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v56 = M.level22_inf_sub_0782(474, 64, 192, 0, 2, c48, 4, 0, (bp - 10), bp, 2100)
    -- 0834
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c48 = i16((RET) - (1))
    v57 = M.level22_inf_sub_0782(635, 64, 192, 0, 1, c48, 4, 0, (bp - 10), bp, 2120)
    -- 0848
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c48 = i16((RET) - (1))
    v58 = M.level22_inf_sub_0782(635, 192, 64, 0, 1, c48, 4, 0, (bp - 10), bp, 2140)
    -- 085C
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v59 = M.level22_inf_sub_0782(859, 64, 192, 0, 2, c48, 4, 0, (bp - 10), bp, 2160)
    -- 0870
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v60 = M.level22_inf_sub_0782(859, 192, 64, 0, 2, c48, 4, 0, (bp - 10), bp, 2180)
    -- 0884
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v61 = M.level22_inf_sub_0782(947, 192, 64, 0, 2, c48, 4, 0, (bp - 10), bp, 2200)
    -- 0898
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v62 = M.level22_inf_sub_0782(947, 64, 64, 0, 2, c48, 4, 0, (bp - 10), bp, 2219)
    -- 08AB
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c48 = i16((RET) - (1))
    v63 = M.level22_inf_sub_0782(971, 64, 192, 0, 1, c48, 4, 0, (bp - 10), bp, 2239)
    -- 08BF
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c48 = i16((RET) - (1))
    v64 = M.level22_inf_sub_0782(971, 192, 64, 0, 1, c48, 4, 0, (bp - 10), bp, 2259)
    -- 08D3
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v65 = M.level22_inf_sub_0782(609, 64, 64, 0, 2, c48, 4, 0, (bp - 10), bp, 2278)
    -- 08E6
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v66 = M.level22_inf_sub_0782(609, 64, 192, 0, 2, c48, 4, 0, (bp - 10), bp, 2298)
    -- 08FA
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v67 = M.level22_inf_sub_0782(161, 64, 64, 0, 2, c48, 4, 0, (bp - 10), bp, 2317)
    -- 090D
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c48 = i16((RET) - (1))
    v68 = M.level22_inf_sub_0782(161, 64, 192, 0, 2, c48, 4, 0, (bp - 10), bp, 2337)
    -- 0921
    -- 0922
    ::L0922::
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level22_inf_f1025(bp, sb, ra)
    local v69
    local ctx = {}
    -- 0924
    v69 = M.level22_inf_sub_0791((bp - 2), bp, 2342)
    -- 0926
    return RET
end

-- the function 1003: the mask of the trigger 0x0041
function M.level22_inf_f1003(bp, sb, ra)
    local ctx = {}
    -- 0928
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L094C
        end
    -- 092E
    ctx = {}
    RET = i16(olol_initAnimStruct(6, 0, 166, 0, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(109, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 12, 5, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(24, 674, 2, ctx))
            goto L0961
    -- 094C
    ::L094C::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 971, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 0961
    ::L0961::
    return RET
end

-- the function 907: the mask of the trigger 0x0041
function M.level22_inf_f907(bp, sb, ra)
    local ctx = {}
    -- 0963
    return RET
end

-- the function 913: the mask of the trigger 0x0041
function M.level22_inf_f913(bp, sb, ra)
    local v70
    local ctx = {}
    -- 0965
    v70 = M.level22_inf_sub_0463(913, 2, (bp - 4), bp, 2410)
    -- 096A
    return RET
end

-- the function 568: the mask of the trigger 0x0041
function M.level22_inf_f568(bp, sb, ra)
    local v71
    local ctx = {}
    -- 096D
    v71 = M.level22_inf_sub_0463(568, 1, (bp - 4), bp, 2418)
    -- 0972
    return RET
end

-- the subroutine at 0974
function M.level22_inf_sub_0974(a1, bp, sb, ra)
    local c22
    local ctx = {}
    -- 0974
    ctx = {}
    RET = i16(olol_getCharacterStat(a1, 6, 0, ctx))
    c22 = RET
    ctx = {}
    RET = i16(olol_getCharacterStat(a1, 5, 0, ctx))
    RET = i16(i16((c22) - (RET)))
    return RET
end

-- the subroutine at 0984
function M.level22_inf_sub_0984(a1, bp, sb, ra)
    local ctx = {}
    -- 0984
    ctx = {}
    RET = i16(olol_getCharacterStat(a1, 0, 0, ctx))
    if ((((((i16((RET) & (i16(shl((1), (7)))))) == (0)) and 1 or 0))) == 0) then
            goto L0996
        end
    -- 0992
    RET = i16(0)
    do
        return RET
    end
    -- 0996
    ::L0996::
    RET = i16(100)
    return RET
end

-- the subroutine at 099A
function M.level22_inf_sub_099A(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 099A
    if ((a2) == 0) then
            goto L09AE
        end
    -- 099D
    ctx = {}
    RET = i16(olol_checkMoney(100, ctx))
    if ((RET) == 0) then
            goto L09AE
        end
    -- 09A3
    ctx = {}
    RET = i16(olol_giveTakeMoney(-100, ctx))
    ctx = {}
    RET = i16(olol_removeCharacterEffects(a1, 4, 4, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 09AE
    ::L09AE::
    RET = i16(0)
    return RET
end

-- the subroutine at 09B2
function M.level22_inf_sub_09B2(a1, a2, a3, bp, sb, ra)
    local F = M.frame(2482)
    local c36
    local ctx = {}
    -- 09B2
    ctx = {}
    RET = i16(olol_getGlobalVar(5, 0, ctx))
    F.l1 = i16(RET)
    if ((((((a2) > (F.l1)) and 1 or 0))) == 0) then
            goto L09C0
        end
    -- 09BE
    a2 = i16(F.l1)
    -- 09C0
    ::L09C0::
    if ((((((a2) ~= 0) or ((a3) ~= 0)) and 1 or 0)) == 0) then
            goto L09CF
        end
    -- 09C5
    c36 = F.l1
    ctx = {}
    RET = i16(olol_giveTakeMoney(i16(-(a2)), ctx))
    ctx = {}
    RET = i16(olol_healCharacter(a1, a2, 1, 0, ctx))
    -- 09CF
    ::L09CF::
    return RET
end

-- the subroutine at 09D1
function M.level22_inf_sub_09D1(bp, sb, ra)
    local F = M.frame(2513)
    local c101, c29, c73, c75, c77, c79, c80, c82, c84, c87, c88, c91, c92, c93, c94, c96, p106, p107, p108, p110, p111, p112, p113, p115, p116, p117, p118, p119, p120, p121, p122, p123, p125, p126, p127, p128, p129, p130, p131, p132, p133, p86, p90, v100, v102, v103, v104, v105, v109, v114, v124, v72, v74, v76, v78, v81, v83, v85, v89, v95, v97, v98, v99
    local ctx = {}
    -- 09D1
    v72 = M.level22_inf_sub_012A(7, 15, 4, 0, (bp - 17), bp, 2520)
    -- 09D8
    F.l9 = i16(v72)
    if ((((((F.l9) == (1)) and 1 or 0))) == 0) then
            goto L0AC3
        end
    -- 09E0
    c73 = F.l9
    ctx = {}
    RET = i16(olol_checkMoney(50, ctx))
    if ((RET) == 0) then
            goto L0ABA
        end
    -- 09E6
    ctx = {}
    RET = i16(olol_giveTakeMoney(-50, ctx))
    v74 = M.level22_inf_sub_0974(0, (bp - 14), bp, 2540)
    -- 09EC
    F.l3 = i16(v74)
    c75 = F.l3
    v76 = M.level22_inf_sub_0974(1, (bp - 14), bp, 2546)
    -- 09F2
    F.l5 = i16(v76)
    c77 = F.l5
    v78 = M.level22_inf_sub_0974(2, (bp - 14), bp, 2552)
    -- 09F8
    F.l4 = i16(v78)
    F.l1 = i16(i16((i16((c75) + (F.l4))) + (c77)))
    c79 = F.l1
    c80 = F.l4
    v81 = M.level22_inf_sub_0984(0, (bp - 14), bp, 2564)
    -- 0A04
    F.l6 = i16(v81)
    c82 = F.l6
    v83 = M.level22_inf_sub_0984(1, (bp - 14), bp, 2570)
    -- 0A0A
    F.l8 = i16(v83)
    c84 = F.l8
    v85 = M.level22_inf_sub_0984(2, (bp - 14), bp, 2576)
    -- 0A10
    F.l7 = i16(v85)
    F.l2 = i16(i16((i16((c82) + (F.l7))) + (c84)))
    if ((F.l2) == 0) then
            goto L0A25
        end
    -- 0A1C
    if ((c79) == 0) then
            goto L0A22
        end
    -- 0A1F
    F.l10 = i16(18)
    p86 = F.l10
            goto L0A24
    -- 0A22
    ::L0A22::
    F.l10 = i16(17)
    p86 = F.l10
    -- 0A24
    ::L0A24::
    p90 = p86
            goto L0A35
    -- 0A25
    ::L0A25::
    if ((c79) == 0) then
            goto L0A2B
        end
    -- 0A28
    F.l10 = i16(16)
    p90 = F.l10
            goto L0A35
    -- 0A2B
    ::L0A2B::
    F.l10 = i16(0)
    c87 = F.l2
    c88 = F.l7
    v89 = M.level22_inf_sub_012A(7, 151, 2, 0, (bp - 17), bp, 2612)
    -- 0A34
    p90 = F.l10
    -- 0A35
    ::L0A35::
    p110 = c82
    p111 = F.l7
    p112 = c84
    p113 = (F.l11 or 0)
    if ((p90) == 0) then
            goto L0AB9
        end
    -- 0A38
    F.l11 = i16(i16((c79) + (F.l2)))
    c29 = i16(-(F.l11))
    c91 = F.l2
    c92 = F.l7
    c93 = F.l11
    ctx = {}
    RET = i16(olol_getItemPrice(i16(-(F.l11)), ctx))
    F.l11 = i16(RET)
    c94 = F.l11
    ctx = {}
    RET = i16(olol_setWallType(416, 0, 83, ctx))
    v95 = M.level22_inf_sub_012A(7, p90, 4, c94, (bp - 17), bp, 2638)
    -- 0A4E
    F.l9 = i16(v95)
    c96 = F.l9
    ctx = {}
    RET = i16(olol_setWallType(416, 0, 0, ctx))
    if ((((((c96) == (1)) and 1 or 0))) == 0) then
            goto L0AB2
        end
    -- 0A5C
    ctx = {}
    RET = i16(olol_checkMoney(1, ctx))
    if ((RET) == 0) then
            goto L0AA9
        end
    -- 0A62
    ctx = {}
    RET = i16(olol_checkMoney(i16((c79) + (c91)), ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A74
        end
    -- 0A6C
    v97 = M.level22_inf_sub_0184(0, 152, 2, 0, (bp - 17), bp, 2675)
    -- 0A73
    -- 0A74
    ::L0A74::
    v98 = M.level22_inf_sub_099A(0, c82, (bp - 15), bp, 2680)
    -- 0A78
    F.l6 = i16(v98)
    c82 = F.l6
    v99 = M.level22_inf_sub_099A(1, c84, (bp - 15), bp, 2687)
    -- 0A7F
    F.l8 = i16(v99)
    c84 = F.l8
    v100 = M.level22_inf_sub_099A(2, c92, (bp - 15), bp, 2694)
    -- 0A86
    F.l7 = i16(v100)
    c101 = F.l7
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    v102 = M.level22_inf_sub_09B2(0, c75, c82, (bp - 16), bp, 2705)
    -- 0A91
    F.l6 = i16(v102)
    c82 = F.l6
    v103 = M.level22_inf_sub_09B2(1, c77, c84, (bp - 16), bp, 2713)
    -- 0A99
    F.l8 = i16(v103)
    c84 = F.l8
    v104 = M.level22_inf_sub_09B2(2, c80, c101, (bp - 16), bp, 2721)
    -- 0AA1
    F.l7 = i16(v104)
    c101 = F.l7
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    p106 = c82
    p107 = c101
    p108 = c84
            goto L0AB1
    -- 0AA9
    ::L0AA9::
    v105 = M.level22_inf_sub_0184(0, 150, 2, 0, (bp - 17), bp, 2736)
    -- 0AB0
    p106 = c82
    p107 = c92
    p108 = c84
    -- 0AB1
    ::L0AB1::
    p110 = p106
    p111 = p107
    p112 = p108
    p113 = c94
            goto L0AB9
    -- 0AB2
    ::L0AB2::
    v109 = M.level22_inf_sub_012A(7, 19, 2, 0, (bp - 17), bp, 2744)
    -- 0AB8
    p110 = c82
    p111 = c92
    p112 = c84
    p113 = c94
    -- 0AB9
    ::L0AB9::
    p115 = c79
    p116 = F.l2
    p117 = c75
    p118 = c80
    p119 = c77
    p120 = p110
    p121 = p111
    p122 = p112
    p123 = p90
            goto L0AC2
    -- 0ABA
    ::L0ABA::
    v114 = M.level22_inf_sub_0184(0, 150, 2, 0, (bp - 17), bp, 2753)
    -- 0AC1
    p115 = (F.l1 or 0)
    p116 = (F.l2 or 0)
    p117 = (F.l3 or 0)
    p118 = (F.l4 or 0)
    p119 = (F.l5 or 0)
    p120 = (F.l6 or 0)
    p121 = (F.l7 or 0)
    p122 = (F.l8 or 0)
    p123 = (F.l10 or 0)
    -- 0AC2
    ::L0AC2::
    p125 = p115
    p126 = p116
    p127 = p117
    p128 = p118
    p129 = p119
    p130 = p120
    p131 = p121
    p132 = p122
    p133 = p123
            goto L0ACA
    -- 0AC3
    ::L0AC3::
    c73 = F.l9
    v124 = M.level22_inf_sub_012A(7, 19, 2, 0, (bp - 17), bp, 2761)
    -- 0AC9
    p125 = (F.l1 or 0)
    p126 = (F.l2 or 0)
    p127 = (F.l3 or 0)
    p128 = (F.l4 or 0)
    p129 = (F.l5 or 0)
    p130 = (F.l6 or 0)
    p131 = (F.l7 or 0)
    p132 = (F.l8 or 0)
    p133 = (F.l10 or 0)
    -- 0ACA
    ::L0ACA::
    return RET
end

-- the subroutine at 0ACC
function M.level22_inf_sub_0ACC(bp, sb, ra)
    local ctx = {}
    -- 0ACC
    ctx = {}
    RET = i16(olol_testGameFlag(364, ctx))
    if ((RET) == 0) then
            goto L0ADF
        end
    -- 0AD3
    ctx = {}
    RET = i16(olol_copyRegion(4, 123, i16((112) + (0)), 82, 17, 31, 2, 0, ctx))
    -- 0ADF
    ::L0ADF::
    ctx = {}
    RET = i16(olol_testGameFlag(365, ctx))
    if ((RET) == 0) then
            goto L0AF2
        end
    -- 0AE6
    ctx = {}
    RET = i16(olol_copyRegion(25, 123, i16((112) + (19)), 79, 17, 29, 2, 0, ctx))
    -- 0AF2
    ::L0AF2::
    return RET
end

-- the function 408: the mask of the trigger 0x0041
function M.level22_inf_f408(bp, sb, ra)
    local c143, c144, c22, v134, v135, v136, v137, v138, v139, v140, v141, v142, v145, v146
    local ctx = {}
    -- 0AF4
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B04
        end
    -- 0AFD
    v134 = M.level22_inf_sub_0428(408, 0, (bp - 4), bp, 2818)
    -- 0B02
    do
        return RET
    end
    -- 0B04
    ::L0B04::
    v135 = M.level22_inf_sub_03AA(9, 8, 408, 0, 440, (bp - 7), bp, 2829)
    -- 0B0D
    if ((v135) == 0) then
            goto L0C0B
        end
    -- 0B11
    ctx = {}
    RET = i16(olol_loadSoundFile(298, ctx))
    v136 = M.level22_inf_sub_0ACC((bp - 2), bp, 2839)
    -- 0B17
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(7, 0, i16((112) + (70)), 8, 8, i16((i16((4) | (8))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 5, 4, 0, 1, 60, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 1, 1, 1, 0, 2, 60, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 2, 2, 2, 0, 3, 50, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 3, 3, 3, 0, 1, 55, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 4, 6, 6, 0, 5, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 5, 8, 8, 0, 6, 200, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 6, 6, 6, 0, 7, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 7, 8, 8, 0, 4, 250, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 4, 6, 8, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 5, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(298, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(363, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0BC8
        end
    -- 0B9F
    ctx = {}
    RET = i16(olol_setGameFlag(363, 1, ctx))
    v137 = M.level22_inf_sub_012A(7, 0, 1, 0, (bp - 6), bp, 2986)
    -- 0BAA
    v138 = M.level22_inf_sub_0184(0, 1, 1, 0, (bp - 6), bp, 2993)
    -- 0BB1
    v139 = M.level22_inf_sub_012A(7, 2, 1, 0, (bp - 6), bp, 3000)
    -- 0BB8
    v140 = M.level22_inf_sub_0184(0, 3, 1, 0, (bp - 6), bp, 3007)
    -- 0BBF
    v141 = M.level22_inf_sub_012A(7, 4, 2, 0, (bp - 6), bp, 3014)
    -- 0BC6
            goto L0C02
    -- 0BC8
    ::L0BC8::
    v142 = M.level22_inf_sub_012A(7, 10, 1, 0, (bp - 6), bp, 3022)
    -- 0BCE
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 212, 0, ctx))
    c22 = (((RET) == 0) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 213, 0, ctx))
    c143 = ((((c22) ~= 0) or (((((RET) == 0) and 1 or 0)) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 214, 0, ctx))
    c144 = ((((c143) ~= 0) or (((((RET) == 0) and 1 or 0)) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 273, 0, ctx))
    if ((((((c144) ~= 0) or (((((RET) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0C02
        end
    -- 0BF4
    v145 = M.level22_inf_sub_0184(0, 11, 1, 0, (bp - 6), bp, 3066)
    -- 0BFA
    v146 = M.level22_inf_sub_012A(7, 14, 2, 0, (bp - 6), bp, 3073)
    -- 0C01
    -- 0C02
    ::L0C02::
    ctx = {}
    RET = i16(olol_setGameFlag(358, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0C0B
    ::L0C0B::
    return RET
end

-- the function 376: the mask of the trigger 0x0040
function M.level22_inf_f376(bp, sb, ra)
    local F = M.frame(3085)
    local p158, p161, p164, p166, p168, p170, p172, p174, p176, v147, v148, v149, v150, v151, v152, v153, v154, v155, v156, v157, v159, v160, v162, v163, v165, v167, v169, v171, v173, v175
    local ctx = {}
    -- 0C0D
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0C19
        end
    -- 0C17
    do
        return RET
    end
    -- 0C19
    ::L0C19::
    F.l2 = i16(0)
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(358, ctx))
    if ((RET) == 0) then
            goto L0C30
        end
    -- 0C29
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 4, 5, 10, ctx))
            goto L0C35
    -- 0C30
    ::L0C30::
    ctx = {}
    RET = i16(olol_setGameFlag(358, 1, ctx))
    -- 0C35
    ::L0C35::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((RET) == 0) then
            goto L0C62
        end
    -- 0C40
    ctx = {}
    RET = i16(olol_testGameFlag(316, ctx))
    if ((RET) == 0) then
            goto L0C4F
        end
    -- 0C47
    v147 = M.level22_inf_sub_012A(7, 22, 2, 0, (bp - 8), bp, 3149)
    -- 0C4D
            goto L0C56
    -- 0C4F
    ::L0C4F::
    v148 = M.level22_inf_sub_012A(7, 21, 2, 0, (bp - 8), bp, 3157)
    -- 0C55
    -- 0C56
    ::L0C56::
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    v149 = M.level22_inf_sub_03F8(0, 9, 440, (bp - 7), bp, 3167)
    -- 0C5F
    do
        return RET
    end
    -- 0C62
    ::L0C62::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(190, 14, 247, 118, ctx))
    p158 = F.l2
    if ((RET) == 0) then
            goto L0D40
        end
    -- 0C6D
    F.l2 = i16(1)
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (241)) and 1 or 0))) == 0) then
            goto L0D3E
        end
    -- 0C7E
    v150 = M.level22_inf_sub_0184(0, 5, 1, 0, (bp - 8), bp, 3204)
    -- 0C84
    ctx = {}
    RET = i16(olol_testGameFlag(316, ctx))
    if ((RET) == 0) then
            goto L0D36
        end
    -- 0C8C
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 214, 0, ctx))
    if ((RET) == 0) then
            goto L0C9E
        end
    -- 0C95
    v151 = M.level22_inf_sub_012A(7, 176, 2, 0, (bp - 8), bp, 3228)
    -- 0C9C
            goto L0D35
    -- 0C9E
    ::L0C9E::
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 14, 22, 8, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(362, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D0E
        end
    -- 0CAD
    ctx = {}
    RET = i16(olol_testGameFlag(58, ctx))
    if ((RET) == 0) then
            goto L0CEE
        end
    -- 0CB3
    v152 = M.level22_inf_sub_011D(10, 7, 1, 0, (bp - 8), bp, 3257)
    -- 0CB9
    v153 = M.level22_inf_sub_0184(0, 8, 2, 0, (bp - 8), bp, 3264)
    -- 0CC0
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L0CE2
        end
    -- 0CC5
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    if ((RET) == 0) then
            goto L0CD6
        end
    -- 0CC9
    ctx = {}
    RET = i16(olol_createLevelItem(214, 0, 0, 22, 440, 64, 64, 0, ctx))
            goto L0CE1
    -- 0CD6
    ::L0CD6::
    ctx = {}
    RET = i16(olol_giveItem(214, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(214, 1, ctx))
    -- 0CE1
    ::L0CE1::
            goto L0CE8
    -- 0CE2
    ::L0CE2::
    ctx = {}
    RET = i16(olol_createHandItem(214, 0, 0, ctx))
    -- 0CE8
    ::L0CE8::
    ctx = {}
    RET = i16(olol_setGameFlag(362, 1, ctx))
            goto L0D0D
    -- 0CEE
    ::L0CEE::
    ctx = {}
    RET = i16(olol_testGameFlag(362, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D0D
        end
    -- 0CF7
    v154 = M.level22_inf_sub_01B5(83, 362, 214, 500, 10, 9, (bp - 10), bp, 3330)
    -- 0D02
    if (((((v154) == 0) and 1 or 0)) == 0) then
            goto L0D0D
        end
    -- 0D07
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 22, 14, 8, ctx))
    -- 0D0D
    ::L0D0D::
            goto L0D2F
    -- 0D0E
    ::L0D0E::
    ctx = {}
    RET = i16(olol_setGameFlag(362, 0, ctx))
    v155 = M.level22_inf_sub_01B5(83, 362, 214, 500, 10, 177, (bp - 10), bp, 3359)
    -- 0D1F
    if (((((v155) == 0) and 1 or 0)) == 0) then
            goto L0D2A
        end
    -- 0D24
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 22, 14, 8, ctx))
    -- 0D2A
    ::L0D2A::
    ctx = {}
    RET = i16(olol_setGameFlag(362, 1, ctx))
    -- 0D2F
    ::L0D2F::
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 5, 6, 8, ctx))
    -- 0D35
    ::L0D35::
            goto L0D3D
    -- 0D36
    ::L0D36::
    v156 = M.level22_inf_sub_012A(7, 6, 2, 0, (bp - 8), bp, 3388)
    -- 0D3C
    -- 0D3D
    ::L0D3D::
    p158 = F.l2
            goto L0D40
    -- 0D3E
    ::L0D3E::
    v157 = M.level22_inf_sub_09D1((bp - 4), bp, 3392)
    p158 = F.l2
    -- 0D40
    ::L0D40::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 82, 130, 110, ctx))
    p161 = p158
    if ((((((RET) ~= 0) and (((((p158) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0D5C
        end
    -- 0D4D
    F.l2 = i16(1)
    v159 = M.level22_inf_sub_01B5(83, 364, 216, 20, 7, 20, (bp - 10), bp, 3417)
    -- 0D59
    v160 = M.level22_inf_sub_0ACC((bp - 4), bp, 3420)
    p161 = F.l2
    -- 0D5C
    ::L0D5C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(131, 79, 140, 110, ctx))
    p164 = p161
    if ((((((RET) ~= 0) and (((((p161) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0D79
        end
    -- 0D6A
    F.l2 = i16(1)
    v162 = M.level22_inf_sub_01B5(83, 365, 216, 20, 7, 20, (bp - 10), bp, 3446)
    -- 0D76
    v163 = M.level22_inf_sub_0ACC((bp - 4), bp, 3449)
    p164 = F.l2
    -- 0D79
    ::L0D79::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(152, 48, 187, 95, ctx))
    p166 = p164
    if ((((((RET) ~= 0) and (((((p164) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0D91
        end
    -- 0D87
    F.l2 = i16(1)
    v165 = M.level22_inf_sub_012A(7, 153, 2, 0, (bp - 8), bp, 3472)
    -- 0D90
    p166 = F.l2
    -- 0D91
    ::L0D91::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 32, 127, 48, ctx))
    p168 = p166
    if ((((((RET) ~= 0) and (((((p166) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0DA7
        end
    -- 0D9D
    F.l2 = i16(1)
    v167 = M.level22_inf_sub_012A(7, 154, 2, 0, (bp - 8), bp, 3494)
    -- 0DA6
    p168 = F.l2
    -- 0DA7
    ::L0DA7::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(156, 19, 178, 43, ctx))
    p170 = p168
    if ((((((RET) ~= 0) and (((((p168) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0DBF
        end
    -- 0DB5
    F.l2 = i16(1)
    v169 = M.level22_inf_sub_012A(7, 155, 2, 0, (bp - 8), bp, 3518)
    -- 0DBE
    p170 = F.l2
    -- 0DBF
    ::L0DBF::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(158, 101, 178, 118, ctx))
    p172 = p170
    if ((((((RET) ~= 0) and (((((p170) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0DD7
        end
    -- 0DCD
    F.l2 = i16(1)
    v171 = M.level22_inf_sub_012A(7, 156, 2, 0, (bp - 8), bp, 3542)
    -- 0DD6
    p172 = F.l2
    -- 0DD7
    ::L0DD7::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(125, 36, 151, 75, ctx))
    p174 = p172
    if ((((((RET) ~= 0) and (((((p172) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0DEE
        end
    -- 0DE4
    F.l2 = i16(1)
    v173 = M.level22_inf_sub_012A(7, 157, 2, 0, (bp - 8), bp, 3565)
    -- 0DED
    p174 = F.l2
    -- 0DEE
    ::L0DEE::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(120, 0, 142, 10, ctx))
    p176 = p174
    if ((((((RET) ~= 0) and (((((p174) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0E05
        end
    -- 0DFB
    F.l2 = i16(1)
    v175 = M.level22_inf_sub_012A(7, 158, 2, 0, (bp - 8), bp, 3588)
    -- 0E04
    p176 = F.l2
    -- 0E05
    ::L0E05::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    return RET
end

-- the subroutine at 0E0F
function M.level22_inf_sub_0E0F(bp, sb, ra)
    local ctx = {}
    -- 0E0F
    ctx = {}
    RET = i16(olol_testGameFlag(368, ctx))
    if ((RET) == 0) then
            goto L0E23
        end
    -- 0E16
    ctx = {}
    RET = i16(olol_copyRegion(0, 124, i16((112) + (4)), 37, 43, 40, 2, 0, ctx))
            goto L0E2F
    -- 0E23
    ::L0E23::
    ctx = {}
    RET = i16(olol_copyRegion(4, 37, i16((112) + (4)), 37, 43, 40, 2, 0, ctx))
    -- 0E2F
    ::L0E2F::
    ctx = {}
    RET = i16(olol_testGameFlag(369, ctx))
    if ((RET) == 0) then
            goto L0E43
        end
    -- 0E36
    ctx = {}
    RET = i16(olol_copyRegion(84, 122, i16((112) + (89)), 26, 15, 54, 2, 0, ctx))
            goto L0E4F
    -- 0E43
    ::L0E43::
    ctx = {}
    RET = i16(olol_copyRegion(89, 26, i16((112) + (89)), 26, 15, 54, 2, 0, ctx))
    -- 0E4F
    ::L0E4F::
    ctx = {}
    RET = i16(olol_testGameFlag(370, ctx))
    if ((RET) == 0) then
            goto L0E63
        end
    -- 0E56
    ctx = {}
    RET = i16(olol_copyRegion(69, 123, i16((112) + (72)), 26, 11, 24, 2, 0, ctx))
            goto L0E6F
    -- 0E63
    ::L0E63::
    ctx = {}
    RET = i16(olol_copyRegion(72, 26, i16((112) + (72)), 26, 11, 24, 2, 0, ctx))
    -- 0E6F
    ::L0E6F::
    ctx = {}
    RET = i16(olol_testGameFlag(371, ctx))
    if ((RET) == 0) then
            goto L0E83
        end
    -- 0E76
    ctx = {}
    RET = i16(olol_copyRegion(46, 124, i16((112) + (70)), 56, 18, 7, 2, 0, ctx))
            goto L0E8F
    -- 0E83
    ::L0E83::
    ctx = {}
    RET = i16(olol_copyRegion(70, 56, i16((112) + (70)), 56, 18, 7, 2, 0, ctx))
    -- 0E8F
    ::L0E8F::
    return RET
end

-- the function 657: the mask of the trigger 0x0041
function M.level22_inf_f657(bp, sb, ra)
    local c22, v177, v178, v179, v180, v181, v182, v183
    local ctx = {}
    -- 0E91
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    c22 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(145, 0, ctx))
    if ((((((c22) ~= 0) or ((((((RET) == (8)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0EAA
        end
    -- 0EA3
    v177 = M.level22_inf_sub_0428(657, 1, (bp - 4), bp, 3752)
    -- 0EA8
    do
        return RET
    end
    -- 0EAA
    ::L0EAA::
    v178 = M.level22_inf_sub_03AA(12, 11, 657, 1, 656, (bp - 7), bp, 3763)
    -- 0EB3
    if ((v178) == 0) then
            goto L0F5C
        end
    -- 0EB7
    ctx = {}
    RET = i16(olol_loadSoundFile(255, ctx))
    v179 = M.level22_inf_sub_0E0F((bp - 2), bp, 3773)
    -- 0EBD
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(13, 0, i16((112) + (104)), 12, 8, i16((i16((4) | (8))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(255, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 26, 29, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 1, 7, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(122, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 2, 4, 7, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 1, 9, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(122, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 2, 4, 9, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 1, 7, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(122, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 2, 4, 9, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 1, 10, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(122, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 2, 4, 10, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(122, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 5, 14, 10, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(159, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 15, 26, 10, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(366, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F51
        end
    -- 0F36
    ctx = {}
    RET = i16(olol_setGameFlag(366, 1, ctx))
    v180 = M.level22_inf_sub_0141(14, 23, 1, 0, (bp - 6), bp, 3905)
    -- 0F41
    v181 = M.level22_inf_sub_0184(0, 24, 1, 0, (bp - 6), bp, 3912)
    -- 0F48
    v182 = M.level22_inf_sub_0141(14, 25, 2, 0, (bp - 6), bp, 3919)
    -- 0F4F
            goto L0F58
    -- 0F51
    ::L0F51::
    v183 = M.level22_inf_sub_0141(14, 26, 2, 0, (bp - 6), bp, 3927)
    -- 0F57
    -- 0F58
    ::L0F58::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0F5C
    ::L0F5C::
    return RET
end

-- the function 658: the mask of the trigger 0x0040
function M.level22_inf_f658(bp, sb, ra)
    local F = M.frame(3934)
    local c186, c193, c214, p187, p188, p189, p190, p191, p192, p196, p197, p198, p199, p200, p202, p204, p206, p208, p210, p213, p216, p218, p220, v184, v185, v194, v195, v201, v203, v205, v207, v209, v211, v212, v215, v217, v219
    local ctx = {}
    -- 0F5E
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0F6A
        end
    -- 0F68
    do
        return RET
    end
    -- 0F6A
    ::L0F6A::
    F.l2 = i16(0)
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((RET) == 0) then
            goto L0F8E
        end
    -- 0F7B
    v184 = M.level22_inf_sub_011D(14, 30, 1, 0, (bp - 12), bp, 3969)
    -- 0F81
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    v185 = M.level22_inf_sub_03F8(0, 12, 656, (bp - 11), bp, 3979)
    -- 0F8B
    do
        return RET
    end
    -- 0F8E
    ::L0F8E::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    p196 = F.l2
    p197 = (F.l3 or 0)
    p198 = (F.l4 or 0)
    p199 = (F.l5 or 0)
    p200 = (F.l6 or 0)
    if ((R[7]) == 0) then
            goto L0FF4
        end
    -- 0F94
    F.l2 = i16(1)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    F.l4 = i16(RET)
    if ((i16((F.l4) & (8))) == 0) then
            goto L0FE9
        end
    -- 0FA1
    c186 = F.l4
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l5 = i16(RET)
    F.l4 = i16(-1)
    F.l3 = i16(28)
    F.l6 = i16(2)
    p187 = F.l4
    if ((((((F.l5) == (57)) and 1 or 0))) == 0) then
            goto L0FB5
        end
    -- 0FB2
    F.l4 = i16(368)
    p187 = F.l4
    -- 0FB5
    ::L0FB5::
    p188 = p187
    if ((((((F.l5) == (74)) and 1 or 0))) == 0) then
            goto L0FBD
        end
    -- 0FBA
    F.l4 = i16(369)
    p188 = F.l4
    -- 0FBD
    ::L0FBD::
    p189 = p188
    if ((((((F.l5) == (106)) and 1 or 0))) == 0) then
            goto L0FC5
        end
    -- 0FC2
    F.l4 = i16(370)
    p189 = F.l4
    -- 0FC5
    ::L0FC5::
    p190 = p189
    if ((((((F.l5) == (51)) and 1 or 0))) == 0) then
            goto L0FCD
        end
    -- 0FCA
    F.l4 = i16(371)
    p190 = F.l4
    -- 0FCD
    ::L0FCD::
    p191 = F.l3
    p192 = F.l6
    if ((((((p190) ~= (-1)) and 1 or 0))) == 0) then
            goto L0FD6
        end
    -- 0FD2
    F.l3 = i16(27)
    F.l6 = i16(1)
    p191 = F.l3
    p192 = F.l6
    -- 0FD6
    ::L0FD6::
    c193 = F.l5
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    v194 = M.level22_inf_sub_024A(p190, R[7], p192, 14, p191, 165, 86, (bp - 15), bp, 4067)
    -- 0FE3
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    p196 = F.l2
    p197 = p191
    p198 = p190
    p199 = c193
    p200 = p192
            goto L0FF4
    -- 0FE9
    ::L0FE9::
    c186 = F.l4
    v195 = M.level22_inf_sub_024A(-1, R[7], 2, 14, 29, 165, 86, (bp - 15), bp, 4083)
    -- 0FF3
    p196 = F.l2
    p197 = (F.l3 or 0)
    p198 = c186
    p199 = (F.l5 or 0)
    p200 = (F.l6 or 0)
    -- 0FF4
    ::L0FF4::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(255, 25, 279, 77, ctx))
    p202 = p196
    if ((RET) == 0) then
            goto L1009
        end
    -- 0FFF
    F.l2 = i16(1)
    v201 = M.level22_inf_sub_0141(14, 164, 2, 0, (bp - 12), bp, 4104)
    -- 1008
    p202 = F.l2
    -- 1009
    ::L1009::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(118, 38, 158, 71, ctx))
    p204 = p202
    if (((((((((p202) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1024
        end
    -- 1016
    F.l2 = i16(1)
    v203 = M.level22_inf_sub_01B5(86, 368, 57, 325, 14, 159, (bp - 14), bp, 4131)
    -- 1023
    p204 = F.l2
    -- 1024
    ::L1024::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(203, 27, 215, 75, ctx))
    p206 = p204
    if (((((((((p204) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1040
        end
    -- 1032
    F.l2 = i16(1)
    v205 = M.level22_inf_sub_01B5(86, 369, 74, 550, 14, 159, (bp - 14), bp, 4159)
    -- 103F
    p206 = F.l2
    -- 1040
    ::L1040::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 26, 194, 48, ctx))
    p208 = p206
    if (((((((((p206) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L105C
        end
    -- 104E
    F.l2 = i16(1)
    v207 = M.level22_inf_sub_01B5(86, 370, 106, 150, 14, 161, (bp - 14), bp, 4187)
    -- 105B
    p208 = F.l2
    -- 105C
    ::L105C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(182, 56, 198, 61, ctx))
    p210 = p208
    if (((((((((p208) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1078
        end
    -- 106A
    F.l2 = i16(1)
    v209 = M.level22_inf_sub_01B5(86, 371, 51, 3000, 14, 159, (bp - 14), bp, 4215)
    -- 1077
    p210 = F.l2
    -- 1078
    ::L1078::
    if ((p210) == 0) then
            goto L107D
        end
    -- 107B
    v211 = M.level22_inf_sub_0E0F((bp - 8), bp, 4221)
    -- 107D
    ::L107D::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(220, 17, 279, 76, ctx))
    p213 = p210
    if (((((((((p210) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1095
        end
    -- 108B
    F.l2 = i16(1)
    v212 = M.level22_inf_sub_0141(14, 163, 2, 0, (bp - 12), bp, 4244)
    -- 1094
    p213 = F.l2
    -- 1095
    ::L1095::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(201, 210, 250, 119, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(231, 90, 287, 110, ctx))
    p216 = p213
    if (((((((((p213) == 0) and 1 or 0)) ~= 0) and ((((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L10B8
        end
    -- 10AE
    F.l2 = i16(1)
    v215 = M.level22_inf_sub_0141(14, 166, 2, 0, (bp - 12), bp, 4279)
    -- 10B7
    p216 = F.l2
    -- 10B8
    ::L10B8::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(120, 73, 166, 119, ctx))
    p218 = p216
    if (((((((((p216) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L10CF
        end
    -- 10C5
    F.l2 = i16(1)
    v217 = M.level22_inf_sub_0141(14, 167, 2, 0, (bp - 12), bp, 4302)
    -- 10CE
    p218 = F.l2
    -- 10CF
    ::L10CF::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(178, 16, 219, 88, ctx))
    p220 = p218
    if (((((((((p218) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L10E7
        end
    -- 10DD
    F.l2 = i16(1)
    v219 = M.level22_inf_sub_0141(14, 168, 2, 0, (bp - 12), bp, 4326)
    -- 10E6
    p220 = F.l2
    -- 10E7
    ::L10E7::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 554: the mask of the trigger 0x0041
function M.level22_inf_f554(bp, sb, ra)
    local v221
    local ctx = {}
    -- 10EE
    v221 = M.level22_inf_sub_0463(554, 0, (bp - 4), bp, 4339)
    -- 10F3
    return RET
end

-- the function 521: the mask of the trigger 0x0041
function M.level22_inf_f521(bp, sb, ra)
    local ctx = {}
    -- 10F6
    return RET
end

-- the function 425: the mask of the trigger 0x0041
function M.level22_inf_f425(bp, sb, ra)
    local ctx = {}
    -- 10F8
    return RET
end

-- the function 459: the mask of the trigger 0x0041
function M.level22_inf_f459(bp, sb, ra)
    local ctx = {}
    -- 10FA
    return RET
end

-- the function 396: the mask of the trigger 0x0040
function M.level22_inf_f396(bp, sb, ra)
    local v222
    local ctx = {}
    -- 10FC
    v222 = M.level22_inf_sub_0571(396, 2, -1, 1, 0, 1, 2, 2, 0, -1, (bp - 12), bp, 4361)
    -- 1109
    R[7] = i16(v222)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L1117
        end
    -- 1111
    ctx = {}
    RET = i16(olol_createHandItem(161, 0, 0, ctx))
    -- 1117
    ::L1117::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L1122
        end
    -- 111C
    ctx = {}
    RET = i16(olol_createHandItem(262, 4, 0, ctx))
    -- 1122
    ::L1122::
    return RET
end

-- the function 428: the mask of the trigger 0x0400
function M.level22_inf_f428(bp, sb, ra)
    local v223
    local ctx = {}
    -- 1124
    v223 = M.level22_inf_sub_0571(396, 2, -1, 1, 0, 1, 2, 2, 0, -1, (bp - 12), bp, 4401)
    -- 1131
    return RET
end

-- the function 556: the mask of the trigger 0x0040
function M.level22_inf_f556(bp, sb, ra)
    local v224
    local ctx = {}
    -- 1134
    v224 = M.level22_inf_sub_0571(556, 0, -1, 1, 0, 1, 2, 4, 32, -1, (bp - 12), bp, 4417)
    -- 1141
    R[7] = i16(v224)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L114F
        end
    -- 1149
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    -- 114F
    ::L114F::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L1157
        end
    -- 1154
    ctx = {}
    RET = i16(olol_giveTakeMoney(10, ctx))
    -- 1157
    ::L1157::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L1161
        end
    -- 115C
    ctx = {}
    RET = i16(olol_createHandItem(100, 0, 0, ctx))
    -- 1161
    ::L1161::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L116C
        end
    -- 1166
    ctx = {}
    RET = i16(olol_createHandItem(277, 0, 0, ctx))
    -- 116C
    ::L116C::
    return RET
end

-- the function 524: the mask of the trigger 0x0400
function M.level22_inf_f524(bp, sb, ra)
    local v225
    local ctx = {}
    -- 116E
    v225 = M.level22_inf_sub_0571(556, 0, -1, 1, 0, 1, 2, 3, 32, -1, (bp - 12), bp, 4475)
    -- 117B
    R[7] = i16(v225)
    return RET
end

-- the function 303: the mask of the trigger 0x0041
function M.level22_inf_f303(bp, sb, ra)
    local v226
    local ctx = {}
    -- 1180
    v226 = M.level22_inf_sub_0463(303, 0, (bp - 4), bp, 4485)
    -- 1185
    return RET
end

-- the function 697: the mask of the trigger 0x0041
function M.level22_inf_f697(bp, sb, ra)
    local v227
    local ctx = {}
    -- 1188
    ctx = {}
    RET = i16(olol_testGameFlag(354, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L119F
        end
    -- 1191
    ctx = {}
    RET = i16(olol_playSoundEffect(93, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 31, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(354, 1, ctx))
            goto L11D5
    -- 119F
    ::L119F::
    ctx = {}
    RET = i16(olol_testGameFlag(355, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L11B6
        end
    -- 11A8
    ctx = {}
    RET = i16(olol_playSoundEffect(93, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 32, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(355, 1, ctx))
            goto L11D5
    -- 11B6
    ::L11B6::
    ctx = {}
    RET = i16(olol_getWallType(697, 3, ctx))
    if ((((((RET) == (37)) and 1 or 0))) == 0) then
            goto L11C7
        end
    -- 11C0
    v227 = M.level22_inf_sub_0463(697, 1, (bp - 4), bp, 4549)
    -- 11C5
            goto L11D5
    -- 11C7
    ::L11C7::
    ctx = {}
    RET = i16(olol_playSoundEffect(93, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 33, ctx))
    ctx = {}
    RET = i16(olol_setWallType(697, 3, 37, ctx))
    -- 11D5
    ::L11D5::
    return RET
end

-- the subroutine at 11D6
function M.level22_inf_sub_11D6(bp, sb, ra)
    local ctx = {}
    -- 11D6
    ctx = {}
    RET = i16(olol_testGameFlag(372, ctx))
    if ((RET) == 0) then
            goto L11EB
        end
    -- 11DD
    ctx = {}
    RET = i16(olol_copyRegion(184, 32, i16((112) + (112)), 8, 25, 48, 2, 0, ctx))
            goto L11F7
    -- 11EB
    ::L11EB::
    ctx = {}
    RET = i16(olol_copyRegion(112, 8, i16((112) + (112)), 8, 25, 48, 2, 0, ctx))
    -- 11F7
    ::L11F7::
    ctx = {}
    RET = i16(olol_testGameFlag(373, ctx))
    if ((RET) == 0) then
            goto L120C
        end
    -- 11FE
    ctx = {}
    RET = i16(olol_copyRegion(184, 0, i16((112) + (32)), 0, 32, 24, 2, 0, ctx))
            goto L1218
    -- 120C
    ::L120C::
    ctx = {}
    RET = i16(olol_copyRegion(32, 0, i16((112) + (32)), 0, 32, 24, 2, 0, ctx))
    -- 1218
    ::L1218::
    ctx = {}
    RET = i16(olol_testGameFlag(374, ctx))
    if ((RET) == 0) then
            goto L122D
        end
    -- 121F
    ctx = {}
    RET = i16(olol_copyRegion(185, 88, i16((112) + (65)), 0, 33, 24, 2, 0, ctx))
            goto L1239
    -- 122D
    ::L122D::
    ctx = {}
    RET = i16(olol_copyRegion(65, 0, i16((112) + (65)), 0, 33, 24, 2, 0, ctx))
    -- 1239
    ::L1239::
    return RET
end

-- the function 355: the mask of the trigger 0x0041
function M.level22_inf_f355(bp, sb, ra)
    local v228, v229, v230, v231, v232, v233, v234
    local ctx = {}
    -- 123B
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L124B
        end
    -- 1244
    v228 = M.level22_inf_sub_0428(355, 2, (bp - 4), bp, 4681)
    -- 1249
    do
        return RET
    end
    -- 124B
    ::L124B::
    v229 = M.level22_inf_sub_03AA(16, 15, 355, 2, 323, (bp - 7), bp, 4692)
    -- 1254
    if ((v229) == 0) then
            goto L12C2
        end
    -- 1258
    ctx = {}
    RET = i16(olol_loadSoundFile(283, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(17, 0, i16((112) + (0)), 24, 8, i16((i16((4) | (8))) | (128)), ctx))
    v230 = M.level22_inf_sub_11D6((bp - 2), bp, 4718)
    -- 126E
    ctx = {}
    RET = i16(olol_playMusicTrack(283, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 3, 7, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 1, 9, 19, 0, 0, 0, 1, 160, 13, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    ctx = {}
    RET = i16(olol_delay(10, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(367, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L12B0
        end
    -- 129C
    ctx = {}
    RET = i16(olol_setGameFlag(367, 1, ctx))
    v231 = M.level22_inf_sub_016E(18, 34, 1, 0, (bp - 6), bp, 4775)
    -- 12A7
    v232 = M.level22_inf_sub_0184(0, 35, 2, 0, (bp - 6), bp, 4782)
    -- 12AE
            goto L12BE
    -- 12B0
    ::L12B0::
    v233 = M.level22_inf_sub_016E(17, 36, 1, 0, (bp - 6), bp, 4790)
    -- 12B6
    v234 = M.level22_inf_sub_0184(0, 37, 2, 0, (bp - 6), bp, 4797)
    -- 12BD
    -- 12BE
    ::L12BE::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 12C2
    ::L12C2::
    return RET
end

-- the function 387: the mask of the trigger 0x0040
function M.level22_inf_f387(bp, sb, ra)
    local F = M.frame(4804)
    local c186, c193, c214, p237, p238, p239, p244, p245, p246, p251, p253, p255, p258, p260, p262, p264, p266, p268, v235, v236, v240, v241, v242, v243, v247, v248, v249, v250, v252, v254, v256, v257, v259, v261, v263, v265, v267
    local ctx = {}
    -- 12C4
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L12D0
        end
    -- 12CE
    do
        return RET
    end
    -- 12D0
    ::L12D0::
    F.l2 = i16(0)
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((RET) == 0) then
            goto L12F4
        end
    -- 12E1
    v235 = M.level22_inf_sub_016E(17, 46, 1, 0, (bp - 12), bp, 4839)
    -- 12E7
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    v236 = M.level22_inf_sub_03F8(0, 16, 323, (bp - 11), bp, 4849)
    -- 12F1
    do
        return RET
    end
    -- 12F4
    ::L12F4::
    F.l2 = i16(0)
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    p244 = F.l2
    p245 = (F.l4 or 0)
    p246 = (F.l5 or 0)
    if ((R[7]) == 0) then
            goto L134D
        end
    -- 12FC
    F.l2 = i16(1)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    F.l4 = i16(RET)
    if ((i16((F.l4) & (1024))) == 0) then
            goto L133C
        end
    -- 130A
    c186 = F.l4
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l5 = i16(RET)
    F.l4 = i16(-1)
    p237 = F.l4
    if ((((((F.l5) == (68)) and 1 or 0))) == 0) then
            goto L131A
        end
    -- 1317
    F.l4 = i16(372)
    p237 = F.l4
    -- 131A
    ::L131A::
    p238 = p237
    if ((((((F.l5) == (41)) and 1 or 0))) == 0) then
            goto L1322
        end
    -- 131F
    F.l4 = i16(373)
    p238 = F.l4
    -- 1322
    ::L1322::
    p239 = p238
    if ((((((F.l5) == (24)) and 1 or 0))) == 0) then
            goto L132A
        end
    -- 1327
    F.l4 = i16(374)
    p239 = F.l4
    -- 132A
    ::L132A::
    c193 = F.l5
    v240 = M.level22_inf_sub_0158((bp - 8), bp, 4908)
    -- 132C
    v241 = M.level22_inf_sub_024A(p239, R[7], 1, 17, 44, 173, 80, (bp - 15), bp, 4918)
    -- 1336
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    p244 = F.l2
    p245 = p239
    p246 = c193
            goto L134D
    -- 133C
    ::L133C::
    c186 = F.l4
    v242 = M.level22_inf_sub_0158((bp - 8), bp, 4926)
    -- 133E
    v243 = M.level22_inf_sub_024A(-1, R[7], 2, 17, 44, 173, 80, (bp - 15), bp, 4936)
    -- 1348
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    p244 = F.l2
    p245 = c186
    p246 = (F.l5 or 0)
    -- 134D
    ::L134D::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(154, 38, 203, 72, ctx))
    if (((((((((p244) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1373
        end
    -- 135B
    v247 = M.level22_inf_main(387, 2, (bp - 10), bp, 4960)
    -- 1360
    if ((v247) == 0) then
            goto L136C
        end
    -- 1364
    v248 = M.level22_inf_sub_016E(17, 38, 2, 0, (bp - 12), bp, 4970)
    -- 136A
            goto L1373
    -- 136C
    ::L136C::
    v249 = M.level22_inf_sub_016E(17, 39, 2, 0, (bp - 12), bp, 4978)
    -- 1372
    -- 1373
    ::L1373::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(238, 13, 248, 51, ctx))
    p251 = p244
    if (((((((((p244) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L138E
        end
    -- 1381
    F.l2 = i16(1)
    v250 = M.level22_inf_sub_01B5(80, 372, 68, 225, 17, 42, (bp - 14), bp, 5005)
    -- 138D
    p251 = F.l2
    -- 138E
    ::L138E::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(147, 0, 174, 21, ctx))
    p253 = p251
    if (((((((((p251) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L13A9
        end
    -- 139C
    F.l2 = i16(1)
    v252 = M.level22_inf_sub_01B5(80, 373, 41, 300, 17, 41, (bp - 14), bp, 5032)
    -- 13A8
    p253 = F.l2
    -- 13A9
    ::L13A9::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(178, 0, 207, 21, ctx))
    p255 = p253
    if (((((((((p253) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L13C4
        end
    -- 13B7
    F.l2 = i16(1)
    v254 = M.level22_inf_sub_01B5(80, 374, 24, 300, 17, 40, (bp - 14), bp, 5059)
    -- 13C3
    p255 = F.l2
    -- 13C4
    ::L13C4::
    if ((p255) == 0) then
            goto L13C9
        end
    -- 13C7
    v256 = M.level22_inf_sub_11D6((bp - 8), bp, 5065)
    -- 13C9
    ::L13C9::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(115, 44, 138, 68, ctx))
    p258 = p255
    if (((((((((p255) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L13E8
        end
    -- 13D6
    F.l2 = i16(1)
    v257 = M.level22_inf_sub_0158((bp - 8), bp, 5082)
    -- 13DA
    ctx = {}
    RET = i16(olol_playSoundEffect(160, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 5, 8, 8, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    p258 = F.l2
    -- 13E8
    ::L13E8::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(213, 63, 232, 89, ctx))
    p260 = p258
    if (((((((((p258) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1400
        end
    -- 13F6
    F.l2 = i16(1)
    v259 = M.level22_inf_sub_016E(17, 169, 2, 0, (bp - 12), bp, 5119)
    -- 13FF
    p260 = F.l2
    -- 1400
    ::L1400::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(131, 77, 198, 107, ctx))
    p262 = p260
    if (((((((((p260) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1418
        end
    -- 140E
    F.l2 = i16(1)
    v261 = M.level22_inf_sub_016E(17, 170, 2, 0, (bp - 12), bp, 5143)
    -- 1417
    p262 = F.l2
    -- 1418
    ::L1418::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(218, 1, 237, 38, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(203, 50, 228, 59, ctx))
    p264 = p262
    if (((((((((p262) == 0) and 1 or 0)) ~= 0) and ((((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L1439
        end
    -- 1430
    F.l2 = i16(1)
    v263 = M.level22_inf_sub_016E(17, 43, 2, 0, (bp - 12), bp, 5176)
    -- 1438
    p264 = F.l2
    -- 1439
    ::L1439::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(130, 1, 144, 20, ctx))
    p266 = p264
    if (((((((((p264) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1451
        end
    -- 1447
    F.l2 = i16(1)
    v265 = M.level22_inf_sub_016E(17, 171, 2, 0, (bp - 12), bp, 5200)
    -- 1450
    p266 = F.l2
    -- 1451
    ::L1451::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(265, 7, 287, 42, ctx))
    p268 = p266
    if (((((((((p266) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1469
        end
    -- 145F
    F.l2 = i16(1)
    v267 = M.level22_inf_sub_016E(17, 172, 2, 0, (bp - 12), bp, 5224)
    -- 1468
    p268 = F.l2
    -- 1469
    ::L1469::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the subroutine at 146F
function M.level22_inf_sub_146F(a1, bp, sb, ra)
    local v269
    local ctx = {}
    -- 146F
    ctx = {}
    RET = i16(olol_initAnimStruct(19, 1, 234, 52, 9, i16((i16((4) | (8))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 14, 1, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 1, 1, 5, 0, 2, 60, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 2, 1, 14, 0, 3, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 3, 9, 10, 0, 0, 40, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(a1, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(20, 2, 5, 30, 7, i16((i16((4) | (8))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 14, 46, 3, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 1, 1, 13, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(21, 3, 125, 37, 7, i16((i16((4) | (8))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 1, 8, 0, 1, 30, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 1, 9, 12, 0, 2, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 2, 13, 46, 1, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    v269 = M.level22_inf_sub_0070(2, -1, 1, (bp - 5), bp, 5397)
    -- 1515
    return RET
end

-- the subroutine at 1517
function M.level22_inf_sub_1517(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(5399)
    local c5, v270, v271, v272
    local ctx = {}
    -- 1517
    if ((i16((a4) & (1))) == 0) then
            goto L1520
        end
    -- 151D
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    -- 1520
    ::L1520::
    if ((i16((a4) & (2))) == 0) then
            goto L1528
        end
    -- 1525
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    -- 1528
    ::L1528::
    if ((i16((a4) & (4))) == 0) then
            goto L1530
        end
    -- 152D
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(3, ctx))
    -- 1530
    ::L1530::
    v270 = M.level22_inf_sub_0058(0, (bp - 4), bp, 5427)
    -- 1533
    v271 = M.level22_inf_sub_011D(a1, a2, a3, 0, (bp - 7), bp, 5434)
    -- 153A
    F.l1 = i16(v271)
    c5 = F.l1
    v272 = M.level22_inf_sub_0064(0, (bp - 4), bp, 5440)
    -- 1540
    if ((i16((a4) & (1))) == 0) then
            goto L154A
        end
    -- 1546
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    -- 154A
    ::L154A::
    if ((i16((a4) & (2))) == 0) then
            goto L1553
        end
    -- 154F
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    -- 1553
    ::L1553::
    if ((i16((a4) & (4))) == 0) then
            goto L155C
        end
    -- 1558
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    -- 155C
    ::L155C::
    RET = i16(c5)
    return RET
end

-- the subroutine at 1562
function M.level22_inf_sub_1562(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, bp, sb, ra)
    local F = M.frame(5474)
    local c45, p274, p276, p278, p280, v273, v275, v277, v279, v281
    local ctx = {}
    -- 1562
    ctx = {}
    RET = i16(olol_getWallType(145, 0, ctx))
    F.l2 = i16(RET)
    p274 = (F.l1 or 0)
    if ((((((F.l2) == (1)) and 1 or 0))) == 0) then
            goto L157C
        end
    -- 156F
    c45 = F.l2
    v273 = M.level22_inf_main(113, a2, (bp - 6), bp, 5491)
    -- 1573
    if ((v273) == 0) then
            goto L157A
        end
    -- 1577
    F.l1 = i16(a4)
    p274 = F.l1
            goto L157C
    -- 157A
    ::L157A::
    F.l1 = i16(a5)
    p274 = F.l1
    -- 157C
    ::L157C::
    p276 = p274
    if ((((((F.l2) == (2)) and 1 or 0))) == 0) then
            goto L158E
        end
    -- 1581
    c45 = F.l2
    v275 = M.level22_inf_main(113, a2, (bp - 6), bp, 5509)
    -- 1585
    if ((v275) == 0) then
            goto L158C
        end
    -- 1589
    F.l1 = i16(a6)
    p276 = F.l1
            goto L158E
    -- 158C
    ::L158C::
    F.l1 = i16(a7)
    p276 = F.l1
    -- 158E
    ::L158E::
    p278 = p276
    if ((((((F.l2) == (3)) and 1 or 0))) == 0) then
            goto L15A0
        end
    -- 1593
    c45 = F.l2
    v277 = M.level22_inf_main(113, a2, (bp - 6), bp, 5527)
    -- 1597
    if ((v277) == 0) then
            goto L159E
        end
    -- 159B
    F.l1 = i16(a8)
    p278 = F.l1
            goto L15A0
    -- 159E
    ::L159E::
    F.l1 = i16(a9)
    p278 = F.l1
    -- 15A0
    ::L15A0::
    p280 = p278
    if ((((((F.l2) == (4)) and 1 or 0))) == 0) then
            goto L15B2
        end
    -- 15A5
    c45 = F.l2
    v279 = M.level22_inf_main(113, a2, (bp - 6), bp, 5545)
    -- 15A9
    if ((v279) == 0) then
            goto L15B0
        end
    -- 15AD
    F.l1 = i16(a10)
    p280 = F.l1
            goto L15B2
    -- 15B0
    ::L15B0::
    F.l1 = i16(a11)
    p280 = F.l1
    -- 15B2
    ::L15B2::
    c45 = F.l2
    v281 = M.level22_inf_sub_1517(a1, p280, 2, a3, (bp - 8), bp, 5560)
    -- 15B8
    return RET
end

-- the function 145: the mask of the trigger 0x0041
function M.level22_inf_f145(bp, sb, ra)
    local c143, c144, c22, c305, c306, c307, c48, v282, v283, v284, v285, v286, v287, v288, v289, v290, v291, v292, v293, v294, v295, v296, v297, v298, v299, v300, v301, v302, v303, v304, v308, v309
    local ctx = {}
    -- 15BC
    ctx = {}
    RET = i16(olol_testGameFlag(375, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L17DE
        end
    -- 15C5
    ctx = {}
    RET = i16(olol_loadSoundFile(296, ctx))
    v282 = M.level22_inf_sub_03AA(22, -1, 145, 0, 177, (bp - 7), bp, 5586)
    -- 15D2
    if ((v282) == 0) then
            goto L17DD
        end
    -- 15D6
    ctx = {}
    RET = i16(olol_playMusicTrack(296, ctx))
    v283 = M.level22_inf_sub_003E(23, (bp - 3), bp, 5597)
    -- 15DD
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(310, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L16A2
        end
    -- 15E8
    ctx = {}
    RET = i16(olol_testGameFlag(376, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L166C
        end
    -- 15F1
    ctx = {}
    RET = i16(olol_setWallType(145, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(376, 1, ctx))
    v284 = M.level22_inf_sub_146F(47, (bp - 4), bp, 5634)
    -- 1602
    ctx = {}
    RET = i16(olol_initAnimStruct(24, 0, 232, 52, 8, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 8, ctx))
    v285 = M.level22_inf_sub_1517(24, 48, 1, 0, (bp - 6), bp, 5661)
    -- 161D
    v286 = M.level22_inf_sub_01A4(i16((6) | (112)), 49, 1, 0, (bp - 6), bp, 5670)
    -- 1626
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 212, 0, ctx))
    c22 = (((RET) == 0) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 213, 0, ctx))
    c143 = ((((c22) ~= 0) or (((((RET) == 0) and 1 or 0)) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 214, 0, ctx))
    c144 = ((((c143) ~= 0) or (((((RET) == 0) and 1 or 0)) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 273, 0, ctx))
    if ((((((c144) ~= 0) or (((((RET) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L1664
        end
    -- 164C
    ctx = {}
    RET = i16(olol_testGameFlag(316, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L165D
        end
    -- 1655
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(241, 0, ctx))
    ctx = {}
    RET = i16(olol_delay(50, ctx))
    -- 165D
    ::L165D::
    v287 = M.level22_inf_sub_01A4(0, 50, 1, 0, (bp - 6), bp, 5731)
    -- 1663
    -- 1664
    ::L1664::
    v288 = M.level22_inf_sub_1517(24, 51, 2, 1, (bp - 6), bp, 5738)
    -- 166A
            goto L1694
    -- 166C
    ::L166C::
    ctx = {}
    RET = i16(olol_setWallType(145, 0, 2, ctx))
    v289 = M.level22_inf_sub_146F(62, (bp - 4), bp, 5752)
    -- 1678
    ctx = {}
    RET = i16(olol_initAnimStruct(24, 0, 232, 52, 8, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 8, ctx))
    v290 = M.level22_inf_sub_1517(24, 63, 2, 1, (bp - 6), bp, 5779)
    -- 1693
    -- 1694
    ::L1694::
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 1, 8, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
            goto L17D9
    -- 16A2
    ::L16A2::
    ctx = {}
    RET = i16(olol_testGameFlag(312, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1745
        end
    -- 16AB
    ctx = {}
    RET = i16(olol_setGameFlag(586, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(376, ctx))
    if ((RET) == 0) then
            goto L1701
        end
    -- 16B7
    ctx = {}
    RET = i16(olol_setGameFlag(376, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(145, 0, 3, ctx))
    v291 = M.level22_inf_sub_146F(73, (bp - 4), bp, 5832)
    -- 16C8
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(25, 0, 205, 53, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 4, 8, ctx))
    v292 = M.level22_inf_sub_1517(25, 74, 1, 0, (bp - 6), bp, 5859)
    -- 16E3
    v293 = M.level22_inf_sub_01A4(0, 75, 1, 0, (bp - 6), bp, 5866)
    -- 16EA
    v294 = M.level22_inf_sub_1517(25, 76, 1, 0, (bp - 6), bp, 5873)
    -- 16F1
    v295 = M.level22_inf_sub_01A4(0, 77, 1, 0, (bp - 6), bp, 5880)
    -- 16F8
    v296 = M.level22_inf_sub_1517(25, 78, 2, 0, (bp - 6), bp, 5887)
    -- 16FF
            goto L1737
    -- 1701
    ::L1701::
    ctx = {}
    RET = i16(olol_setWallType(145, 0, 4, ctx))
    v297 = M.level22_inf_sub_146F(88, (bp - 4), bp, 5901)
    -- 170D
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(25, 0, 205, 53, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 4, 8, ctx))
    v298 = M.level22_inf_sub_1517(25, 89, 1, 0, (bp - 6), bp, 5928)
    -- 1728
    v299 = M.level22_inf_sub_01A4(0, 90, 1, 0, (bp - 6), bp, 5935)
    -- 172F
    v300 = M.level22_inf_sub_1517(25, 91, 2, 0, (bp - 6), bp, 5942)
    -- 1736
    -- 1737
    ::L1737::
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 4, 1, 8, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
            goto L17D9
    -- 1745
    ::L1745::
    ctx = {}
    RET = i16(olol_setWallType(145, 0, 5, ctx))
    v301 = M.level22_inf_sub_146F(100, (bp - 4), bp, 5967)
    -- 174F
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(26, 0, 205, 40, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 7, 6, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(27, 0, 89, 31, 0, i16((i16((4) | (8))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 2, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(28, 1, 168, 18, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 15, 6, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 16, 19, 6, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(101, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 20, 38, 7, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 37, 23, 7, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 24, 41, 7, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_delay(80, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(352, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(43, 0, 0, ctx))
    v302 = M.level22_inf_sub_03F8(1, 22, 177, (bp - 5), bp, 6090)
    -- 17CA
    ctx = {}
    RET = i16(olol_setGameFlag(375, 1, ctx))
    v303 = M.level22_inf_sub_0791((bp - 2), bp, 6098)
    -- 17D2
    ctx = {}
    RET = i16(olol_setWallType(145, 0, 6, ctx))
    do
        return RET
    end
    -- 17D9
    ::L17D9::
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    -- 17DD
    ::L17DD::
            goto L188B
    -- 17DE
    ::L17DE::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L17EF
        end
    -- 17E4
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
            goto L187F
    -- 17EF
    ::L17EF::
    ctx = {}
    RET = i16(olol_testGameFlag(352, ctx))
    if ((RET) == 0) then
            goto L17FF
        end
    -- 17F6
    v304 = M.level22_inf_sub_0184(0, 175, 0, 0, (bp - 6), bp, 6141)
    -- 17FD
            goto L187F
    -- 17FF
    ::L17FF::
    ctx = {}
    RET = i16(olol_getWallType(145, 2, ctx))
    if ((((((((((R[0]) == (64)) and 1 or 0))) ~= 0) and ((((((RET) == (46)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1877
        end
    -- 180D
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L186F
        end
    -- 1813
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c48 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(92, 64, 192, 0, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c305 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(92, 192, 64, 0, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c306 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(91, 128, 128, 0, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c307 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(124, 128, 128, 0, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_setWallType(145, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_setWallType(145, 2, 37, ctx))
    ctx = {}
    RET = i16(olol_createHandItem(261, 0, 0, ctx))
    -- 186F
    ::L186F::
    v308 = M.level22_inf_sub_0184(0, 102, 0, 0, (bp - 6), bp, 6261)
    -- 1875
            goto L187F
    -- 1877
    ::L1877::
    v309 = M.level22_inf_sub_0184(0, 175, 0, 0, (bp - 6), bp, 6270)
    -- 187E
    -- 187F
    ::L187F::
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 177, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    do
        return RET
    end
    -- 188B
    ::L188B::
    return RET
end

-- the function 113: the mask of the trigger 0x0040
function M.level22_inf_f113(bp, sb, ra)
    local F = M.frame(6285)
    local c214, c31, c315, c42, p321, p323, p325, p327, p329, v310, v311, v312, v313, v314, v316, v317, v318, v319, v320, v322, v324, v326, v328
    local ctx = {}
    -- 188D
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_getWallType(145, 0, ctx))
    F.l3 = i16(RET)
    c31 = F.l3
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(262, 112, 321, 130, ctx))
    if ((RET) == 0) then
            goto L1900
        end
    -- 18A7
    ctx = {}
    RET = i16(olol_initAnimStruct(29, 0, 157, 19, 0, i16((8) | (32)), ctx))
    if ((((((c31) == (1)) and 1 or 0))) == 0) then
            goto L18C0
        end
    -- 18B7
    v310 = M.level22_inf_sub_1517(29, 61, 2, i16((1) | (4)), (bp - 9), bp, 6335)
    -- 18BF
    -- 18C0
    ::L18C0::
    if ((((((c31) == (2)) and 1 or 0))) == 0) then
            goto L18CE
        end
    -- 18C5
    v311 = M.level22_inf_sub_1517(29, 72, 2, i16((1) | (4)), (bp - 9), bp, 6349)
    -- 18CD
    -- 18CE
    ::L18CE::
    if ((((((c31) == (3)) and 1 or 0))) == 0) then
            goto L18DC
        end
    -- 18D3
    v312 = M.level22_inf_sub_1517(29, 87, 2, i16((1) | (4)), (bp - 9), bp, 6363)
    -- 18DB
    -- 18DC
    ::L18DC::
    if ((((((c31) == (4)) and 1 or 0))) == 0) then
            goto L18EA
        end
    -- 18E1
    v313 = M.level22_inf_sub_1517(29, 99, 2, i16((1) | (4)), (bp - 9), bp, 6377)
    -- 18E9
    -- 18EA
    ::L18EA::
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    ctx = {}
    ctx[1] = c31
    RET = i16(olol_fadeToBlack(ctx))
    v314 = M.level22_inf_sub_03F8(1, 22, 177, (bp - 8), bp, 6397)
    -- 18FD
    do
        return RET
    end
    -- 1900
    ::L1900::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(236, 58, 262, 74, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(225, 75, 250, 108, ctx))
    c42 = ((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(263, 45, 275, 118, ctx))
    c315 = ((((c42) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(209, 87, 262, 123, ctx))
    p321 = F.l1
    if (((((((((F.l1) == 0) and 1 or 0)) ~= 0) and ((((((c315) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L19A8
        end
    -- 192C
    ctx = {}
    RET = i16(olol_initAnimStruct(29, 0, 157, 19, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_testGameFlag(310, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L198C
        end
    -- 1949
    if ((((((R[7]) == (241)) and 1 or 0))) == 0) then
            goto L1971
        end
    -- 194F
    ctx = {}
    RET = i16(olol_testGameFlag(316, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1967
        end
    -- 1958
    v316 = M.level22_inf_sub_1517(29, 52, 2, i16((1) | (4)), (bp - 9), bp, 6496)
    -- 1960
    ctx = {}
    RET = i16(olol_setGameFlag(316, 1, ctx))
            goto L1970
    -- 1967
    ::L1967::
    v317 = M.level22_inf_sub_1517(29, 64, 2, i16((1) | (4)), (bp - 9), bp, 6511)
    -- 196F
    -- 1970
    ::L1970::
            goto L198B
    -- 1971
    ::L1971::
    v318 = M.level22_inf_sub_1517(29, 53, 2, i16((1) | (4)), (bp - 9), bp, 6521)
    -- 1979
    ctx = {}
    RET = i16(olol_testGameFlag(316, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L198B
        end
    -- 1983
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(241, 0, ctx))
    ctx = {}
    RET = i16(olol_delay(50, ctx))
    -- 198B
    ::L198B::
            goto L19A3
    -- 198C
    ::L198C::
    if ((((((R[7]) == (260)) and 1 or 0))) == 0) then
            goto L199A
        end
    -- 1992
    v319 = M.level22_inf_sub_01A4(0, 79, 2, 0, (bp - 9), bp, 6552)
    -- 1998
            goto L19A3
    -- 199A
    ::L199A::
    v320 = M.level22_inf_sub_1517(29, 80, 2, i16((1) | (4)), (bp - 9), bp, 6562)
    -- 19A2
    -- 19A3
    ::L19A3::
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    F.l1 = i16(1)
    p321 = F.l1
    -- 19A8
    ::L19A8::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(71, 42, 72, 67, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(39, 61, 67, 98, ctx))
    c42 = ((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(29, 85, 59, 128, ctx))
    p323 = p321
    if (((((((((p321) == 0) and 1 or 0)) ~= 0) and ((((((c42) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L19E2
        end
    -- 19C5
    ctx = {}
    RET = i16(olol_initAnimStruct(30, 0, 0, 0, 0, i16((8) | (32)), ctx))
    v322 = M.level22_inf_sub_1562(30, 0, 2, 54, 55, 66, 67, 81, 82, 93, 94, (bp - 16), bp, 6620)
    -- 19DC
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    F.l1 = i16(1)
    p323 = F.l1
    -- 19E2
    ::L19E2::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(130, 62, 155, 79, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(121, 77, 163, 127, ctx))
    p325 = p323
    if (((((((((p323) == 0) and 1 or 0)) ~= 0) and ((((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L1A18
        end
    -- 19F9
    ctx = {}
    RET = i16(olol_initAnimStruct(31, 0, 84, 22, 0, i16((8) | (32)), ctx))
    v324 = M.level22_inf_sub_1562(31, 2, i16((2) | (4)), 57, 58, 68, 69, 83, 84, 95, 96, (bp - 16), bp, 6674)
    -- 1A12
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    F.l1 = i16(1)
    p325 = F.l1
    -- 1A18
    ::L1A18::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(181, 42, 203, 57, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(175, 56, 219, 83, ctx))
    p327 = p325
    if (((((((((p325) == 0) and 1 or 0)) ~= 0) and ((((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L1A50
        end
    -- 1A30
    ctx = {}
    RET = i16(olol_initAnimStruct(32, 0, 129, 11, 0, i16((8) | (32)), ctx))
    v326 = M.level22_inf_sub_1562(32, 1, i16((1) | (4)), 59, 60, 70, 71, 85, 86, 97, 98, (bp - 16), bp, 6730)
    -- 1A4A
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    F.l1 = i16(1)
    p327 = F.l1
    -- 1A50
    ::L1A50::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(108, 35, 165, 73, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(91, 61, 118, 115, ctx))
    c42 = ((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(72, 71, 115, 113, ctx))
    p329 = p327
    if (((((((((p327) == 0) and 1 or 0)) ~= 0) and ((((((c42) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L1A86
        end
    -- 1A6D
    ctx = {}
    RET = i16(olol_initAnimStruct(29, 0, 157, 19, 0, i16((8) | (32)), ctx))
    v328 = M.level22_inf_sub_1517(29, 56, 2, i16((1) | (4)), (bp - 9), bp, 6784)
    -- 1A80
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    F.l1 = i16(1)
    p329 = F.l1
    -- 1A86
    ::L1A86::
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    return RET
end

-- the function 259: the mask of the trigger 0x0041
function M.level22_inf_f259(bp, sb, ra)
    local v330
    local ctx = {}
    -- 1A8D
    v330 = M.level22_inf_sub_0463(259, 3, (bp - 4), bp, 6802)
    -- 1A92
    return RET
end

-- the function 232: the mask of the trigger 0x0040
function M.level22_inf_f232(bp, sb, ra)
    local v331
    local ctx = {}
    -- 1A95
    ctx = {}
    RET = i16(olol_getWallType(233, 0, ctx))
    if ((((((RET) == (63)) and 1 or 0))) == 0) then
            goto L1AAB
        end
    -- 1A9F
    v331 = M.level22_inf_sub_02F4(190, 233, 0, 38, 0, -30, (bp - 8), bp, 6825)
    -- 1AA9
            goto L1AB1
    -- 1AAB
    ::L1AAB::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 145, ctx))
    -- 1AB1
    ::L1AB1::
    return RET
end

-- the function 233: the mask of the trigger 0x0041
function M.level22_inf_f233(bp, sb, ra)
    local v332
    local ctx = {}
    -- 1AB3
    v332 = M.level22_inf_sub_0463(233, 2, (bp - 4), bp, 6840)
    -- 1AB8
    return RET
end

-- the function 137: the mask of the trigger 0x0041
function M.level22_inf_f137(bp, sb, ra)
    local v333
    local ctx = {}
    -- 1ABB
    v333 = M.level22_inf_sub_0463(137, 1, (bp - 4), bp, 6848)
    -- 1AC0
    return RET
end

-- the function 131: the mask of the trigger 0x0041
function M.level22_inf_f131(bp, sb, ra)
    local v334
    local ctx = {}
    -- 1AC3
    v334 = M.level22_inf_sub_0463(131, 0, (bp - 4), bp, 6856)
    -- 1AC8
    return RET
end

-- the function 516: the mask of the trigger 0x0040
function M.level22_inf_f516(bp, sb, ra)
    local v335
    local ctx = {}
    -- 1ACB
    ctx = {}
    RET = i16(olol_getWallType(548, 1, ctx))
    if ((((((RET) == (63)) and 1 or 0))) == 0) then
            goto L1AE1
        end
    -- 1AD5
    v335 = M.level22_inf_sub_02F4(191, 548, 1, 38, 0, -30, (bp - 8), bp, 6879)
    -- 1ADF
            goto L1AE7
    -- 1AE1
    ::L1AE1::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 145, ctx))
    -- 1AE7
    ::L1AE7::
    return RET
end

-- the function 548: the mask of the trigger 0x0041
function M.level22_inf_f548(bp, sb, ra)
    local v336
    local ctx = {}
    -- 1AE9
    v336 = M.level22_inf_sub_0463(548, 3, (bp - 4), bp, 6894)
    -- 1AEE
    return RET
end

-- the function 167: the mask of the trigger 0x0040
function M.level22_inf_f167(bp, sb, ra)
    local v337
    local ctx = {}
    -- 1AF1
    ctx = {}
    RET = i16(olol_getWallType(135, 1, ctx))
    if ((((((RET) == (63)) and 1 or 0))) == 0) then
            goto L1B06
        end
    -- 1AFB
    v337 = M.level22_inf_sub_02F4(-1, 135, 1, 38, 1, -30, (bp - 8), bp, 6916)
    -- 1B04
            goto L1B0C
    -- 1B06
    ::L1B06::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 145, ctx))
    -- 1B0C
    ::L1B0C::
    return RET
end

-- the function 135: the mask of the trigger 0x0041
function M.level22_inf_f135(bp, sb, ra)
    local v338
    local ctx = {}
    -- 1B0E
    v338 = M.level22_inf_sub_0463(135, 3, (bp - 4), bp, 6931)
    -- 1B13
    return RET
end

-- the function 643: the mask of the trigger 0x0041
function M.level22_inf_f643(bp, sb, ra)
    local v339
    local ctx = {}
    -- 1B16
    v339 = M.level22_inf_sub_0463(643, 2, (bp - 4), bp, 6939)
    -- 1B1B
    return RET
end

-- the function 142: the mask of the trigger 0x0041
function M.level22_inf_f142(bp, sb, ra)
    local v340
    local ctx = {}
    -- 1B1E
    v340 = M.level22_inf_sub_0463(142, 0, (bp - 4), bp, 6947)
    -- 1B23
    return RET
end

-- the function 241: the mask of the trigger 0x0041
function M.level22_inf_f241(bp, sb, ra)
    local v341
    local ctx = {}
    -- 1B26
    v341 = M.level22_inf_sub_0463(241, 2, (bp - 4), bp, 6955)
    -- 1B2B
    return RET
end

-- the function 793: the mask of the trigger 0x0041
function M.level22_inf_f793(bp, sb, ra)
    local v342
    local ctx = {}
    -- 1B2E
    v342 = M.level22_inf_sub_0463(793, 1, (bp - 4), bp, 6963)
    -- 1B33
    return RET
end

-- the function 59: the mask of the trigger 0x0040
function M.level22_inf_f59(bp, sb, ra)
    local ctx = {}
    -- 1B36
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(59, -1, 0, ctx))
    return RET
end

-- the function 27: the mask of the trigger 0x0083
function M.level22_inf_f27(bp, sb, ra)
    local v343
    local ctx = {}
    -- 1B40
    v343 = M.level22_inf_sub_02A8(27, 59, 0, 23, 977, (bp - 7), bp, 6984)
    -- 1B48
    return RET
end

-- the subroutine at 1B4A
function M.level22_inf_sub_1B4A(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 1B4A
    if ((a1) == 0) then
            goto L1C4F
        end
    -- 1B4D
    ctx = {}
    RET = i16(olol_testGameFlag(377, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1B7A
        end
    -- 1B56
    ctx = {}
    RET = i16(olol_initAnimStruct(33, 0, 0, 48, 8, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 6, 0, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 1, 6, 7, 0, 0, i16((5) * (60)), 1, -1, 0, ctx))
    -- 1B7A
    ::L1B7A::
    ctx = {}
    RET = i16(olol_initAnimStruct(34, 1, 152, 16, 8, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 8, 1, 2, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 1, 9, 15, 1, 2, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 2, 16, 21, 1, 3, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 3, 22, 23, 0, 4, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 4, 23, 27, 1, 5, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 5, 27, 32, 1, 6, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 6, 32, 37, 0, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 6, 38, 39, 0, 1, 0, 1, 107, 38, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 6, 40, 49, 0, 1, 0, 1, 106, 40, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(35, 2, 64, 8, 8, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 7, 17, 3, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 1, 1, 7, 0, 2, 40, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 2, 7, 17, 2, 3, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 3, 1, 7, 0, 4, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 4, 18, 25, 0, 0, 30, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 5, 29, 29, 0, 6, 30, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 6, 29, 26, 0, 0, 0, 1, -1, 0, ctx))
    -- 1C4F
    ::L1C4F::
    ctx = {}
    RET = i16(olol_testGameFlag(377, ctx))
    if ((((((i16((a2) & (1))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1C60
        end
    -- 1C5C
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    -- 1C60
    ::L1C60::
    if ((i16((a2) & (2))) == 0) then
            goto L1C69
        end
    -- 1C65
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    -- 1C69
    ::L1C69::
    if ((i16((a2) & (4))) == 0) then
            goto L1C72
        end
    -- 1C6E
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    -- 1C72
    ::L1C72::
    return RET
end

-- the subroutine at 1C73
function M.level22_inf_sub_1C73(a1, bp, sb, ra)
    local F = M.frame(7283)
    local c186, p344, p345, p346, p347, p348, p349
    local ctx = {}
    -- 1C73
    ctx = {}
    RET = i16(olol_testGameFlag(377, ctx))
    if ((((((i16((a1) & (1))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1C94
        end
    -- 1C81
    ctx = {}
    RET = i16(olol_getAnimationLastPart(0, ctx))
    F.l4 = i16(RET)
    if ((((((F.l4) == (0)) and 1 or 0))) == 0) then
            goto L1C8E
        end
    -- 1C8B
    F.l1 = i16(1)
    p344 = F.l1
            goto L1C93
    -- 1C8E
    ::L1C8E::
    c186 = F.l4
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    F.l1 = i16(0)
    p344 = F.l1
    -- 1C93
    ::L1C93::
    p345 = p344
    p346 = F.l4
            goto L1C96
    -- 1C94
    ::L1C94::
    F.l1 = i16(0)
    p345 = F.l1
    p346 = (F.l4 or 0)
    -- 1C96
    ::L1C96::
    if ((i16((a1) & (2))) == 0) then
            goto L1CCF
        end
    -- 1C9B
    ctx = {}
    RET = i16(olol_getAnimationLastPart(1, ctx))
    F.l4 = i16(RET)
    if ((((((((((((((F.l4) == (2)) and 1 or 0))) ~= 0) or ((((((F.l4) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l4) == (4)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1CB9
        end
    -- 1CAD
    c186 = F.l4
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 23, 21, 4, ctx))
    F.l2 = i16(0)
    p347 = F.l2
            goto L1CCE
    -- 1CB9
    ::L1CB9::
    if ((((((((((((((F.l4) == (-1)) and 1 or 0))) ~= 0) or ((((((F.l4) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l4) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1CCC
        end
    -- 1CC6
    c186 = F.l4
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    F.l2 = i16(0)
    p347 = F.l2
            goto L1CCE
    -- 1CCC
    ::L1CCC::
    F.l2 = i16(1)
    p347 = F.l2
    -- 1CCE
    ::L1CCE::
            goto L1CD1
    -- 1CCF
    ::L1CCF::
    F.l2 = i16(0)
    -- 1CD1
    ::L1CD1::
    if ((i16((a1) & (4))) == 0) then
            goto L1CED
        end
    -- 1CD6
    ctx = {}
    RET = i16(olol_getAnimationLastPart(2, ctx))
    F.l4 = i16(RET)
    if ((((((((((F.l4) ~= (3)) and 1 or 0))) ~= 0) and ((((((F.l4) ~= (5)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1CEA
        end
    -- 1CE4
    c186 = F.l4
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    F.l3 = i16(0)
    p348 = F.l3
            goto L1CEC
    -- 1CEA
    ::L1CEA::
    F.l3 = i16(1)
    p348 = F.l3
    -- 1CEC
    ::L1CEC::
            goto L1CEF
    -- 1CED
    ::L1CED::
    F.l3 = i16(0)
    -- 1CEF
    ::L1CEF::
    if ((((((((((p345) ~= 0) or ((p347) ~= 0)) and 1 or 0)) ~= 0) or ((p348) ~= 0)) and 1 or 0)) == 0) then
            goto L1D25
        end
    -- 1CF6
    ctx = {}
    RET = i16(olol_update(ctx))
    ctx = {}
    RET = i16(olol_getAnimationLastPart(0, ctx))
    p349 = p345
    if ((((((p345) ~= 0) and ((((((RET) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1D06
        end
    -- 1D01
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    F.l1 = i16(0)
    p349 = F.l1
    -- 1D06
    ::L1D06::
    ctx = {}
    RET = i16(olol_getAnimationLastPart(1, ctx))
    if ((((((p347) ~= 0) and ((((((RET) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1D15
        end
    -- 1D10
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    F.l2 = i16(0)
    -- 1D15
    ::L1D15::
    ctx = {}
    RET = i16(olol_getAnimationLastPart(2, ctx))
    if ((((((p348) ~= 0) and ((((((RET) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1D24
        end
    -- 1D1F
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    F.l3 = i16(0)
    -- 1D24
    ::L1D24::
            goto L1CEF
    -- 1D25
    ::L1D25::
    return RET
end

-- the subroutine at 1D27
function M.level22_inf_sub_1D27(bp, sb, ra)
    local F = M.frame(7463)
    local c1, c36, p367, v350, v351, v352, v353, v354, v355, v356, v357, v358, v359, v360, v361, v362, v363, v364, v365, v366, v368, v369
    local ctx = {}
    -- 1D27
    ctx = {}
    RET = i16(olol_testGameFlag(377, ctx))
    if ((RET) == 0) then
            goto L1D33
        end
    -- 1D2F
    RET = i16(0)
    do
        return RET
    end
    -- 1D33
    ::L1D33::
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_fadeToBlack(ctx))
    v350 = M.level22_inf_sub_1C73(i16((i16((1) | (2))) | (4)), (bp - 4), bp, 7483)
    -- 1D3B
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    v351 = M.level22_inf_sub_0013(36, 0, 1, 1, (bp - 7), bp, 7497)
    -- 1D49
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(37, 3, i16((112) + (69)), 18, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(378, ctx))
    if ((RET) == 0) then
            goto L1D76
        end
    -- 1D5E
    ctx = {}
    RET = i16(olol_testGameFlag(72, ctx))
    if ((RET) == 0) then
            goto L1D6D
        end
    -- 1D64
    v352 = M.level22_inf_sub_011D(38, 131, 2, 0, (bp - 7), bp, 7531)
    -- 1D6B
            goto L1D75
    -- 1D6D
    ::L1D6D::
    v353 = M.level22_inf_sub_011D(38, 138, 2, 0, (bp - 7), bp, 7540)
    -- 1D74
    -- 1D75
    ::L1D75::
    p367 = (F.l1 or 0)
            goto L1E48
    -- 1D76
    ::L1D76::
    ctx = {}
    RET = i16(olol_setGameFlag(378, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(72, ctx))
    if ((RET) == 0) then
            goto L1DD0
        end
    -- 1D81
    v354 = M.level22_inf_sub_011D(38, 127, 1, 0, (bp - 7), bp, 7559)
    -- 1D87
    v355 = M.level22_inf_sub_0184(0, 128, 1, 0, (bp - 7), bp, 7567)
    -- 1D8F
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L1DB6
        end
    -- 1D94
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    if ((RET) == 0) then
            goto L1DA7
        end
    -- 1D98
    ctx = {}
    RET = i16(olol_createLevelItem(139, 0, 0, 22, 150, 128, 128, 0, ctx))
            goto L1DB5
    -- 1DA7
    ::L1DA7::
    ctx = {}
    RET = i16(olol_giveItem(139, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(139, 1, ctx))
    ctx = {}
    RET = i16(olol_delay(50, ctx))
    -- 1DB5
    ::L1DB5::
            goto L1DBF
    -- 1DB6
    ::L1DB6::
    ctx = {}
    RET = i16(olol_createHandItem(139, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_delay(50, ctx))
    -- 1DBF
    ::L1DBF::
    v356 = M.level22_inf_sub_011D(38, 129, 1, 0, (bp - 7), bp, 7622)
    -- 1DC6
    v357 = M.level22_inf_sub_0184(0, 130, 1, 0, (bp - 7), bp, 7630)
    -- 1DCE
    p367 = (F.l1 or 0)
            goto L1E48
    -- 1DD0
    ::L1DD0::
    v358 = M.level22_inf_sub_011D(38, 132, 2, 0, (bp - 7), bp, 7639)
    -- 1DD7
    v359 = M.level22_inf_sub_0184(0, 133, 1, 0, (bp - 7), bp, 7647)
    -- 1DDF
    v360 = M.level22_inf_sub_011D(38, 134, 4, 0, (bp - 7), bp, 7655)
    -- 1DE7
    F.l1 = i16(v360)
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L1E40
        end
    -- 1DEF
    c36 = F.l1
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c1) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1E07
        end
    -- 1DF6
    v361 = M.level22_inf_sub_0184(0, 149, 2, 0, (bp - 7), bp, 7677)
    -- 1DFD
    v362 = M.level22_inf_sub_011D(38, 137, 2, 0, (bp - 7), bp, 7685)
    -- 1E05
            goto L1E3F
    -- 1E07
    ::L1E07::
    ctx = {}
    RET = i16(olol_checkMoney(1000, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1E21
        end
    -- 1E10
    v363 = M.level22_inf_sub_0184(0, 136, 2, 0, (bp - 7), bp, 7703)
    -- 1E17
    v364 = M.level22_inf_sub_011D(38, 137, 2, 0, (bp - 7), bp, 7711)
    -- 1E1F
            goto L1E3F
    -- 1E21
    ::L1E21::
    ctx = {}
    RET = i16(olol_giveTakeMoney(i16(-(1000)), ctx))
    v365 = M.level22_inf_sub_011D(38, 135, 2, 0, (bp - 7), bp, 7725)
    -- 1E2D
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L1E39
        end
    -- 1E32
    ctx = {}
    RET = i16(olol_giveItem(139, 0, 0, ctx))
            goto L1E3F
    -- 1E39
    ::L1E39::
    ctx = {}
    RET = i16(olol_createHandItem(139, 0, 0, ctx))
    -- 1E3F
    ::L1E3F::
    p367 = c36
            goto L1E48
    -- 1E40
    ::L1E40::
    c36 = F.l1
    v366 = M.level22_inf_sub_011D(38, 137, 2, 0, (bp - 7), bp, 7751)
    -- 1E47
    p367 = c36
    -- 1E48
    ::L1E48::
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    ctx = {}
    ctx[1] = p367
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 0, 0, ctx))
    v368 = M.level22_inf_sub_003E(39, (bp - 4), bp, 7765)
    -- 1E55
    v369 = M.level22_inf_sub_1B4A(1, i16((i16((1) | (2))) | (4)), (bp - 5), bp, 7774)
    -- 1E5E
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    return RET
end

-- the subroutine at 1E62
function M.level22_inf_sub_1E62(bp, sb, ra)
    local F = M.frame(7778)
    local c36, c374, v370, v371, v372, v373, v375, v376, v377, v378, v379, v380
    local ctx = {}
    -- 1E62
    v370 = M.level22_inf_sub_0058(8, (bp - 4), bp, 7782)
    -- 1E66
    v371 = M.level22_inf_sub_1C73(i16((2) | (4)), (bp - 4), bp, 7788)
    -- 1E6C
    ctx = {}
    RET = i16(olol_initAnimStruct(40, 3, 80, 8, 8, i16((32) | (8)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(3, 1, 11, 8, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(41, 3, 152, 16, 8, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 5, ctx))
    v372 = M.level22_inf_sub_011D(41, 112, 4, 0, (bp - 7), bp, 7829)
    -- 1E95
    F.l1 = i16(v372)
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L1EC8
        end
    -- 1E9D
    c36 = F.l1
    ctx = {}
    RET = i16(olol_checkMoney(1, ctx))
    if ((RET) == 0) then
            goto L1EB9
        end
    -- 1EA3
    v373 = M.level22_inf_sub_011D(41, 113, 2, 0, (bp - 7), bp, 7849)
    -- 1EA9
    ctx = {}
    RET = i16(olol_playSoundEffect(101, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(5, 0, ctx))
    c374 = i16((RET) - (1))
    ctx = {}
    RET = i16(olol_setGlobalVar(5, 0, i16((RET) - (1)), ctx))
            goto L1EC7
    -- 1EB9
    ::L1EB9::
    v375 = M.level22_inf_sub_01A4(0, 114, 1, 0, (bp - 7), bp, 7871)
    -- 1EBF
    v376 = M.level22_inf_sub_011D(41, 115, 2, 0, (bp - 7), bp, 7878)
    -- 1EC6
    -- 1EC7
    ::L1EC7::
            goto L1ECF
    -- 1EC8
    ::L1EC8::
    c36 = F.l1
    v377 = M.level22_inf_sub_011D(41, 116, 2, 0, (bp - 7), bp, 7886)
    -- 1ECE
    -- 1ECF
    ::L1ECF::
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(42, 3, 61, 8, 8, i16((8) | (32)), ctx))
    v378 = M.level22_inf_sub_1C73(i16((4) | (4)), (bp - 4), bp, 7905)
    -- 1EE1
    v379 = M.level22_inf_sub_0064(8, (bp - 4), bp, 7909)
    -- 1EE5
    ctx = {}
    RET = i16(olol_playAnimationPart(3, 1, 9, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(161, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(3, 10, 16, 8, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    v380 = M.level22_inf_sub_1B4A(0, i16((i16((2) | (4))) | (4)), (bp - 5), bp, 7937)
    -- 1F01
    return RET
end

-- the subroutine at 1F04
function M.level22_inf_sub_1F04(bp, sb, ra)
    local F = M.frame(7940)
    local v381, v382, v383, v384, v385, v386, v387, v388, v389, v390, v391, v392, v393, v394, v395, v396, v397, v398, v399, v400, v401
    local ctx = {}
    -- 1F04
    v381 = M.level22_inf_sub_1C73(2, (bp - 5), bp, 7944)
    -- 1F08
    v382 = M.level22_inf_sub_0058(8, (bp - 5), bp, 7948)
    -- 1F0C
    ctx = {}
    RET = i16(olol_initAnimStruct(43, 3, 152, 8, 0, i16((8) | (32)), ctx))
    v383 = M.level22_inf_sub_011D(43, 117, 1, 0, (bp - 8), bp, 7966)
    -- 1F1E
    ctx = {}
    RET = i16(olol_getGlobalVar(13, 0, ctx))
    if ((RET) == 0) then
            goto L1F90
        end
    -- 1F26
    ctx = {}
    RET = i16(olol_getGlobalVar(14, 0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L1F35
        end
    -- 1F2E
    v384 = M.level22_inf_sub_011D(43, 118, 1, 0, (bp - 8), bp, 7988)
    -- 1F34
    -- 1F35
    ::L1F35::
    ctx = {}
    RET = i16(olol_getGlobalVar(14, 0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L1F44
        end
    -- 1F3D
    v385 = M.level22_inf_sub_011D(43, 119, 1, 0, (bp - 8), bp, 8003)
    -- 1F43
    -- 1F44
    ::L1F44::
    ctx = {}
    RET = i16(olol_getGlobalVar(14, 0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L1F53
        end
    -- 1F4C
    v386 = M.level22_inf_sub_011D(43, 120, 1, 0, (bp - 8), bp, 8018)
    -- 1F52
    -- 1F53
    ::L1F53::
    ctx = {}
    RET = i16(olol_getGlobalVar(14, 0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L1F62
        end
    -- 1F5B
    v387 = M.level22_inf_sub_011D(43, 121, 1, 0, (bp - 8), bp, 8033)
    -- 1F61
    -- 1F62
    ::L1F62::
    ctx = {}
    RET = i16(olol_getGlobalVar(14, 0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L1F71
        end
    -- 1F6A
    v388 = M.level22_inf_sub_011D(43, 122, 1, 0, (bp - 8), bp, 8048)
    -- 1F70
    -- 1F71
    ::L1F71::
    ctx = {}
    RET = i16(olol_getGlobalVar(14, 0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L1F80
        end
    -- 1F79
    v389 = M.level22_inf_sub_011D(43, 123, 1, 0, (bp - 8), bp, 8063)
    -- 1F7F
    -- 1F80
    ::L1F80::
    ctx = {}
    RET = i16(olol_getGlobalVar(14, 0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L1F8F
        end
    -- 1F88
    v390 = M.level22_inf_sub_011D(43, 124, 1, 0, (bp - 8), bp, 8078)
    -- 1F8E
    -- 1F8F
    ::L1F8F::
            goto L1FDF
    -- 1F90
    ::L1F90::
    v391 = M.level22_inf_sub_011D(43, 118, 5, 0, (bp - 8), bp, 8086)
    -- 1F96
    if ((((((v391) ~= (1)) and 1 or 0))) == 0) then
            goto L1FDF
        end
    -- 1F9C
    v392 = M.level22_inf_sub_011D(43, 119, 5, 0, (bp - 8), bp, 8098)
    -- 1FA2
    if ((((((v392) ~= (1)) and 1 or 0))) == 0) then
            goto L1FDF
        end
    -- 1FA8
    v393 = M.level22_inf_sub_011D(43, 120, 5, 0, (bp - 8), bp, 8110)
    -- 1FAE
    if ((((((v393) ~= (1)) and 1 or 0))) == 0) then
            goto L1FDF
        end
    -- 1FB4
    v394 = M.level22_inf_sub_011D(43, 121, 5, 0, (bp - 8), bp, 8122)
    -- 1FBA
    if ((((((v394) ~= (1)) and 1 or 0))) == 0) then
            goto L1FDF
        end
    -- 1FC0
    v395 = M.level22_inf_sub_011D(43, 122, 5, 0, (bp - 8), bp, 8134)
    -- 1FC6
    if ((((((v395) ~= (1)) and 1 or 0))) == 0) then
            goto L1FDF
        end
    -- 1FCC
    v396 = M.level22_inf_sub_011D(43, 123, 5, 0, (bp - 8), bp, 8146)
    -- 1FD2
    if ((((((v396) ~= (1)) and 1 or 0))) == 0) then
            goto L1FDF
        end
    -- 1FD8
    v397 = M.level22_inf_sub_011D(43, 124, 1, 0, (bp - 8), bp, 8158)
    -- 1FDE
    -- 1FDF
    ::L1FDF::
    v398 = M.level22_inf_sub_01A4(0, 125, 1, 0, (bp - 8), bp, 8165)
    -- 1FE5
    v399 = M.level22_inf_sub_011D(43, 126, 2, 0, (bp - 8), bp, 8172)
    -- 1FEC
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    v400 = M.level22_inf_sub_0064(8, (bp - 5), bp, 8179)
    -- 1FF3
    v401 = M.level22_inf_sub_1B4A(0, 2, (bp - 6), bp, 8184)
    -- 1FF8
    return RET
end

-- the subroutine at 1FFB
function M.level22_inf_sub_1FFB(a1, bp, sb, ra)
    local v402, v403, v404, v405, v406, v407, v408, v409, v410, v411, v412, v413
    local ctx = {}
    -- 1FFB
    v402 = M.level22_inf_sub_1C73(i16((1) | (4)), (bp - 3), bp, 8192)
    -- 2000
    v403 = M.level22_inf_sub_0058(8, (bp - 3), bp, 8196)
    -- 2004
    ctx = {}
    RET = i16(olol_initAnimStruct(44, 3, 20, 8, 0, i16((8) | (32)), ctx))
    if ((((((a1) == (0)) and 1 or 0))) == 0) then
            goto L201B
        end
    -- 2014
    v404 = M.level22_inf_sub_011D(44, 104, 2, 0, (bp - 6), bp, 8218)
    -- 201A
    -- 201B
    ::L201B::
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L203F
        end
    -- 2020
    ctx = {}
    RET = i16(olol_getWallType(151, 1, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L2038
        end
    -- 202A
    v405 = M.level22_inf_sub_011D(44, 110, 2, 0, (bp - 6), bp, 8240)
    -- 2030
    ctx = {}
    RET = i16(olol_setWallType(151, 1, 1, ctx))
            goto L203F
    -- 2038
    ::L2038::
    v406 = M.level22_inf_sub_011D(44, 111, 2, 0, (bp - 6), bp, 8254)
    -- 203E
    -- 203F
    ::L203F::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L204B
        end
    -- 2044
    v407 = M.level22_inf_sub_011D(44, 105, 2, 0, (bp - 6), bp, 8266)
    -- 204A
    -- 204B
    ::L204B::
    if ((((((a1) == (3)) and 1 or 0))) == 0) then
            goto L2057
        end
    -- 2050
    v408 = M.level22_inf_sub_011D(44, 106, 2, 0, (bp - 6), bp, 8278)
    -- 2056
    -- 2057
    ::L2057::
    if ((((((a1) == (4)) and 1 or 0))) == 0) then
            goto L2063
        end
    -- 205C
    v409 = M.level22_inf_sub_011D(44, 107, 2, 0, (bp - 6), bp, 8290)
    -- 2062
    -- 2063
    ::L2063::
    if ((((((a1) == (5)) and 1 or 0))) == 0) then
            goto L206F
        end
    -- 2068
    v410 = M.level22_inf_sub_011D(44, 108, 2, 0, (bp - 6), bp, 8302)
    -- 206E
    -- 206F
    ::L206F::
    if ((((((a1) == (6)) and 1 or 0))) == 0) then
            goto L207B
        end
    -- 2074
    v411 = M.level22_inf_sub_011D(44, 109, 2, 0, (bp - 6), bp, 8314)
    -- 207A
    -- 207B
    ::L207B::
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    v412 = M.level22_inf_sub_0064(8, (bp - 3), bp, 8321)
    -- 2081
    v413 = M.level22_inf_sub_1B4A(0, i16((1) | (4)), (bp - 4), bp, 8328)
    -- 2088
    return RET
end

-- the function 151: the mask of the trigger 0x0041
function M.level22_inf_f151(bp, sb, ra)
    local v414, v415, v416, v417, v418
    local ctx = {}
    -- 208B
    v414 = M.level22_inf_sub_03AA(45, -1, 151, 1, 150, (bp - 7), bp, 8340)
    -- 2094
    if ((v414) == 0) then
            goto L20EA
        end
    -- 2098
    ctx = {}
    RET = i16(olol_getWallType(145, 0, ctx))
    if ((((((RET) == (8)) and 1 or 0))) == 0) then
            goto L20B4
        end
    -- 20A2
    ctx = {}
    RET = i16(olol_loadSoundFile(327, ctx))
    v415 = M.level22_inf_sub_003E(46, (bp - 3), bp, 8361)
    -- 20A9
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(327, ctx))
            goto L20E6
    -- 20B4
    ::L20B4::
    ctx = {}
    RET = i16(olol_loadSoundFile(299, ctx))
    v416 = M.level22_inf_sub_003E(39, (bp - 3), bp, 8379)
    -- 20BB
    v417 = M.level22_inf_sub_1B4A(1, i16((i16((1) | (2))) | (4)), (bp - 4), bp, 8388)
    -- 20C4
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(299, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(379, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L20E6
        end
    -- 20D7
    ctx = {}
    RET = i16(olol_setGameFlag(379, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(151, 1, 0, ctx))
    v418 = M.level22_inf_sub_1FFB(0, (bp - 3), bp, 8421)
    -- 20E5
    -- 20E6
    ::L20E6::
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    -- 20EA
    ::L20EA::
    return RET
end

-- the function 122: the mask of the trigger 0x0003
function M.level22_inf_f122(bp, sb, ra)
    local v419
    local ctx = {}
    -- 20EC
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L2112
        end
    -- 20F1
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (3)) and 1 or 0))) == 0) then
            goto L210C
        end
    -- 20F7
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 123, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
            goto L2111
    -- 210C
    ::L210C::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 2111
    ::L2111::
    do
        return RET
    end
    -- 2112
    ::L2112::
    ctx = {}
    RET = i16(olol_loadSoundFile(327, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 151, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(5, 102, 12, -15536, 4500, -1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(357, 0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    v419 = M.level22_inf_sub_003E(46, (bp - 3), bp, 8500)
    -- 2134
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(327, ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    return RET
end

-- the function 152: the mask of the trigger 0x0040
function M.level22_inf_f152(bp, sb, ra)
    local F = M.frame(8512)
    local c214, c315, c42, p422, p424, p426, p428, p430, p432, p434, p436, p438, v420, v421, v423, v425, v427, v429, v431, v433, v435, v437
    local ctx = {}
    -- 2140
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(262, 112, 321, 130, ctx))
    if ((RET) == 0) then
            goto L2166
        end
    -- 2153
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    ctx[1] = F.l1
    RET = i16(olol_fadeToBlack(ctx))
    v420 = M.level22_inf_sub_03F8(1, 45, 150, (bp - 6), bp, 8547)
    -- 2163
    do
        return RET
    end
    -- 2166
    ::L2166::
    ctx = {}
    RET = i16(olol_getWallType(145, 0, ctx))
    if ((((((RET) == (8)) and 1 or 0))) == 0) then
            goto L21A1
        end
    -- 2170
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(121, 23, 151, 51, ctx))
    if ((RET) == 0) then
            goto L21A0
        end
    -- 217A
    ctx = {}
    RET = i16(olol_loadSoundFile(297, ctx))
    ctx = {}
    ctx[1] = F.l1
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 123, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(4, 102, 12, -15536, 4500, -1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(357, 1, ctx))
    ctx = {}
    RET = i16(olol_redrawPlayfield(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(297, ctx))
    do
        return RET
    end
    -- 21A0
    ::L21A0::
    p438 = F.l1
            goto L22E0
    -- 21A1
    ::L21A1::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(208, 43, 260, 70, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(227, 82, 250, 108, ctx))
    c42 = ((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(263, 45, 256, 87, ctx))
    c315 = ((((c42) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(181, 52, 258, 69, ctx))
    p422 = F.l1
    if (((((((((F.l1) == 0) and 1 or 0)) ~= 0) and ((((((c315) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L21D1
        end
    -- 21CD
    v421 = M.level22_inf_sub_1E62((bp - 3), bp, 8655)
    -- 21CF
    F.l1 = i16(1)
    p422 = F.l1
    -- 21D1
    ::L21D1::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(176, 23, 202, 61, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(205, 28, 212, 43, ctx))
    c42 = ((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(167, 38, 211, 46, ctx))
    p424 = p422
    if (((((((((p422) == 0) and 1 or 0)) ~= 0) and ((((((c42) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L21F7
        end
    -- 21F3
    v423 = M.level22_inf_sub_1F04((bp - 3), bp, 8693)
    -- 21F5
    F.l1 = i16(1)
    p424 = F.l1
    -- 21F7
    ::L21F7::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(100, 18, 118, 39, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(85, 33, 130, 73, ctx))
    p426 = p424
    if (((((((((p424) == 0) and 1 or 0)) ~= 0) and ((((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L2212
        end
    -- 220C
    v425 = M.level22_inf_sub_1FFB(1, (bp - 4), bp, 8719)
    -- 220F
    F.l1 = i16(1)
    p426 = F.l1
    -- 2212
    ::L2212::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(24, 48, 46, 127, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(16, 67, 56, 86, ctx))
    c42 = ((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(16, 97, 59, 115, ctx))
    p428 = p426
    if (((((((((p426) == 0) and 1 or 0)) ~= 0) and ((((((c42) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L2232
        end
    -- 222E
    v427 = M.level22_inf_sub_1D27((bp - 3), bp, 8752)
    -- 2230
    F.l1 = i16(1)
    p428 = F.l1
    -- 2232
    ::L2232::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(270, 7, 319, 52, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(251, 15, 286, 52, ctx))
    p430 = p428
    if (((((((((p428) == 0) and 1 or 0)) ~= 0) and ((((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L2250
        end
    -- 224A
    v429 = M.level22_inf_sub_1FFB(6, (bp - 4), bp, 8781)
    -- 224D
    F.l1 = i16(1)
    p430 = F.l1
    -- 2250
    ::L2250::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(221, 11, 268, 39, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(218, 19, 245, 45, ctx))
    p432 = p430
    if (((((((((p430) == 0) and 1 or 0)) ~= 0) and ((((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L226E
        end
    -- 2268
    v431 = M.level22_inf_sub_1FFB(5, (bp - 4), bp, 8811)
    -- 226B
    F.l1 = i16(1)
    p432 = F.l1
    -- 226E
    ::L226E::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(193, 10, 235, 35, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(189, 16, 214, 41, ctx))
    p434 = p432
    if (((((((((p432) == 0) and 1 or 0)) ~= 0) and ((((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L228C
        end
    -- 2286
    v433 = M.level22_inf_sub_1FFB(4, (bp - 4), bp, 8841)
    -- 2289
    F.l1 = i16(1)
    p434 = F.l1
    -- 228C
    ::L228C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(12, 16, 27, 30, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(34, 17, 51, 31, ctx))
    c42 = ((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(57, 17, 72, 30, ctx))
    c315 = ((((c42) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(77, 16, 94, 29, ctx))
    p436 = p434
    if (((((((((p434) == 0) and 1 or 0)) ~= 0) and ((((((c315) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L22B6
        end
    -- 22B0
    v435 = M.level22_inf_sub_1FFB(2, (bp - 4), bp, 8883)
    -- 22B3
    F.l1 = i16(1)
    p436 = F.l1
    -- 22B6
    ::L22B6::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(23, 42, 47, 57, ctx))
    c214 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(49, 37, 55, 58, ctx))
    c42 = ((((c214) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(61, 39, 67, 57, ctx))
    c315 = ((((c42) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(73, 31, 81, 56, ctx))
    p438 = p436
    if (((((((((p436) == 0) and 1 or 0)) ~= 0) and ((((((c315) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L22E0
        end
    -- 22DA
    v437 = M.level22_inf_sub_1FFB(3, (bp - 4), bp, 8925)
    -- 22DD
    F.l1 = i16(1)
    p438 = F.l1
    -- 22E0
    ::L22E0::
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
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
    { name = "level22_inf_main", kind = "main", index = -1, formals = 2, frame = 3 },
    { name = "level22_inf_sub_0013", kind = "subroutine", index = 19, formals = 4, frame = 3 },
    { name = "level22_inf_sub_003E", kind = "subroutine", index = 62, formals = 1, frame = 3 },
    { name = "level22_inf_sub_0058", kind = "subroutine", index = 88, formals = 1, frame = 3 },
    { name = "level22_inf_sub_0064", kind = "subroutine", index = 100, formals = 1, frame = 3 },
    { name = "level22_inf_sub_0070", kind = "subroutine", index = 112, formals = 3, frame = 3 },
    { name = "level22_inf_sub_00DC", kind = "subroutine", index = 220, formals = 5, frame = 3 },
    { name = "level22_inf_sub_0104", kind = "subroutine", index = 260, formals = 6, frame = 3 },
    { name = "level22_inf_sub_011D", kind = "subroutine", index = 285, formals = 4, frame = 3 },
    { name = "level22_inf_sub_012A", kind = "subroutine", index = 298, formals = 4, frame = 3 },
    { name = "level22_inf_sub_0141", kind = "subroutine", index = 321, formals = 4, frame = 3 },
    { name = "level22_inf_sub_0158", kind = "subroutine", index = 344, formals = 0, frame = 3 },
    { name = "level22_inf_sub_016E", kind = "subroutine", index = 366, formals = 4, frame = 3 },
    { name = "level22_inf_sub_0184", kind = "subroutine", index = 388, formals = 4, frame = 3 },
    { name = "level22_inf_sub_01A4", kind = "subroutine", index = 420, formals = 4, frame = 3 },
    { name = "level22_inf_sub_01B5", kind = "subroutine", index = 437, formals = 6, frame = 3 },
    { name = "level22_inf_sub_024A", kind = "subroutine", index = 586, formals = 7, frame = 3 },
    { name = "level22_inf_sub_02A8", kind = "subroutine", index = 680, formals = 5, frame = 3 },
    { name = "level22_inf_sub_02F4", kind = "subroutine", index = 756, formals = 6, frame = 3 },
    { name = "level22_inf_sub_03AA", kind = "subroutine", index = 938, formals = 5, frame = 3 },
    { name = "level22_inf_sub_03F8", kind = "subroutine", index = 1016, formals = 3, frame = 3 },
    { name = "level22_inf_sub_0428", kind = "subroutine", index = 1064, formals = 2, frame = 3 },
    { name = "level22_inf_sub_0446", kind = "subroutine", index = 1094, formals = 2, frame = 3 },
    { name = "level22_inf_sub_0463", kind = "subroutine", index = 1123, formals = 2, frame = 3 },
    { name = "level22_inf_sub_0571", kind = "subroutine", index = 1393, formals = 10, frame = 3 },
    { name = "level22_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level22_inf_f1028", kind = "function", index = 1028, formals = 0, frame = 3 },
    { name = "level22_inf_sub_0782", kind = "subroutine", index = 1922, formals = 8, frame = 3 },
    { name = "level22_inf_sub_0791", kind = "subroutine", index = 1937, formals = 0, frame = 3 },
    { name = "level22_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level22_inf_f1003", kind = "function", index = 1003, formals = 0, frame = 3 },
    { name = "level22_inf_f907", kind = "function", index = 907, formals = 0, frame = 3 },
    { name = "level22_inf_f913", kind = "function", index = 913, formals = 0, frame = 3 },
    { name = "level22_inf_f568", kind = "function", index = 568, formals = 0, frame = 3 },
    { name = "level22_inf_sub_0974", kind = "subroutine", index = 2420, formals = 1, frame = 3 },
    { name = "level22_inf_sub_0984", kind = "subroutine", index = 2436, formals = 1, frame = 3 },
    { name = "level22_inf_sub_099A", kind = "subroutine", index = 2458, formals = 2, frame = 3 },
    { name = "level22_inf_sub_09B2", kind = "subroutine", index = 2482, formals = 3, frame = 3 },
    { name = "level22_inf_sub_09D1", kind = "subroutine", index = 2513, formals = 0, frame = 3 },
    { name = "level22_inf_sub_0ACC", kind = "subroutine", index = 2764, formals = 0, frame = 3 },
    { name = "level22_inf_f408", kind = "function", index = 408, formals = 0, frame = 3 },
    { name = "level22_inf_f376", kind = "function", index = 376, formals = 0, frame = 3 },
    { name = "level22_inf_sub_0E0F", kind = "subroutine", index = 3599, formals = 0, frame = 3 },
    { name = "level22_inf_f657", kind = "function", index = 657, formals = 0, frame = 3 },
    { name = "level22_inf_f658", kind = "function", index = 658, formals = 0, frame = 3 },
    { name = "level22_inf_f554", kind = "function", index = 554, formals = 0, frame = 3 },
    { name = "level22_inf_f521", kind = "function", index = 521, formals = 0, frame = 3 },
    { name = "level22_inf_f425", kind = "function", index = 425, formals = 0, frame = 3 },
    { name = "level22_inf_f459", kind = "function", index = 459, formals = 0, frame = 3 },
    { name = "level22_inf_f396", kind = "function", index = 396, formals = 0, frame = 3 },
    { name = "level22_inf_f428", kind = "function", index = 428, formals = 0, frame = 3 },
    { name = "level22_inf_f556", kind = "function", index = 556, formals = 0, frame = 3 },
    { name = "level22_inf_f524", kind = "function", index = 524, formals = 0, frame = 3 },
    { name = "level22_inf_f303", kind = "function", index = 303, formals = 0, frame = 3 },
    { name = "level22_inf_f697", kind = "function", index = 697, formals = 0, frame = 3 },
    { name = "level22_inf_sub_11D6", kind = "subroutine", index = 4566, formals = 0, frame = 3 },
    { name = "level22_inf_f355", kind = "function", index = 355, formals = 0, frame = 3 },
    { name = "level22_inf_f387", kind = "function", index = 387, formals = 0, frame = 3 },
    { name = "level22_inf_sub_146F", kind = "subroutine", index = 5231, formals = 1, frame = 3 },
    { name = "level22_inf_sub_1517", kind = "subroutine", index = 5399, formals = 4, frame = 3 },
    { name = "level22_inf_sub_1562", kind = "subroutine", index = 5474, formals = 11, frame = 3 },
    { name = "level22_inf_f145", kind = "function", index = 145, formals = 0, frame = 3 },
    { name = "level22_inf_f113", kind = "function", index = 113, formals = 0, frame = 3 },
    { name = "level22_inf_f259", kind = "function", index = 259, formals = 0, frame = 3 },
    { name = "level22_inf_f232", kind = "function", index = 232, formals = 0, frame = 3 },
    { name = "level22_inf_f233", kind = "function", index = 233, formals = 0, frame = 3 },
    { name = "level22_inf_f137", kind = "function", index = 137, formals = 0, frame = 3 },
    { name = "level22_inf_f131", kind = "function", index = 131, formals = 0, frame = 3 },
    { name = "level22_inf_f516", kind = "function", index = 516, formals = 0, frame = 3 },
    { name = "level22_inf_f548", kind = "function", index = 548, formals = 0, frame = 3 },
    { name = "level22_inf_f167", kind = "function", index = 167, formals = 0, frame = 3 },
    { name = "level22_inf_f135", kind = "function", index = 135, formals = 0, frame = 3 },
    { name = "level22_inf_f643", kind = "function", index = 643, formals = 0, frame = 3 },
    { name = "level22_inf_f142", kind = "function", index = 142, formals = 0, frame = 3 },
    { name = "level22_inf_f241", kind = "function", index = 241, formals = 0, frame = 3 },
    { name = "level22_inf_f793", kind = "function", index = 793, formals = 0, frame = 3 },
    { name = "level22_inf_f59", kind = "function", index = 59, formals = 0, frame = 3 },
    { name = "level22_inf_f27", kind = "function", index = 27, formals = 0, frame = 3 },
    { name = "level22_inf_sub_1B4A", kind = "subroutine", index = 6986, formals = 2, frame = 3 },
    { name = "level22_inf_sub_1C73", kind = "subroutine", index = 7283, formals = 1, frame = 3 },
    { name = "level22_inf_sub_1D27", kind = "subroutine", index = 7463, formals = 0, frame = 3 },
    { name = "level22_inf_sub_1E62", kind = "subroutine", index = 7778, formals = 0, frame = 3 },
    { name = "level22_inf_sub_1F04", kind = "subroutine", index = 7940, formals = 0, frame = 3 },
    { name = "level22_inf_sub_1FFB", kind = "subroutine", index = 8187, formals = 1, frame = 3 },
    { name = "level22_inf_f151", kind = "function", index = 151, formals = 0, frame = 3 },
    { name = "level22_inf_f122", kind = "function", index = 122, formals = 0, frame = 3 },
    { name = "level22_inf_f152", kind = "function", index = 152, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "YOD1OPN",
    "YOD2OPN",
    "YID1OPN",
    "YID2OPN",
    "YVEL2",
    "YVEL1",
    "PORTCLIS",
    "SADIE",
    "SADIE.CPS",
    "DOR_SADY",
    "SADIE_E",
    "VICSMITH.CPS",
    "DOR_VCTR",
    "VICSMITH",
    "YVIC",
    "YFLETCH.CPS",
    "DOR_FLCH",
    "YFLETCH",
    "YFLETCH2",
    "GEREM",
    "GROUP1",
    "GROUP2",
    "DOR_CNCL",
    "COUNCIL.CPS",
    "GEREM1",
    "GEREM2",
    "GEREM3",
    "GROUP",
    "GEREM4",
    "COUNC4",
    "COUNC1",
    "COUNC2",
    "COUNC3",
    "FRANK_B",
    "CLIFNORM",
    "SAM",
    "BRUFRANK.CPS",
    "BRUFRANK",
    "BRUFRAN",
    "BRUNO.CPS",
    "FLAGON1",
    "BRUNORM",
    "FLAGON2",
    "BRUCLIFF",
    "BRUSAM",
    "DOR_BRNO",
    "BRUNO_E.CPS",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1028] = 65535,
    [1025] = 65535,
    [1003] = 65,
    [907] = 65,
    [913] = 65,
    [568] = 65,
    [408] = 65,
    [376] = 64,
    [657] = 65,
    [658] = 64,
    [554] = 65,
    [521] = 65,
    [425] = 65,
    [459] = 65,
    [396] = 64,
    [428] = 1024,
    [556] = 64,
    [524] = 1024,
    [303] = 65,
    [697] = 65,
    [355] = 65,
    [387] = 64,
    [145] = 65,
    [113] = 64,
    [259] = 65,
    [232] = 64,
    [233] = 65,
    [137] = 65,
    [131] = 65,
    [516] = 64,
    [548] = 65,
    [167] = 64,
    [135] = 65,
    [643] = 65,
    [142] = 65,
    [241] = 65,
    [793] = 65,
    [59] = 64,
    [27] = 131,
    [151] = 65,
    [122] = 3,
    [152] = 64,
}

return M
