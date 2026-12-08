-- Lands of Lore: the script LEVEL5.INF (the pack L05.PAK)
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
function M.level5_inf_main(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(0)
    local c1, c2, c3
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L000D
        end
    -- 0009
    RET = i16(0)
    do
        return RET
    end
    -- 000D
    ::L000D::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c1 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L010A
        end
    -- 0019
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c1) == (53)) and 1 or 0))) ~= 0) or ((((((c1) == (73)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00C3
        end
    -- 002B
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L0077
        end
    -- 0031
    if ((a4) == 0) then
            goto L006A
        end
    -- 0034
    c2 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0056
        end
    -- 003D
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c1) == (53)) and 1 or 0))) == 0) then
            goto L004B
        end
    -- 0045
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
            goto L0050
    -- 004B
    ::L004B::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    -- 0050
    ::L0050::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0065
    -- 0056
    ::L0056::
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
    -- 0065
    ::L0065::
    RET = i16(0)
    do
        return RET
    end
    -- 006A
    ::L006A::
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
    -- 0077
    ::L0077::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L0099
        end
    -- 007C
    c2 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c1) == (53)) and 1 or 0))) == 0) then
            goto L008B
        end
    -- 0085
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
            goto L0090
    -- 008B
    ::L008B::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    -- 0090
    ::L0090::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0099
    ::L0099::
    c2 = F.l2
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((c1) == (53)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00AF
        end
    -- 00A5
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L00B4
    -- 00AF
    ::L00AF::
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(1, 0, 1, ctx))
    -- 00B4
    ::L00B4::
    if ((((((0) < (c2)) and 1 or 0))) == 0) then
            goto L00BE
        end
    -- 00B9
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 00BE
    ::L00BE::
    RET = i16(0)
    do
        return RET
    end
    -- 00C3
    ::L00C3::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L00D2
        end
    -- 00C8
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
    -- 00D2
    ::L00D2::
    c2 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L00F1
        end
    -- 00DD
    if ((((((c1) == (72)) and 1 or 0))) == 0) then
            goto L00E8
        end
    -- 00E2
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(1, 0, 2, ctx))
            goto L00ED
    -- 00E8
    ::L00E8::
    ctx = {}
    ctx[1] = c2
    RET = i16(olol_playCharacterScriptChat(1, 0, 3, ctx))
    -- 00ED
    ::L00ED::
    RET = i16(0)
    do
        return RET
    end
    -- 00F1
    ::L00F1::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L00FE
        end
    -- 00F8
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L0105
    -- 00FE
    ::L00FE::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 0105
    ::L0105::
    RET = i16(R[7])
    do
        return RET
    end
    -- 010A
    ::L010A::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L017D
        end
    -- 0110
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L017D
        end
    -- 0119
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L0158
        end
    -- 0126
    if ((((((c1) == (53)) and 1 or 0))) == 0) then
            goto L0149
        end
    -- 012B
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L013F
        end
    -- 0130
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0148
    -- 013F
    ::L013F::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 73, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0148
    ::L0148::
            goto L0157
    -- 0149
    ::L0149::
    if ((((((c1) == (72)) and 1 or 0))) == 0) then
            goto L0157
        end
    -- 014E
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0157
    ::L0157::
            goto L015F
    -- 0158
    ::L0158::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    -- 015F
    ::L015F::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c3 = ((((RET) ~= (53)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L017A
        end
    -- 0170
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L017D
    -- 017A
    ::L017A::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 017D
    ::L017D::
    RET = i16(0)
    return RET
end

-- the subroutine at 0183
function M.level5_inf_sub_0183(a1, bp, sb, ra)
    local ctx = {}
    -- 0183
    if ((((((a1) == (4)) and 1 or 0))) == 0) then
            goto L0191
        end
    -- 0188
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 4, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(10, ctx))
    do
        return RET
    end
    -- 0191
    ::L0191::
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L019D
        end
    -- 0196
    ctx = {}
    RET = i16(olol_createHandItem(245, 0, 0, ctx))
    do
        return RET
    end
    -- 019D
    ::L019D::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L01BA
        end
    -- 01A2
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L01B3
        end
    -- 01AC
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L01B9
    -- 01B3
    ::L01B3::
    ctx = {}
    RET = i16(olol_createHandItem(262, 1, 0, ctx))
    -- 01B9
    ::L01B9::
    do
        return RET
    end
    -- 01BA
    ::L01BA::
    if ((((((a1) == (3)) and 1 or 0))) == 0) then
            goto L01DC
        end
    -- 01BF
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L01D0
        end
    -- 01C9
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L01D6
    -- 01D0
    ::L01D0::
    ctx = {}
    RET = i16(olol_createHandItem(216, 0, 0, ctx))
    -- 01D6
    ::L01D6::
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    -- 01DC
    ::L01DC::
    return RET
end

-- the subroutine at 01DD
function M.level5_inf_sub_01DD(bp, sb, ra)
    local F = M.frame(477)
    local c5, c6, v4, v7
    local ctx = {}
    -- 01DD
    v4 = M.level5_inf_main(32, 1, 167, 0, 0, 1, 1, 4, 992, 117, (bp - 13), bp, 492)
    -- 01EC
    F.l1 = i16(v4)
    if ((((((F.l1) ~= (0)) and 1 or 0))) == 0) then
            goto L01F8
        end
    -- 01F4
    c5 = F.l1
    c6 = F.l1
    v7 = M.level5_inf_sub_0183(c5, (bp - 4), bp, 503)
    -- 01F7
    -- 01F8
    ::L01F8::
    return RET
end

-- the subroutine at 01FA
function M.level5_inf_sub_01FA(a1, a2, bp, sb, ra)
    local c3
    local ctx = {}
    -- 01FA
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c3 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c3) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L021F
        end
    -- 020A
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (35)) and 1 or 0))) == 0) then
            goto L021B
        end
    -- 0213
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 36, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    -- 021B
    ::L021B::
    RET = i16(1)
    do
        return RET
    end
    -- 021F
    ::L021F::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (36)) and 1 or 0))) == 0) then
            goto L0230
        end
    -- 0228
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 35, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    -- 0230
    ::L0230::
    RET = i16(0)
    return RET
end

-- the subroutine at 0234
function M.level5_inf_sub_0234(bp, sb, ra)
    local c10, c5, v8, v9
    local ctx = {}
    -- 0234
    v8 = M.level5_inf_sub_01FA(100, 1, (bp - 4), bp, 568)
    -- 0238
    c5 = v8
    v9 = M.level5_inf_sub_01FA(102, 0, (bp - 5), bp, 574)
    -- 023E
    if ((((((c5) ~= 0) and (((((v9) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0297
        end
    -- 0244
    ctx = {}
    RET = i16(olol_getWallType(69, 2, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0296
        end
    -- 024D
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(69, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(38, ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_testGameFlag(119, ctx))
    if ((((((c10) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0296
        end
    -- 0262
    ctx = {}
    ctx[1] = 2
    ctx[2] = 0
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(259, 64, 128, 0, 1, 1, 4, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(259, 192, 128, 0, 1, 0, 4, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(189, ctx))
    if ((RET) == 0) then
            goto L0292
        end
    -- 0283
    ctx = {}
    ctx[1] = 1
    ctx[2] = 3
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(260, 128, 128, 3, 1, 0, 4, ctx))
    -- 0292
    ::L0292::
    ctx = {}
    RET = i16(olol_setGameFlag(119, 1, ctx))
    -- 0296
    ::L0296::
            goto L02A8
    -- 0297
    ::L0297::
    ctx = {}
    RET = i16(olol_getWallType(69, 2, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L02A8
        end
    -- 02A0
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(69, -1, 1, ctx))
    -- 02A8
    ::L02A8::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level5_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 02AA
    ctx = {}
    RET = i16(olol_setMusicTrack(268, ctx))
    return RET
end

-- the function 261: the mask of the trigger 0x0083
function M.level5_inf_f261(bp, sb, ra)
    local ctx = {}
    -- 02B0
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((R[0]) == (1)) and 1 or 0))) ~= 0) and ((((((RET) ~= (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02D0
        end
    -- 02BA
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
    RET = i16(olol_setGlobalVar(0, 0, 260, ctx))
    do
        return RET
    end
    -- 02D0
    ::L02D0::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L02E1
        end
    -- 02D5
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L02E0
        end
    -- 02DB
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 02E0
    ::L02E0::
    do
        return RET
    end
    -- 02E1
    ::L02E1::
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L02F1
        end
    -- 02E7
    ctx = {}
    RET = i16(olol_moveBlockObjects(261, 97, 2, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 02F1
    ::L02F1::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0300
        end
    -- 02F6
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(2, 97, 1, ctx))
    -- 0300
    ::L0300::
    return RET
end

-- the function 132: the mask of the trigger 0x0040
function M.level5_inf_f132(bp, sb, ra)
    local ctx = {}
    -- 0302
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L032E
        end
    -- 0308
    ctx = {}
    RET = i16(olol_getWallType(132, 1, ctx))
    if ((((((RET) == (30)) and 1 or 0))) == 0) then
            goto L031F
        end
    -- 0312
    ctx = {}
    RET = i16(olol_setWallType(165, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(132, 1, 29, ctx))
            goto L032B
    -- 031F
    ::L031F::
    ctx = {}
    RET = i16(olol_setWallType(165, 0, 45, ctx))
    ctx = {}
    RET = i16(olol_setWallType(132, 1, 30, ctx))
    -- 032B
    ::L032B::
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 032E
    ::L032E::
    return RET
end

-- the function 162: the mask of the trigger 0x0040
function M.level5_inf_f162(bp, sb, ra)
    local ctx = {}
    -- 0330
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_getWallType(162, 2, ctx))
    if ((((((RET) == (32)) and 1 or 0))) == 0) then
            goto L0344
        end
    -- 033D
    ctx = {}
    RET = i16(olol_setWallType(161, -1, 0, ctx))
            goto L034A
    -- 0344
    ::L0344::
    ctx = {}
    RET = i16(olol_setWallType(161, -1, 2, ctx))
    -- 034A
    ::L034A::
    return RET
end

-- the function 100: the mask of the trigger 0x018A
function M.level5_inf_f100(bp, sb, ra)
    local v11
    local ctx = {}
    -- 034C
    v11 = M.level5_inf_sub_0234((bp - 2), bp, 846)
    -- 034E
    return RET
end

-- the function 102: the mask of the trigger 0x018A
function M.level5_inf_f102(bp, sb, ra)
    local v12
    local ctx = {}
    -- 0350
    v12 = M.level5_inf_sub_0234((bp - 2), bp, 850)
    -- 0352
    return RET
end

-- the function 36: the mask of the trigger 0x000A
function M.level5_inf_f36(bp, sb, ra)
    local c3
    local ctx = {}
    -- 0354
    ctx = {}
    RET = i16(olol_testGameFlag(47, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L037E
        end
    -- 035C
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0374
        end
    -- 0364
    ctx = {}
    RET = i16(olol_getWallType(34, 1, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_setWallType(993, 0, RET, ctx))
    ctx = {}
    RET = i16(olol_setWallType(34, -1, 0, ctx))
            goto L037E
    -- 0374
    ::L0374::
    ctx = {}
    RET = i16(olol_getWallType(993, 0, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_setWallType(34, 1, RET, ctx))
    -- 037E
    ::L037E::
    return RET
end

-- the function 67: the mask of the trigger 0x0040
function M.level5_inf_f67(bp, sb, ra)
    local ctx = {}
    -- 0380
    ctx = {}
    RET = i16(olol_testGameFlag(47, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L03AE
        end
    -- 0388
    ctx = {}
    RET = i16(olol_getWallType(67, 0, ctx))
    if ((((((RET) == (42)) and 1 or 0))) == 0) then
            goto L039C
        end
    -- 0391
    ctx = {}
    RET = i16(olol_setWallType(67, 0, 43, ctx))
    ctx = {}
    RET = i16(olol_setWallType(3, 2, 42, ctx))
            goto L03AB
    -- 039C
    ::L039C::
    ctx = {}
    RET = i16(olol_setWallType(67, 0, 42, ctx))
    ctx = {}
    RET = i16(olol_setWallType(3, 2, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(34, 1, 2, ctx))
    -- 03AB
    ::L03AB::
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 03AE
    ::L03AE::
    return RET
end

-- the function 3: the mask of the trigger 0x0040
function M.level5_inf_f3(bp, sb, ra)
    local ctx = {}
    -- 03B0
    ctx = {}
    RET = i16(olol_testGameFlag(47, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L03D9
        end
    -- 03B8
    ctx = {}
    RET = i16(olol_getWallType(3, 2, ctx))
    if ((((((RET) == (42)) and 1 or 0))) == 0) then
            goto L03CC
        end
    -- 03C1
    ctx = {}
    RET = i16(olol_setWallType(3, 2, 43, ctx))
    ctx = {}
    RET = i16(olol_setWallType(34, 1, 33, ctx))
            goto L03D6
    -- 03CC
    ::L03CC::
    ctx = {}
    RET = i16(olol_setWallType(3, 2, 42, ctx))
    ctx = {}
    RET = i16(olol_setWallType(34, 1, 2, ctx))
    -- 03D6
    ::L03D6::
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 03D9
    ::L03D9::
    return RET
end

-- the function 34: the mask of the trigger 0x0040
function M.level5_inf_f34(bp, sb, ra)
    local ctx = {}
    -- 03DB
    ctx = {}
    RET = i16(olol_setWallType(34, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(47, 1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    return RET
end

-- the function 32: the mask of the trigger 0x0040
function M.level5_inf_f32(bp, sb, ra)
    local v13
    local ctx = {}
    -- 03E9
    v13 = M.level5_inf_sub_01DD((bp - 2), bp, 1003)
    -- 03EB
    return RET
end

-- the function 33: the mask of the trigger 0x0400
function M.level5_inf_f33(bp, sb, ra)
    local v14
    local ctx = {}
    -- 03ED
    v14 = M.level5_inf_sub_01DD((bp - 2), bp, 1007)
    -- 03EF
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
    { name = "level5_inf_main", kind = "main", index = -1, formals = 10, frame = 3 },
    { name = "level5_inf_sub_0183", kind = "subroutine", index = 387, formals = 1, frame = 3 },
    { name = "level5_inf_sub_01DD", kind = "subroutine", index = 477, formals = 0, frame = 3 },
    { name = "level5_inf_sub_01FA", kind = "subroutine", index = 506, formals = 2, frame = 3 },
    { name = "level5_inf_sub_0234", kind = "subroutine", index = 564, formals = 0, frame = 3 },
    { name = "level5_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level5_inf_f261", kind = "function", index = 261, formals = 0, frame = 3 },
    { name = "level5_inf_f132", kind = "function", index = 132, formals = 0, frame = 3 },
    { name = "level5_inf_f162", kind = "function", index = 162, formals = 0, frame = 3 },
    { name = "level5_inf_f100", kind = "function", index = 100, formals = 0, frame = 3 },
    { name = "level5_inf_f102", kind = "function", index = 102, formals = 0, frame = 3 },
    { name = "level5_inf_f36", kind = "function", index = 36, formals = 0, frame = 3 },
    { name = "level5_inf_f67", kind = "function", index = 67, formals = 0, frame = 3 },
    { name = "level5_inf_f3", kind = "function", index = 3, formals = 0, frame = 3 },
    { name = "level5_inf_f34", kind = "function", index = 34, formals = 0, frame = 3 },
    { name = "level5_inf_f32", kind = "function", index = 32, formals = 0, frame = 3 },
    { name = "level5_inf_f33", kind = "function", index = 33, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [261] = 131,
    [132] = 64,
    [162] = 64,
    [100] = 394,
    [102] = 394,
    [36] = 10,
    [67] = 64,
    [3] = 64,
    [34] = 64,
    [32] = 64,
    [33] = 1024,
}

return M
