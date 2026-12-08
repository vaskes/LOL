-- Lands of Lore: the script LEVEL12.INF (the pack L12.PAK)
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
function M.level12_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    return RET
end

-- the subroutine at 0024
function M.level12_inf_sub_0024(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 0024
    ctx = {}
    RET = i16(olol_testGameFlag(a1, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L004E
        end
    -- 002B
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L004D
        end
    -- 0031
    ctx = {}
    RET = i16(olol_setGameFlag(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((a2) >= (RET)) and 1 or 0))) == 0) then
            goto L0048
        end
    -- 003F
    ctx = {}
    RET = i16(olol_createHandItem(a3, 0, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0048
    ::L0048::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 61, ctx))
    -- 004D
    ::L004D::
            goto L0053
    -- 004E
    ::L004E::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 61, ctx))
    -- 0053
    ::L0053::
    RET = i16(0)
    return RET
end

-- the subroutine at 0057
function M.level12_inf_sub_0057(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(87)
    local c1, p2, p3, p4, p5, p6
    local ctx = {}
    -- 0057
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(226, 86, 254, 117, ctx))
    p6 = (F.l1 or 0)
    if ((RET) == 0) then
            goto L00E7
        end
    -- 0063
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) == (38)) and 1 or 0))) ~= 0) or ((((((F.l1) == (40)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0097
        end
    -- 0072
    c1 = F.l1
    ctx = {}
    RET = i16(olol_testGameFlag(a3, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0097
        end
    -- 007A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0097
        end
    -- 0080
    ctx = {}
    RET = i16(olol_setGameFlag(a3, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((a4) >= (RET)) and 1 or 0))) == 0) then
            goto L0097
        end
    -- 008E
    ctx = {}
    RET = i16(olol_createHandItem(a5, 0, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0097
    ::L0097::
    p2 = (F.l2 or 0)
    if ((((((F.l1) == (38)) and 1 or 0))) == 0) then
            goto L009E
        end
    -- 009C
    F.l2 = i16(37)
    p2 = F.l2
    -- 009E
    ::L009E::
    p3 = p2
    if ((((((F.l1) == (40)) and 1 or 0))) == 0) then
            goto L00A5
        end
    -- 00A3
    F.l2 = i16(39)
    p3 = F.l2
    -- 00A5
    ::L00A5::
    p4 = p3
    if ((((((F.l1) == (37)) and 1 or 0))) == 0) then
            goto L00AC
        end
    -- 00AA
    F.l2 = i16(38)
    p4 = F.l2
    -- 00AC
    ::L00AC::
    p5 = p4
    if ((((((F.l1) == (39)) and 1 or 0))) == 0) then
            goto L00B3
        end
    -- 00B1
    F.l2 = i16(40)
    p5 = F.l2
    -- 00B3
    ::L00B3::
    c1 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(29, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, p5, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(a3, ctx))
    p6 = c1
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L00E7
        end
    -- 00C3
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    p6 = c1
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L00E7
        end
    -- 00C9
    p6 = c1
    if ((((((((((c1) == (37)) and 1 or 0))) ~= 0) or ((((((c1) == (39)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00E7
        end
    -- 00D2
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) >= (RET)) and 1 or 0))) == 0) then
            goto L00E2
        end
    -- 00DC
    ctx = {}
    ctx[1] = p5
    RET = i16(olol_playCharacterScriptChat(0, 0, 68, ctx))
    p6 = c1
            goto L00E7
    -- 00E2
    ::L00E2::
    ctx = {}
    ctx[1] = p5
    RET = i16(olol_playCharacterScriptChat(0, 0, 69, ctx))
    p6 = c1
    -- 00E7
    ::L00E7::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L010D
        end
    -- 00ED
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(141, 64, 259, 84, ctx))
    if ((RET) == 0) then
            goto L010D
        end
    -- 00F8
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) >= (RET)) and 1 or 0))) == 0) then
            goto L0108
        end
    -- 0102
    ctx = {}
    ctx[1] = (F.l2 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 0, 67, ctx))
            goto L010D
    -- 0108
    ::L0108::
    ctx = {}
    ctx[1] = (F.l2 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 0, 68, ctx))
    -- 010D
    ::L010D::
    RET = i16(0)
    return RET
end

-- the subroutine at 0113
function M.level12_inf_sub_0113(a1, a2, a3, a4, a5, a6, a7, bp, sb, ra)
    local F = M.frame(275)
    local c7, p8
    local ctx = {}
    -- 0113
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(i16((RET) - (65)))
    c7 = F.l1
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(184, 70, 215, 92, ctx))
    if ((((((RET) ~= 0) and ((((((a3) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L015C
        end
    -- 012B
    if ((((((i16((c7) & (2))) ~= (0)) and 1 or 0))) == 0) then
            goto L0157
        end
    -- 0132
    ctx = {}
    RET = i16(olol_testGameFlag(a4, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0157
        end
    -- 013A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0157
        end
    -- 0140
    ctx = {}
    RET = i16(olol_setGameFlag(a4, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((a5) >= (RET)) and 1 or 0))) == 0) then
            goto L0157
        end
    -- 014E
    ctx = {}
    RET = i16(olol_createHandItem(a6, a7, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0157
    ::L0157::
    F.l1 = i16(i16((c7) ~ (2)))
    p8 = F.l1
            goto L01A0
    -- 015C
    ::L015C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(184, 93, 215, 118, ctx))
    if ((((((RET) ~= 0) and ((((((a3) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L019C
        end
    -- 016B
    if ((((((i16((c7) & (1))) ~= (0)) and 1 or 0))) == 0) then
            goto L0197
        end
    -- 0172
    ctx = {}
    RET = i16(olol_testGameFlag(a4, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0197
        end
    -- 017A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0197
        end
    -- 0180
    ctx = {}
    RET = i16(olol_setGameFlag(a4, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((a5) >= (RET)) and 1 or 0))) == 0) then
            goto L0197
        end
    -- 018E
    ctx = {}
    RET = i16(olol_createHandItem(a6, a7, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0197
    ::L0197::
    F.l1 = i16(i16((c7) ~ (1)))
    p8 = F.l1
            goto L01A0
    -- 019C
    ::L019C::
    RET = i16(0)
    do
        return RET
    end
    -- 01A0
    ::L01A0::
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, i16((65) + (p8)), ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(a4, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L01EF
        end
    -- 01B2
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L01EF
        end
    -- 01B8
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(184, 93, 215, 118, ctx))
    if ((((((RET) ~= 0) and ((((((a3) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L01D4
        end
    -- 01C7
    if ((((((i16((p8) & (1))) ~= (0)) and 1 or 0))) == 0) then
            goto L01D3
        end
    -- 01CE
    ctx = {}
    ctx[1] = p8
    RET = i16(olol_playCharacterScriptChat(0, 0, 69, ctx))
    -- 01D3
    ::L01D3::
            goto L01EF
    -- 01D4
    ::L01D4::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(184, 70, 215, 92, ctx))
    if ((((((RET) ~= 0) and ((((((a3) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L01EF
        end
    -- 01E3
    if ((((((i16((p8) & (2))) ~= (0)) and 1 or 0))) == 0) then
            goto L01EF
        end
    -- 01EA
    ctx = {}
    ctx[1] = p8
    RET = i16(olol_playCharacterScriptChat(0, 0, 69, ctx))
    -- 01EF
    ::L01EF::
    RET = i16(0)
    return RET
end

-- the subroutine at 01F5
function M.level12_inf_sub_01F5(a1, a2, a3, bp, sb, ra)
    local F = M.frame(501)
    local p9
    local ctx = {}
    -- 01F5
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0203
        end
    -- 01FD
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 52, -1, -1, ctx))
    -- 0203
    ::L0203::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L020E
        end
    -- 0208
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 53, -1, -1, ctx))
    -- 020E
    ::L020E::
    if ((((((a1) == (4)) and 1 or 0))) == 0) then
            goto L0219
        end
    -- 0213
    ctx = {}
    RET = i16(olol_setupDialogueButtons(3, 25, 26, 27, ctx))
    -- 0219
    ::L0219::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L0221
        end
    -- 021E
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 0221
    ::L0221::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0236
        end
    -- 0226
    ::L0226::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0233
        end
    -- 022B
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L0232
        end
    -- 0231
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0232
    ::L0232::
            goto L0226
    -- 0233
    ::L0233::
    F.l1 = i16(R[7])
    p9 = F.l1
            goto L0248
    -- 0236
    ::L0236::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0242
        end
    -- 023F
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 0242
    ::L0242::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p9 = F.l1
    -- 0248
    ::L0248::
    if ((a3) == 0) then
            goto L024C
        end
    -- 024B
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 024C
    ::L024C::
    RET = i16(p9)
    return RET
end

-- the subroutine at 0252
function M.level12_inf_sub_0252(a1, a2, a3, a4, a5, bp, sb, ra)
    local v10
    local ctx = {}
    -- 0252
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L025F
        end
    -- 025A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 025F
    ::L025F::
    v10 = M.level12_inf_sub_01F5(a1, a2, a3, (bp - 5), bp, 612)
    -- 0264
    RET = i16(v10)
    return RET
end

-- the subroutine at 0269
function M.level12_inf_sub_0269(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(617)
    local c12, v11
    local ctx = {}
    -- 0269
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v11 = M.level12_inf_sub_0252(a4, a1, a5, a3, 0, (bp - 8), bp, 630)
    -- 0276
    F.l1 = i16(v11)
    c12 = F.l1
    ctx = {}
    RET = i16(olol_stopTimScript(a1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c12)
    return RET
end

-- the subroutine at 0285
function M.level12_inf_sub_0285(a1, a2, a3, bp, sb, ra)
    local v13
    local ctx = {}
    -- 0285
    v13 = M.level12_inf_sub_0269(0, a1, a2, a3, 0, (bp - 7), bp, 652)
    -- 028C
    RET = i16(v13)
    return RET
end

-- the subroutine at 0291
function M.level12_inf_sub_0291(a1, a2, a3, bp, sb, ra)
    local v14
    local ctx = {}
    -- 0291
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v14 = M.level12_inf_sub_01F5(a3, -1, 1, (bp - 5), bp, 667)
    -- 029B
    RET = i16(v14)
    return RET
end

-- the subroutine at 02A0
function M.level12_inf_sub_02A0(bp, sb, ra)
    local ctx = {}
    -- 02A0
    ctx = {}
    RET = i16(olol_testGameFlag(149, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L02B7
        end
    -- 02A9
    ctx = {}
    RET = i16(olol_copyRegion(176, 0, 112, 76, 33, 29, 2, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 02B7
    ::L02B7::
    RET = i16(0)
    return RET
end

-- the subroutine at 02BB
function M.level12_inf_sub_02BB(bp, sb, ra)
    local ctx = {}
    -- 02BB
    ctx = {}
    RET = i16(olol_testGameFlag(150, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L02D4
        end
    -- 02C4
    ctx = {}
    RET = i16(olol_copyRegion(176, 29, i16((112) + (106)), 77, 37, 20, 2, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 02D4
    ::L02D4::
    RET = i16(0)
    return RET
end

-- the subroutine at 02D8
function M.level12_inf_sub_02D8(bp, sb, ra)
    local ctx = {}
    -- 02D8
    ctx = {}
    RET = i16(olol_testGameFlag(205, ctx))
    if ((RET) == 0) then
            goto L02EF
        end
    -- 02DF
    ctx = {}
    RET = i16(olol_copyRegion(176, 49, i16((112) + (47)), 20, 96, 74, 2, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 02EF
    ::L02EF::
    RET = i16(0)
    return RET
end

-- the subroutine at 02F3
function M.level12_inf_sub_02F3(bp, sb, ra)
    local ctx = {}
    -- 02F3
    ctx = {}
    RET = i16(olol_testGameFlag(206, ctx))
    if ((RET) == 0) then
            goto L030A
        end
    -- 02FA
    ctx = {}
    RET = i16(olol_copyRegion(176, 123, i16((112) + (46)), 23, 96, 73, 2, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 030A
    ::L030A::
    RET = i16(0)
    return RET
end

-- the subroutine at 030E
function M.level12_inf_sub_030E(bp, sb, ra)
    local v15
    local ctx = {}
    -- 030E
    ctx = {}
    RET = i16(olol_testGameFlag(149, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L033D
        end
    -- 0317
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (0)), 76, i16((i16((112) + (0))) + (i16((33) - (1)))), i16((76) + (i16((29) - (1)))), ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L033D
        end
    -- 032E
    ctx = {}
    RET = i16(olol_setGameFlag(149, 1, ctx))
    v15 = M.level12_inf_sub_02A0((bp - 2), bp, 821)
    -- 0335
    ctx = {}
    RET = i16(olol_createHandItem(28, 0, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 033D
    ::L033D::
    RET = i16(0)
    return RET
end

-- the subroutine at 0341
function M.level12_inf_sub_0341(bp, sb, ra)
    local v16
    local ctx = {}
    -- 0341
    ctx = {}
    RET = i16(olol_testGameFlag(150, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0371
        end
    -- 034A
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (106)), 77, i16((i16((112) + (106))) + (i16((37) - (1)))), i16((77) + (i16((20) - (1)))), ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0371
        end
    -- 0361
    ctx = {}
    RET = i16(olol_setGameFlag(150, 1, ctx))
    v16 = M.level12_inf_sub_02BB((bp - 2), bp, 872)
    -- 0368
    ctx = {}
    RET = i16(olol_createHandItem(140, 0, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0371
    ::L0371::
    RET = i16(0)
    return RET
end

-- the subroutine at 0375
function M.level12_inf_sub_0375(bp, sb, ra)
    local F = M.frame(885)
    local c17, c18, p21, v19, v20, v22, v23
    local ctx = {}
    -- 0375
    ctx = {}
    RET = i16(olol_loadSoundFile(318, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setSequenceButtons(112, 0, i16((288) - (112)), i16((120) - (0)), 1, ctx))
    ctx = {}
    RET = i16(olol_disableControls(1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(8, 0, ctx))
    F.l2 = i16(RET)
    c17 = i16((F.l2) | (1))
    c18 = F.l2
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, i16((F.l2) | (1)), ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(318, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    v19 = M.level12_inf_sub_02D8((bp - 4), bp, 951)
    -- 03B7
    if ((v19) == 0) then
            goto L03BD
        end
    -- 03BA
    F.l1 = i16(0)
    p21 = F.l1
            goto L03DA
    -- 03BD
    ::L03BD::
    v20 = M.level12_inf_sub_02F3((bp - 4), bp, 959)
    -- 03BF
    if ((v20) == 0) then
            goto L03C5
        end
    -- 03C2
    F.l1 = i16(0)
    p21 = F.l1
            goto L03DA
    -- 03C5
    ::L03C5::
    ctx = {}
    RET = i16(olol_testGameFlag(148, ctx))
    if ((RET) == 0) then
            goto L03D8
        end
    -- 03CC
    ctx = {}
    RET = i16(olol_copyRegion(72, 120, i16((112) + (32)), 14, 105, 75, 2, 0, ctx))
    -- 03D8
    ::L03D8::
    F.l1 = i16(1)
    p21 = F.l1
    -- 03DA
    ::L03DA::
    v22 = M.level12_inf_sub_02A0((bp - 4), bp, 988)
    -- 03DC
    v23 = M.level12_inf_sub_02BB((bp - 4), bp, 990)
    -- 03DE
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    RET = i16(p21)
    return RET
end

-- the subroutine at 03E6
function M.level12_inf_sub_03E6(bp, sb, ra)
    local F = M.frame(998)
    local c24, c25
    local ctx = {}
    -- 03E6
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_enableControls(ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setDefaultButtonState(ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(148, 1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 80, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 3, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(8, 0, ctx))
    F.l1 = i16(RET)
    c24 = i16((F.l1) & (-2))
    c25 = F.l1
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, i16((F.l1) & (-2)), ctx))
    ctx = {}
    ctx[1] = c25
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(288, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(1, ctx))
    return RET
end

-- the subroutine at 041B
function M.level12_inf_sub_041B(bp, sb, ra)
    local ctx = {}
    -- 041B
    ctx = {}
    RET = i16(olol_testGameFlag(208, ctx))
    if ((RET) == 0) then
            goto L0444
        end
    -- 0422
    ctx = {}
    RET = i16(olol_playSoundEffect(29, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(210, ctx))
    if ((RET) == 0) then
            goto L0444
        end
    -- 042C
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(209, ctx))
    if ((RET) == 0) then
            goto L0440
        end
    -- 0437
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
            goto L0444
    -- 0440
    ::L0440::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    -- 0444
    ::L0444::
    return RET
end

-- the subroutine at 0445
function M.level12_inf_sub_0445(bp, sb, ra)
    local ctx = {}
    -- 0445
    ctx = {}
    RET = i16(olol_testGameFlag(208, ctx))
    if ((RET) == 0) then
            goto L046D
        end
    -- 044C
    ctx = {}
    RET = i16(olol_testGameFlag(210, ctx))
    if ((RET) == 0) then
            goto L046D
        end
    -- 0453
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(3, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(3, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(209, ctx))
    if ((RET) == 0) then
            goto L046A
        end
    -- 0463
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(4, ctx))
            goto L046D
    -- 046A
    ::L046A::
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    -- 046D
    ::L046D::
    return RET
end

-- the subroutine at 046E
function M.level12_inf_sub_046E(a1, a2, a3, bp, sb, ra)
    local v26, v27
    local ctx = {}
    -- 046E
    if ((a3) == 0) then
            goto L0473
        end
    -- 0471
    v26 = M.level12_inf_sub_0445((bp - 2), bp, 1139)
    -- 0473
    ::L0473::
    ctx = {}
    RET = i16(olol_setGameFlag(a1, a2, ctx))
    if ((a3) == 0) then
            goto L047C
        end
    -- 047A
    v27 = M.level12_inf_sub_041B((bp - 2), bp, 1148)
    -- 047C
    ::L047C::
    return RET
end

-- the subroutine at 047D
function M.level12_inf_sub_047D(a1, a2, bp, sb, ra)
    local v28
    local ctx = {}
    -- 047D
    if ((a1) == 0) then
            goto L048E
        end
    -- 0480
    ctx = {}
    RET = i16(olol_copyRegion(181, 3, i16((112) + (69)), 59, 24, 16, 2, 0, ctx))
            goto L049B
    -- 048E
    ::L048E::
    ctx = {}
    RET = i16(olol_copyRegion(181, 27, i16((112) + (69)), 59, 24, 16, 2, 0, ctx))
    -- 049B
    ::L049B::
    v28 = M.level12_inf_sub_046E(209, a1, a2, (bp - 5), bp, 1185)
    -- 04A1
    return RET
end

-- the subroutine at 04A3
function M.level12_inf_sub_04A3(a1, a2, bp, sb, ra)
    local v29, v30
    local ctx = {}
    -- 04A3
    if ((a1) == 0) then
            goto L04F3
        end
    -- 04A6
    ctx = {}
    RET = i16(olol_testGameFlag(207, ctx))
    if ((RET) == 0) then
            goto L04B8
        end
    -- 04AD
    if ((a2) == 0) then
            goto L04B5
        end
    -- 04B0
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 7, ctx))
    -- 04B5
    ::L04B5::
    a1 = i16(0)
            goto L04F2
    -- 04B8
    ::L04B8::
    ctx = {}
    RET = i16(olol_copyRegion(208, 32, i16((112) + (32)), 24, 24, 24, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(210, ctx))
    if ((RET) == 0) then
            goto L04EA
        end
    -- 04CC
    ctx = {}
    RET = i16(olol_testGameFlag(209, ctx))
    if ((RET) == 0) then
            goto L04E1
        end
    -- 04D3
    if ((a2) == 0) then
            goto L04E0
        end
    -- 04D6
    ctx = {}
    RET = i16(olol_setGameFlag(211, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 10, ctx))
    -- 04E0
    ::L04E0::
            goto L04E9
    -- 04E1
    ::L04E1::
    if ((a2) == 0) then
            goto L04E9
        end
    -- 04E4
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 9, ctx))
    -- 04E9
    ::L04E9::
            goto L04F2
    -- 04EA
    ::L04EA::
    if ((a2) == 0) then
            goto L04F2
        end
    -- 04ED
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 8, ctx))
    -- 04F2
    ::L04F2::
            goto L0507
    -- 04F3
    ::L04F3::
    ctx = {}
    RET = i16(olol_copyRegion(208, 0, i16((112) + (32)), 24, 24, 24, 2, 0, ctx))
    v29 = M.level12_inf_sub_046E(211, 0, a2, (bp - 5), bp, 1286)
    -- 0506
    -- 0507
    ::L0507::
    v30 = M.level12_inf_sub_046E(208, a1, a2, (bp - 5), bp, 1293)
    -- 050D
    RET = i16(a1)
    return RET
end

-- the subroutine at 0512
function M.level12_inf_sub_0512(a1, a2, bp, sb, ra)
    local v31
    local ctx = {}
    -- 0512
    if ((a1) == 0) then
            goto L0536
        end
    -- 0515
    if ((a2) == 0) then
            goto L052C
        end
    -- 0518
    ctx = {}
    RET = i16(olol_testGameFlag(208, ctx))
    if ((RET) == 0) then
            goto L0527
        end
    -- 051F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 12, ctx))
    a1 = i16(0)
            goto L052C
    -- 0527
    ::L0527::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 13, ctx))
    -- 052C
    ::L052C::
    if ((a1) == 0) then
            goto L0535
        end
    -- 052F
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 4, 4, ctx))
    -- 0535
    ::L0535::
            goto L053C
    -- 0536
    ::L0536::
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 4, 1, 4, ctx))
    -- 053C
    ::L053C::
    v31 = M.level12_inf_sub_046E(207, a1, a2, (bp - 5), bp, 1346)
    -- 0542
    RET = i16(a1)
    return RET
end

-- the subroutine at 0547
function M.level12_inf_sub_0547(bp, sb, ra)
    local F = M.frame(1351)
    local c17, c32, c33, c35, v34, v36, v37, v38
    local ctx = {}
    -- 0547
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setSequenceButtons(112, 0, i16((288) - (112)), i16((120) - (0)), i16((1) | (2)), ctx))
    ctx = {}
    RET = i16(olol_disableControls(i16((1) | (2)), ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(8, 0, ctx))
    F.l1 = i16(RET)
    c17 = i16((F.l1) | (1))
    c32 = F.l1
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, i16((F.l1) | (1)), ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 2, 1, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(2, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(3, 1, i16((112) + (32)), i16((0) + (64)), 8, i16((i16((16) | (8))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(4, 2, i16((112) + (64)), i16((0) + (40)), 10, i16((i16((16) | (8))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 2, 0, 0, 2, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(5, 3, i16((112) + (40)), i16((0) + (64)), 8, i16((i16((16) | (8))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 2, 5, 0, 1, 2, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 1, 4, 2, 0, 0, 2, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(6, 4, i16((112) + (80)), i16((0) + (8)), 10, i16((i16((16) | (8))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 0, 1, 2, 0, 0, 2, 1, 144, 2, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(7, 0, i16((112) + (72)), i16((0) + (40)), 9, i16((i16((16) | (8))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 2, 0, 0, 2, 1, 143, 2, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(207, ctx))
    c33 = RET
    v34 = M.level12_inf_sub_0512(c33, 0, (bp - 5), bp, 1567)
    -- 061F
    ctx = {}
    RET = i16(olol_testGameFlag(208, ctx))
    c35 = RET
    v36 = M.level12_inf_sub_04A3(c35, 0, (bp - 5), bp, 1576)
    -- 0628
    ctx = {}
    RET = i16(olol_testGameFlag(209, ctx))
    c35 = RET
    v37 = M.level12_inf_sub_047D(c35, 0, (bp - 5), bp, 1585)
    -- 0631
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v38 = M.level12_inf_sub_041B((bp - 3), bp, 1589)
    -- 0635
    return RET
end

-- the subroutine at 0637
function M.level12_inf_sub_0637(bp, sb, ra)
    local F = M.frame(1591)
    local c40, c41, v39
    local ctx = {}
    -- 0637
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    v39 = M.level12_inf_sub_0445((bp - 3), bp, 1595)
    -- 063B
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
    RET = i16(olol_enableControls(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setDefaultButtonState(ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(8, 0, ctx))
    F.l1 = i16(RET)
    c40 = i16((F.l1) & (-2))
    c41 = F.l1
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, i16((F.l1) & (-2)), ctx))
    ctx = {}
    RET = i16(olol_redrawPlayfield(ctx))
    return RET
end

-- the subroutine at 0668
function M.level12_inf_sub_0668(a1, a2, a3, a4, a5, bp, sb, ra)
    local c42, c43
    local ctx = {}
    -- 0668
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0677
        end
    -- 066E
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0677
    ::L0677::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0696
        end
    -- 0681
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
            goto L06DE
    -- 0696
    ::L0696::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L06D9
        end
    -- 069B
    ctx = {}
    RET = i16(olol_testGameFlag(149, ctx))
    c42 = RET
    ctx = {}
    RET = i16(olol_testGameFlag(150, ctx))
    c43 = ((((c42) ~= 0) and ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(205, ctx))
    if ((((((c43) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L06BA
        end
    -- 06B0
    ctx = {}
    RET = i16(olol_setWallType(112, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(206, 1, ctx))
    -- 06BA
    ::L06BA::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    if ((((((a4) ~= (12)) and 1 or 0))) == 0) then
            goto L06CE
        end
    -- 06C8
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L06D8
    -- 06CE
    ::L06CE::
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a5, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_redrawPlayfield(ctx))
    -- 06D8
    ::L06D8::
            goto L06DE
    -- 06D9
    ::L06D9::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 06DE
    ::L06DE::
    return RET
end

-- the subroutine at 06DF
function M.level12_inf_sub_06DF(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(1759)
    local c42, c44, c7
    local ctx = {}
    -- 06DF
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L06EC
        end
    -- 06E8
    RET = i16(0)
    do
        return RET
    end
    -- 06EC
    ::L06EC::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c7 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L07E9
        end
    -- 06F8
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c7) == (56)) and 1 or 0))) ~= 0) or ((((((c7) == (59)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L07A2
        end
    -- 070A
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L0756
        end
    -- 0710
    if ((a4) == 0) then
            goto L0749
        end
    -- 0713
    c44 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0735
        end
    -- 071C
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c7) == (56)) and 1 or 0))) == 0) then
            goto L072A
        end
    -- 0724
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 57, ctx))
            goto L072F
    -- 072A
    ::L072A::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    -- 072F
    ::L072F::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0744
    -- 0735
    ::L0735::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c44
    ctx[5] = c7
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0744
    ::L0744::
    RET = i16(0)
    do
        return RET
    end
    -- 0749
    ::L0749::
    c44 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c44
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0756
    ::L0756::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L0778
        end
    -- 075B
    c44 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c7) == (56)) and 1 or 0))) == 0) then
            goto L076A
        end
    -- 0764
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 57, ctx))
            goto L076F
    -- 076A
    ::L076A::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    -- 076F
    ::L076F::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0778
    ::L0778::
    c44 = F.l2
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((c7) == (56)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L078E
        end
    -- 0784
    ctx = {}
    ctx[1] = c44
    RET = i16(olol_playCharacterScriptChat(1, 0, 54, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0793
    -- 078E
    ::L078E::
    ctx = {}
    ctx[1] = c44
    RET = i16(olol_playCharacterScriptChat(1, 0, 55, ctx))
    -- 0793
    ::L0793::
    if ((((((0) < (c44)) and 1 or 0))) == 0) then
            goto L079D
        end
    -- 0798
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 079D
    ::L079D::
    RET = i16(0)
    do
        return RET
    end
    -- 07A2
    ::L07A2::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L07B1
        end
    -- 07A7
    c44 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c7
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
    -- 07B1
    ::L07B1::
    c44 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L07D0
        end
    -- 07BC
    if ((((((c7) == (57)) and 1 or 0))) == 0) then
            goto L07C7
        end
    -- 07C1
    ctx = {}
    ctx[1] = c44
    RET = i16(olol_playCharacterScriptChat(1, 0, 56, ctx))
            goto L07CC
    -- 07C7
    ::L07C7::
    ctx = {}
    ctx[1] = c44
    RET = i16(olol_playCharacterScriptChat(1, 0, 57, ctx))
    -- 07CC
    ::L07CC::
    RET = i16(0)
    do
        return RET
    end
    -- 07D0
    ::L07D0::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L07DD
        end
    -- 07D7
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L07E4
    -- 07DD
    ::L07DD::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 07E4
    ::L07E4::
    RET = i16(R[7])
    do
        return RET
    end
    -- 07E9
    ::L07E9::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L085C
        end
    -- 07EF
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L085C
        end
    -- 07F8
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L0837
        end
    -- 0805
    if ((((((c7) == (56)) and 1 or 0))) == 0) then
            goto L0828
        end
    -- 080A
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L081E
        end
    -- 080F
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0827
    -- 081E
    ::L081E::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 59, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0827
    ::L0827::
            goto L0836
    -- 0828
    ::L0828::
    if ((((((c7) == (57)) and 1 or 0))) == 0) then
            goto L0836
        end
    -- 082D
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0836
    ::L0836::
            goto L083E
    -- 0837
    ::L0837::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    -- 083E
    ::L083E::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c42 = ((((RET) ~= (56)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c42) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0859
        end
    -- 084F
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L085C
    -- 0859
    ::L0859::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 085C
    ::L085C::
    RET = i16(0)
    return RET
end

-- the subroutine at 0862
function M.level12_inf_sub_0862(bp, sb, ra)
    local v45
    local ctx = {}
    -- 0862
    v45 = M.level12_inf_sub_06DF(306, 2, -1, 1, -20, 0, 2, 2, 992, 212, (bp - 12), bp, 2161)
    -- 0871
    R[7] = i16(v45)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0886
        end
    -- 0879
    ctx = {}
    RET = i16(olol_createHandItem(173, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    do
        return RET
    end
    -- 0886
    ::L0886::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0897
        end
    -- 088B
    ctx = {}
    RET = i16(olol_createHandItem(91, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    do
        return RET
    end
    -- 0897
    ::L0897::
    return RET
end

-- the subroutine at 0898
function M.level12_inf_sub_0898(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(2200)
    local c46, c47
    local ctx = {}
    -- 0898
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    F.l2 = i16(i16((RET) - (1)))
    c46 = F.l2
    c47 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = (F.l3 or 0)
    ctx[3] = F.l2
    ctx[4] = (F.l1 or 0)
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, F.l2, a5, ctx))
    F.l1 = i16(RET)
    return RET
end

-- the subroutine at 08B0
function M.level12_inf_sub_08B0(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(2224)
    local c1
    local ctx = {}
    -- 08B0
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L08C2
        end
    -- 08B9
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 60, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 08C2
    ::L08C2::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08DE
        end
    -- 08D2
    c1 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c1
    RET = i16(olol_playCharacterScriptChat(1, 0, 59, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 08DE
    ::L08DE::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L08EA
        end
    -- 08E3
    c1 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L08F0
    -- 08EA
    ::L08EA::
    c1 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 08F0
    ::L08F0::
    if ((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L090B
        end
    -- 0901
    ctx = {}
    ctx[1] = c1
    RET = i16(olol_playCharacterScriptChat(1, 0, 58, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 090B
    ::L090B::
    if ((((((c1) == (245)) and 1 or 0))) == 0) then
            goto L093B
        end
    -- 0911
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L0923
        end
    -- 0916
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c1
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0923
    ::L0923::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L093A
        end
    -- 092C
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c1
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
    -- 093A
    ::L093A::
            goto L093C
    -- 093B
    ::L093B::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 093C
    ::L093C::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L0953
        end
    -- 0941
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L094B
        end
    -- 0946
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L0953
    -- 094B
    ::L094B::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 0953
    ::L0953::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c1) == (a1)) and 1 or 0))) == 0) then
            goto L0960
        end
    -- 095B
    RET = i16(2)
    do
        return RET
    end
    -- 0960
    ::L0960::
    RET = i16(1)
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level12_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 0967
    ctx = {}
    RET = i16(olol_loadSoundFile(288, ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(288, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, 6, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 2, 0, ctx))
    return RET
end

-- the function 411: the mask of the trigger 0x0083
function M.level12_inf_f411(bp, sb, ra)
    local v48
    local ctx = {}
    -- 0987
    v48 = M.level12_inf_sub_0668(411, 412, 3, 10, 702, (bp - 7), bp, 2449)
    -- 0991
    return RET
end

-- the function 412: the mask of the trigger 0x0012
function M.level12_inf_f412(bp, sb, ra)
    local c42
    local ctx = {}
    -- 0994
    ctx = {}
    RET = i16(olol_testGameFlag(146, ctx))
    c42 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c42) ~= 0) and ((((((RET) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L09AC
        end
    -- 09A2
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(146, 1, ctx))
    -- 09AC
    ::L09AC::
    return RET
end

-- the function 92: the mask of the trigger 0x0083
function M.level12_inf_f92(bp, sb, ra)
    local v49
    local ctx = {}
    -- 09AE
    v49 = M.level12_inf_sub_0668(92, 124, 0, 17, 760, (bp - 7), bp, 2486)
    -- 09B6
    return RET
end

-- the function 248: the mask of the trigger 0x0083
function M.level12_inf_f248(bp, sb, ra)
    local v50
    local ctx = {}
    -- 09B9
    v50 = M.level12_inf_sub_0668(248, 249, 3, 12, 246, (bp - 7), bp, 2499)
    -- 09C3
    return RET
end

-- the function 247: the mask of the trigger 0x0083
function M.level12_inf_f247(bp, sb, ra)
    local v51
    local ctx = {}
    -- 09C6
    ctx = {}
    RET = i16(olol_getMonsterStat(0, 2, ctx))
    if ((((((RET) == (249)) and 1 or 0))) == 0) then
            goto L09D6
        end
    -- 09D0
    ctx = {}
    RET = i16(olol_changeMonsterStat(0, 2, 251, ctx))
    -- 09D6
    ::L09D6::
    v51 = M.level12_inf_sub_0668(247, 246, 1, 12, 249, (bp - 7), bp, 2528)
    -- 09E0
    return RET
end

-- the function 243: the mask of the trigger 0x0040
function M.level12_inf_f243(bp, sb, ra)
    local ctx = {}
    -- 09E3
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L09EE
        end
    -- 09E9
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 2, ctx))
    -- 09EE
    ::L09EE::
    return RET
end

-- the function 340: the mask of the trigger 0x0040
function M.level12_inf_f340(bp, sb, ra)
    local ctx = {}
    -- 09F0
    ctx = {}
    RET = i16(olol_getWallType(371, 1, ctx))
    if ((((((RET) ~= (3)) and 1 or 0))) == 0) then
            goto L09FD
        end
    -- 09FA
    ctx = {}
    RET = i16(olol_blockDoor(1, ctx))
    -- 09FD
    ::L09FD::
    return RET
end

-- the function 371: the mask of the trigger 0x0040
function M.level12_inf_f371(bp, sb, ra)
    local ctx = {}
    -- 09FF
    ctx = {}
    RET = i16(olol_getWallType(340, 2, ctx))
    if ((((((RET) ~= (3)) and 1 or 0))) == 0) then
            goto L0A0C
        end
    -- 0A09
    ctx = {}
    RET = i16(olol_blockDoor(1, ctx))
    -- 0A0C
    ::L0A0C::
    return RET
end

-- the function 306: the mask of the trigger 0x0040
function M.level12_inf_f306(bp, sb, ra)
    local v52
    local ctx = {}
    -- 0A0E
    v52 = M.level12_inf_sub_0862((bp - 2), bp, 2576)
    -- 0A10
    return RET
end

-- the function 338: the mask of the trigger 0x0400
function M.level12_inf_f338(bp, sb, ra)
    local v53
    local ctx = {}
    -- 0A12
    v53 = M.level12_inf_sub_0862((bp - 2), bp, 2580)
    -- 0A14
    return RET
end

-- the function 337: the mask of the trigger 0x0040
function M.level12_inf_f337(bp, sb, ra)
    local ctx = {}
    -- 0A16
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 3, ctx))
    return RET
end

-- the function 398: the mask of the trigger 0x0040
function M.level12_inf_f398(bp, sb, ra)
    local ctx = {}
    -- 0A1D
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 4, ctx))
    return RET
end

-- the function 333: the mask of the trigger 0x0040
function M.level12_inf_f333(bp, sb, ra)
    local ctx = {}
    -- 0A24
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 5, ctx))
    return RET
end

-- the function 395: the mask of the trigger 0x0040
function M.level12_inf_f395(bp, sb, ra)
    local ctx = {}
    -- 0A2B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 6, ctx))
    return RET
end

-- the function 296: the mask of the trigger 0x0040
function M.level12_inf_f296(bp, sb, ra)
    local v54
    local ctx = {}
    -- 0A32
    v54 = M.level12_inf_sub_08B0(-1, 295, 0, -2, 1, -5, (bp - 8), bp, 2619)
    -- 0A3B
    return RET
end

-- the function 327: the mask of the trigger 0x4005
function M.level12_inf_f327(bp, sb, ra)
    local v55, v56
    local ctx = {}
    -- 0A3E
    if ((((((((((R[0]) == (4)) and 1 or 0))) ~= 0) and ((((((R[6]) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0A5D
        end
    -- 0A47
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 327, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    do
        return RET
    end
    -- 0A5D
    ::L0A5D::
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0A6A
        end
    -- 0A67
    v55 = M.level12_inf_sub_0637((bp - 2), bp, 2665)
    -- 0A69
            goto L0A72
    -- 0A6A
    ::L0A6A::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0A72
        end
    -- 0A70
    v56 = M.level12_inf_sub_0547((bp - 2), bp, 2674)
    -- 0A72
    ::L0A72::
    return RET
end

-- the function 328: the mask of the trigger 0x0040
function M.level12_inf_f328(bp, sb, ra)
    local F = M.frame(2676)
    local c35, c42, c43, c57, c61, v58, v59, v60, v62
    local ctx = {}
    -- 0A74
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    c57 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (69)), 59, i16((i16((112) + (69))) + (i16((14) - (1)))), i16((59) + (i16((16) - (1)))), ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B23
        end
    -- 0A96
    if ((c57) == 0) then
            goto L0AE4
        end
    -- 0A99
    if ((((((c57) == (253)) and 1 or 0))) == 0) then
            goto L0ADE
        end
    -- 0A9F
    ctx = {}
    RET = i16(olol_testGameFlag(209, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0ADD
        end
    -- 0AA8
    ctx = {}
    RET = i16(olol_testGameFlag(208, ctx))
    c42 = RET
    ctx = {}
    RET = i16(olol_testGameFlag(210, ctx))
    if ((((((c42) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0AD2
        end
    -- 0AB5
    ctx = {}
    RET = i16(olol_inflictDamage(-1, 1, -32768, 0, 2, ctx))
    -- 0ABD
    ::L0ABD::
    ctx = {}
    RET = i16(olol_characterSays(-2, -1, -1, ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0AC9
        end
    -- 0AC7
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0ABD
    -- 0AC9
    ::L0AC9::
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(0, 0, 16, ctx))
    ctx = {}
    RET = i16(olol_delay(4, ctx))
            goto L0ADD
    -- 0AD2
    ::L0AD2::
    v58 = M.level12_inf_sub_047D(1, 1, (bp - 5), bp, 2774)
    -- 0AD6
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(0, 0, 15, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 0ADD
    ::L0ADD::
            goto L0AE3
    -- 0ADE
    ::L0ADE::
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(3, 0, 11, ctx))
    -- 0AE3
    ::L0AE3::
            goto L0B22
    -- 0AE4
    ::L0AE4::
    ctx = {}
    RET = i16(olol_testGameFlag(209, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0AF3
        end
    -- 0AED
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(3, 0, 14, ctx))
            goto L0B22
    -- 0AF3
    ::L0AF3::
    ctx = {}
    RET = i16(olol_testGameFlag(211, ctx))
    if ((RET) == 0) then
            goto L0B17
        end
    -- 0AFA
    ctx = {}
    RET = i16(olol_inflictDamage(-1, 1, -32768, 0, 2, ctx))
    -- 0B02
    ::L0B02::
    ctx = {}
    RET = i16(olol_characterSays(-2, -1, -1, ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0B0E
        end
    -- 0B0C
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0B02
    -- 0B0E
    ::L0B0E::
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(0, 0, 16, ctx))
    ctx = {}
    RET = i16(olol_delay(4, ctx))
            goto L0B22
    -- 0B17
    ::L0B17::
    v59 = M.level12_inf_sub_047D(0, 1, (bp - 5), bp, 2843)
    -- 0B1B
    ctx = {}
    RET = i16(olol_createHandItem(253, 0, 0, ctx))
    -- 0B22
    ::L0B22::
            goto L0B2E
    -- 0B23
    ::L0B23::
    if ((((((c57) == (253)) and 1 or 0))) == 0) then
            goto L0B2E
        end
    -- 0B29
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(3, 0, 17, ctx))
    -- 0B2E
    ::L0B2E::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (32)), 24, i16((i16((112) + (32))) + (i16((24) - (1)))), i16((24) + (i16((24) - (1)))), ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B59
        end
    -- 0B45
    if ((c57) == 0) then
            goto L0B4E
        end
    -- 0B48
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(3, 0, 11, ctx))
            goto L0B59
    -- 0B4E
    ::L0B4E::
    ctx = {}
    RET = i16(olol_testGameFlag(208, ctx))
    c35 = ((((RET) == (0)) and 1 or 0))
    v60 = M.level12_inf_sub_04A3(c35, 1, (bp - 5), bp, 2904)
    -- 0B58
    -- 0B59
    ::L0B59::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (32)), 64, i16((i16((112) + (32))) + (i16((40) - (1)))), i16((64) + (i16((24) - (1)))), ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0BA6
        end
    -- 0B70
    if ((c57) == 0) then
            goto L0B97
        end
    -- 0B73
    ctx = {}
    RET = i16(olol_testGameFlag(207, ctx))
    if ((RET) == 0) then
            goto L0B91
        end
    -- 0B7A
    if ((((((c57) == (98)) and 1 or 0))) == 0) then
            goto L0B8B
        end
    -- 0B7F
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(0, 0, 18, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(210, 1, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
            goto L0B90
    -- 0B8B
    ::L0B8B::
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(3, 0, 19, ctx))
    -- 0B90
    ::L0B90::
            goto L0B96
    -- 0B91
    ::L0B91::
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(3, 0, 11, ctx))
    -- 0B96
    ::L0B96::
            goto L0BA6
    -- 0B97
    ::L0B97::
    ctx = {}
    RET = i16(olol_playSoundEffect(142, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(207, ctx))
    c61 = ((((RET) == (0)) and 1 or 0))
    v62 = M.level12_inf_sub_0512(c61, 1, (bp - 5), bp, 2981)
    -- 0BA5
    -- 0BA6
    ::L0BA6::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (132)), 8, i16((i16((112) + (132))) + (i16((9) - (1)))), i16((8) + (i16((57) - (1)))), ctx))
    c42 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (122)), 58, i16((i16((112) + (122))) + (i16((18) - (1)))), i16((58) + (i16((8) - (1)))), ctx))
    c43 = ((((c42) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (101)), 75, i16((i16((112) + (101))) + (i16((14) - (1)))), i16((75) + (i16((34) - (1)))), ctx))
    if ((((((c43) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0BEA
        end
    -- 0BE5
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(0, 0, 20, ctx))
    -- 0BEA
    ::L0BEA::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (84)), 18, i16((i16((112) + (84))) + (i16((24) - (1)))), i16((18) + (i16((19) - (1)))), ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0C13
        end
    -- 0C01
    ctx = {}
    RET = i16(olol_testGameFlag(211, ctx))
    if ((RET) == 0) then
            goto L0C0E
        end
    -- 0C08
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(0, 0, 22, ctx))
            goto L0C13
    -- 0C0E
    ::L0C0E::
    ctx = {}
    ctx[1] = c57
    RET = i16(olol_playCharacterScriptChat(0, 0, 21, ctx))
    -- 0C13
    ::L0C13::
    return RET
end

-- the function 74: the mask of the trigger 0x0040
function M.level12_inf_f74(bp, sb, ra)
    local ctx = {}
    -- 0C16
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(74, -1, 0, ctx))
    return RET
end

-- the function 80: the mask of the trigger 0x4001
function M.level12_inf_f80(bp, sb, ra)
    local F = M.frame(3104)
    local c1, c42, p64, p82, p83, v63, v65, v66, v67, v68, v69, v70, v71, v72, v73, v74, v75, v76, v77, v78, v79, v80, v81
    local ctx = {}
    -- 0C20
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    p83 = (F.l1 or 0)
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0D93
        end
    -- 0C27
    v63 = M.level12_inf_sub_0375((bp - 3), bp, 3113)
    -- 0C29
    F.l1 = i16(v63)
    if ((F.l1) == 0) then
            goto L0D8C
        end
    -- 0C2E
    c1 = F.l1
    ctx = {}
    RET = i16(olol_testGameFlag(148, ctx))
    if ((RET) == 0) then
            goto L0C38
        end
    -- 0C35
    F.l1 = i16(24)
    p64 = F.l1
            goto L0CB5
    -- 0C38
    ::L0C38::
    F.l1 = i16(23)
    ctx = {}
    RET = i16(olol_initAnimStruct(8, 0, i16((112) + (47)), i16((0) + (22)), 8, i16((i16((4) | (8))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_delay(60, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 2, 4, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 4, 5, 5, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 4, 5, 5, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 4, 5, 5, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 6, 15, 6, ctx))
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 8, 15, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 16, 22, 4, ctx))
    ctx = {}
    RET = i16(olol_delay(10, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 23, 25, 4, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(9, 0, i16((112) + (32)), i16((0) + (14)), 8, i16((i16((8) | (4))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 4, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(319, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 11, 4, ctx))
    ctx = {}
    RET = i16(olol_delay(10, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 13, 14, 6, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    p64 = F.l1
    -- 0CB5
    ::L0CB5::
    ctx = {}
    RET = i16(olol_initAnimStruct(10, 0, i16((112) + (56)), i16((0) + (14)), 8, i16((i16((4) | (8))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    v65 = M.level12_inf_sub_0285(11, p64, 4, (bp - 6), bp, 3278)
    -- 0CCE
    F.l1 = i16(v65)
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L0D50
        end
    -- 0CD6
    c1 = F.l1
    ctx = {}
    RET = i16(olol_testGameFlag(580, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D32
        end
    -- 0CDF
    ctx = {}
    RET = i16(olol_setGameFlag(580, 1, ctx))
    v66 = M.level12_inf_sub_0291(0, 28, 1, (bp - 6), bp, 3305)
    -- 0CE9
    v67 = M.level12_inf_sub_0285(9, 29, 1, (bp - 6), bp, 3311)
    -- 0CEF
    v68 = M.level12_inf_sub_0285(8, 30, 1, (bp - 6), bp, 3317)
    -- 0CF5
    v69 = M.level12_inf_sub_0285(11, 31, 1, (bp - 6), bp, 3323)
    -- 0CFB
    v70 = M.level12_inf_sub_0291(0, 32, 1, (bp - 6), bp, 3329)
    -- 0D01
    v71 = M.level12_inf_sub_0285(9, 33, 1, (bp - 6), bp, 3335)
    -- 0D07
    v72 = M.level12_inf_sub_0285(8, 34, 1, (bp - 6), bp, 3341)
    -- 0D0D
    v73 = M.level12_inf_sub_0285(11, 35, 1, (bp - 6), bp, 3347)
    -- 0D13
    ctx = {}
    RET = i16(olol_getMonsterStat(0, 4, ctx))
    c42 = ((((RET) ~= (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getMonsterStat(0, 1, ctx))
    if ((((((c42) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0D31
        end
    -- 0D25
    v74 = M.level12_inf_sub_0291(3, 36, 1, (bp - 6), bp, 3370)
    -- 0D2A
    v75 = M.level12_inf_sub_0285(9, 37, 1, (bp - 6), bp, 3376)
    -- 0D30
    -- 0D31
    ::L0D31::
            goto L0D50
    -- 0D32
    ::L0D32::
    ctx = {}
    RET = i16(olol_getMonsterStat(0, 4, ctx))
    c42 = ((((RET) ~= (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getMonsterStat(0, 1, ctx))
    if ((((((c42) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0D4A
        end
    -- 0D43
    v76 = M.level12_inf_sub_0285(9, 37, 2, (bp - 6), bp, 3400)
    -- 0D48
            goto L0D50
    -- 0D4A
    ::L0D4A::
    v77 = M.level12_inf_sub_0285(11, 35, 2, (bp - 6), bp, 3407)
    -- 0D4F
    -- 0D50
    ::L0D50::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L0D82
        end
    -- 0D55
    c1 = F.l1
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 23, 25, 3, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 24, 24, 3, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(205, 1, ctx))
    v78 = M.level12_inf_sub_02D8((bp - 3), bp, 3450)
    -- 0D7A
    v79 = M.level12_inf_sub_02A0((bp - 3), bp, 3452)
    -- 0D7C
    v80 = M.level12_inf_sub_02BB((bp - 3), bp, 3454)
    -- 0D7E
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    -- 0D82
    ::L0D82::
    if ((((((F.l1) == (3)) and 1 or 0))) == 0) then
            goto L0D8B
        end
    -- 0D87
    c1 = F.l1
    v81 = M.level12_inf_sub_03E6((bp - 3), bp, 3465)
    -- 0D89
    do
        return RET
    end
    -- 0D8B
    ::L0D8B::
    p82 = F.l1
            goto L0D8F
    -- 0D8C
    ::L0D8C::
    c1 = F.l1
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    p82 = c1
    -- 0D8F
    ::L0D8F::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    p83 = p82
    -- 0D93
    ::L0D93::
    return RET
end

-- the function 112: the mask of the trigger 0x0040
function M.level12_inf_f112(bp, sb, ra)
    local F = M.frame(3478)
    local c42, p100, p102, p104, p106, p86, p88, p89, p90, p91, p92, p95, p98, v101, v103, v105, v84, v85, v87, v93, v94, v96, v97, v99
    local ctx = {}
    -- 0D96
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0DA8
        end
    -- 0DA4
    v84 = M.level12_inf_sub_03E6((bp - 3), bp, 3494)
    -- 0DA6
    do
        return RET
    end
    -- 0DA8
    ::L0DA8::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F6F
        end
    -- 0DAE
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_testGameFlag(206, ctx))
    if ((RET) == 0) then
            goto L0DB9
        end
    -- 0DB7
    do
        return RET
    end
    -- 0DB9
    ::L0DB9::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(205, ctx))
    if ((RET) == 0) then
            goto L0E93
        end
    -- 0DC5
    v85 = M.level12_inf_sub_030E((bp - 3), bp, 3527)
    -- 0DC7
    p86 = F.l1
    if ((v85) == 0) then
            goto L0DD1
        end
    -- 0DCA
    ctx = {}
    ctx[1] = F.l1
    RET = i16(olol_playCharacterScriptChat(0, 1, 45, ctx))
    F.l1 = i16(1)
    p86 = F.l1
    -- 0DD1
    ::L0DD1::
    v87 = M.level12_inf_sub_0341((bp - 4), bp, 3541)
    -- 0DD5
    p88 = p86
    if (((((((((p86) == 0) and 1 or 0)) ~= 0) and ((v87) ~= 0)) and 1 or 0)) == 0) then
            goto L0DE0
        end
    -- 0DD9
    ctx = {}
    ctx[1] = p86
    RET = i16(olol_playCharacterScriptChat(0, 1, 47, ctx))
    F.l1 = i16(1)
    p88 = F.l1
    -- 0DE0
    ::L0DE0::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (61)), 11, i16((i16((112) + (61))) + (i16((12) - (1)))), i16((11) + (i16((22) - (1)))), ctx))
    c42 = (((((((p88) == 0) and 1 or 0)) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (129)), 21, i16((i16((112) + (129))) + (i16((18) - (1)))), i16((21) + (i16((26) - (1)))), ctx))
    p89 = p88
    if ((((((c42) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0E19
        end
    -- 0E12
    ctx = {}
    ctx[1] = p88
    RET = i16(olol_playCharacterScriptChat(0, 1, 49, ctx))
    F.l1 = i16(1)
    p89 = F.l1
    -- 0E19
    ::L0E19::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (90)), 27, i16((i16((112) + (90))) + (i16((42) - (1)))), i16((27) + (i16((40) - (1)))), ctx))
    c42 = (((((((p89) == 0) and 1 or 0)) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (43)), 23, i16((i16((112) + (43))) + (i16((27) - (1)))), i16((23) + (i16((18) - (1)))), ctx))
    p90 = p89
    if ((((((c42) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0E50
        end
    -- 0E49
    ctx = {}
    ctx[1] = p89
    RET = i16(olol_playCharacterScriptChat(0, 1, 46, ctx))
    F.l1 = i16(1)
    p90 = F.l1
    -- 0E50
    ::L0E50::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (51)), 23, i16((i16((112) + (51))) + (i16((46) - (1)))), i16((23) + (i16((72) - (1)))), ctx))
    p91 = p90
    if (((((((((p90) == 0) and 1 or 0)) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0E71
        end
    -- 0E6A
    ctx = {}
    ctx[1] = p90
    RET = i16(olol_playCharacterScriptChat(3, 1, 48, ctx))
    F.l1 = i16(1)
    p91 = F.l1
    -- 0E71
    ::L0E71::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (121)), 91, i16((i16((112) + (121))) + (i16((20) - (1)))), i16((91) + (i16((24) - (1)))), ctx))
    p92 = p91
    if (((((((((p91) == 0) and 1 or 0)) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0E92
        end
    -- 0E8B
    ctx = {}
    ctx[1] = p91
    RET = i16(olol_playCharacterScriptChat(0, 1, 50, ctx))
    F.l1 = i16(1)
    p92 = F.l1
    -- 0E92
    ::L0E92::
    p106 = p92
            goto L0F69
    -- 0E93
    ::L0E93::
    v93 = M.level12_inf_sub_030E((bp - 4), bp, 3735)
    -- 0E97
    p95 = F.l1
    if (((((((((F.l1) == 0) and 1 or 0)) ~= 0) and ((v93) ~= 0)) and 1 or 0)) == 0) then
            goto L0EA3
        end
    -- 0E9B
    v94 = M.level12_inf_sub_0285(12, 38, 2, (bp - 6), bp, 3744)
    -- 0EA0
    F.l1 = i16(1)
    p95 = F.l1
    -- 0EA3
    ::L0EA3::
    v96 = M.level12_inf_sub_0341((bp - 4), bp, 3751)
    -- 0EA7
    p98 = p95
    if (((((((((p95) == 0) and 1 or 0)) ~= 0) and ((v96) ~= 0)) and 1 or 0)) == 0) then
            goto L0EB3
        end
    -- 0EAB
    v97 = M.level12_inf_sub_0285(12, 40, 2, (bp - 6), bp, 3760)
    -- 0EB0
    F.l1 = i16(1)
    p98 = F.l1
    -- 0EB3
    ::L0EB3::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (61)), 11, i16((i16((112) + (61))) + (i16((12) - (1)))), i16((11) + (i16((22) - (1)))), ctx))
    c42 = (((((((p98) == 0) and 1 or 0)) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (129)), 21, i16((i16((112) + (129))) + (i16((18) - (1)))), i16((21) + (i16((26) - (1)))), ctx))
    p100 = p98
    if ((((((c42) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0EED
        end
    -- 0EE5
    v99 = M.level12_inf_sub_0285(13, 42, 2, (bp - 6), bp, 3818)
    -- 0EEA
    F.l1 = i16(1)
    p100 = F.l1
    -- 0EED
    ::L0EED::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (90)), 27, i16((i16((112) + (90))) + (i16((42) - (1)))), i16((27) + (i16((40) - (1)))), ctx))
    c42 = (((((((p100) == 0) and 1 or 0)) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (43)), 23, i16((i16((112) + (43))) + (i16((27) - (1)))), i16((23) + (i16((18) - (1)))), ctx))
    p102 = p100
    if ((((((c42) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0F25
        end
    -- 0F1D
    v101 = M.level12_inf_sub_0285(14, 39, 2, (bp - 6), bp, 3874)
    -- 0F22
    F.l1 = i16(1)
    p102 = F.l1
    -- 0F25
    ::L0F25::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (51)), 23, i16((i16((112) + (51))) + (i16((46) - (1)))), i16((23) + (i16((72) - (1)))), ctx))
    p104 = p102
    if (((((((((p102) == 0) and 1 or 0)) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0F47
        end
    -- 0F3F
    v103 = M.level12_inf_sub_0285(14, 41, 2, (bp - 6), bp, 3908)
    -- 0F44
    F.l1 = i16(1)
    p104 = F.l1
    -- 0F47
    ::L0F47::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (121)), 91, i16((i16((112) + (121))) + (i16((20) - (1)))), i16((91) + (i16((24) - (1)))), ctx))
    p106 = p104
    if (((((((((p104) == 0) and 1 or 0)) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0F69
        end
    -- 0F61
    v105 = M.level12_inf_sub_0285(13, 43, 2, (bp - 6), bp, 3942)
    -- 0F66
    F.l1 = i16(1)
    p106 = F.l1
    -- 0F69
    ::L0F69::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0F6F
    ::L0F6F::
    return RET
end

-- the function 175: the mask of the trigger 0x0083
function M.level12_inf_f175(bp, sb, ra)
    local v107
    local ctx = {}
    -- 0F72
    v107 = M.level12_inf_sub_0668(175, 207, 0, 13, 111, (bp - 7), bp, 3963)
    -- 0F7B
    return RET
end

-- the function 208: the mask of the trigger 0x0040
function M.level12_inf_f208(bp, sb, ra)
    local ctx = {}
    -- 0F7E
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F89
        end
    -- 0F84
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 51, ctx))
    -- 0F89
    ::L0F89::
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level12_inf_f1025(bp, sb, ra)
    local v108
    local ctx = {}
    -- 0F8B
    v108 = M.level12_inf_sub_0898(163, 128, 128, 0, 4, (bp - 7), bp, 3989)
    -- 0F95
    return RET
end

-- the function 1027: the mask of the trigger 0xFFFF
function M.level12_inf_f1027(bp, sb, ra)
    local c109
    local ctx = {}
    -- 0F98
    ctx = {}
    RET = i16(olol_updateBlockAnimations(304, 0, 50, 51, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(145, 2, 50, 51, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(197, 1, 50, 51, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(266, 0, 50, 51, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(318, 3, 50, 51, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(253, 0, 50, 51, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(123, 1, 50, 51, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(391, 0, 50, 51, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(43, 2, 50, 51, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 13, ctx))
    c109 = i16((RET) + (2))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, i16((RET) + (2)), ctx))
    return RET
end

-- the function 250: the mask of the trigger 0x0040
function M.level12_inf_f250(bp, sb, ra)
    local ctx = {}
    -- 0FE2
    ctx = {}
    RET = i16(olol_testGameFlag(344, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0FF3
        end
    -- 0FEA
    ctx = {}
    RET = i16(olol_setGameFlag(344, 1, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, 1, ctx))
    -- 0FF3
    ::L0FF3::
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level12_inf_f1026(bp, sb, ra)
    local c42
    local ctx = {}
    -- 0FF5
    ctx = {}
    RET = i16(olol_getWallFlags(250, 1, ctx))
    if (((((i16((RET) & (7))) == 0) and 1 or 0)) == 0) then
            goto L1018
        end
    -- 1000
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c42 = ((((RET) == (251)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c42) ~= 0) and ((((((RET) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1014
        end
    -- 100F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 1, ctx))
    -- 1014
    ::L1014::
    ctx = {}
    RET = i16(olol_setScriptTimer(1, 0, ctx))
    -- 1018
    ::L1018::
    return RET
end

-- the function 66: the mask of the trigger 0x0040
function M.level12_inf_f66(bp, sb, ra)
    local v110, v111
    local ctx = {}
    -- 101A
    v110 = M.level12_inf_sub_0113(66, 1, 1, 539, 50, 248, 0, (bp - 9), bp, 4133)
    -- 1025
    v111 = M.level12_inf_sub_0113(66, 1, 0, 556, 60, 216, 0, (bp - 9), bp, 4145)
    -- 1031
    return RET
end

-- the function 375: the mask of the trigger 0x0040
function M.level12_inf_f375(bp, sb, ra)
    local F = M.frame(4148)
    local p112, v113, v114
    local ctx = {}
    -- 1034
    ctx = {}
    RET = i16(olol_testGameFlag(553, ctx))
    if ((RET) == 0) then
            goto L1040
        end
    -- 103C
    F.l1 = i16(248)
    p112 = F.l1
            goto L1043
    -- 1040
    ::L1040::
    F.l1 = i16(236)
    p112 = F.l1
    -- 1043
    ::L1043::
    v113 = M.level12_inf_sub_0113(375, 3, 1, 540, 50, p112, 0, (bp - 10), bp, 4174)
    -- 104E
    if ((v113) == 0) then
            goto L1057
        end
    -- 1052
    ctx = {}
    RET = i16(olol_setGameFlag(553, 1, ctx))
    -- 1057
    ::L1057::
    v114 = M.level12_inf_sub_0113(375, 3, 0, 557, 60, 216, 0, (bp - 10), bp, 4195)
    -- 1063
    return RET
end

-- the function 87: the mask of the trigger 0x0040
function M.level12_inf_f87(bp, sb, ra)
    local v115, v116
    local ctx = {}
    -- 1067
    v115 = M.level12_inf_sub_0113(87, 3, 1, 554, 50, 267, 1, (bp - 9), bp, 4210)
    -- 1072
    v116 = M.level12_inf_sub_0113(87, 3, 0, 562, 50, 248, 0, (bp - 9), bp, 4222)
    -- 107E
    return RET
end

-- the function 229: the mask of the trigger 0x0040
function M.level12_inf_f229(bp, sb, ra)
    local c42, v117, v118
    local ctx = {}
    -- 1081
    ctx = {}
    RET = i16(olol_rollDice(1, 11, ctx))
    c42 = i16((RET) + (9))
    v117 = M.level12_inf_sub_0113(229, 3, 1, 541, 50, 243, c42, (bp - 9), bp, 4244)
    -- 1094
    v118 = M.level12_inf_sub_0113(229, 3, 0, 558, 50, 248, 0, (bp - 9), bp, 4257)
    -- 10A1
    return RET
end

-- the function 111: the mask of the trigger 0x0040
function M.level12_inf_f111(bp, sb, ra)
    local c42, v119, v120
    local ctx = {}
    -- 10A4
    v119 = M.level12_inf_sub_0113(111, 0, 1, 542, 50, 248, 0, (bp - 9), bp, 4271)
    -- 10AF
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c42 = i16((RET) + (4))
    v120 = M.level12_inf_sub_0113(111, 0, 0, 559, 50, 243, c42, (bp - 9), bp, 4290)
    -- 10C2
    return RET
end

-- the function 358: the mask of the trigger 0x0040
function M.level12_inf_f358(bp, sb, ra)
    local v121, v122
    local ctx = {}
    -- 10C5
    v121 = M.level12_inf_sub_0113(358, 3, 1, 555, 60, 216, 0, (bp - 9), bp, 4305)
    -- 10D1
    v122 = M.level12_inf_sub_0113(358, 3, 0, 563, 50, 248, 0, (bp - 9), bp, 4318)
    -- 10DE
    return RET
end

-- the function 51: the mask of the trigger 0x0040
function M.level12_inf_f51(bp, sb, ra)
    local F = M.frame(4321)
    local p123, v124
    local ctx = {}
    -- 10E1
    ctx = {}
    RET = i16(olol_testGameFlag(553, ctx))
    if ((RET) == 0) then
            goto L10ED
        end
    -- 10E9
    F.l1 = i16(248)
    p123 = F.l1
            goto L10F0
    -- 10ED
    ::L10ED::
    F.l1 = i16(236)
    p123 = F.l1
    -- 10F0
    ::L10F0::
    v124 = M.level12_inf_sub_0057(51, 2, 569, 50, p123, (bp - 8), bp, 4344)
    -- 10F8
    if ((v124) == 0) then
            goto L1101
        end
    -- 10FC
    ctx = {}
    RET = i16(olol_setGameFlag(553, 1, ctx))
    -- 1101
    ::L1101::
    return RET
end

-- the function 226: the mask of the trigger 0x0040
function M.level12_inf_f226(bp, sb, ra)
    local v125
    local ctx = {}
    -- 1104
    v125 = M.level12_inf_sub_0057(226, 1, 570, 65, 216, (bp - 7), bp, 4366)
    -- 110E
    return RET
end

-- the function 38: the mask of the trigger 0x0040
function M.level12_inf_f38(bp, sb, ra)
    local v126
    local ctx = {}
    -- 1111
    v126 = M.level12_inf_sub_0057(38, 2, 572, -1, -1, (bp - 7), bp, 4377)
    -- 1119
    return RET
end

-- the function 36: the mask of the trigger 0x0040
function M.level12_inf_f36(bp, sb, ra)
    local v127
    local ctx = {}
    -- 111C
    v127 = M.level12_inf_sub_0057(36, 2, 571, 65, 248, (bp - 7), bp, 4389)
    -- 1125
    return RET
end

-- the function 131: the mask of the trigger 0x0040
function M.level12_inf_f131(bp, sb, ra)
    local v128
    local ctx = {}
    -- 1128
    v128 = M.level12_inf_sub_0057(131, 0, 553, 100, 236, (bp - 7), bp, 4402)
    -- 1132
    return RET
end

-- the function 85: the mask of the trigger 0x0040
function M.level12_inf_f85(bp, sb, ra)
    local v129
    local ctx = {}
    -- 1135
    v129 = M.level12_inf_sub_0057(85, 1, 565, 50, 248, (bp - 7), bp, 4414)
    -- 113E
    return RET
end

-- the function 117: the mask of the trigger 0x0040
function M.level12_inf_f117(bp, sb, ra)
    local v130
    local ctx = {}
    -- 1141
    v130 = M.level12_inf_sub_0057(117, 3, 564, 65, 248, (bp - 7), bp, 4426)
    -- 114A
    return RET
end

-- the function 35: the mask of the trigger 0x0040
function M.level12_inf_f35(bp, sb, ra)
    local v131
    local ctx = {}
    -- 114D
    v131 = M.level12_inf_sub_0057(35, 2, 566, -1, -1, (bp - 7), bp, 4437)
    -- 1155
    return RET
end

-- the function 188: the mask of the trigger 0x0040
function M.level12_inf_f188(bp, sb, ra)
    local v132
    local ctx = {}
    -- 1158
    v132 = M.level12_inf_sub_0024(567, 85, 267, (bp - 6), bp, 4448)
    -- 1160
    return RET
end

-- the function 350: the mask of the trigger 0x0040
function M.level12_inf_f350(bp, sb, ra)
    local v133
    local ctx = {}
    -- 1163
    v133 = M.level12_inf_sub_0024(568, 75, 248, (bp - 6), bp, 4459)
    -- 116B
    return RET
end

-- the function 343: the mask of the trigger 0x0040
function M.level12_inf_f343(bp, sb, ra)
    local ctx = {}
    -- 116E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1194
        end
    -- 1174
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(141, 64, 259, 84, ctx))
    if ((RET) == 0) then
            goto L1194
        end
    -- 117F
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) >= (RET)) and 1 or 0))) == 0) then
            goto L118F
        end
    -- 1189
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 67, ctx))
            goto L1194
    -- 118F
    ::L118F::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 68, ctx))
    -- 1194
    ::L1194::
    return RET
end

-- the function 367: the mask of the trigger 0x0040
function M.level12_inf_f367(bp, sb, ra)
    local ctx = {}
    -- 1196
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L11AC
        end
    -- 119C
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(141, 64, 259, 84, ctx))
    if ((RET) == 0) then
            goto L11AC
        end
    -- 11A7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 67, ctx))
    -- 11AC
    ::L11AC::
    return RET
end

-- the function 331: the mask of the trigger 0x0040
function M.level12_inf_f331(bp, sb, ra)
    local ctx = {}
    -- 11AE
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L11C4
        end
    -- 11B4
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(141, 64, 259, 84, ctx))
    if ((RET) == 0) then
            goto L11C4
        end
    -- 11BF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 67, ctx))
    -- 11C4
    ::L11C4::
    return RET
end

-- the function 329: the mask of the trigger 0x0040
function M.level12_inf_f329(bp, sb, ra)
    local ctx = {}
    -- 11C6
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L11DC
        end
    -- 11CC
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(141, 64, 259, 84, ctx))
    if ((RET) == 0) then
            goto L11DC
        end
    -- 11D7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 67, ctx))
    -- 11DC
    ::L11DC::
    return RET
end

-- the function 138: the mask of the trigger 0x0040
function M.level12_inf_f138(bp, sb, ra)
    local ctx = {}
    -- 11DE
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1204
        end
    -- 11E4
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(141, 64, 259, 84, ctx))
    if ((RET) == 0) then
            goto L1204
        end
    -- 11EF
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) >= (RET)) and 1 or 0))) == 0) then
            goto L11FF
        end
    -- 11F9
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 67, ctx))
            goto L1204
    -- 11FF
    ::L11FF::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 68, ctx))
    -- 1204
    ::L1204::
    return RET
end

-- the function 290: the mask of the trigger 0x0040
function M.level12_inf_f290(bp, sb, ra)
    local ctx = {}
    -- 1206
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L122C
        end
    -- 120C
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(141, 64, 259, 84, ctx))
    if ((RET) == 0) then
            goto L122C
        end
    -- 1217
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) >= (RET)) and 1 or 0))) == 0) then
            goto L1227
        end
    -- 1221
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 67, ctx))
            goto L122C
    -- 1227
    ::L1227::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 68, ctx))
    -- 122C
    ::L122C::
    return RET
end

-- the function 52: the mask of the trigger 0x0040
function M.level12_inf_f52(bp, sb, ra)
    local ctx = {}
    -- 122E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1244
        end
    -- 1234
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(167, 22, 241, 46, ctx))
    if ((RET) == 0) then
            goto L1244
        end
    -- 123F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 63, ctx))
    -- 1244
    ::L1244::
    return RET
end

-- the function 41: the mask of the trigger 0x0040
function M.level12_inf_f41(bp, sb, ra)
    local ctx = {}
    -- 1246
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L125C
        end
    -- 124C
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(167, 22, 241, 46, ctx))
    if ((RET) == 0) then
            goto L125C
        end
    -- 1257
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 63, ctx))
    -- 125C
    ::L125C::
    return RET
end

-- the function 82: the mask of the trigger 0x0040
function M.level12_inf_f82(bp, sb, ra)
    local ctx = {}
    -- 125E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1274
        end
    -- 1264
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(167, 22, 241, 46, ctx))
    if ((RET) == 0) then
            goto L1274
        end
    -- 126F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 63, ctx))
    -- 1274
    ::L1274::
    return RET
end

-- the function 258: the mask of the trigger 0x0040
function M.level12_inf_f258(bp, sb, ra)
    local ctx = {}
    -- 1276
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L128C
        end
    -- 127C
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(167, 22, 241, 46, ctx))
    if ((RET) == 0) then
            goto L128C
        end
    -- 1287
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 63, ctx))
    -- 128C
    ::L128C::
    return RET
end

-- the function 176: the mask of the trigger 0x0040
function M.level12_inf_f176(bp, sb, ra)
    local ctx = {}
    -- 128E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L12A4
        end
    -- 1294
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(209, 45, 253, 83, ctx))
    if ((RET) == 0) then
            goto L12A4
        end
    -- 129F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 66, ctx))
    -- 12A4
    ::L12A4::
    return RET
end

-- the function 106: the mask of the trigger 0x0040
function M.level12_inf_f106(bp, sb, ra)
    local ctx = {}
    -- 12A6
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L12BC
        end
    -- 12AC
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(209, 45, 253, 83, ctx))
    if ((RET) == 0) then
            goto L12BC
        end
    -- 12B7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 66, ctx))
    -- 12BC
    ::L12BC::
    return RET
end

-- the function 162: the mask of the trigger 0x0040
function M.level12_inf_f162(bp, sb, ra)
    local ctx = {}
    -- 12BE
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L12D4
        end
    -- 12C4
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(209, 45, 253, 83, ctx))
    if ((RET) == 0) then
            goto L12D4
        end
    -- 12CF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 66, ctx))
    -- 12D4
    ::L12D4::
    return RET
end

-- the function 369: the mask of the trigger 0x0040
function M.level12_inf_f369(bp, sb, ra)
    local ctx = {}
    -- 12D6
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L12EC
        end
    -- 12DC
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(199, 32, 220, 52, ctx))
    if ((RET) == 0) then
            goto L12EC
        end
    -- 12E7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 65, ctx))
    -- 12EC
    ::L12EC::
    return RET
end

-- the function 171: the mask of the trigger 0x0040
function M.level12_inf_f171(bp, sb, ra)
    local ctx = {}
    -- 12EE
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1304
        end
    -- 12F4
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(199, 32, 220, 52, ctx))
    if ((RET) == 0) then
            goto L1304
        end
    -- 12FF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 65, ctx))
    -- 1304
    ::L1304::
    return RET
end

-- the function 108: the mask of the trigger 0x0040
function M.level12_inf_f108(bp, sb, ra)
    local ctx = {}
    -- 1306
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L131C
        end
    -- 130C
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 15, 222, 90, ctx))
    if ((RET) == 0) then
            goto L131C
        end
    -- 1317
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 64, ctx))
    -- 131C
    ::L131C::
    return RET
end

-- the function 389: the mask of the trigger 0x0040
function M.level12_inf_f389(bp, sb, ra)
    local ctx = {}
    -- 131E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1334
        end
    -- 1324
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 15, 222, 90, ctx))
    if ((RET) == 0) then
            goto L1334
        end
    -- 132F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 64, ctx))
    -- 1334
    ::L1334::
    return RET
end

-- the function 37: the mask of the trigger 0x0040
function M.level12_inf_f37(bp, sb, ra)
    local ctx = {}
    -- 1336
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L134C
        end
    -- 133C
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(177, 25, 225, 85, ctx))
    if ((RET) == 0) then
            goto L134C
        end
    -- 1347
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 64, ctx))
    -- 134C
    ::L134C::
    return RET
end

-- the function 49: the mask of the trigger 0x0040
function M.level12_inf_f49(bp, sb, ra)
    local ctx = {}
    -- 134E
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1364
        end
    -- 1354
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(170, 22, 184, 37, ctx))
    if ((RET) == 0) then
            goto L1364
        end
    -- 135F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 62, ctx))
    -- 1364
    ::L1364::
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
    { name = "level12_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level12_inf_sub_0024", kind = "subroutine", index = 36, formals = 3, frame = 3 },
    { name = "level12_inf_sub_0057", kind = "subroutine", index = 87, formals = 5, frame = 3 },
    { name = "level12_inf_sub_0113", kind = "subroutine", index = 275, formals = 7, frame = 3 },
    { name = "level12_inf_sub_01F5", kind = "subroutine", index = 501, formals = 3, frame = 3 },
    { name = "level12_inf_sub_0252", kind = "subroutine", index = 594, formals = 5, frame = 3 },
    { name = "level12_inf_sub_0269", kind = "subroutine", index = 617, formals = 5, frame = 3 },
    { name = "level12_inf_sub_0285", kind = "subroutine", index = 645, formals = 3, frame = 3 },
    { name = "level12_inf_sub_0291", kind = "subroutine", index = 657, formals = 3, frame = 3 },
    { name = "level12_inf_sub_02A0", kind = "subroutine", index = 672, formals = 0, frame = 3 },
    { name = "level12_inf_sub_02BB", kind = "subroutine", index = 699, formals = 0, frame = 3 },
    { name = "level12_inf_sub_02D8", kind = "subroutine", index = 728, formals = 0, frame = 3 },
    { name = "level12_inf_sub_02F3", kind = "subroutine", index = 755, formals = 0, frame = 3 },
    { name = "level12_inf_sub_030E", kind = "subroutine", index = 782, formals = 0, frame = 3 },
    { name = "level12_inf_sub_0341", kind = "subroutine", index = 833, formals = 0, frame = 3 },
    { name = "level12_inf_sub_0375", kind = "subroutine", index = 885, formals = 0, frame = 3 },
    { name = "level12_inf_sub_03E6", kind = "subroutine", index = 998, formals = 0, frame = 3 },
    { name = "level12_inf_sub_041B", kind = "subroutine", index = 1051, formals = 0, frame = 3 },
    { name = "level12_inf_sub_0445", kind = "subroutine", index = 1093, formals = 0, frame = 3 },
    { name = "level12_inf_sub_046E", kind = "subroutine", index = 1134, formals = 3, frame = 3 },
    { name = "level12_inf_sub_047D", kind = "subroutine", index = 1149, formals = 2, frame = 3 },
    { name = "level12_inf_sub_04A3", kind = "subroutine", index = 1187, formals = 2, frame = 3 },
    { name = "level12_inf_sub_0512", kind = "subroutine", index = 1298, formals = 2, frame = 3 },
    { name = "level12_inf_sub_0547", kind = "subroutine", index = 1351, formals = 0, frame = 3 },
    { name = "level12_inf_sub_0637", kind = "subroutine", index = 1591, formals = 0, frame = 3 },
    { name = "level12_inf_sub_0668", kind = "subroutine", index = 1640, formals = 5, frame = 3 },
    { name = "level12_inf_sub_06DF", kind = "subroutine", index = 1759, formals = 10, frame = 3 },
    { name = "level12_inf_sub_0862", kind = "subroutine", index = 2146, formals = 0, frame = 3 },
    { name = "level12_inf_sub_0898", kind = "subroutine", index = 2200, formals = 5, frame = 3 },
    { name = "level12_inf_sub_08B0", kind = "subroutine", index = 2224, formals = 6, frame = 3 },
    { name = "level12_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level12_inf_f411", kind = "function", index = 411, formals = 0, frame = 3 },
    { name = "level12_inf_f412", kind = "function", index = 412, formals = 0, frame = 3 },
    { name = "level12_inf_f92", kind = "function", index = 92, formals = 0, frame = 3 },
    { name = "level12_inf_f248", kind = "function", index = 248, formals = 0, frame = 3 },
    { name = "level12_inf_f247", kind = "function", index = 247, formals = 0, frame = 3 },
    { name = "level12_inf_f243", kind = "function", index = 243, formals = 0, frame = 3 },
    { name = "level12_inf_f340", kind = "function", index = 340, formals = 0, frame = 3 },
    { name = "level12_inf_f371", kind = "function", index = 371, formals = 0, frame = 3 },
    { name = "level12_inf_f306", kind = "function", index = 306, formals = 0, frame = 3 },
    { name = "level12_inf_f338", kind = "function", index = 338, formals = 0, frame = 3 },
    { name = "level12_inf_f337", kind = "function", index = 337, formals = 0, frame = 3 },
    { name = "level12_inf_f398", kind = "function", index = 398, formals = 0, frame = 3 },
    { name = "level12_inf_f333", kind = "function", index = 333, formals = 0, frame = 3 },
    { name = "level12_inf_f395", kind = "function", index = 395, formals = 0, frame = 3 },
    { name = "level12_inf_f296", kind = "function", index = 296, formals = 0, frame = 3 },
    { name = "level12_inf_f327", kind = "function", index = 327, formals = 0, frame = 3 },
    { name = "level12_inf_f328", kind = "function", index = 328, formals = 0, frame = 3 },
    { name = "level12_inf_f74", kind = "function", index = 74, formals = 0, frame = 3 },
    { name = "level12_inf_f80", kind = "function", index = 80, formals = 0, frame = 3 },
    { name = "level12_inf_f112", kind = "function", index = 112, formals = 0, frame = 3 },
    { name = "level12_inf_f175", kind = "function", index = 175, formals = 0, frame = 3 },
    { name = "level12_inf_f208", kind = "function", index = 208, formals = 0, frame = 3 },
    { name = "level12_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level12_inf_f1027", kind = "function", index = 1027, formals = 0, frame = 3 },
    { name = "level12_inf_f250", kind = "function", index = 250, formals = 0, frame = 3 },
    { name = "level12_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level12_inf_f66", kind = "function", index = 66, formals = 0, frame = 3 },
    { name = "level12_inf_f375", kind = "function", index = 375, formals = 0, frame = 3 },
    { name = "level12_inf_f87", kind = "function", index = 87, formals = 0, frame = 3 },
    { name = "level12_inf_f229", kind = "function", index = 229, formals = 0, frame = 3 },
    { name = "level12_inf_f111", kind = "function", index = 111, formals = 0, frame = 3 },
    { name = "level12_inf_f358", kind = "function", index = 358, formals = 0, frame = 3 },
    { name = "level12_inf_f51", kind = "function", index = 51, formals = 0, frame = 3 },
    { name = "level12_inf_f226", kind = "function", index = 226, formals = 0, frame = 3 },
    { name = "level12_inf_f38", kind = "function", index = 38, formals = 0, frame = 3 },
    { name = "level12_inf_f36", kind = "function", index = 36, formals = 0, frame = 3 },
    { name = "level12_inf_f131", kind = "function", index = 131, formals = 0, frame = 3 },
    { name = "level12_inf_f85", kind = "function", index = 85, formals = 0, frame = 3 },
    { name = "level12_inf_f117", kind = "function", index = 117, formals = 0, frame = 3 },
    { name = "level12_inf_f35", kind = "function", index = 35, formals = 0, frame = 3 },
    { name = "level12_inf_f188", kind = "function", index = 188, formals = 0, frame = 3 },
    { name = "level12_inf_f350", kind = "function", index = 350, formals = 0, frame = 3 },
    { name = "level12_inf_f343", kind = "function", index = 343, formals = 0, frame = 3 },
    { name = "level12_inf_f367", kind = "function", index = 367, formals = 0, frame = 3 },
    { name = "level12_inf_f331", kind = "function", index = 331, formals = 0, frame = 3 },
    { name = "level12_inf_f329", kind = "function", index = 329, formals = 0, frame = 3 },
    { name = "level12_inf_f138", kind = "function", index = 138, formals = 0, frame = 3 },
    { name = "level12_inf_f290", kind = "function", index = 290, formals = 0, frame = 3 },
    { name = "level12_inf_f52", kind = "function", index = 52, formals = 0, frame = 3 },
    { name = "level12_inf_f41", kind = "function", index = 41, formals = 0, frame = 3 },
    { name = "level12_inf_f82", kind = "function", index = 82, formals = 0, frame = 3 },
    { name = "level12_inf_f258", kind = "function", index = 258, formals = 0, frame = 3 },
    { name = "level12_inf_f176", kind = "function", index = 176, formals = 0, frame = 3 },
    { name = "level12_inf_f106", kind = "function", index = 106, formals = 0, frame = 3 },
    { name = "level12_inf_f162", kind = "function", index = 162, formals = 0, frame = 3 },
    { name = "level12_inf_f369", kind = "function", index = 369, formals = 0, frame = 3 },
    { name = "level12_inf_f171", kind = "function", index = 171, formals = 0, frame = 3 },
    { name = "level12_inf_f108", kind = "function", index = 108, formals = 0, frame = 3 },
    { name = "level12_inf_f389", kind = "function", index = 389, formals = 0, frame = 3 },
    { name = "level12_inf_f37", kind = "function", index = 37, formals = 0, frame = 3 },
    { name = "level12_inf_f49", kind = "function", index = 49, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "PGAS",
    "DWIGHT.CPS",
    "PUMP.CPS",
    "PUMP1",
    "PUMP2",
    "PUMP3",
    "PUMP4",
    "PUMP5",
    "DWIGHT2",
    "DWIGHT3",
    "DWIGHT4",
    "DWIGHT1",
    "Dwight3",
    "Dwight2",
    "Dwight1",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [411] = 131,
    [412] = 18,
    [92] = 131,
    [248] = 131,
    [247] = 131,
    [243] = 64,
    [340] = 64,
    [371] = 64,
    [306] = 64,
    [338] = 1024,
    [337] = 64,
    [398] = 64,
    [333] = 64,
    [395] = 64,
    [296] = 64,
    [327] = 16389,
    [328] = 64,
    [74] = 64,
    [80] = 16385,
    [112] = 64,
    [175] = 131,
    [208] = 64,
    [1025] = 65535,
    [1027] = 65535,
    [250] = 64,
    [1026] = 65535,
    [66] = 64,
    [375] = 64,
    [87] = 64,
    [229] = 64,
    [111] = 64,
    [358] = 64,
    [51] = 64,
    [226] = 64,
    [38] = 64,
    [36] = 64,
    [131] = 64,
    [85] = 64,
    [117] = 64,
    [35] = 64,
    [188] = 64,
    [350] = 64,
    [343] = 64,
    [367] = 64,
    [331] = 64,
    [329] = 64,
    [138] = 64,
    [290] = 64,
    [52] = 64,
    [41] = 64,
    [82] = 64,
    [258] = 64,
    [176] = 64,
    [106] = 64,
    [162] = 64,
    [369] = 64,
    [171] = 64,
    [108] = 64,
    [389] = 64,
    [37] = 64,
    [49] = 64,
}

return M
