-- Lands of Lore: the script ITEM.INF (the pack STARTUP.PAK)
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
function M.item_inf_main(bp, sb, ra)
    local F = M.frame(0)
    local c1, c2, c3, c4, p5
    local ctx = {}
    -- 0000
    if ((((((R[0]) == (-32768)) and 1 or 0))) == 0) then
            goto L002A
        end
    -- 0007
    ctx = {}
    RET = i16(olol_battleHitSkillTest(R[1], R[3], 1, ctx))
    p5 = (F.l1 or 0)
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0026
        end
    -- 0011
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    F.l1 = i16(RET)
    c1 = F.l1
    c2 = F.l1
    ctx = {}
    RET = i16(olol_dummy0(ctx))
    F.l1 = i16(i16((c1) + (RET)))
    c3 = F.l1
    c4 = F.l1
    ctx = {}
    RET = i16(olol_inflictDamage(R[3], F.l1, R[1], 1, 2, ctx))
    p5 = c4
    -- 0026
    ::L0026::
    RET = i16(1)
    do
        return RET
    end
    -- 002A
    ::L002A::
    RET = i16(0)
    return RET
end

-- the function 0: the mask of the trigger 0x8580
function M.item_inf_f0(bp, sb, ra)
    local F = M.frame(49)
    local c1, c13, c14, c15, c16, c17, c2, c20, c21, c22, c23, c24, c30, c6, c8, p10, p11, p12, p18, p19, p25, p26, p27, p28, p29, p31, p32, p9, v7
    local ctx = {}
    -- 0031
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    F.l7 = i16(RET)
    c6 = F.l7
    v7 = M.item_inf_main((bp - 10), bp, 59)
    -- 003B
    if ((v7) == 0) then
            goto L0041
        end
    -- 003F
    do
        return RET
    end
    -- 0041
    ::L0041::
    if ((((((((((R[0]) == (128)) and 1 or 0))) ~= 0) or ((((((R[0]) == (256)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00E9
        end
    -- 004C
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    F.l1 = i16(RET)
    c1 = F.l1
    c2 = F.l1
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 13, F.l1, ctx))
    F.l3 = i16(RET)
    c8 = F.l3
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 9, c2, ctx))
    F.l4 = i16(RET)
    F.l5 = i16(0)
    p9 = F.l5
    if ((((((c6) == (53)) and 1 or 0))) == 0) then
            goto L0069
        end
    -- 0067
    F.l5 = i16(1)
    p9 = F.l5
    -- 0069
    ::L0069::
    p10 = p9
    if ((((((c6) == (54)) and 1 or 0))) == 0) then
            goto L0070
        end
    -- 006E
    F.l5 = i16(-1)
    p10 = F.l5
    -- 0070
    ::L0070::
    F.l6 = i16(0)
    p11 = F.l6
    if ((((((c6) == (127)) and 1 or 0))) == 0) then
            goto L0079
        end
    -- 0077
    F.l6 = i16(-1)
    p11 = F.l6
    -- 0079
    ::L0079::
    p12 = p11
    if ((((((c6) == (88)) and 1 or 0))) == 0) then
            goto L0080
        end
    -- 007E
    F.l6 = i16(1)
    p12 = F.l6
    -- 0080
    ::L0080::
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L00B1
        end
    -- 0086
    c13 = F.l4
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l3 = i16(i16((c8) + (RET)))
    c14 = F.l3
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 13, ctx))
    F.l4 = i16(i16((c13) + (RET)))
    c15 = F.l4
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 14, 1, ctx))
    c16 = i16((RET) + (p10))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 14, 1, i16((RET) + (p10)), ctx))
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 14, 0, ctx))
    c17 = i16((RET) + (p12))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 14, 0, i16((RET) + (p12)), ctx))
    p18 = c14
    p19 = c15
            goto L00DB
    -- 00B1
    ::L00B1::
    c13 = F.l4
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l3 = i16(i16((c8) - (RET)))
    c14 = F.l3
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 13, ctx))
    F.l4 = i16(i16((c13) - (RET)))
    c15 = F.l4
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 14, 1, ctx))
    c16 = i16((RET) - (p10))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 14, 1, i16((RET) - (p10)), ctx))
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 14, 0, ctx))
    c17 = i16((RET) - (p12))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 14, 0, i16((RET) - (p12)), ctx))
    p18 = c14
    p19 = c15
    -- 00DB
    ::L00DB::
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 9, 0, p19, ctx))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 13, c2, p18, ctx))
    do
        return RET
    end
    -- 00E9
    ::L00E9::
    if ((((((R[0]) == (256)) and 1 or 0))) == 0) then
            goto L00F1
        end
    -- 00EF
    do
        return RET
    end
    -- 00F1
    ::L00F1::
    if (((((R[2]) == 0) and 1 or 0)) == 0) then
            goto L00FA
        end
    -- 00F5
    ctx = {}
    RET = i16(olol_playSoundEffect(151, ctx))
            goto L00FD
    -- 00FA
    ::L00FA::
    ctx = {}
    RET = i16(olol_playAttackSound(c6, ctx))
    -- 00FD
    ::L00FD::
    ctx = {}
    RET = i16(olol_battleHitSkillTest(R[1], R[3], 0, ctx))
    F.l2 = i16(RET)
    p32 = (F.l1 or 0)
    if ((((((F.l2) ~= (0)) and 1 or 0))) == 0) then
            goto L01D8
        end
    -- 0109
    c20 = F.l2
    c21 = F.l2
    ctx = {}
    RET = i16(olol_calcInflictableDamage(R[1], R[3], F.l2, ctx))
    F.l1 = i16(RET)
    c22 = F.l1
    c23 = F.l1
    ctx = {}
    RET = i16(olol_getInflictedDamage(F.l1, ctx))
    F.l1 = i16(RET)
    if ((((((c6) == (64)) and 1 or 0))) == 0) then
            goto L0133
        end
    -- 011A
    c24 = F.l1
    ctx = {}
    RET = i16(olol_rollDice(1, 10, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0133
        end
    -- 0124
    ctx = {}
    RET = i16(olol_playSoundEffect(147, ctx))
    ctx = {}
    RET = i16(olol_shakeScene(15, 2, 2, ctx))
    F.l1 = i16(i16((c24) * (3)))
    do
        return RET
    end
    -- 0133
    ::L0133::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 5, ctx))
    p25 = c24
    if ((i16((RET) & (8192))) == 0) then
            goto L0140
        end
    -- 013D
    F.l1 = i16(i16(-(c24)))
    p25 = F.l1
    -- 0140
    ::L0140::
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 1, 0, ctx))
    p26 = p25
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L015F
        end
    -- 014A
    p26 = p25
    if ((((((((((((((((((c6) == (31)) and 1 or 0))) ~= 0) or ((((((c6) == (32)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((c6) == (103)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((c6) == (104)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L015F
        end
    -- 015B
    F.l1 = i16(i16((p25) + (4)))
    p26 = F.l1
    -- 015F
    ::L015F::
    p27 = p26
    if ((((((c6) == (123)) and 1 or 0))) == 0) then
            goto L0172
        end
    -- 0164
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    p27 = p26
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0172
        end
    -- 016E
    F.l1 = i16(1000)
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    p27 = F.l1
    -- 0172
    ::L0172::
    p28 = p27
    if ((((((c6) == (114)) and 1 or 0))) == 0) then
            goto L0185
        end
    -- 0177
    ctx = {}
    RET = i16(olol_rollDice(1, 20, ctx))
    p28 = p27
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0185
        end
    -- 0181
    F.l1 = i16(i16((p27) * (3)))
    p28 = F.l1
    -- 0185
    ::L0185::
    ctx = {}
    RET = i16(olol_getMonsterStat(R[3], 7, ctx))
    p29 = p28
    if ((((((((((c6) == (274)) and 1 or 0))) ~= 0) and ((((((i16((RET) & (4096))) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L019A
        end
    -- 0196
    F.l1 = i16(i16((p28) * (3)))
    p29 = F.l1
    -- 019A
    ::L019A::
    p31 = p29
    if ((((((c6) == (94)) and 1 or 0))) == 0) then
            goto L01B1
        end
    -- 019F
    ctx = {}
    RET = i16(olol_getMonsterStat(R[3], 1, ctx))
    c30 = RET
    ctx = {}
    RET = i16(olol_getMonsterStat(R[3], 5, ctx))
    p31 = p29
    if ((((((i16(asr((RET), (2)))) > (c30)) and 1 or 0))) == 0) then
            goto L01B1
        end
    -- 01AE
    F.l1 = i16(1000)
    p31 = F.l1
    -- 01B1
    ::L01B1::
    if ((((((c6) == (82)) and 1 or 0))) == 0) then
            goto L01CD
        end
    -- 01B6
    ctx = {}
    RET = i16(olol_rollDice(1, 7, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L01CD
        end
    -- 01C0
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c30 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(R[1], p31, R[1], 0, RET, ctx))
    do
        return RET
    end
    -- 01CD
    ::L01CD::
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c30 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(R[3], p31, R[1], 0, RET, ctx))
    p32 = p31
    -- 01D8
    ::L01D8::
    return RET
end

-- the function 1: the mask of the trigger 0x8180
function M.item_inf_f1(bp, sb, ra)
    local F = M.frame(475)
    local c1, c14, c24, c34, c8, p35, p36, v33
    local ctx = {}
    -- 01DB
    v33 = M.item_inf_main((bp - 6), bp, 479)
    -- 01DF
    if ((v33) == 0) then
            goto L01E5
        end
    -- 01E3
    do
        return RET
    end
    -- 01E5
    ::L01E5::
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    F.l2 = i16(RET)
    c1 = F.l2
    c34 = F.l2
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 13, F.l2, ctx))
    F.l3 = i16(RET)
    c8 = F.l3
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 9, c34, ctx))
    F.l1 = i16(RET)
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0210
        end
    -- 01FF
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l3 = i16(i16((c8) + (RET)))
    c14 = F.l3
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 13, ctx))
    F.l1 = i16(i16((c24) + (RET)))
    p35 = F.l1
    p36 = c14
            goto L0220
    -- 0210
    ::L0210::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l3 = i16(i16((c8) - (RET)))
    c14 = F.l3
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 13, ctx))
    F.l1 = i16(i16((c24) - (RET)))
    p35 = F.l1
    p36 = c14
    -- 0220
    ::L0220::
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 9, 0, p35, ctx))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 13, c34, p36, ctx))
    return RET
end

-- the function 3: the mask of the trigger 0x0400
function M.item_inf_f3(bp, sb, ra)
    local F = M.frame(559)
    local c20, c21, c22, c23, c37, c38, c39, p40
    local ctx = {}
    -- 022F
    ctx = {}
    RET = i16(olol_battleHitSkillTest(R[1], R[3], 0, ctx))
    F.l2 = i16(RET)
    if ((((((F.l2) ~= (0)) and 1 or 0))) == 0) then
            goto L0250
        end
    -- 023C
    c20 = F.l2
    c21 = F.l2
    ctx = {}
    RET = i16(olol_calcInflictableDamage(R[1], R[3], F.l2, ctx))
    F.l1 = i16(RET)
    c22 = F.l1
    c23 = F.l1
    ctx = {}
    RET = i16(olol_getInflictedDamage(F.l1, ctx))
    F.l1 = i16(RET)
    c37 = F.l1
    c38 = F.l1
    ctx = {}
    RET = i16(olol_inflictDamage(R[3], F.l1, R[1], 0, 2, ctx))
    p40 = c38
            goto L0254
    -- 0250
    ::L0250::
    c39 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(151, ctx))
    p40 = (F.l1 or 0)
    -- 0254
    ::L0254::
    return RET
end

-- the function 2: the mask of the trigger 0x8000
function M.item_inf_f2(bp, sb, ra)
    local F = M.frame(599)
    local c1, c24, c42, c43, c44, p41, p45
    local ctx = {}
    -- 0257
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    if ((((((1) < (RET)) and 1 or 0))) == 0) then
            goto L0264
        end
    -- 0261
    F.l2 = i16(2)
    p41 = F.l2
            goto L026B
    -- 0264
    ::L0264::
    ctx = {}
    RET = i16(olol_battleHitSkillTest(R[1], R[3], 1, ctx))
    F.l2 = i16(RET)
    p41 = F.l2
    -- 026B
    ::L026B::
    p45 = (F.l1 or 0)
    if ((((((p41) ~= (0)) and 1 or 0))) == 0) then
            goto L02C0
        end
    -- 0270
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 15, ctx))
    F.l1 = i16(RET)
    if (((((F.l1) == 0) and 1 or 0)) == 0) then
            goto L0280
        end
    -- 027A
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l1 = i16(RET)
    -- 0280
    ::L0280::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c42 = RET
    ctx = {}
    RET = i16(olol_calcInflictableDamagePerItem(R[1], R[3], c24, RET, p41, ctx))
    F.l1 = i16(RET)
    c43 = F.l1
    c44 = F.l1
    ctx = {}
    RET = i16(olol_getInflictedDamage(F.l1, ctx))
    F.l1 = i16(RET)
    if ((((((i16((R[3]) & (-32768))) == (0)) and 1 or 0))) == 0) then
            goto L029D
        end
    -- 029A
    c24 = F.l1
    ctx = {}
    RET = i16(olol_paletteFlash(7, ctx))
    -- 029D
    ::L029D::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(R[3], c24, R[1], 1, RET, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    p45 = c24
    if ((((((RET) == (6)) and 1 or 0))) == 0) then
            goto L02C0
        end
    -- 02B1
    ctx = {}
    RET = i16(olol_paralyzePoisonCharacter(R[3], i16(shl((1), (7))), i16((i16(shl((1), (3)))) | (i16(shl((1), (7))))), 20, 1, ctx))
    p45 = c24
    -- 02C0
    ::L02C0::
    return RET
end

-- the function 6: the mask of the trigger 0x0400
function M.item_inf_f6(bp, sb, ra)
    local ctx = {}
    -- 02C3
    return RET
end

-- the function 4: the mask of the trigger 0x0400
function M.item_inf_f4(bp, sb, ra)
    local F = M.frame(709)
    local c24, c46, c47, c48, c49, c50, c51, c52, p53
    local ctx = {}
    -- 02C5
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    F.l2 = i16(RET)
    c46 = F.l2
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 5, 0, ctx))
    c47 = RET
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 6, 0, ctx))
    c48 = ((((RET) > (c47)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 0, 0, ctx))
    if ((((((c48) ~= 0) or ((((((((((i16((RET) & (i16(shl((1), (7)))))) ~= (0)) and 1 or 0))) ~= 0) and ((((((c46) == (218)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L032F
        end
    -- 02ED
    if ((((((c46) == (216)) and 1 or 0))) == 0) then
            goto L02F6
        end
    -- 02F3
    ctx = {}
    RET = i16(olol_playSoundEffect(106, ctx))
    -- 02F6
    ::L02F6::
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c49 = RET
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    c50 = RET
    ctx = {}
    RET = i16(olol_rollDice(RET, c49, ctx))
    F.l1 = i16(RET)
    if ((((((c46) == (218)) and 1 or 0))) == 0) then
            goto L0327
        end
    -- 030B
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 0, 0, ctx))
    if ((((((i16((RET) & (i16(shl((1), (7)))))) ~= (0)) and 1 or 0))) == 0) then
            goto L0327
        end
    -- 0319
    ctx = {}
    RET = i16(olol_playSoundEffect(106, ctx))
    ctx = {}
    RET = i16(olol_removeCharacterEffects(R[1], 4, 4, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16470
    ctx[3] = -1
    ctx[4] = c46
    ctx[5] = c24
    ctx[6] = sb
    ctx[7] = ra
    RET = i16(olol_printMessage(ctx))
    -- 0327
    ::L0327::
    c51 = F.l1
    c52 = F.l1
    ctx = {}
    RET = i16(olol_healCharacter(R[1], F.l1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    p53 = c52
            goto L0335
    -- 032F
    ::L032F::
    ctx = {}
    ctx[1] = 2
    ctx[2] = 16984
    ctx[3] = -1
    ctx[4] = c46
    ctx[5] = (F.l1 or 0)
    ctx[6] = sb
    ctx[7] = ra
    RET = i16(olol_printMessage(ctx))
    p53 = (F.l1 or 0)
    -- 0335
    ::L0335::
    return RET
end

-- the function 5: the mask of the trigger 0x8000
function M.item_inf_f5(bp, sb, ra)
    local F = M.frame(824)
    local c24, c42, c43, c44, c52, c54
    local ctx = {}
    -- 0338
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 15, ctx))
    F.l1 = i16(RET)
    if (((((F.l1) == 0) and 1 or 0)) == 0) then
            goto L0349
        end
    -- 0343
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l1 = i16(RET)
    -- 0349
    ::L0349::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c42 = RET
    ctx = {}
    RET = i16(olol_calcInflictableDamagePerItem(-1, R[3], c24, RET, 2, ctx))
    F.l1 = i16(RET)
    c43 = F.l1
    c44 = F.l1
    ctx = {}
    RET = i16(olol_getInflictedDamage(F.l1, ctx))
    F.l1 = i16(RET)
    if ((((((i16((R[3]) & (-32768))) == (0)) and 1 or 0))) == 0) then
            goto L0366
        end
    -- 0363
    c24 = F.l1
    ctx = {}
    RET = i16(olol_paletteFlash(1, ctx))
    -- 0366
    ::L0366::
    c54 = F.l1
    c52 = F.l1
    ctx = {}
    RET = i16(olol_inflictDamage(R[3], F.l1, R[1], 2, i16((4) | (i16(shl((1), (7))))), ctx))
    return RET
end

-- the function 8: the mask of the trigger 0x0400
function M.item_inf_f8(bp, sb, ra)
    local F = M.frame(884)
    local c55
    local ctx = {}
    -- 0374
    ctx = {}
    RET = i16(olol_testGameFlag(251, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L03A8
        end
    -- 037E
    ctx = {}
    RET = i16(olol_getGlobalVar(9, 0, ctx))
    if ((((((200) < (i16((RET) + (100)))) and 1 or 0))) == 0) then
            goto L0391
        end
    -- 038A
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16481
    ctx[3] = -1
    ctx[4] = (F.l1 or 0)
    ctx[5] = sb
    ctx[6] = ra
    RET = i16(olol_printMessage(ctx))
            goto L03A7
    -- 0391
    ::L0391::
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16482
    ctx[3] = -1
    ctx[4] = (F.l1 or 0)
    ctx[5] = sb
    ctx[6] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(9, 0, ctx))
    c55 = i16((RET) + (100))
    ctx = {}
    RET = i16(olol_setGlobalVar(9, 0, i16((RET) + (100)), ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(181, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 03A7
    ::L03A7::
            goto L03AE
    -- 03A8
    ::L03A8::
    ctx = {}
    ctx[1] = 2
    ctx[2] = 16483
    ctx[3] = -1
    ctx[4] = (F.l1 or 0)
    ctx[5] = sb
    ctx[6] = ra
    RET = i16(olol_printMessage(ctx))
    -- 03AE
    ::L03AE::
    return RET
end

-- the function 9: the mask of the trigger 0x0400
function M.item_inf_f9(bp, sb, ra)
    local F = M.frame(945)
    local c39, c56, p57, p58
    local ctx = {}
    -- 03B1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 15, ctx))
    F.l1 = i16(RET)
    c56 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 5, ctx))
    F.l2 = i16(RET)
    if ((((((c56) == (1)) and 1 or 0))) == 0) then
            goto L03C7
        end
    -- 03C3
    F.l3 = i16(16453)
    p57 = F.l3
            goto L03CA
    -- 03C7
    ::L03C7::
    F.l3 = i16(16454)
    p57 = F.l3
    -- 03CA
    ::L03CA::
    if ((i16((F.l2) & (i16(shl((1), (13)))))) == 0) then
            goto L03DD
        end
    -- 03D1
    c39 = F.l2
    ctx = {}
    ctx[1] = p57
    RET = i16(olol_playCharacterScriptChat(0, 0, 16757, ctx))
    F.l1 = i16(i16((c56) & (32767)))
    p58 = F.l1
            goto L03EA
    -- 03DD
    ::L03DD::
    c39 = F.l2
    ctx = {}
    RET = i16(olol_characterSays(p57, 1, 1, ctx))
    ctx = {}
    ctx[1] = i16((0) | (4))
    ctx[2] = p57
    ctx[3] = -1
    ctx[4] = c56
    ctx[5] = p57
    ctx[6] = c39
    ctx[7] = c56
    ctx[8] = sb
    ctx[9] = ra
    RET = i16(olol_printMessage(ctx))
    p58 = c56
    -- 03EA
    ::L03EA::
    ctx = {}
    RET = i16(olol_giveTakeMoney(p58, ctx))
    ctx = {}
    RET = i16(olol_deleteLevelItem(R[2], ctx))
    return RET
end

-- the function 10: the mask of the trigger 0x0400
function M.item_inf_f10(bp, sb, ra)
    local ctx = {}
    -- 03F3
    ctx = {}
    RET = i16(olol_setGameFlag(251, 1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(9, 0, 100, ctx))
    ctx = {}
    RET = i16(olol_redrawPlayfield(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 16484, ctx))
    ctx = {}
    RET = i16(olol_deleteLevelItem(R[2], ctx))
    return RET
end

-- the function 11: the mask of the trigger 0x0400
function M.item_inf_f11(bp, sb, ra)
    local F = M.frame(1033)
    local c24, c46, c59, c60, c61, c62, c63, c64
    local ctx = {}
    -- 0409
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l2 = i16(RET)
    c46 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c59 = RET
    ctx = {}
    RET = i16(olol_makeItem(c46, RET, 0, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) ~= (-1)) and 1 or 0))) == 0) then
            goto L0483
        end
    -- 0420
    if ((((((c46) == (4)) and 1 or 0))) == 0) then
            goto L0429
        end
    -- 0425
    c24 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(67, ctx))
            goto L0435
    -- 0429
    ::L0429::
    if ((((((c46) == (2)) and 1 or 0))) == 0) then
            goto L0432
        end
    -- 042E
    c24 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(66, ctx))
            goto L0435
    -- 0432
    ::L0432::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(65, ctx))
    -- 0435
    ::L0435::
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (36)) and 1 or 0))) == 0) then
            goto L0471
        end
    -- 043E
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c60 = RET
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c61 = RET
    ctx = {}
    RET = i16(olol_distanceAttack(1, c24, RET, 32, 224, 10, c60, -1, R[1], ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c62 = RET
    ctx = {}
    RET = i16(olol_makeItem(c46, RET, 0, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) ~= (-1)) and 1 or 0))) == 0) then
            goto L0470
        end
    -- 045F
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c63 = RET
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c64 = RET
    ctx = {}
    RET = i16(olol_distanceAttack(1, c24, RET, 224, 32, 10, c63, -1, R[1], ctx))
    -- 0470
    ::L0470::
            goto L0483
    -- 0471
    ::L0471::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c60 = RET
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c61 = RET
    ctx = {}
    RET = i16(olol_distanceAttack(1, c24, RET, 128, 128, 10, c60, -1, R[1], ctx))
    -- 0483
    ::L0483::
    return RET
end

-- the function 12: the mask of the trigger 0x0400
function M.item_inf_f12(bp, sb, ra)
    local F = M.frame(1158)
    local c21, c39, c62, c65, c66
    local ctx = {}
    -- 0486
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(0, 2, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 17, ctx))
    c62 = RET
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_printWindowText(15, 2, RET, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 17, ctx))
    F.l1 = i16(RET)
    c65 = F.l1
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 15, 0, ctx))
    F.l2 = i16(RET)
    if ((((((c65) == (16500)) and 1 or 0))) == 0) then
            goto L04C3
        end
    -- 04BD
    c39 = F.l2
    ctx = {}
    RET = i16(olol_characterSays(c65, 3, 1, ctx))
            goto L04E6
    -- 04C3
    ::L04C3::
    if ((((((((((((((((((c65) == (16758)) and 1 or 0))) ~= 0) and ((((((F.l2) ~= (6)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((c65) == (16486)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((((((c65) == (16982)) and 1 or 0))) ~= 0) and ((((((F.l2) == (4)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L04E1
        end
    -- 04DB
    c39 = F.l2
    ctx = {}
    RET = i16(olol_characterSays(c65, 0, 1, ctx))
            goto L04E6
    -- 04E1
    ::L04E1::
    c66 = F.l2
    c21 = F.l2
    ctx = {}
    RET = i16(olol_characterSays(c65, F.l2, 1, ctx))
    -- 04E6
    ::L04E6::
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    -- 04E7
    ::L04E7::
    ctx = {}
    RET = i16(olol_triggerEventOnMouseButtonClick(0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L04F0
        end
    -- 04EE
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L04E7
    -- 04F0
    ::L04F0::
    ctx = {}
    RET = i16(olol_characterSays(-1, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_redrawPlayfield(ctx))
    return RET
end

-- the function 13: the mask of the trigger 0x0400
function M.item_inf_f13(bp, sb, ra)
    local ctx = {}
    -- 04FF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 16487, ctx))
    ctx = {}
    RET = i16(olol_deleteLevelItem(R[2], ctx))
    return RET
end

-- the function 14: the mask of the trigger 0x0400
function M.item_inf_f14(bp, sb, ra)
    local c67
    local ctx = {}
    -- 050A
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    c67 = RET
    ctx = {}
    RET = i16(olol_addSpellToScroll(RET, R[1], ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    return RET
end

-- the function 15: the mask of the trigger 0x0400
function M.item_inf_f15(bp, sb, ra)
    local F = M.frame(1303)
    local c20, c52, c68
    local ctx = {}
    -- 0517
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 7, 0, ctx))
    F.l1 = i16(RET)
    if ((((((0) < (F.l1)) and 1 or 0))) == 0) then
            goto L0536
        end
    -- 0524
    c20 = i16((F.l1) - (1))
    c52 = F.l1
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 7, 0, i16((F.l1) - (1)), ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    c68 = RET
    ctx = {}
    RET = i16(olol_healCharacter(R[1], RET, 1, 1, ctx))
    -- 0536
    ::L0536::
    return RET
end

-- the function 17: the mask of the trigger 0x0400
function M.item_inf_f17(bp, sb, ra)
    local ctx = {}
    -- 0539
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(0, 2, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 2, 16501, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(313, ctx))
    if ((RET) == 0) then
            goto L0566
        end
    -- 055F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16502, ctx))
            goto L056C
    -- 0566
    ::L0566::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16509, ctx))
    -- 056C
    ::L056C::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16503, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(314, ctx))
    if ((RET) == 0) then
            goto L0580
        end
    -- 0579
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16504, ctx))
            goto L0586
    -- 0580
    ::L0580::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16509, ctx))
    -- 0586
    ::L0586::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16505, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(315, ctx))
    if ((RET) == 0) then
            goto L059A
        end
    -- 0593
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16506, ctx))
            goto L05A0
    -- 059A
    ::L059A::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16509, ctx))
    -- 05A0
    ::L05A0::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16507, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(316, ctx))
    if ((RET) == 0) then
            goto L05B4
        end
    -- 05AD
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16508, ctx))
            goto L05BA
    -- 05B4
    ::L05B4::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_printWindowText(15, 0, 16509, ctx))
    -- 05BA
    ::L05BA::
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_characterSays(16501, 0, 0, ctx))
    -- 05C1
    ::L05C1::
    ctx = {}
    RET = i16(olol_triggerEventOnMouseButtonClick(0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L05C9
        end
    -- 05C8
            goto L05C1
    -- 05C9
    ::L05C9::
    ctx = {}
    RET = i16(olol_characterSays(-1, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_redrawPlayfield(ctx))
    return RET
end

-- the function 18: the mask of the trigger 0x0400
function M.item_inf_f18(bp, sb, ra)
    local F = M.frame(1495)
    local c69, c70
    local ctx = {}
    -- 05D7
    ctx = {}
    RET = i16(olol_playSoundEffect(106, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 15, ctx))
    F.l1 = i16(RET)
    c69 = F.l1
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    F.l1 = i16(i16((c69) - (1)))
    ctx = {}
    RET = i16(olol_drinkBezelCup(F.l1, R[1], ctx))
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 6, 0, ctx))
    c70 = RET
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 5, 0, RET, ctx))
    if ((((((F.l1) == (0)) and 1 or 0))) == 0) then
            goto L05FF
        end
    -- 05FD
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
            goto L0607
    -- 05FF
    ::L05FF::
    ctx = {}
    RET = i16(olol_changeItemTypeOrFlag(R[2], 15, F.l1, ctx))
    ctx = {}
    RET = i16(olol_setHandItem(R[2], ctx))
    -- 0607
    ::L0607::
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    return RET
end

-- the function 19: the mask of the trigger 0x0400
function M.item_inf_f19(bp, sb, ra)
    local F = M.frame(1547)
    local c55, c71
    local ctx = {}
    -- 060B
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(0, 2, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 17, ctx))
    c55 = RET
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_printWindowText(15, 2, RET, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 17, ctx))
    c71 = RET
    ctx = {}
    RET = i16(olol_characterSays(RET, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    -- 0638
    ::L0638::
    ctx = {}
    RET = i16(olol_triggerEventOnMouseButtonClick(0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0641
        end
    -- 063F
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0638
    -- 0641
    ::L0641::
    ctx = {}
    RET = i16(olol_characterSays(-1, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_redrawPlayfield(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(591, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0662
        end
    -- 0656
    ctx = {}
    RET = i16(olol_setGameFlag(591, 1, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(3, 0, 16836, ctx))
    -- 0662
    ::L0662::
    return RET
end

-- the function 20: the mask of the trigger 0x0400
function M.item_inf_f20(bp, sb, ra)
    local F = M.frame(1637)
    local c39, c72, c73, p74
    local ctx = {}
    -- 0665
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l2 = i16(RET)
    if ((((((F.l2) == (-1)) and 1 or 0))) == 0) then
            goto L067B
        end
    -- 0671
    c39 = F.l2
    ctx = {}
    RET = i16(olol_inflictDamage(R[3], 1000, R[1], 1, 2, ctx))
    do
        return RET
    end
    -- 067B
    ::L067B::
    c39 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 15, ctx))
    F.l1 = i16(RET)
    c72 = i16((F.l1) - (1))
    c73 = F.l1
    ctx = {}
    RET = i16(olol_changeItemTypeOrFlag(R[2], 15, i16((F.l1) - (1)), ctx))
    if (((((i16((c73) - (1))) == 0) and 1 or 0)) == 0) then
            goto L068F
        end
    -- 068E
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 068F
    ::L068F::
    p74 = c73
    if ((((((3) < (c73)) and 1 or 0))) == 0) then
            goto L0696
        end
    -- 0694
    F.l1 = i16(3)
    p74 = F.l1
    -- 0696
    ::L0696::
    ctx = {}
    RET = i16(olol_castSpell(i16((-1) - (R[1])), c39, p74, ctx))
    return RET
end

-- the function 21: the mask of the trigger 0x0400
function M.item_inf_f21(bp, sb, ra)
    local c49
    local ctx = {}
    -- 06A0
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (264)) and 1 or 0))) == 0) then
            goto L06BF
        end
    -- 06AC
    ctx = {}
    RET = i16(olol_castSpell(i16((-1) - (R[1])), 12, 0, ctx))
    if ((RET) == 0) then
            goto L06BE
        end
    -- 06B6
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_createHandItem(263, 0, 0, ctx))
    do
        return RET
    end
    -- 06BE
    ::L06BE::
            goto L06E9
    -- 06BF
    ::L06BF::
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 7, 0, ctx))
    R[7] = i16(RET)
    R[7] = i16(i16((R[7]) + (25)))
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 8, 0, ctx))
    if ((((((RET) < (R[7])) and 1 or 0))) == 0) then
            goto L06DB
        end
    -- 06D4
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 8, 0, ctx))
    R[7] = i16(RET)
    -- 06DB
    ::L06DB::
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 7, 0, R[7], ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_createHandItem(264, 0, 0, ctx))
    do
        return RET
    end
    -- 06E9
    ::L06E9::
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 15, 0, ctx))
    c49 = RET
    ctx = {}
    RET = i16(olol_characterSays(16837, RET, 1, ctx))
    if ((RET) == 0) then
            goto L06FF
        end
    -- 06F7
    ctx = {}
    ctx[1] = i16((0) | (4))
    ctx[2] = 16837
    ctx[3] = -1
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    -- 06FF
    ::L06FF::
    return RET
end

-- the function 22: the mask of the trigger 0x0400
function M.item_inf_f22(bp, sb, ra)
    local ctx = {}
    -- 0701
    ctx = {}
    RET = i16(olol_playSoundEffect(193, ctx))
    return RET
end

-- the function 23: the mask of the trigger 0x8000
function M.item_inf_f23(bp, sb, ra)
    local F = M.frame(1799)
    local c24, c42, c43, c44, c52, c54
    local ctx = {}
    -- 0707
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 15, ctx))
    F.l1 = i16(RET)
    if (((((F.l1) == 0) and 1 or 0)) == 0) then
            goto L0718
        end
    -- 0712
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l1 = i16(RET)
    -- 0718
    ::L0718::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c42 = RET
    ctx = {}
    RET = i16(olol_calcInflictableDamagePerItem(-1, R[3], c24, RET, 2, ctx))
    F.l1 = i16(RET)
    c43 = F.l1
    c44 = F.l1
    ctx = {}
    RET = i16(olol_getInflictedDamage(F.l1, ctx))
    F.l1 = i16(RET)
    if ((((((i16((R[3]) & (-32768))) == (0)) and 1 or 0))) == 0) then
            goto L0735
        end
    -- 0732
    c24 = F.l1
    ctx = {}
    RET = i16(olol_paletteFlash(7, ctx))
    -- 0735
    ::L0735::
    c54 = F.l1
    c52 = F.l1
    ctx = {}
    RET = i16(olol_inflictDamage(R[3], F.l1, R[1], 0, i16(shl((1), (7))), ctx))
    return RET
end

-- the function 24: the mask of the trigger 0x0400
function M.item_inf_f24(bp, sb, ra)
    local F = M.frame(1857)
    local c24, c67, c75
    local ctx = {}
    -- 0741
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 15, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (0)) and 1 or 0))) == 0) then
            goto L0753
        end
    -- 074D
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    F.l1 = i16(RET)
    -- 0753
    ::L0753::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l2 = i16(RET)
    c67 = F.l2
    c75 = F.l2
    ctx = {}
    RET = i16(olol_castSpell(i16((-1) - (R[1])), F.l2, c24, ctx))
    if ((RET) == 0) then
            goto L0764
        end
    -- 0763
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 0764
    ::L0764::
    return RET
end

-- the function 29: the mask of the trigger 0x0400
function M.item_inf_f29(bp, sb, ra)
    local F = M.frame(1895)
    local c2, c42
    local ctx = {}
    -- 0767
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l1 = i16(RET)
    c42 = F.l1
    c2 = F.l1
    ctx = {}
    RET = i16(olol_checkMagic(R[1], F.l1, 0, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L077C
        end
    -- 0777
    ctx = {}
    RET = i16(olol_castSpell(R[1], c2, 0, ctx))
    -- 077C
    ::L077C::
    return RET
end

-- the function 25: the mask of the trigger 0x8000
function M.item_inf_f25(bp, sb, ra)
    local F = M.frame(1919)
    local c24, c42, c43, c44, c52, c54
    local ctx = {}
    -- 077F
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 15, ctx))
    F.l1 = i16(RET)
    if (((((F.l1) == 0) and 1 or 0)) == 0) then
            goto L0790
        end
    -- 078A
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l1 = i16(RET)
    -- 0790
    ::L0790::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c42 = RET
    ctx = {}
    RET = i16(olol_calcInflictableDamagePerItem(-1, R[3], c24, RET, 2, ctx))
    F.l1 = i16(RET)
    c43 = F.l1
    c44 = F.l1
    ctx = {}
    RET = i16(olol_getInflictedDamage(F.l1, ctx))
    F.l1 = i16(RET)
    if ((((((i16((R[3]) & (-32768))) == (0)) and 1 or 0))) == 0) then
            goto L07AD
        end
    -- 07AA
    c24 = F.l1
    ctx = {}
    RET = i16(olol_paletteFlash(2, ctx))
    -- 07AD
    ::L07AD::
    c54 = F.l1
    c52 = F.l1
    ctx = {}
    RET = i16(olol_inflictDamage(R[3], F.l1, R[1], 0, i16(shl((1), (7))), ctx))
    return RET
end

-- the function 26: the mask of the trigger 0x8000
function M.item_inf_f26(bp, sb, ra)
    local F = M.frame(1977)
    local c24, c42, c43, c44, c52, c54
    local ctx = {}
    -- 07B9
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 15, ctx))
    F.l1 = i16(RET)
    if (((((F.l1) == 0) and 1 or 0)) == 0) then
            goto L07CA
        end
    -- 07C4
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l1 = i16(RET)
    -- 07CA
    ::L07CA::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c42 = RET
    ctx = {}
    RET = i16(olol_calcInflictableDamagePerItem(-1, R[3], c24, RET, 2, ctx))
    F.l1 = i16(RET)
    c43 = F.l1
    c44 = F.l1
    ctx = {}
    RET = i16(olol_getInflictedDamage(F.l1, ctx))
    F.l1 = i16(RET)
    if ((((((i16((R[3]) & (-32768))) == (0)) and 1 or 0))) == 0) then
            goto L07E7
        end
    -- 07E4
    c24 = F.l1
    ctx = {}
    RET = i16(olol_paletteFlash(5, ctx))
    -- 07E7
    ::L07E7::
    c54 = F.l1
    c52 = F.l1
    ctx = {}
    RET = i16(olol_inflictDamage(R[3], F.l1, R[1], 0, i16(shl((1), (7))), ctx))
    return RET
end

-- the function 27: the mask of the trigger 0x8000
function M.item_inf_f27(bp, sb, ra)
    local F = M.frame(2035)
    local c24, c42, c43, c44, c52, c54
    local ctx = {}
    -- 07F3
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 15, ctx))
    F.l1 = i16(RET)
    if (((((F.l1) == 0) and 1 or 0)) == 0) then
            goto L0804
        end
    -- 07FE
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 11, ctx))
    F.l1 = i16(RET)
    -- 0804
    ::L0804::
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 12, ctx))
    c42 = RET
    ctx = {}
    RET = i16(olol_calcInflictableDamagePerItem(-1, R[3], c24, RET, 2, ctx))
    F.l1 = i16(RET)
    c43 = F.l1
    c44 = F.l1
    ctx = {}
    RET = i16(olol_getInflictedDamage(F.l1, ctx))
    F.l1 = i16(RET)
    if ((((((i16((R[3]) & (-32768))) == (0)) and 1 or 0))) == 0) then
            goto L0821
        end
    -- 081E
    c24 = F.l1
    ctx = {}
    RET = i16(olol_paletteFlash(4, ctx))
    -- 0821
    ::L0821::
    c54 = F.l1
    c52 = F.l1
    ctx = {}
    RET = i16(olol_inflictDamage(R[3], F.l1, R[1], 0, i16((1) | (i16(shl((1), (7))))), ctx))
    return RET
end

-- the function 28: the mask of the trigger 0x0400
function M.item_inf_f28(bp, sb, ra)
    local ctx = {}
    -- 082F
    ctx = {}
    RET = i16(olol_castSpell(i16((-1) - (R[1])), 4, 0, ctx))
    return RET
end

-- the function 30: the mask of the trigger 0x0400
function M.item_inf_f30(bp, sb, ra)
    local F = M.frame(2104)
    local c1, c2
    local ctx = {}
    -- 0838
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 8, 0, ctx))
    F.l1 = i16(RET)
    c1 = F.l1
    c2 = F.l1
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 7, 0, ctx))
    if ((((((c1) ~= (RET)) and 1 or 0))) == 0) then
            goto L0855
        end
    -- 084A
    ctx = {}
    RET = i16(olol_playSoundEffect(106, ctx))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 7, 0, c2, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
            goto L085B
    -- 0855
    ::L0855::
    ctx = {}
    ctx[1] = 2
    ctx[2] = 16971
    ctx[3] = -1
    ctx[4] = c2
    ctx[5] = sb
    ctx[6] = ra
    RET = i16(olol_printMessage(ctx))
    -- 085B
    ::L085B::
    return RET
end

-- the function 31: the mask of the trigger 0x0580
function M.item_inf_f31(bp, sb, ra)
    local F = M.frame(2142)
    local c1, c24, c30, c43, c59, c62, c76, c77, p78, p79, p80
    local ctx = {}
    -- 085E
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    F.l1 = i16(RET)
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L094A
        end
    -- 086B
    p78 = (F.l3 or 0)
    if ((((((F.l1) == (280)) and 1 or 0))) == 0) then
            goto L0948
        end
    -- 0871
    c24 = F.l1
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c59 = RET
    ctx = {}
    RET = i16(olol_calcNewBlockPosition(RET, c1, ctx))
    F.l3 = i16(RET)
    c62 = F.l3
    c76 = F.l3
    ctx = {}
    RET = i16(olol_findAssignedMonster(F.l3, -1, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) ~= (-1)) and 1 or 0))) == 0) then
            goto L093F
        end
    -- 0887
    ctx = {}
    RET = i16(olol_getMonsterStat(R[7], 8, ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0922
        end
    -- 0890
    ctx = {}
    RET = i16(olol_setGameFlag(578, 1, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(1, 231, ctx))
    ctx = {}
    RET = i16(olol_paletteFlash(5, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(R[7], ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(2, 1, 3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 100, 100, 50, 200, 200, 200, 175, 0, 5, 0, 0, 0, 0, 0, 0, 50, 25, 25, 25, 10, 10, 10, 50, 100, 600, i16((i16((i16((128) | (16384))) | (16))) | (0)), 1, 1000, -1, 3, 1, i16((12) | (-32768)), 4, 0, 0, 0, 0, 216, 217, 240, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(3, 217, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(4, 216, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(5, 240, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c77 = i16((RET) ~ (2))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = c76
    RET = i16(olol_initMonster(c76, 128, 128, i16((RET) ~ (2)), 2, i16(shl((1), (5))), 7, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(231, ctx))
    ctx = {}
    RET = i16(olol_crossFadeScene(ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(573, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(574, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(575, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(589, 1, ctx))
            goto L093E
    -- 0922
    ::L0922::
    ctx = {}
    RET = i16(olol_getMonsterStat(R[7], 8, ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L0935
        end
    -- 092B
    ctx = {}
    RET = i16(olol_paletteFlash(5, ctx))
    ctx = {}
    ctx[1] = c76
    RET = i16(olol_playCharacterScriptChat(3, 0, 17101, ctx))
            goto L093E
    -- 0935
    ::L0935::
    ctx = {}
    RET = i16(olol_paletteFlash(5, ctx))
    ctx = {}
    ctx[1] = c76
    RET = i16(olol_playCharacterScriptChat(1, 0, 17099, ctx))
    -- 093E
    ::L093E::
    p78 = c76
            goto L0948
    -- 093F
    ::L093F::
    ctx = {}
    RET = i16(olol_paletteFlash(5, ctx))
    ctx = {}
    ctx[1] = c76
    RET = i16(olol_playCharacterScriptChat(1, 0, 17099, ctx))
    p78 = c76
    -- 0948
    ::L0948::
    do
        return RET
    end
    -- 094A
    ::L094A::
    if ((((((F.l1) == (219)) and 1 or 0))) == 0) then
            goto L0953
        end
    -- 0950
    F.l1 = i16(1)
    p79 = F.l1
            goto L0955
    -- 0953
    ::L0953::
    F.l1 = i16(0)
    p79 = F.l1
    -- 0955
    ::L0955::
    if ((((((((((p79) == (220)) and 1 or 0))) ~= 0) or ((((((p79) == (281)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0963
        end
    -- 0960
    F.l2 = i16(5)
    p80 = F.l2
            goto L0965
    -- 0963
    ::L0963::
    F.l2 = i16(0)
    p80 = F.l2
    -- 0965
    ::L0965::
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0986
        end
    -- 096B
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 14, 1, ctx))
    c30 = i16((RET) + (p79))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 14, 1, i16((RET) + (p79)), ctx))
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 9, 0, ctx))
    c43 = i16((RET) + (p80))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 9, 0, i16((RET) + (p80)), ctx))
            goto L09A0
    -- 0986
    ::L0986::
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 14, 1, ctx))
    c30 = i16((RET) - (p79))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 14, 1, i16((RET) - (p79)), ctx))
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 9, 0, ctx))
    c43 = i16((RET) - (p80))
    ctx = {}
    RET = i16(olol_setCharacterStat(R[1], 9, 0, i16((RET) - (p80)), ctx))
    -- 09A0
    ::L09A0::
    return RET
end

-- the function 32: the mask of the trigger 0x0400
function M.item_inf_f32(bp, sb, ra)
    local c81
    local ctx = {}
    -- 09A3
    ctx = {}
    RET = i16(olol_playSoundEffect(106, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_createHandItem(211, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 15, 0, ctx))
    c81 = RET
    ctx = {}
    RET = i16(olol_characterSays(16976, RET, 1, ctx))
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
    { name = "item_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "item_inf_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "item_inf_f1", kind = "function", index = 1, formals = 0, frame = 3 },
    { name = "item_inf_f3", kind = "function", index = 3, formals = 0, frame = 3 },
    { name = "item_inf_f2", kind = "function", index = 2, formals = 0, frame = 3 },
    { name = "item_inf_f6", kind = "function", index = 6, formals = 0, frame = 3 },
    { name = "item_inf_f4", kind = "function", index = 4, formals = 0, frame = 3 },
    { name = "item_inf_f5", kind = "function", index = 5, formals = 0, frame = 3 },
    { name = "item_inf_f8", kind = "function", index = 8, formals = 0, frame = 3 },
    { name = "item_inf_f9", kind = "function", index = 9, formals = 0, frame = 3 },
    { name = "item_inf_f10", kind = "function", index = 10, formals = 0, frame = 3 },
    { name = "item_inf_f11", kind = "function", index = 11, formals = 0, frame = 3 },
    { name = "item_inf_f12", kind = "function", index = 12, formals = 0, frame = 3 },
    { name = "item_inf_f13", kind = "function", index = 13, formals = 0, frame = 3 },
    { name = "item_inf_f14", kind = "function", index = 14, formals = 0, frame = 3 },
    { name = "item_inf_f15", kind = "function", index = 15, formals = 0, frame = 3 },
    { name = "item_inf_f17", kind = "function", index = 17, formals = 0, frame = 3 },
    { name = "item_inf_f18", kind = "function", index = 18, formals = 0, frame = 3 },
    { name = "item_inf_f19", kind = "function", index = 19, formals = 0, frame = 3 },
    { name = "item_inf_f20", kind = "function", index = 20, formals = 0, frame = 3 },
    { name = "item_inf_f21", kind = "function", index = 21, formals = 0, frame = 3 },
    { name = "item_inf_f22", kind = "function", index = 22, formals = 0, frame = 3 },
    { name = "item_inf_f23", kind = "function", index = 23, formals = 0, frame = 3 },
    { name = "item_inf_f24", kind = "function", index = 24, formals = 0, frame = 3 },
    { name = "item_inf_f29", kind = "function", index = 29, formals = 0, frame = 3 },
    { name = "item_inf_f25", kind = "function", index = 25, formals = 0, frame = 3 },
    { name = "item_inf_f26", kind = "function", index = 26, formals = 0, frame = 3 },
    { name = "item_inf_f27", kind = "function", index = 27, formals = 0, frame = 3 },
    { name = "item_inf_f28", kind = "function", index = 28, formals = 0, frame = 3 },
    { name = "item_inf_f30", kind = "function", index = 30, formals = 0, frame = 3 },
    { name = "item_inf_f31", kind = "function", index = 31, formals = 0, frame = 3 },
    { name = "item_inf_f32", kind = "function", index = 32, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "SCROLL.CPS",
    "LION1",
    "HAG.SHP",
    "SWING",
    "ORCLDR1",
    "BLUDCURL",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 34176,
    [1] = 33152,
    [3] = 1024,
    [2] = 32768,
    [6] = 1024,
    [4] = 1024,
    [5] = 32768,
    [8] = 1024,
    [9] = 1024,
    [10] = 1024,
    [11] = 1024,
    [12] = 1024,
    [13] = 1024,
    [14] = 1024,
    [15] = 1024,
    [17] = 1024,
    [18] = 1024,
    [19] = 1024,
    [20] = 1024,
    [21] = 1024,
    [22] = 1024,
    [23] = 32768,
    [24] = 1024,
    [29] = 1024,
    [25] = 32768,
    [26] = 32768,
    [27] = 32768,
    [28] = 1024,
    [30] = 1024,
    [31] = 1408,
    [32] = 1024,
}

return M
