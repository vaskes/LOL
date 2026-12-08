-- Lands of Lore: the script LEVEL20.INF (the pack L20.PAK)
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
function M.level20_inf_main(a1, a2, a3, bp, sb, ra)
    local c1, c2
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L0012
        end
    -- 000C
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
            goto L0042
    -- 0012
    ::L0012::
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 38, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L0042
        end
    -- 0028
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
    -- 0042
    ::L0042::
    return RET
end

-- the subroutine at 0043
function M.level20_inf_sub_0043(a1, a2, bp, sb, ra)
    local c3
    local ctx = {}
    -- 0043
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c3 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c3) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L006B
        end
    -- 0053
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (35)) and 1 or 0))) == 0) then
            goto L0067
        end
    -- 005C
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 36, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 0067
    ::L0067::
    RET = i16(1)
    do
        return RET
    end
    -- 006B
    ::L006B::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (36)) and 1 or 0))) == 0) then
            goto L007F
        end
    -- 0074
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 35, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 007F
    ::L007F::
    RET = i16(0)
    return RET
end

-- the subroutine at 0083
function M.level20_inf_sub_0083(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 0083
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0092
        end
    -- 0089
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0092
    ::L0092::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00B1
        end
    -- 009C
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
            goto L00CA
    -- 00B1
    ::L00B1::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L00C5
        end
    -- 00B6
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L00CA
    -- 00C5
    ::L00C5::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 00CA
    ::L00CA::
    return RET
end

-- the subroutine at 00CB
function M.level20_inf_sub_00CB(a1, a2, a3, a4, a5, bp, sb, ra)
    local c4
    local ctx = {}
    -- 00CB
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c4 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, i16((RET) - (1)), a5, ctx))
    return RET
end

-- the subroutine at 00DD
function M.level20_inf_sub_00DD(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 00DD
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) == (a2)) and 1 or 0))) ~= 0) or ((((((i16((a2) & (240))) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L010F
        end
    -- 00EA
    a2 = i16(i16((a2) & (i16(~(240)))))
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L010F
        end
    -- 00FA
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, a1, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], a1, 128, 128, 8, i16((i16((a2) + (2))) & (3)), -1, -1, ctx))
    -- 010F
    ::L010F::
    return RET
end

-- the subroutine at 0110
function M.level20_inf_sub_0110(a1, a2, a3, bp, sb, ra)
    local c1, c2
    local ctx = {}
    -- 0110
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L0141
        end
    -- 0119
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0139
        end
    -- 011E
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
            goto L0141
    -- 0139
    ::L0139::
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    -- 0141
    ::L0141::
    return RET
end

-- the subroutine at 0142
function M.level20_inf_sub_0142(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(322)
    local c5
    local ctx = {}
    -- 0142
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0154
        end
    -- 014B
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 3, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0154
    ::L0154::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0170
        end
    -- 0164
    c5 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0170
    ::L0170::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L017C
        end
    -- 0175
    c5 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L0182
    -- 017C
    ::L017C::
    c5 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 0182
    ::L0182::
    if ((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L019D
        end
    -- 0193
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 019D
    ::L019D::
    if ((((((c5) == (245)) and 1 or 0))) == 0) then
            goto L01CD
        end
    -- 01A3
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L01B5
        end
    -- 01A8
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 01B5
    ::L01B5::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L01CC
        end
    -- 01BE
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c5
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
    -- 01CC
    ::L01CC::
            goto L01CE
    -- 01CD
    ::L01CD::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 01CE
    ::L01CE::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L01E5
        end
    -- 01D3
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L01DD
        end
    -- 01D8
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L01E5
    -- 01DD
    ::L01DD::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 01E5
    ::L01E5::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c5) == (a1)) and 1 or 0))) == 0) then
            goto L01F2
        end
    -- 01ED
    RET = i16(2)
    do
        return RET
    end
    -- 01F2
    ::L01F2::
    RET = i16(1)
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level20_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 01F9
    ctx = {}
    RET = i16(olol_testGameFlag(46, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0208
        end
    -- 0201
    ctx = {}
    RET = i16(olol_pitDrop(1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(46, 0, ctx))
    -- 0208
    ::L0208::
    ctx = {}
    RET = i16(olol_setMusicTrack(291, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level20_inf_f1025(bp, sb, ra)
    local v6, v7, v8
    local ctx = {}
    -- 0214
    v6 = M.level20_inf_sub_00CB(515, 128, 128, 0, 4, (bp - 7), bp, 542)
    -- 021E
    v7 = M.level20_inf_sub_00CB(173, 64, 196, 0, 4, (bp - 7), bp, 552)
    -- 0228
    v8 = M.level20_inf_sub_00CB(173, 196, 64, 0, 4, (bp - 7), bp, 562)
    -- 0232
    return RET
end

-- the function 333: the mask of the trigger 0x0040
function M.level20_inf_f333(bp, sb, ra)
    local ctx = {}
    -- 0235
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0240
        end
    -- 023B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 12, ctx))
    -- 0240
    ::L0240::
    return RET
end

-- the function 330: the mask of the trigger 0x0083
function M.level20_inf_f330(bp, sb, ra)
    local v9
    local ctx = {}
    -- 0242
    v9 = M.level20_inf_sub_0083(330, 329, 1, 18, 331, (bp - 7), bp, 588)
    -- 024C
    return RET
end

-- the function 334: the mask of the trigger 0x0083
function M.level20_inf_f334(bp, sb, ra)
    local v10
    local ctx = {}
    -- 024F
    v10 = M.level20_inf_sub_0083(334, 335, 3, 18, 333, (bp - 7), bp, 601)
    -- 0259
    return RET
end

-- the function 391: the mask of the trigger 0x0040
function M.level20_inf_f391(bp, sb, ra)
    local v11
    local ctx = {}
    -- 025C
    v11 = M.level20_inf_sub_0142(195, 423, 1, -2, 0, -1, (bp - 8), bp, 614)
    -- 0266
    if ((((((v11) == (2)) and 1 or 0))) == 0) then
            goto L0272
        end
    -- 026C
    ctx = {}
    RET = i16(olol_setWallType(391, 1, 68, ctx))
    -- 0272
    ::L0272::
    return RET
end

-- the function 550: the mask of the trigger 0x0040
function M.level20_inf_f550(bp, sb, ra)
    local v12
    local ctx = {}
    -- 0274
    v12 = M.level20_inf_sub_0142(197, 582, 3, -2, 0, -1, (bp - 8), bp, 638)
    -- 027E
    if ((((((v12) == (2)) and 1 or 0))) == 0) then
            goto L028A
        end
    -- 0284
    ctx = {}
    RET = i16(olol_setWallType(550, 3, 64, ctx))
    -- 028A
    ::L028A::
    return RET
end

-- the function 331: the mask of the trigger 0x0040
function M.level20_inf_f331(bp, sb, ra)
    local ctx = {}
    -- 028C
    ctx = {}
    RET = i16(olol_getWallType(364, 0, ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L02A1
        end
    -- 0296
    ctx = {}
    RET = i16(olol_updateBlockAnimations(300, 2, 30, 77, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
            goto L02BD
    -- 02A1
    ::L02A1::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 13, ctx))
    ctx = {}
    RET = i16(olol_getWallType(331, 1, ctx))
    if ((((((RET) == (57)) and 1 or 0))) == 0) then
            goto L02B7
        end
    -- 02B0
    ctx = {}
    RET = i16(olol_setWallType(331, 1, 56, ctx))
            goto L02BD
    -- 02B7
    ::L02B7::
    ctx = {}
    RET = i16(olol_setWallType(331, 1, 57, ctx))
    -- 02BD
    ::L02BD::
    return RET
end

-- the function 461: the mask of the trigger 0x0040
function M.level20_inf_f461(bp, sb, ra)
    local v13
    local ctx = {}
    -- 02BF
    v13 = M.level20_inf_sub_0142(-1, 493, 3, -2, 1, 0, (bp - 8), bp, 712)
    -- 02C8
    return RET
end

-- the function 526: the mask of the trigger 0x0040
function M.level20_inf_f526(bp, sb, ra)
    local v14
    local ctx = {}
    -- 02CB
    v14 = M.level20_inf_sub_0142(196, 493, 3, -2, 0, -1, (bp - 8), bp, 725)
    -- 02D5
    if ((((((v14) == (2)) and 1 or 0))) == 0) then
            goto L02E1
        end
    -- 02DB
    ctx = {}
    RET = i16(olol_setWallType(526, 0, 67, ctx))
    -- 02E1
    ::L02E1::
    return RET
end

-- the function 495: the mask of the trigger 0x0082
function M.level20_inf_f495(bp, sb, ra)
    local v15
    local ctx = {}
    -- 02E3
    v15 = M.level20_inf_sub_0110(495, 18, 495, (bp - 5), bp, 746)
    -- 02EA
    return RET
end

-- the function 559: the mask of the trigger 0x0040
function M.level20_inf_f559(bp, sb, ra)
    local v16
    local ctx = {}
    -- 02ED
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L02FE
        end
    -- 02F3
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    v16 = M.level20_inf_main(401, 18, 401, (bp - 5), bp, 765)
    -- 02FD
    -- 02FE
    ::L02FE::
    return RET
end

-- the function 465: the mask of the trigger 0x0082
function M.level20_inf_f465(bp, sb, ra)
    local v17
    local ctx = {}
    -- 0300
    v17 = M.level20_inf_sub_0110(465, 18, 465, (bp - 5), bp, 775)
    -- 0307
    return RET
end

-- the function 433: the mask of the trigger 0x0082
function M.level20_inf_f433(bp, sb, ra)
    local v18
    local ctx = {}
    -- 030A
    v18 = M.level20_inf_sub_0110(433, 18, 433, (bp - 5), bp, 785)
    -- 0311
    return RET
end

-- the function 431: the mask of the trigger 0x0082
function M.level20_inf_f431(bp, sb, ra)
    local v19
    local ctx = {}
    -- 0314
    v19 = M.level20_inf_sub_0110(431, 18, 431, (bp - 5), bp, 795)
    -- 031B
    return RET
end

-- the function 430: the mask of the trigger 0x0082
function M.level20_inf_f430(bp, sb, ra)
    local v20
    local ctx = {}
    -- 031E
    v20 = M.level20_inf_sub_0110(430, 18, 430, (bp - 5), bp, 805)
    -- 0325
    return RET
end

-- the function 401: the mask of the trigger 0x0082
function M.level20_inf_f401(bp, sb, ra)
    local v21
    local ctx = {}
    -- 0328
    v21 = M.level20_inf_sub_0110(401, 18, 401, (bp - 5), bp, 815)
    -- 032F
    return RET
end

-- the function 397: the mask of the trigger 0x0040
function M.level20_inf_f397(bp, sb, ra)
    local v22
    local ctx = {}
    -- 0332
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    v22 = M.level20_inf_main(495, 18, 495, (bp - 5), bp, 828)
    -- 033C
    return RET
end

-- the function 369: the mask of the trigger 0x0002
function M.level20_inf_f369(bp, sb, ra)
    local ctx = {}
    -- 033F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 11, ctx))
    return RET
end

-- the function 387: the mask of the trigger 0x019A
function M.level20_inf_f387(bp, sb, ra)
    local v23, v24, v25, v26
    local ctx = {}
    -- 0346
    v23 = M.level20_inf_sub_0043(387, 0, (bp - 4), bp, 843)
    -- 034B
    if ((((((((((v23) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0367
        end
    -- 0355
    v24 = M.level20_inf_sub_00DD(385, 3, (bp - 4), bp, 858)
    -- 035A
    v25 = M.level20_inf_sub_00DD(355, 0, (bp - 4), bp, 864)
    -- 0360
    v26 = M.level20_inf_sub_00DD(419, 2, (bp - 4), bp, 870)
    -- 0366
    -- 0367
    ::L0367::
    return RET
end

-- the function 355: the mask of the trigger 0x019A
function M.level20_inf_f355(bp, sb, ra)
    local v27, v28, v29
    local ctx = {}
    -- 0369
    v27 = M.level20_inf_sub_0043(355, 0, (bp - 4), bp, 878)
    -- 036E
    if ((((((((((v27) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0384
        end
    -- 0378
    v28 = M.level20_inf_sub_00DD(353, 3, (bp - 4), bp, 893)
    -- 037D
    v29 = M.level20_inf_sub_00DD(419, 2, (bp - 4), bp, 899)
    -- 0383
    -- 0384
    ::L0384::
    return RET
end

-- the function 323: the mask of the trigger 0x0040
function M.level20_inf_f323(bp, sb, ra)
    local ctx = {}
    -- 0386
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 356: the mask of the trigger 0x0040
function M.level20_inf_f356(bp, sb, ra)
    local ctx = {}
    -- 038D
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 354: the mask of the trigger 0x019A
function M.level20_inf_f354(bp, sb, ra)
    local v30, v31, v32, v33
    local ctx = {}
    -- 0394
    v30 = M.level20_inf_sub_0043(354, 0, (bp - 4), bp, 921)
    -- 0399
    if ((((((((((v30) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03B5
        end
    -- 03A3
    v31 = M.level20_inf_sub_00DD(418, 2, (bp - 4), bp, 936)
    -- 03A8
    v32 = M.level20_inf_sub_00DD(353, 3, (bp - 4), bp, 942)
    -- 03AE
    v33 = M.level20_inf_sub_00DD(355, 1, (bp - 4), bp, 948)
    -- 03B4
    -- 03B5
    ::L03B5::
    return RET
end

-- the function 322: the mask of the trigger 0x0040
function M.level20_inf_f322(bp, sb, ra)
    local ctx = {}
    -- 03B7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 353: the mask of the trigger 0x019A
function M.level20_inf_f353(bp, sb, ra)
    local v34, v35, v36, v37, v38, v39
    local ctx = {}
    -- 03BE
    v34 = M.level20_inf_sub_0043(353, 0, (bp - 4), bp, 963)
    -- 03C3
    if ((((((((((v34) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03FC
        end
    -- 03CD
    ctx = {}
    RET = i16(olol_testGameFlag(339, ctx))
    if ((RET) == 0) then
            goto L03E1
        end
    -- 03D4
    v35 = M.level20_inf_sub_00DD(449, 2, (bp - 4), bp, 985)
    -- 03D9
    v36 = M.level20_inf_sub_00DD(355, 1, (bp - 4), bp, 991)
    -- 03DF
            goto L03FC
    -- 03E1
    ::L03E1::
    v37 = M.level20_inf_sub_00DD(449, i16((2) | (240)), (bp - 4), bp, 1001)
    -- 03E9
    v38 = M.level20_inf_sub_00DD(355, i16((1) | (240)), (bp - 4), bp, 1010)
    -- 03F2
    v39 = M.level20_inf_sub_00DD(418, i16((2) | (240)), (bp - 4), bp, 1019)
    -- 03FB
    -- 03FC
    ::L03FC::
    return RET
end

-- the function 352: the mask of the trigger 0x0040
function M.level20_inf_f352(bp, sb, ra)
    local ctx = {}
    -- 03FE
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 385: the mask of the trigger 0x019A
function M.level20_inf_f385(bp, sb, ra)
    local v40, v41
    local ctx = {}
    -- 0405
    v40 = M.level20_inf_sub_0043(385, 0, (bp - 4), bp, 1034)
    -- 040A
    if ((((((((((v40) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L041A
        end
    -- 0414
    v41 = M.level20_inf_sub_00DD(449, 2, (bp - 4), bp, 1049)
    -- 0419
    -- 041A
    ::L041A::
    return RET
end

-- the function 384: the mask of the trigger 0x0040
function M.level20_inf_f384(bp, sb, ra)
    local ctx = {}
    -- 041C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 417: the mask of the trigger 0x019A
function M.level20_inf_f417(bp, sb, ra)
    local v42, v43, v44
    local ctx = {}
    -- 0423
    v42 = M.level20_inf_sub_0043(417, 0, (bp - 4), bp, 1064)
    -- 0428
    if ((((((((((v42) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L043E
        end
    -- 0432
    v43 = M.level20_inf_sub_00DD(449, 2, (bp - 4), bp, 1079)
    -- 0437
    v44 = M.level20_inf_sub_00DD(419, 1, (bp - 4), bp, 1085)
    -- 043D
    -- 043E
    ::L043E::
    return RET
end

-- the function 416: the mask of the trigger 0x0040
function M.level20_inf_f416(bp, sb, ra)
    local ctx = {}
    -- 0440
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 481: the mask of the trigger 0x0040
function M.level20_inf_f481(bp, sb, ra)
    local ctx = {}
    -- 0447
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 418: the mask of the trigger 0x019A
function M.level20_inf_f418(bp, sb, ra)
    local v45, v46, v47, v48
    local ctx = {}
    -- 044E
    v45 = M.level20_inf_sub_0043(418, 0, (bp - 4), bp, 1107)
    -- 0453
    if ((((((((((v45) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L046F
        end
    -- 045D
    v46 = M.level20_inf_sub_00DD(354, 0, (bp - 4), bp, 1122)
    -- 0462
    v47 = M.level20_inf_sub_00DD(417, 3, (bp - 4), bp, 1128)
    -- 0468
    v48 = M.level20_inf_sub_00DD(419, 1, (bp - 4), bp, 1134)
    -- 046E
    -- 046F
    ::L046F::
    return RET
end

-- the function 450: the mask of the trigger 0x0140
function M.level20_inf_f450(bp, sb, ra)
    local ctx = {}
    -- 0471
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L047C
        end
    -- 0476
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    do
        return RET
    end
    -- 047C
    ::L047C::
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((((((R[0]) == (256)) and 1 or 0))) ~= 0) and ((((((RET) == (236)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0491
        end
    -- 048B
    ctx = {}
    RET = i16(olol_setGameFlag(339, 1, ctx))
    do
        return RET
    end
    -- 0491
    ::L0491::
    return RET
end

-- the function 419: the mask of the trigger 0x019A
function M.level20_inf_f419(bp, sb, ra)
    local v49, v50, v51
    local ctx = {}
    -- 0493
    v49 = M.level20_inf_sub_0043(419, 0, (bp - 4), bp, 1176)
    -- 0498
    if ((((((((((v49) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04AE
        end
    -- 04A2
    v50 = M.level20_inf_sub_00DD(417, 3, (bp - 4), bp, 1191)
    -- 04A7
    v51 = M.level20_inf_sub_00DD(355, 0, (bp - 4), bp, 1197)
    -- 04AD
    -- 04AE
    ::L04AE::
    return RET
end

-- the function 451: the mask of the trigger 0x0040
function M.level20_inf_f451(bp, sb, ra)
    local ctx = {}
    -- 04B0
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 386: the mask of the trigger 0x019A
function M.level20_inf_f386(bp, sb, ra)
    local v52, v53, v54, v55
    local ctx = {}
    -- 04B7
    v52 = M.level20_inf_sub_0043(386, 0, (bp - 4), bp, 1212)
    -- 04BC
    if ((((((((((v52) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04D8
        end
    -- 04C6
    v53 = M.level20_inf_sub_00DD(354, 0, (bp - 4), bp, 1227)
    -- 04CB
    v54 = M.level20_inf_sub_00DD(385, 3, (bp - 4), bp, 1233)
    -- 04D1
    v55 = M.level20_inf_sub_00DD(418, 2, (bp - 4), bp, 1239)
    -- 04D7
    -- 04D8
    ::L04D8::
    return RET
end

-- the function 420: the mask of the trigger 0x0040
function M.level20_inf_f420(bp, sb, ra)
    local ctx = {}
    -- 04DA
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 237: the mask of the trigger 0x0040
function M.level20_inf_f237(bp, sb, ra)
    local ctx = {}
    -- 04E1
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    return RET
end

-- the function 268: the mask of the trigger 0x018A
function M.level20_inf_f268(bp, sb, ra)
    local c57, v56
    local ctx = {}
    -- 04E6
    v56 = M.level20_inf_sub_0043(268, 0, (bp - 4), bp, 1259)
    -- 04EB
    c57 = ((((v56) == (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(237, 2, ctx))
    if ((((((c57) ~= 0) and ((((((RET) == (46)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0517
        end
    -- 04FA
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0517
        end
    -- 0504
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 261, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 261, 128, 128, 8, 1, -1, -1, ctx))
    -- 0517
    ::L0517::
    return RET
end

-- the function 235: the mask of the trigger 0x0040
function M.level20_inf_f235(bp, sb, ra)
    local ctx = {}
    -- 0519
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    return RET
end

-- the function 266: the mask of the trigger 0x018A
function M.level20_inf_f266(bp, sb, ra)
    local c57, v58
    local ctx = {}
    -- 051E
    v58 = M.level20_inf_sub_0043(266, 0, (bp - 4), bp, 1315)
    -- 0523
    c57 = ((((v58) == (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(235, 2, ctx))
    if ((((((c57) ~= 0) and ((((((RET) == (50)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L054F
        end
    -- 0532
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L054F
        end
    -- 053C
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 261, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 261, 128, 128, 8, 1, -1, -1, ctx))
    -- 054F
    ::L054F::
    return RET
end

-- the function 233: the mask of the trigger 0x0040
function M.level20_inf_f233(bp, sb, ra)
    local ctx = {}
    -- 0551
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    return RET
end

-- the function 264: the mask of the trigger 0x018A
function M.level20_inf_f264(bp, sb, ra)
    local c57, v59
    local ctx = {}
    -- 0556
    v59 = M.level20_inf_sub_0043(264, 0, (bp - 4), bp, 1371)
    -- 055B
    c57 = ((((v59) == (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(233, 2, ctx))
    if ((((((c57) ~= 0) and ((((((RET) == (52)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0587
        end
    -- 056A
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0587
        end
    -- 0574
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 261, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 261, 128, 128, 8, 1, -1, -1, ctx))
    -- 0587
    ::L0587::
    return RET
end

-- the function 231: the mask of the trigger 0x0040
function M.level20_inf_f231(bp, sb, ra)
    local ctx = {}
    -- 0589
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    return RET
end

-- the function 262: the mask of the trigger 0x018A
function M.level20_inf_f262(bp, sb, ra)
    local c57, v60
    local ctx = {}
    -- 058E
    v60 = M.level20_inf_sub_0043(262, 0, (bp - 4), bp, 1427)
    -- 0593
    c57 = ((((v60) == (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(231, 2, ctx))
    if ((((((c57) ~= 0) and ((((((RET) == (56)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L05BF
        end
    -- 05A2
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L05BF
        end
    -- 05AC
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 261, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 261, 128, 128, 8, 1, -1, -1, ctx))
    -- 05BF
    ::L05BF::
    return RET
end

-- the function 260: the mask of the trigger 0x0040
function M.level20_inf_f260(bp, sb, ra)
    local ctx = {}
    -- 05C1
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 226: the mask of the trigger 0x000A
function M.level20_inf_f226(bp, sb, ra)
    local v61
    local ctx = {}
    -- 05C8
    ctx = {}
    RET = i16(olol_getWallType(226, 0, ctx))
    if ((((((((((RET) == (0)) and 1 or 0))) ~= 0) and ((((((R[0]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L05F4
        end
    -- 05D6
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L05F3
        end
    -- 05E0
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 193, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 193, 128, 128, 8, 1, -1, -1, ctx))
    -- 05F3
    ::L05F3::
    do
        return RET
    end
    -- 05F4
    ::L05F4::
    v61 = M.level20_inf_sub_0043(226, 100, (bp - 4), bp, 1529)
    -- 05F9
    if ((((((v61) == (2)) and 1 or 0))) == 0) then
            goto L061C
        end
    -- 05FF
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L061C
        end
    -- 0609
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 193, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 193, 128, 128, 8, 1, -1, -1, ctx))
    -- 061C
    ::L061C::
    return RET
end

-- the function 194: the mask of the trigger 0x0002
function M.level20_inf_f194(bp, sb, ra)
    local ctx = {}
    -- 061E
    ctx = {}
    RET = i16(olol_getWallType(226, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L063E
        end
    -- 0628
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_characterSkillTest(1, ctx))
    R[7] = i16(RET)
    if ((((((-1) < (R[7])) and 1 or 0))) == 0) then
            goto L063E
        end
    -- 0633
    ctx = {}
    RET = i16(olol_setWallType(226, -1, 35, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 6, ctx))
    -- 063E
    ::L063E::
    return RET
end

-- the function 258: the mask of the trigger 0x0002
function M.level20_inf_f258(bp, sb, ra)
    local ctx = {}
    -- 0640
    ctx = {}
    RET = i16(olol_getWallType(226, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0660
        end
    -- 064A
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_characterSkillTest(1, ctx))
    R[7] = i16(RET)
    if ((((((-1) < (R[7])) and 1 or 0))) == 0) then
            goto L0660
        end
    -- 0655
    ctx = {}
    RET = i16(olol_setWallType(226, -1, 35, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 5, ctx))
    -- 0660
    ::L0660::
    return RET
end

-- the function 192: the mask of the trigger 0x0040
function M.level20_inf_f192(bp, sb, ra)
    local ctx = {}
    -- 0662
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 132: the mask of the trigger 0x018A
function M.level20_inf_f132(bp, sb, ra)
    local v62
    local ctx = {}
    -- 0669
    ctx = {}
    RET = i16(olol_getWallType(132, 0, ctx))
    if ((((((((((RET) == (0)) and 1 or 0))) ~= 0) and ((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (128)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L069A
        end
    -- 067C
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0699
        end
    -- 0686
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 134, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 134, 128, 128, 8, 3, -1, -1, ctx))
    -- 0699
    ::L0699::
    do
        return RET
    end
    -- 069A
    ::L069A::
    v62 = M.level20_inf_sub_0043(132, 0, (bp - 4), bp, 1695)
    -- 069F
    if ((((((v62) == (2)) and 1 or 0))) == 0) then
            goto L06C2
        end
    -- 06A5
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L06C2
        end
    -- 06AF
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 134, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 134, 128, 128, 8, 3, -1, -1, ctx))
    -- 06C2
    ::L06C2::
    return RET
end

-- the function 131: the mask of the trigger 0x0002
function M.level20_inf_f131(bp, sb, ra)
    local ctx = {}
    -- 06C4
    ctx = {}
    RET = i16(olol_getWallType(132, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L06E4
        end
    -- 06CE
    ctx = {}
    ctx[1] = -45
    RET = i16(olol_characterSkillTest(1, ctx))
    R[7] = i16(RET)
    if ((((((-1) < (R[7])) and 1 or 0))) == 0) then
            goto L06E4
        end
    -- 06D9
    ctx = {}
    RET = i16(olol_setWallType(132, -1, 35, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 8, ctx))
    -- 06E4
    ::L06E4::
    return RET
end

-- the function 133: the mask of the trigger 0x0002
function M.level20_inf_f133(bp, sb, ra)
    local ctx = {}
    -- 06E6
    ctx = {}
    RET = i16(olol_getWallType(132, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0706
        end
    -- 06F0
    ctx = {}
    ctx[1] = -45
    RET = i16(olol_characterSkillTest(1, ctx))
    R[7] = i16(RET)
    if ((((((-1) < (R[7])) and 1 or 0))) == 0) then
            goto L0706
        end
    -- 06FB
    ctx = {}
    RET = i16(olol_setWallType(132, -1, 35, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 7, ctx))
    -- 0706
    ::L0706::
    return RET
end

-- the function 100: the mask of the trigger 0x0002
function M.level20_inf_f100(bp, sb, ra)
    local ctx = {}
    -- 0708
    ctx = {}
    RET = i16(olol_getWallType(132, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0728
        end
    -- 0712
    ctx = {}
    ctx[1] = -45
    RET = i16(olol_characterSkillTest(1, ctx))
    R[7] = i16(RET)
    if ((((((-1) < (R[7])) and 1 or 0))) == 0) then
            goto L0728
        end
    -- 071D
    ctx = {}
    RET = i16(olol_setWallType(132, -1, 35, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 6, ctx))
    -- 0728
    ::L0728::
    return RET
end

-- the function 135: the mask of the trigger 0x0040
function M.level20_inf_f135(bp, sb, ra)
    local ctx = {}
    -- 072A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 4, ctx))
    return RET
end

-- the function 196: the mask of the trigger 0x0002
function M.level20_inf_f196(bp, sb, ra)
    local ctx = {}
    -- 0731
    ctx = {}
    RET = i16(olol_getWallType(197, 0, ctx))
    if ((((((RET) ~= (77)) and 1 or 0))) == 0) then
            goto L0744
        end
    -- 073B
    ctx = {}
    RET = i16(olol_setWallType(197, -1, 77, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 0744
    ::L0744::
    return RET
end

-- the function 165: the mask of the trigger 0x0002
function M.level20_inf_f165(bp, sb, ra)
    local ctx = {}
    -- 0746
    ctx = {}
    RET = i16(olol_getWallType(197, 0, ctx))
    if ((((((RET) ~= (77)) and 1 or 0))) == 0) then
            goto L0759
        end
    -- 0750
    ctx = {}
    RET = i16(olol_setWallType(197, -1, 77, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 0759
    ::L0759::
    return RET
end

-- the function 166: the mask of the trigger 0x0040
function M.level20_inf_f166(bp, sb, ra)
    local v63
    local ctx = {}
    -- 075B
    v63 = M.level20_inf_sub_0142(172, 197, 1, 0, 0, -1, (bp - 8), bp, 1893)
    -- 0765
    if ((((((v63) == (2)) and 1 or 0))) == 0) then
            goto L0771
        end
    -- 076B
    ctx = {}
    RET = i16(olol_setWallType(166, 2, 70, ctx))
    -- 0771
    ::L0771::
    return RET
end

-- the function 137: the mask of the trigger 0x0012
function M.level20_inf_f137(bp, sb, ra)
    local F = M.frame(1907)
    local c64, c65
    local ctx = {}
    -- 0773
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L077F
        end
    -- 077D
    do
        return RET
    end
    -- 077F
    ::L077F::
    ctx = {}
    RET = i16(olol_findAssignedMonster(105, -1, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (-1)) and 1 or 0))) == 0) then
            goto L078C
        end
    -- 078A
    do
        return RET
    end
    -- 078C
    ::L078C::
    c64 = F.l1
    c65 = F.l1
    ctx = {}
    RET = i16(olol_getMonsterStat(F.l1, 0, ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L07B6
        end
    -- 0795
    ctx = {}
    ctx[1] = c65
    RET = i16(olol_playDialogueTalkText(0, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(c65, 3, 1, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(c65, 3, 2, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(c65, 0, 7, ctx))
    -- 07B6
    ::L07B6::
    return RET
end

-- the function 584: the mask of the trigger 0x0083
function M.level20_inf_f584(bp, sb, ra)
    local v66
    local ctx = {}
    -- 07B9
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    v66 = M.level20_inf_sub_0083(584, 583, 1, 21, 586, (bp - 7), bp, 1991)
    -- 07C7
    return RET
end

-- the function 494: the mask of the trigger 0x0002
function M.level20_inf_f494(bp, sb, ra)
    local ctx = {}
    -- 07CA
    ctx = {}
    RET = i16(olol_getWallType(526, 0, ctx))
    if ((((((RET) ~= (67)) and 1 or 0))) == 0) then
            goto L07D9
        end
    -- 07D4
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(493, -1, ctx))
    -- 07D9
    ::L07D9::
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
    { name = "level20_inf_main", kind = "main", index = -1, formals = 3, frame = 3 },
    { name = "level20_inf_sub_0043", kind = "subroutine", index = 67, formals = 2, frame = 3 },
    { name = "level20_inf_sub_0083", kind = "subroutine", index = 131, formals = 5, frame = 3 },
    { name = "level20_inf_sub_00CB", kind = "subroutine", index = 203, formals = 5, frame = 3 },
    { name = "level20_inf_sub_00DD", kind = "subroutine", index = 221, formals = 2, frame = 3 },
    { name = "level20_inf_sub_0110", kind = "subroutine", index = 272, formals = 3, frame = 3 },
    { name = "level20_inf_sub_0142", kind = "subroutine", index = 322, formals = 6, frame = 3 },
    { name = "level20_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level20_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level20_inf_f333", kind = "function", index = 333, formals = 0, frame = 3 },
    { name = "level20_inf_f330", kind = "function", index = 330, formals = 0, frame = 3 },
    { name = "level20_inf_f334", kind = "function", index = 334, formals = 0, frame = 3 },
    { name = "level20_inf_f391", kind = "function", index = 391, formals = 0, frame = 3 },
    { name = "level20_inf_f550", kind = "function", index = 550, formals = 0, frame = 3 },
    { name = "level20_inf_f331", kind = "function", index = 331, formals = 0, frame = 3 },
    { name = "level20_inf_f461", kind = "function", index = 461, formals = 0, frame = 3 },
    { name = "level20_inf_f526", kind = "function", index = 526, formals = 0, frame = 3 },
    { name = "level20_inf_f495", kind = "function", index = 495, formals = 0, frame = 3 },
    { name = "level20_inf_f559", kind = "function", index = 559, formals = 0, frame = 3 },
    { name = "level20_inf_f465", kind = "function", index = 465, formals = 0, frame = 3 },
    { name = "level20_inf_f433", kind = "function", index = 433, formals = 0, frame = 3 },
    { name = "level20_inf_f431", kind = "function", index = 431, formals = 0, frame = 3 },
    { name = "level20_inf_f430", kind = "function", index = 430, formals = 0, frame = 3 },
    { name = "level20_inf_f401", kind = "function", index = 401, formals = 0, frame = 3 },
    { name = "level20_inf_f397", kind = "function", index = 397, formals = 0, frame = 3 },
    { name = "level20_inf_f369", kind = "function", index = 369, formals = 0, frame = 3 },
    { name = "level20_inf_f387", kind = "function", index = 387, formals = 0, frame = 3 },
    { name = "level20_inf_f355", kind = "function", index = 355, formals = 0, frame = 3 },
    { name = "level20_inf_f323", kind = "function", index = 323, formals = 0, frame = 3 },
    { name = "level20_inf_f356", kind = "function", index = 356, formals = 0, frame = 3 },
    { name = "level20_inf_f354", kind = "function", index = 354, formals = 0, frame = 3 },
    { name = "level20_inf_f322", kind = "function", index = 322, formals = 0, frame = 3 },
    { name = "level20_inf_f353", kind = "function", index = 353, formals = 0, frame = 3 },
    { name = "level20_inf_f352", kind = "function", index = 352, formals = 0, frame = 3 },
    { name = "level20_inf_f385", kind = "function", index = 385, formals = 0, frame = 3 },
    { name = "level20_inf_f384", kind = "function", index = 384, formals = 0, frame = 3 },
    { name = "level20_inf_f417", kind = "function", index = 417, formals = 0, frame = 3 },
    { name = "level20_inf_f416", kind = "function", index = 416, formals = 0, frame = 3 },
    { name = "level20_inf_f481", kind = "function", index = 481, formals = 0, frame = 3 },
    { name = "level20_inf_f418", kind = "function", index = 418, formals = 0, frame = 3 },
    { name = "level20_inf_f450", kind = "function", index = 450, formals = 0, frame = 3 },
    { name = "level20_inf_f419", kind = "function", index = 419, formals = 0, frame = 3 },
    { name = "level20_inf_f451", kind = "function", index = 451, formals = 0, frame = 3 },
    { name = "level20_inf_f386", kind = "function", index = 386, formals = 0, frame = 3 },
    { name = "level20_inf_f420", kind = "function", index = 420, formals = 0, frame = 3 },
    { name = "level20_inf_f237", kind = "function", index = 237, formals = 0, frame = 3 },
    { name = "level20_inf_f268", kind = "function", index = 268, formals = 0, frame = 3 },
    { name = "level20_inf_f235", kind = "function", index = 235, formals = 0, frame = 3 },
    { name = "level20_inf_f266", kind = "function", index = 266, formals = 0, frame = 3 },
    { name = "level20_inf_f233", kind = "function", index = 233, formals = 0, frame = 3 },
    { name = "level20_inf_f264", kind = "function", index = 264, formals = 0, frame = 3 },
    { name = "level20_inf_f231", kind = "function", index = 231, formals = 0, frame = 3 },
    { name = "level20_inf_f262", kind = "function", index = 262, formals = 0, frame = 3 },
    { name = "level20_inf_f260", kind = "function", index = 260, formals = 0, frame = 3 },
    { name = "level20_inf_f226", kind = "function", index = 226, formals = 0, frame = 3 },
    { name = "level20_inf_f194", kind = "function", index = 194, formals = 0, frame = 3 },
    { name = "level20_inf_f258", kind = "function", index = 258, formals = 0, frame = 3 },
    { name = "level20_inf_f192", kind = "function", index = 192, formals = 0, frame = 3 },
    { name = "level20_inf_f132", kind = "function", index = 132, formals = 0, frame = 3 },
    { name = "level20_inf_f131", kind = "function", index = 131, formals = 0, frame = 3 },
    { name = "level20_inf_f133", kind = "function", index = 133, formals = 0, frame = 3 },
    { name = "level20_inf_f100", kind = "function", index = 100, formals = 0, frame = 3 },
    { name = "level20_inf_f135", kind = "function", index = 135, formals = 0, frame = 3 },
    { name = "level20_inf_f196", kind = "function", index = 196, formals = 0, frame = 3 },
    { name = "level20_inf_f165", kind = "function", index = 165, formals = 0, frame = 3 },
    { name = "level20_inf_f166", kind = "function", index = 166, formals = 0, frame = 3 },
    { name = "level20_inf_f137", kind = "function", index = 137, formals = 0, frame = 3 },
    { name = "level20_inf_f584", kind = "function", index = 584, formals = 0, frame = 3 },
    { name = "level20_inf_f494", kind = "function", index = 494, formals = 0, frame = 3 },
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
    [333] = 64,
    [330] = 131,
    [334] = 131,
    [391] = 64,
    [550] = 64,
    [331] = 64,
    [461] = 64,
    [526] = 64,
    [495] = 130,
    [559] = 64,
    [465] = 130,
    [433] = 130,
    [431] = 130,
    [430] = 130,
    [401] = 130,
    [397] = 64,
    [369] = 2,
    [387] = 410,
    [355] = 410,
    [323] = 64,
    [356] = 64,
    [354] = 410,
    [322] = 64,
    [353] = 410,
    [352] = 64,
    [385] = 410,
    [384] = 64,
    [417] = 410,
    [416] = 64,
    [481] = 64,
    [418] = 410,
    [450] = 320,
    [419] = 410,
    [451] = 64,
    [386] = 410,
    [420] = 64,
    [237] = 64,
    [268] = 394,
    [235] = 64,
    [266] = 394,
    [233] = 64,
    [264] = 394,
    [231] = 64,
    [262] = 394,
    [260] = 64,
    [226] = 10,
    [194] = 2,
    [258] = 2,
    [192] = 64,
    [132] = 394,
    [131] = 2,
    [133] = 2,
    [100] = 2,
    [135] = 64,
    [196] = 2,
    [165] = 2,
    [166] = 64,
    [137] = 18,
    [584] = 131,
    [494] = 2,
}

return M
