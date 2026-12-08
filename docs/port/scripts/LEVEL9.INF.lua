-- Lands of Lore: the script LEVEL9.INF (the pack L09.PAK)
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
function M.level9_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    return RET
end

-- the subroutine at 0024
function M.level9_inf_sub_0024(a1, bp, sb, ra)
    local ctx = {}
    -- 0024
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, a1, ctx))
    return RET
end

-- the subroutine at 002A
function M.level9_inf_sub_002A(a1, a2, bp, sb, ra)
    local c1
    local ctx = {}
    -- 002A
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c1 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c1) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0052
        end
    -- 003A
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (35)) and 1 or 0))) == 0) then
            goto L004E
        end
    -- 0043
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 36, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 004E
    ::L004E::
    RET = i16(1)
    do
        return RET
    end
    -- 0052
    ::L0052::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (36)) and 1 or 0))) == 0) then
            goto L0066
        end
    -- 005B
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 35, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 0066
    ::L0066::
    RET = i16(0)
    return RET
end

-- the subroutine at 006A
function M.level9_inf_sub_006A(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 006A
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0079
        end
    -- 0070
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0079
    ::L0079::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0098
        end
    -- 0083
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
            goto L00B1
    -- 0098
    ::L0098::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L00AC
        end
    -- 009D
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L00B1
    -- 00AC
    ::L00AC::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 00B1
    ::L00B1::
    return RET
end

-- the subroutine at 00B2
function M.level9_inf_sub_00B2(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(178)
    local c1, c2, c3
    local ctx = {}
    -- 00B2
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L00BF
        end
    -- 00BB
    RET = i16(0)
    do
        return RET
    end
    -- 00BF
    ::L00BF::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L01D8
        end
    -- 00CB
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c2) == (53)) and 1 or 0))) ~= 0) or ((((((c2) == (73)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L018F
        end
    -- 00DD
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L0129
        end
    -- 00E3
    if ((a4) == 0) then
            goto L011C
        end
    -- 00E6
    c3 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0108
        end
    -- 00EF
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c2) == (53)) and 1 or 0))) == 0) then
            goto L00FD
        end
    -- 00F7
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
            goto L0102
    -- 00FD
    ::L00FD::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    -- 0102
    ::L0102::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0117
    -- 0108
    ::L0108::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c3
    ctx[5] = c2
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0117
    ::L0117::
    RET = i16(0)
    do
        return RET
    end
    -- 011C
    ::L011C::
    c3 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0129
    ::L0129::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L014B
        end
    -- 012E
    c3 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c2) == (53)) and 1 or 0))) == 0) then
            goto L013D
        end
    -- 0137
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
            goto L0142
    -- 013D
    ::L013D::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    -- 0142
    ::L0142::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 014B
    ::L014B::
    c3 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L015F
        end
    -- 0155
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 015F
    ::L015F::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c2) == (53)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L017A
        end
    -- 016F
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0180
    -- 017A
    ::L017A::
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    -- 0180
    ::L0180::
    if ((((((0) < (c3)) and 1 or 0))) == 0) then
            goto L018A
        end
    -- 0185
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 018A
    ::L018A::
    RET = i16(0)
    do
        return RET
    end
    -- 018F
    ::L018F::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L019E
        end
    -- 0194
    c3 = F.l2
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
    -- 019E
    ::L019E::
    c3 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L01BF
        end
    -- 01A9
    if ((((((c2) == (72)) and 1 or 0))) == 0) then
            goto L01B5
        end
    -- 01AE
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L01BB
    -- 01B5
    ::L01B5::
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 01BB
    ::L01BB::
    RET = i16(0)
    do
        return RET
    end
    -- 01BF
    ::L01BF::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L01CC
        end
    -- 01C6
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L01D3
    -- 01CC
    ::L01CC::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 01D3
    ::L01D3::
    RET = i16(R[7])
    do
        return RET
    end
    -- 01D8
    ::L01D8::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0250
        end
    -- 01DE
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0250
        end
    -- 01E7
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L0226
        end
    -- 01F4
    if ((((((c2) == (53)) and 1 or 0))) == 0) then
            goto L0217
        end
    -- 01F9
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L020D
        end
    -- 01FE
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0216
    -- 020D
    ::L020D::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 73, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0216
    ::L0216::
            goto L0225
    -- 0217
    ::L0217::
    if ((((((c2) == (72)) and 1 or 0))) == 0) then
            goto L0225
        end
    -- 021C
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0225
    ::L0225::
            goto L0232
    -- 0226
    ::L0226::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 0232
    ::L0232::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c1 = ((((RET) ~= (53)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L024D
        end
    -- 0243
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L0250
    -- 024D
    ::L024D::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 0250
    ::L0250::
    RET = i16(0)
    return RET
end

-- the subroutine at 0256
function M.level9_inf_sub_0256(bp, sb, ra)
    local F = M.frame(598)
    local c2, c4, c7, v5, v6
    local ctx = {}
    -- 0256
    ctx = {}
    RET = i16(olol_getWallType(992, 2, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c4 = ((((((((R[0]) == (64)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(531, 0, ctx))
    if ((((((c4) ~= 0) and ((((((RET) == (53)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0297
        end
    -- 0271
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(2, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0284
        end
    -- 027A
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(3, 0, 4, ctx))
    if ((RET) == 0) then
            goto L0284
        end
    -- 0282
    do
        return RET
    end
    -- 0284
    ::L0284::
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0297
        end
    -- 028D
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(4, 0, 3, ctx))
    if ((RET) == 0) then
            goto L0297
        end
    -- 0295
    do
        return RET
    end
    -- 0297
    ::L0297::
    v5 = M.level9_inf_sub_00B2(531, 0, -1, 1, -15, 1, 2, 2, 992, -1, (bp - 13), bp, 677)
    -- 02A5
    R[7] = i16(v5)
    ctx = {}
    RET = i16(olol_getWallType(992, 2, ctx))
    if ((((((((((c2) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02C7
        end
    -- 02B6
    v6 = M.level9_inf_main((bp - 3), bp, 696)
    -- 02B8
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c7 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 02C7
    ::L02C7::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L02E5
        end
    -- 02CC
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L02DD
        end
    -- 02D6
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L02E3
    -- 02DD
    ::L02DD::
    ctx = {}
    RET = i16(olol_createHandItem(216, 0, 0, ctx))
    -- 02E3
    ::L02E3::
    do
        return RET
    end
    -- 02E5
    ::L02E5::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L02F2
        end
    -- 02EA
    ctx = {}
    RET = i16(olol_createHandItem(225, 0, 0, ctx))
    do
        return RET
    end
    -- 02F2
    ::L02F2::
    return RET
end

-- the subroutine at 02F4
function M.level9_inf_sub_02F4(bp, sb, ra)
    local F = M.frame(756)
    local c2, c4, c7, c8, v10, v9
    local ctx = {}
    -- 02F4
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c4 = ((((((((R[0]) == (64)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(440, 3, ctx))
    c8 = ((((c4) ~= 0) and ((((((RET) == (53)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((c8) ~= 0) and ((((((-1) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0321
        end
    -- 0317
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(4, 0, 2, ctx))
    if ((RET) == 0) then
            goto L0321
        end
    -- 031F
    do
        return RET
    end
    -- 0321
    ::L0321::
    v9 = M.level9_inf_sub_00B2(373, 1, -1, 1, -15, 1, 2, 2, 993, -1, (bp - 13), bp, 815)
    -- 032F
    R[7] = i16(v9)
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    if ((((((((((c2) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0351
        end
    -- 0340
    v10 = M.level9_inf_main((bp - 3), bp, 834)
    -- 0342
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c7 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 0351
    ::L0351::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L035E
        end
    -- 0356
    ctx = {}
    RET = i16(olol_createHandItem(243, 10, 0, ctx))
    do
        return RET
    end
    -- 035E
    ::L035E::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L036A
        end
    -- 0363
    ctx = {}
    RET = i16(olol_createHandItem(39, 0, 0, ctx))
    do
        return RET
    end
    -- 036A
    ::L036A::
    return RET
end

-- the subroutine at 036C
function M.level9_inf_sub_036C(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 036C
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L03AE
        end
    -- 0375
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    if ((((((RET) == (62)) and 1 or 0))) == 0) then
            goto L0388
        end
    -- 037E
    ctx = {}
    RET = i16(olol_playSoundEffect(135, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 63, ctx))
    do
        return RET
    end
    -- 0388
    ::L0388::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    if ((((((RET) == (63)) and 1 or 0))) == 0) then
            goto L03AE
        end
    -- 0391
    ctx = {}
    RET = i16(olol_playSoundEffect(135, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(134, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    -- 03AE
    ::L03AE::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level9_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 03B0
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(273, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((2) * (60)), ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level9_inf_f1025(bp, sb, ra)
    local c11, c12
    local ctx = {}
    -- 03C2
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c11 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(280, 64, 192, 2, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c12 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(280, 192, 192, 2, 2, i16((RET) - (1)), 4, ctx))
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level9_inf_f1026(bp, sb, ra)
    local F = M.frame(1003)
    local c2
    local ctx = {}
    -- 03EB
    ctx = {}
    RET = i16(olol_testGameFlag(42, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L040E
        end
    -- 03F4
    ctx = {}
    RET = i16(olol_makeItem(9, 35, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 115, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 115, 128, 128, 8, 2, -1, -1, ctx))
    do
        return RET
    end
    -- 040E
    ::L040E::
    ctx = {}
    RET = i16(olol_testGameFlag(43, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L043C
        end
    -- 0416
    ctx = {}
    RET = i16(olol_getWallType(373, 2, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L043C
        end
    -- 0420
    ctx = {}
    RET = i16(olol_makeItem(9, 35, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 340, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 340, 128, 128, 8, 2, -1, -1, ctx))
    do
        return RET
    end
    -- 043C
    ::L043C::
    ctx = {}
    RET = i16(olol_setScriptTimer(1, 0, ctx))
    return RET
end

-- the function 509: the mask of the trigger 0x0083
function M.level9_inf_f509(bp, sb, ra)
    local v13
    local ctx = {}
    -- 0443
    v13 = M.level9_inf_sub_006A(509, 477, 2, 8, 541, (bp - 7), bp, 1101)
    -- 044D
    return RET
end

-- the function 378: the mask of the trigger 0x0002
function M.level9_inf_f378(bp, sb, ra)
    local F = M.frame(1104)
    local c2
    local ctx = {}
    -- 0450
    ctx = {}
    RET = i16(olol_makeItem(9, 35, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 284, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 284, 128, 128, 8, 2, -1, -1, ctx))
    return RET
end

-- the function 412: the mask of the trigger 0x018A
function M.level9_inf_f412(bp, sb, ra)
    local F = M.frame(1134)
    local c2, p15, v14
    local ctx = {}
    -- 046E
    v14 = M.level9_inf_sub_002A(412, 0, (bp - 5), bp, 1140)
    -- 0474
    p15 = (F.l1 or 0)
    if ((((((2) < (v14)) and 1 or 0))) == 0) then
            goto L0494
        end
    -- 047A
    ctx = {}
    RET = i16(olol_makeItem(9, 35, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 506, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 506, 128, 128, 8, 0, -1, -1, ctx))
    p15 = c2
    -- 0494
    ::L0494::
    return RET
end

-- the function 504: the mask of the trigger 0x0002
function M.level9_inf_f504(bp, sb, ra)
    local c1
    local ctx = {}
    -- 0497
    ctx = {}
    RET = i16(olol_getWallType(503, 1, ctx))
    c1 = ((((RET) ~= (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(159, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04C8
        end
    -- 04A9
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L04C8
        end
    -- 04B2
    ctx = {}
    RET = i16(olol_setGameFlag(159, 1, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L04C3
        end
    -- 04BD
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 0, ctx))
            goto L04C8
    -- 04C3
    ::L04C3::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 1, ctx))
    -- 04C8
    ::L04C8::
    return RET
end

-- the function 503: the mask of the trigger 0x0042
function M.level9_inf_f503(bp, sb, ra)
    local F = M.frame(1226)
    local c2, p16
    local ctx = {}
    -- 04CA
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L04D7
        end
    -- 04D0
    ctx = {}
    RET = i16(olol_setWallType(503, -1, 0, ctx))
    p16 = (F.l1 or 0)
            goto L04F1
    -- 04D7
    ::L04D7::
    ctx = {}
    RET = i16(olol_makeItem(9, 35, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 499, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 499, 128, 128, 8, 1, -1, -1, ctx))
    p16 = c2
    -- 04F1
    ::L04F1::
    return RET
end

-- the function 373: the mask of the trigger 0x0040
function M.level9_inf_f373(bp, sb, ra)
    local v17
    local ctx = {}
    -- 04F4
    v17 = M.level9_inf_sub_02F4((bp - 2), bp, 1270)
    -- 04F6
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L050D
        end
    -- 04FC
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    ctx = {}
    RET = i16(olol_getWallType(373, 2, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L050D
        end
    -- 0509
    ctx = {}
    RET = i16(olol_setGameFlag(43, 0, ctx))
    -- 050D
    ::L050D::
    return RET
end

-- the function 374: the mask of the trigger 0x0400
function M.level9_inf_f374(bp, sb, ra)
    local v18
    local ctx = {}
    -- 050F
    v18 = M.level9_inf_sub_02F4((bp - 2), bp, 1297)
    -- 0511
    return RET
end

-- the function 531: the mask of the trigger 0x0040
function M.level9_inf_f531(bp, sb, ra)
    local v19
    local ctx = {}
    -- 0513
    v19 = M.level9_inf_sub_0256((bp - 2), bp, 1301)
    -- 0515
    return RET
end

-- the function 499: the mask of the trigger 0x0400
function M.level9_inf_f499(bp, sb, ra)
    local v20
    local ctx = {}
    -- 0517
    v20 = M.level9_inf_sub_0256((bp - 2), bp, 1305)
    -- 0519
    return RET
end

-- the function 179: the mask of the trigger 0x018A
function M.level9_inf_f179(bp, sb, ra)
    local F = M.frame(1307)
    local c2, p22, v21
    local ctx = {}
    -- 051B
    v21 = M.level9_inf_sub_002A(179, 0, (bp - 5), bp, 1313)
    -- 0521
    p22 = (F.l1 or 0)
    if ((((((2) < (v21)) and 1 or 0))) == 0) then
            goto L0549
        end
    -- 0527
    ctx = {}
    RET = i16(olol_makeItem(9, 35, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 115, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 115, 128, 128, 8, 2, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(42, 1, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((2) * (60)), ctx))
    p22 = c2
    -- 0549
    ::L0549::
    return RET
end

-- the function 246: the mask of the trigger 0x058A
function M.level9_inf_f246(bp, sb, ra)
    local F = M.frame(1356)
    local c1, c2, p25, v23, v24
    local ctx = {}
    -- 054C
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0573
        end
    -- 0553
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = ((((RET) == (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(278, 0, ctx))
    if ((((((c1) ~= 0) and ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0571
        end
    -- 0562
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (59)) and 1 or 0))) == 0) then
            goto L0571
        end
    -- 056B
    v23 = M.level9_inf_sub_036C(278, 0, (bp - 5), bp, 1392)
    -- 0570
    -- 0571
    ::L0571::
    do
        return RET
    end
    -- 0573
    ::L0573::
    v24 = M.level9_inf_sub_002A(246, 0, (bp - 5), bp, 1400)
    -- 0578
    p25 = (F.l1 or 0)
    if ((((((v24) == (2)) and 1 or 0))) == 0) then
            goto L0598
        end
    -- 057E
    ctx = {}
    RET = i16(olol_makeItem(9, 35, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 243, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 243, 128, 128, 8, 1, -1, -1, ctx))
    p25 = c2
    -- 0598
    ::L0598::
    return RET
end

-- the function 310: the mask of the trigger 0x0400
function M.level9_inf_f310(bp, sb, ra)
    local c1, v26
    local ctx = {}
    -- 059B
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(278, 2, ctx))
    if ((((((c1) ~= 0) and ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L05BD
        end
    -- 05AA
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (59)) and 1 or 0))) == 0) then
            goto L05BD
        end
    -- 05B3
    ctx = {}
    RET = i16(olol_playSoundEffect(135, ctx))
    v26 = M.level9_inf_sub_036C(278, 2, (bp - 4), bp, 1468)
    -- 05BC
    -- 05BD
    ::L05BD::
    return RET
end

-- the function 247: the mask of the trigger 0x0200
function M.level9_inf_f247(bp, sb, ra)
    local ctx = {}
    -- 05BF
    return RET
end

-- the function 404: the mask of the trigger 0x018A
function M.level9_inf_f404(bp, sb, ra)
    local F = M.frame(1473)
    local c2, p27
    local ctx = {}
    -- 05C1
    ctx = {}
    RET = i16(olol_getWallType(373, 2, ctx))
    p27 = (F.l1 or 0)
    if ((((((RET) == (28)) and 1 or 0))) == 0) then
            goto L05F0
        end
    -- 05CC
    ctx = {}
    RET = i16(olol_makeItem(9, 35, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 340, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 340, 128, 128, 8, 2, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(43, 1, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((2) * (60)), ctx))
    p27 = c2
    -- 05F0
    ::L05F0::
    return RET
end

-- the function 436: the mask of the trigger 0x0402
function M.level9_inf_f436(bp, sb, ra)
    local c1, v28
    local ctx = {}
    -- 05F3
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = ((((RET) == (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(468, 0, ctx))
    if ((((((c1) ~= 0) and ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0631
        end
    -- 0602
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((((((R[0]) == (1024)) and 1 or 0))) ~= 0) and ((((((RET) == (59)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L061B
        end
    -- 0610
    ctx = {}
    RET = i16(olol_playSoundEffect(135, ctx))
    v28 = M.level9_inf_sub_036C(468, 0, (bp - 4), bp, 1561)
    -- 0619
            goto L0631
    -- 061B
    ::L061B::
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(4, ctx))
    if ((RET) == 0) then
            goto L0631
        end
    -- 0621
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(1, ctx))
    R[7] = i16(RET)
    if ((((((-1) < (R[7])) and 1 or 0))) == 0) then
            goto L0631
        end
    -- 062C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 5, ctx))
    -- 0631
    ::L0631::
    return RET
end

-- the function 500: the mask of the trigger 0x0400
function M.level9_inf_f500(bp, sb, ra)
    local c1, v29
    local ctx = {}
    -- 0633
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(468, 2, ctx))
    if ((((((c1) ~= 0) and ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L065A
        end
    -- 0642
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((((((R[0]) == (1024)) and 1 or 0))) ~= 0) and ((((((RET) == (59)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L065A
        end
    -- 0650
    ctx = {}
    RET = i16(olol_playSoundEffect(135, ctx))
    v29 = M.level9_inf_sub_036C(468, 2, (bp - 4), bp, 1625)
    -- 0659
    -- 065A
    ::L065A::
    return RET
end

-- the function 152: the mask of the trigger 0x018A
function M.level9_inf_f152(bp, sb, ra)
    local F = M.frame(1628)
    local c2, p31, v30
    local ctx = {}
    -- 065C
    v30 = M.level9_inf_sub_002A(152, 0, (bp - 5), bp, 1634)
    -- 0662
    p31 = (F.l1 or 0)
    if ((((((v30) == (2)) and 1 or 0))) == 0) then
            goto L0682
        end
    -- 0668
    ctx = {}
    RET = i16(olol_makeItem(9, 35, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 157, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 157, 128, 128, 8, 3, -1, -1, ctx))
    p31 = c2
    -- 0682
    ::L0682::
    return RET
end

-- the function 157: the mask of the trigger 0x018A
function M.level9_inf_f157(bp, sb, ra)
    local F = M.frame(1669)
    local c2, p33, v32
    local ctx = {}
    -- 0685
    v32 = M.level9_inf_sub_002A(157, 0, (bp - 5), bp, 1675)
    -- 068B
    p33 = (F.l1 or 0)
    if ((((((v32) == (2)) and 1 or 0))) == 0) then
            goto L06AB
        end
    -- 0691
    ctx = {}
    RET = i16(olol_makeItem(9, 35, 0, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 253, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, c2, 253, 128, 128, 8, 0, -1, -1, ctx))
    p33 = c2
    -- 06AB
    ::L06AB::
    return RET
end

-- the function 218: the mask of the trigger 0x0083
function M.level9_inf_f218(bp, sb, ra)
    local v34
    local ctx = {}
    -- 06AE
    v34 = M.level9_inf_sub_006A(218, 217, 1, 8, 219, (bp - 7), bp, 1720)
    -- 06B8
    return RET
end

-- the function 219: the mask of the trigger 0x0040
function M.level9_inf_f219(bp, sb, ra)
    local ctx = {}
    -- 06BB
    ctx = {}
    RET = i16(olol_getWallType(219, 1, ctx))
    if ((((((RET) ~= (45)) and 1 or 0))) == 0) then
            goto L06CB
        end
    -- 06C5
    ctx = {}
    RET = i16(olol_setWallType(219, 1, 45, ctx))
    -- 06CB
    ::L06CB::
    return RET
end

-- the function 440: the mask of the trigger 0x0040
function M.level9_inf_f440(bp, sb, ra)
    local v35
    local ctx = {}
    -- 06CD
    v35 = M.level9_inf_sub_0024(9, (bp - 3), bp, 1744)
    -- 06D0
    return RET
end

-- the function 434: the mask of the trigger 0x0040
function M.level9_inf_f434(bp, sb, ra)
    local v36
    local ctx = {}
    -- 06D3
    v36 = M.level9_inf_sub_0024(9, (bp - 3), bp, 1750)
    -- 06D6
    return RET
end

-- the function 248: the mask of the trigger 0x0040
function M.level9_inf_f248(bp, sb, ra)
    local v37
    local ctx = {}
    -- 06D9
    v37 = M.level9_inf_sub_0024(9, (bp - 3), bp, 1756)
    -- 06DC
    return RET
end

-- the function 382: the mask of the trigger 0x0040
function M.level9_inf_f382(bp, sb, ra)
    local v38
    local ctx = {}
    -- 06DF
    v38 = M.level9_inf_sub_0024(9, (bp - 3), bp, 1762)
    -- 06E2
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
    { name = "level9_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level9_inf_sub_0024", kind = "subroutine", index = 36, formals = 1, frame = 3 },
    { name = "level9_inf_sub_002A", kind = "subroutine", index = 42, formals = 2, frame = 3 },
    { name = "level9_inf_sub_006A", kind = "subroutine", index = 106, formals = 5, frame = 3 },
    { name = "level9_inf_sub_00B2", kind = "subroutine", index = 178, formals = 10, frame = 3 },
    { name = "level9_inf_sub_0256", kind = "subroutine", index = 598, formals = 0, frame = 3 },
    { name = "level9_inf_sub_02F4", kind = "subroutine", index = 756, formals = 0, frame = 3 },
    { name = "level9_inf_sub_036C", kind = "subroutine", index = 876, formals = 2, frame = 3 },
    { name = "level9_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level9_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level9_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level9_inf_f509", kind = "function", index = 509, formals = 0, frame = 3 },
    { name = "level9_inf_f378", kind = "function", index = 378, formals = 0, frame = 3 },
    { name = "level9_inf_f412", kind = "function", index = 412, formals = 0, frame = 3 },
    { name = "level9_inf_f504", kind = "function", index = 504, formals = 0, frame = 3 },
    { name = "level9_inf_f503", kind = "function", index = 503, formals = 0, frame = 3 },
    { name = "level9_inf_f373", kind = "function", index = 373, formals = 0, frame = 3 },
    { name = "level9_inf_f374", kind = "function", index = 374, formals = 0, frame = 3 },
    { name = "level9_inf_f531", kind = "function", index = 531, formals = 0, frame = 3 },
    { name = "level9_inf_f499", kind = "function", index = 499, formals = 0, frame = 3 },
    { name = "level9_inf_f179", kind = "function", index = 179, formals = 0, frame = 3 },
    { name = "level9_inf_f246", kind = "function", index = 246, formals = 0, frame = 3 },
    { name = "level9_inf_f310", kind = "function", index = 310, formals = 0, frame = 3 },
    { name = "level9_inf_f247", kind = "function", index = 247, formals = 0, frame = 3 },
    { name = "level9_inf_f404", kind = "function", index = 404, formals = 0, frame = 3 },
    { name = "level9_inf_f436", kind = "function", index = 436, formals = 0, frame = 3 },
    { name = "level9_inf_f500", kind = "function", index = 500, formals = 0, frame = 3 },
    { name = "level9_inf_f152", kind = "function", index = 152, formals = 0, frame = 3 },
    { name = "level9_inf_f157", kind = "function", index = 157, formals = 0, frame = 3 },
    { name = "level9_inf_f218", kind = "function", index = 218, formals = 0, frame = 3 },
    { name = "level9_inf_f219", kind = "function", index = 219, formals = 0, frame = 3 },
    { name = "level9_inf_f440", kind = "function", index = 440, formals = 0, frame = 3 },
    { name = "level9_inf_f434", kind = "function", index = 434, formals = 0, frame = 3 },
    { name = "level9_inf_f248", kind = "function", index = 248, formals = 0, frame = 3 },
    { name = "level9_inf_f382", kind = "function", index = 382, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "PGAS",
    "SMSHWL1",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [1026] = 65535,
    [509] = 131,
    [378] = 2,
    [412] = 394,
    [504] = 2,
    [503] = 66,
    [373] = 64,
    [374] = 1024,
    [531] = 64,
    [499] = 1024,
    [179] = 394,
    [246] = 1418,
    [310] = 1024,
    [247] = 512,
    [404] = 394,
    [436] = 1026,
    [500] = 1024,
    [152] = 394,
    [157] = 394,
    [218] = 131,
    [219] = 64,
    [440] = 64,
    [434] = 64,
    [248] = 64,
    [382] = 64,
}

return M
