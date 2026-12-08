-- Lands of Lore: the script LEVEL14.INF (the pack L14.PAK)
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
function M.level14_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    return RET
end

-- the subroutine at 0024
function M.level14_inf_sub_0024(a1, a2, a3, bp, sb, ra)
    local c1, c2
    local ctx = {}
    -- 0024
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L0036
        end
    -- 0030
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
            goto L0066
    -- 0036
    ::L0036::
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 38, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L0066
        end
    -- 004C
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
    -- 0066
    ::L0066::
    return RET
end

-- the subroutine at 0067
function M.level14_inf_sub_0067(a1, a2, bp, sb, ra)
    local c3
    local ctx = {}
    -- 0067
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c3 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c3) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L008F
        end
    -- 0077
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (35)) and 1 or 0))) == 0) then
            goto L008B
        end
    -- 0080
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 36, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 008B
    ::L008B::
    RET = i16(1)
    do
        return RET
    end
    -- 008F
    ::L008F::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (36)) and 1 or 0))) == 0) then
            goto L00A3
        end
    -- 0098
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 35, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 00A3
    ::L00A3::
    RET = i16(0)
    return RET
end

-- the subroutine at 00A7
function M.level14_inf_sub_00A7(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(167)
    local c3, c4, c5
    local ctx = {}
    -- 00A7
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L00B4
        end
    -- 00B0
    RET = i16(0)
    do
        return RET
    end
    -- 00B4
    ::L00B4::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L01B1
        end
    -- 00C0
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c4) == (56)) and 1 or 0))) ~= 0) or ((((((c4) == (59)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L016A
        end
    -- 00D2
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L011E
        end
    -- 00D8
    if ((a4) == 0) then
            goto L0111
        end
    -- 00DB
    c5 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L00FD
        end
    -- 00E4
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c4) == (56)) and 1 or 0))) == 0) then
            goto L00F2
        end
    -- 00EC
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 57, ctx))
            goto L00F7
    -- 00F2
    ::L00F2::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    -- 00F7
    ::L00F7::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L010C
    -- 00FD
    ::L00FD::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c5
    ctx[5] = c4
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 010C
    ::L010C::
    RET = i16(0)
    do
        return RET
    end
    -- 0111
    ::L0111::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 011E
    ::L011E::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L0140
        end
    -- 0123
    c5 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c4) == (56)) and 1 or 0))) == 0) then
            goto L0132
        end
    -- 012C
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 57, ctx))
            goto L0137
    -- 0132
    ::L0132::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    -- 0137
    ::L0137::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0140
    ::L0140::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((c4) == (56)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0156
        end
    -- 014C
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L015B
    -- 0156
    ::L0156::
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 8, ctx))
    -- 015B
    ::L015B::
    if ((((((0) < (c5)) and 1 or 0))) == 0) then
            goto L0165
        end
    -- 0160
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0165
    ::L0165::
    RET = i16(0)
    do
        return RET
    end
    -- 016A
    ::L016A::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0179
        end
    -- 016F
    c5 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c4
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
    -- 0179
    ::L0179::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0198
        end
    -- 0184
    if ((((((c4) == (57)) and 1 or 0))) == 0) then
            goto L018F
        end
    -- 0189
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 9, ctx))
            goto L0194
    -- 018F
    ::L018F::
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 10, ctx))
    -- 0194
    ::L0194::
    RET = i16(0)
    do
        return RET
    end
    -- 0198
    ::L0198::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L01A5
        end
    -- 019F
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L01AC
    -- 01A5
    ::L01A5::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 01AC
    ::L01AC::
    RET = i16(R[7])
    do
        return RET
    end
    -- 01B1
    ::L01B1::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L021C
        end
    -- 01B7
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L021C
        end
    -- 01C0
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L01F7
        end
    -- 01CD
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    if ((((((c4) == (56)) and 1 or 0))) == 0) then
            goto L01EC
        end
    -- 01D6
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L01E6
        end
    -- 01DB
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L01EB
    -- 01E6
    ::L01E6::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 59, ctx))
    -- 01EB
    ::L01EB::
            goto L01F6
    -- 01EC
    ::L01EC::
    if ((((((c4) == (57)) and 1 or 0))) == 0) then
            goto L01F6
        end
    -- 01F1
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    -- 01F6
    ::L01F6::
            goto L01FE
    -- 01F7
    ::L01F7::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    -- 01FE
    ::L01FE::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c3 = ((((RET) ~= (56)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0219
        end
    -- 020F
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L021C
    -- 0219
    ::L0219::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 021C
    ::L021C::
    RET = i16(0)
    return RET
end

-- the subroutine at 0222
function M.level14_inf_sub_0222(bp, sb, ra)
    local v6
    local ctx = {}
    -- 0222
    v6 = M.level14_inf_sub_00A7(263, 0, -1, 1, 10, 1, 2, 4, 992, 287, (bp - 12), bp, 561)
    -- 0231
    R[7] = i16(v6)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0257
        end
    -- 0239
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L024A
        end
    -- 0243
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L0250
    -- 024A
    ::L024A::
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    -- 0250
    ::L0250::
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    do
        return RET
    end
    -- 0257
    ::L0257::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0262
        end
    -- 025C
    ctx = {}
    RET = i16(olol_createHandItem(218, 0, 0, ctx))
    -- 0262
    ::L0262::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L026D
        end
    -- 0267
    ctx = {}
    RET = i16(olol_createHandItem(211, 0, 0, ctx))
    -- 026D
    ::L026D::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0278
        end
    -- 0272
    ctx = {}
    RET = i16(olol_createHandItem(277, 0, 0, ctx))
    -- 0278
    ::L0278::
    return RET
end

-- the subroutine at 0279
function M.level14_inf_sub_0279(bp, sb, ra)
    local F = M.frame(633)
    local c4, v7, v8
    local ctx = {}
    -- 0279
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    v7 = M.level14_inf_sub_00A7(272, 0, -1, 1, -10, 1, 2, 2, 993, 288, (bp - 13), bp, 656)
    -- 0290
    R[7] = i16(v7)
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    if ((((((((((c4) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02AD
        end
    -- 02A1
    v8 = M.level14_inf_main((bp - 3), bp, 675)
    -- 02A3
    ctx = {}
    RET = i16(olol_inflictDamage(-1, 2, -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 02AD
    ::L02AD::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L02D1
        end
    -- 02B2
    ctx = {}
    RET = i16(olol_getWallType(993, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L02C3
        end
    -- 02BC
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L02C9
    -- 02C3
    ::L02C3::
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    -- 02C9
    ::L02C9::
    ctx = {}
    RET = i16(olol_setWallType(993, 3, 0, ctx))
    do
        return RET
    end
    -- 02D1
    ::L02D1::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L02DC
        end
    -- 02D6
    ctx = {}
    RET = i16(olol_createHandItem(235, 0, 0, ctx))
    -- 02DC
    ::L02DC::
    return RET
end

-- the subroutine at 02DE
function M.level14_inf_sub_02DE(bp, sb, ra)
    local v9
    local ctx = {}
    -- 02DE
    v9 = M.level14_inf_sub_00A7(144, 0, -1, 1, -20, 0, 2, 4, 994, 289, (bp - 12), bp, 749)
    -- 02ED
    R[7] = i16(v9)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0313
        end
    -- 02F5
    ctx = {}
    RET = i16(olol_getWallType(994, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L0306
        end
    -- 02FF
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L030C
    -- 0306
    ::L0306::
    ctx = {}
    RET = i16(olol_createHandItem(262, 4, 0, ctx))
    -- 030C
    ::L030C::
    ctx = {}
    RET = i16(olol_setWallType(994, 3, 0, ctx))
    do
        return RET
    end
    -- 0313
    ::L0313::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L031E
        end
    -- 0318
    ctx = {}
    RET = i16(olol_createHandItem(117, 0, 0, ctx))
    do
        return RET
    end
    -- 031E
    ::L031E::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L032C
        end
    -- 0323
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 11, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(25, ctx))
    do
        return RET
    end
    -- 032C
    ::L032C::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0336
        end
    -- 0331
    ctx = {}
    RET = i16(olol_createHandItem(17, 0, 0, ctx))
    -- 0336
    ::L0336::
    return RET
end

-- the subroutine at 0337
function M.level14_inf_sub_0337(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 0337
    ctx = {}
    RET = i16(olol_testGameFlag(a3, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L035B
        end
    -- 033F
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((a1) == (-1)) and 1 or 0))) ~= 0) or ((((((RET) == (a1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L035B
        end
    -- 0349
    ctx = {}
    RET = i16(olol_setGameFlag(a3, 1, ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L035B
        end
    -- 0356
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(a4, 0, a2, ctx))
    -- 035B
    ::L035B::
    return RET
end

-- the subroutine at 035C
function M.level14_inf_sub_035C(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 035C
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, 0, a5, ctx))
    RET = i16(RET)
    return RET
end

-- the subroutine at 036A
function M.level14_inf_sub_036A(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 036A
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, 0, a5, ctx))
    RET = i16(RET)
    return RET
end

-- the subroutine at 0379
function M.level14_inf_sub_0379(a1, a2, a3, a4, bp, sb, ra)
    local c10
    local ctx = {}
    -- 0379
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L038B
        end
    -- 037F
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 038B
    ::L038B::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L03CA
        end
    -- 0390
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    if ((((((a2) ~= (14)) and 1 or 0))) == 0) then
            goto L03A8
        end
    -- 039D
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_delay(90, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L03CA
    -- 03A8
    ::L03A8::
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
    -- 03CA
    ::L03CA::
    return RET
end

-- the subroutine at 03CB
function M.level14_inf_sub_03CB(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 03CB
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L03DA
        end
    -- 03D1
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 03DA
    ::L03DA::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03F9
        end
    -- 03E4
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
            goto L0412
    -- 03F9
    ::L03F9::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L040D
        end
    -- 03FE
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L0412
    -- 040D
    ::L040D::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0412
    ::L0412::
    return RET
end

-- the subroutine at 0413
function M.level14_inf_sub_0413(a1, a2, bp, sb, ra)
    local c1, c2
    local ctx = {}
    -- 0413
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L0444
        end
    -- 041C
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L043C
        end
    -- 0421
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(15, a2, RET, ctx))
            goto L0444
    -- 043C
    ::L043C::
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a2, 15, 1, 0, 1, ctx))
    -- 0444
    ::L0444::
    return RET
end

-- the subroutine at 0445
function M.level14_inf_sub_0445(a1, a2, bp, sb, ra)
    local c11
    local ctx = {}
    -- 0445
    ctx = {}
    RET = i16(olol_rollDice(1, i16((i16((a2) - (a1))) + (1)), ctx))
    c11 = i16((RET) + (i16((a1) - (1))))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (i16((a1) - (1)))), -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, i16((2) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(290, 1, ctx))
    return RET
end

-- the subroutine at 0466
function M.level14_inf_sub_0466(bp, sb, ra)
    local ctx = {}
    -- 0466
    ctx = {}
    RET = i16(olol_makeItem(1, 75, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(133, 48, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 48, 128, 64, 9, 2, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, 90, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(297, 1, ctx))
    return RET
end

-- the subroutine at 0488
function M.level14_inf_sub_0488(bp, sb, ra)
    local ctx = {}
    -- 0488
    ctx = {}
    RET = i16(olol_makeItem(1, 30, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(133, 259, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 259, 128, 128, 8, 0, i16((5) * (256)), -1, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(25, ctx))
    ctx = {}
    RET = i16(olol_setWallType(162, 1, 31, ctx))
    ctx = {}
    RET = i16(olol_setWallType(131, 2, 31, ctx))
    ctx = {}
    RET = i16(olol_setWallType(164, 3, 31, ctx))
    return RET
end

-- the subroutine at 04BF
function M.level14_inf_sub_04BF(a1, a2, bp, sb, ra)
    local F = M.frame(1215)
    local c4, v12, v13, v14
    local ctx = {}
    -- 04BF
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    v12 = M.level14_inf_sub_0067(a1, 0, (bp - 5), bp, 1226)
    -- 04CA
    if ((((((1) < (v12)) and 1 or 0))) == 0) then
            goto L055F
        end
    -- 04D0
    ctx = {}
    RET = i16(olol_setGameFlag(293, 0, ctx))
    if ((((((a2) ~= (2)) and 1 or 0))) == 0) then
            goto L051A
        end
    -- 04DA
    ctx = {}
    RET = i16(olol_testGameFlag(291, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L04F9
        end
    -- 04E3
    ctx = {}
    RET = i16(olol_setGameFlag(291, 1, ctx))
    if ((((((((((c4) == (408)) and 1 or 0))) ~= 0) or ((((((c4) == (472)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04F8
        end
    -- 04F3
    v13 = M.level14_inf_sub_0445(1, 10, (bp - 5), bp, 1271)
    -- 04F7
    -- 04F8
    ::L04F8::
            goto L050E
    -- 04F9
    ::L04F9::
    ctx = {}
    RET = i16(olol_setGameFlag(291, 0, ctx))
    if ((((((((((c4) == (408)) and 1 or 0))) ~= 0) or ((((((c4) == (472)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L050E
        end
    -- 0509
    ctx = {}
    RET = i16(olol_setGameFlag(290, 0, ctx))
    -- 050E
    ::L050E::
    ctx = {}
    RET = i16(olol_setWallType(408, -1, 29, ctx))
    ctx = {}
    RET = i16(olol_setWallType(472, -1, 29, ctx))
    -- 051A
    ::L051A::
    if ((((((a2) ~= (1)) and 1 or 0))) == 0) then
            goto L055F
        end
    -- 051F
    ctx = {}
    RET = i16(olol_testGameFlag(292, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L053E
        end
    -- 0528
    ctx = {}
    RET = i16(olol_setGameFlag(292, 1, ctx))
    if ((((((((((c4) == (507)) and 1 or 0))) ~= 0) or ((((((c4) == (477)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L053D
        end
    -- 0538
    v14 = M.level14_inf_sub_0445(1, 10, (bp - 5), bp, 1340)
    -- 053C
    -- 053D
    ::L053D::
            goto L0553
    -- 053E
    ::L053E::
    ctx = {}
    RET = i16(olol_setGameFlag(292, 0, ctx))
    if ((((((((((c4) == (507)) and 1 or 0))) ~= 0) or ((((((c4) == (477)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0553
        end
    -- 054E
    ctx = {}
    RET = i16(olol_setGameFlag(290, 0, ctx))
    -- 0553
    ::L0553::
    ctx = {}
    RET = i16(olol_setWallType(507, -1, 29, ctx))
    ctx = {}
    RET = i16(olol_setWallType(509, -1, 29, ctx))
    -- 055F
    ::L055F::
    return RET
end

-- the subroutine at 0561
function M.level14_inf_sub_0561(bp, sb, ra)
    local c15, v16, v17
    local ctx = {}
    -- 0561
    if ((((((R[0]) == (8)) and 1 or 0))) == 0) then
            goto L056C
        end
    -- 0566
    ctx = {}
    RET = i16(olol_setGameFlag(290, 0, ctx))
            goto L0591
    -- 056C
    ::L056C::
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c15 = RET
    ctx = {}
    RET = i16(olol_getWallType(RET, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) ~= (67)) and 1 or 0))) == 0) then
            goto L0591
        end
    -- 057B
    if ((((((R[7]) == (29)) and 1 or 0))) == 0) then
            goto L0589
        end
    -- 0580
    ctx = {}
    RET = i16(olol_playSoundEffect(98, ctx))
    v16 = M.level14_inf_sub_0445(1, 10, (bp - 4), bp, 1415)
    -- 0587
            goto L0591
    -- 0589
    ::L0589::
    ctx = {}
    RET = i16(olol_playSoundEffect(98, ctx))
    v17 = M.level14_inf_sub_0445(10, 20, (bp - 4), bp, 1424)
    -- 0590
    -- 0591
    ::L0591::
    return RET
end

-- the subroutine at 0592
function M.level14_inf_sub_0592(bp, sb, ra)
    local F = M.frame(1426)
    local c19, v18
    local ctx = {}
    -- 0592
    v18 = M.level14_inf_sub_0067(42, 0, (bp - 5), bp, 1431)
    -- 0597
    F.l1 = i16(v18)
    c19 = F.l1
    ctx = {}
    RET = i16(olol_testGameFlag(295, ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L05A5
        end
    -- 05A3
    do
        return RET
    end
    -- 05A5
    ::L05A5::
    ctx = {}
    RET = i16(olol_testGameFlag(296, ctx))
    if ((((((((((((((c19) == (0)) and 1 or 0))) ~= 0) or ((((((c19) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L05C0
        end
    -- 05B6
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(37, -1, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(47, -1, ctx))
    do
        return RET
    end
    -- 05C0
    ::L05C0::
    ctx = {}
    RET = i16(olol_getWallType(995, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) ~= (49)) and 1 or 0))) == 0) then
            goto L05D1
        end
    -- 05CC
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(37, -1, ctx))
            goto L05E3
    -- 05D1
    ::L05D1::
    ctx = {}
    RET = i16(olol_getWallType(47, 3, ctx))
    if ((((((RET) ~= (12)) and 1 or 0))) == 0) then
            goto L05E3
        end
    -- 05DA
    ctx = {}
    RET = i16(olol_setWallType(49, 3, 27, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(37, 1, ctx))
    -- 05E3
    ::L05E3::
    ctx = {}
    RET = i16(olol_testGameFlag(296, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05FA
        end
    -- 05EC
    if ((((((R[7]) ~= (50)) and 1 or 0))) == 0) then
            goto L05F6
        end
    -- 05F1
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(47, -1, ctx))
            goto L05FA
    -- 05F6
    ::L05F6::
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(47, 1, ctx))
    -- 05FA
    ::L05FA::
    return RET
end

-- the subroutine at 05FC
function M.level14_inf_sub_05FC(bp, sb, ra)
    local c3
    local ctx = {}
    -- 05FC
    ctx = {}
    RET = i16(olol_getWallType(411, 0, ctx))
    c3 = ((((RET) == (36)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(379, 2, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (28)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0632
        end
    -- 060F
    ctx = {}
    RET = i16(olol_getWallType(413, 3, ctx))
    if ((((((RET) ~= (44)) and 1 or 0))) == 0) then
            goto L0631
        end
    -- 0619
    ctx = {}
    RET = i16(olol_setWallType(413, -1, 44, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(413, 1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(94, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(413, 246, 12, 1, 0, 1, ctx))
    -- 0631
    ::L0631::
            goto L064A
    -- 0632
    ::L0632::
    ctx = {}
    RET = i16(olol_getWallType(413, 3, ctx))
    if ((((((RET) == (44)) and 1 or 0))) == 0) then
            goto L064A
        end
    -- 063C
    ctx = {}
    RET = i16(olol_setWallType(413, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(413, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(95, ctx))
    -- 064A
    ::L064A::
    return RET
end

-- the subroutine at 064B
function M.level14_inf_sub_064B(a1, bp, sb, ra)
    local F = M.frame(1611)
    local c21, p20, p22
    local ctx = {}
    -- 064B
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    F.l1 = i16(RET)
    p22 = F.l1
    if ((((((((((F.l1) ~= (67)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (29)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L068F
        end
    -- 065B
    if ((((((F.l1) == (52)) and 1 or 0))) == 0) then
            goto L0663
        end
    -- 0660
    F.l1 = i16(0)
    p20 = F.l1
            goto L067D
    -- 0663
    ::L0663::
    if ((((((F.l1) == (30)) and 1 or 0))) == 0) then
            goto L066B
        end
    -- 0668
    F.l1 = i16(1)
    p20 = F.l1
            goto L067D
    -- 066B
    ::L066B::
    if ((((((F.l1) == (33)) and 1 or 0))) == 0) then
            goto L0673
        end
    -- 0670
    F.l1 = i16(2)
    p20 = F.l1
            goto L067D
    -- 0673
    ::L0673::
    if ((((((F.l1) == (34)) and 1 or 0))) == 0) then
            goto L067B
        end
    -- 0678
    F.l1 = i16(3)
    p20 = F.l1
            goto L067D
    -- 067B
    ::L067B::
    F.l1 = i16(4)
    p20 = F.l1
    -- 067D
    ::L067D::
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c21 = i16((p20) + (RET))
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(a1, -1, i16((p20) + (RET)), 5, ctx))
    p22 = p20
    -- 068F
    ::L068F::
    return RET
end

-- the subroutine at 0691
function M.level14_inf_sub_0691(bp, sb, ra)
    local F = M.frame(1681)
    local c23
    local ctx = {}
    -- 0691
    ctx = {}
    RET = i16(olol_getWallType(10, 2, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (49)) and 1 or 0))) == 0) then
            goto L06A2
        end
    -- 069D
    c23 = F.l1
    ctx = {}
    RET = i16(olol_setWallType(10, 2, 50, ctx))
    -- 06A2
    ::L06A2::
    if ((((((F.l1) == (50)) and 1 or 0))) == 0) then
            goto L06AC
        end
    -- 06A7
    c23 = F.l1
    ctx = {}
    RET = i16(olol_setWallType(10, 2, 49, ctx))
    -- 06AC
    ::L06AC::
    return RET
end

-- the subroutine at 06AE
function M.level14_inf_sub_06AE(bp, sb, ra)
    local F = M.frame(1710)
    local c4
    local ctx = {}
    -- 06AE
    ctx = {}
    RET = i16(olol_getWallType(10, 2, ctx))
    F.l1 = i16(i16((RET) - (48)))
    c4 = F.l1
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(160, 30, 199, 80, ctx))
    if ((RET) == 0) then
            goto L06C7
        end
    -- 06C2
    R[7] = i16(i16((c4) ~ (2)))
            goto L06D6
    -- 06C7
    ::L06C7::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(200, 30, 240, 80, ctx))
    if ((RET) == 0) then
            goto L06D6
        end
    -- 06D2
    R[7] = i16(i16((c4) ~ (1)))
    -- 06D6
    ::L06D6::
    ctx = {}
    RET = i16(olol_setWallType(995, 0, i16((48) + (R[7])), ctx))
    ctx = {}
    RET = i16(olol_setWallType(10, 2, i16((48) + (R[7])), ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    return RET
end

-- the subroutine at 06EA
function M.level14_inf_sub_06EA(bp, sb, ra)
    local F = M.frame(1770)
    local c23, v24, v25, v26, v27
    local ctx = {}
    -- 06EA
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (41)) and 1 or 0))) == 0) then
            goto L0708
        end
    -- 06F6
    c23 = F.l1
    ctx = {}
    RET = i16(olol_testGameFlag(294, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0706
        end
    -- 06FF
    ctx = {}
    RET = i16(olol_setGameFlag(294, 0, ctx))
    v24 = M.level14_inf_sub_0691((bp - 3), bp, 1798)
    -- 0706
    ::L0706::
    do
        return RET
    end
    -- 0708
    ::L0708::
    if ((((((F.l1) == (42)) and 1 or 0))) == 0) then
            goto L0736
        end
    -- 070D
    c23 = F.l1
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L0724
        end
    -- 0713
    ctx = {}
    RET = i16(olol_testGameFlag(294, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0723
        end
    -- 071C
    ctx = {}
    RET = i16(olol_setGameFlag(294, 1, ctx))
    v25 = M.level14_inf_sub_0691((bp - 3), bp, 1827)
    -- 0723
    ::L0723::
            goto L0734
    -- 0724
    ::L0724::
    ctx = {}
    RET = i16(olol_testGameFlag(294, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0734
        end
    -- 072D
    ctx = {}
    RET = i16(olol_setGameFlag(294, 0, ctx))
    v26 = M.level14_inf_sub_0691((bp - 3), bp, 1844)
    -- 0734
    ::L0734::
    do
        return RET
    end
    -- 0736
    ::L0736::
    if ((((((F.l1) == (43)) and 1 or 0))) == 0) then
            goto L074B
        end
    -- 073B
    c23 = F.l1
    ctx = {}
    RET = i16(olol_testGameFlag(294, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L074B
        end
    -- 0744
    ctx = {}
    RET = i16(olol_setGameFlag(294, 1, ctx))
    v27 = M.level14_inf_sub_0691((bp - 3), bp, 1867)
    -- 074B
    ::L074B::
    return RET
end

-- the subroutine at 074D
function M.level14_inf_sub_074D(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(1869)
    local c23
    local ctx = {}
    -- 074D
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L075F
        end
    -- 0756
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 14, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 075F
    ::L075F::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L077B
        end
    -- 076F
    c23 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c23
    RET = i16(olol_playCharacterScriptChat(1, 0, 13, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 077B
    ::L077B::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L0787
        end
    -- 0780
    c23 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L078D
    -- 0787
    ::L0787::
    c23 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 078D
    ::L078D::
    if ((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L07A8
        end
    -- 079E
    ctx = {}
    ctx[1] = c23
    RET = i16(olol_playCharacterScriptChat(1, 0, 12, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 07A8
    ::L07A8::
    if ((((((c23) == (245)) and 1 or 0))) == 0) then
            goto L07D8
        end
    -- 07AE
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L07C0
        end
    -- 07B3
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c23
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 07C0
    ::L07C0::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L07D7
        end
    -- 07C9
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c23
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
    -- 07D7
    ::L07D7::
            goto L07D9
    -- 07D8
    ::L07D8::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 07D9
    ::L07D9::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L07F0
        end
    -- 07DE
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L07E8
        end
    -- 07E3
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L07F0
    -- 07E8
    ::L07E8::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 07F0
    ::L07F0::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c23) == (a1)) and 1 or 0))) == 0) then
            goto L07FD
        end
    -- 07F8
    RET = i16(2)
    do
        return RET
    end
    -- 07FD
    ::L07FD::
    RET = i16(1)
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level14_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 0804
    ctx = {}
    RET = i16(olol_testGameFlag(46, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0813
        end
    -- 080C
    ctx = {}
    RET = i16(olol_pitDrop(1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(46, 0, ctx))
    -- 0813
    ::L0813::
    ctx = {}
    RET = i16(olol_loadSoundFile(288, ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(288, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, 8, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(297, ctx))
    if ((RET) == 0) then
            goto L0830
        end
    -- 082C
    ctx = {}
    RET = i16(olol_setScriptTimer(2, 90, ctx))
    -- 0830
    ::L0830::
    ctx = {}
    RET = i16(olol_testGameFlag(211, ctx))
    if ((RET) == 0) then
            goto L083E
        end
    -- 0837
    ctx = {}
    RET = i16(olol_setWallType(359, 1, 24, ctx))
            goto L0844
    -- 083E
    ::L083E::
    ctx = {}
    RET = i16(olol_setWallType(359, 1, 65, ctx))
    -- 0844
    ::L0844::
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level14_inf_f1025(bp, sb, ra)
    local v28, v29, v30, v31, v32, v33, v34
    local ctx = {}
    -- 0846
    ctx = {}
    RET = i16(olol_testGameFlag(130, ctx))
    if ((RET) == 0) then
            goto L0872
        end
    -- 084D
    v28 = M.level14_inf_sub_036A(253, 64, 64, 2, 4, (bp - 7), bp, 2133)
    -- 0855
    v29 = M.level14_inf_sub_035C(172, 128, 128, 1, 4, (bp - 7), bp, 2144)
    -- 0860
    v30 = M.level14_inf_sub_035C(357, 128, 128, 2, 4, (bp - 7), bp, 2155)
    -- 086B
    ctx = {}
    RET = i16(olol_setGameFlag(130, 0, ctx))
            goto L0877
    -- 0872
    ::L0872::
    ctx = {}
    RET = i16(olol_setGameFlag(130, 1, ctx))
    -- 0877
    ::L0877::
    v31 = M.level14_inf_sub_036A(370, 64, 64, 1, 4, (bp - 7), bp, 2175)
    -- 087F
    v32 = M.level14_inf_sub_036A(370, 64, 192, 1, 4, (bp - 7), bp, 2185)
    -- 0889
    v33 = M.level14_inf_sub_036A(195, 64, 192, 0, 4, (bp - 7), bp, 2195)
    -- 0893
    v34 = M.level14_inf_sub_036A(195, 192, 192, 0, 4, (bp - 7), bp, 2206)
    -- 089E
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level14_inf_f1026(bp, sb, ra)
    local F = M.frame(2209)
    local c4, p35, v36, v37, v38, v39
    local ctx = {}
    -- 08A1
    ctx = {}
    RET = i16(olol_testGameFlag(293, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L092F
        end
    -- 08AB
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(408, 0, ctx))
    if ((((((RET) == (29)) and 1 or 0))) == 0) then
            goto L08ED
        end
    -- 08BB
    ctx = {}
    RET = i16(olol_testGameFlag(291, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L08D1
        end
    -- 08C4
    ctx = {}
    RET = i16(olol_setWallType(408, -1, 30, ctx))
    ctx = {}
    RET = i16(olol_setWallType(472, -1, 30, ctx))
            goto L08ED
    -- 08D1
    ::L08D1::
    ctx = {}
    RET = i16(olol_setWallType(408, -1, 67, ctx))
    ctx = {}
    RET = i16(olol_setWallType(472, -1, 67, ctx))
    if ((((((((((c4) == (408)) and 1 or 0))) ~= 0) or ((((((c4) == (472)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08ED
        end
    -- 08E8
    ctx = {}
    RET = i16(olol_setGameFlag(290, 0, ctx))
    -- 08ED
    ::L08ED::
    ctx = {}
    RET = i16(olol_getWallType(507, 0, ctx))
    if ((((((RET) == (29)) and 1 or 0))) == 0) then
            goto L0929
        end
    -- 08F7
    ctx = {}
    RET = i16(olol_testGameFlag(292, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L090D
        end
    -- 0900
    ctx = {}
    RET = i16(olol_setWallType(507, -1, 30, ctx))
    ctx = {}
    RET = i16(olol_setWallType(509, -1, 30, ctx))
            goto L0929
    -- 090D
    ::L090D::
    ctx = {}
    RET = i16(olol_setWallType(507, -1, 67, ctx))
    ctx = {}
    RET = i16(olol_setWallType(509, -1, 67, ctx))
    if ((((((((((c4) == (507)) and 1 or 0))) ~= 0) or ((((((c4) == (509)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0929
        end
    -- 0924
    ctx = {}
    RET = i16(olol_setGameFlag(290, 0, ctx))
    -- 0929
    ::L0929::
    ctx = {}
    RET = i16(olol_setGameFlag(293, 0, ctx))
    p35 = c4
            goto L0934
    -- 092F
    ::L092F::
    ctx = {}
    RET = i16(olol_setGameFlag(293, 1, ctx))
    p35 = (F.l1 or 0)
    -- 0934
    ::L0934::
    v36 = M.level14_inf_sub_064B(408, (bp - 4), bp, 2360)
    -- 0938
    v37 = M.level14_inf_sub_064B(472, (bp - 4), bp, 2365)
    -- 093D
    v38 = M.level14_inf_sub_064B(507, (bp - 4), bp, 2370)
    -- 0942
    v39 = M.level14_inf_sub_064B(509, (bp - 4), bp, 2375)
    -- 0947
    return RET
end

-- the function 1027: the mask of the trigger 0xFFFF
function M.level14_inf_f1027(bp, sb, ra)
    local v40, v41
    local ctx = {}
    -- 094B
    ctx = {}
    RET = i16(olol_testGameFlag(290, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L095A
        end
    -- 0954
    v40 = M.level14_inf_sub_0445(10, 20, (bp - 4), bp, 2392)
    -- 0958
    do
        return RET
    end
    -- 095A
    ::L095A::
    ctx = {}
    RET = i16(olol_testGameFlag(297, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0966
        end
    -- 0963
    v41 = M.level14_inf_sub_0466((bp - 2), bp, 2405)
    -- 0965
    do
        return RET
    end
    -- 0966
    ::L0966::
    return RET
end

-- the function 428: the mask of the trigger 0x0040
function M.level14_inf_f428(bp, sb, ra)
    local ctx = {}
    -- 0968
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 0, ctx))
    ctx = {}
    ctx[1] = i16((0) | (4))
    ctx[2] = 0
    ctx[3] = -1
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    return RET
end

-- the function 335: the mask of the trigger 0x0040
function M.level14_inf_f335(bp, sb, ra)
    local ctx = {}
    -- 0976
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 2, ctx))
    ctx = {}
    ctx[1] = i16((0) | (4))
    ctx[2] = 2
    ctx[3] = -1
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    return RET
end

-- the function 236: the mask of the trigger 0x0040
function M.level14_inf_f236(bp, sb, ra)
    local ctx = {}
    -- 0984
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 4, ctx))
    ctx = {}
    ctx[1] = i16((0) | (4))
    ctx[2] = 4
    ctx[3] = -1
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    return RET
end

-- the function 427: the mask of the trigger 0x0040
function M.level14_inf_f427(bp, sb, ra)
    local ctx = {}
    -- 0992
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(427, -1, 0, ctx))
    return RET
end

-- the function 429: the mask of the trigger 0x0040
function M.level14_inf_f429(bp, sb, ra)
    local ctx = {}
    -- 099D
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(429, -1, 0, ctx))
    return RET
end

-- the function 367: the mask of the trigger 0x0040
function M.level14_inf_f367(bp, sb, ra)
    local ctx = {}
    -- 09A8
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(367, -1, 0, ctx))
    return RET
end

-- the function 303: the mask of the trigger 0x0040
function M.level14_inf_f303(bp, sb, ra)
    local ctx = {}
    -- 09B3
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(303, -1, 0, ctx))
    return RET
end

-- the function 235: the mask of the trigger 0x0040
function M.level14_inf_f235(bp, sb, ra)
    local ctx = {}
    -- 09BE
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(235, -1, 0, ctx))
    return RET
end

-- the function 237: the mask of the trigger 0x0040
function M.level14_inf_f237(bp, sb, ra)
    local ctx = {}
    -- 09C9
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(237, -1, 0, ctx))
    return RET
end

-- the function 489: the mask of the trigger 0x018A
function M.level14_inf_f489(bp, sb, ra)
    local v42
    local ctx = {}
    -- 09D4
    v42 = M.level14_inf_sub_0067(489, 0, (bp - 4), bp, 2521)
    -- 09D9
    if ((((((1) < (v42)) and 1 or 0))) == 0) then
            goto L09E9
        end
    -- 09DF
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(486, 1, 45, 54, ctx))
    -- 09E9
    ::L09E9::
    return RET
end

-- the function 248: the mask of the trigger 0x018A
function M.level14_inf_f248(bp, sb, ra)
    local c44, v43
    local ctx = {}
    -- 09EB
    v43 = M.level14_inf_sub_0067(248, 0, (bp - 4), bp, 2544)
    -- 09F0
    c44 = ((((v43) == (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(286, ctx))
    if ((((((c44) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0A08
        end
    -- 09FE
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(246, -1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(286, 1, ctx))
    -- 0A08
    ::L0A08::
    return RET
end

-- the function 419: the mask of the trigger 0x018A
function M.level14_inf_f419(bp, sb, ra)
    local F = M.frame(2570)
    local c23, v45, v46, v47
    local ctx = {}
    -- 0A0A
    v45 = M.level14_inf_sub_0067(419, 0, (bp - 5), bp, 2576)
    -- 0A10
    F.l1 = i16(v45)
    if ((((((1) < (F.l1)) and 1 or 0))) == 0) then
            goto L0A48
        end
    -- 0A18
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L0A35
        end
    -- 0A1D
    c23 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(451, 355, 15, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(420, 324, 15, 1, 0, 1, ctx))
            goto L0A38
    -- 0A35
    ::L0A35::
    c23 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 0A38
    ::L0A38::
    v46 = M.level14_inf_sub_0024(451, 15, 355, (bp - 6), bp, 2623)
    -- 0A3F
    v47 = M.level14_inf_sub_0024(420, 15, 324, (bp - 6), bp, 2631)
    -- 0A47
    -- 0A48
    ::L0A48::
    return RET
end

-- the function 411: the mask of the trigger 0x018A
function M.level14_inf_f411(bp, sb, ra)
    local v48, v49
    local ctx = {}
    -- 0A4B
    v48 = M.level14_inf_sub_0067(411, 0, (bp - 4), bp, 2640)
    -- 0A50
    v49 = M.level14_inf_sub_05FC((bp - 2), bp, 2643)
    -- 0A53
    return RET
end

-- the function 445: the mask of the trigger 0x0100
function M.level14_inf_f445(bp, sb, ra)
    local ctx = {}
    -- 0A55
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (232)) and 1 or 0))) == 0) then
            goto L0A64
        end
    -- 0A5F
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(246, 1, ctx))
    -- 0A64
    ::L0A64::
    return RET
end

-- the function 47: the mask of the trigger 0x0008
function M.level14_inf_f47(bp, sb, ra)
    local c3
    local ctx = {}
    -- 0A66
    ctx = {}
    RET = i16(olol_getWallType(49, 3, ctx))
    c3 = ((((RET) == (28)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(995, 0, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (50)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0A7C
        end
    -- 0A78
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(47, -1, ctx))
    -- 0A7C
    ::L0A7C::
    return RET
end

-- the function 406: the mask of the trigger 0x0002
function M.level14_inf_f406(bp, sb, ra)
    local ctx = {}
    -- 0A7E
    ctx = {}
    RET = i16(olol_getWallType(374, 2, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0A8D
        end
    -- 0A88
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 20, ctx))
    -- 0A8D
    ::L0A8D::
    return RET
end

-- the function 438: the mask of the trigger 0x0002
function M.level14_inf_f438(bp, sb, ra)
    local v50
    local ctx = {}
    -- 0A8F
    v50 = M.level14_inf_sub_0337(-1, 3, 285, 0, -10, (bp - 7), bp, 2711)
    -- 0A97
    return RET
end

-- the function 374: the mask of the trigger 0x0020
function M.level14_inf_f374(bp, sb, ra)
    local c51
    local ctx = {}
    -- 0A9A
    ctx = {}
    RET = i16(olol_getWallType(374, 2, ctx))
    if ((((((((((RET) ~= (0)) and 1 or 0))) ~= 0) and ((((((R[2]) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0AEF
        end
    -- 0AA8
    ctx = {}
    RET = i16(olol_setWallType(374, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (406)) and 1 or 0))) == 0) then
            goto L0ACD
        end
    -- 0ABA
    ctx = {}
    RET = i16(olol_gasExplosion(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 11, ctx))
    c51 = i16((RET) + (24))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (24)), -32768, 0, 2, ctx))
            goto L0AEF
    -- 0ACD
    ::L0ACD::
    if ((((((R[7]) == (438)) and 1 or 0))) == 0) then
            goto L0AE6
        end
    -- 0AD3
    ctx = {}
    RET = i16(olol_gasExplosion(1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 11, ctx))
    c51 = i16((RET) + (9))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (9)), -32768, 0, 2, ctx))
            goto L0AEF
    -- 0AE6
    ::L0AE6::
    if ((((((R[7]) == (470)) and 1 or 0))) == 0) then
            goto L0AEF
        end
    -- 0AEC
    ctx = {}
    RET = i16(olol_gasExplosion(2, ctx))
    -- 0AEF
    ::L0AEF::
    return RET
end

-- the function 376: the mask of the trigger 0x018A
function M.level14_inf_f376(bp, sb, ra)
    local v52
    local ctx = {}
    -- 0AF1
    v52 = M.level14_inf_sub_04BF(376, 1, (bp - 4), bp, 2806)
    -- 0AF6
    return RET
end

-- the function 440: the mask of the trigger 0x018A
function M.level14_inf_f440(bp, sb, ra)
    local v53
    local ctx = {}
    -- 0AF9
    v53 = M.level14_inf_sub_04BF(440, 1, (bp - 4), bp, 2814)
    -- 0AFE
    return RET
end

-- the function 504: the mask of the trigger 0x018A
function M.level14_inf_f504(bp, sb, ra)
    local v54
    local ctx = {}
    -- 0B01
    v54 = M.level14_inf_sub_04BF(504, 3, (bp - 4), bp, 2822)
    -- 0B06
    return RET
end

-- the function 506: the mask of the trigger 0x018A
function M.level14_inf_f506(bp, sb, ra)
    local v55
    local ctx = {}
    -- 0B09
    v55 = M.level14_inf_sub_04BF(506, 2, (bp - 4), bp, 2830)
    -- 0B0E
    return RET
end

-- the function 508: the mask of the trigger 0x018A
function M.level14_inf_f508(bp, sb, ra)
    local v56
    local ctx = {}
    -- 0B11
    v56 = M.level14_inf_sub_04BF(508, 2, (bp - 4), bp, 2838)
    -- 0B16
    return RET
end

-- the function 408: the mask of the trigger 0x000A
function M.level14_inf_f408(bp, sb, ra)
    local v57
    local ctx = {}
    -- 0B19
    v57 = M.level14_inf_sub_0561((bp - 2), bp, 2843)
    -- 0B1B
    return RET
end

-- the function 472: the mask of the trigger 0x000A
function M.level14_inf_f472(bp, sb, ra)
    local v58
    local ctx = {}
    -- 0B1D
    v58 = M.level14_inf_sub_0561((bp - 2), bp, 2847)
    -- 0B1F
    return RET
end

-- the function 507: the mask of the trigger 0x000A
function M.level14_inf_f507(bp, sb, ra)
    local v59
    local ctx = {}
    -- 0B21
    v59 = M.level14_inf_sub_0561((bp - 2), bp, 2851)
    -- 0B23
    return RET
end

-- the function 509: the mask of the trigger 0x000A
function M.level14_inf_f509(bp, sb, ra)
    local v60
    local ctx = {}
    -- 0B25
    v60 = M.level14_inf_sub_0561((bp - 2), bp, 2855)
    -- 0B27
    return RET
end

-- the function 231: the mask of the trigger 0x0400
function M.level14_inf_f231(bp, sb, ra)
    local v61
    local ctx = {}
    -- 0B29
    v61 = M.level14_inf_sub_0222((bp - 2), bp, 2859)
    -- 0B2B
    return RET
end

-- the function 263: the mask of the trigger 0x0040
function M.level14_inf_f263(bp, sb, ra)
    local v62
    local ctx = {}
    -- 0B2D
    v62 = M.level14_inf_sub_0222((bp - 2), bp, 2863)
    -- 0B2F
    return RET
end

-- the function 240: the mask of the trigger 0x0400
function M.level14_inf_f240(bp, sb, ra)
    local v63
    local ctx = {}
    -- 0B31
    v63 = M.level14_inf_sub_0279((bp - 2), bp, 2867)
    -- 0B33
    return RET
end

-- the function 272: the mask of the trigger 0x0040
function M.level14_inf_f272(bp, sb, ra)
    local v64
    local ctx = {}
    -- 0B35
    v64 = M.level14_inf_sub_0279((bp - 2), bp, 2871)
    -- 0B37
    return RET
end

-- the function 112: the mask of the trigger 0x0400
function M.level14_inf_f112(bp, sb, ra)
    local v65
    local ctx = {}
    -- 0B39
    v65 = M.level14_inf_sub_02DE((bp - 2), bp, 2875)
    -- 0B3B
    return RET
end

-- the function 144: the mask of the trigger 0x0040
function M.level14_inf_f144(bp, sb, ra)
    local v66
    local ctx = {}
    -- 0B3D
    v66 = M.level14_inf_sub_02DE((bp - 2), bp, 2879)
    -- 0B3F
    return RET
end

-- the function 329: the mask of the trigger 0x0040
function M.level14_inf_f329(bp, sb, ra)
    local v67
    local ctx = {}
    -- 0B41
    v67 = M.level14_inf_sub_074D(176, 297, -1, 0, 0, 0, (bp - 8), bp, 2891)
    -- 0B4B
    if ((v67) == 0) then
            goto L0B58
        end
    -- 0B4F
    ctx = {}
    RET = i16(olol_setWallType(361, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 0B58
    ::L0B58::
    return RET
end

-- the function 292: the mask of the trigger 0x0040
function M.level14_inf_f292(bp, sb, ra)
    local v68
    local ctx = {}
    -- 0B5A
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0B6C
        end
    -- 0B60
    v68 = M.level14_inf_sub_074D(177, 291, 0, -2, 0, 0, (bp - 8), bp, 2922)
    -- 0B6A
    do
        return RET
    end
    -- 0B6C
    ::L0B6C::
    return RET
end

-- the function 355: the mask of the trigger 0x0083
function M.level14_inf_f355(bp, sb, ra)
    local v69
    local ctx = {}
    -- 0B6E
    v69 = M.level14_inf_sub_03CB(355, 323, 2, 13, 259, (bp - 7), bp, 2936)
    -- 0B78
    return RET
end

-- the function 359: the mask of the trigger 0x00C3
function M.level14_inf_f359(bp, sb, ra)
    local v70
    local ctx = {}
    -- 0B7B
    ctx = {}
    RET = i16(olol_getWallType(359, 1, ctx))
    if ((((((RET) ~= (65)) and 1 or 0))) == 0) then
            goto L0B91
        end
    -- 0B85
    v70 = M.level14_inf_sub_03CB(359, 360, 3, 15, 262, (bp - 7), bp, 2959)
    -- 0B8F
            goto L0BA1
    -- 0B91
    ::L0B91::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 360, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 19, ctx))
    -- 0BA1
    ::L0BA1::
    return RET
end

-- the function 451: the mask of the trigger 0x0082
function M.level14_inf_f451(bp, sb, ra)
    local v71
    local ctx = {}
    -- 0BA3
    v71 = M.level14_inf_sub_0413(451, 355, (bp - 4), bp, 2985)
    -- 0BA9
    return RET
end

-- the function 420: the mask of the trigger 0x0082
function M.level14_inf_f420(bp, sb, ra)
    local v72
    local ctx = {}
    -- 0BAC
    v72 = M.level14_inf_sub_0413(420, 324, (bp - 4), bp, 2994)
    -- 0BB2
    return RET
end

-- the function 182: the mask of the trigger 0x0082
function M.level14_inf_f182(bp, sb, ra)
    local v73
    local ctx = {}
    -- 0BB5
    v73 = M.level14_inf_sub_0413(182, 54, (bp - 4), bp, 3002)
    -- 0BBA
    return RET
end

-- the function 181: the mask of the trigger 0x0082
function M.level14_inf_f181(bp, sb, ra)
    local v74
    local ctx = {}
    -- 0BBD
    v74 = M.level14_inf_sub_0413(181, 53, (bp - 4), bp, 3010)
    -- 0BC2
    return RET
end

-- the function 379: the mask of the trigger 0x0040
function M.level14_inf_f379(bp, sb, ra)
    local v75
    local ctx = {}
    -- 0BC5
    v75 = M.level14_inf_sub_05FC((bp - 2), bp, 3015)
    -- 0BC7
    return RET
end

-- the function 149: the mask of the trigger 0x0040
function M.level14_inf_f149(bp, sb, ra)
    local v76
    local ctx = {}
    -- 0BC9
    ctx = {}
    RET = i16(olol_setWallType(181, -1, 38, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    R[0] = i16(2)
    v76 = M.level14_inf_sub_0413(181, 53, (bp - 4), bp, 3033)
    -- 0BD9
    return RET
end

-- the function 6: the mask of the trigger 0x0040
function M.level14_inf_f6(bp, sb, ra)
    local c3
    local ctx = {}
    -- 0BDC
    ctx = {}
    RET = i16(olol_getWallType(6, 2, ctx))
    c3 = ((((RET) == (28)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(42, 0, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (35)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0BF6
        end
    -- 0BED
    ctx = {}
    RET = i16(olol_setGameFlag(295, 1, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(37, -1, ctx))
    -- 0BF6
    ::L0BF6::
    return RET
end

-- the function 49: the mask of the trigger 0x8040
function M.level14_inf_f49(bp, sb, ra)
    local c3, v77, v78
    local ctx = {}
    -- 0BF8
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0C15
        end
    -- 0BFD
    ctx = {}
    RET = i16(olol_testGameFlag(297, ctx))
    c3 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(49, 3, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (28)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C14
        end
    -- 0C0E
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(47, -1, ctx))
    v77 = M.level14_inf_sub_0466((bp - 2), bp, 3092)
    -- 0C14
    ::L0C14::
            goto L0C41
    -- 0C15
    ::L0C15::
    ctx = {}
    RET = i16(olol_getWallType(49, 3, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L0C24
        end
    -- 0C1E
    ctx = {}
    RET = i16(olol_setWallType(49, 3, 28, ctx))
            goto L0C29
    -- 0C24
    ::L0C24::
    ctx = {}
    RET = i16(olol_setWallType(49, 3, 27, ctx))
    -- 0C29
    ::L0C29::
    v78 = M.level14_inf_sub_0466((bp - 2), bp, 3115)
    -- 0C2B
    ctx = {}
    RET = i16(olol_getWallType(49, 3, ctx))
    c3 = ((((RET) == (28)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(995, 0, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (50)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C41
        end
    -- 0C3D
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(47, -1, ctx))
    -- 0C41
    ::L0C41::
    return RET
end

-- the function 413: the mask of the trigger 0x0083
function M.level14_inf_f413(bp, sb, ra)
    local v79
    local ctx = {}
    -- 0C43
    ctx = {}
    RET = i16(olol_getWallType(413, 3, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0C56
        end
    -- 0C4D
    v79 = M.level14_inf_sub_0379(413, 12, 246, 1, (bp - 6), bp, 3157)
    -- 0C55
    -- 0C56
    ::L0C56::
    return RET
end

-- the function 162: the mask of the trigger 0x0040
function M.level14_inf_f162(bp, sb, ra)
    local v80
    local ctx = {}
    -- 0C58
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    ctx = {}
    RET = i16(olol_getWallType(131, 2, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0C71
        end
    -- 0C65
    ctx = {}
    RET = i16(olol_getWallType(162, 2, ctx))
    if ((((((RET) == (31)) and 1 or 0))) == 0) then
            goto L0C71
        end
    -- 0C6F
    v80 = M.level14_inf_sub_0488((bp - 2), bp, 3185)
    -- 0C71
    ::L0C71::
    return RET
end

-- the function 131: the mask of the trigger 0x0040
function M.level14_inf_f131(bp, sb, ra)
    local c3, c81, v82
    local ctx = {}
    -- 0C73
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    ctx = {}
    RET = i16(olol_getWallType(131, 2, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0CA5
        end
    -- 0C80
    ctx = {}
    RET = i16(olol_getWallType(162, 1, ctx))
    c3 = ((((RET) ~= (32)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(164, 3, ctx))
    c81 = ((((c3) ~= 0) or ((((((RET) ~= (32)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(131, 2, ctx))
    if ((((((c81) ~= 0) or ((((((RET) == (31)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C9F
        end
    -- 0C9C
    v82 = M.level14_inf_sub_0488((bp - 2), bp, 3230)
    -- 0C9E
            goto L0CA5
    -- 0C9F
    ::L0C9F::
    ctx = {}
    RET = i16(olol_setWallType(131, -1, 0, ctx))
    -- 0CA5
    ::L0CA5::
    return RET
end

-- the function 164: the mask of the trigger 0x0040
function M.level14_inf_f164(bp, sb, ra)
    local c3, v83
    local ctx = {}
    -- 0CA7
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    ctx = {}
    RET = i16(olol_getWallType(131, 2, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0CC9
        end
    -- 0CB4
    ctx = {}
    RET = i16(olol_getWallType(162, 1, ctx))
    c3 = ((((RET) ~= (32)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(164, 3, ctx))
    if ((((((c3) ~= 0) or ((((((RET) == (31)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0CC9
        end
    -- 0CC7
    v83 = M.level14_inf_sub_0488((bp - 2), bp, 3273)
    -- 0CC9
    ::L0CC9::
    return RET
end

-- the function 48: the mask of the trigger 0x0002
function M.level14_inf_f48(bp, sb, ra)
    local c84, v85
    local ctx = {}
    -- 0CCB
    ctx = {}
    RET = i16(olol_setGameFlag(296, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(297, ctx))
    c84 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(47, 1, ctx))
    if ((((((c84) ~= 0) and ((((((RET) ~= (12)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0CE3
        end
    -- 0CE1
    v85 = M.level14_inf_sub_0466((bp - 2), bp, 3299)
    -- 0CE3
    ::L0CE3::
    return RET
end

-- the function 10: the mask of the trigger 0x0040
function M.level14_inf_f10(bp, sb, ra)
    local v86, v87
    local ctx = {}
    -- 0CE5
    v86 = M.level14_inf_sub_06AE((bp - 2), bp, 3303)
    -- 0CE7
    v87 = M.level14_inf_sub_0592((bp - 2), bp, 3305)
    -- 0CE9
    return RET
end

-- the function 41: the mask of the trigger 0x0002
function M.level14_inf_f41(bp, sb, ra)
    local v88
    local ctx = {}
    -- 0CEB
    v88 = M.level14_inf_sub_06EA((bp - 2), bp, 3309)
    -- 0CED
    return RET
end

-- the function 43: the mask of the trigger 0x0002
function M.level14_inf_f43(bp, sb, ra)
    local v89
    local ctx = {}
    -- 0CEF
    v89 = M.level14_inf_sub_06EA((bp - 2), bp, 3313)
    -- 0CF1
    return RET
end

-- the function 42: the mask of the trigger 0x418B
function M.level14_inf_f42(bp, sb, ra)
    local v90, v91
    local ctx = {}
    -- 0CF3
    if ((((((((((R[0]) == (16384)) and 1 or 0))) ~= 0) or ((((((R[0]) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0D00
        end
    -- 0CFD
    v90 = M.level14_inf_sub_06EA((bp - 2), bp, 3327)
    -- 0CFF
            goto L0D02
    -- 0D00
    ::L0D00::
    v91 = M.level14_inf_sub_0592((bp - 2), bp, 3330)
    -- 0D02
    ::L0D02::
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
    { name = "level14_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level14_inf_sub_0024", kind = "subroutine", index = 36, formals = 3, frame = 3 },
    { name = "level14_inf_sub_0067", kind = "subroutine", index = 103, formals = 2, frame = 3 },
    { name = "level14_inf_sub_00A7", kind = "subroutine", index = 167, formals = 10, frame = 3 },
    { name = "level14_inf_sub_0222", kind = "subroutine", index = 546, formals = 0, frame = 3 },
    { name = "level14_inf_sub_0279", kind = "subroutine", index = 633, formals = 0, frame = 3 },
    { name = "level14_inf_sub_02DE", kind = "subroutine", index = 734, formals = 0, frame = 3 },
    { name = "level14_inf_sub_0337", kind = "subroutine", index = 823, formals = 5, frame = 3 },
    { name = "level14_inf_sub_035C", kind = "subroutine", index = 860, formals = 5, frame = 3 },
    { name = "level14_inf_sub_036A", kind = "subroutine", index = 874, formals = 5, frame = 3 },
    { name = "level14_inf_sub_0379", kind = "subroutine", index = 889, formals = 4, frame = 3 },
    { name = "level14_inf_sub_03CB", kind = "subroutine", index = 971, formals = 5, frame = 3 },
    { name = "level14_inf_sub_0413", kind = "subroutine", index = 1043, formals = 2, frame = 3 },
    { name = "level14_inf_sub_0445", kind = "subroutine", index = 1093, formals = 2, frame = 3 },
    { name = "level14_inf_sub_0466", kind = "subroutine", index = 1126, formals = 0, frame = 3 },
    { name = "level14_inf_sub_0488", kind = "subroutine", index = 1160, formals = 0, frame = 3 },
    { name = "level14_inf_sub_04BF", kind = "subroutine", index = 1215, formals = 2, frame = 3 },
    { name = "level14_inf_sub_0561", kind = "subroutine", index = 1377, formals = 0, frame = 3 },
    { name = "level14_inf_sub_0592", kind = "subroutine", index = 1426, formals = 0, frame = 3 },
    { name = "level14_inf_sub_05FC", kind = "subroutine", index = 1532, formals = 0, frame = 3 },
    { name = "level14_inf_sub_064B", kind = "subroutine", index = 1611, formals = 1, frame = 3 },
    { name = "level14_inf_sub_0691", kind = "subroutine", index = 1681, formals = 0, frame = 3 },
    { name = "level14_inf_sub_06AE", kind = "subroutine", index = 1710, formals = 0, frame = 3 },
    { name = "level14_inf_sub_06EA", kind = "subroutine", index = 1770, formals = 0, frame = 3 },
    { name = "level14_inf_sub_074D", kind = "subroutine", index = 1869, formals = 6, frame = 3 },
    { name = "level14_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level14_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level14_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level14_inf_f1027", kind = "function", index = 1027, formals = 0, frame = 3 },
    { name = "level14_inf_f428", kind = "function", index = 428, formals = 0, frame = 3 },
    { name = "level14_inf_f335", kind = "function", index = 335, formals = 0, frame = 3 },
    { name = "level14_inf_f236", kind = "function", index = 236, formals = 0, frame = 3 },
    { name = "level14_inf_f427", kind = "function", index = 427, formals = 0, frame = 3 },
    { name = "level14_inf_f429", kind = "function", index = 429, formals = 0, frame = 3 },
    { name = "level14_inf_f367", kind = "function", index = 367, formals = 0, frame = 3 },
    { name = "level14_inf_f303", kind = "function", index = 303, formals = 0, frame = 3 },
    { name = "level14_inf_f235", kind = "function", index = 235, formals = 0, frame = 3 },
    { name = "level14_inf_f237", kind = "function", index = 237, formals = 0, frame = 3 },
    { name = "level14_inf_f489", kind = "function", index = 489, formals = 0, frame = 3 },
    { name = "level14_inf_f248", kind = "function", index = 248, formals = 0, frame = 3 },
    { name = "level14_inf_f419", kind = "function", index = 419, formals = 0, frame = 3 },
    { name = "level14_inf_f411", kind = "function", index = 411, formals = 0, frame = 3 },
    { name = "level14_inf_f445", kind = "function", index = 445, formals = 0, frame = 3 },
    { name = "level14_inf_f47", kind = "function", index = 47, formals = 0, frame = 3 },
    { name = "level14_inf_f406", kind = "function", index = 406, formals = 0, frame = 3 },
    { name = "level14_inf_f438", kind = "function", index = 438, formals = 0, frame = 3 },
    { name = "level14_inf_f374", kind = "function", index = 374, formals = 0, frame = 3 },
    { name = "level14_inf_f376", kind = "function", index = 376, formals = 0, frame = 3 },
    { name = "level14_inf_f440", kind = "function", index = 440, formals = 0, frame = 3 },
    { name = "level14_inf_f504", kind = "function", index = 504, formals = 0, frame = 3 },
    { name = "level14_inf_f506", kind = "function", index = 506, formals = 0, frame = 3 },
    { name = "level14_inf_f508", kind = "function", index = 508, formals = 0, frame = 3 },
    { name = "level14_inf_f408", kind = "function", index = 408, formals = 0, frame = 3 },
    { name = "level14_inf_f472", kind = "function", index = 472, formals = 0, frame = 3 },
    { name = "level14_inf_f507", kind = "function", index = 507, formals = 0, frame = 3 },
    { name = "level14_inf_f509", kind = "function", index = 509, formals = 0, frame = 3 },
    { name = "level14_inf_f231", kind = "function", index = 231, formals = 0, frame = 3 },
    { name = "level14_inf_f263", kind = "function", index = 263, formals = 0, frame = 3 },
    { name = "level14_inf_f240", kind = "function", index = 240, formals = 0, frame = 3 },
    { name = "level14_inf_f272", kind = "function", index = 272, formals = 0, frame = 3 },
    { name = "level14_inf_f112", kind = "function", index = 112, formals = 0, frame = 3 },
    { name = "level14_inf_f144", kind = "function", index = 144, formals = 0, frame = 3 },
    { name = "level14_inf_f329", kind = "function", index = 329, formals = 0, frame = 3 },
    { name = "level14_inf_f292", kind = "function", index = 292, formals = 0, frame = 3 },
    { name = "level14_inf_f355", kind = "function", index = 355, formals = 0, frame = 3 },
    { name = "level14_inf_f359", kind = "function", index = 359, formals = 0, frame = 3 },
    { name = "level14_inf_f451", kind = "function", index = 451, formals = 0, frame = 3 },
    { name = "level14_inf_f420", kind = "function", index = 420, formals = 0, frame = 3 },
    { name = "level14_inf_f182", kind = "function", index = 182, formals = 0, frame = 3 },
    { name = "level14_inf_f181", kind = "function", index = 181, formals = 0, frame = 3 },
    { name = "level14_inf_f379", kind = "function", index = 379, formals = 0, frame = 3 },
    { name = "level14_inf_f149", kind = "function", index = 149, formals = 0, frame = 3 },
    { name = "level14_inf_f6", kind = "function", index = 6, formals = 0, frame = 3 },
    { name = "level14_inf_f49", kind = "function", index = 49, formals = 0, frame = 3 },
    { name = "level14_inf_f413", kind = "function", index = 413, formals = 0, frame = 3 },
    { name = "level14_inf_f162", kind = "function", index = 162, formals = 0, frame = 3 },
    { name = "level14_inf_f131", kind = "function", index = 131, formals = 0, frame = 3 },
    { name = "level14_inf_f164", kind = "function", index = 164, formals = 0, frame = 3 },
    { name = "level14_inf_f48", kind = "function", index = 48, formals = 0, frame = 3 },
    { name = "level14_inf_f10", kind = "function", index = 10, formals = 0, frame = 3 },
    { name = "level14_inf_f41", kind = "function", index = 41, formals = 0, frame = 3 },
    { name = "level14_inf_f43", kind = "function", index = 43, formals = 0, frame = 3 },
    { name = "level14_inf_f42", kind = "function", index = 42, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "PGAS",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [1026] = 65535,
    [1027] = 65535,
    [428] = 64,
    [335] = 64,
    [236] = 64,
    [427] = 64,
    [429] = 64,
    [367] = 64,
    [303] = 64,
    [235] = 64,
    [237] = 64,
    [489] = 394,
    [248] = 394,
    [419] = 394,
    [411] = 394,
    [445] = 256,
    [47] = 8,
    [406] = 2,
    [438] = 2,
    [374] = 32,
    [376] = 394,
    [440] = 394,
    [504] = 394,
    [506] = 394,
    [508] = 394,
    [408] = 10,
    [472] = 10,
    [507] = 10,
    [509] = 10,
    [231] = 1024,
    [263] = 64,
    [240] = 1024,
    [272] = 64,
    [112] = 1024,
    [144] = 64,
    [329] = 64,
    [292] = 64,
    [355] = 131,
    [359] = 195,
    [451] = 130,
    [420] = 130,
    [182] = 130,
    [181] = 130,
    [379] = 64,
    [149] = 64,
    [6] = 64,
    [49] = 32832,
    [413] = 131,
    [162] = 64,
    [131] = 64,
    [164] = 64,
    [48] = 2,
    [10] = 64,
    [41] = 2,
    [43] = 2,
    [42] = 16779,
}

return M
