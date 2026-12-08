-- Lands of Lore: the script LEVEL29.INF (the pack L29.PAK)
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
function M.level29_inf_main(bp, sb, ra)
    local c1
    local ctx = {}
    -- 0000
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L000C
        end
    -- 0005
    ctx = {}
    RET = i16(olol_moveParty(i16((i16((R[6]) ~ (2))) + (6)), ctx))
    -- 000C
    ::L000C::
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c1 = i16((RET) + (5))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (5)), -32768, 0, 2, ctx))
    return RET
end

-- the subroutine at 001C
function M.level29_inf_sub_001C(a1, a2, bp, sb, ra)
    local c2
    local ctx = {}
    -- 001C
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c2 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c2) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0044
        end
    -- 002C
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L0040
        end
    -- 0035
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 28, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 0040
    ::L0040::
    RET = i16(1)
    do
        return RET
    end
    -- 0044
    ::L0044::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (28)) and 1 or 0))) == 0) then
            goto L0058
        end
    -- 004D
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 27, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 0058
    ::L0058::
    RET = i16(0)
    return RET
end

-- the subroutine at 005C
function M.level29_inf_sub_005C(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(92)
    local c3
    local ctx = {}
    -- 005C
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L006E
        end
    -- 0065
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 18, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 006E
    ::L006E::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L008A
        end
    -- 007E
    c3 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 17, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 008A
    ::L008A::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L0096
        end
    -- 008F
    c3 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L009C
    -- 0096
    ::L0096::
    c3 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 009C
    ::L009C::
    if ((((((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) and ((((((a4) ~= (-2)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L00BB
        end
    -- 00B1
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 00BB
    ::L00BB::
    if ((((((c3) == (245)) and 1 or 0))) == 0) then
            goto L00EB
        end
    -- 00C1
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L00D3
        end
    -- 00C6
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 00D3
    ::L00D3::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L00EA
        end
    -- 00DC
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c3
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
    -- 00EA
    ::L00EA::
            goto L00EC
    -- 00EB
    ::L00EB::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 00EC
    ::L00EC::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L0103
        end
    -- 00F1
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L00FB
        end
    -- 00F6
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L0103
    -- 00FB
    ::L00FB::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 0103
    ::L0103::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c3) == (a1)) and 1 or 0))) == 0) then
            goto L0110
        end
    -- 010B
    RET = i16(2)
    do
        return RET
    end
    -- 0110
    ::L0110::
    RET = i16(1)
    return RET
end

-- the subroutine at 0116
function M.level29_inf_sub_0116(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(278)
    local c2, c4, c5
    local ctx = {}
    -- 0116
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L0123
        end
    -- 011F
    RET = i16(0)
    do
        return RET
    end
    -- 0123
    ::L0123::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0240
        end
    -- 012F
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c4) == (32)) and 1 or 0))) ~= 0) or ((((((c4) == (35)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L01F7
        end
    -- 0141
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L018D
        end
    -- 0147
    if ((a4) == 0) then
            goto L0180
        end
    -- 014A
    c5 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L016C
        end
    -- 0153
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c4) == (32)) and 1 or 0))) == 0) then
            goto L0161
        end
    -- 015B
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
            goto L0166
    -- 0161
    ::L0161::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 0166
    ::L0166::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L017B
    -- 016C
    ::L016C::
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
    -- 017B
    ::L017B::
    RET = i16(0)
    do
        return RET
    end
    -- 0180
    ::L0180::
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
    -- 018D
    ::L018D::
    if ((((((((((F.l2) == (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L01B3
        end
    -- 0196
    c5 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c4) == (32)) and 1 or 0))) == 0) then
            goto L01A5
        end
    -- 019F
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
            goto L01AA
    -- 01A5
    ::L01A5::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 01AA
    ::L01AA::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 01B3
    ::L01B3::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L01C7
        end
    -- 01BD
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 01C7
    ::L01C7::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c4) == (32)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L01E2
        end
    -- 01D7
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L01E8
    -- 01E2
    ::L01E2::
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    -- 01E8
    ::L01E8::
    if ((((((0) < (c5)) and 1 or 0))) == 0) then
            goto L01F2
        end
    -- 01ED
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 01F2
    ::L01F2::
    RET = i16(0)
    do
        return RET
    end
    -- 01F7
    ::L01F7::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0206
        end
    -- 01FC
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
    -- 0206
    ::L0206::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0227
        end
    -- 0211
    if ((((((c4) == (33)) and 1 or 0))) == 0) then
            goto L021D
        end
    -- 0216
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L0223
    -- 021D
    ::L021D::
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 0223
    ::L0223::
    RET = i16(0)
    do
        return RET
    end
    -- 0227
    ::L0227::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L0234
        end
    -- 022E
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L023B
    -- 0234
    ::L0234::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 023B
    ::L023B::
    RET = i16(R[7])
    do
        return RET
    end
    -- 0240
    ::L0240::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L02B0
        end
    -- 0246
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L02B0
        end
    -- 024F
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L0286
        end
    -- 025C
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    if ((((((c4) == (32)) and 1 or 0))) == 0) then
            goto L027B
        end
    -- 0265
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L0275
        end
    -- 026A
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L027A
    -- 0275
    ::L0275::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 35, ctx))
    -- 027A
    ::L027A::
            goto L0285
    -- 027B
    ::L027B::
    if ((((((c4) == (33)) and 1 or 0))) == 0) then
            goto L0285
        end
    -- 0280
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 0285
    ::L0285::
            goto L0292
    -- 0286
    ::L0286::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 0292
    ::L0292::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c2 = ((((RET) ~= (32)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02AD
        end
    -- 02A3
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L02B0
    -- 02AD
    ::L02AD::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 02B0
    ::L02B0::
    RET = i16(0)
    return RET
end

-- the subroutine at 02F9
function M.level29_inf_sub_02F9(a1, a2, a3, bp, sb, ra)
    local c6, c7
    local ctx = {}
    -- 02F9
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (42)) and 1 or 0))) == 0) then
            goto L032A
        end
    -- 0302
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0322
        end
    -- 0307
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c7 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L032A
    -- 0322
    ::L0322::
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    -- 032A
    ::L032A::
    return RET
end

-- the subroutine at 032B
function M.level29_inf_sub_032B(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 032B
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L033A
        end
    -- 0331
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 033A
    ::L033A::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0359
        end
    -- 0344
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
            goto L036C
    -- 0359
    ::L0359::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L036C
        end
    -- 035E
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
    -- 036C
    ::L036C::
    return RET
end

-- the subroutine at 036D
function M.level29_inf_sub_036D(bp, sb, ra)
    local c2, c8, c9
    local ctx = {}
    -- 036D
    ctx = {}
    RET = i16(olol_testGameFlag(459, ctx))
    c2 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(460, ctx))
    c8 = ((((c2) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(462, ctx))
    c9 = ((((c8) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(461, ctx))
    if ((((((c9) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03A4
        end
    -- 038E
    ctx = {}
    RET = i16(olol_getWallType(995, 0, ctx))
    if ((((((RET) ~= (31)) and 1 or 0))) == 0) then
            goto L03A3
        end
    -- 0398
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(38, 995, ctx))
    ctx = {}
    RET = i16(olol_setWallType(995, 0, 31, ctx))
    -- 03A3
    ::L03A3::
            goto L03B9
    -- 03A4
    ::L03A4::
    ctx = {}
    RET = i16(olol_getWallType(995, 0, ctx))
    if ((((((RET) == (31)) and 1 or 0))) == 0) then
            goto L03B9
        end
    -- 03AE
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(38, 995, ctx))
    ctx = {}
    RET = i16(olol_setWallType(995, 0, 1, ctx))
    -- 03B9
    ::L03B9::
    return RET
end

-- the subroutine at 03BA
function M.level29_inf_sub_03BA(a1, a2, bp, sb, ra)
    local F = M.frame(954)
    local c10, c11, c12, c13, p14
    local ctx = {}
    -- 03BA
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l2 = i16(RET)
    p14 = (F.l1 or 0)
    if ((((((((((((((((((((((((((F.l2) == (45)) and 1 or 0))) ~= 0) or ((((((F.l2) == (46)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (47)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (48)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (49)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (50)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03F1
        end
    -- 03DA
    c10 = i16((F.l2) - (45))
    c11 = F.l2
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    F.l1 = i16(i16((c10) + (RET)))
    c12 = F.l1
    c13 = F.l1
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(a1, a2, F.l1, 6, ctx))
    p14 = c13
    -- 03F1
    ::L03F1::
    return RET
end

-- the subroutine at 03F3
function M.level29_inf_sub_03F3(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 03F3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(a1, -1, a2, 20, ctx))
    return RET
end

-- the subroutine at 040E
function M.level29_inf_sub_040E(a1, a2, a3, bp, sb, ra)
    local F = M.frame(1038)
    local p15
    local ctx = {}
    -- 040E
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L041C
        end
    -- 0416
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 10, -1, -1, ctx))
    -- 041C
    ::L041C::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0427
        end
    -- 0421
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 11, -1, -1, ctx))
    -- 0427
    ::L0427::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L042F
        end
    -- 042C
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 042F
    ::L042F::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0444
        end
    -- 0434
    ::L0434::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0441
        end
    -- 0439
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L0440
        end
    -- 043F
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0440
    ::L0440::
            goto L0434
    -- 0441
    ::L0441::
    F.l1 = i16(R[7])
    p15 = F.l1
            goto L0456
    -- 0444
    ::L0444::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0450
        end
    -- 044D
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 0450
    ::L0450::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p15 = F.l1
    -- 0456
    ::L0456::
    if ((a3) == 0) then
            goto L045A
        end
    -- 0459
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 045A
    ::L045A::
    RET = i16(p15)
    return RET
end

-- the subroutine at 0460
function M.level29_inf_sub_0460(a1, a2, a3, a4, a5, bp, sb, ra)
    local v16
    local ctx = {}
    -- 0460
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L046D
        end
    -- 0468
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 046D
    ::L046D::
    v16 = M.level29_inf_sub_040E(a1, a2, a3, (bp - 5), bp, 1138)
    -- 0472
    RET = i16(v16)
    return RET
end

-- the subroutine at 0477
function M.level29_inf_sub_0477(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(1143)
    local c18, v17
    local ctx = {}
    -- 0477
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v17 = M.level29_inf_sub_0460(a4, a1, a5, a3, a6, (bp - 8), bp, 1156)
    -- 0484
    F.l1 = i16(v17)
    c18 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c18)
    return RET
end

-- the subroutine at 0490
function M.level29_inf_sub_0490(a1, a2, a3, a4, bp, sb, ra)
    local v19
    local ctx = {}
    -- 0490
    v19 = M.level29_inf_sub_0477(0, a1, a2, a3, 1, a4, (bp - 8), bp, 1176)
    -- 0498
    RET = i16(v19)
    return RET
end

-- the subroutine at 049D
function M.level29_inf_sub_049D(a1, a2, a3, a4, bp, sb, ra)
    local v20
    local ctx = {}
    -- 049D
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v20 = M.level29_inf_sub_040E(a3, -1, 1, (bp - 5), bp, 1193)
    -- 04A9
    RET = i16(v20)
    return RET
end

-- the function 1028: the mask of the trigger 0xFFFF
function M.level29_inf_f1028(bp, sb, ra)
    local F = M.frame(1199)
    local c21, c22, c4
    local ctx = {}
    -- 04AF
    ctx = {}
    RET = i16(olol_testGameFlag(578, ctx))
    if ((RET) == 0) then
            goto L04CB
        end
    -- 04B7
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 0, 21, ctx))
    -- 04BC
    ::L04BC::
    ctx = {}
    RET = i16(olol_characterSays(-2, -1, -1, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L04C8
        end
    -- 04C6
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L04BC
    -- 04C8
    ::L04C8::
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_playEndSequence(ctx))
            goto L06C1
    -- 04CB
    ::L04CB::
    ctx = {}
    RET = i16(olol_testGameFlag(573, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L05AD
        end
    -- 04D4
    ctx = {}
    RET = i16(olol_getMonsterStat(R[2], 2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_getMonsterStat(R[2], 4, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L04FA
        end
    -- 04E3
    ctx = {}
    RET = i16(olol_suspendMonster(R[2], ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c21 = i16((RET) ~ (2))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = c4
    RET = i16(olol_initMonster(c4, 128, 128, i16((RET) ~ (2)), 2, i16(shl((1), (5))), 7, ctx))
            goto L05AB
    -- 04FA
    ::L04FA::
    ctx = {}
    RET = i16(olol_releaseMonsterShapes(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(0, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(1, 1, 3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 100, 200, 200, 175, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 30000, i16((16384) | (0)), 1, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 200, 100, 85, 75, 150, 100, 150, 0, 120, 0, 0, 0, 0, 0, 0, 100, 100, 100, 50, 50, 50, 50, 50, 45, 350, i16((i16((i16((16384) | (128))) | (16))) | (2)), 10, 500, -1, 2, i16((12) | (-32768)), 4, 0, 25, 3, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(2, 216, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(3, 231, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(4, 240, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(R[2], ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c22 = i16((RET) ~ (2))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = c4
    RET = i16(olol_initMonster(c4, 128, 128, i16((RET) ~ (2)), 1, 0, 12, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(99, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(573, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(574, 1, ctx))
    -- 05AB
    ::L05AB::
    do
        return RET
    end
    -- 05AD
    ::L05AD::
    ctx = {}
    RET = i16(olol_testGameFlag(574, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0690
        end
    -- 05B6
    ctx = {}
    RET = i16(olol_getMonsterStat(R[2], 2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_getMonsterStat(R[2], 4, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L05DC
        end
    -- 05C5
    ctx = {}
    RET = i16(olol_suspendMonster(R[2], ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c21 = i16((RET) ~ (2))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = c4
    RET = i16(olol_initMonster(c4, 128, 128, i16((RET) ~ (2)), 2, i16(shl((1), (5))), 7, ctx))
            goto L068E
    -- 05DC
    ::L05DC::
    ctx = {}
    RET = i16(olol_releaseMonsterShapes(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(5, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(6, 1, 3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 100, 200, 200, 175, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 30000, i16((16384) | (0)), 1, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 75, 100, 90, 50, 150, 150, 150, 50, 0, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 9999, i16((i16((i16((128) | (8192))) | (16))) | (2)), 5, 1000, -1, 2, 1, i16((9) | (-32768)), 0, 0, 0, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 216, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 231, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 240, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(R[2], ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c22 = i16((RET) ~ (2))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = c4
    RET = i16(olol_initMonster(c4, 128, 128, i16((RET) ~ (2)), 1, 0, 12, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(99, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(574, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(575, 1, ctx))
    -- 068E
    ::L068E::
    do
        return RET
    end
    -- 0690
    ::L0690::
    ctx = {}
    RET = i16(olol_testGameFlag(575, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L06C1
        end
    -- 0699
    ctx = {}
    RET = i16(olol_getMonsterStat(R[2], 2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_getMonsterStat(R[2], 4, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L06BF
        end
    -- 06A8
    ctx = {}
    RET = i16(olol_suspendMonster(R[2], ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c21 = i16((RET) ~ (2))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = c4
    RET = i16(olol_initMonster(c4, 128, 128, i16((RET) ~ (2)), 2, i16(shl((1), (5))), 7, ctx))
            goto L06BF
    -- 06BF
    ::L06BF::
    do
        return RET
    end
    -- 06C1
    ::L06C1::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level29_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 06C4
    ctx = {}
    RET = i16(olol_setMusicTrack(306, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, 60, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, 5, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, 9, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level29_inf_f1025(bp, sb, ra)
    local ctx = {}
    -- 06D6
    ctx = {}
    RET = i16(olol_testGameFlag(464, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L072D
        end
    -- 06DF
    ctx = {}
    RET = i16(olol_testGameFlag(466, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0706
        end
    -- 06E8
    ctx = {}
    RET = i16(olol_makeItem(11, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0706
        end
    -- 06F2
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(133, 808, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 808, 128, 128, 8, 1, -1, -1, ctx))
    -- 0706
    ::L0706::
    ctx = {}
    RET = i16(olol_testGameFlag(467, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L072D
        end
    -- 070F
    ctx = {}
    RET = i16(olol_makeItem(11, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L072D
        end
    -- 0719
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(133, 936, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 936, 128, 128, 8, 1, -1, -1, ctx))
    -- 072D
    ::L072D::
    ctx = {}
    RET = i16(olol_testGameFlag(463, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0798
        end
    -- 0736
    ctx = {}
    RET = i16(olol_makeItem(10, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0754
        end
    -- 0740
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(133, 816, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 816, 128, 128, 8, 1, -1, -1, ctx))
    -- 0754
    ::L0754::
    ctx = {}
    RET = i16(olol_makeItem(10, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0772
        end
    -- 075E
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(133, 816, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 944, 128, 128, 8, 1, -1, -1, ctx))
    -- 0772
    ::L0772::
    ctx = {}
    RET = i16(olol_testGameFlag(465, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0798
        end
    -- 077B
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0798
        end
    -- 0785
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 887, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 887, 128, 128, 8, 3, -1, -1, ctx))
    -- 0798
    ::L0798::
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (766)) and 1 or 0))) == 0) then
            goto L07AD
        end
    -- 07A4
    ctx = {}
    RET = i16(olol_inflictDamage(-1, 7, -1, 0, i16(shl((1), (7))), ctx))
    -- 07AD
    ::L07AD::
    if ((((((R[7]) == (342)) and 1 or 0))) == 0) then
            goto L07BC
        end
    -- 07B3
    ctx = {}
    RET = i16(olol_inflictDamage(-1, 7, -1, 0, i16(shl((1), (7))), ctx))
    -- 07BC
    ::L07BC::
    if ((((((R[7]) == (259)) and 1 or 0))) == 0) then
            goto L07CB
        end
    -- 07C2
    ctx = {}
    RET = i16(olol_inflictDamage(-1, 7, -1, 0, i16(shl((1), (7))), ctx))
    -- 07CB
    ::L07CB::
    if ((((((R[7]) == (103)) and 1 or 0))) == 0) then
            goto L07D9
        end
    -- 07D0
    ctx = {}
    RET = i16(olol_inflictDamage(-1, 7, -1, 0, i16(shl((1), (7))), ctx))
    -- 07D9
    ::L07D9::
    if ((((((R[7]) == (632)) and 1 or 0))) == 0) then
            goto L07E8
        end
    -- 07DF
    ctx = {}
    RET = i16(olol_inflictDamage(-1, 7, -1, 0, i16(shl((1), (7))), ctx))
    -- 07E8
    ::L07E8::
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level29_inf_f1026(bp, sb, ra)
    local F = M.frame(2026)
    local p23, v24, v25, v26, v27, v28
    local ctx = {}
    -- 07EA
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(16, ctx))
    F.l1 = i16(i16((RET) + (1)))
    p23 = F.l1
    if ((((((20) <= (F.l1)) and 1 or 0))) == 0) then
            goto L07F9
        end
    -- 07F7
    F.l1 = i16(0)
    p23 = F.l1
    -- 07F9
    ::L07F9::
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(16, p23, ctx))
    if ((((((p23) == (4)) and 1 or 0))) == 0) then
            goto L0806
        end
    -- 0802
    ctx = {}
    RET = i16(olol_playSoundEffect(196, ctx))
    -- 0806
    ::L0806::
    v24 = M.level29_inf_sub_03F3(103, p23, (bp - 5), bp, 2058)
    -- 080A
    v25 = M.level29_inf_sub_03F3(342, p23, (bp - 5), bp, 2064)
    -- 0810
    v26 = M.level29_inf_sub_03F3(632, p23, (bp - 5), bp, 2070)
    -- 0816
    v27 = M.level29_inf_sub_03F3(766, p23, (bp - 5), bp, 2076)
    -- 081C
    v28 = M.level29_inf_sub_03F3(259, p23, (bp - 5), bp, 2082)
    -- 0822
    return RET
end

-- the function 1027: the mask of the trigger 0xFFFF
function M.level29_inf_f1027(bp, sb, ra)
    local c2, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63, v64, v65, v66
    local ctx = {}
    -- 0826
    v29 = M.level29_inf_sub_03BA(588, 0, (bp - 4), bp, 2091)
    -- 082B
    v30 = M.level29_inf_sub_03BA(590, 0, (bp - 4), bp, 2097)
    -- 0831
    v31 = M.level29_inf_sub_03BA(458, 1, (bp - 4), bp, 2103)
    -- 0837
    v32 = M.level29_inf_sub_03BA(397, 2, (bp - 4), bp, 2109)
    -- 083D
    v33 = M.level29_inf_sub_03BA(522, 1, (bp - 4), bp, 2115)
    -- 0843
    v34 = M.level29_inf_sub_03BA(376, 3, (bp - 4), bp, 2121)
    -- 0849
    v35 = M.level29_inf_sub_03BA(542, 0, (bp - 4), bp, 2127)
    -- 084F
    v36 = M.level29_inf_sub_03BA(284, 1, (bp - 4), bp, 2133)
    -- 0855
    v37 = M.level29_inf_sub_03BA(154, 1, (bp - 4), bp, 2139)
    -- 085B
    v38 = M.level29_inf_sub_03BA(146, 0, (bp - 4), bp, 2145)
    -- 0861
    v39 = M.level29_inf_sub_03BA(276, 0, (bp - 4), bp, 2151)
    -- 0867
    v40 = M.level29_inf_sub_03BA(110, 2, (bp - 4), bp, 2156)
    -- 086C
    v41 = M.level29_inf_sub_03BA(334, 0, (bp - 4), bp, 2162)
    -- 0872
    v42 = M.level29_inf_sub_03BA(241, 1, (bp - 4), bp, 2168)
    -- 0878
    v43 = M.level29_inf_sub_03BA(394, 0, (bp - 4), bp, 2174)
    -- 087E
    v44 = M.level29_inf_sub_03BA(333, 2, (bp - 4), bp, 2180)
    -- 0884
    v45 = M.level29_inf_sub_03BA(169, 0, (bp - 4), bp, 2186)
    -- 088A
    v46 = M.level29_inf_sub_03BA(97, 1, (bp - 4), bp, 2191)
    -- 088F
    v47 = M.level29_inf_sub_03BA(261, 3, (bp - 4), bp, 2197)
    -- 0895
    v48 = M.level29_inf_sub_03BA(516, 0, (bp - 4), bp, 2203)
    -- 089B
    v49 = M.level29_inf_sub_03BA(675, 0, (bp - 4), bp, 2209)
    -- 08A1
    v50 = M.level29_inf_sub_03BA(640, 1, (bp - 4), bp, 2215)
    -- 08A7
    v51 = M.level29_inf_sub_03BA(933, 1, (bp - 4), bp, 2221)
    -- 08AD
    v52 = M.level29_inf_sub_03BA(770, 1, (bp - 4), bp, 2227)
    -- 08B3
    v53 = M.level29_inf_sub_03BA(843, 3, (bp - 4), bp, 2233)
    -- 08B9
    v54 = M.level29_inf_sub_03BA(871, 1, (bp - 4), bp, 2239)
    -- 08BF
    v55 = M.level29_inf_sub_03BA(1009, 0, (bp - 4), bp, 2245)
    -- 08C5
    v56 = M.level29_inf_sub_03BA(859, 3, (bp - 4), bp, 2251)
    -- 08CB
    v57 = M.level29_inf_sub_03BA(891, 1, (bp - 4), bp, 2257)
    -- 08D1
    v58 = M.level29_inf_sub_03BA(568, 2, (bp - 4), bp, 2263)
    -- 08D7
    v59 = M.level29_inf_sub_03BA(503, 0, (bp - 4), bp, 2269)
    -- 08DD
    v60 = M.level29_inf_sub_03BA(402, 1, (bp - 4), bp, 2275)
    -- 08E3
    v61 = M.level29_inf_sub_03BA(215, 2, (bp - 4), bp, 2281)
    -- 08E9
    v62 = M.level29_inf_sub_03BA(23, 2, (bp - 4), bp, 2286)
    -- 08EE
    v63 = M.level29_inf_sub_03BA(314, 2, (bp - 4), bp, 2292)
    -- 08F4
    v64 = M.level29_inf_sub_03BA(750, 2, (bp - 4), bp, 2298)
    -- 08FA
    v65 = M.level29_inf_sub_03BA(450, 0, (bp - 4), bp, 2304)
    -- 0900
    v66 = M.level29_inf_sub_03BA(15, 2, (bp - 4), bp, 2309)
    -- 0905
    ctx = {}
    RET = i16(olol_rollDice(1, 13, ctx))
    c2 = i16((RET) + (5))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, i16((RET) + (5)), ctx))
    return RET
end

-- the function 689: the mask of the trigger 0x0083
function M.level29_inf_f689(bp, sb, ra)
    local v67
    local ctx = {}
    -- 0913
    v67 = M.level29_inf_sub_032B(680, 712, 0, 28, 625, (bp - 7), bp, 2333)
    -- 091D
    return RET
end

-- the function 753: the mask of the trigger 0x0002
function M.level29_inf_f753(bp, sb, ra)
    local ctx = {}
    -- 0920
    ctx = {}
    RET = i16(olol_getWallType(721, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0951
        end
    -- 092A
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(721, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(20, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 11, -1, -1, ctx))
    R[7] = i16(0)
    -- 0944
    ::L0944::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L094D
        end
    -- 0949
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
            goto L0944
    -- 094D
    ::L094D::
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    -- 0951
    ::L0951::
    return RET
end

-- the function 815: the mask of the trigger 0x0040
function M.level29_inf_f815(bp, sb, ra)
    local ctx = {}
    -- 0953
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 19, ctx))
    return RET
end

-- the function 943: the mask of the trigger 0x0040
function M.level29_inf_f943(bp, sb, ra)
    local ctx = {}
    -- 095A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 19, ctx))
    return RET
end

-- the function 848: the mask of the trigger 0x0002
function M.level29_inf_f848(bp, sb, ra)
    local ctx = {}
    -- 0961
    ctx = {}
    RET = i16(olol_setGameFlag(463, 1, ctx))
    return RET
end

-- the function 849: the mask of the trigger 0x0002
function M.level29_inf_f849(bp, sb, ra)
    local ctx = {}
    -- 0968
    ctx = {}
    RET = i16(olol_setGameFlag(463, 1, ctx))
    return RET
end

-- the function 853: the mask of the trigger 0x0002
function M.level29_inf_f853(bp, sb, ra)
    local ctx = {}
    -- 096F
    ctx = {}
    RET = i16(olol_setGameFlag(463, 1, ctx))
    return RET
end

-- the function 854: the mask of the trigger 0x0002
function M.level29_inf_f854(bp, sb, ra)
    local ctx = {}
    -- 0976
    ctx = {}
    RET = i16(olol_setGameFlag(463, 1, ctx))
    return RET
end

-- the function 912: the mask of the trigger 0x0002
function M.level29_inf_f912(bp, sb, ra)
    local ctx = {}
    -- 097D
    ctx = {}
    RET = i16(olol_setGameFlag(463, 1, ctx))
    return RET
end

-- the function 913: the mask of the trigger 0x0002
function M.level29_inf_f913(bp, sb, ra)
    local ctx = {}
    -- 0984
    ctx = {}
    RET = i16(olol_setGameFlag(463, 1, ctx))
    return RET
end

-- the function 917: the mask of the trigger 0x0002
function M.level29_inf_f917(bp, sb, ra)
    local ctx = {}
    -- 098B
    ctx = {}
    RET = i16(olol_setGameFlag(463, 1, ctx))
    return RET
end

-- the function 918: the mask of the trigger 0x0002
function M.level29_inf_f918(bp, sb, ra)
    local ctx = {}
    -- 0992
    ctx = {}
    RET = i16(olol_setGameFlag(463, 1, ctx))
    return RET
end

-- the function 888: the mask of the trigger 0x8040
function M.level29_inf_f888(bp, sb, ra)
    local c2
    local ctx = {}
    -- 0999
    ctx = {}
    RET = i16(olol_testGameFlag(465, ctx))
    c2 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_setGameFlag(465, ((((RET) == (0)) and 1 or 0)), ctx))
    if ((((((R[0]) == (-32768)) and 1 or 0))) == 0) then
            goto L09B1
        end
    -- 09AA
    ctx = {}
    RET = i16(olol_updateBlockAnimations(888, 1, 40, 41, ctx))
    -- 09B1
    ::L09B1::
    return RET
end

-- the function 889: the mask of the trigger 0x0082
function M.level29_inf_f889(bp, sb, ra)
    local v68
    local ctx = {}
    -- 09B3
    v68 = M.level29_inf_sub_02F9(889, 28, 889, (bp - 5), bp, 2490)
    -- 09BA
    return RET
end

-- the function 926: the mask of the trigger 0x0040
function M.level29_inf_f926(bp, sb, ra)
    local ctx = {}
    -- 09BD
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 0, ctx))
    return RET
end

-- the function 987: the mask of the trigger 0x0040
function M.level29_inf_f987(bp, sb, ra)
    local ctx = {}
    -- 09C4
    ctx = {}
    RET = i16(olol_getWallType(987, 1, ctx))
    if ((((((RET) ~= (31)) and 1 or 0))) == 0) then
            goto L09D7
        end
    -- 09CE
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(1021, 0, 31, ctx))
    -- 09D7
    ::L09D7::
    return RET
end

-- the function 991: the mask of the trigger 0x0040
function M.level29_inf_f991(bp, sb, ra)
    local ctx = {}
    -- 09D9
    ctx = {}
    RET = i16(olol_countBlockItems(1021, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L09F5
        end
    -- 09E2
    ctx = {}
    RET = i16(olol_getWallType(1021, 0, ctx))
    if ((((((RET) == (31)) and 1 or 0))) == 0) then
            goto L09F5
        end
    -- 09EC
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(1021, 0, 1, ctx))
    -- 09F5
    ::L09F5::
    return RET
end

-- the function 989: the mask of the trigger 0x0002
function M.level29_inf_f989(bp, sb, ra)
    local ctx = {}
    -- 09F7
    ctx = {}
    RET = i16(olol_getWallType(1021, 0, ctx))
    if ((((((RET) == (31)) and 1 or 0))) == 0) then
            goto L0A15
        end
    -- 0A01
    ctx = {}
    RET = i16(olol_getWallType(957, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A14
        end
    -- 0A0B
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(957, -1, 1, ctx))
    -- 0A14
    ::L0A14::
            goto L0A28
    -- 0A15
    ::L0A15::
    ctx = {}
    RET = i16(olol_getWallType(957, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0A28
        end
    -- 0A1F
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(957, -1, 0, ctx))
    -- 0A28
    ::L0A28::
    return RET
end

-- the function 921: the mask of the trigger 0x0040
function M.level29_inf_f921(bp, sb, ra)
    local ctx = {}
    -- 0A2A
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(921, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(920, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(920, 1, 53, ctx))
    return RET
end

-- the function 920: the mask of the trigger 0x0040
function M.level29_inf_f920(bp, sb, ra)
    local ctx = {}
    -- 0A41
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(920, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(919, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(957, -1, 0, ctx))
    return RET
end

-- the function 807: the mask of the trigger 0x0040
function M.level29_inf_f807(bp, sb, ra)
    local ctx = {}
    -- 0A58
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 19, ctx))
    return RET
end

-- the function 935: the mask of the trigger 0x0040
function M.level29_inf_f935(bp, sb, ra)
    local ctx = {}
    -- 0A5F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 19, ctx))
    return RET
end

-- the function 840: the mask of the trigger 0x0002
function M.level29_inf_f840(bp, sb, ra)
    local ctx = {}
    -- 0A66
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 841: the mask of the trigger 0x0002
function M.level29_inf_f841(bp, sb, ra)
    local ctx = {}
    -- 0A6D
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 842: the mask of the trigger 0x0002
function M.level29_inf_f842(bp, sb, ra)
    local ctx = {}
    -- 0A74
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 844: the mask of the trigger 0x0002
function M.level29_inf_f844(bp, sb, ra)
    local ctx = {}
    -- 0A7B
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 845: the mask of the trigger 0x0002
function M.level29_inf_f845(bp, sb, ra)
    local ctx = {}
    -- 0A82
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 846: the mask of the trigger 0x0002
function M.level29_inf_f846(bp, sb, ra)
    local ctx = {}
    -- 0A89
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 904: the mask of the trigger 0x0002
function M.level29_inf_f904(bp, sb, ra)
    local ctx = {}
    -- 0A90
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 905: the mask of the trigger 0x0002
function M.level29_inf_f905(bp, sb, ra)
    local ctx = {}
    -- 0A97
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 906: the mask of the trigger 0x0002
function M.level29_inf_f906(bp, sb, ra)
    local ctx = {}
    -- 0A9E
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 908: the mask of the trigger 0x0002
function M.level29_inf_f908(bp, sb, ra)
    local ctx = {}
    -- 0AA5
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 909: the mask of the trigger 0x0002
function M.level29_inf_f909(bp, sb, ra)
    local ctx = {}
    -- 0AAC
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 910: the mask of the trigger 0x0002
function M.level29_inf_f910(bp, sb, ra)
    local ctx = {}
    -- 0AB3
    ctx = {}
    RET = i16(olol_setGameFlag(464, 1, ctx))
    return RET
end

-- the function 871: the mask of the trigger 0x0040
function M.level29_inf_f871(bp, sb, ra)
    local c2
    local ctx = {}
    -- 0ABA
    ctx = {}
    RET = i16(olol_getWallType(874, 3, ctx))
    c2 = ((((RET) == (31)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(874, ctx))
    if ((((((c2) ~= 0) and ((((((0) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0AD1
        end
    -- 0ACC
    ctx = {}
    RET = i16(olol_setGameFlag(466, 1, ctx))
    -- 0AD1
    ::L0AD1::
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(874, 3, 31, 1, ctx))
    return RET
end

-- the function 873: the mask of the trigger 0x0082
function M.level29_inf_f873(bp, sb, ra)
    local v69
    local ctx = {}
    -- 0ADD
    v69 = M.level29_inf_sub_02F9(873, 28, 873, (bp - 5), bp, 2788)
    -- 0AE4
    return RET
end

-- the function 876: the mask of the trigger 0x0040
function M.level29_inf_f876(bp, sb, ra)
    local c2
    local ctx = {}
    -- 0AE7
    ctx = {}
    RET = i16(olol_getWallType(879, 3, ctx))
    c2 = ((((RET) == (31)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(879, ctx))
    if ((((((c2) ~= 0) and ((((((0) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0AFE
        end
    -- 0AF9
    ctx = {}
    RET = i16(olol_setGameFlag(467, 1, ctx))
    -- 0AFE
    ::L0AFE::
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(879, 3, 31, 1, ctx))
    return RET
end

-- the function 878: the mask of the trigger 0x0082
function M.level29_inf_f878(bp, sb, ra)
    local v70
    local ctx = {}
    -- 0B0A
    v70 = M.level29_inf_sub_02F9(878, 28, 878, (bp - 5), bp, 2833)
    -- 0B11
    return RET
end

-- the function 851: the mask of the trigger 0x0040
function M.level29_inf_f851(bp, sb, ra)
    local ctx = {}
    -- 0B14
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(915, 0, 31, 1, ctx))
    return RET
end

-- the function 833: the mask of the trigger 0x0040
function M.level29_inf_f833(bp, sb, ra)
    local ctx = {}
    -- 0B20
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 1, ctx))
    return RET
end

-- the function 897: the mask of the trigger 0x0040
function M.level29_inf_f897(bp, sb, ra)
    local ctx = {}
    -- 0B27
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 2, ctx))
    return RET
end

-- the function 837: the mask of the trigger 0x0040
function M.level29_inf_f837(bp, sb, ra)
    local ctx = {}
    -- 0B2E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 3, ctx))
    return RET
end

-- the function 901: the mask of the trigger 0x0040
function M.level29_inf_f901(bp, sb, ra)
    local ctx = {}
    -- 0B35
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 4, ctx))
    return RET
end

-- the function 834: the mask of the trigger 0x0180
function M.level29_inf_f834(bp, sb, ra)
    local v71
    local ctx = {}
    -- 0B3C
    ctx = {}
    RET = i16(olol_setGameFlag(460, 0, ctx))
    ctx = {}
    RET = i16(olol_getItemOnPos(834, -1, -1, 1, ctx))
    R[7] = i16(RET)
    -- 0B4A
    ::L0B4A::
    if ((R[7]) == 0) then
            goto L0B67
        end
    -- 0B4D
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 10, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0B5D
        end
    -- 0B58
    ctx = {}
    RET = i16(olol_setGameFlag(460, 1, ctx))
    -- 0B5D
    ::L0B5D::
    ctx = {}
    RET = i16(olol_getItemOnPos(834, -1, -1, 0, ctx))
    R[7] = i16(RET)
            goto L0B4A
    -- 0B67
    ::L0B67::
    v71 = M.level29_inf_sub_036D((bp - 2), bp, 2921)
    -- 0B69
    return RET
end

-- the function 898: the mask of the trigger 0x0180
function M.level29_inf_f898(bp, sb, ra)
    local v72
    local ctx = {}
    -- 0B6B
    ctx = {}
    RET = i16(olol_setGameFlag(461, 0, ctx))
    ctx = {}
    RET = i16(olol_getItemOnPos(898, -1, -1, 1, ctx))
    R[7] = i16(RET)
    -- 0B79
    ::L0B79::
    if ((R[7]) == 0) then
            goto L0B9D
        end
    -- 0B7C
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 9, ctx))
    R[7] = i16(RET)
    if ((((((((((i16((R[7]) & (1536))) ~= (0)) and 1 or 0))) ~= 0) or ((((((R[7]) == (64)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0B93
        end
    -- 0B8E
    ctx = {}
    RET = i16(olol_setGameFlag(461, 1, ctx))
    -- 0B93
    ::L0B93::
    ctx = {}
    RET = i16(olol_getItemOnPos(898, -1, -1, 0, ctx))
    R[7] = i16(RET)
            goto L0B79
    -- 0B9D
    ::L0B9D::
    v72 = M.level29_inf_sub_036D((bp - 2), bp, 2975)
    -- 0B9F
    return RET
end

-- the function 836: the mask of the trigger 0x0180
function M.level29_inf_f836(bp, sb, ra)
    local v73
    local ctx = {}
    -- 0BA1
    ctx = {}
    RET = i16(olol_setGameFlag(459, 0, ctx))
    ctx = {}
    RET = i16(olol_getItemOnPos(836, -1, -1, 1, ctx))
    R[7] = i16(RET)
    -- 0BAF
    ::L0BAF::
    if ((R[7]) == 0) then
            goto L0BCC
        end
    -- 0BB2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 10, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0BC2
        end
    -- 0BBD
    ctx = {}
    RET = i16(olol_setGameFlag(459, 1, ctx))
    -- 0BC2
    ::L0BC2::
    ctx = {}
    RET = i16(olol_getItemOnPos(836, -1, -1, 0, ctx))
    R[7] = i16(RET)
            goto L0BAF
    -- 0BCC
    ::L0BCC::
    v73 = M.level29_inf_sub_036D((bp - 2), bp, 3022)
    -- 0BCE
    return RET
end

-- the function 900: the mask of the trigger 0x0180
function M.level29_inf_f900(bp, sb, ra)
    local v74
    local ctx = {}
    -- 0BD0
    ctx = {}
    RET = i16(olol_setGameFlag(462, 0, ctx))
    ctx = {}
    RET = i16(olol_getItemOnPos(900, -1, -1, 1, ctx))
    R[7] = i16(RET)
    -- 0BDE
    ::L0BDE::
    if ((R[7]) == 0) then
            goto L0BFF
        end
    -- 0BE1
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 10, ctx))
    R[7] = i16(RET)
    if ((((((((((R[7]) == (4)) and 1 or 0))) ~= 0) or ((((((R[7]) == (18)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0BF5
        end
    -- 0BF0
    ctx = {}
    RET = i16(olol_setGameFlag(462, 1, ctx))
    -- 0BF5
    ::L0BF5::
    ctx = {}
    RET = i16(olol_getItemOnPos(900, -1, -1, 0, ctx))
    R[7] = i16(RET)
            goto L0BDE
    -- 0BFF
    ::L0BFF::
    v74 = M.level29_inf_sub_036D((bp - 2), bp, 3073)
    -- 0C01
    return RET
end

-- the function 867: the mask of the trigger 0x018A
function M.level29_inf_f867(bp, sb, ra)
    local v75
    local ctx = {}
    -- 0C03
    v75 = M.level29_inf_sub_001C(867, 1, (bp - 4), bp, 3080)
    -- 0C08
    R[7] = i16(v75)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0C1E
        end
    -- 0C10
    ctx = {}
    RET = i16(olol_countBlockItems(995, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L0C1E
        end
    -- 0C19
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(803, -1, ctx))
    -- 0C1E
    ::L0C1E::
    return RET
end

-- the function 995: the mask of the trigger 0x0100
function M.level29_inf_f995(bp, sb, ra)
    local ctx = {}
    -- 0C20
    ctx = {}
    RET = i16(olol_countBlockItems(995, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0C2E
        end
    -- 0C29
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(803, 1, ctx))
    -- 0C2E
    ::L0C2E::
    return RET
end

-- the function 709: the mask of the trigger 0x0002
function M.level29_inf_f709(bp, sb, ra)
    local ctx = {}
    -- 0C30
    ctx = {}
    RET = i16(olol_makeItem(11, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0C4E
        end
    -- 0C3A
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(133, 549, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 549, 128, 128, 8, 2, -1, -1, ctx))
    -- 0C4E
    ::L0C4E::
    return RET
end

-- the function 744: the mask of the trigger 0x0040
function M.level29_inf_f744(bp, sb, ra)
    local ctx = {}
    -- 0C50
    ctx = {}
    RET = i16(olol_setWallType(744, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(2, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(744, 128, 128, 2, 1, 0, 7, ctx))
    return RET
end

-- the function 645: the mask of the trigger 0x0002
function M.level29_inf_f645(bp, sb, ra)
    local ctx = {}
    -- 0C6A
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0C87
        end
    -- 0C74
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 647, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 647, 128, 128, 8, 3, -1, -1, ctx))
    -- 0C87
    ::L0C87::
    return RET
end

-- the function 648: the mask of the trigger 0x0040
function M.level29_inf_f648(bp, sb, ra)
    local ctx = {}
    -- 0C89
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 19, ctx))
    return RET
end

-- the function 517: the mask of the trigger 0x0040
function M.level29_inf_f517(bp, sb, ra)
    local ctx = {}
    -- 0C90
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 19, ctx))
    return RET
end

-- the function 609: the mask of the trigger 0x0002
function M.level29_inf_f609(bp, sb, ra)
    local ctx = {}
    -- 0C97
    ctx = {}
    RET = i16(olol_makeItem(10, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0CB4
        end
    -- 0CA1
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 705, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 705, 128, 128, 8, 0, -1, -1, ctx))
    -- 0CB4
    ::L0CB4::
    return RET
end

-- the function 598: the mask of the trigger 0x0002
function M.level29_inf_f598(bp, sb, ra)
    local ctx = {}
    -- 0CB6
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 534: the mask of the trigger 0x000A
function M.level29_inf_f534(bp, sb, ra)
    local v76
    local ctx = {}
    -- 0CC2
    v76 = M.level29_inf_sub_001C(534, 0, (bp - 4), bp, 3271)
    -- 0CC7
    R[7] = i16(v76)
    ctx = {}
    RET = i16(olol_getWallType(566, 0, ctx))
    if ((((((((((R[7]) == (2)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0CE1
        end
    -- 0CD8
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(566, -1, 2, ctx))
    -- 0CE1
    ::L0CE1::
    return RET
end

-- the function 617: the mask of the trigger 0x0040
function M.level29_inf_f617(bp, sb, ra)
    local c78, v77
    local ctx = {}
    -- 0CE3
    v77 = M.level29_inf_sub_0116(617, 1, -1, 1, -60, 1, 5, 3, 0, -1, (bp - 12), bp, 3312)
    -- 0CF0
    R[7] = i16(v77)
    ctx = {}
    RET = i16(olol_getWallType(0, 2, ctx))
    c78 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(468, ctx))
    if ((((((c78) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0D09
        end
    -- 0D04
    ctx = {}
    RET = i16(olol_setGameFlag(468, 1, ctx))
    -- 0D09
    ::L0D09::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0D13
        end
    -- 0D0E
    ctx = {}
    RET = i16(olol_createHandItem(27, 0, 0, ctx))
    -- 0D13
    ::L0D13::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0D1E
        end
    -- 0D18
    ctx = {}
    RET = i16(olol_createHandItem(159, 0, 0, ctx))
    -- 0D1E
    ::L0D1E::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0D27
        end
    -- 0D23
    ctx = {}
    RET = i16(olol_giveTakeMoney(500, ctx))
    -- 0D27
    ::L0D27::
    return RET
end

-- the function 618: the mask of the trigger 0x0400
function M.level29_inf_f618(bp, sb, ra)
    local c2, v79
    local ctx = {}
    -- 0D29
    v79 = M.level29_inf_sub_0116(617, 1, -1, 1, -60, 1, 5, 3, 0, -1, (bp - 12), bp, 3382)
    -- 0D36
    ctx = {}
    RET = i16(olol_getWallType(0, 2, ctx))
    c2 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(468, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0D4D
        end
    -- 0D48
    ctx = {}
    RET = i16(olol_setGameFlag(468, 1, ctx))
    -- 0D4D
    ::L0D4D::
    return RET
end

-- the function 590: the mask of the trigger 0x0040
function M.level29_inf_f590(bp, sb, ra)
    local v80
    local ctx = {}
    -- 0D4F
    v80 = M.level29_inf_sub_005C(182, 6, 0, 0, 0, 0, (bp - 8), bp, 3416)
    -- 0D58
    R[7] = i16(v80)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0D65
        end
    -- 0D60
    ctx = {}
    RET = i16(olol_setGameFlag(472, 1, ctx))
    -- 0D65
    ::L0D65::
    return RET
end

-- the function 592: the mask of the trigger 0x0040
function M.level29_inf_f592(bp, sb, ra)
    local v81
    local ctx = {}
    -- 0D67
    v81 = M.level29_inf_sub_005C(179, 7, 0, 0, 0, 0, (bp - 8), bp, 3440)
    -- 0D70
    R[7] = i16(v81)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0D7D
        end
    -- 0D78
    ctx = {}
    RET = i16(olol_setGameFlag(473, 1, ctx))
    -- 0D7D
    ::L0D7D::
    return RET
end

-- the function 559: the mask of the trigger 0x0002
function M.level29_inf_f559(bp, sb, ra)
    local ctx = {}
    -- 0D7F
    ctx = {}
    RET = i16(olol_getWallType(591, 0, ctx))
    if ((((((RET) == (12)) and 1 or 0))) == 0) then
            goto L0D98
        end
    -- 0D89
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(591, -1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(463, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(464, 0, ctx))
    -- 0D98
    ::L0D98::
    return RET
end

-- the function 591: the mask of the trigger 0x0040
function M.level29_inf_f591(bp, sb, ra)
    local c2
    local ctx = {}
    -- 0D9A
    ctx = {}
    RET = i16(olol_getWallType(591, 2, ctx))
    if ((((((RET) == (56)) and 1 or 0))) == 0) then
            goto L0DC0
        end
    -- 0DA4
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(591, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_setWallType(591, 2, 3, ctx))
    ctx = {}
    RET = i16(olol_setWallType(591, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(591, 3, 0, ctx))
            goto L0DD4
    -- 0DC0
    ::L0DC0::
    ctx = {}
    RET = i16(olol_testGameFlag(472, ctx))
    c2 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(473, ctx))
    if ((((((c2) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0DD4
        end
    -- 0DD1
    ctx = {}
    RET = i16(olol_blockDoor(1, ctx))
    -- 0DD4
    ::L0DD4::
    return RET
end

-- the function 309: the mask of the trigger 0x0040
function M.level29_inf_f309(bp, sb, ra)
    local ctx = {}
    -- 0DD6
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(38, 373, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(373, -1, 0, 1, ctx))
    return RET
end

-- the function 245: the mask of the trigger 0x0002
function M.level29_inf_f245(bp, sb, ra)
    local ctx = {}
    -- 0DE4
    ctx = {}
    RET = i16(olol_findAssignedMonster(247, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 311: the mask of the trigger 0x0002
function M.level29_inf_f311(bp, sb, ra)
    local ctx = {}
    -- 0DF2
    ctx = {}
    RET = i16(olol_findAssignedMonster(247, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 152: the mask of the trigger 0x0002
function M.level29_inf_f152(bp, sb, ra)
    local ctx = {}
    -- 0E00
    ctx = {}
    RET = i16(olol_findAssignedMonster(247, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 195: the mask of the trigger 0x0002
function M.level29_inf_f195(bp, sb, ra)
    local ctx = {}
    -- 0E0E
    ctx = {}
    RET = i16(olol_findAssignedMonster(257, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 229: the mask of the trigger 0x0002
function M.level29_inf_f229(bp, sb, ra)
    local ctx = {}
    -- 0E1C
    ctx = {}
    RET = i16(olol_findAssignedMonster(257, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 322: the mask of the trigger 0x0002
function M.level29_inf_f322(bp, sb, ra)
    local ctx = {}
    -- 0E2A
    ctx = {}
    RET = i16(olol_findAssignedMonster(257, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 76: the mask of the trigger 0x0002
function M.level29_inf_f76(bp, sb, ra)
    local ctx = {}
    -- 0E38
    ctx = {}
    RET = i16(olol_findAssignedMonster(78, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 80: the mask of the trigger 0x0002
function M.level29_inf_f80(bp, sb, ra)
    local ctx = {}
    -- 0E45
    ctx = {}
    RET = i16(olol_findAssignedMonster(78, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 89: the mask of the trigger 0x0002
function M.level29_inf_f89(bp, sb, ra)
    local ctx = {}
    -- 0E52
    ctx = {}
    RET = i16(olol_findAssignedMonster(123, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 187: the mask of the trigger 0x0002
function M.level29_inf_f187(bp, sb, ra)
    local ctx = {}
    -- 0E5F
    ctx = {}
    RET = i16(olol_findAssignedMonster(123, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 249: the mask of the trigger 0x0040
function M.level29_inf_f249(bp, sb, ra)
    local c78, v82
    local ctx = {}
    -- 0E6C
    v82 = M.level29_inf_sub_0116(249, 0, 202, 1, -70, 0, 0, 3, 32, -1, (bp - 12), bp, 3706)
    -- 0E7A
    R[7] = i16(v82)
    ctx = {}
    RET = i16(olol_getWallType(32, 2, ctx))
    c78 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(469, ctx))
    if ((((((c78) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0E93
        end
    -- 0E8E
    ctx = {}
    RET = i16(olol_setGameFlag(469, 1, ctx))
    -- 0E93
    ::L0E93::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0E9D
        end
    -- 0E98
    ctx = {}
    RET = i16(olol_createHandItem(78, 0, 0, ctx))
    -- 0E9D
    ::L0E9D::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0EA8
        end
    -- 0EA2
    ctx = {}
    RET = i16(olol_createHandItem(160, 0, 0, ctx))
    -- 0EA8
    ::L0EA8::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0EB1
        end
    -- 0EAD
    ctx = {}
    RET = i16(olol_giveTakeMoney(200, ctx))
    -- 0EB1
    ::L0EB1::
    return RET
end

-- the function 217: the mask of the trigger 0x0400
function M.level29_inf_f217(bp, sb, ra)
    local c2, v83
    local ctx = {}
    -- 0EB3
    v83 = M.level29_inf_sub_0116(249, 0, 202, 1, -70, 0, 0, 3, 32, -1, (bp - 12), bp, 3777)
    -- 0EC1
    ctx = {}
    RET = i16(olol_getWallType(32, 2, ctx))
    c2 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(469, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0ED8
        end
    -- 0ED3
    ctx = {}
    RET = i16(olol_setGameFlag(469, 1, ctx))
    -- 0ED8
    ::L0ED8::
    return RET
end

-- the function 204: the mask of the trigger 0x0040
function M.level29_inf_f204(bp, sb, ra)
    local c78, v84
    local ctx = {}
    -- 0EDA
    v84 = M.level29_inf_sub_0116(204, 0, 204, 0, 0, 0, 0, 3, 64, -1, (bp - 12), bp, 3816)
    -- 0EE8
    R[7] = i16(v84)
    ctx = {}
    RET = i16(olol_getWallType(64, 2, ctx))
    c78 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(470, ctx))
    if ((((((c78) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0F01
        end
    -- 0EFC
    ctx = {}
    RET = i16(olol_setGameFlag(470, 1, ctx))
    -- 0F01
    ::L0F01::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0F0C
        end
    -- 0F06
    ctx = {}
    RET = i16(olol_createHandItem(182, 0, 0, ctx))
    -- 0F0C
    ::L0F0C::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0F17
        end
    -- 0F11
    ctx = {}
    RET = i16(olol_createHandItem(216, 0, 0, ctx))
    -- 0F17
    ::L0F17::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0F1F
        end
    -- 0F1C
    ctx = {}
    RET = i16(olol_giveTakeMoney(25, ctx))
    -- 0F1F
    ::L0F1F::
    return RET
end

-- the function 172: the mask of the trigger 0x0400
function M.level29_inf_f172(bp, sb, ra)
    local ctx = {}
    -- 0F21
    return RET
end

-- the function 445: the mask of the trigger 0x0040
function M.level29_inf_f445(bp, sb, ra)
    local c78, v85
    local ctx = {}
    -- 0F23
    v85 = M.level29_inf_sub_0116(445, 2, 205, 1, -65, 0, 0, 3, 96, -1, (bp - 12), bp, 3889)
    -- 0F31
    R[7] = i16(v85)
    ctx = {}
    RET = i16(olol_getWallType(96, 2, ctx))
    c78 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(471, ctx))
    if ((((((c78) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0F4A
        end
    -- 0F45
    ctx = {}
    RET = i16(olol_setGameFlag(471, 1, ctx))
    -- 0F4A
    ::L0F4A::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0F55
        end
    -- 0F4F
    ctx = {}
    RET = i16(olol_createHandItem(218, 0, 0, ctx))
    -- 0F55
    ::L0F55::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0F60
        end
    -- 0F5A
    ctx = {}
    RET = i16(olol_createHandItem(146, 0, 0, ctx))
    -- 0F60
    ::L0F60::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0F68
        end
    -- 0F65
    ctx = {}
    RET = i16(olol_giveTakeMoney(100, ctx))
    -- 0F68
    ::L0F68::
    return RET
end

-- the function 477: the mask of the trigger 0x0400
function M.level29_inf_f477(bp, sb, ra)
    local ctx = {}
    -- 0F6A
    return RET
end

-- the function 190: the mask of the trigger 0x0002
function M.level29_inf_f190(bp, sb, ra)
    local ctx = {}
    -- 0F6C
    ctx = {}
    RET = i16(olol_findAssignedMonster(94, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_changeMonsterStat(R[7], 0, 7, ctx))
    return RET
end

-- the function 300: the mask of the trigger 0x0002
function M.level29_inf_f300(bp, sb, ra)
    local ctx = {}
    -- 0F79
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(268, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(301, -1, 1, ctx))
    return RET
end

-- the function 299: the mask of the trigger 0x0040
function M.level29_inf_f299(bp, sb, ra)
    local ctx = {}
    -- 0F8A
    ctx = {}
    RET = i16(olol_getWallType(268, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0F9D
        end
    -- 0F94
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(268, -1, 0, ctx))
    -- 0F9D
    ::L0F9D::
    return RET
end

-- the function 332: the mask of the trigger 0x0040
function M.level29_inf_f332(bp, sb, ra)
    local ctx = {}
    -- 0F9F
    ctx = {}
    RET = i16(olol_getWallType(301, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0FB2
        end
    -- 0FA9
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(301, -1, 0, ctx))
    -- 0FB2
    ::L0FB2::
    return RET
end

-- the function 250: the mask of the trigger 0x0040
function M.level29_inf_f250(bp, sb, ra)
    local ctx = {}
    -- 0FB4
    ctx = {}
    RET = i16(olol_getWallType(252, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0FC7
        end
    -- 0FBE
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(252, -1, 0, ctx))
    -- 0FC7
    ::L0FC7::
    return RET
end

-- the function 398: the mask of the trigger 0x0040
function M.level29_inf_f398(bp, sb, ra)
    local ctx = {}
    -- 0FC9
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(398, -1, 0, ctx))
    return RET
end

-- the function 496: the mask of the trigger 0x0800
function M.level29_inf_f496(bp, sb, ra)
    local ctx = {}
    -- 0FD4
    ctx = {}
    RET = i16(olol_findAssignedMonster(496, -1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getMonsterStat(R[7], 3, ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L0FED
        end
    -- 0FE4
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(497, -1, 0, ctx))
    -- 0FED
    ::L0FED::
    return RET
end

-- the function 737: the mask of the trigger 0x0040
function M.level29_inf_f737(bp, sb, ra)
    local ctx = {}
    -- 0FEF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 19, ctx))
    return RET
end

-- the function 728: the mask of the trigger 0x0040
function M.level29_inf_f728(bp, sb, ra)
    local ctx = {}
    -- 0FF6
    ctx = {}
    RET = i16(olol_setWallType(728, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(4, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(728, 128, 128, 2, 1, 0, 7, ctx))
    return RET
end

-- the function 490: the mask of the trigger 0x0002
function M.level29_inf_f490(bp, sb, ra)
    local v86, v87, v88, v89
    local ctx = {}
    -- 1010
    ctx = {}
    RET = i16(olol_testGameFlag(454, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1127
        end
    -- 1019
    ctx = {}
    RET = i16(olol_setGameFlag(454, 1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(304, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(10, 1, 112, 0, 0, i16((32) | (4)), ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(304, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 1, 1, 0, 0, 1, ctx))
    v86 = M.level29_inf_sub_0490(10, 5, 1, 0, (bp - 6), bp, 4159)
    -- 103F
    v87 = M.level29_inf_sub_049D(0, 6, 1, 0, (bp - 6), bp, 4166)
    -- 1046
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 281, 0, ctx))
    if ((RET) == 0) then
            goto L1057
        end
    -- 1050
    v88 = M.level29_inf_sub_0490(10, 7, 1, 0, (bp - 6), bp, 4182)
    -- 1056
    -- 1057
    ::L1057::
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 280, 0, ctx))
    if ((RET) == 0) then
            goto L1067
        end
    -- 1060
    v89 = M.level29_inf_sub_0490(10, 8, 1, 0, (bp - 6), bp, 4198)
    -- 1066
    -- 1067
    ::L1067::
    ctx = {}
    RET = i16(olol_loadSoundFile(305, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(11, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(12, 1, 3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 100, 200, 200, 175, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 30000, i16((16384) | (0)), 1, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 150, 100, 75, 100, 150, 100, 150, 0, 0, 80, 0, 0, 0, 0, 0, 90, 90, 90, 90, 90, 90, 90, 90, 85, 250, i16((i16((i16((16384) | (128))) | (16))) | (2)), 15, 200, -1, 1, 1, 0, 0, 10, 6, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 216, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(14, 231, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(15, 240, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(489, 128, 128, 1, 1, 0, 12, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(576, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(573, 1, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_redrawPlayfield(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(305, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(99, ctx))
    -- 1127
    ::L1127::
    return RET
end

-- the function 628: the mask of the trigger 0x0042
function M.level29_inf_f628(bp, sb, ra)
    local v90
    local ctx = {}
    -- 1129
    v90 = M.level29_inf_main((bp - 3), bp, 4397)
    -- 112D
    return RET
end

-- the function 665: the mask of the trigger 0x0042
function M.level29_inf_f665(bp, sb, ra)
    local v91
    local ctx = {}
    -- 1130
    v91 = M.level29_inf_main((bp - 3), bp, 4404)
    -- 1134
    return RET
end

-- the function 472: the mask of the trigger 0x0042
function M.level29_inf_f472(bp, sb, ra)
    local v92
    local ctx = {}
    -- 1137
    v92 = M.level29_inf_main((bp - 3), bp, 4411)
    -- 113B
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
    { name = "level29_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level29_inf_sub_001C", kind = "subroutine", index = 28, formals = 2, frame = 3 },
    { name = "level29_inf_sub_005C", kind = "subroutine", index = 92, formals = 6, frame = 3 },
    { name = "level29_inf_sub_0116", kind = "subroutine", index = 278, formals = 10, frame = 3 },
    { name = "level29_inf_sub_02F9", kind = "subroutine", index = 761, formals = 3, frame = 3 },
    { name = "level29_inf_sub_032B", kind = "subroutine", index = 811, formals = 5, frame = 3 },
    { name = "level29_inf_sub_036D", kind = "subroutine", index = 877, formals = 0, frame = 3 },
    { name = "level29_inf_sub_03BA", kind = "subroutine", index = 954, formals = 2, frame = 3 },
    { name = "level29_inf_sub_03F3", kind = "subroutine", index = 1011, formals = 2, frame = 3 },
    { name = "level29_inf_sub_040E", kind = "subroutine", index = 1038, formals = 3, frame = 3 },
    { name = "level29_inf_sub_0460", kind = "subroutine", index = 1120, formals = 5, frame = 3 },
    { name = "level29_inf_sub_0477", kind = "subroutine", index = 1143, formals = 6, frame = 3 },
    { name = "level29_inf_sub_0490", kind = "subroutine", index = 1168, formals = 4, frame = 3 },
    { name = "level29_inf_sub_049D", kind = "subroutine", index = 1181, formals = 4, frame = 3 },
    { name = "level29_inf_f1028", kind = "function", index = 1028, formals = 0, frame = 3 },
    { name = "level29_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level29_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level29_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level29_inf_f1027", kind = "function", index = 1027, formals = 0, frame = 3 },
    { name = "level29_inf_f689", kind = "function", index = 689, formals = 0, frame = 3 },
    { name = "level29_inf_f753", kind = "function", index = 753, formals = 0, frame = 3 },
    { name = "level29_inf_f815", kind = "function", index = 815, formals = 0, frame = 3 },
    { name = "level29_inf_f943", kind = "function", index = 943, formals = 0, frame = 3 },
    { name = "level29_inf_f848", kind = "function", index = 848, formals = 0, frame = 3 },
    { name = "level29_inf_f849", kind = "function", index = 849, formals = 0, frame = 3 },
    { name = "level29_inf_f853", kind = "function", index = 853, formals = 0, frame = 3 },
    { name = "level29_inf_f854", kind = "function", index = 854, formals = 0, frame = 3 },
    { name = "level29_inf_f912", kind = "function", index = 912, formals = 0, frame = 3 },
    { name = "level29_inf_f913", kind = "function", index = 913, formals = 0, frame = 3 },
    { name = "level29_inf_f917", kind = "function", index = 917, formals = 0, frame = 3 },
    { name = "level29_inf_f918", kind = "function", index = 918, formals = 0, frame = 3 },
    { name = "level29_inf_f888", kind = "function", index = 888, formals = 0, frame = 3 },
    { name = "level29_inf_f889", kind = "function", index = 889, formals = 0, frame = 3 },
    { name = "level29_inf_f926", kind = "function", index = 926, formals = 0, frame = 3 },
    { name = "level29_inf_f987", kind = "function", index = 987, formals = 0, frame = 3 },
    { name = "level29_inf_f991", kind = "function", index = 991, formals = 0, frame = 3 },
    { name = "level29_inf_f989", kind = "function", index = 989, formals = 0, frame = 3 },
    { name = "level29_inf_f921", kind = "function", index = 921, formals = 0, frame = 3 },
    { name = "level29_inf_f920", kind = "function", index = 920, formals = 0, frame = 3 },
    { name = "level29_inf_f807", kind = "function", index = 807, formals = 0, frame = 3 },
    { name = "level29_inf_f935", kind = "function", index = 935, formals = 0, frame = 3 },
    { name = "level29_inf_f840", kind = "function", index = 840, formals = 0, frame = 3 },
    { name = "level29_inf_f841", kind = "function", index = 841, formals = 0, frame = 3 },
    { name = "level29_inf_f842", kind = "function", index = 842, formals = 0, frame = 3 },
    { name = "level29_inf_f844", kind = "function", index = 844, formals = 0, frame = 3 },
    { name = "level29_inf_f845", kind = "function", index = 845, formals = 0, frame = 3 },
    { name = "level29_inf_f846", kind = "function", index = 846, formals = 0, frame = 3 },
    { name = "level29_inf_f904", kind = "function", index = 904, formals = 0, frame = 3 },
    { name = "level29_inf_f905", kind = "function", index = 905, formals = 0, frame = 3 },
    { name = "level29_inf_f906", kind = "function", index = 906, formals = 0, frame = 3 },
    { name = "level29_inf_f908", kind = "function", index = 908, formals = 0, frame = 3 },
    { name = "level29_inf_f909", kind = "function", index = 909, formals = 0, frame = 3 },
    { name = "level29_inf_f910", kind = "function", index = 910, formals = 0, frame = 3 },
    { name = "level29_inf_f871", kind = "function", index = 871, formals = 0, frame = 3 },
    { name = "level29_inf_f873", kind = "function", index = 873, formals = 0, frame = 3 },
    { name = "level29_inf_f876", kind = "function", index = 876, formals = 0, frame = 3 },
    { name = "level29_inf_f878", kind = "function", index = 878, formals = 0, frame = 3 },
    { name = "level29_inf_f851", kind = "function", index = 851, formals = 0, frame = 3 },
    { name = "level29_inf_f833", kind = "function", index = 833, formals = 0, frame = 3 },
    { name = "level29_inf_f897", kind = "function", index = 897, formals = 0, frame = 3 },
    { name = "level29_inf_f837", kind = "function", index = 837, formals = 0, frame = 3 },
    { name = "level29_inf_f901", kind = "function", index = 901, formals = 0, frame = 3 },
    { name = "level29_inf_f834", kind = "function", index = 834, formals = 0, frame = 3 },
    { name = "level29_inf_f898", kind = "function", index = 898, formals = 0, frame = 3 },
    { name = "level29_inf_f836", kind = "function", index = 836, formals = 0, frame = 3 },
    { name = "level29_inf_f900", kind = "function", index = 900, formals = 0, frame = 3 },
    { name = "level29_inf_f867", kind = "function", index = 867, formals = 0, frame = 3 },
    { name = "level29_inf_f995", kind = "function", index = 995, formals = 0, frame = 3 },
    { name = "level29_inf_f709", kind = "function", index = 709, formals = 0, frame = 3 },
    { name = "level29_inf_f744", kind = "function", index = 744, formals = 0, frame = 3 },
    { name = "level29_inf_f645", kind = "function", index = 645, formals = 0, frame = 3 },
    { name = "level29_inf_f648", kind = "function", index = 648, formals = 0, frame = 3 },
    { name = "level29_inf_f517", kind = "function", index = 517, formals = 0, frame = 3 },
    { name = "level29_inf_f609", kind = "function", index = 609, formals = 0, frame = 3 },
    { name = "level29_inf_f598", kind = "function", index = 598, formals = 0, frame = 3 },
    { name = "level29_inf_f534", kind = "function", index = 534, formals = 0, frame = 3 },
    { name = "level29_inf_f617", kind = "function", index = 617, formals = 0, frame = 3 },
    { name = "level29_inf_f618", kind = "function", index = 618, formals = 0, frame = 3 },
    { name = "level29_inf_f590", kind = "function", index = 590, formals = 0, frame = 3 },
    { name = "level29_inf_f592", kind = "function", index = 592, formals = 0, frame = 3 },
    { name = "level29_inf_f559", kind = "function", index = 559, formals = 0, frame = 3 },
    { name = "level29_inf_f591", kind = "function", index = 591, formals = 0, frame = 3 },
    { name = "level29_inf_f309", kind = "function", index = 309, formals = 0, frame = 3 },
    { name = "level29_inf_f245", kind = "function", index = 245, formals = 0, frame = 3 },
    { name = "level29_inf_f311", kind = "function", index = 311, formals = 0, frame = 3 },
    { name = "level29_inf_f152", kind = "function", index = 152, formals = 0, frame = 3 },
    { name = "level29_inf_f195", kind = "function", index = 195, formals = 0, frame = 3 },
    { name = "level29_inf_f229", kind = "function", index = 229, formals = 0, frame = 3 },
    { name = "level29_inf_f322", kind = "function", index = 322, formals = 0, frame = 3 },
    { name = "level29_inf_f76", kind = "function", index = 76, formals = 0, frame = 3 },
    { name = "level29_inf_f80", kind = "function", index = 80, formals = 0, frame = 3 },
    { name = "level29_inf_f89", kind = "function", index = 89, formals = 0, frame = 3 },
    { name = "level29_inf_f187", kind = "function", index = 187, formals = 0, frame = 3 },
    { name = "level29_inf_f249", kind = "function", index = 249, formals = 0, frame = 3 },
    { name = "level29_inf_f217", kind = "function", index = 217, formals = 0, frame = 3 },
    { name = "level29_inf_f204", kind = "function", index = 204, formals = 0, frame = 3 },
    { name = "level29_inf_f172", kind = "function", index = 172, formals = 0, frame = 3 },
    { name = "level29_inf_f445", kind = "function", index = 445, formals = 0, frame = 3 },
    { name = "level29_inf_f477", kind = "function", index = 477, formals = 0, frame = 3 },
    { name = "level29_inf_f190", kind = "function", index = 190, formals = 0, frame = 3 },
    { name = "level29_inf_f300", kind = "function", index = 300, formals = 0, frame = 3 },
    { name = "level29_inf_f299", kind = "function", index = 299, formals = 0, frame = 3 },
    { name = "level29_inf_f332", kind = "function", index = 332, formals = 0, frame = 3 },
    { name = "level29_inf_f250", kind = "function", index = 250, formals = 0, frame = 3 },
    { name = "level29_inf_f398", kind = "function", index = 398, formals = 0, frame = 3 },
    { name = "level29_inf_f496", kind = "function", index = 496, formals = 0, frame = 3 },
    { name = "level29_inf_f737", kind = "function", index = 737, formals = 0, frame = 3 },
    { name = "level29_inf_f728", kind = "function", index = 728, formals = 0, frame = 3 },
    { name = "level29_inf_f490", kind = "function", index = 490, formals = 0, frame = 3 },
    { name = "level29_inf_f628", kind = "function", index = 628, formals = 0, frame = 3 },
    { name = "level29_inf_f665", kind = "function", index = 665, formals = 0, frame = 3 },
    { name = "level29_inf_f472", kind = "function", index = 472, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "TOADSERP.SHP",
    "VIPER.SHP",
    "LIZLISP",
    "CHULLM",
    "LIZBITE",
    "SERP_EXE.SHP",
    "EXECTNR.SHP",
    "MINOTD",
    "LION1",
    "GRAZERD",
    "TAUNT",
    "SCO_TOAD.SHP",
    "TOAD.SHP",
    "DETHDSKM",
    "WORMMOV",
    "DETHDSKD",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1028] = 65535,
    [1024] = 65535,
    [1025] = 65535,
    [1026] = 65535,
    [1027] = 65535,
    [689] = 131,
    [753] = 2,
    [815] = 64,
    [943] = 64,
    [848] = 2,
    [849] = 2,
    [853] = 2,
    [854] = 2,
    [912] = 2,
    [913] = 2,
    [917] = 2,
    [918] = 2,
    [888] = 32832,
    [889] = 130,
    [926] = 64,
    [987] = 64,
    [991] = 64,
    [989] = 2,
    [921] = 64,
    [920] = 64,
    [807] = 64,
    [935] = 64,
    [840] = 2,
    [841] = 2,
    [842] = 2,
    [844] = 2,
    [845] = 2,
    [846] = 2,
    [904] = 2,
    [905] = 2,
    [906] = 2,
    [908] = 2,
    [909] = 2,
    [910] = 2,
    [871] = 64,
    [873] = 130,
    [876] = 64,
    [878] = 130,
    [851] = 64,
    [833] = 64,
    [897] = 64,
    [837] = 64,
    [901] = 64,
    [834] = 384,
    [898] = 384,
    [836] = 384,
    [900] = 384,
    [867] = 394,
    [995] = 256,
    [709] = 2,
    [744] = 64,
    [645] = 2,
    [648] = 64,
    [517] = 64,
    [609] = 2,
    [598] = 2,
    [534] = 10,
    [617] = 64,
    [618] = 1024,
    [590] = 64,
    [592] = 64,
    [559] = 2,
    [591] = 64,
    [309] = 64,
    [245] = 2,
    [311] = 2,
    [152] = 2,
    [195] = 2,
    [229] = 2,
    [322] = 2,
    [76] = 2,
    [80] = 2,
    [89] = 2,
    [187] = 2,
    [249] = 64,
    [217] = 1024,
    [204] = 64,
    [172] = 1024,
    [445] = 64,
    [477] = 1024,
    [190] = 2,
    [300] = 2,
    [299] = 64,
    [332] = 64,
    [250] = 64,
    [398] = 64,
    [496] = 2048,
    [737] = 64,
    [728] = 64,
    [490] = 2,
    [628] = 66,
    [665] = 66,
    [472] = 66,
}

return M
