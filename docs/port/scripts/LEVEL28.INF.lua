-- Lands of Lore: the script LEVEL28.INF (the pack L28.PAK)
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
function M.level28_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    ::L0000::
    ctx = {}
    RET = i16(olol_characterSays(-2, -1, -1, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L000C
        end
    -- 000A
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0000
    -- 000C
    ::L000C::
    return RET
end

-- the subroutine at 000D
function M.level28_inf_sub_000D(bp, sb, ra)
    local c1
    local ctx = {}
    -- 000D
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0019
        end
    -- 0012
    ctx = {}
    RET = i16(olol_moveParty(i16((i16((R[6]) ~ (2))) + (6)), ctx))
    -- 0019
    ::L0019::
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c1 = i16((RET) + (5))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (5)), -32768, 0, 2, ctx))
    return RET
end

-- the subroutine at 0029
function M.level28_inf_sub_0029(a1, a2, bp, sb, ra)
    local c2
    local ctx = {}
    -- 0029
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c2 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c2) ~= 0) or ((((((((((a2) <= (RET)) and 1 or 0))) ~= 0) and ((((((0) < (a2)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0055
        end
    -- 003D
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L0051
        end
    -- 0046
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 28, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 0051
    ::L0051::
    RET = i16(1)
    do
        return RET
    end
    -- 0055
    ::L0055::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (28)) and 1 or 0))) == 0) then
            goto L0069
        end
    -- 005E
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 27, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 0069
    ::L0069::
    RET = i16(0)
    return RET
end

-- the subroutine at 006D
function M.level28_inf_sub_006D(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 006D
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (37)) and 1 or 0))) == 0) then
            goto L007C
        end
    -- 0076
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
            goto L00C4
    -- 007C
    ::L007C::
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 37, ctx))
    ctx = {}
    RET = i16(olol_getItemOnPos(a1, -1, -1, 1, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0097
        end
    -- 008C
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, a5, 1, ctx))
    -- 0097
    ::L0097::
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L00C4
        end
    -- 00A0
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_delay(90, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(4, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setPaletteBrightness(8, 1, ctx))
    ctx = {}
    RET = i16(olol_delay(50, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a4, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a3, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_setPaletteBrightness(R[7], 1, ctx))
    -- 00C4
    ::L00C4::
    return RET
end

-- the subroutine at 00C5
function M.level28_inf_sub_00C5(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 00C5
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) ~= (37)) and 1 or 0))) == 0) then
            goto L00CF
        end
    -- 00CE
    do
        return RET
    end
    -- 00CF
    ::L00CF::
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L00E1
        end
    -- 00D5
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, a5, 1, ctx))
    do
        return RET
    end
    -- 00E1
    ::L00E1::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L00E7
        end
    -- 00E6
    do
        return RET
    end
    -- 00E7
    ::L00E7::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_delay(90, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(4, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setPaletteBrightness(8, 1, ctx))
    ctx = {}
    RET = i16(olol_delay(50, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a4, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a3, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_setPaletteBrightness(R[7], 1, ctx))
    return RET
end

-- the subroutine at 0111
function M.level28_inf_sub_0111(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(273)
    local c3
    local ctx = {}
    -- 0111
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0123
        end
    -- 011A
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 42, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0123
    ::L0123::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L013F
        end
    -- 0133
    c3 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 41, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 013F
    ::L013F::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L014B
        end
    -- 0144
    c3 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L0151
    -- 014B
    ::L014B::
    c3 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 0151
    ::L0151::
    if ((((((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) and ((((((a4) ~= (-2)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0170
        end
    -- 0166
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 40, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0170
    ::L0170::
    if ((((((c3) == (245)) and 1 or 0))) == 0) then
            goto L01A0
        end
    -- 0176
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L0188
        end
    -- 017B
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0188
    ::L0188::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L019F
        end
    -- 0191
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
    -- 019F
    ::L019F::
            goto L01A1
    -- 01A0
    ::L01A0::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 01A1
    ::L01A1::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L01B8
        end
    -- 01A6
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L01B0
        end
    -- 01AB
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L01B8
    -- 01B0
    ::L01B0::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 01B8
    ::L01B8::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c3) == (a1)) and 1 or 0))) == 0) then
            goto L01C5
        end
    -- 01C0
    RET = i16(2)
    do
        return RET
    end
    -- 01C5
    ::L01C5::
    RET = i16(1)
    return RET
end

-- the subroutine at 01CB
function M.level28_inf_sub_01CB(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(459)
    local c2, c4, c5
    local ctx = {}
    -- 01CB
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L01D8
        end
    -- 01D4
    RET = i16(0)
    do
        return RET
    end
    -- 01D8
    ::L01D8::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L02F5
        end
    -- 01E4
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c4) == (32)) and 1 or 0))) ~= 0) or ((((((c4) == (35)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02AC
        end
    -- 01F6
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L0242
        end
    -- 01FC
    if ((a4) == 0) then
            goto L0235
        end
    -- 01FF
    c5 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0221
        end
    -- 0208
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c4) == (32)) and 1 or 0))) == 0) then
            goto L0216
        end
    -- 0210
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
            goto L021B
    -- 0216
    ::L0216::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 021B
    ::L021B::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0230
    -- 0221
    ::L0221::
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
    -- 0230
    ::L0230::
    RET = i16(0)
    do
        return RET
    end
    -- 0235
    ::L0235::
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
    -- 0242
    ::L0242::
    if ((((((((((F.l2) == (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0268
        end
    -- 024B
    c5 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c4) == (32)) and 1 or 0))) == 0) then
            goto L025A
        end
    -- 0254
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
            goto L025F
    -- 025A
    ::L025A::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 025F
    ::L025F::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0268
    ::L0268::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L027C
        end
    -- 0272
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 027C
    ::L027C::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c4) == (32)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0297
        end
    -- 028C
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L029D
    -- 0297
    ::L0297::
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    -- 029D
    ::L029D::
    if ((((((0) < (c5)) and 1 or 0))) == 0) then
            goto L02A7
        end
    -- 02A2
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 02A7
    ::L02A7::
    RET = i16(0)
    do
        return RET
    end
    -- 02AC
    ::L02AC::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L02BB
        end
    -- 02B1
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
    -- 02BB
    ::L02BB::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L02DC
        end
    -- 02C6
    if ((((((c4) == (33)) and 1 or 0))) == 0) then
            goto L02D2
        end
    -- 02CB
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L02D8
    -- 02D2
    ::L02D2::
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 02D8
    ::L02D8::
    RET = i16(0)
    do
        return RET
    end
    -- 02DC
    ::L02DC::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L02E9
        end
    -- 02E3
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L02F0
    -- 02E9
    ::L02E9::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 02F0
    ::L02F0::
    RET = i16(R[7])
    do
        return RET
    end
    -- 02F5
    ::L02F5::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0365
        end
    -- 02FB
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0365
        end
    -- 0304
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L033B
        end
    -- 0311
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    if ((((((c4) == (32)) and 1 or 0))) == 0) then
            goto L0330
        end
    -- 031A
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L032A
        end
    -- 031F
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L032F
    -- 032A
    ::L032A::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 35, ctx))
    -- 032F
    ::L032F::
            goto L033A
    -- 0330
    ::L0330::
    if ((((((c4) == (33)) and 1 or 0))) == 0) then
            goto L033A
        end
    -- 0335
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 033A
    ::L033A::
            goto L0347
    -- 033B
    ::L033B::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 0347
    ::L0347::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c2 = ((((RET) ~= (32)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0362
        end
    -- 0358
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L0365
    -- 0362
    ::L0362::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 0365
    ::L0365::
    RET = i16(0)
    return RET
end

-- the subroutine at 036B
function M.level28_inf_sub_036B(a1, a2, a3, a4, bp, sb, ra)
    local c2, c6
    local ctx = {}
    -- 036B
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (42)) and 1 or 0))) == 0) then
            goto L037D
        end
    -- 0377
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
            goto L03B5
    -- 037D
    ::L037D::
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 42, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L03B5
        end
    -- 0393
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    if ((a4) == 0) then
            goto L03AF
        end
    -- 03AA
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
    -- 03AF
    ::L03AF::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
    -- 03B5
    ::L03B5::
    return RET
end

-- the subroutine at 03B6
function M.level28_inf_sub_03B6(a1, a2, a3, bp, sb, ra)
    local c6, c7
    local ctx = {}
    -- 03B6
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (42)) and 1 or 0))) == 0) then
            goto L03E7
        end
    -- 03BF
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L03DF
        end
    -- 03C4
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
            goto L03E7
    -- 03DF
    ::L03DF::
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    -- 03E7
    ::L03E7::
    return RET
end

-- the subroutine at 03E8
function M.level28_inf_sub_03E8(a1, a2, a3, bp, sb, ra)
    local c6, c8
    local ctx = {}
    -- 03E8
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (42)) and 1 or 0))) == 0) then
            goto L041E
        end
    -- 03F1
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0416
        end
    -- 03F6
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
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L041E
    -- 0416
    ::L0416::
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    -- 041E
    ::L041E::
    return RET
end

-- the subroutine at 041F
function M.level28_inf_sub_041F(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 041F
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L042E
        end
    -- 0425
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 042E
    ::L042E::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L044D
        end
    -- 0438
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
            goto L0466
    -- 044D
    ::L044D::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0461
        end
    -- 0452
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L0466
    -- 0461
    ::L0461::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0466
    ::L0466::
    return RET
end

-- the subroutine at 0467
function M.level28_inf_sub_0467(a1, a2, bp, sb, ra)
    local F = M.frame(1127)
    local c10, c11, c12, c9, p13
    local ctx = {}
    -- 0467
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l2 = i16(RET)
    p13 = (F.l1 or 0)
    if ((((((((((((((F.l2) == (76)) and 1 or 0))) ~= 0) or ((((((F.l2) == (77)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (78)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L048F
        end
    -- 047B
    c9 = i16((F.l2) - (76))
    c10 = F.l2
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    F.l1 = i16(i16((c9) + (RET)))
    c11 = F.l1
    c12 = F.l1
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(a1, a2, F.l1, 3, ctx))
    p13 = c12
    -- 048F
    ::L048F::
    return RET
end

-- the subroutine at 0491
function M.level28_inf_sub_0491(a1, a2, bp, sb, ra)
    local F = M.frame(1169)
    local c10, c12, c14, c9, p15
    local ctx = {}
    -- 0491
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l2 = i16(RET)
    p15 = (F.l1 or 0)
    if ((((((((((((((((((((((((((F.l2) == (45)) and 1 or 0))) ~= 0) or ((((((F.l2) == (46)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (47)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (48)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (49)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (50)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04C8
        end
    -- 04B1
    c9 = i16((F.l2) - (45))
    c10 = F.l2
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    F.l1 = i16(i16((c9) + (RET)))
    c14 = F.l1
    c12 = F.l1
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(a1, a2, F.l1, 6, ctx))
    p15 = c12
    -- 04C8
    ::L04C8::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level28_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 04CB
    ctx = {}
    RET = i16(olol_setMusicTrack(306, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (2)), ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((60) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, 10, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level28_inf_f1025(bp, sb, ra)
    local ctx = {}
    -- 04E1
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (967)) and 1 or 0))) == 0) then
            goto L0508
        end
    -- 04EB
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0508
        end
    -- 04F5
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 964, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 964, 128, 128, 8, 1, -1, -1, ctx))
    -- 0508
    ::L0508::
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level28_inf_f1026(bp, sb, ra)
    local ctx = {}
    -- 050A
    ctx = {}
    RET = i16(olol_getWallType(932, 0, ctx))
    if ((((((RET) == (12)) and 1 or 0))) == 0) then
            goto L0523
        end
    -- 0514
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(930, 128, 128, 0, 1, 0, 4, ctx))
    -- 0523
    ::L0523::
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(916, 128, 128, 2, 2, 0, 4, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(282, 128, 128, 0, 1, 0, 4, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(515, 128, 128, 3, 1, 0, 4, ctx))
    return RET
end

-- the function 1027: the mask of the trigger 0xFFFF
function M.level28_inf_f1027(bp, sb, ra)
    local c2, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52
    local ctx = {}
    -- 0552
    ctx = {}
    RET = i16(olol_testGameFlag(474, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05B5
        end
    -- 055B
    v16 = M.level28_inf_sub_0467(301, 0, (bp - 4), bp, 1376)
    -- 0560
    v17 = M.level28_inf_sub_0467(260, 1, (bp - 4), bp, 1382)
    -- 0566
    v18 = M.level28_inf_sub_0467(739, 0, (bp - 4), bp, 1388)
    -- 056C
    v19 = M.level28_inf_sub_0467(545, 1, (bp - 4), bp, 1394)
    -- 0572
    v20 = M.level28_inf_sub_0467(933, 1, (bp - 4), bp, 1400)
    -- 0578
    v21 = M.level28_inf_sub_0467(1013, 0, (bp - 4), bp, 1406)
    -- 057E
    v22 = M.level28_inf_sub_0467(824, 2, (bp - 4), bp, 1412)
    -- 0584
    v23 = M.level28_inf_sub_0467(595, 2, (bp - 4), bp, 1418)
    -- 058A
    v24 = M.level28_inf_sub_0467(325, 2, (bp - 4), bp, 1424)
    -- 0590
    v25 = M.level28_inf_sub_0467(210, 0, (bp - 4), bp, 1430)
    -- 0596
    v26 = M.level28_inf_sub_0467(70, 1, (bp - 4), bp, 1435)
    -- 059B
    v27 = M.level28_inf_sub_0467(300, 2, (bp - 4), bp, 1441)
    -- 05A1
    v28 = M.level28_inf_sub_0467(275, 2, (bp - 4), bp, 1447)
    -- 05A7
    v29 = M.level28_inf_sub_0467(894, 3, (bp - 4), bp, 1453)
    -- 05AD
    v30 = M.level28_inf_sub_0467(791, 3, (bp - 4), bp, 1459)
    -- 05B3
            goto L060E
    -- 05B5
    ::L05B5::
    v31 = M.level28_inf_sub_0491(301, 0, (bp - 4), bp, 1466)
    -- 05BA
    v32 = M.level28_inf_sub_0491(260, 1, (bp - 4), bp, 1472)
    -- 05C0
    v33 = M.level28_inf_sub_0491(739, 0, (bp - 4), bp, 1478)
    -- 05C6
    v34 = M.level28_inf_sub_0491(545, 1, (bp - 4), bp, 1484)
    -- 05CC
    v35 = M.level28_inf_sub_0491(933, 1, (bp - 4), bp, 1490)
    -- 05D2
    v36 = M.level28_inf_sub_0491(1013, 0, (bp - 4), bp, 1496)
    -- 05D8
    v37 = M.level28_inf_sub_0491(824, 2, (bp - 4), bp, 1502)
    -- 05DE
    v38 = M.level28_inf_sub_0491(595, 2, (bp - 4), bp, 1508)
    -- 05E4
    v39 = M.level28_inf_sub_0491(325, 2, (bp - 4), bp, 1514)
    -- 05EA
    v40 = M.level28_inf_sub_0491(210, 0, (bp - 4), bp, 1520)
    -- 05F0
    v41 = M.level28_inf_sub_0491(70, 1, (bp - 4), bp, 1525)
    -- 05F5
    v42 = M.level28_inf_sub_0491(300, 2, (bp - 4), bp, 1531)
    -- 05FB
    v43 = M.level28_inf_sub_0491(275, 2, (bp - 4), bp, 1537)
    -- 0601
    v44 = M.level28_inf_sub_0491(894, 3, (bp - 4), bp, 1543)
    -- 0607
    v45 = M.level28_inf_sub_0491(791, 3, (bp - 4), bp, 1549)
    -- 060D
    -- 060E
    ::L060E::
    v46 = M.level28_inf_sub_0491(97, 1, (bp - 4), bp, 1554)
    -- 0612
    v47 = M.level28_inf_sub_0491(458, 0, (bp - 4), bp, 1560)
    -- 0618
    v48 = M.level28_inf_sub_0491(42, 3, (bp - 4), bp, 1565)
    -- 061D
    v49 = M.level28_inf_sub_0491(686, 0, (bp - 4), bp, 1571)
    -- 0623
    v50 = M.level28_inf_sub_0491(592, 0, (bp - 4), bp, 1577)
    -- 0629
    v51 = M.level28_inf_sub_0491(173, 1, (bp - 4), bp, 1583)
    -- 062F
    v52 = M.level28_inf_sub_0491(486, 3, (bp - 4), bp, 1589)
    -- 0635
    ctx = {}
    RET = i16(olol_rollDice(1, 13, ctx))
    c2 = i16((RET) + (5))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, i16((RET) + (5)), ctx))
    return RET
end

-- the function 904: the mask of the trigger 0x0083
function M.level28_inf_f904(bp, sb, ra)
    local v53
    local ctx = {}
    -- 0643
    v53 = M.level28_inf_sub_041F(904, 936, 0, 27, 904, (bp - 7), bp, 1613)
    -- 064D
    return RET
end

-- the function 999: the mask of the trigger 0x0040
function M.level28_inf_f999(bp, sb, ra)
    local ctx = {}
    -- 0650
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(932, 0, ctx))
    return RET
end

-- the function 963: the mask of the trigger 0x0040
function M.level28_inf_f963(bp, sb, ra)
    local ctx = {}
    -- 065A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 43, ctx))
    return RET
end

-- the function 868: the mask of the trigger 0x0040
function M.level28_inf_f868(bp, sb, ra)
    local ctx = {}
    -- 0661
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(932, 0, ctx))
    return RET
end

-- the function 836: the mask of the trigger 0x0002
function M.level28_inf_f836(bp, sb, ra)
    local ctx = {}
    -- 0668
    return RET
end

-- the function 838: the mask of the trigger 0x000A
function M.level28_inf_f838(bp, sb, ra)
    local ctx = {}
    -- 066A
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(839, -1, 0, 1, ctx))
    return RET
end

-- the function 712: the mask of the trigger 0x0080
function M.level28_inf_f712(bp, sb, ra)
    local ctx = {}
    -- 0676
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(712, 2, 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(712, 28, 642, 0, 0, 1, ctx))
    return RET
end

-- the function 973: the mask of the trigger 0x0040
function M.level28_inf_f973(bp, sb, ra)
    local c55, v54
    local ctx = {}
    -- 068B
    v54 = M.level28_inf_sub_01CB(973, 3, -1, 1, -60, 1, 10, 2, 0, -1, (bp - 12), bp, 1688)
    -- 0698
    R[7] = i16(v54)
    ctx = {}
    RET = i16(olol_getWallType(0, 2, ctx))
    c55 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(433, ctx))
    if ((((((c55) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L06B1
        end
    -- 06AC
    ctx = {}
    RET = i16(olol_setGameFlag(433, 1, ctx))
    -- 06B1
    ::L06B1::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L06BB
        end
    -- 06B6
    ctx = {}
    RET = i16(olol_createHandItem(109, 0, 0, ctx))
    -- 06BB
    ::L06BB::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L06C5
        end
    -- 06C0
    ctx = {}
    RET = i16(olol_createHandItem(45, 0, 0, ctx))
    -- 06C5
    ::L06C5::
    return RET
end

-- the function 972: the mask of the trigger 0x0400
function M.level28_inf_f972(bp, sb, ra)
    local c2, v56
    local ctx = {}
    -- 06C7
    v56 = M.level28_inf_sub_01CB(973, 3, -1, 1, -80, 1, 10, 2, 0, -1, (bp - 12), bp, 1748)
    -- 06D4
    ctx = {}
    RET = i16(olol_getWallType(0, 2, ctx))
    c2 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(433, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L06EB
        end
    -- 06E6
    ctx = {}
    RET = i16(olol_setGameFlag(433, 1, ctx))
    -- 06EB
    ::L06EB::
    return RET
end

-- the function 816: the mask of the trigger 0x0040
function M.level28_inf_f816(bp, sb, ra)
    local ctx = {}
    -- 06ED
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(816, -1, 1, ctx))
    return RET
end

-- the function 754: the mask of the trigger 0x0040
function M.level28_inf_f754(bp, sb, ra)
    local c55, v57
    local ctx = {}
    -- 06F8
    v57 = M.level28_inf_sub_01CB(754, 3, -1, 1, -80, 1, 10, 2, 32, -1, (bp - 12), bp, 1797)
    -- 0705
    R[7] = i16(v57)
    ctx = {}
    RET = i16(olol_getWallType(32, 2, ctx))
    c55 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(434, ctx))
    if ((((((c55) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L071E
        end
    -- 0719
    ctx = {}
    RET = i16(olol_setGameFlag(434, 1, ctx))
    -- 071E
    ::L071E::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0729
        end
    -- 0723
    ctx = {}
    RET = i16(olol_createHandItem(229, 0, 0, ctx))
    -- 0729
    ::L0729::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0733
        end
    -- 072E
    ctx = {}
    RET = i16(olol_createHandItem(69, 0, 0, ctx))
    -- 0733
    ::L0733::
    return RET
end

-- the function 753: the mask of the trigger 0x0400
function M.level28_inf_f753(bp, sb, ra)
    local c2, v58
    local ctx = {}
    -- 0735
    v58 = M.level28_inf_sub_01CB(754, 3, -1, 1, -80, 1, 10, 2, 32, -1, (bp - 12), bp, 1858)
    -- 0742
    ctx = {}
    RET = i16(olol_getWallType(32, 2, ctx))
    c2 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(434, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0759
        end
    -- 0754
    ctx = {}
    RET = i16(olol_setGameFlag(434, 1, ctx))
    -- 0759
    ::L0759::
    return RET
end

-- the function 950: the mask of the trigger 0x0040
function M.level28_inf_f950(bp, sb, ra)
    local ctx = {}
    -- 075B
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(1014, 0, 31, 1, ctx))
    return RET
end

-- the function 988: the mask of the trigger 0x0040
function M.level28_inf_f988(bp, sb, ra)
    local v59
    local ctx = {}
    -- 0767
    v59 = M.level28_inf_sub_01CB(988, 3, -1, 1, -25, 0, 0, 4, 64, -1, (bp - 12), bp, 1908)
    -- 0774
    R[7] = i16(v59)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0782
        end
    -- 077C
    ctx = {}
    RET = i16(olol_createHandItem(279, 0, 0, ctx))
    -- 0782
    ::L0782::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L078D
        end
    -- 0787
    ctx = {}
    RET = i16(olol_createHandItem(270, 0, 0, ctx))
    -- 078D
    ::L078D::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0798
        end
    -- 0792
    ctx = {}
    RET = i16(olol_createHandItem(272, 0, 0, ctx))
    -- 0798
    ::L0798::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L07A1
        end
    -- 079D
    ctx = {}
    RET = i16(olol_giveTakeMoney(500, ctx))
    -- 07A1
    ::L07A1::
    return RET
end

-- the function 987: the mask of the trigger 0x0400
function M.level28_inf_f987(bp, sb, ra)
    local v60
    local ctx = {}
    -- 07A3
    v60 = M.level28_inf_sub_01CB(988, 3, -1, 1, -80, 0, 0, 0, 64, -1, (bp - 12), bp, 1968)
    -- 07B0
    return RET
end

-- the function 822: the mask of the trigger 0x0040
function M.level28_inf_f822(bp, sb, ra)
    local v61
    local ctx = {}
    -- 07B3
    v61 = M.level28_inf_sub_0111(-1, 821, 0, -2, 1, -40, (bp - 8), bp, 1980)
    -- 07BC
    R[7] = i16(v61)
    return RET
end

-- the function 702: the mask of the trigger 0x0040
function M.level28_inf_f702(bp, sb, ra)
    local v62
    local ctx = {}
    -- 07C1
    v62 = M.level28_inf_sub_0111(-1, 733, 0, -2, 1, -60, (bp - 8), bp, 1994)
    -- 07CA
    R[7] = i16(v62)
    return RET
end

-- the function 829: the mask of the trigger 0x0040
function M.level28_inf_f829(bp, sb, ra)
    local ctx = {}
    -- 07CF
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(828, 0, 31, 2, ctx))
    return RET
end

-- the function 343: the mask of the trigger 0x0040
function M.level28_inf_f343(bp, sb, ra)
    local ctx = {}
    -- 07DB
    ctx = {}
    RET = i16(olol_testGameFlag(438, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L07EC
        end
    -- 07E4
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(342, 0, ctx))
    -- 07EC
    ::L07EC::
    return RET
end

-- the function 278: the mask of the trigger 0x0040
function M.level28_inf_f278(bp, sb, ra)
    local v63
    local ctx = {}
    -- 07EE
    v63 = M.level28_inf_sub_0111(203, 1, 0, 0, 0, 0, (bp - 8), bp, 2039)
    -- 07F7
    R[7] = i16(v63)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0804
        end
    -- 07FF
    ctx = {}
    RET = i16(olol_setGameFlag(438, 1, ctx))
    -- 0804
    ::L0804::
    return RET
end

-- the function 374: the mask of the trigger 0x0083
function M.level28_inf_f374(bp, sb, ra)
    local c64, v65
    local ctx = {}
    -- 0806
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c64 = RET
    v65 = M.level28_inf_sub_00C5(374, 28, 556, c64, 0, (bp - 7), bp, 2064)
    -- 0810
    return RET
end

-- the function 375: the mask of the trigger 0x0040
function M.level28_inf_f375(bp, sb, ra)
    local c64, v66
    local ctx = {}
    -- 0813
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c64 = RET
    v66 = M.level28_inf_sub_006D(374, 28, 556, c64, 0, (bp - 7), bp, 2077)
    -- 081D
    return RET
end

-- the function 341: the mask of the trigger 0x0040
function M.level28_inf_f341(bp, sb, ra)
    local ctx = {}
    -- 0820
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(372, 0, ctx))
    return RET
end

-- the function 339: the mask of the trigger 0x0040
function M.level28_inf_f339(bp, sb, ra)
    local ctx = {}
    -- 082A
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(338, 0, ctx))
    return RET
end

-- the function 217: the mask of the trigger 0x0040
function M.level28_inf_f217(bp, sb, ra)
    local v67
    local ctx = {}
    -- 0834
    v67 = M.level28_inf_sub_0111(208, 249, 3, -2, 1, -95, (bp - 8), bp, 2110)
    -- 083E
    R[7] = i16(v67)
    return RET
end

-- the function 246: the mask of the trigger 0x0040
function M.level28_inf_f246(bp, sb, ra)
    local c55, v68
    local ctx = {}
    -- 0843
    v68 = M.level28_inf_sub_01CB(246, 1, -1, 1, -85, 0, 0, 3, 96, -1, (bp - 12), bp, 2128)
    -- 0850
    R[7] = i16(v68)
    ctx = {}
    RET = i16(olol_getWallType(96, 2, ctx))
    c55 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(436, ctx))
    if ((((((c55) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0869
        end
    -- 0864
    ctx = {}
    RET = i16(olol_setGameFlag(436, 1, ctx))
    -- 0869
    ::L0869::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0873
        end
    -- 086E
    ctx = {}
    RET = i16(olol_createHandItem(123, 0, 0, ctx))
    -- 0873
    ::L0873::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L087E
        end
    -- 0878
    ctx = {}
    RET = i16(olol_createHandItem(144, 0, 0, ctx))
    -- 087E
    ::L087E::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0889
        end
    -- 0883
    ctx = {}
    RET = i16(olol_createHandItem(217, 0, 0, ctx))
    -- 0889
    ::L0889::
    return RET
end

-- the function 247: the mask of the trigger 0x0400
function M.level28_inf_f247(bp, sb, ra)
    local c2, v69
    local ctx = {}
    -- 088B
    v69 = M.level28_inf_sub_01CB(246, 1, -1, 1, -85, 0, 0, 3, 96, -1, (bp - 12), bp, 2200)
    -- 0898
    ctx = {}
    RET = i16(olol_getWallType(96, 2, ctx))
    c2 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(436, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08AF
        end
    -- 08AA
    ctx = {}
    RET = i16(olol_setGameFlag(436, 1, ctx))
    -- 08AF
    ::L08AF::
    return RET
end

-- the function 186: the mask of the trigger 0x018A
function M.level28_inf_f186(bp, sb, ra)
    local v70
    local ctx = {}
    -- 08B1
    v70 = M.level28_inf_sub_0029(186, 1, (bp - 4), bp, 2230)
    -- 08B6
    R[7] = i16(v70)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L08F9
        end
    -- 08BE
    ctx = {}
    RET = i16(olol_makeItem(11, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L08F9
        end
    -- 08C8
    ctx = {}
    RET = i16(olol_getWallType(181, 0, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L08E6
        end
    -- 08D2
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 180, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 181, 128, 128, 8, 1, -1, -1, ctx))
            goto L08F9
    -- 08E6
    ::L08E6::
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 188, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 187, 128, 128, 8, 3, -1, -1, ctx))
    -- 08F9
    ::L08F9::
    return RET
end

-- the function 188: the mask of the trigger 0x0040
function M.level28_inf_f188(bp, sb, ra)
    local ctx = {}
    -- 08FB
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 44, ctx))
    return RET
end

-- the function 181: the mask of the trigger 0x018A
function M.level28_inf_f181(bp, sb, ra)
    local v71
    local ctx = {}
    -- 0902
    v71 = M.level28_inf_sub_0029(181, 1, (bp - 4), bp, 2311)
    -- 0907
    R[7] = i16(v71)
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L094A
        end
    -- 090F
    ctx = {}
    RET = i16(olol_makeItem(11, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L094A
        end
    -- 0919
    ctx = {}
    RET = i16(olol_getWallType(186, 0, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L0937
        end
    -- 0923
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 180, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 181, 128, 128, 8, 1, -1, -1, ctx))
            goto L094A
    -- 0937
    ::L0937::
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 188, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 187, 128, 128, 8, 3, -1, -1, ctx))
    -- 094A
    ::L094A::
    return RET
end

-- the function 180: the mask of the trigger 0x0040
function M.level28_inf_f180(bp, sb, ra)
    local ctx = {}
    -- 094C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 44, ctx))
    return RET
end

-- the function 214: the mask of the trigger 0x0040
function M.level28_inf_f214(bp, sb, ra)
    local ctx = {}
    -- 0953
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(180, -1, 0, ctx))
    return RET
end

-- the function 143: the mask of the trigger 0x0040
function M.level28_inf_f143(bp, sb, ra)
    local ctx = {}
    -- 095E
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(207, 0, ctx))
    ctx = {}
    RET = i16(olol_blockDoor(1, ctx))
    return RET
end

-- the function 207: the mask of the trigger 0x0040
function M.level28_inf_f207(bp, sb, ra)
    local ctx = {}
    -- 0968
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(143, 0, ctx))
    ctx = {}
    RET = i16(olol_blockDoor(1, ctx))
    return RET
end

-- the function 78: the mask of the trigger 0x0040
function M.level28_inf_f78(bp, sb, ra)
    local ctx = {}
    -- 0972
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(78, -1, 0, ctx))
    return RET
end

-- the function 77: the mask of the trigger 0x0002
function M.level28_inf_f77(bp, sb, ra)
    local ctx = {}
    -- 097C
    ctx = {}
    RET = i16(olol_makeItem(10, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0997
        end
    -- 0986
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 74, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 75, 128, 128, 8, 1, -1, -1, ctx))
    -- 0997
    ::L0997::
    return RET
end

-- the function 75: the mask of the trigger 0x018A
function M.level28_inf_f75(bp, sb, ra)
    local v72
    local ctx = {}
    -- 0999
    v72 = M.level28_inf_sub_0029(75, 1, (bp - 4), bp, 2461)
    -- 099D
    return RET
end

-- the function 74: the mask of the trigger 0x0040
function M.level28_inf_f74(bp, sb, ra)
    local ctx = {}
    -- 09A0
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 44, ctx))
    return RET
end

-- the function 44: the mask of the trigger 0x0002
function M.level28_inf_f44(bp, sb, ra)
    local ctx = {}
    -- 09A7
    ctx = {}
    RET = i16(olol_getWallType(75, 0, ctx))
    if ((((((RET) == (28)) and 1 or 0))) == 0) then
            goto L09CB
        end
    -- 09B0
    ctx = {}
    RET = i16(olol_makeItem(11, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L09CB
        end
    -- 09BA
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 74, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 12, 128, 128, 8, 2, -1, -1, ctx))
    -- 09CB
    ::L09CB::
    return RET
end

-- the function 45: the mask of the trigger 0x0040
function M.level28_inf_f45(bp, sb, ra)
    local ctx = {}
    -- 09CD
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(107, 1, 31, 1, ctx))
    return RET
end

-- the function 12: the mask of the trigger 0x0040
function M.level28_inf_f12(bp, sb, ra)
    local ctx = {}
    -- 09D8
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 44, ctx))
    return RET
end

-- the function 108: the mask of the trigger 0x0002
function M.level28_inf_f108(bp, sb, ra)
    local ctx = {}
    -- 09DF
    ctx = {}
    RET = i16(olol_getWallType(107, 1, ctx))
    if ((((((RET) ~= (31)) and 1 or 0))) == 0) then
            goto L0A04
        end
    -- 09E8
    ctx = {}
    RET = i16(olol_makeItem(14, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0A04
        end
    -- 09F2
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 140, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 108, 128, 128, 8, 0, -1, -1, ctx))
    -- 0A04
    ::L0A04::
    return RET
end

-- the function 140: the mask of the trigger 0x0040
function M.level28_inf_f140(bp, sb, ra)
    local ctx = {}
    -- 0A06
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 44, ctx))
    return RET
end

-- the function 335: the mask of the trigger 0x0002
function M.level28_inf_f335(bp, sb, ra)
    local ctx = {}
    -- 0A0D
    ctx = {}
    RET = i16(olol_makeItem(11, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0A2A
        end
    -- 0A17
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 329, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 330, 128, 128, 8, 1, -1, -1, ctx))
    -- 0A2A
    ::L0A2A::
    return RET
end

-- the function 169: the mask of the trigger 0x0082
function M.level28_inf_f169(bp, sb, ra)
    local v73
    local ctx = {}
    -- 0A2C
    v73 = M.level28_inf_sub_03B6(169, 27, 169, (bp - 5), bp, 2611)
    -- 0A33
    return RET
end

-- the function 202: the mask of the trigger 0x0040
function M.level28_inf_f202(bp, sb, ra)
    local v74
    local ctx = {}
    -- 0A36
    ctx = {}
    RET = i16(olol_getWallType(169, 0, ctx))
    if ((((((RET) ~= (42)) and 1 or 0))) == 0) then
            goto L0A49
        end
    -- 0A40
    v74 = M.level28_inf_sub_036B(169, 27, 169, 0, (bp - 6), bp, 2632)
    -- 0A48
    -- 0A49
    ::L0A49::
    return RET
end

-- the function 171: the mask of the trigger 0x0002
function M.level28_inf_f171(bp, sb, ra)
    local v75
    local ctx = {}
    -- 0A4B
    ctx = {}
    RET = i16(olol_getWallType(169, 0, ctx))
    if ((((((RET) == (42)) and 1 or 0))) == 0) then
            goto L0A5E
        end
    -- 0A55
    v75 = M.level28_inf_sub_036B(169, 27, 169, 0, (bp - 6), bp, 2653)
    -- 0A5D
    -- 0A5E
    ::L0A5E::
    return RET
end

-- the function 359: the mask of the trigger 0x0002
function M.level28_inf_f359(bp, sb, ra)
    local ctx = {}
    -- 0A60
    ctx = {}
    RET = i16(olol_makeItem(10, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0A7D
        end
    -- 0A6A
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 329, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 353, 128, 128, 8, 1, -1, -1, ctx))
    -- 0A7D
    ::L0A7D::
    return RET
end

-- the function 388: the mask of the trigger 0x0002
function M.level28_inf_f388(bp, sb, ra)
    local ctx = {}
    -- 0A7F
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0A9C
        end
    -- 0A89
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 484, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 452, 128, 128, 8, 0, -1, -1, ctx))
    -- 0A9C
    ::L0A9C::
    return RET
end

-- the function 352: the mask of the trigger 0x0040
function M.level28_inf_f352(bp, sb, ra)
    local ctx = {}
    -- 0A9E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 44, ctx))
    return RET
end

-- the function 484: the mask of the trigger 0x0040
function M.level28_inf_f484(bp, sb, ra)
    local ctx = {}
    -- 0AA5
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 44, ctx))
    return RET
end

-- the function 644: the mask of the trigger 0x0040
function M.level28_inf_f644(bp, sb, ra)
    local ctx = {}
    -- 0AAC
    ctx = {}
    RET = i16(olol_countBlockItems(642, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0AB8
        end
    -- 0AB5
    ctx = {}
    RET = i16(olol_blockDoor(1, ctx))
    -- 0AB8
    ::L0AB8::
    return RET
end

-- the function 517: the mask of the trigger 0x0082
function M.level28_inf_f517(bp, sb, ra)
    local v76
    local ctx = {}
    -- 0ABA
    v76 = M.level28_inf_sub_03E8(517, 26, 517, (bp - 5), bp, 2753)
    -- 0AC1
    return RET
end

-- the function 549: the mask of the trigger 0x0040
function M.level28_inf_f549(bp, sb, ra)
    local v77
    local ctx = {}
    -- 0AC4
    ctx = {}
    RET = i16(olol_getWallType(517, 0, ctx))
    if ((((((RET) ~= (42)) and 1 or 0))) == 0) then
            goto L0AD7
        end
    -- 0ACE
    v77 = M.level28_inf_sub_036B(517, 26, 517, 1, (bp - 6), bp, 2774)
    -- 0AD6
    -- 0AD7
    ::L0AD7::
    return RET
end

-- the function 516: the mask of the trigger 0x0040
function M.level28_inf_f516(bp, sb, ra)
    local ctx = {}
    -- 0AD9
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(518, -1, 0, ctx))
    return RET
end

-- the function 519: the mask of the trigger 0x0002
function M.level28_inf_f519(bp, sb, ra)
    local ctx = {}
    -- 0AE4
    ctx = {}
    RET = i16(olol_testGameFlag(439, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B0A
        end
    -- 0AED
    ctx = {}
    RET = i16(olol_makeItem(11, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0B0A
        end
    -- 0AF7
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 647, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 615, 128, 128, 8, 0, -1, -1, ctx))
    -- 0B0A
    ::L0B0A::
    return RET
end

-- the function 647: the mask of the trigger 0x0040
function M.level28_inf_f647(bp, sb, ra)
    local ctx = {}
    -- 0B0C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 44, ctx))
    return RET
end

-- the function 550: the mask of the trigger 0x0040
function M.level28_inf_f550(bp, sb, ra)
    local ctx = {}
    -- 0B13
    ctx = {}
    RET = i16(olol_setGameFlag(439, 1, ctx))
    return RET
end

-- the function 552: the mask of the trigger 0x0040
function M.level28_inf_f552(bp, sb, ra)
    local ctx = {}
    -- 0B1A
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(583, -1, 0, 1, ctx))
    return RET
end

-- the function 487: the mask of the trigger 0x0040
function M.level28_inf_f487(bp, sb, ra)
    local v78
    local ctx = {}
    -- 0B26
    v78 = M.level28_inf_sub_0111(206, 520, 3, -2, 0, 0, (bp - 8), bp, 2864)
    -- 0B30
    R[7] = i16(v78)
    return RET
end

-- the function 681: the mask of the trigger 0x0083
function M.level28_inf_f681(bp, sb, ra)
    local c64, v79
    local ctx = {}
    -- 0B35
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c64 = RET
    v79 = M.level28_inf_sub_00C5(681, 28, 652, c64, 1, (bp - 7), bp, 2879)
    -- 0B3F
    return RET
end

-- the function 618: the mask of the trigger 0x0082
function M.level28_inf_f618(bp, sb, ra)
    local v80
    local ctx = {}
    -- 0B42
    v80 = M.level28_inf_sub_03B6(618, 27, 618, (bp - 5), bp, 2889)
    -- 0B49
    return RET
end

-- the function 620: the mask of the trigger 0x8040
function M.level28_inf_f620(bp, sb, ra)
    local c64, v81
    local ctx = {}
    -- 0B4C
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c64 = RET
    v81 = M.level28_inf_sub_006D(681, 28, 681, c64, 0, (bp - 7), bp, 2902)
    -- 0B56
    return RET
end

-- the function 650: the mask of the trigger 0x0180
function M.level28_inf_f650(bp, sb, ra)
    local v82, v83
    local ctx = {}
    -- 0B59
    ctx = {}
    RET = i16(olol_countBlockItems(650, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L0B76
        end
    -- 0B62
    ctx = {}
    RET = i16(olol_getWallType(618, 0, ctx))
    if ((((((RET) == (42)) and 1 or 0))) == 0) then
            goto L0B75
        end
    -- 0B6C
    v82 = M.level28_inf_sub_036B(618, 27, 618, 0, (bp - 6), bp, 2932)
    -- 0B74
    -- 0B75
    ::L0B75::
            goto L0B89
    -- 0B76
    ::L0B76::
    ctx = {}
    RET = i16(olol_getWallType(618, 0, ctx))
    if ((((((RET) ~= (42)) and 1 or 0))) == 0) then
            goto L0B89
        end
    -- 0B80
    v83 = M.level28_inf_sub_036B(618, 27, 618, 0, (bp - 6), bp, 2952)
    -- 0B88
    -- 0B89
    ::L0B89::
    return RET
end

-- the function 652: the mask of the trigger 0x018A
function M.level28_inf_f652(bp, sb, ra)
    local v84, v85
    local ctx = {}
    -- 0B8B
    v84 = M.level28_inf_sub_0029(652, 1, (bp - 4), bp, 2960)
    -- 0B90
    R[7] = i16(v84)
    if ((((((((((R[7]) == (2)) and 1 or 0))) ~= 0) or ((((((R[7]) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0BA5
        end
    -- 0B9C
    v85 = M.level28_inf_sub_036B(649, 27, 649, 0, (bp - 6), bp, 2980)
    -- 0BA4
    -- 0BA5
    ::L0BA5::
    return RET
end

-- the function 657: the mask of the trigger 0x0083
function M.level28_inf_f657(bp, sb, ra)
    local v86
    local ctx = {}
    -- 0BA7
    v86 = M.level28_inf_sub_041F(657, 625, 2, 29, 721, (bp - 7), bp, 2993)
    -- 0BB1
    return RET
end

-- the function 329: the mask of the trigger 0x0040
function M.level28_inf_f329(bp, sb, ra)
    local ctx = {}
    -- 0BB4
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 44, ctx))
    return RET
end

-- the subroutine at 0BBA
function M.level28_inf_sub_0BBA(a1, a2, a3, bp, sb, ra)
    local F = M.frame(3002)
    local p87
    local ctx = {}
    -- 0BBA
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0BC8
        end
    -- 0BC2
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 34, -1, -1, ctx))
    -- 0BC8
    ::L0BC8::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0BD3
        end
    -- 0BCD
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 35, -1, -1, ctx))
    -- 0BD3
    ::L0BD3::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L0BDB
        end
    -- 0BD8
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 0BDB
    ::L0BDB::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0BF0
        end
    -- 0BE0
    ::L0BE0::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0BED
        end
    -- 0BE5
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L0BEC
        end
    -- 0BEB
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0BEC
    ::L0BEC::
            goto L0BE0
    -- 0BED
    ::L0BED::
    F.l1 = i16(R[7])
    p87 = F.l1
            goto L0C02
    -- 0BF0
    ::L0BF0::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0BFC
        end
    -- 0BF9
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 0BFC
    ::L0BFC::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p87 = F.l1
    -- 0C02
    ::L0C02::
    if ((a3) == 0) then
            goto L0C06
        end
    -- 0C05
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 0C06
    ::L0C06::
    RET = i16(p87)
    return RET
end

-- the subroutine at 0C0C
function M.level28_inf_sub_0C0C(a1, a2, a3, a4, a5, bp, sb, ra)
    local v88
    local ctx = {}
    -- 0C0C
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L0C19
        end
    -- 0C14
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 0C19
    ::L0C19::
    v88 = M.level28_inf_sub_0BBA(a1, a2, a3, (bp - 5), bp, 3102)
    -- 0C1E
    RET = i16(v88)
    return RET
end

-- the subroutine at 0C23
function M.level28_inf_sub_0C23(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(3107)
    local c90, v89
    local ctx = {}
    -- 0C23
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v89 = M.level28_inf_sub_0C0C(a4, a1, a5, a3, a6, (bp - 8), bp, 3120)
    -- 0C30
    F.l1 = i16(v89)
    c90 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c90)
    return RET
end

-- the subroutine at 0C3C
function M.level28_inf_sub_0C3C(a1, a2, a3, a4, bp, sb, ra)
    local v91
    local ctx = {}
    -- 0C3C
    v91 = M.level28_inf_sub_0C23(0, a1, a2, a3, 1, a4, (bp - 8), bp, 3140)
    -- 0C44
    RET = i16(v91)
    return RET
end

-- the subroutine at 0C49
function M.level28_inf_sub_0C49(a1, a2, a3, a4, bp, sb, ra)
    local v92
    local ctx = {}
    -- 0C49
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L0C58
        end
    -- 0C4E
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0C58
    ::L0C58::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v92 = M.level28_inf_sub_0BBA(a3, -1, 1, (bp - 5), bp, 3172)
    -- 0C64
    RET = i16(v92)
    return RET
end

-- the subroutine at 0C7A
function M.level28_inf_sub_0C7A(bp, sb, ra)
    local ctx = {}
    -- 0C7A
    ctx = {}
    RET = i16(olol_loadSoundFile(306, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 520, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(306, ctx))
    return RET
end

-- the subroutine at 0C94
function M.level28_inf_sub_0C94(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 0C94
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a2, ctx))
    if ((((((a1) ~= (-1)) and 1 or 0))) == 0) then
            goto L0CB7
        end
    -- 0CA8
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    -- 0CB7
    ::L0CB7::
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 0, 1, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(258, 2, a3, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the subroutine at 0CCA
function M.level28_inf_sub_0CCA(bp, sb, ra)
    local ctx = {}
    -- 0CCA
    ctx = {}
    RET = i16(olol_getWallType(525, 0, ctx))
    if ((RET) == 0) then
            goto L0CDE
        end
    -- 0CD2
    ctx = {}
    RET = i16(olol_copyRegion(0, 120, i16((112) + (0)), 24, 32, 24, 2, 0, ctx))
    -- 0CDE
    ::L0CDE::
    ctx = {}
    RET = i16(olol_getWallType(525, 1, ctx))
    if ((RET) == 0) then
            goto L0CF2
        end
    -- 0CE6
    ctx = {}
    RET = i16(olol_copyRegion(32, 120, i16((112) + (32)), 32, 32, 24, 2, 0, ctx))
    -- 0CF2
    ::L0CF2::
    ctx = {}
    RET = i16(olol_getWallType(525, 2, ctx))
    if ((RET) == 0) then
            goto L0D07
        end
    -- 0CFA
    ctx = {}
    RET = i16(olol_copyRegion(88, 120, i16((112) + (152)), 16, 24, 24, 2, 0, ctx))
    -- 0D07
    ::L0D07::
    ctx = {}
    RET = i16(olol_getWallType(525, 3, ctx))
    if ((RET) == 0) then
            goto L0D1B
        end
    -- 0D0F
    ctx = {}
    RET = i16(olol_copyRegion(64, 120, i16((112) + (120)), 16, 24, 16, 2, 0, ctx))
    -- 0D1B
    ::L0D1B::
    return RET
end

-- the subroutine at 0D1C
function M.level28_inf_sub_0D1C(a1, bp, sb, ra)
    local F = M.frame(3356)
    local c3
    local ctx = {}
    -- 0D1C
    ctx = {}
    RET = i16(olol_getWallType(492, 0, ctx))
    F.l1 = i16(RET)
    if ((a1) == 0) then
            goto L0D55
        end
    -- 0D27
    if ((((((F.l1) == (21)) and 1 or 0))) == 0) then
            goto L0D36
        end
    -- 0D2C
    c3 = F.l1
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 32, 56, 24, 24, 2, 0, ctx))
    -- 0D36
    ::L0D36::
    if ((((((F.l1) == (23)) and 1 or 0))) == 0) then
            goto L0D45
        end
    -- 0D3B
    c3 = F.l1
    ctx = {}
    RET = i16(olol_copyRegion(24, 0, 32, 56, 24, 24, 2, 0, ctx))
    -- 0D45
    ::L0D45::
    if ((((((F.l1) == (22)) and 1 or 0))) == 0) then
            goto L0D54
        end
    -- 0D4A
    c3 = F.l1
    ctx = {}
    RET = i16(olol_copyRegion(48, 0, 32, 56, 24, 24, 2, 0, ctx))
    -- 0D54
    ::L0D54::
            goto L0DC8
    -- 0D55
    ::L0D55::
    c3 = F.l1
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 4, ctx))
    if ((((((c3) == (0)) and 1 or 0))) == 0) then
            goto L0D72
        end
    -- 0D65
    ctx = {}
    RET = i16(olol_copyRegion(176, 96, i16((112) + (72)), 0, 80, 80, 2, 4, ctx))
    -- 0D72
    ::L0D72::
    if ((((((c3) == (20)) and 1 or 0))) == 0) then
            goto L0D84
        end
    -- 0D77
    ctx = {}
    RET = i16(olol_copyRegion(176, 0, i16((112) + (72)), 0, 104, 96, 2, 4, ctx))
    -- 0D84
    ::L0D84::
    if ((((((c3) == (21)) and 1 or 0))) == 0) then
            goto L0D95
        end
    -- 0D89
    ctx = {}
    RET = i16(olol_copyRegion(0, 120, i16((112) + (64)), 32, 56, 56, 2, 4, ctx))
    -- 0D95
    ::L0D95::
    if ((((((c3) == (23)) and 1 or 0))) == 0) then
            goto L0DA6
        end
    -- 0D9A
    ctx = {}
    RET = i16(olol_copyRegion(56, 120, i16((112) + (64)), 32, 64, 56, 2, 4, ctx))
    -- 0DA6
    ::L0DA6::
    if ((((((c3) == (22)) and 1 or 0))) == 0) then
            goto L0DB9
        end
    -- 0DAB
    ctx = {}
    RET = i16(olol_copyRegion(128, 128, i16((112) + (72)), 40, 48, 48, 2, 4, ctx))
    -- 0DB9
    ::L0DB9::
    ctx = {}
    RET = i16(olol_copyRegion(112, 0, 112, 0, 176, 120, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0DC8
    ::L0DC8::
    return RET
end

-- the subroutine at 0DCA
function M.level28_inf_sub_0DCA(a1, bp, sb, ra)
    local F = M.frame(3530)
    local c4, c5
    local ctx = {}
    -- 0DCA
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(492, 1, ctx))
    F.l2 = i16(RET)
    if ((a1) == 0) then
            goto L0E46
        end
    -- 0DDC
    if ((((((3) > (c4)) and 1 or 0))) == 0) then
            goto L0E23
        end
    -- 0DE1
    if ((((((F.l2) == (21)) and 1 or 0))) == 0) then
            goto L0DF1
        end
    -- 0DE6
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(72, 0, 280, 56, 24, 24, 2, 0, ctx))
    -- 0DF1
    ::L0DF1::
    if ((((((F.l2) == (23)) and 1 or 0))) == 0) then
            goto L0E01
        end
    -- 0DF6
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(96, 0, 280, 56, 24, 24, 2, 0, ctx))
    -- 0E01
    ::L0E01::
    if ((((((F.l2) == (22)) and 1 or 0))) == 0) then
            goto L0E12
        end
    -- 0E06
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(144, 0, 280, 56, 24, 24, 2, 0, ctx))
    -- 0E12
    ::L0E12::
    if ((((((F.l2) == (20)) and 1 or 0))) == 0) then
            goto L0E22
        end
    -- 0E17
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(120, 0, 280, 56, 24, 24, 2, 0, ctx))
    -- 0E22
    ::L0E22::
            goto L0E45
    -- 0E23
    ::L0E23::
    if ((((((F.l2) == (21)) and 1 or 0))) == 0) then
            goto L0E34
        end
    -- 0E28
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(168, 0, 280, 56, 24, 24, 2, 0, ctx))
    -- 0E34
    ::L0E34::
    if ((((((F.l2) == (23)) and 1 or 0))) == 0) then
            goto L0E45
        end
    -- 0E39
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(192, 0, 280, 56, 24, 24, 2, 0, ctx))
    -- 0E45
    ::L0E45::
            goto L0F10
    -- 0E46
    ::L0E46::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 4, ctx))
    if ((((((3) > (c4)) and 1 or 0))) == 0) then
            goto L0EAE
        end
    -- 0E56
    if ((((((c5) == (0)) and 1 or 0))) == 0) then
            goto L0E67
        end
    -- 0E5B
    ctx = {}
    RET = i16(olol_copyRegion(64, 40, i16((112) + (64)), 40, 48, 56, 2, 4, ctx))
    -- 0E67
    ::L0E67::
    if ((((((c5) == (20)) and 1 or 0))) == 0) then
            goto L0E79
        end
    -- 0E6C
    ctx = {}
    RET = i16(olol_copyRegion(144, 120, i16((112) + (80)), 40, 32, 56, 2, 4, ctx))
    -- 0E79
    ::L0E79::
    if ((((((c5) == (21)) and 1 or 0))) == 0) then
            goto L0E8A
        end
    -- 0E7E
    ctx = {}
    RET = i16(olol_copyRegion(0, 120, i16((112) + (64)), 40, 48, 56, 2, 4, ctx))
    -- 0E8A
    ::L0E8A::
    if ((((((c5) == (23)) and 1 or 0))) == 0) then
            goto L0E9B
        end
    -- 0E8F
    ctx = {}
    RET = i16(olol_copyRegion(64, 120, i16((112) + (64)), 40, 64, 56, 2, 4, ctx))
    -- 0E9B
    ::L0E9B::
    if ((((((c5) == (22)) and 1 or 0))) == 0) then
            goto L0EAD
        end
    -- 0EA0
    ctx = {}
    RET = i16(olol_copyRegion(200, 120, i16((112) + (72)), 40, 40, 56, 2, 4, ctx))
    -- 0EAD
    ::L0EAD::
            goto L0F01
    -- 0EAE
    ::L0EAE::
    if ((((((c5) == (0)) and 1 or 0))) == 0) then
            goto L0EC0
        end
    -- 0EB3
    ctx = {}
    RET = i16(olol_copyRegion(176, 104, i16((112) + (0)), 88, 88, 32, 2, 4, ctx))
    -- 0EC0
    ::L0EC0::
    if ((((((c5) == (21)) and 1 or 0))) == 0) then
            goto L0ED1
        end
    -- 0EC5
    ctx = {}
    RET = i16(olol_copyRegion(0, 120, i16((112) + (64)), 40, 48, 56, 2, 4, ctx))
    -- 0ED1
    ::L0ED1::
    if ((((((c5) == (23)) and 1 or 0))) == 0) then
            goto L0EE2
        end
    -- 0ED6
    ctx = {}
    RET = i16(olol_copyRegion(64, 120, i16((112) + (64)), 40, 64, 56, 2, 4, ctx))
    -- 0EE2
    ::L0EE2::
    if ((((((c5) == (22)) and 1 or 0))) == 0) then
            goto L0F01
        end
    -- 0EE7
    ctx = {}
    RET = i16(olol_copyRegion(176, 104, i16((112) + (0)), 88, 88, 32, 2, 4, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(176, 0, i16((112) + (72)), 0, 104, 96, 2, 4, ctx))
    -- 0F01
    ::L0F01::
    ctx = {}
    RET = i16(olol_copyRegion(112, 0, 112, 0, 176, 120, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0F10
    ::L0F10::
    return RET
end

-- the subroutine at 0F12
function M.level28_inf_sub_0F12(a1, bp, sb, ra)
    local F = M.frame(3858)
    local c4, c5
    local ctx = {}
    -- 0F12
    ctx = {}
    RET = i16(olol_getWallType(492, 2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    F.l2 = i16(RET)
    if ((a1) == 0) then
            goto L0F69
        end
    -- 0F24
    if ((((((c4) == (21)) and 1 or 0))) == 0) then
            goto L0F35
        end
    -- 0F29
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(216, 0, 304, 16, 16, 16, 2, 0, ctx))
    -- 0F35
    ::L0F35::
    if ((((((c4) == (23)) and 1 or 0))) == 0) then
            goto L0F46
        end
    -- 0F3A
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(232, 0, 304, 16, 16, 16, 2, 0, ctx))
    -- 0F46
    ::L0F46::
    if ((((((c4) == (22)) and 1 or 0))) == 0) then
            goto L0F57
        end
    -- 0F4B
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(264, 0, 304, 16, 16, 16, 2, 0, ctx))
    -- 0F57
    ::L0F57::
    if ((((((c4) == (20)) and 1 or 0))) == 0) then
            goto L0F68
        end
    -- 0F5C
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(248, 0, 304, 16, 16, 16, 2, 0, ctx))
    -- 0F68
    ::L0F68::
            goto L1015
    -- 0F69
    ::L0F69::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 4, ctx))
    if ((((((5) > (c5)) and 1 or 0))) == 0) then
            goto L0FD1
        end
    -- 0F79
    if ((((((c4) == (0)) and 1 or 0))) == 0) then
            goto L0F8A
        end
    -- 0F7E
    ctx = {}
    RET = i16(olol_copyRegion(56, 32, i16((112) + (56)), 32, 56, 56, 2, 4, ctx))
    -- 0F8A
    ::L0F8A::
    if ((((((c4) == (20)) and 1 or 0))) == 0) then
            goto L0F9C
        end
    -- 0F8F
    ctx = {}
    RET = i16(olol_copyRegion(128, 120, i16((112) + (72)), 32, 32, 56, 2, 4, ctx))
    -- 0F9C
    ::L0F9C::
    if ((((((c4) == (21)) and 1 or 0))) == 0) then
            goto L0FAD
        end
    -- 0FA1
    ctx = {}
    RET = i16(olol_copyRegion(0, 120, i16((112) + (56)), 32, 56, 56, 2, 4, ctx))
    -- 0FAD
    ::L0FAD::
    if ((((((c4) == (23)) and 1 or 0))) == 0) then
            goto L0FBE
        end
    -- 0FB2
    ctx = {}
    RET = i16(olol_copyRegion(56, 120, i16((112) + (56)), 32, 56, 56, 2, 4, ctx))
    -- 0FBE
    ::L0FBE::
    if ((((((c4) == (22)) and 1 or 0))) == 0) then
            goto L0FD0
        end
    -- 0FC3
    ctx = {}
    RET = i16(olol_copyRegion(168, 120, i16((112) + (56)), 32, 48, 56, 2, 4, ctx))
    -- 0FD0
    ::L0FD0::
            goto L1006
    -- 0FD1
    ::L0FD1::
    if ((((((c4) == (0)) and 1 or 0))) == 0) then
            goto L0FE3
        end
    -- 0FD6
    ctx = {}
    RET = i16(olol_copyRegion(176, 0, i16((112) + (0)), 0, 80, 72, 2, 4, ctx))
    -- 0FE3
    ::L0FE3::
    if ((((((c4) == (21)) and 1 or 0))) == 0) then
            goto L0FF5
        end
    -- 0FE8
    ctx = {}
    RET = i16(olol_copyRegion(176, 72, i16((112) + (0)), 0, 112, 96, 2, 4, ctx))
    -- 0FF5
    ::L0FF5::
    if ((((((c4) == (23)) and 1 or 0))) == 0) then
            goto L1006
        end
    -- 0FFA
    ctx = {}
    RET = i16(olol_copyRegion(0, 120, i16((112) + (56)), 32, 56, 56, 2, 4, ctx))
    -- 1006
    ::L1006::
    ctx = {}
    RET = i16(olol_copyRegion(112, 0, 112, 0, 176, 120, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 1015
    ::L1015::
    return RET
end

-- the subroutine at 1017
function M.level28_inf_sub_1017(a1, bp, sb, ra)
    local F = M.frame(4119)
    local c3, c93
    local ctx = {}
    -- 1017
    ctx = {}
    RET = i16(olol_getWallType(492, 3, ctx))
    F.l2 = i16(RET)
    c93 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    F.l1 = i16(RET)
    if ((a1) == 0) then
            goto L106A
        end
    -- 1029
    if ((((((c93) == (21)) and 1 or 0))) == 0) then
            goto L1039
        end
    -- 102E
    c3 = F.l1
    ctx = {}
    RET = i16(olol_copyRegion(0, 24, 128, 24, 16, 16, 2, 0, ctx))
    -- 1039
    ::L1039::
    if ((((((c93) == (23)) and 1 or 0))) == 0) then
            goto L1049
        end
    -- 103E
    c3 = F.l1
    ctx = {}
    RET = i16(olol_copyRegion(16, 24, 128, 24, 16, 16, 2, 0, ctx))
    -- 1049
    ::L1049::
    if ((((((c93) == (22)) and 1 or 0))) == 0) then
            goto L1059
        end
    -- 104E
    c3 = F.l1
    ctx = {}
    RET = i16(olol_copyRegion(48, 24, 128, 24, 16, 16, 2, 0, ctx))
    -- 1059
    ::L1059::
    if ((((((c93) == (20)) and 1 or 0))) == 0) then
            goto L1069
        end
    -- 105E
    c3 = F.l1
    ctx = {}
    RET = i16(olol_copyRegion(32, 24, 128, 24, 16, 16, 2, 0, ctx))
    -- 1069
    ::L1069::
            goto L1104
    -- 106A
    ::L106A::
    c3 = F.l1
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 4, ctx))
    if ((((((7) > (c3)) and 1 or 0))) == 0) then
            goto L10D2
        end
    -- 107A
    if ((((((c93) == (0)) and 1 or 0))) == 0) then
            goto L108B
        end
    -- 107F
    ctx = {}
    RET = i16(olol_copyRegion(56, 32, i16((112) + (56)), 32, 56, 56, 2, 4, ctx))
    -- 108B
    ::L108B::
    if ((((((c93) == (20)) and 1 or 0))) == 0) then
            goto L109C
        end
    -- 1090
    ctx = {}
    RET = i16(olol_copyRegion(16, 120, i16((112) + (72)), 32, 32, 56, 2, 4, ctx))
    -- 109C
    ::L109C::
    if ((((((c93) == (21)) and 1 or 0))) == 0) then
            goto L10AE
        end
    -- 10A1
    ctx = {}
    RET = i16(olol_copyRegion(128, 120, i16((112) + (56)), 32, 56, 56, 2, 4, ctx))
    -- 10AE
    ::L10AE::
    if ((((((c93) == (23)) and 1 or 0))) == 0) then
            goto L10C0
        end
    -- 10B3
    ctx = {}
    RET = i16(olol_copyRegion(192, 120, i16((112) + (56)), 32, 64, 56, 2, 4, ctx))
    -- 10C0
    ::L10C0::
    if ((((((c93) == (22)) and 1 or 0))) == 0) then
            goto L10D1
        end
    -- 10C5
    ctx = {}
    RET = i16(olol_copyRegion(64, 120, i16((112) + (56)), 32, 48, 56, 2, 4, ctx))
    -- 10D1
    ::L10D1::
            goto L10F5
    -- 10D2
    ::L10D2::
    if ((((((c93) == (0)) and 1 or 0))) == 0) then
            goto L10E4
        end
    -- 10D7
    ctx = {}
    RET = i16(olol_copyRegion(72, 136, i16((112) + (0)), 104, 48, 16, 2, 4, ctx))
    -- 10E4
    ::L10E4::
    if ((((((c93) == (23)) and 1 or 0))) == 0) then
            goto L10F5
        end
    -- 10E9
    ctx = {}
    RET = i16(olol_copyRegion(8, 120, i16((112) + (56)), 32, 64, 56, 2, 4, ctx))
    -- 10F5
    ::L10F5::
    ctx = {}
    RET = i16(olol_copyRegion(112, 0, 112, 0, 176, 120, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 1104
    ::L1104::
    return RET
end

-- the subroutine at 1106
function M.level28_inf_sub_1106(bp, sb, ra)
    local F = M.frame(4358)
    local c94, v95, v96, v97, v98
    local ctx = {}
    -- 1106
    ctx = {}
    RET = i16(olol_prepareSpecialScene(1, 1, 1, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(258, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    F.l1 = i16(RET)
    c94 = F.l1
    ctx = {}
    RET = i16(olol_initAnimStruct(0, 1, 0, 0, 0, i16((i16((8) | (16))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, c94, 0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(1, 2, ctx))
    v95 = M.level28_inf_sub_0D1C(1, (bp - 4), bp, 4408)
    -- 1138
    v96 = M.level28_inf_sub_0DCA(1, (bp - 4), bp, 4412)
    -- 113C
    v97 = M.level28_inf_sub_0F12(1, (bp - 4), bp, 4416)
    -- 1140
    v98 = M.level28_inf_sub_1017(1, (bp - 4), bp, 4420)
    -- 1144
    ctx = {}
    ctx[1] = c94
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    return RET
end

-- the subroutine at 114D
function M.level28_inf_sub_114D(bp, sb, ra)
    local v100, v101, v99
    local ctx = {}
    -- 114D
    v99 = M.level28_inf_sub_0C94(2, 490, 1, (bp - 5), bp, 4435)
    -- 1153
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    v100 = M.level28_inf_sub_0D1C(0, (bp - 3), bp, 4440)
    -- 1158
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v101 = M.level28_inf_sub_0C49(6, 2, 0, 0, (bp - 6), bp, 4448)
    -- 1160
    return RET
end

-- the subroutine at 1162
function M.level28_inf_sub_1162(bp, sb, ra)
    local F = M.frame(4450)
    local p104, v102, v103, v105, v106
    local ctx = {}
    -- 1162
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((3) > (RET)) and 1 or 0))) == 0) then
            goto L1177
        end
    -- 116D
    v102 = M.level28_inf_sub_0C94(3, 490, 2, (bp - 6), bp, 4467)
    -- 1173
    F.l1 = i16(0)
    p104 = F.l1
            goto L1180
    -- 1177
    ::L1177::
    v103 = M.level28_inf_sub_0C94(4, 490, 2, (bp - 6), bp, 4477)
    -- 117D
    F.l1 = i16(1)
    p104 = F.l1
    -- 1180
    ::L1180::
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    v105 = M.level28_inf_sub_0DCA(0, (bp - 4), bp, 4484)
    -- 1184
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    if ((p104) == 0) then
            goto L1190
        end
    -- 1189
    v106 = M.level28_inf_sub_0C49(6, 6, 0, 0, (bp - 7), bp, 4495)
    -- 118F
    -- 1190
    ::L1190::
    return RET
end

-- the subroutine at 1192
function M.level28_inf_sub_1192(bp, sb, ra)
    local F = M.frame(4498)
    local p109, v107, v108, v110, v111
    local ctx = {}
    -- 1192
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((5) > (RET)) and 1 or 0))) == 0) then
            goto L11A7
        end
    -- 119D
    v107 = M.level28_inf_sub_0C94(5, 490, 3, (bp - 6), bp, 4515)
    -- 11A3
    F.l1 = i16(0)
    p109 = F.l1
            goto L11B0
    -- 11A7
    ::L11A7::
    v108 = M.level28_inf_sub_0C94(6, 490, 3, (bp - 6), bp, 4525)
    -- 11AD
    F.l1 = i16(1)
    p109 = F.l1
    -- 11B0
    ::L11B0::
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    v110 = M.level28_inf_sub_0F12(0, (bp - 4), bp, 4532)
    -- 11B4
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    if ((p109) == 0) then
            goto L11C0
        end
    -- 11B9
    v111 = M.level28_inf_sub_0C49(6, 10, 0, 0, (bp - 7), bp, 4543)
    -- 11BF
    -- 11C0
    ::L11C0::
    return RET
end

-- the subroutine at 11C2
function M.level28_inf_sub_11C2(bp, sb, ra)
    local F = M.frame(4546)
    local p114, v112, v113, v115, v116
    local ctx = {}
    -- 11C2
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((7) > (RET)) and 1 or 0))) == 0) then
            goto L11D7
        end
    -- 11CD
    v112 = M.level28_inf_sub_0C94(7, 490, 4, (bp - 6), bp, 4563)
    -- 11D3
    F.l1 = i16(0)
    p114 = F.l1
            goto L11E0
    -- 11D7
    ::L11D7::
    v113 = M.level28_inf_sub_0C94(8, 490, 4, (bp - 6), bp, 4573)
    -- 11DD
    F.l1 = i16(1)
    p114 = F.l1
    -- 11E0
    ::L11E0::
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    v115 = M.level28_inf_sub_1017(0, (bp - 4), bp, 4580)
    -- 11E4
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    if ((p114) == 0) then
            goto L11F0
        end
    -- 11E9
    v116 = M.level28_inf_sub_0C49(6, 14, 0, 0, (bp - 7), bp, 4591)
    -- 11EF
    -- 11F0
    ::L11F0::
    return RET
end

-- the function 521: the mask of the trigger 0x0001
function M.level28_inf_f521(bp, sb, ra)
    local c2, v117, v118, v119, v120, v121, v122
    local ctx = {}
    -- 11F3
    ctx = {}
    RET = i16(olol_testGameFlag(453, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1213
        end
    -- 11FC
    ctx = {}
    RET = i16(olol_setGameFlag(453, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(492, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(525, -1, 0, ctx))
    -- 1213
    ::L1213::
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 521, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((9) > (RET)) and 1 or 0))) == 0) then
            goto L127A
        end
    -- 1228
    ctx = {}
    RET = i16(olol_loadSoundFile(274, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    v117 = M.level28_inf_sub_1106((bp - 2), bp, 4655)
    -- 122F
    ctx = {}
    RET = i16(olol_playMusicTrack(274, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(584, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1275
        end
    -- 1240
    ctx = {}
    RET = i16(olol_setGameFlag(584, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(6, 2, 45, ctx))
    v118 = M.level28_inf_sub_0BBA(2, -1, 1, (bp - 5), bp, 4687)
    -- 124F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 2, 46, ctx))
    v119 = M.level28_inf_sub_0BBA(2, -1, 1, (bp - 5), bp, 4699)
    -- 125B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 2, 47, ctx))
    v120 = M.level28_inf_sub_0BBA(2, -1, 1, (bp - 5), bp, 4711)
    -- 1267
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 2, 48, ctx))
    v121 = M.level28_inf_sub_0BBA(2, -1, 1, (bp - 5), bp, 4723)
    -- 1273
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    -- 1275
    ::L1275::
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    do
        return RET
    end
    -- 127A
    ::L127A::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (9)) and 1 or 0))) == 0) then
            goto L12BE
        end
    -- 1284
    ctx = {}
    RET = i16(olol_loadSoundFile(281, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(9, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(160, 144, 160, 32, 104, 32, 2, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 128, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(1, 1, 1, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(258, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(281, ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    do
        return RET
    end
    -- 12BE
    ::L12BE::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((14) > (RET)) and 1 or 0))) == 0) then
            goto L12F6
        end
    -- 12C8
    ctx = {}
    RET = i16(olol_loadSoundFile(281, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 522, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 0, 1, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(10, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    v122 = M.level28_inf_sub_0CCA((bp - 2), bp, 4848)
    -- 12F0
    ctx = {}
    RET = i16(olol_playMusicTrack(281, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    do
        return RET
    end
    -- 12F6
    ::L12F6::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    c2 = ((((RET) == (14)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((c2) ~= 0) or ((((((RET) == (15)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1336
        end
    -- 1309
    ctx = {}
    RET = i16(olol_loadSoundFile(281, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(9, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 128, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(1, 1, 1, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(258, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(281, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    do
        return RET
    end
    -- 1336
    ::L1336::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (16)) and 1 or 0))) == 0) then
            goto L1387
        end
    -- 1340
    ctx = {}
    RET = i16(olol_loadSoundFile(252, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 554, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 1, 1, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(11, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(252, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(12, 1, i16((112) + (81)), 0, 8, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 7, 10, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 7, 1, 10, ctx))
    do
        return RET
    end
    -- 1387
    ::L1387::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (17)) and 1 or 0))) == 0) then
            goto L13CA
        end
    -- 1391
    ctx = {}
    RET = i16(olol_loadSoundFile(275, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(9, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(48, 144, 160, 32, 104, 32, 2, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 128, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(1, 1, 1, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(258, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(275, ctx))
    do
        return RET
    end
    -- 13CA
    ::L13CA::
    return RET
end

-- the function 522: the mask of the trigger 0x0040
function M.level28_inf_f522(bp, sb, ra)
    local v123, v124, v125, v126, v127, v128, v129
    local ctx = {}
    -- 13CC
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(262, 112, 321, 130, ctx))
    if ((RET) == 0) then
            goto L13DC
        end
    -- 13D8
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    v123 = M.level28_inf_sub_0C7A((bp - 2), bp, 5083)
    -- 13DB
    do
        return RET
    end
    -- 13DC
    ::L13DC::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((9) > (RET)) and 1 or 0))) == 0) then
            goto L1457
        end
    -- 13E6
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(160, 34, 259, 60, ctx))
    if ((RET) == 0) then
            goto L141C
        end
    -- 13F1
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    R[7] = i16(RET)
    if ((((((((((((((((((R[7]) == (198)) and 1 or 0))) ~= 0) or ((((((R[7]) == (199)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((R[7]) == (200)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((R[7]) == (201)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1416
        end
    -- 140F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 2, 1, ctx))
    do
        return RET
    end
    -- 1416
    ::L1416::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 2, 0, ctx))
    do
        return RET
    end
    -- 141C
    ::L141C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(34, 67, 60, 120, ctx))
    if ((RET) == 0) then
            goto L1428
        end
    -- 1425
    v124 = M.level28_inf_sub_114D((bp - 2), bp, 5159)
    -- 1427
    do
        return RET
    end
    -- 1428
    ::L1428::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(286, 64, 307, 114, ctx))
    if ((RET) == 0) then
            goto L1436
        end
    -- 1433
    v125 = M.level28_inf_sub_1162((bp - 2), bp, 5173)
    -- 1435
    do
        return RET
    end
    -- 1436
    ::L1436::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(300, 23, 319, 64, ctx))
    if ((RET) == 0) then
            goto L1444
        end
    -- 1441
    v126 = M.level28_inf_sub_1192((bp - 2), bp, 5187)
    -- 1443
    do
        return RET
    end
    -- 1444
    ::L1444::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(125, 33, 149, 76, ctx))
    if ((RET) == 0) then
            goto L1451
        end
    -- 144E
    v127 = M.level28_inf_sub_11C2((bp - 2), bp, 5200)
    -- 1450
    do
        return RET
    end
    -- 1451
    ::L1451::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 2, 52, ctx))
    do
        return RET
    end
    -- 1457
    ::L1457::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (9)) and 1 or 0))) == 0) then
            goto L147B
        end
    -- 1461
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(160, 34, 259, 60, ctx))
    if ((RET) == 0) then
            goto L1475
        end
    -- 146C
    v128 = M.level28_inf_sub_0C94(10, 522, 9, (bp - 5), bp, 5234)
    -- 1472
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
            goto L147B
    -- 1475
    ::L1475::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 2, 52, ctx))
    do
        return RET
    end
    -- 147B
    ::L147B::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (14)) and 1 or 0))) == 0) then
            goto L14B2
        end
    -- 1485
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(160, 34, 259, 60, ctx))
    if ((RET) == 0) then
            goto L14AC
        end
    -- 1490
    v129 = M.level28_inf_sub_0C94(-1, 554, 14, (bp - 5), bp, 5270)
    -- 1496
    ctx = {}
    RET = i16(olol_initAnimStruct(13, 1, 112, 0, 0, i16((i16((8) | (1))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
            goto L14B2
    -- 14AC
    ::L14AC::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 2, 52, ctx))
    do
        return RET
    end
    -- 14B2
    ::L14B2::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (17)) and 1 or 0))) == 0) then
            goto L14C2
        end
    -- 14BC
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 2, 56, ctx))
    do
        return RET
    end
    -- 14C2
    ::L14C2::
    return RET
end

-- the subroutine at 14C3
function M.level28_inf_sub_14C3(a1, bp, sb, ra)
    local F = M.frame(5315)
    local c3, v130, v131
    local ctx = {}
    -- 14C3
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((((((((((((((F.l1) ~= (20)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (22)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((F.l1) ~= (21)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((F.l1) ~= (23)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((F.l1) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L14F6
        end
    -- 14E2
    if ((((((F.l1) ~= (0)) and 1 or 0))) == 0) then
            goto L14F2
        end
    -- 14E7
    c3 = F.l1
    v130 = M.level28_inf_sub_0C49(6, 19, 0, 0, (bp - 7), bp, 5357)
    -- 14ED
    v131 = M.level28_inf_main((bp - 4), bp, 5361)
    -- 14F1
    -- 14F2
    ::L14F2::
    c3 = F.l1
    RET = i16(0)
    do
        return RET
    end
    -- 14F6
    ::L14F6::
    c3 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(492, a1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setWallType(492, a1, c3, ctx))
    ctx = {}
    RET = i16(olol_getWallType(492, 0, ctx))
    if ((((((RET) == (20)) and 1 or 0))) == 0) then
            goto L1565
        end
    -- 150D
    ctx = {}
    RET = i16(olol_getWallType(492, 1, ctx))
    if ((((((RET) == (22)) and 1 or 0))) == 0) then
            goto L154F
        end
    -- 1517
    ctx = {}
    RET = i16(olol_getWallType(492, 2, ctx))
    if ((((((RET) == (21)) and 1 or 0))) == 0) then
            goto L1539
        end
    -- 1521
    ctx = {}
    RET = i16(olol_getWallType(492, 3, ctx))
    if ((((((RET) == (23)) and 1 or 0))) == 0) then
            goto L1532
        end
    -- 152B
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 8, ctx))
            goto L1538
    -- 1532
    ::L1532::
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 7, ctx))
    -- 1538
    ::L1538::
            goto L154E
    -- 1539
    ::L1539::
    ctx = {}
    RET = i16(olol_getWallType(492, 2, ctx))
    if ((RET) == 0) then
            goto L1548
        end
    -- 1541
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 6, ctx))
            goto L154E
    -- 1548
    ::L1548::
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 5, ctx))
    -- 154E
    ::L154E::
            goto L1564
    -- 154F
    ::L154F::
    ctx = {}
    RET = i16(olol_getWallType(492, 1, ctx))
    if ((RET) == 0) then
            goto L155E
        end
    -- 1557
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 4, ctx))
            goto L1564
    -- 155E
    ::L155E::
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 3, ctx))
    -- 1564
    ::L1564::
            goto L157A
    -- 1565
    ::L1565::
    ctx = {}
    RET = i16(olol_getWallType(492, 0, ctx))
    if ((RET) == 0) then
            goto L1574
        end
    -- 156D
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 2, ctx))
            goto L157A
    -- 1574
    ::L1574::
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 1, ctx))
    -- 157A
    ::L157A::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    if ((R[7]) == 0) then
            goto L1583
        end
    -- 157E
    ctx = {}
    RET = i16(olol_createHandItem(R[7], 0, 0, ctx))
    -- 1583
    ::L1583::
    if ((((((c3) ~= (0)) and 1 or 0))) == 0) then
            goto L158B
        end
    -- 1588
    ctx = {}
    RET = i16(olol_playSoundEffect(94, ctx))
    -- 158B
    ::L158B::
    RET = i16(1)
    return RET
end

-- the function 491: the mask of the trigger 0x0040
function M.level28_inf_f491(bp, sb, ra)
    local c2, v132, v133, v134, v135, v136, v137, v138, v139, v140, v141, v142, v143, v144, v145, v146, v147, v148, v149, v150, v151, v152, v153, v154, v155, v156, v157, v158, v159, v160, v161, v162, v163, v164, v165, v166
    local ctx = {}
    -- 1592
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((RET) == 0) then
            goto L15AE
        end
    -- 159D
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 521, ctx))
    v132 = M.level28_inf_sub_1106((bp - 2), bp, 5549)
    -- 15AD
    do
        return RET
    end
    -- 15AE
    ::L15AE::
    ctx = {}
    RET = i16(olol_getWallType(258, 2, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L160E
        end
    -- 15B8
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (77)), 42, i16((112) + (114)), 84, ctx))
    if ((RET) == 0) then
            goto L1607
        end
    -- 15C5
    v133 = M.level28_inf_sub_14C3(0, (bp - 3), bp, 5576)
    -- 15C8
    if ((v133) == 0) then
            goto L15F2
        end
    -- 15CC
    v134 = M.level28_inf_sub_0D1C(0, (bp - 3), bp, 5583)
    -- 15CF
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((3) <= (RET)) and 1 or 0))) == 0) then
            goto L15E2
        end
    -- 15DA
    v135 = M.level28_inf_sub_0C49(0, 3, 0, 0, (bp - 6), bp, 5600)
    -- 15E0
            goto L15F1
    -- 15E2
    ::L15E2::
    ctx = {}
    RET = i16(olol_getWallType(492, 0, ctx))
    if ((RET) == 0) then
            goto L15F1
        end
    -- 15EA
    v136 = M.level28_inf_sub_0C49(6, 4, 0, 0, (bp - 6), bp, 5616)
    -- 15F0
    -- 15F1
    ::L15F1::
            goto L1606
    -- 15F2
    ::L15F2::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_getWallType(492, 0, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1606
        end
    -- 15FF
    v137 = M.level28_inf_sub_0C49(3, 5, 0, 0, (bp - 6), bp, 5637)
    -- 1605
    -- 1606
    ::L1606::
            goto L160E
    -- 1607
    ::L1607::
    v138 = M.level28_inf_sub_0C49(0, 53, 0, 0, (bp - 6), bp, 5645)
    -- 160D
    -- 160E
    ::L160E::
    ctx = {}
    RET = i16(olol_getWallType(258, 2, ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L1680
        end
    -- 1618
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (70)), 45, i16((112) + (112)), 97, ctx))
    if ((RET) == 0) then
            goto L1667
        end
    -- 1625
    v139 = M.level28_inf_sub_14C3(1, (bp - 3), bp, 5672)
    -- 1628
    if ((v139) == 0) then
            goto L1652
        end
    -- 162C
    v140 = M.level28_inf_sub_0DCA(0, (bp - 3), bp, 5679)
    -- 162F
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((5) <= (RET)) and 1 or 0))) == 0) then
            goto L1642
        end
    -- 163A
    v141 = M.level28_inf_sub_0C49(0, 7, 0, 0, (bp - 6), bp, 5696)
    -- 1640
            goto L1651
    -- 1642
    ::L1642::
    ctx = {}
    RET = i16(olol_getWallType(492, 1, ctx))
    if ((RET) == 0) then
            goto L1651
        end
    -- 164A
    v142 = M.level28_inf_sub_0C49(3, 8, 0, 0, (bp - 6), bp, 5712)
    -- 1650
    -- 1651
    ::L1651::
            goto L1666
    -- 1652
    ::L1652::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_getWallType(492, 1, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1666
        end
    -- 165F
    v143 = M.level28_inf_sub_0C49(3, 9, 0, 0, (bp - 6), bp, 5733)
    -- 1665
    -- 1666
    ::L1666::
            goto L1680
    -- 1667
    ::L1667::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((3) <= (RET)) and 1 or 0))) == 0) then
            goto L1679
        end
    -- 1671
    v144 = M.level28_inf_sub_0C49(0, 53, 0, 0, (bp - 6), bp, 5751)
    -- 1677
            goto L1680
    -- 1679
    ::L1679::
    v145 = M.level28_inf_sub_0C49(0, 54, 0, 0, (bp - 6), bp, 5759)
    -- 167F
    -- 1680
    ::L1680::
    ctx = {}
    RET = i16(olol_getWallType(258, 2, ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L16F2
        end
    -- 168A
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (62)), 41, i16((112) + (102)), 91, ctx))
    if ((RET) == 0) then
            goto L16D9
        end
    -- 1697
    v146 = M.level28_inf_sub_14C3(2, (bp - 3), bp, 5786)
    -- 169A
    if ((v146) == 0) then
            goto L16C4
        end
    -- 169E
    v147 = M.level28_inf_sub_0F12(0, (bp - 3), bp, 5793)
    -- 16A1
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((7) <= (RET)) and 1 or 0))) == 0) then
            goto L16B4
        end
    -- 16AC
    v148 = M.level28_inf_sub_0C49(0, 11, 0, 0, (bp - 6), bp, 5810)
    -- 16B2
            goto L16C3
    -- 16B4
    ::L16B4::
    ctx = {}
    RET = i16(olol_getWallType(492, 2, ctx))
    if ((RET) == 0) then
            goto L16C3
        end
    -- 16BC
    v149 = M.level28_inf_sub_0C49(6, 12, 0, 0, (bp - 6), bp, 5826)
    -- 16C2
    -- 16C3
    ::L16C3::
            goto L16D8
    -- 16C4
    ::L16C4::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_getWallType(492, 2, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L16D8
        end
    -- 16D1
    v150 = M.level28_inf_sub_0C49(3, 13, 0, 0, (bp - 6), bp, 5847)
    -- 16D7
    -- 16D8
    ::L16D8::
            goto L16F2
    -- 16D9
    ::L16D9::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((5) <= (RET)) and 1 or 0))) == 0) then
            goto L16EB
        end
    -- 16E3
    v151 = M.level28_inf_sub_0C49(0, 53, 0, 0, (bp - 6), bp, 5865)
    -- 16E9
            goto L16F2
    -- 16EB
    ::L16EB::
    v152 = M.level28_inf_sub_0C49(0, 54, 0, 0, (bp - 6), bp, 5873)
    -- 16F1
    -- 16F2
    ::L16F2::
    ctx = {}
    RET = i16(olol_getWallType(258, 2, ctx))
    if ((((((RET) == (4)) and 1 or 0))) == 0) then
            goto L1743
        end
    -- 16FC
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (65)), 41, i16((112) + (105)), 86, ctx))
    if ((RET) == 0) then
            goto L172A
        end
    -- 1709
    v153 = M.level28_inf_sub_14C3(3, (bp - 3), bp, 5900)
    -- 170C
    if ((v153) == 0) then
            goto L1715
        end
    -- 1710
    v154 = M.level28_inf_sub_1017(0, (bp - 3), bp, 5907)
    -- 1713
            goto L1729
    -- 1715
    ::L1715::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_getWallType(492, 3, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1729
        end
    -- 1722
    v155 = M.level28_inf_sub_0C49(6, 16, 0, 0, (bp - 6), bp, 5928)
    -- 1728
    -- 1729
    ::L1729::
            goto L1743
    -- 172A
    ::L172A::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((7) <= (RET)) and 1 or 0))) == 0) then
            goto L173C
        end
    -- 1734
    v156 = M.level28_inf_sub_0C49(0, 53, 0, 0, (bp - 6), bp, 5946)
    -- 173A
            goto L1743
    -- 173C
    ::L173C::
    v157 = M.level28_inf_sub_0C49(0, 54, 0, 0, (bp - 6), bp, 5954)
    -- 1742
    -- 1743
    ::L1743::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (8)) and 1 or 0))) == 0) then
            goto L17D1
        end
    -- 174D
    v158 = M.level28_inf_main((bp - 3), bp, 5970)
    -- 1752
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(281, ctx))
    v159 = M.level28_inf_sub_0C49(0, 15, 0, 0, (bp - 6), bp, 5985)
    -- 1761
    v160 = M.level28_inf_main((bp - 3), bp, 5991)
    -- 1767
    ctx = {}
    RET = i16(olol_loadSoundFile(281, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 521, ctx))
    v161 = M.level28_inf_sub_1106((bp - 2), bp, 6012)
    -- 177C
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_restoreMagicShroud(ctx))
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 9, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(9, 2, ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    ctx = {}
    RET = i16(olol_copyRegion(160, 144, 160, 32, 104, 32, 2, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 128, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(68, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(281, ctx))
    v162 = M.level28_inf_main((bp - 3), bp, 6063)
    -- 17AF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 2, 49, ctx))
    v163 = M.level28_inf_main((bp - 3), bp, 6074)
    -- 17BA
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(6, 2, 50, ctx))
    v164 = M.level28_inf_main((bp - 3), bp, 6086)
    -- 17C6
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    v165 = M.level28_inf_sub_0C94(10, 522, 9, (bp - 5), bp, 6095)
    -- 17CF
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    -- 17D1
    ::L17D1::
    v166 = M.level28_inf_main((bp - 3), bp, 6100)
    -- 17D4
    return RET
end

-- the subroutine at 17D6
function M.level28_inf_sub_17D6(a1, a2, bp, sb, ra)
    local F = M.frame(6102)
    local c3, v167, v168, v169, v170, v171, v172
    local ctx = {}
    -- 17D6
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((a2) ~= (F.l1)) and 1 or 0))) == 0) then
            goto L181E
        end
    -- 17E5
    if ((((((((((((((((((F.l1) == (198)) and 1 or 0))) ~= 0) or ((((((F.l1) == (199)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l1) == (200)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l1) == (201)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1813
        end
    -- 17FA
    c3 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(592, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1812
        end
    -- 1806
    ctx = {}
    RET = i16(olol_setGameFlag(592, 1, ctx))
    v167 = M.level28_inf_sub_0C49(3, 20, 0, 0, (bp - 7), bp, 6161)
    -- 1811
    -- 1812
    ::L1812::
            goto L181A
    -- 1813
    ::L1813::
    c3 = F.l1
    v168 = M.level28_inf_sub_0C49(3, 55, 0, 0, (bp - 7), bp, 6169)
    -- 1819
    -- 181A
    ::L181A::
    RET = i16(0)
    do
        return RET
    end
    -- 181E
    ::L181E::
    c3 = F.l1
    ctx = {}
    RET = i16(olol_setWallType(525, a1, 1, ctx))
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    R[7] = i16(i16((RET) + (1)))
    ctx = {}
    RET = i16(olol_setWallType(257, 0, R[7], ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    v169 = M.level28_inf_sub_0CCA((bp - 3), bp, 6198)
    -- 1836
    if ((((((R[7]) == (10)) and 1 or 0))) == 0) then
            goto L1842
        end
    -- 183B
    v170 = M.level28_inf_sub_0C49(0, 18, 0, 0, (bp - 7), bp, 6209)
    -- 1841
    -- 1842
    ::L1842::
    ctx = {}
    RET = i16(olol_playSoundEffect(95, ctx))
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (13)) and 1 or 0))) == 0) then
            goto L1966
        end
    -- 184F
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(1, 1, 1, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(9, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 128, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(258, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(14, 1, 148, 9, 0, i16((i16((8) | (32))) | (4)), ctx))
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 1, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 2, 3, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 4, 4, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 5, 7, 8, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 8, 11, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 12, 14, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 15, 16, 8, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 17, 22, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 23, 24, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 25, 25, 8, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 26, 32, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 33, 35, 8, ctx))
    ctx = {}
    RET = i16(olol_delay(40, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(128, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 36, 44, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 45, 53, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(91, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 54, 76, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 77, 79, 9, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 80, 83, 9, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 84, 85, 9, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(85, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 86, 90, 9, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 14, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 521, ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(3, 2, 51, ctx))
    v171 = M.level28_inf_main((bp - 4), bp, 6474)
    -- 194A
    v172 = M.level28_inf_sub_0C94(-1, 554, 14, (bp - 6), bp, 6481)
    -- 1951
    ctx = {}
    RET = i16(olol_initAnimStruct(13, 1, 112, 0, 0, i16((i16((8) | (1))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    -- 1966
    ::L1966::
    return RET
end

-- the function 523: the mask of the trigger 0x0040
function M.level28_inf_f523(bp, sb, ra)
    local v173, v174, v175, v176, v177, v178
    local ctx = {}
    -- 1969
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((RET) == 0) then
            goto L1977
        end
    -- 1974
    v173 = M.level28_inf_sub_0C7A((bp - 2), bp, 6518)
    -- 1976
    do
        return RET
    end
    -- 1977
    ::L1977::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(115, 30, 134, 44, ctx))
    if ((RET) == 0) then
            goto L1988
        end
    -- 1981
    v174 = M.level28_inf_sub_17D6(0, 198, (bp - 4), bp, 6534)
    -- 1986
    do
        return RET
    end
    -- 1988
    ::L1988::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(146, 42, 171, 53, ctx))
    if ((RET) == 0) then
            goto L199A
        end
    -- 1993
    v175 = M.level28_inf_sub_17D6(1, 199, (bp - 4), bp, 6552)
    -- 1998
    do
        return RET
    end
    -- 199A
    ::L199A::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(270, 25, 287, 38, ctx))
    if ((RET) == 0) then
            goto L19AC
        end
    -- 19A5
    v176 = M.level28_inf_sub_17D6(2, 200, (bp - 4), bp, 6570)
    -- 19AA
    do
        return RET
    end
    -- 19AC
    ::L19AC::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(234, 21, 252, 34, ctx))
    if ((RET) == 0) then
            goto L19BE
        end
    -- 19B7
    v177 = M.level28_inf_sub_17D6(3, 201, (bp - 4), bp, 6588)
    -- 19BC
    do
        return RET
    end
    -- 19BE
    ::L19BE::
    ctx = {}
    RET = i16(olol_testGameFlag(592, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L19D3
        end
    -- 19C7
    ctx = {}
    RET = i16(olol_setGameFlag(592, 1, ctx))
    v178 = M.level28_inf_sub_0C49(3, 20, 0, 0, (bp - 6), bp, 6610)
    -- 19D2
    -- 19D3
    ::L19D3::
    return RET
end

-- the function 555: the mask of the trigger 0x0040
function M.level28_inf_f555(bp, sb, ra)
    local c181, c2, v179, v180, v182, v183, v184, v185, v186, v187, v188, v189, v190, v191, v192
    local ctx = {}
    -- 19D5
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((RET) == 0) then
            goto L1A04
        end
    -- 19E4
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (16)) and 1 or 0))) == 0) then
            goto L1A01
        end
    -- 19EE
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 7, 10, ctx))
    v179 = M.level28_inf_sub_0C3C(15, 33, 2, 0, (bp - 6), bp, 6650)
    -- 19FA
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 17, ctx))
    -- 1A01
    ::L1A01::
    v180 = M.level28_inf_sub_0C7A((bp - 2), bp, 6659)
    -- 1A03
    do
        return RET
    end
    -- 1A04
    ::L1A04::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (14)) and 1 or 0))) == 0) then
            goto L1BFC
        end
    -- 1A0E
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 0, i16((i16((112) + (288))) - (112)), i16((120) - (0)), ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (12)), 61, i16((112) + (174)), 80, ctx))
    if ((((((c2) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1BF7
        end
    -- 1A2B
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    c181 = ((((RET) == (260)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(310, ctx))
    if ((((((c181) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1BF0
        end
    -- 1A3E
    ctx = {}
    RET = i16(olol_loadSoundFile(303, ctx))
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_delay(40, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(303, ctx))
    v182 = M.level28_inf_sub_0C49(0, 23, 0, 0, (bp - 6), bp, 6737)
    -- 1A51
    ctx = {}
    RET = i16(olol_initAnimStruct(13, 1, 112, 0, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(128, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 2, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 3, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 2, 4, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 3, 4, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 3, 2, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 3, 1, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 5, 29, 3, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 5, 29, 1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(68, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 29, 30, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 29, 31, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 30, 32, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 31, 33, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 32, 33, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 32, 31, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 32, 31, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 32, 31, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 30, 31, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 30, 29, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 30, 29, 6, ctx))
    ctx = {}
    RET = i16(olol_delay(60, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 35, 36, 7, ctx))
    ctx = {}
    RET = i16(olol_delay(60, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 35, 38, 10, ctx))
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 39, 40, 3, ctx))
    ctx = {}
    RET = i16(olol_delay(40, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 41, 43, 10, ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 521, ctx))
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 15, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(1, 1, 1, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(258, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(9, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 128, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(16, 1, 169, 17, 0, i16((32) | (8)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 1, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 2, 14, 8, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(252, ctx))
    v183 = M.level28_inf_sub_0C94(11, 522, 9, (bp - 5), bp, 7006)
    -- 1B5E
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(252, ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(12, 1, i16((112) + (81)), 0, 8, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 7, 10, ctx))
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 16, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(452, 1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 554, ctx))
    v184 = M.level28_inf_sub_0C3C(15, 25, 1, 0, (bp - 6), bp, 7062)
    -- 1B96
    v185 = M.level28_inf_sub_0C49(6, 26, 1, 0, (bp - 6), bp, 7069)
    -- 1B9D
    v186 = M.level28_inf_sub_0C3C(15, 27, 1, 0, (bp - 6), bp, 7076)
    -- 1BA4
    v187 = M.level28_inf_sub_0C49(3, 28, 1, 0, (bp - 6), bp, 7083)
    -- 1BAB
    v188 = M.level28_inf_sub_0C3C(15, 29, 1, 0, (bp - 6), bp, 7090)
    -- 1BB2
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L1BD0
        end
    -- 1BB7
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    if ((RET) == 0) then
            goto L1BC9
        end
    -- 1BBB
    ctx = {}
    RET = i16(olol_createLevelItem(281, 0, 0, 28, 520, 128, 64, 0, ctx))
            goto L1BCF
    -- 1BC9
    ::L1BC9::
    ctx = {}
    RET = i16(olol_giveItem(281, 0, 0, ctx))
    -- 1BCF
    ::L1BCF::
            goto L1BD6
    -- 1BD0
    ::L1BD0::
    ctx = {}
    RET = i16(olol_createHandItem(281, 0, 0, ctx))
    -- 1BD6
    ::L1BD6::
    v189 = M.level28_inf_sub_0C49(0, 30, 1, 0, (bp - 6), bp, 7132)
    -- 1BDC
    v190 = M.level28_inf_sub_0C3C(15, 31, 2, 0, (bp - 6), bp, 7139)
    -- 1BE3
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 7, 1, 10, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 1BF0
    ::L1BF0::
    v191 = M.level28_inf_sub_0C49(3, 24, 0, 0, (bp - 6), bp, 7158)
    -- 1BF6
    -- 1BF7
    ::L1BF7::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 1BFC
    ::L1BFC::
    ctx = {}
    RET = i16(olol_getWallType(257, 0, ctx))
    if ((((((RET) == (16)) and 1 or 0))) == 0) then
            goto L1C4B
        end
    -- 1C06
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(203, 1, 235, 38, ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(174, 23, 266, 88, ctx))
    c181 = ((((c2) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(198, 80, 269, 119, ctx))
    if ((((((c181) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1C4B
        end
    -- 1C25
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (8))) == 0) then
            goto L1C4B
        end
    -- 1C31
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 7, 10, ctx))
    v192 = M.level28_inf_sub_0C3C(15, 32, 2, 0, (bp - 6), bp, 7229)
    -- 1C3D
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_setWallType(257, 0, 17, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 7, 1, 10, ctx))
    -- 1C4B
    ::L1C4B::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 427: the mask of the trigger 0x0042
function M.level28_inf_f427(bp, sb, ra)
    local v193
    local ctx = {}
    -- 1C51
    v193 = M.level28_inf_sub_000D((bp - 3), bp, 7253)
    -- 1C55
    return RET
end

-- the function 451: the mask of the trigger 0x0042
function M.level28_inf_f451(bp, sb, ra)
    local v194
    local ctx = {}
    -- 1C58
    v194 = M.level28_inf_sub_000D((bp - 3), bp, 7260)
    -- 1C5C
    return RET
end

-- the function 602: the mask of the trigger 0x0042
function M.level28_inf_f602(bp, sb, ra)
    local v195
    local ctx = {}
    -- 1C5F
    v195 = M.level28_inf_sub_000D((bp - 3), bp, 7267)
    -- 1C63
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
    { name = "level28_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level28_inf_sub_000D", kind = "subroutine", index = 13, formals = 0, frame = 3 },
    { name = "level28_inf_sub_0029", kind = "subroutine", index = 41, formals = 2, frame = 3 },
    { name = "level28_inf_sub_006D", kind = "subroutine", index = 109, formals = 5, frame = 3 },
    { name = "level28_inf_sub_00C5", kind = "subroutine", index = 197, formals = 5, frame = 3 },
    { name = "level28_inf_sub_0111", kind = "subroutine", index = 273, formals = 6, frame = 3 },
    { name = "level28_inf_sub_01CB", kind = "subroutine", index = 459, formals = 10, frame = 3 },
    { name = "level28_inf_sub_036B", kind = "subroutine", index = 875, formals = 4, frame = 3 },
    { name = "level28_inf_sub_03B6", kind = "subroutine", index = 950, formals = 3, frame = 3 },
    { name = "level28_inf_sub_03E8", kind = "subroutine", index = 1000, formals = 3, frame = 3 },
    { name = "level28_inf_sub_041F", kind = "subroutine", index = 1055, formals = 5, frame = 3 },
    { name = "level28_inf_sub_0467", kind = "subroutine", index = 1127, formals = 2, frame = 3 },
    { name = "level28_inf_sub_0491", kind = "subroutine", index = 1169, formals = 2, frame = 3 },
    { name = "level28_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level28_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level28_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level28_inf_f1027", kind = "function", index = 1027, formals = 0, frame = 3 },
    { name = "level28_inf_f904", kind = "function", index = 904, formals = 0, frame = 3 },
    { name = "level28_inf_f999", kind = "function", index = 999, formals = 0, frame = 3 },
    { name = "level28_inf_f963", kind = "function", index = 963, formals = 0, frame = 3 },
    { name = "level28_inf_f868", kind = "function", index = 868, formals = 0, frame = 3 },
    { name = "level28_inf_f836", kind = "function", index = 836, formals = 0, frame = 3 },
    { name = "level28_inf_f838", kind = "function", index = 838, formals = 0, frame = 3 },
    { name = "level28_inf_f712", kind = "function", index = 712, formals = 0, frame = 3 },
    { name = "level28_inf_f973", kind = "function", index = 973, formals = 0, frame = 3 },
    { name = "level28_inf_f972", kind = "function", index = 972, formals = 0, frame = 3 },
    { name = "level28_inf_f816", kind = "function", index = 816, formals = 0, frame = 3 },
    { name = "level28_inf_f754", kind = "function", index = 754, formals = 0, frame = 3 },
    { name = "level28_inf_f753", kind = "function", index = 753, formals = 0, frame = 3 },
    { name = "level28_inf_f950", kind = "function", index = 950, formals = 0, frame = 3 },
    { name = "level28_inf_f988", kind = "function", index = 988, formals = 0, frame = 3 },
    { name = "level28_inf_f987", kind = "function", index = 987, formals = 0, frame = 3 },
    { name = "level28_inf_f822", kind = "function", index = 822, formals = 0, frame = 3 },
    { name = "level28_inf_f702", kind = "function", index = 702, formals = 0, frame = 3 },
    { name = "level28_inf_f829", kind = "function", index = 829, formals = 0, frame = 3 },
    { name = "level28_inf_f343", kind = "function", index = 343, formals = 0, frame = 3 },
    { name = "level28_inf_f278", kind = "function", index = 278, formals = 0, frame = 3 },
    { name = "level28_inf_f374", kind = "function", index = 374, formals = 0, frame = 3 },
    { name = "level28_inf_f375", kind = "function", index = 375, formals = 0, frame = 3 },
    { name = "level28_inf_f341", kind = "function", index = 341, formals = 0, frame = 3 },
    { name = "level28_inf_f339", kind = "function", index = 339, formals = 0, frame = 3 },
    { name = "level28_inf_f217", kind = "function", index = 217, formals = 0, frame = 3 },
    { name = "level28_inf_f246", kind = "function", index = 246, formals = 0, frame = 3 },
    { name = "level28_inf_f247", kind = "function", index = 247, formals = 0, frame = 3 },
    { name = "level28_inf_f186", kind = "function", index = 186, formals = 0, frame = 3 },
    { name = "level28_inf_f188", kind = "function", index = 188, formals = 0, frame = 3 },
    { name = "level28_inf_f181", kind = "function", index = 181, formals = 0, frame = 3 },
    { name = "level28_inf_f180", kind = "function", index = 180, formals = 0, frame = 3 },
    { name = "level28_inf_f214", kind = "function", index = 214, formals = 0, frame = 3 },
    { name = "level28_inf_f143", kind = "function", index = 143, formals = 0, frame = 3 },
    { name = "level28_inf_f207", kind = "function", index = 207, formals = 0, frame = 3 },
    { name = "level28_inf_f78", kind = "function", index = 78, formals = 0, frame = 3 },
    { name = "level28_inf_f77", kind = "function", index = 77, formals = 0, frame = 3 },
    { name = "level28_inf_f75", kind = "function", index = 75, formals = 0, frame = 3 },
    { name = "level28_inf_f74", kind = "function", index = 74, formals = 0, frame = 3 },
    { name = "level28_inf_f44", kind = "function", index = 44, formals = 0, frame = 3 },
    { name = "level28_inf_f45", kind = "function", index = 45, formals = 0, frame = 3 },
    { name = "level28_inf_f12", kind = "function", index = 12, formals = 0, frame = 3 },
    { name = "level28_inf_f108", kind = "function", index = 108, formals = 0, frame = 3 },
    { name = "level28_inf_f140", kind = "function", index = 140, formals = 0, frame = 3 },
    { name = "level28_inf_f335", kind = "function", index = 335, formals = 0, frame = 3 },
    { name = "level28_inf_f169", kind = "function", index = 169, formals = 0, frame = 3 },
    { name = "level28_inf_f202", kind = "function", index = 202, formals = 0, frame = 3 },
    { name = "level28_inf_f171", kind = "function", index = 171, formals = 0, frame = 3 },
    { name = "level28_inf_f359", kind = "function", index = 359, formals = 0, frame = 3 },
    { name = "level28_inf_f388", kind = "function", index = 388, formals = 0, frame = 3 },
    { name = "level28_inf_f352", kind = "function", index = 352, formals = 0, frame = 3 },
    { name = "level28_inf_f484", kind = "function", index = 484, formals = 0, frame = 3 },
    { name = "level28_inf_f644", kind = "function", index = 644, formals = 0, frame = 3 },
    { name = "level28_inf_f517", kind = "function", index = 517, formals = 0, frame = 3 },
    { name = "level28_inf_f549", kind = "function", index = 549, formals = 0, frame = 3 },
    { name = "level28_inf_f516", kind = "function", index = 516, formals = 0, frame = 3 },
    { name = "level28_inf_f519", kind = "function", index = 519, formals = 0, frame = 3 },
    { name = "level28_inf_f647", kind = "function", index = 647, formals = 0, frame = 3 },
    { name = "level28_inf_f550", kind = "function", index = 550, formals = 0, frame = 3 },
    { name = "level28_inf_f552", kind = "function", index = 552, formals = 0, frame = 3 },
    { name = "level28_inf_f487", kind = "function", index = 487, formals = 0, frame = 3 },
    { name = "level28_inf_f681", kind = "function", index = 681, formals = 0, frame = 3 },
    { name = "level28_inf_f618", kind = "function", index = 618, formals = 0, frame = 3 },
    { name = "level28_inf_f620", kind = "function", index = 620, formals = 0, frame = 3 },
    { name = "level28_inf_f650", kind = "function", index = 650, formals = 0, frame = 3 },
    { name = "level28_inf_f652", kind = "function", index = 652, formals = 0, frame = 3 },
    { name = "level28_inf_f657", kind = "function", index = 657, formals = 0, frame = 3 },
    { name = "level28_inf_f329", kind = "function", index = 329, formals = 0, frame = 3 },
    { name = "level28_inf_sub_0BBA", kind = "subroutine", index = 3002, formals = 3, frame = 3 },
    { name = "level28_inf_sub_0C0C", kind = "subroutine", index = 3084, formals = 5, frame = 3 },
    { name = "level28_inf_sub_0C23", kind = "subroutine", index = 3107, formals = 6, frame = 3 },
    { name = "level28_inf_sub_0C3C", kind = "subroutine", index = 3132, formals = 4, frame = 3 },
    { name = "level28_inf_sub_0C49", kind = "subroutine", index = 3145, formals = 4, frame = 3 },
    { name = "level28_inf_sub_0C7A", kind = "subroutine", index = 3194, formals = 0, frame = 3 },
    { name = "level28_inf_sub_0C94", kind = "subroutine", index = 3220, formals = 3, frame = 3 },
    { name = "level28_inf_sub_0CCA", kind = "subroutine", index = 3274, formals = 0, frame = 3 },
    { name = "level28_inf_sub_0D1C", kind = "subroutine", index = 3356, formals = 1, frame = 3 },
    { name = "level28_inf_sub_0DCA", kind = "subroutine", index = 3530, formals = 1, frame = 3 },
    { name = "level28_inf_sub_0F12", kind = "subroutine", index = 3858, formals = 1, frame = 3 },
    { name = "level28_inf_sub_1017", kind = "subroutine", index = 4119, formals = 1, frame = 3 },
    { name = "level28_inf_sub_1106", kind = "subroutine", index = 4358, formals = 0, frame = 3 },
    { name = "level28_inf_sub_114D", kind = "subroutine", index = 4429, formals = 0, frame = 3 },
    { name = "level28_inf_sub_1162", kind = "subroutine", index = 4450, formals = 0, frame = 3 },
    { name = "level28_inf_sub_1192", kind = "subroutine", index = 4498, formals = 0, frame = 3 },
    { name = "level28_inf_sub_11C2", kind = "subroutine", index = 4546, formals = 0, frame = 3 },
    { name = "level28_inf_f521", kind = "function", index = 521, formals = 0, frame = 3 },
    { name = "level28_inf_f522", kind = "function", index = 522, formals = 0, frame = 3 },
    { name = "level28_inf_sub_14C3", kind = "subroutine", index = 5315, formals = 1, frame = 3 },
    { name = "level28_inf_f491", kind = "function", index = 491, formals = 0, frame = 3 },
    { name = "level28_inf_sub_17D6", kind = "subroutine", index = 6102, formals = 2, frame = 3 },
    { name = "level28_inf_f523", kind = "function", index = 523, formals = 0, frame = 3 },
    { name = "level28_inf_f555", kind = "function", index = 555, formals = 0, frame = 3 },
    { name = "level28_inf_f427", kind = "function", index = 427, formals = 0, frame = 3 },
    { name = "level28_inf_f451", kind = "function", index = 451, formals = 0, frame = 3 },
    { name = "level28_inf_f602", kind = "function", index = 602, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "DARK",
    "CRYSTALS.CPS",
    "PED_1.CPS",
    "PED_2A.CPS",
    "PED_2B.CPS",
    "PED_3A.CPS",
    "PED_3B.CPS",
    "PED_4A.CPS",
    "PED_4B.CPS",
    "KING_LAY.CPS",
    "KEYS.CPS",
    "SIT.CPS",
    "SITTING",
    "HEAL",
    "DISOLVE",
    "KINGSIT",
    "HEAL_L",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [1026] = 65535,
    [1027] = 65535,
    [904] = 131,
    [999] = 64,
    [963] = 64,
    [868] = 64,
    [836] = 2,
    [838] = 10,
    [712] = 128,
    [973] = 64,
    [972] = 1024,
    [816] = 64,
    [754] = 64,
    [753] = 1024,
    [950] = 64,
    [988] = 64,
    [987] = 1024,
    [822] = 64,
    [702] = 64,
    [829] = 64,
    [343] = 64,
    [278] = 64,
    [374] = 131,
    [375] = 64,
    [341] = 64,
    [339] = 64,
    [217] = 64,
    [246] = 64,
    [247] = 1024,
    [186] = 394,
    [188] = 64,
    [181] = 394,
    [180] = 64,
    [214] = 64,
    [143] = 64,
    [207] = 64,
    [78] = 64,
    [77] = 2,
    [75] = 394,
    [74] = 64,
    [44] = 2,
    [45] = 64,
    [12] = 64,
    [108] = 2,
    [140] = 64,
    [335] = 2,
    [169] = 130,
    [202] = 64,
    [171] = 2,
    [359] = 2,
    [388] = 2,
    [352] = 64,
    [484] = 64,
    [644] = 64,
    [517] = 130,
    [549] = 64,
    [516] = 64,
    [519] = 2,
    [647] = 64,
    [550] = 64,
    [552] = 64,
    [487] = 64,
    [681] = 131,
    [618] = 130,
    [620] = 32832,
    [650] = 384,
    [652] = 394,
    [657] = 131,
    [329] = 64,
    [521] = 1,
    [522] = 64,
    [491] = 64,
    [523] = 64,
    [555] = 64,
    [427] = 66,
    [451] = 66,
    [602] = 66,
}

return M
