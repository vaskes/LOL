-- Lands of Lore: the script LEVEL13.INF (the pack L13.PAK)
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
function M.level13_inf_main(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(0)
    local c1, c2
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    F.l2 = i16(i16((RET) - (1)))
    c1 = F.l2
    c2 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = (F.l3 or 0)
    ctx[3] = F.l2
    ctx[4] = (F.l1 or 0)
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, F.l2, a5, ctx))
    F.l1 = i16(RET)
    return RET
end

-- the subroutine at 0018
function M.level13_inf_sub_0018(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(24)
    local c1, c2
    local ctx = {}
    -- 0018
    ctx = {}
    RET = i16(olol_rollDice(1, 7, ctx))
    F.l2 = i16(i16((RET) - (1)))
    c1 = F.l2
    c2 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = (F.l3 or 0)
    ctx[3] = F.l2
    ctx[4] = (F.l1 or 0)
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, F.l2, a5, ctx))
    F.l1 = i16(RET)
    return RET
end

-- the subroutine at 0030
function M.level13_inf_sub_0030(a1, a2, a3, bp, sb, ra)
    local c3, c4
    local ctx = {}
    -- 0030
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L0042
        end
    -- 003C
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
            goto L0072
    -- 0042
    ::L0042::
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 38, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L0072
        end
    -- 0058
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
    -- 0072
    ::L0072::
    return RET
end

-- the subroutine at 0073
function M.level13_inf_sub_0073(a1, a2, a3, a4, bp, sb, ra)
    local c5
    local ctx = {}
    -- 0073
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0085
        end
    -- 0079
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 0085
    ::L0085::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L00C4
        end
    -- 008A
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    if ((((((a2) ~= (13)) and 1 or 0))) == 0) then
            goto L00A2
        end
    -- 0097
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_delay(90, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c5 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L00C4
    -- 00A2
    ::L00A2::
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
    -- 00C4
    ::L00C4::
    return RET
end

-- the subroutine at 00C5
function M.level13_inf_sub_00C5(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 00C5
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L00D4
        end
    -- 00CB
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 00D4
    ::L00D4::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00F3
        end
    -- 00DE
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
            goto L010C
    -- 00F3
    ::L00F3::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0107
        end
    -- 00F8
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L010C
    -- 0107
    ::L0107::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 010C
    ::L010C::
    return RET
end

-- the subroutine at 010D
function M.level13_inf_sub_010D(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 010D
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0123
        end
    -- 0115
    if ((((((a1) == (-1)) and 1 or 0))) == 0) then
            goto L011C
        end
    -- 011A
    a1 = i16(5)
    -- 011C
    ::L011C::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, a1, ctx))
    do
        return RET
    end
    -- 0123
    ::L0123::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (a4)) and 1 or 0))) == 0) then
            goto L0142
        end
    -- 012C
    ctx = {}
    RET = i16(olol_getWallFlags(a2, a3, ctx))
    R[7] = i16(RET)
    if ((i16((R[7]) & (0))) == 0) then
            goto L013C
        end
    -- 0137
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 6, ctx))
    -- 013C
    ::L013C::
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
            goto L015B
    -- 0142
    ::L0142::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (245)) and 1 or 0))) == 0) then
            goto L0156
        end
    -- 014C
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
            goto L015B
    -- 0156
    ::L0156::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 7, ctx))
    -- 015B
    ::L015B::
    return RET
end

-- the subroutine at 015C
function M.level13_inf_sub_015C(a1, a2, a3, bp, sb, ra)
    local c3, c4
    local ctx = {}
    -- 015C
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L018E
        end
    -- 0165
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0174
        end
    -- 016B
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a2, a3, 1, 0, 1, ctx))
            goto L018E
    -- 0174
    ::L0174::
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
    -- 018E
    ::L018E::
    return RET
end

-- the subroutine at 018F
function M.level13_inf_sub_018F(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(399)
    local c6, c7, c8
    local ctx = {}
    -- 018F
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L019C
        end
    -- 0198
    RET = i16(0)
    do
        return RET
    end
    -- 019C
    ::L019C::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c6 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L02B5
        end
    -- 01A8
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c6) == (56)) and 1 or 0))) ~= 0) or ((((((c6) == (59)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L026C
        end
    -- 01BA
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L0206
        end
    -- 01C0
    if ((a4) == 0) then
            goto L01F9
        end
    -- 01C3
    c7 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L01E5
        end
    -- 01CC
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c6) == (56)) and 1 or 0))) == 0) then
            goto L01DA
        end
    -- 01D4
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 57, ctx))
            goto L01DF
    -- 01DA
    ::L01DA::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    -- 01DF
    ::L01DF::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L01F4
    -- 01E5
    ::L01E5::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c7
    ctx[5] = c6
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 01F4
    ::L01F4::
    RET = i16(0)
    do
        return RET
    end
    -- 01F9
    ::L01F9::
    c7 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c7
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0206
    ::L0206::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L0228
        end
    -- 020B
    c7 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c6) == (56)) and 1 or 0))) == 0) then
            goto L021A
        end
    -- 0214
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 57, ctx))
            goto L021F
    -- 021A
    ::L021A::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    -- 021F
    ::L021F::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0228
    ::L0228::
    c7 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L023C
        end
    -- 0232
    ctx = {}
    ctx[1] = c7
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 023C
    ::L023C::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c6) == (56)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0257
        end
    -- 024C
    ctx = {}
    ctx[1] = c7
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L025D
    -- 0257
    ::L0257::
    ctx = {}
    ctx[1] = c7
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    -- 025D
    ::L025D::
    if ((((((0) < (c7)) and 1 or 0))) == 0) then
            goto L0267
        end
    -- 0262
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0267
    ::L0267::
    RET = i16(0)
    do
        return RET
    end
    -- 026C
    ::L026C::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L027B
        end
    -- 0271
    c7 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c6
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
    -- 027B
    ::L027B::
    c7 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L029C
        end
    -- 0286
    if ((((((c6) == (57)) and 1 or 0))) == 0) then
            goto L0292
        end
    -- 028B
    ctx = {}
    ctx[1] = c7
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L0298
    -- 0292
    ::L0292::
    ctx = {}
    ctx[1] = c7
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 0298
    ::L0298::
    RET = i16(0)
    do
        return RET
    end
    -- 029C
    ::L029C::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L02A9
        end
    -- 02A3
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L02B0
    -- 02A9
    ::L02A9::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 02B0
    ::L02B0::
    RET = i16(R[7])
    do
        return RET
    end
    -- 02B5
    ::L02B5::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L032D
        end
    -- 02BB
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L032D
        end
    -- 02C4
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L0303
        end
    -- 02D1
    if ((((((c6) == (56)) and 1 or 0))) == 0) then
            goto L02F4
        end
    -- 02D6
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L02EA
        end
    -- 02DB
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L02F3
    -- 02EA
    ::L02EA::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 59, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 02F3
    ::L02F3::
            goto L0302
    -- 02F4
    ::L02F4::
    if ((((((c6) == (57)) and 1 or 0))) == 0) then
            goto L0302
        end
    -- 02F9
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0302
    ::L0302::
            goto L030F
    -- 0303
    ::L0303::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 030F
    ::L030F::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c8 = ((((RET) ~= (56)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c8) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L032A
        end
    -- 0320
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L032D
    -- 032A
    ::L032A::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 032D
    ::L032D::
    RET = i16(0)
    return RET
end

-- the subroutine at 0333
function M.level13_inf_sub_0333(bp, sb, ra)
    local v9
    local ctx = {}
    -- 0333
    v9 = M.level13_inf_sub_018F(560, 0, -1, 1, 10, 1, 2, 2, 0, -1, (bp - 12), bp, 832)
    -- 0340
    R[7] = i16(v9)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L034F
        end
    -- 0348
    ctx = {}
    RET = i16(olol_createHandItem(154, 0, 0, ctx))
    do
        return RET
    end
    -- 034F
    ::L034F::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L035A
        end
    -- 0354
    ctx = {}
    RET = i16(olol_createHandItem(61, 0, 0, ctx))
    do
        return RET
    end
    -- 035A
    ::L035A::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level13_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 035C
    ctx = {}
    RET = i16(olol_loadSoundFile(288, ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(288, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((90) * (60)), ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level13_inf_f1025(bp, sb, ra)
    local v10, v11, v12, v13
    local ctx = {}
    -- 0372
    v10 = M.level13_inf_main(101, 192, 192, 0, 4, (bp - 7), bp, 891)
    -- 037B
    v11 = M.level13_inf_main(101, 64, 192, 0, 4, (bp - 7), bp, 900)
    -- 0384
    v12 = M.level13_inf_main(246, 64, 192, 0, 4, (bp - 7), bp, 910)
    -- 038E
    v13 = M.level13_inf_main(246, 192, 192, 0, 4, (bp - 7), bp, 921)
    -- 0399
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level13_inf_f1026(bp, sb, ra)
    local v14
    local ctx = {}
    -- 039C
    ctx = {}
    RET = i16(olol_getWallType(372, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L03AF
        end
    -- 03A6
    v14 = M.level13_inf_sub_0018(338, 64, 64, 2, 4, (bp - 7), bp, 942)
    -- 03AE
    -- 03AF
    ::L03AF::
    return RET
end

-- the function 143: the mask of the trigger 0x0083
function M.level13_inf_f143(bp, sb, ra)
    local v15
    local ctx = {}
    -- 03B1
    v15 = M.level13_inf_sub_00C5(143, 111, 2, 12, 207, (bp - 7), bp, 954)
    -- 03BA
    return RET
end

-- the function 81: the mask of the trigger 0x0040
function M.level13_inf_f81(bp, sb, ra)
    local v16
    local ctx = {}
    -- 03BD
    v16 = M.level13_inf_sub_010D(-1, 49, 3, 173, (bp - 6), bp, 964)
    -- 03C4
    return RET
end

-- the function 52: the mask of the trigger 0x0082
function M.level13_inf_f52(bp, sb, ra)
    local v17
    local ctx = {}
    -- 03C7
    v17 = M.level13_inf_sub_015C(52, 14, 180, (bp - 5), bp, 973)
    -- 03CD
    return RET
end

-- the function 83: the mask of the trigger 0x0040
function M.level13_inf_f83(bp, sb, ra)
    local v18, v19
    local ctx = {}
    -- 03D0
    ctx = {}
    RET = i16(olol_getWallType(83, 1, ctx))
    if ((((((RET) == (28)) and 1 or 0))) == 0) then
            goto L043D
        end
    -- 03D9
    ctx = {}
    RET = i16(olol_setWallType(52, -1, 38, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(52, 52, 13, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_getWallType(21, 2, ctx))
    if ((((((RET) == (32)) and 1 or 0))) == 0) then
            goto L0416
        end
    -- 03EF
    ctx = {}
    RET = i16(olol_getWallType(85, 0, ctx))
    if ((((((RET) == (32)) and 1 or 0))) == 0) then
            goto L040C
        end
    -- 03F8
    ctx = {}
    RET = i16(olol_setWallType(116, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(116, 0, ctx))
    v18 = M.level13_inf_main(116, 128, 128, 3, 4, (bp - 7), bp, 1034)
    -- 040A
            goto L0415
    -- 040C
    ::L040C::
    ctx = {}
    RET = i16(olol_setWallType(116, -1, 44, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(116, 1, ctx))
    -- 0415
    ::L0415::
            goto L043C
    -- 0416
    ::L0416::
    ctx = {}
    RET = i16(olol_getWallType(85, 0, ctx))
    if ((((((RET) == (31)) and 1 or 0))) == 0) then
            goto L0433
        end
    -- 041F
    ctx = {}
    RET = i16(olol_setWallType(116, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(116, 0, ctx))
    v19 = M.level13_inf_sub_0018(116, 128, 128, 3, 4, (bp - 7), bp, 1073)
    -- 0431
            goto L043C
    -- 0433
    ::L0433::
    ctx = {}
    RET = i16(olol_setWallType(116, -1, 44, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(116, 1, ctx))
    -- 043C
    ::L043C::
            goto L0442
    -- 043D
    ::L043D::
    ctx = {}
    RET = i16(olol_setWallType(52, -1, 0, ctx))
    -- 0442
    ::L0442::
    return RET
end

-- the function 53: the mask of the trigger 0x0002
function M.level13_inf_f53(bp, sb, ra)
    local ctx = {}
    -- 0444
    ctx = {}
    RET = i16(olol_setWallType(52, -1, 0, ctx))
    return RET
end

-- the function 116: the mask of the trigger 0x0083
function M.level13_inf_f116(bp, sb, ra)
    local c8, v20, v21
    local ctx = {}
    -- 044B
    ctx = {}
    RET = i16(olol_getWallType(116, 0, ctx))
    if ((((((RET) == (44)) and 1 or 0))) == 0) then
            goto L049C
        end
    -- 0454
    ctx = {}
    RET = i16(olol_getWallType(21, 2, ctx))
    c8 = ((((RET) == (32)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(85, 0, ctx))
    if ((((((c8) ~= 0) and ((((((RET) == (31)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L046E
        end
    -- 0465
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c8 = RET
    v20 = M.level13_inf_sub_0073(116, 12, 246, c8, (bp - 6), bp, 1133)
    -- 046D
    -- 046E
    ::L046E::
    ctx = {}
    RET = i16(olol_getWallType(21, 2, ctx))
    c8 = ((((RET) == (31)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(85, 0, ctx))
    if ((((((c8) ~= 0) and ((((((RET) == (32)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L049C
        end
    -- 047F
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    R[7] = i16(i16((RET) + (4)))
    -- 0488
    ::L0488::
    if ((R[7]) == 0) then
            goto L0493
        end
    -- 048B
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    R[7] = i16(i16((R[7]) - (1)))
            goto L0488
    -- 0493
    ::L0493::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c8 = RET
    v21 = M.level13_inf_sub_0073(116, 14, 332, c8, (bp - 6), bp, 1179)
    -- 049B
    -- 049C
    ::L049C::
    return RET
end

-- the function 227: the mask of the trigger 0x0083
function M.level13_inf_f227(bp, sb, ra)
    local v22
    local ctx = {}
    -- 049E
    v22 = M.level13_inf_sub_00C5(227, 259, 0, 14, 323, (bp - 7), bp, 1192)
    -- 04A8
    return RET
end

-- the function 324: the mask of the trigger 0x0040
function M.level13_inf_f324(bp, sb, ra)
    local v23
    local ctx = {}
    -- 04AB
    v23 = M.level13_inf_sub_010D(-1, 323, 2, 174, (bp - 6), bp, 1203)
    -- 04B3
    return RET
end

-- the function 355: the mask of the trigger 0x0082
function M.level13_inf_f355(bp, sb, ra)
    local v24
    local ctx = {}
    -- 04B6
    v24 = M.level13_inf_sub_015C(355, 14, 483, (bp - 5), bp, 1213)
    -- 04BD
    return RET
end

-- the function 356: the mask of the trigger 0x0040
function M.level13_inf_f356(bp, sb, ra)
    local v25
    local ctx = {}
    -- 04C0
    v25 = M.level13_inf_sub_0030(355, 14, 483, (bp - 5), bp, 1223)
    -- 04C7
    return RET
end

-- the function 293: the mask of the trigger 0x018A
function M.level13_inf_f293(bp, sb, ra)
    local c8
    local ctx = {}
    -- 04CA
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c8 = ((((RET) == (293)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(293, ctx))
    if ((((((c8) ~= 0) or ((((((0) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04F6
        end
    -- 04DC
    ctx = {}
    RET = i16(olol_getWallType(372, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L04F5
        end
    -- 04E6
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(340, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(372, -1, 1, ctx))
    -- 04F5
    ::L04F5::
            goto L050F
    -- 04F6
    ::L04F6::
    ctx = {}
    RET = i16(olol_getWallType(372, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L050F
        end
    -- 0500
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(340, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(372, -1, 0, ctx))
    -- 050F
    ::L050F::
    return RET
end

-- the function 400: the mask of the trigger 0x0040
function M.level13_inf_f400(bp, sb, ra)
    local ctx = {}
    -- 0511
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 1, ctx))
    return RET
end

-- the function 343: the mask of the trigger 0x0040
function M.level13_inf_f343(bp, sb, ra)
    local ctx = {}
    -- 0518
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0527
        end
    -- 0520
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 5, ctx))
    do
        return RET
    end
    -- 0527
    ::L0527::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (174)) and 1 or 0))) == 0) then
            goto L054C
        end
    -- 0531
    ctx = {}
    RET = i16(olol_getWallType(375, 1, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0541
        end
    -- 053B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 6, ctx))
            goto L054B
    -- 0541
    ::L0541::
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(375, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 054B
    ::L054B::
            goto L0565
    -- 054C
    ::L054C::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (245)) and 1 or 0))) == 0) then
            goto L0560
        end
    -- 0556
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
            goto L0565
    -- 0560
    ::L0560::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 7, ctx))
    -- 0565
    ::L0565::
    return RET
end

-- the function 313: the mask of the trigger 0x0040
function M.level13_inf_f313(bp, sb, ra)
    local v26
    local ctx = {}
    -- 0567
    v26 = M.level13_inf_sub_0030(314, 14, 442, (bp - 5), bp, 1390)
    -- 056E
    return RET
end

-- the function 314: the mask of the trigger 0x0082
function M.level13_inf_f314(bp, sb, ra)
    local v27
    local ctx = {}
    -- 0571
    v27 = M.level13_inf_sub_015C(314, 14, 442, (bp - 5), bp, 1400)
    -- 0578
    return RET
end

-- the function 378: the mask of the trigger 0x0100
function M.level13_inf_f378(bp, sb, ra)
    local ctx = {}
    -- 057B
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (346)) and 1 or 0))) == 0) then
            goto L05A2
        end
    -- 0585
    ctx = {}
    RET = i16(olol_getWallType(314, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05A2
        end
    -- 058F
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_setWallType(314, -1, 38, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(314, 14, 442, 0, 0, 1, ctx))
    -- 05A2
    ::L05A2::
    return RET
end

-- the function 282: the mask of the trigger 0x0080
function M.level13_inf_f282(bp, sb, ra)
    local ctx = {}
    -- 05A4
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (174)) and 1 or 0))) == 0) then
            goto L05C7
        end
    -- 05AE
    ctx = {}
    RET = i16(olol_getWallType(314, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L05C7
        end
    -- 05B8
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_setWallType(314, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(316, -1, 0, ctx))
    -- 05C7
    ::L05C7::
    return RET
end

-- the function 316: the mask of the trigger 0x0082
function M.level13_inf_f316(bp, sb, ra)
    local v28
    local ctx = {}
    -- 05C9
    v28 = M.level13_inf_sub_015C(316, 14, 444, (bp - 5), bp, 1488)
    -- 05D0
    return RET
end

-- the function 349: the mask of the trigger 0x0040
function M.level13_inf_f349(bp, sb, ra)
    local v29
    local ctx = {}
    -- 05D3
    ctx = {}
    RET = i16(olol_testGameFlag(268, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05EA
        end
    -- 05DC
    v29 = M.level13_inf_sub_0030(316, 14, 444, (bp - 5), bp, 1507)
    -- 05E3
    ctx = {}
    RET = i16(olol_setGameFlag(268, 1, ctx))
            goto L05EF
    -- 05EA
    ::L05EA::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 8, ctx))
    -- 05EF
    ::L05EF::
    ctx = {}
    RET = i16(olol_setWallType(349, 3, 32, ctx))
    return RET
end

-- the function 294: the mask of the trigger 0x0040
function M.level13_inf_f294(bp, sb, ra)
    local ctx = {}
    -- 05F7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 2, ctx))
    return RET
end

-- the function 560: the mask of the trigger 0x0040
function M.level13_inf_f560(bp, sb, ra)
    local v30
    local ctx = {}
    -- 05FE
    v30 = M.level13_inf_sub_0333((bp - 2), bp, 1536)
    -- 0600
    return RET
end

-- the function 528: the mask of the trigger 0x0400
function M.level13_inf_f528(bp, sb, ra)
    local v31
    local ctx = {}
    -- 0602
    v31 = M.level13_inf_sub_0333((bp - 2), bp, 1540)
    -- 0604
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
    { name = "level13_inf_main", kind = "main", index = -1, formals = 5, frame = 3 },
    { name = "level13_inf_sub_0018", kind = "subroutine", index = 24, formals = 5, frame = 3 },
    { name = "level13_inf_sub_0030", kind = "subroutine", index = 48, formals = 3, frame = 3 },
    { name = "level13_inf_sub_0073", kind = "subroutine", index = 115, formals = 4, frame = 3 },
    { name = "level13_inf_sub_00C5", kind = "subroutine", index = 197, formals = 5, frame = 3 },
    { name = "level13_inf_sub_010D", kind = "subroutine", index = 269, formals = 4, frame = 3 },
    { name = "level13_inf_sub_015C", kind = "subroutine", index = 348, formals = 3, frame = 3 },
    { name = "level13_inf_sub_018F", kind = "subroutine", index = 399, formals = 10, frame = 3 },
    { name = "level13_inf_sub_0333", kind = "subroutine", index = 819, formals = 0, frame = 3 },
    { name = "level13_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level13_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level13_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level13_inf_f143", kind = "function", index = 143, formals = 0, frame = 3 },
    { name = "level13_inf_f81", kind = "function", index = 81, formals = 0, frame = 3 },
    { name = "level13_inf_f52", kind = "function", index = 52, formals = 0, frame = 3 },
    { name = "level13_inf_f83", kind = "function", index = 83, formals = 0, frame = 3 },
    { name = "level13_inf_f53", kind = "function", index = 53, formals = 0, frame = 3 },
    { name = "level13_inf_f116", kind = "function", index = 116, formals = 0, frame = 3 },
    { name = "level13_inf_f227", kind = "function", index = 227, formals = 0, frame = 3 },
    { name = "level13_inf_f324", kind = "function", index = 324, formals = 0, frame = 3 },
    { name = "level13_inf_f355", kind = "function", index = 355, formals = 0, frame = 3 },
    { name = "level13_inf_f356", kind = "function", index = 356, formals = 0, frame = 3 },
    { name = "level13_inf_f293", kind = "function", index = 293, formals = 0, frame = 3 },
    { name = "level13_inf_f400", kind = "function", index = 400, formals = 0, frame = 3 },
    { name = "level13_inf_f343", kind = "function", index = 343, formals = 0, frame = 3 },
    { name = "level13_inf_f313", kind = "function", index = 313, formals = 0, frame = 3 },
    { name = "level13_inf_f314", kind = "function", index = 314, formals = 0, frame = 3 },
    { name = "level13_inf_f378", kind = "function", index = 378, formals = 0, frame = 3 },
    { name = "level13_inf_f282", kind = "function", index = 282, formals = 0, frame = 3 },
    { name = "level13_inf_f316", kind = "function", index = 316, formals = 0, frame = 3 },
    { name = "level13_inf_f349", kind = "function", index = 349, formals = 0, frame = 3 },
    { name = "level13_inf_f294", kind = "function", index = 294, formals = 0, frame = 3 },
    { name = "level13_inf_f560", kind = "function", index = 560, formals = 0, frame = 3 },
    { name = "level13_inf_f528", kind = "function", index = 528, formals = 0, frame = 3 },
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
    [1025] = 65535,
    [1026] = 65535,
    [143] = 131,
    [81] = 64,
    [52] = 130,
    [83] = 64,
    [53] = 2,
    [116] = 131,
    [227] = 131,
    [324] = 64,
    [355] = 130,
    [356] = 64,
    [293] = 394,
    [400] = 64,
    [343] = 64,
    [313] = 64,
    [314] = 130,
    [378] = 256,
    [282] = 128,
    [316] = 130,
    [349] = 64,
    [294] = 64,
    [560] = 64,
    [528] = 1024,
}

return M
