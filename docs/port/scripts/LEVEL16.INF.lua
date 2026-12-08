-- Lands of Lore: the script LEVEL16.INF (the pack L16.PAK)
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
function M.level16_inf_main(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 0000
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L000D
        end
    -- 0007
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 11, -1, -1, ctx))
    -- 000D
    ::L000D::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0018
        end
    -- 0012
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 12, -1, -1, ctx))
    -- 0018
    ::L0018::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L0020
        end
    -- 001D
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 0020
    ::L0020::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0036
        end
    -- 0025
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L0031
        end
    -- 002D
    ctx = {}
    RET = i16(olol_runTimScript(a2, 0, ctx))
    -- 0031
    ::L0031::
    if ((a3) == 0) then
            goto L0035
        end
    -- 0034
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0035
    ::L0035::
            goto L0020
    -- 0036
    ::L0036::
    if ((a3) == 0) then
            goto L003A
        end
    -- 0039
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 003A
    ::L003A::
    return RET
end

-- the subroutine at 003B
function M.level16_inf_sub_003B(a1, a2, a3, a4, bp, sb, ra)
    local c1
    local ctx = {}
    -- 003B
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L004D
        end
    -- 0041
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 004D
    ::L004D::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L008C
        end
    -- 0052
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    if ((((((a2) ~= (16)) and 1 or 0))) == 0) then
            goto L006A
        end
    -- 005F
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_delay(90, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L008C
    -- 006A
    ::L006A::
    ctx = {}
    RET = i16(olol_getGlobalVar(4, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a4, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a3, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_crossFadeRegion(112, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    -- 008C
    ::L008C::
    return RET
end

-- the subroutine at 008D
function M.level16_inf_sub_008D(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 008D
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L009C
        end
    -- 0093
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 009C
    ::L009C::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00BB
        end
    -- 00A6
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
            goto L00D4
    -- 00BB
    ::L00BB::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L00CF
        end
    -- 00C0
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L00D4
    -- 00CF
    ::L00CF::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 00D4
    ::L00D4::
    return RET
end

-- the subroutine at 00D5
function M.level16_inf_sub_00D5(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 00D5
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a4, 1, 0, a3, 0, ctx))
    if ((((((a2) == (1)) and 1 or 0))) == 0) then
            goto L00F6
        end
    -- 00F2
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 00F6
    ::L00F6::
    if ((((((a2) == (2)) and 1 or 0))) == 0) then
            goto L00FF
        end
    -- 00FB
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    -- 00FF
    ::L00FF::
    return RET
end

-- the subroutine at 0127
function M.level16_inf_sub_0127(bp, sb, ra)
    local ctx = {}
    -- 0127
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    return RET
end

-- the subroutine at 012E
function M.level16_inf_sub_012E(a1, a2, bp, sb, ra)
    local v2
    local ctx = {}
    -- 012E
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a2, ctx))
    v2 = M.level16_inf_sub_0127((bp - 2), bp, 314)
    -- 013A
    return RET
end

-- the subroutine at 013B
function M.level16_inf_sub_013B(a1, a2, a3, bp, sb, ra)
    local F = M.frame(315)
    local p3
    local ctx = {}
    -- 013B
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0149
        end
    -- 0143
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 11, -1, -1, ctx))
    -- 0149
    ::L0149::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0154
        end
    -- 014E
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 12, -1, -1, ctx))
    -- 0154
    ::L0154::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L015C
        end
    -- 0159
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 015C
    ::L015C::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0171
        end
    -- 0161
    ::L0161::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L016E
        end
    -- 0166
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L016D
        end
    -- 016C
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 016D
    ::L016D::
            goto L0161
    -- 016E
    ::L016E::
    F.l1 = i16(R[7])
    p3 = F.l1
            goto L0183
    -- 0171
    ::L0171::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L017D
        end
    -- 017A
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 017D
    ::L017D::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p3 = F.l1
    -- 0183
    ::L0183::
    if ((a3) == 0) then
            goto L0187
        end
    -- 0186
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 0187
    ::L0187::
    RET = i16(p3)
    return RET
end

-- the subroutine at 018D
function M.level16_inf_sub_018D(a1, a2, a3, a4, a5, bp, sb, ra)
    local v4
    local ctx = {}
    -- 018D
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L019A
        end
    -- 0195
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 019A
    ::L019A::
    v4 = M.level16_inf_sub_013B(a1, a2, a3, (bp - 5), bp, 415)
    -- 019F
    RET = i16(v4)
    return RET
end

-- the subroutine at 01A4
function M.level16_inf_sub_01A4(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(420)
    local c6, v5
    local ctx = {}
    -- 01A4
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v5 = M.level16_inf_sub_018D(a4, a1, a5, a3, a6, (bp - 8), bp, 433)
    -- 01B1
    F.l1 = i16(v5)
    c6 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c6)
    return RET
end

-- the subroutine at 01BD
function M.level16_inf_sub_01BD(a1, a2, a3, a4, bp, sb, ra)
    local v7
    local ctx = {}
    -- 01BD
    v7 = M.level16_inf_sub_01A4(0, a1, a2, a3, 1, a4, (bp - 8), bp, 453)
    -- 01C5
    RET = i16(v7)
    return RET
end

-- the subroutine at 01CA
function M.level16_inf_sub_01CA(a1, a2, a3, a4, bp, sb, ra)
    local v8
    local ctx = {}
    -- 01CA
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v8 = M.level16_inf_sub_013B(a3, -1, 1, (bp - 5), bp, 470)
    -- 01D6
    RET = i16(v8)
    return RET
end

-- the subroutine at 01DB
function M.level16_inf_sub_01DB(a1, bp, sb, ra)
    local c9
    local ctx = {}
    -- 01DB
    ctx = {}
    RET = i16(olol_setGameFlag(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(220, ctx))
    c9 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(221, ctx))
    if ((((((c9) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L01F6
        end
    -- 01F0
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 13, ctx))
            goto L0200
    -- 01F6
    ::L01F6::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 14, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(359, 1, ctx))
    -- 0200
    ::L0200::
    return RET
end

-- the subroutine at 0201
function M.level16_inf_sub_0201(bp, sb, ra)
    local c10
    local ctx = {}
    -- 0201
    ctx = {}
    RET = i16(olol_testGameFlag(219, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L026F
        end
    -- 020A
    ctx = {}
    RET = i16(olol_getWallType(0, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0225
        end
    -- 0215
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0224
        end
    -- 021F
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 265, ctx))
    -- 0224
    ::L0224::
            goto L025E
    -- 0225
    ::L0225::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L023A
        end
    -- 022A
    ctx = {}
    RET = i16(olol_makeItem(10, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0239
        end
    -- 0234
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(-1, 265, ctx))
    -- 0239
    ::L0239::
            goto L025E
    -- 023A
    ::L023A::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L024F
        end
    -- 023F
    ctx = {}
    RET = i16(olol_makeItem(10, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L024E
        end
    -- 0249
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(70, 265, ctx))
    -- 024E
    ::L024E::
            goto L025E
    -- 024F
    ::L024F::
    ctx = {}
    RET = i16(olol_makeItem(1, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L025E
        end
    -- 0259
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 265, ctx))
    -- 025E
    ::L025E::
    if ((R[7]) == 0) then
            goto L026F
        end
    -- 0261
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 265, 128, 128, 8, 3, -1, -1, ctx))
    -- 026F
    ::L026F::
    ctx = {}
    RET = i16(olol_getWallType(0, 0, ctx))
    c10 = i16((i16((RET) + (1))) & (3))
    ctx = {}
    RET = i16(olol_setWallType(0, 0, i16((i16((RET) + (1))) & (3)), ctx))
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level16_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 027E
    ctx = {}
    RET = i16(olol_setMusicTrack(273, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((5) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setWallType(0, 3, 0, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level16_inf_f1025(bp, sb, ra)
    local ctx = {}
    -- 028F
    ctx = {}
    RET = i16(olol_testGameFlag(223, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L02B5
        end
    -- 0298
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L02B5
        end
    -- 02A2
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 419, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 419, 128, 128, 8, 1, -1, -1, ctx))
    -- 02B5
    ::L02B5::
    return RET
end

-- the function 293: the mask of the trigger 0x0083
function M.level16_inf_f293(bp, sb, ra)
    local v11
    local ctx = {}
    -- 02B7
    v11 = M.level16_inf_sub_008D(293, 292, 1, 15, 329, (bp - 7), bp, 705)
    -- 02C1
    return RET
end

-- the function 260: the mask of the trigger 0x0040
function M.level16_inf_f260(bp, sb, ra)
    local ctx = {}
    -- 02C4
    ctx = {}
    RET = i16(olol_getWallType(259, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L02DA
        end
    -- 02CE
    ctx = {}
    RET = i16(olol_setDoorState(259, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(259, -1, 0, ctx))
            goto L02E5
    -- 02DA
    ::L02DA::
    ctx = {}
    RET = i16(olol_setDoorState(259, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(259, -1, 44, ctx))
    -- 02E5
    ::L02E5::
    return RET
end

-- the function 259: the mask of the trigger 0x0083
function M.level16_inf_f259(bp, sb, ra)
    local v12
    local ctx = {}
    -- 02E7
    ctx = {}
    RET = i16(olol_getWallType(259, 0, ctx))
    if ((((((RET) == (44)) and 1 or 0))) == 0) then
            goto L02FA
        end
    -- 02F1
    v12 = M.level16_inf_sub_003B(259, 16, 262, 1, (bp - 6), bp, 761)
    -- 02F9
    -- 02FA
    ::L02FA::
    return RET
end

-- the function 261: the mask of the trigger 0x0040
function M.level16_inf_f261(bp, sb, ra)
    local c10
    local ctx = {}
    -- 02FC
    ctx = {}
    RET = i16(olol_testGameFlag(219, ctx))
    c10 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_setGameFlag(219, ((((RET) == (0)) and 1 or 0)), ctx))
    return RET
end

-- the function 263: the mask of the trigger 0x0002
function M.level16_inf_f263(bp, sb, ra)
    local v13
    local ctx = {}
    -- 0309
    v13 = M.level16_inf_sub_0201((bp - 2), bp, 779)
    -- 030B
    return RET
end

-- the function 264: the mask of the trigger 0x0002
function M.level16_inf_f264(bp, sb, ra)
    local v14
    local ctx = {}
    -- 030D
    v14 = M.level16_inf_sub_0201((bp - 2), bp, 783)
    -- 030F
    return RET
end

-- the function 266: the mask of the trigger 0x0040
function M.level16_inf_f266(bp, sb, ra)
    local ctx = {}
    -- 0311
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 21, ctx))
    return RET
end

-- the function 201: the mask of the trigger 0x0040
function M.level16_inf_f201(bp, sb, ra)
    local ctx = {}
    -- 0318
    return RET
end

-- the function 170: the mask of the trigger 0x0012
function M.level16_inf_f170(bp, sb, ra)
    local F = M.frame(794)
    local p15, p16, p17, p18
    local ctx = {}
    -- 031A
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_getWallType(0, 3, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0328
        end
    -- 0326
    do
        return RET
    end
    -- 0328
    ::L0328::
    ctx = {}
    RET = i16(olol_setWallType(0, 3, 1, ctx))
    ctx = {}
    RET = i16(olol_getWallType(201, 1, ctx))
    p15 = F.l1
    if ((((((RET) == (31)) and 1 or 0))) == 0) then
            goto L033D
        end
    -- 0337
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    F.l1 = i16(1)
    p15 = F.l1
    -- 033D
    ::L033D::
    ctx = {}
    RET = i16(olol_getWallType(137, 2, ctx))
    p16 = p15
    if ((((((RET) == (31)) and 1 or 0))) == 0) then
            goto L0351
        end
    -- 0347
    if (((((p15) == 0) and 1 or 0)) == 0) then
            goto L034C
        end
    -- 034B
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    -- 034C
    ::L034C::
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    F.l1 = i16(1)
    p16 = F.l1
    -- 0351
    ::L0351::
    ctx = {}
    RET = i16(olol_getWallType(139, 3, ctx))
    p17 = p16
    if ((((((RET) == (31)) and 1 or 0))) == 0) then
            goto L0365
        end
    -- 035B
    if (((((p16) == 0) and 1 or 0)) == 0) then
            goto L0360
        end
    -- 035F
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    -- 0360
    ::L0360::
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    F.l1 = i16(1)
    p17 = F.l1
    -- 0365
    ::L0365::
    ctx = {}
    RET = i16(olol_getWallType(203, 0, ctx))
    p18 = p17
    if ((((((RET) == (31)) and 1 or 0))) == 0) then
            goto L0379
        end
    -- 036F
    if (((((p17) == 0) and 1 or 0)) == 0) then
            goto L0374
        end
    -- 0373
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    -- 0374
    ::L0374::
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    F.l1 = i16(1)
    p18 = F.l1
    -- 0379
    ::L0379::
    ctx = {}
    RET = i16(olol_setWallType(0, 3, 0, ctx))
    return RET
end

-- the function 137: the mask of the trigger 0x0040
function M.level16_inf_f137(bp, sb, ra)
    local ctx = {}
    -- 0381
    return RET
end

-- the function 139: the mask of the trigger 0x0040
function M.level16_inf_f139(bp, sb, ra)
    local ctx = {}
    -- 0383
    return RET
end

-- the function 203: the mask of the trigger 0x0040
function M.level16_inf_f203(bp, sb, ra)
    local ctx = {}
    -- 0385
    return RET
end

-- the function 198: the mask of the trigger 0x0002
function M.level16_inf_f198(bp, sb, ra)
    local ctx = {}
    -- 0387
    ctx = {}
    RET = i16(olol_testGameFlag(228, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L039F
        end
    -- 0390
    ctx = {}
    RET = i16(olol_playSoundEffect(134, ctx))
    ctx = {}
    RET = i16(olol_setWallType(196, -1, 79, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(228, 1, ctx))
    -- 039F
    ::L039F::
    return RET
end

-- the function 196: the mask of the trigger 0x0040
function M.level16_inf_f196(bp, sb, ra)
    local ctx = {}
    -- 03A1
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 18, ctx))
    return RET
end

-- the function 197: the mask of the trigger 0x0400
function M.level16_inf_f197(bp, sb, ra)
    local F = M.frame(936)
    local c10, c20, c21, p19, p22, p23
    local ctx = {}
    -- 03A8
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c10 = ((((RET) == (3)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(196, 0, ctx))
    p22 = (F.l1 or 0)
    p23 = (F.l2 or 0)
    if ((((((c10) ~= 0) and ((((((RET) == (79)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0408
        end
    -- 03B8
    R[7] = i16(R[2])
    p22 = (F.l1 or 0)
    p23 = (F.l2 or 0)
    if ((R[7]) == 0) then
            goto L0408
        end
    -- 03BD
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    R[7] = i16(RET)
    p22 = (F.l1 or 0)
    p23 = (F.l2 or 0)
    if ((((((R[7]) == (28)) and 1 or 0))) == 0) then
            goto L0408
        end
    -- 03C8
    ctx = {}
    RET = i16(olol_playSoundEffect(135, ctx))
    ctx = {}
    RET = i16(olol_getWallType(0, 2, ctx))
    R[7] = i16(RET)
    if ((((((((((R[7]) == (0)) and 1 or 0))) ~= 0) or ((((((R[7]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03DE
        end
    -- 03DB
    F.l1 = i16(64)
    p19 = F.l1
            goto L03E1
    -- 03DE
    ::L03DE::
    F.l1 = i16(192)
    p19 = F.l1
    -- 03E1
    ::L03E1::
    ctx = {}
    RET = i16(olol_makeItem(99, 0, 0, ctx))
    F.l2 = i16(RET)
    c20 = F.l2
    c21 = F.l2
    ctx = {}
    RET = i16(olol_placeMoveLevelItem(F.l2, 16, 197, 64, p19, 0, ctx))
    if ((((((2) > (R[7])) and 1 or 0))) == 0) then
            goto L03FE
        end
    -- 03F6
    ctx = {}
    RET = i16(olol_setWallType(0, 2, i16((R[7]) + (1)), ctx))
    p22 = p19
    p23 = c21
            goto L0408
    -- 03FE
    ::L03FE::
    ctx = {}
    RET = i16(olol_playSoundEffect(134, ctx))
    ctx = {}
    RET = i16(olol_setWallType(196, -1, 0, ctx))
    p22 = p19
    p23 = c21
    -- 0408
    ::L0408::
    return RET
end

-- the function 135: the mask of the trigger 0x0040
function M.level16_inf_f135(bp, sb, ra)
    local ctx = {}
    -- 040B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 18, ctx))
    return RET
end

-- the function 136: the mask of the trigger 0x0400
function M.level16_inf_f136(bp, sb, ra)
    local F = M.frame(1042)
    local c10, c20, c21, p24, p25, p26
    local ctx = {}
    -- 0412
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c10 = ((((RET) == (3)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(135, 0, ctx))
    p25 = (F.l1 or 0)
    p26 = (F.l2 or 0)
    if ((((((c10) ~= 0) and ((((((RET) ~= (62)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0472
        end
    -- 0422
    R[7] = i16(R[2])
    p25 = (F.l1 or 0)
    p26 = (F.l2 or 0)
    if ((R[7]) == 0) then
            goto L0472
        end
    -- 0427
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    R[7] = i16(RET)
    p25 = (F.l1 or 0)
    p26 = (F.l2 or 0)
    if ((((((R[7]) == (28)) and 1 or 0))) == 0) then
            goto L0472
        end
    -- 0432
    ctx = {}
    RET = i16(olol_playSoundEffect(135, ctx))
    ctx = {}
    RET = i16(olol_getWallType(0, 1, ctx))
    R[7] = i16(RET)
    if ((((((((((R[7]) == (1)) and 1 or 0))) ~= 0) or ((((((R[7]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0448
        end
    -- 0445
    F.l1 = i16(64)
    p24 = F.l1
            goto L044B
    -- 0448
    ::L0448::
    F.l1 = i16(192)
    p24 = F.l1
    -- 044B
    ::L044B::
    ctx = {}
    RET = i16(olol_makeItem(99, 0, 0, ctx))
    F.l2 = i16(RET)
    c20 = F.l2
    c21 = F.l2
    ctx = {}
    RET = i16(olol_placeMoveLevelItem(F.l2, 16, 136, 64, p24, 0, ctx))
    if ((((((2) > (R[7])) and 1 or 0))) == 0) then
            goto L0468
        end
    -- 0460
    ctx = {}
    RET = i16(olol_setWallType(0, 1, i16((R[7]) + (1)), ctx))
    p25 = p24
    p26 = c21
            goto L0472
    -- 0468
    ::L0468::
    ctx = {}
    RET = i16(olol_playSoundEffect(134, ctx))
    ctx = {}
    RET = i16(olol_setWallType(135, -1, 0, ctx))
    p25 = p24
    p26 = c21
    -- 0472
    ::L0472::
    return RET
end

-- the function 64: the mask of the trigger 0x0040
function M.level16_inf_f64(bp, sb, ra)
    local v27
    local ctx = {}
    -- 0475
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L04F3
        end
    -- 047B
    ctx = {}
    RET = i16(olol_testGameFlag(226, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L04DE
        end
    -- 0484
    ctx = {}
    RET = i16(olol_setGameFlag(226, 1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(316, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(0, 0, i16((112) + (38)), 51, 2, i16((i16((4) | (8))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 8, 4, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 9, 18, 4, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 1, 0, 1, 1, 0, ctx))
    v27 = M.level16_inf_sub_01BD(1, 0, 2, 0, (bp - 6), bp, 1205)
    -- 04B5
    ctx = {}
    RET = i16(olol_playMusicTrack(317, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 12, 11, 1, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 8, 7, 1, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 2, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(273, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_delay(60, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(273, ctx))
    do
        return RET
    end
    -- 04DE
    ::L04DE::
    ctx = {}
    RET = i16(olol_testGameFlag(227, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L04F3
        end
    -- 04E7
    ctx = {}
    RET = i16(olol_createHandItem(210, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(227, 1, ctx))
    do
        return RET
    end
    -- 04F3
    ::L04F3::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 1, ctx))
    return RET
end

-- the function 145: the mask of the trigger 0x0040
function M.level16_inf_f145(bp, sb, ra)
    local ctx = {}
    -- 04FA
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L052A
        end
    -- 0500
    ctx = {}
    RET = i16(olol_testGameFlag(224, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0515
        end
    -- 0509
    ctx = {}
    RET = i16(olol_createHandItem(258, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(224, 1, ctx))
    do
        return RET
    end
    -- 0515
    ::L0515::
    ctx = {}
    RET = i16(olol_testGameFlag(225, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L052A
        end
    -- 051E
    ctx = {}
    RET = i16(olol_createHandItem(253, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(225, 1, ctx))
    do
        return RET
    end
    -- 052A
    ::L052A::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 2, ctx))
    return RET
end

-- the function 236: the mask of the trigger 0x0040
function M.level16_inf_f236(bp, sb, ra)
    local ctx = {}
    -- 0531
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getWallType(205, 3, ctx))
    if ((((((((((R[7]) == (0)) and 1 or 0))) ~= 0) or ((((((RET) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0548
        end
    -- 0542
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 19, ctx))
            goto L0579
    -- 0548
    ::L0548::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (245)) and 1 or 0))) == 0) then
            goto L055D
        end
    -- 0552
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    do
        return RET
    end
    -- 055D
    ::L055D::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (176)) and 1 or 0))) == 0) then
            goto L0571
        end
    -- 0567
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(205, 1, ctx))
            goto L0579
    -- 0571
    ::L0571::
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 20, ctx))
    -- 0579
    ::L0579::
    return RET
end

-- the function 207: the mask of the trigger 0x0083
function M.level16_inf_f207(bp, sb, ra)
    local c10, v28
    local ctx = {}
    -- 057B
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c10 = RET
    v28 = M.level16_inf_sub_003B(207, 16, 206, c10, (bp - 6), bp, 1412)
    -- 0584
    return RET
end

-- the function 141: the mask of the trigger 0x0083
function M.level16_inf_f141(bp, sb, ra)
    local c10, v29
    local ctx = {}
    -- 0587
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c10 = RET
    v29 = M.level16_inf_sub_003B(141, 16, 292, c10, (bp - 6), bp, 1424)
    -- 0590
    return RET
end

-- the function 174: the mask of the trigger 0x0083
function M.level16_inf_f174(bp, sb, ra)
    local v30
    local ctx = {}
    -- 0593
    v30 = M.level16_inf_sub_003B(174, 12, 246, 1, (bp - 6), bp, 1435)
    -- 059B
    return RET
end

-- the function 238: the mask of the trigger 0x0083
function M.level16_inf_f238(bp, sb, ra)
    local c10, v31
    local ctx = {}
    -- 059E
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c10 = RET
    v31 = M.level16_inf_sub_003B(238, 14, 332, c10, (bp - 6), bp, 1447)
    -- 05A7
    return RET
end

-- the function 295: the mask of the trigger 0x0040
function M.level16_inf_f295(bp, sb, ra)
    local ctx = {}
    -- 05AA
    ctx = {}
    RET = i16(olol_setWallType(295, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    return RET
end

-- the function 358: the mask of the trigger 0x0040
function M.level16_inf_f358(bp, sb, ra)
    local v32
    local ctx = {}
    -- 05B5
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_testGameFlag(220, ctx))
    if ((((((((((R[7]) == (0)) and 1 or 0))) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L05CB
        end
    -- 05C5
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 19, ctx))
            goto L05FC
    -- 05CB
    ::L05CB::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (245)) and 1 or 0))) == 0) then
            goto L05E0
        end
    -- 05D5
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    do
        return RET
    end
    -- 05E0
    ::L05E0::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (209)) and 1 or 0))) == 0) then
            goto L05F4
        end
    -- 05EA
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    v32 = M.level16_inf_sub_01DB(220, (bp - 3), bp, 1522)
    -- 05F2
            goto L05FC
    -- 05F4
    ::L05F4::
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 20, ctx))
    -- 05FC
    ::L05FC::
    return RET
end

-- the function 360: the mask of the trigger 0x0040
function M.level16_inf_f360(bp, sb, ra)
    local v33
    local ctx = {}
    -- 05FE
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_testGameFlag(221, ctx))
    if ((((((((((R[7]) == (0)) and 1 or 0))) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0614
        end
    -- 060E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 19, ctx))
            goto L0644
    -- 0614
    ::L0614::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (245)) and 1 or 0))) == 0) then
            goto L0628
        end
    -- 061E
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    do
        return RET
    end
    -- 0628
    ::L0628::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (210)) and 1 or 0))) == 0) then
            goto L063C
        end
    -- 0632
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    v33 = M.level16_inf_sub_01DB(221, (bp - 3), bp, 1594)
    -- 063A
            goto L0644
    -- 063C
    ::L063C::
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 20, ctx))
    -- 0644
    ::L0644::
    return RET
end

-- the subroutine at 0645
function M.level16_inf_sub_0645(bp, sb, ra)
    local ctx = {}
    -- 0645
    ctx = {}
    RET = i16(olol_testGameFlag(231, ctx))
    if ((RET) == 0) then
            goto L065A
        end
    -- 064C
    ctx = {}
    RET = i16(olol_copyRegion(0, 160, i16((112) + (128)), 40, 32, 32, 2, 0, ctx))
    -- 065A
    ::L065A::
    return RET
end

-- the function 549: the mask of the trigger 0x4001
function M.level16_inf_f549(bp, sb, ra)
    local v34, v35, v36, v37, v38, v39, v40
    local ctx = {}
    -- 065C
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0663
        end
    -- 0662
    do
        return RET
    end
    -- 0663
    ::L0663::
    ctx = {}
    RET = i16(olol_testGameFlag(230, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0717
        end
    -- 066C
    v34 = M.level16_inf_sub_00D5(2, 2, 1, 1, (bp - 6), bp, 1650)
    -- 0672
    ctx = {}
    RET = i16(olol_initAnimStruct(3, 1, 112, 16, 5, i16((i16((4) | (32))) | (8)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(4, 2, i16((112) + (152)), 0, 5, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(5, 3, i16((112) + (128)), 40, 2, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 1, 15, 17, 0, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 2, 43, 45, 0, 2, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 9, 3, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 7, 9, 1, ctx))
    v35 = M.level16_inf_sub_01BD(6, 3, 1, 0, (bp - 6), bp, 1748)
    -- 06D4
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 1, ctx))
    v36 = M.level16_inf_sub_01CA(0, 4, 1, 0, (bp - 6), bp, 1759)
    -- 06DF
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    v37 = M.level16_inf_sub_01BD(7, 5, 1, 0, (bp - 6), bp, 1769)
    -- 06E9
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 36, 42, 4, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 2, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(128, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(3, 1, 13, 4, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 42, 35, 4, ctx))
    v38 = M.level16_inf_sub_01BD(8, 6, 2, 0, (bp - 6), bp, 1805)
    -- 070D
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 1, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
            goto L0725
    -- 0717
    ::L0717::
    v39 = M.level16_inf_sub_00D5(9, 2, 1, 0, (bp - 6), bp, 1821)
    -- 071D
    v40 = M.level16_inf_sub_0645((bp - 2), bp, 1824)
    -- 0720
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0725
    ::L0725::
    return RET
end

-- the function 517: the mask of the trigger 0x0040
function M.level16_inf_f517(bp, sb, ra)
    local c10, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53
    local ctx = {}
    -- 0727
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L0896
        end
    -- 072B
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(230, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L073A
        end
    -- 0739
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    -- 073A
    ::L073A::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0780
        end
    -- 0747
    ctx = {}
    RET = i16(olol_testGameFlag(230, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0779
        end
    -- 0750
    ctx = {}
    RET = i16(olol_testGameFlag(78, ctx))
    if ((RET) == 0) then
            goto L0763
        end
    -- 0756
    ctx = {}
    RET = i16(olol_createLevelItem(264, 0, 0, 16, 611, 64, 192, 0, ctx))
    -- 0763
    ::L0763::
    ctx = {}
    RET = i16(olol_setGameFlag(230, 1, ctx))
    v41 = M.level16_inf_sub_01CA(0, 10, 2, 0, (bp - 6), bp, 1902)
    -- 076E
    v42 = M.level16_inf_sub_012E(549, 3, (bp - 4), bp, 1908)
    -- 0774
    ctx = {}
    RET = i16(olol_addRemoveCharacter(6, ctx))
            goto L077F
    -- 0779
    ::L0779::
    v43 = M.level16_inf_sub_012E(549, 3, (bp - 4), bp, 1918)
    -- 077E
    -- 077F
    ::L077F::
    do
        return RET
    end
    -- 0780
    ::L0780::
    ctx = {}
    RET = i16(olol_testGameFlag(230, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L07E5
        end
    -- 0789
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(165, 33, 215, 63, ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(178, 20, 199, 34, ctx))
    if ((((((c10) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L07E5
        end
    -- 079E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (241)) and 1 or 0))) == 0) then
            goto L07D7
        end
    -- 07AB
    v44 = M.level16_inf_sub_01CA(3, 7, 1, 0, (bp - 6), bp, 1969)
    -- 07B1
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(315, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L07CB
        end
    -- 07BE
    ctx = {}
    RET = i16(olol_setGameFlag(315, 1, ctx))
    v45 = M.level16_inf_sub_01BD(7, 8, 2, 0, (bp - 6), bp, 1993)
    -- 07C9
            goto L07D2
    -- 07CB
    ::L07CB::
    v46 = M.level16_inf_sub_01BD(8, 9, 2, 0, (bp - 6), bp, 2001)
    -- 07D1
    -- 07D2
    ::L07D2::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 1, ctx))
            goto L07E5
    -- 07D7
    ::L07D7::
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    v47 = M.level16_inf_sub_01BD(7, 29, 2, 0, (bp - 6), bp, 2016)
    -- 07E0
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 1, ctx))
    -- 07E5
    ::L07E5::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(248, 56, 264, 64, ctx))
    if ((RET) == 0) then
            goto L080D
        end
    -- 07F0
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_testGameFlag(231, ctx))
    if ((((((((((R[7]) == (0)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L080D
        end
    -- 0800
    ctx = {}
    RET = i16(olol_setGameFlag(231, 1, ctx))
    v48 = M.level16_inf_sub_0645((bp - 2), bp, 2055)
    -- 0807
    ctx = {}
    RET = i16(olol_createHandItem(200, 0, 0, ctx))
    -- 080D
    ::L080D::
    ctx = {}
    RET = i16(olol_testGameFlag(230, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0892
        end
    -- 0816
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 34, 140, 75, ctx))
    if ((RET) == 0) then
            goto L082E
        end
    -- 0820
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    v49 = M.level16_inf_sub_01BD(7, 24, 2, 0, (bp - 6), bp, 2089)
    -- 0829
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 1, ctx))
    -- 082E
    ::L082E::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(265, 77, 285, 105, ctx))
    if ((RET) == 0) then
            goto L0847
        end
    -- 0839
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    v50 = M.level16_inf_sub_01BD(7, 28, 2, 0, (bp - 6), bp, 2114)
    -- 0842
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 1, ctx))
    -- 0847
    ::L0847::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(144, 69, 247, 115, ctx))
    if ((RET) == 0) then
            goto L0860
        end
    -- 0852
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    v51 = M.level16_inf_sub_01BD(7, 25, 2, 0, (bp - 6), bp, 2139)
    -- 085B
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 1, ctx))
    -- 0860
    ::L0860::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(142, 35, 154, 65, ctx))
    if ((RET) == 0) then
            goto L0879
        end
    -- 086B
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    v52 = M.level16_inf_sub_01BD(7, 26, 2, 0, (bp - 6), bp, 2164)
    -- 0874
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 1, ctx))
    -- 0879
    ::L0879::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(262, 1, 285, 29, ctx))
    if ((RET) == 0) then
            goto L0892
        end
    -- 0884
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    v53 = M.level16_inf_sub_01BD(7, 27, 2, 0, (bp - 6), bp, 2189)
    -- 088D
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 1, ctx))
    -- 0892
    ::L0892::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0896
    ::L0896::
    return RET
end

-- the function 422: the mask of the trigger 0x0002
function M.level16_inf_f422(bp, sb, ra)
    local ctx = {}
    -- 0898
    ctx = {}
    RET = i16(olol_testGameFlag(223, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L08A6
        end
    -- 08A1
    ctx = {}
    RET = i16(olol_setGameFlag(223, 1, ctx))
    -- 08A6
    ::L08A6::
    return RET
end

-- the function 418: the mask of the trigger 0x0040
function M.level16_inf_f418(bp, sb, ra)
    local ctx = {}
    -- 08A8
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 21, ctx))
    return RET
end

-- the function 419: the mask of the trigger 0x0012
function M.level16_inf_f419(bp, sb, ra)
    local ctx = {}
    -- 08AF
    ctx = {}
    RET = i16(olol_getWallType(0, 3, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L08B9
        end
    -- 08B8
    do
        return RET
    end
    -- 08B9
    ::L08B9::
    ctx = {}
    RET = i16(olol_setWallType(0, 3, 1, ctx))
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_setWallType(0, 3, 0, ctx))
    return RET
end

-- the function 547: the mask of the trigger 0x0012
function M.level16_inf_f547(bp, sb, ra)
    local c10, c54, v55
    local ctx = {}
    -- 08CC
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(6, ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_getWallType(579, 0, ctx))
    c54 = ((((c10) ~= 0) and ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(579, 0, ctx))
    if ((((((c54) ~= 0) and ((((((RET) ~= (42)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L092C
        end
    -- 08E4
    ctx = {}
    RET = i16(olol_testGameFlag(551, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0906
        end
    -- 08ED
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(6, 1, 22, ctx))
    v55 = M.level16_inf_main(1, -1, 1, (bp - 5), bp, 2300)
    -- 08FC
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(551, 1, ctx))
    -- 0906
    ::L0906::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L092C
        end
    -- 090C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(6, 0, 23, ctx))
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    RET = i16(olol_setWallType(579, 0, 42, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_crossFadeRegion(112, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    -- 092C
    ::L092C::
    return RET
end

-- the function 579: the mask of the trigger 0x0040
function M.level16_inf_f579(bp, sb, ra)
    local ctx = {}
    -- 092E
    ctx = {}
    RET = i16(olol_setWallType(579, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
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
    { name = "level16_inf_main", kind = "main", index = -1, formals = 3, frame = 3 },
    { name = "level16_inf_sub_003B", kind = "subroutine", index = 59, formals = 4, frame = 3 },
    { name = "level16_inf_sub_008D", kind = "subroutine", index = 141, formals = 5, frame = 3 },
    { name = "level16_inf_sub_00D5", kind = "subroutine", index = 213, formals = 4, frame = 3 },
    { name = "level16_inf_sub_0127", kind = "subroutine", index = 295, formals = 0, frame = 3 },
    { name = "level16_inf_sub_012E", kind = "subroutine", index = 302, formals = 2, frame = 3 },
    { name = "level16_inf_sub_013B", kind = "subroutine", index = 315, formals = 3, frame = 3 },
    { name = "level16_inf_sub_018D", kind = "subroutine", index = 397, formals = 5, frame = 3 },
    { name = "level16_inf_sub_01A4", kind = "subroutine", index = 420, formals = 6, frame = 3 },
    { name = "level16_inf_sub_01BD", kind = "subroutine", index = 445, formals = 4, frame = 3 },
    { name = "level16_inf_sub_01CA", kind = "subroutine", index = 458, formals = 4, frame = 3 },
    { name = "level16_inf_sub_01DB", kind = "subroutine", index = 475, formals = 1, frame = 3 },
    { name = "level16_inf_sub_0201", kind = "subroutine", index = 513, formals = 0, frame = 3 },
    { name = "level16_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level16_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level16_inf_f293", kind = "function", index = 293, formals = 0, frame = 3 },
    { name = "level16_inf_f260", kind = "function", index = 260, formals = 0, frame = 3 },
    { name = "level16_inf_f259", kind = "function", index = 259, formals = 0, frame = 3 },
    { name = "level16_inf_f261", kind = "function", index = 261, formals = 0, frame = 3 },
    { name = "level16_inf_f263", kind = "function", index = 263, formals = 0, frame = 3 },
    { name = "level16_inf_f264", kind = "function", index = 264, formals = 0, frame = 3 },
    { name = "level16_inf_f266", kind = "function", index = 266, formals = 0, frame = 3 },
    { name = "level16_inf_f201", kind = "function", index = 201, formals = 0, frame = 3 },
    { name = "level16_inf_f170", kind = "function", index = 170, formals = 0, frame = 3 },
    { name = "level16_inf_f137", kind = "function", index = 137, formals = 0, frame = 3 },
    { name = "level16_inf_f139", kind = "function", index = 139, formals = 0, frame = 3 },
    { name = "level16_inf_f203", kind = "function", index = 203, formals = 0, frame = 3 },
    { name = "level16_inf_f198", kind = "function", index = 198, formals = 0, frame = 3 },
    { name = "level16_inf_f196", kind = "function", index = 196, formals = 0, frame = 3 },
    { name = "level16_inf_f197", kind = "function", index = 197, formals = 0, frame = 3 },
    { name = "level16_inf_f135", kind = "function", index = 135, formals = 0, frame = 3 },
    { name = "level16_inf_f136", kind = "function", index = 136, formals = 0, frame = 3 },
    { name = "level16_inf_f64", kind = "function", index = 64, formals = 0, frame = 3 },
    { name = "level16_inf_f145", kind = "function", index = 145, formals = 0, frame = 3 },
    { name = "level16_inf_f236", kind = "function", index = 236, formals = 0, frame = 3 },
    { name = "level16_inf_f207", kind = "function", index = 207, formals = 0, frame = 3 },
    { name = "level16_inf_f141", kind = "function", index = 141, formals = 0, frame = 3 },
    { name = "level16_inf_f174", kind = "function", index = 174, formals = 0, frame = 3 },
    { name = "level16_inf_f238", kind = "function", index = 238, formals = 0, frame = 3 },
    { name = "level16_inf_f295", kind = "function", index = 295, formals = 0, frame = 3 },
    { name = "level16_inf_f358", kind = "function", index = 358, formals = 0, frame = 3 },
    { name = "level16_inf_f360", kind = "function", index = 360, formals = 0, frame = 3 },
    { name = "level16_inf_sub_0645", kind = "subroutine", index = 1605, formals = 0, frame = 3 },
    { name = "level16_inf_f549", kind = "function", index = 549, formals = 0, frame = 3 },
    { name = "level16_inf_f517", kind = "function", index = 517, formals = 0, frame = 3 },
    { name = "level16_inf_f422", kind = "function", index = 422, formals = 0, frame = 3 },
    { name = "level16_inf_f418", kind = "function", index = 418, formals = 0, frame = 3 },
    { name = "level16_inf_f419", kind = "function", index = 419, formals = 0, frame = 3 },
    { name = "level16_inf_f547", kind = "function", index = 547, formals = 0, frame = 3 },
    { name = "level16_inf_f579", kind = "function", index = 579, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "BONESUP",
    "ORIN",
    "PAULSON.CPS",
    "PAULSON1",
    "PAULSON2",
    "PAULSON3",
    "PAULSNA",
    "PAULSNB",
    "PAULSNC",
    "XPAULSON.CPS",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [293] = 131,
    [260] = 64,
    [259] = 131,
    [261] = 64,
    [263] = 2,
    [264] = 2,
    [266] = 64,
    [201] = 64,
    [170] = 18,
    [137] = 64,
    [139] = 64,
    [203] = 64,
    [198] = 2,
    [196] = 64,
    [197] = 1024,
    [135] = 64,
    [136] = 1024,
    [64] = 64,
    [145] = 64,
    [236] = 64,
    [207] = 131,
    [141] = 131,
    [174] = 131,
    [238] = 131,
    [295] = 64,
    [358] = 64,
    [360] = 64,
    [549] = 16385,
    [517] = 64,
    [422] = 2,
    [418] = 64,
    [419] = 18,
    [547] = 18,
    [579] = 64,
}

return M
