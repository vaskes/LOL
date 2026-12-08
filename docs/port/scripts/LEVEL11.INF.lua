-- Lands of Lore: the script LEVEL11.INF (the pack L11.PAK)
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
function M.level11_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    return RET
end

-- the subroutine at 0024
function M.level11_inf_sub_0024(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(36)
    local c1, c2, c3
    local ctx = {}
    -- 0024
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c1 = F.l1
    c2 = F.l1
    ctx = {}
    ctx[1] = 0
    ctx[2] = (F.l2 or 0)
    ctx[3] = F.l1
    ctx[4] = sb
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, F.l1, a5, ctx))
    F.l2 = i16(RET)
    c3 = F.l2
    RET = i16(F.l2)
    return RET
end

-- the subroutine at 0040
function M.level11_inf_sub_0040(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(64)
    local c4, c5
    local ctx = {}
    -- 0040
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c4 = F.l1
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    F.l2 = i16(RET)
    if ((((((F.l2) == (1)) and 1 or 0))) == 0) then
            goto L0061
        end
    -- 0056
    c5 = F.l2
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = F.l2
    ctx[4] = c4
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, c4, a5, ctx))
    -- 0061
    ::L0061::
    if ((((((F.l2) == (2)) and 1 or 0))) == 0) then
            goto L0072
        end
    -- 0066
    c5 = F.l2
    ctx = {}
    ctx[1] = 2
    ctx[2] = 1
    ctx[3] = 0
    ctx[4] = F.l2
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, c4, a5, ctx))
    -- 0072
    ::L0072::
    return RET
end

-- the subroutine at 0074
function M.level11_inf_sub_0074(a1, bp, sb, ra)
    local F = M.frame(116)
    local c2, c6
    local ctx = {}
    -- 0074
    ctx = {}
    RET = i16(olol_getCharacterStat(a1, 8, 0, ctx))
    F.l1 = i16(RET)
    c6 = F.l1
    c2 = F.l1
    ctx = {}
    RET = i16(olol_setCharacterStat(a1, 7, 0, F.l1, ctx))
    return RET
end

-- the subroutine at 0084
function M.level11_inf_sub_0084(a1, a2, a3, bp, sb, ra)
    local F = M.frame(132)
    local c10, c5, c7, c8, c9, p12, v11
    local ctx = {}
    -- 0084
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L008F
        end
    -- 008D
    do
        return RET
    end
    -- 008F
    ::L008F::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (75)) and 1 or 0))) == 0) then
            goto L00C1
        end
    -- 009A
    c7 = F.l1
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 67, 218, 88, ctx))
    if ((((((((((R[7]) ~= (0)) and 1 or 0))) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L00BF
        end
    -- 00AC
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if (((((i16((RET) & (4))) == 0) and 1 or 0)) == 0) then
            goto L00BF
        end
    -- 00B6
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 74, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(106, ctx))
    -- 00BF
    ::L00BF::
    do
        return RET
    end
    -- 00C1
    ::L00C1::
    c8 = ((((F.l1) == (74)) and 1 or 0))
    c9 = F.l1
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(193, 47, 209, 62, ctx))
    if ((((((c8) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0119
        end
    -- 00D0
    if ((((((a3) == (2)) and 1 or 0))) == 0) then
            goto L00DB
        end
    -- 00D5
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 76, ctx))
    p12 = (F.l2 or 0)
            goto L0117
    -- 00DB
    ::L00DB::
    ctx = {}
    RET = i16(olol_shakeScene(6, 2, 2, ctx))
    ctx = {}
    RET = i16(olol_shakeScene(2, 6, 4, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 75, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_shakeScene(2, 6, 5, ctx))
    ctx = {}
    RET = i16(olol_shakeScene(17, 4, 3, ctx))
    ctx = {}
    RET = i16(olol_shakeScene(8, 3, 2, ctx))
    ctx = {}
    RET = i16(olol_getNextActiveCharacter(1, ctx))
    F.l2 = i16(RET)
    -- 0101
    ::L0101::
    if ((((((F.l2) ~= (-1)) and 1 or 0))) == 0) then
            goto L0110
        end
    -- 0106
    c8 = F.l2
    c10 = F.l2
    v11 = M.level11_inf_sub_0074(c8, (bp - 5), bp, 265)
    -- 0109
    ctx = {}
    RET = i16(olol_getNextActiveCharacter(0, ctx))
    F.l2 = i16(RET)
            goto L0101
    -- 0110
    ::L0110::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_healCharacter(-1, 300, 1, 1, ctx))
    p12 = c5
    -- 0117
    ::L0117::
    do
        return RET
    end
    -- 0119
    ::L0119::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 67, 218, 88, ctx))
    if ((((((((((c9) == (76)) and 1 or 0))) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0133
        end
    -- 0128
    ctx = {}
    RET = i16(olol_playSoundEffect(101, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(60, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 75, ctx))
    -- 0133
    ::L0133::
    return RET
end

-- the subroutine at 0135
function M.level11_inf_sub_0135(a1, a2, bp, sb, ra)
    local F = M.frame(309)
    local c13, c14, c15
    local ctx = {}
    -- 0135
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c13 = i16((RET) - (27))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    F.l1 = i16(i16((c13) + (RET)))
    c14 = F.l1
    c15 = F.l1
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(a1, a2, F.l1, 6, ctx))
    return RET
end

-- the subroutine at 0153
function M.level11_inf_sub_0153(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 0153
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0162
        end
    -- 0159
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0162
    ::L0162::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0181
        end
    -- 016C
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
            goto L019A
    -- 0181
    ::L0181::
    if ((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (64)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0195
        end
    -- 018A
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L019A
    -- 0195
    ::L0195::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 019A
    ::L019A::
    return RET
end

-- the subroutine at 019B
function M.level11_inf_sub_019B(bp, sb, ra)
    local ctx = {}
    -- 019B
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L01CE
        end
    -- 01A0
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (211)) and 1 or 0))) == 0) then
            goto L01B9
        end
    -- 01AD
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(181, ctx))
    ctx = {}
    RET = i16(olol_createHandItem(212, 0, 0, ctx))
    do
        return RET
    end
    -- 01B9
    ::L01B9::
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 16, ctx))
    if ((i16((RET) & (4))) == 0) then
            goto L01CC
        end
    -- 01C2
    ctx = {}
    RET = i16(olol_placeMoveLevelItem(R[2], 11, 620, 64, 64, 0, ctx))
            goto L01CD
    -- 01CC
    ::L01CC::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 01CD
    ::L01CD::
    do
        return RET
    end
    -- 01CE
    ::L01CE::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L01EB
        end
    -- 01D3
    ctx = {}
    RET = i16(olol_testGameFlag(418, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L01E9
        end
    -- 01DB
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 92, ctx))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, 2000, -32768, 0, 2, ctx))
    -- 01E9
    ::L01E9::
    do
        return RET
    end
    -- 01EB
    ::L01EB::
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 16, ctx))
    if ((i16((RET) & (4))) == 0) then
            goto L01FE
        end
    -- 01F4
    ctx = {}
    RET = i16(olol_placeMoveLevelItem(R[2], 11, 620, 64, 64, 0, ctx))
            goto L0201
    -- 01FE
    ::L01FE::
    ctx = {}
    RET = i16(olol_deleteLevelItem(R[2], ctx))
    -- 0201
    ::L0201::
    return RET
end

-- the subroutine at 0214
function M.level11_inf_sub_0214(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 0214
    ctx = {}
    RET = i16(olol_testGameFlag(a1, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0225
        end
    -- 021C
    ctx = {}
    RET = i16(olol_setGameFlag(a1, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(a3, 0, a2, ctx))
    -- 0225
    ::L0225::
    return RET
end

-- the subroutine at 0226
function M.level11_inf_sub_0226(a1, a2, a3, a4, bp, sb, ra)
    local v16
    local ctx = {}
    -- 0226
    ctx = {}
    ctx[1] = i16((a3) - (25))
    RET = i16(olol_characterSkillTest(1, ctx))
    R[7] = i16(RET)
    if ((((((-1) < (R[7])) and 1 or 0))) == 0) then
            goto L0239
        end
    -- 0233
    v16 = M.level11_inf_sub_0214(a1, a2, a4, (bp - 5), bp, 568)
    -- 0238
    -- 0239
    ::L0239::
    return RET
end

-- the subroutine at 023A
function M.level11_inf_sub_023A(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(570)
    local c17, c18, c19, c7, c9
    local ctx = {}
    -- 023A
    ctx = {}
    RET = i16(olol_getNextActiveCharacter(1, ctx))
    F.l1 = i16(RET)
    -- 0240
    ::L0240::
    if ((((((F.l1) ~= (-1)) and 1 or 0))) == 0) then
            goto L029B
        end
    -- 0245
    c17 = F.l1
    c9 = F.l1
    ctx = {}
    RET = i16(olol_checkPartyForItemType(F.l1, 225, 1, ctx))
    c18 = ((((RET) ~= (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((c18) ~= 0) and ((((((a2) >= (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0295
        end
    -- 0259
    if ((a4) == 0) then
            goto L0269
        end
    -- 025C
    ctx = {}
    RET = i16(olol_rollDice(a4, a5, ctx))
    c19 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(c9, RET, -32768, 0, 2, ctx))
    -- 0269
    ::L0269::
    if ((((((a3) == (i16(shl((1), (7))))) and 1 or 0))) == 0) then
            goto L027F
        end
    -- 0270
    ctx = {}
    RET = i16(olol_paralyzePoisonCharacter(c9, i16(shl((1), (7))), i16((i16(shl((1), (3)))) | (i16(shl((1), (7))))), 100, 0, ctx))
    -- 027F
    ::L027F::
    if ((((((a3) == (i16(shl((1), (12))))) and 1 or 0))) == 0) then
            goto L0295
        end
    -- 0286
    ctx = {}
    RET = i16(olol_paralyzePoisonCharacter(c9, i16(shl((1), (12))), i16((i16(shl((1), (3)))) | (i16(shl((1), (12))))), 100, 0, ctx))
    -- 0295
    ::L0295::
    ctx = {}
    RET = i16(olol_getNextActiveCharacter(0, ctx))
    F.l1 = i16(RET)
            goto L0240
    -- 029B
    ::L029B::
    c7 = F.l1
    ctx = {}
    RET = i16(olol_drawCharPortrait(-1, ctx))
    ctx = {}
    ctx[1] = c7
    RET = i16(olol_playDialogueText(91, ctx))
    return RET
end

-- the subroutine at 02A3
function M.level11_inf_sub_02A3(bp, sb, ra)
    local ctx = {}
    -- 02A3
    R[7] = i16(0)
    -- 02A5
    ::L02A5::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L02AF
        end
    -- 02AA
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L02A5
    -- 02AF
    ::L02AF::
    return RET
end

-- the subroutine at 02B0
function M.level11_inf_sub_02B0(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(688)
    local c13, c4, c5
    local ctx = {}
    -- 02B0
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L02BD
        end
    -- 02B9
    RET = i16(0)
    do
        return RET
    end
    -- 02BD
    ::L02BD::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L03BA
        end
    -- 02C9
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c4) == (56)) and 1 or 0))) ~= 0) or ((((((c4) == (66)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0373
        end
    -- 02DB
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L0327
        end
    -- 02E1
    if ((a4) == 0) then
            goto L031A
        end
    -- 02E4
    c5 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0306
        end
    -- 02ED
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c4) == (56)) and 1 or 0))) == 0) then
            goto L02FB
        end
    -- 02F5
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 57, ctx))
            goto L0300
    -- 02FB
    ::L02FB::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    -- 0300
    ::L0300::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0315
    -- 0306
    ::L0306::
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
    -- 0315
    ::L0315::
    RET = i16(0)
    do
        return RET
    end
    -- 031A
    ::L031A::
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
    -- 0327
    ::L0327::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L0349
        end
    -- 032C
    c5 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c4) == (56)) and 1 or 0))) == 0) then
            goto L033B
        end
    -- 0335
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 57, ctx))
            goto L0340
    -- 033B
    ::L033B::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    -- 0340
    ::L0340::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0349
    ::L0349::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((c4) == (56)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L035F
        end
    -- 0355
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 80, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0364
    -- 035F
    ::L035F::
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 81, ctx))
    -- 0364
    ::L0364::
    if ((((((0) < (c5)) and 1 or 0))) == 0) then
            goto L036E
        end
    -- 0369
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 036E
    ::L036E::
    RET = i16(0)
    do
        return RET
    end
    -- 0373
    ::L0373::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0382
        end
    -- 0378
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
    -- 0382
    ::L0382::
    c5 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L03A1
        end
    -- 038D
    if ((((((c4) == (57)) and 1 or 0))) == 0) then
            goto L0398
        end
    -- 0392
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 82, ctx))
            goto L039D
    -- 0398
    ::L0398::
    ctx = {}
    ctx[1] = c5
    RET = i16(olol_playCharacterScriptChat(1, 0, 83, ctx))
    -- 039D
    ::L039D::
    RET = i16(0)
    do
        return RET
    end
    -- 03A1
    ::L03A1::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L03AE
        end
    -- 03A8
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L03B5
    -- 03AE
    ::L03AE::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 03B5
    ::L03B5::
    RET = i16(R[7])
    do
        return RET
    end
    -- 03BA
    ::L03BA::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L042D
        end
    -- 03C0
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L042D
        end
    -- 03C9
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L0408
        end
    -- 03D6
    if ((((((c4) == (56)) and 1 or 0))) == 0) then
            goto L03F9
        end
    -- 03DB
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L03EF
        end
    -- 03E0
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L03F8
    -- 03EF
    ::L03EF::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 66, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 03F8
    ::L03F8::
            goto L0407
    -- 03F9
    ::L03F9::
    if ((((((c4) == (57)) and 1 or 0))) == 0) then
            goto L0407
        end
    -- 03FE
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 58, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0407
    ::L0407::
            goto L040F
    -- 0408
    ::L0408::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    -- 040F
    ::L040F::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c13 = ((((RET) ~= (56)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c13) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L042A
        end
    -- 0420
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L042D
    -- 042A
    ::L042A::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 042D
    ::L042D::
    RET = i16(0)
    return RET
end

-- the subroutine at 0433
function M.level11_inf_sub_0433(bp, sb, ra)
    local F = M.frame(1075)
    local c19, c4, v20, v21
    local ctx = {}
    -- 0433
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    v20 = M.level11_inf_sub_02B0(321, 2, -1, 1, -17, 0, 2, 2, 993, 273, (bp - 13), bp, 1098)
    -- 044A
    R[7] = i16(v20)
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    if ((((((((((c4) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L046E
        end
    -- 045B
    v21 = M.level11_inf_main((bp - 3), bp, 1117)
    -- 045D
    ctx = {}
    RET = i16(olol_rollDice(1, 10, ctx))
    c19 = i16((RET) + (4))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (4)), -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 046E
    ::L046E::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L047A
        end
    -- 0473
    ctx = {}
    RET = i16(olol_createHandItem(50, 0, 0, ctx))
    do
        return RET
    end
    -- 047A
    ::L047A::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0487
        end
    -- 047F
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    do
        return RET
    end
    -- 0487
    ::L0487::
    return RET
end

-- the subroutine at 0489
function M.level11_inf_sub_0489(bp, sb, ra)
    local F = M.frame(1161)
    local c19, c4, v22, v23
    local ctx = {}
    -- 0489
    ctx = {}
    RET = i16(olol_getWallType(992, 2, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    v22 = M.level11_inf_sub_02B0(577, 0, -1, 1, -20, 0, 2, 3, 992, 272, (bp - 13), bp, 1184)
    -- 04A0
    R[7] = i16(v22)
    ctx = {}
    RET = i16(olol_getWallType(992, 2, ctx))
    if ((((((((((c4) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04C4
        end
    -- 04B1
    v23 = M.level11_inf_main((bp - 3), bp, 1203)
    -- 04B3
    ctx = {}
    RET = i16(olol_rollDice(1, 10, ctx))
    c19 = i16((RET) + (4))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (4)), -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 04C4
    ::L04C4::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L04D0
        end
    -- 04C9
    ctx = {}
    RET = i16(olol_createHandItem(31, 0, 0, ctx))
    do
        return RET
    end
    -- 04D0
    ::L04D0::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L04DD
        end
    -- 04D5
    ctx = {}
    RET = i16(olol_createHandItem(228, 0, 0, ctx))
    do
        return RET
    end
    -- 04DD
    ::L04DD::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0501
        end
    -- 04E2
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L04F3
        end
    -- 04EC
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L04F9
    -- 04F3
    ::L04F3::
    ctx = {}
    RET = i16(olol_createHandItem(216, 0, 0, ctx))
    -- 04F9
    ::L04F9::
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    do
        return RET
    end
    -- 0501
    ::L0501::
    return RET
end

-- the subroutine at 0503
function M.level11_inf_sub_0503(bp, sb, ra)
    local F = M.frame(1283)
    local p24, p25, p26, p27, p28, p29, p30, p31
    local ctx = {}
    -- 0503
    ctx = {}
    RET = i16(olol_testGameFlag(277, ctx))
    if ((RET) == 0) then
            goto L0510
        end
    -- 050B
    F.l1 = i16(1)
    F.l2 = i16(123)
    p24 = F.l1
    p25 = F.l2
            goto L0514
    -- 0510
    ::L0510::
    F.l1 = i16(23)
    F.l2 = i16(42)
    p24 = F.l1
    p25 = F.l2
    -- 0514
    ::L0514::
    ctx = {}
    RET = i16(olol_copyRegion(p24, p25, i16((112) + (23)), 42, 14, 34, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(278, ctx))
    if ((RET) == 0) then
            goto L052C
        end
    -- 0527
    F.l1 = i16(18)
    F.l2 = i16(123)
    p26 = F.l1
    p27 = F.l2
            goto L0530
    -- 052C
    ::L052C::
    F.l1 = i16(40)
    F.l2 = i16(42)
    p26 = F.l1
    p27 = F.l2
    -- 0530
    ::L0530::
    ctx = {}
    RET = i16(olol_copyRegion(p26, p27, i16((112) + (40)), 42, 13, 33, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(279, ctx))
    if ((RET) == 0) then
            goto L0548
        end
    -- 0543
    F.l1 = i16(38)
    F.l2 = i16(123)
    p28 = F.l1
    p29 = F.l2
            goto L054C
    -- 0548
    ::L0548::
    F.l1 = i16(60)
    F.l2 = i16(42)
    p28 = F.l1
    p29 = F.l2
    -- 054C
    ::L054C::
    ctx = {}
    RET = i16(olol_copyRegion(p28, p29, i16((112) + (60)), 42, 10, 29, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(280, ctx))
    if ((RET) == 0) then
            goto L0564
        end
    -- 055F
    F.l1 = i16(53)
    F.l2 = i16(123)
    p30 = F.l1
    p31 = F.l2
            goto L0568
    -- 0564
    ::L0564::
    F.l1 = i16(75)
    F.l2 = i16(41)
    p30 = F.l1
    p31 = F.l2
    -- 0568
    ::L0568::
    ctx = {}
    RET = i16(olol_copyRegion(p30, p31, i16((112) + (75)), 41, 17, 20, 2, 0, ctx))
    return RET
end

-- the subroutine at 0576
function M.level11_inf_sub_0576(bp, sb, ra)
    local F = M.frame(1398)
    local p32, p33, p34, p35, p36, p37
    local ctx = {}
    -- 0576
    ctx = {}
    RET = i16(olol_testGameFlag(275, ctx))
    if ((RET) == 0) then
            goto L0583
        end
    -- 057E
    F.l1 = i16(1)
    F.l2 = i16(121)
    p32 = F.l1
    p33 = F.l2
            goto L0587
    -- 0583
    ::L0583::
    F.l1 = i16(101)
    F.l2 = i16(58)
    p32 = F.l1
    p33 = F.l2
    -- 0587
    ::L0587::
    ctx = {}
    RET = i16(olol_copyRegion(p32, p33, i16((112) + (101)), 58, 8, 29, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(274, ctx))
    if ((RET) == 0) then
            goto L059F
        end
    -- 059A
    F.l1 = i16(13)
    F.l2 = i16(121)
    p34 = F.l1
    p35 = F.l2
            goto L05A3
    -- 059F
    ::L059F::
    F.l1 = i16(121)
    F.l2 = i16(56)
    p34 = F.l1
    p35 = F.l2
    -- 05A3
    ::L05A3::
    ctx = {}
    RET = i16(olol_copyRegion(p34, p35, i16((112) + (121)), 56, 9, 41, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(276, ctx))
    if ((RET) == 0) then
            goto L05BB
        end
    -- 05B6
    F.l1 = i16(23)
    F.l2 = i16(121)
    p36 = F.l1
    p37 = F.l2
            goto L05C0
    -- 05BB
    ::L05BB::
    F.l1 = i16(136)
    F.l2 = i16(56)
    p36 = F.l1
    p37 = F.l2
    -- 05C0
    ::L05C0::
    ctx = {}
    RET = i16(olol_copyRegion(p36, p37, i16((112) + (136)), 56, 29, 32, 2, 0, ctx))
    return RET
end

-- the subroutine at 05CF
function M.level11_inf_sub_05CF(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 05CF
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a4, 1, 0, a3, 0, ctx))
    if ((((((a2) == (1)) and 1 or 0))) == 0) then
            goto L05F6
        end
    -- 05F2
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 05F6
    ::L05F6::
    if ((((((a2) == (2)) and 1 or 0))) == 0) then
            goto L05FF
        end
    -- 05FB
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    -- 05FF
    ::L05FF::
    return RET
end

-- the subroutine at 0600
function M.level11_inf_sub_0600(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0600
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_restoreButtonsAfterSpecialScene(ctx))
    ctx = {}
    RET = i16(olol_setSpecialSceneButtons(112, 0, i16((288) - (112)), i16((120) - (0)), a2, ctx))
    ctx = {}
    RET = i16(olol_disableControls(a2, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    return RET
end

-- the subroutine at 0626
function M.level11_inf_sub_0626(bp, sb, ra)
    local ctx = {}
    -- 0626
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 0, 0, ctx))
    return RET
end

-- the subroutine at 0633
function M.level11_inf_sub_0633(a1, a2, bp, sb, ra)
    local v38
    local ctx = {}
    -- 0633
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a2, ctx))
    v38 = M.level11_inf_sub_0626((bp - 2), bp, 1599)
    -- 063F
    return RET
end

-- the subroutine at 0640
function M.level11_inf_sub_0640(a1, a2, a3, bp, sb, ra)
    local F = M.frame(1600)
    local p39
    local ctx = {}
    -- 0640
    R[7] = i16(0)
    if ((((((a1) == (4)) and 1 or 0))) == 0) then
            goto L064E
        end
    -- 0648
    ctx = {}
    RET = i16(olol_setupDialogueButtons(3, 85, 86, 87, ctx))
    -- 064E
    ::L064E::
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0659
        end
    -- 0653
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 76, -1, -1, ctx))
    -- 0659
    ::L0659::
    if ((((((a1) == (5)) and 1 or 0))) == 0) then
            goto L0664
        end
    -- 065E
    ctx = {}
    RET = i16(olol_setupDialogueButtons(2, 79, 78, -1, ctx))
    -- 0664
    ::L0664::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L066F
        end
    -- 0669
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 77, -1, -1, ctx))
    -- 066F
    ::L066F::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L0677
        end
    -- 0674
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 0677
    ::L0677::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L068C
        end
    -- 067C
    ::L067C::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0689
        end
    -- 0681
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L0688
        end
    -- 0687
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0688
    ::L0688::
            goto L067C
    -- 0689
    ::L0689::
    F.l1 = i16(R[7])
    p39 = F.l1
            goto L069E
    -- 068C
    ::L068C::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0698
        end
    -- 0695
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 0698
    ::L0698::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p39 = F.l1
    -- 069E
    ::L069E::
    if ((a3) == 0) then
            goto L06A2
        end
    -- 06A1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 06A2
    ::L06A2::
    RET = i16(p39)
    return RET
end

-- the subroutine at 06A8
function M.level11_inf_sub_06A8(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(1704)
    local c8, c9, p40, v41
    local ctx = {}
    -- 06A8
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    p40 = (F.l1 or 0)
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L06C3
        end
    -- 06B1
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    ctx = {}
    RET = i16(olol_getWallType(0, 0, ctx))
    F.l1 = i16(RET)
    p40 = F.l1
    if ((F.l1) == 0) then
            goto L06C3
        end
    -- 06BF
    c8 = F.l1
    c9 = F.l1
    ctx = {}
    RET = i16(olol_queueSpeech(a5, F.l1, ctx))
    p40 = c9
    -- 06C3
    ::L06C3::
    v41 = M.level11_inf_sub_0640(a1, a2, a3, (bp - 6), bp, 1736)
    -- 06C8
    RET = i16(v41)
    return RET
end

-- the subroutine at 06CF
function M.level11_inf_sub_06CF(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(1743)
    local c9, v42
    local ctx = {}
    -- 06CF
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v42 = M.level11_inf_sub_06A8(a4, a1, a5, a3, a6, (bp - 8), bp, 1756)
    -- 06DC
    F.l1 = i16(v42)
    c9 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c9)
    return RET
end

-- the subroutine at 06E8
function M.level11_inf_sub_06E8(a1, a2, a3, a4, bp, sb, ra)
    local v43
    local ctx = {}
    -- 06E8
    v43 = M.level11_inf_sub_06CF(0, a1, a2, a3, 1, a4, (bp - 8), bp, 1776)
    -- 06F0
    RET = i16(v43)
    return RET
end

-- the subroutine at 06F5
function M.level11_inf_sub_06F5(a1, a2, a3, bp, sb, ra)
    local v44
    local ctx = {}
    -- 06F5
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v44 = M.level11_inf_sub_0640(a3, -1, 1, (bp - 5), bp, 1792)
    -- 0700
    RET = i16(v44)
    return RET
end

-- the subroutine at 0705
function M.level11_inf_sub_0705(a1, a2, a3, a4, a5, a6, a7, bp, sb, ra)
    local F = M.frame(1797)
    local c13, c9, p48, v45, v46, v47
    local ctx = {}
    -- 0705
    ctx = {}
    RET = i16(olol_testGameFlag(a1, ctx))
    p48 = (F.l1 or 0)
    if ((((((((((a1) == (-1)) and 1 or 0))) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L078B
        end
    -- 0712
    ctx = {}
    RET = i16(olol_getItemPrice(a3, ctx))
    a3 = i16(RET)
    ctx = {}
    RET = i16(olol_setWallType(0, 0, a7, ctx))
    v45 = M.level11_inf_sub_06E8(a4, a5, 5, a3, (bp - 7), bp, 1826)
    -- 0722
    F.l1 = i16(v45)
    c9 = F.l1
    ctx = {}
    RET = i16(olol_setWallType(0, 0, 0, ctx))
    p48 = c9
    if ((((((c9) == (1)) and 1 or 0))) == 0) then
            goto L078B
        end
    -- 072F
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    c13 = RET
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c13) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L073D
        end
    -- 0736
    v46 = M.level11_inf_sub_06F5(0, 88, 2, (bp - 6), bp, 1851)
    -- 073B
    p48 = c9
            goto L078B
    -- 073D
    ::L073D::
    ctx = {}
    RET = i16(olol_checkMoney(a3, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L074C
        end
    -- 0745
    v47 = M.level11_inf_sub_06F5(0, 89, 2, (bp - 6), bp, 1866)
    -- 074A
    p48 = c9
            goto L078B
    -- 074C
    ::L074C::
    if ((((((a1) ~= (-1)) and 1 or 0))) == 0) then
            goto L0755
        end
    -- 0751
    ctx = {}
    RET = i16(olol_setGameFlag(a1, 1, ctx))
    -- 0755
    ::L0755::
    ctx = {}
    RET = i16(olol_giveTakeMoney(i16(-(a3)), ctx))
    if ((((((a6) == (7)) and 1 or 0))) == 0) then
            goto L0774
        end
    -- 075E
    ctx = {}
    RET = i16(olol_playAnimationPart(2, 9, 17, 10, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(69, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 1, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(2, 18, 31, 10, ctx))
    -- 0774
    ::L0774::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L0782
        end
    -- 0778
    ctx = {}
    RET = i16(olol_giveItem(a2, a6, 0, ctx))
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(a2, 1, ctx))
            goto L0787
    -- 0782
    ::L0782::
    ctx = {}
    RET = i16(olol_createHandItem(a2, a6, 0, ctx))
    -- 0787
    ::L0787::
    RET = i16(1)
    do
        return RET
    end
    -- 078B
    ::L078B::
    RET = i16(0)
    return RET
end

-- the subroutine at 0791
function M.level11_inf_sub_0791(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(1937)
    local c4, c49, c50, c53, c54, c57, p58, p59, v51, v52, v55, v56
    local ctx = {}
    -- 0791
    ctx = {}
    RET = i16(olol_getItemPara(a2, 4, ctx))
    F.l1 = i16(RET)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(a2, 16, ctx))
    F.l2 = i16(RET)
    c49 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(a2, 14, ctx))
    F.l3 = i16(RET)
    if ((((((i16((c49) & (4))) ~= 0) or ((((((i16(idiv((F.l3), (a3)))) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L07C4
        end
    -- 07AF
    if ((((((a5) == (83)) and 1 or 0))) == 0) then
            goto L07BC
        end
    -- 07B4
    c50 = F.l3
    v51 = M.level11_inf_sub_06E8(a4, 25, 2, 0, (bp - 10), bp, 1978)
    -- 07BA
            goto L07C3
    -- 07BC
    ::L07BC::
    c50 = F.l3
    v52 = M.level11_inf_sub_06E8(a4, 95, 2, 0, (bp - 10), bp, 1986)
    -- 07C2
    -- 07C3
    ::L07C3::
    p58 = c50
    p59 = (F.l4 or 0)
            goto L0808
    -- 07C4
    ::L07C4::
    c50 = F.l3
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((RET) == 0) then
            goto L07CC
        end
    -- 07CA
    a3 = i16(2)
    -- 07CC
    ::L07CC::
    F.l3 = i16(i16(idiv((c50), (a3))))
    ctx = {}
    RET = i16(olol_getItemPrice(F.l3, ctx))
    c53 = F.l3
    F.l3 = i16(RET)
    c54 = F.l3
    ctx = {}
    RET = i16(olol_setWallType(0, 0, a5, ctx))
    if ((((((a5) == (83)) and 1 or 0))) == 0) then
            goto L07E9
        end
    -- 07DF
    v55 = M.level11_inf_sub_06E8(a4, 24, 5, c54, (bp - 10), bp, 2021)
    -- 07E5
    F.l4 = i16(v55)
            goto L07F2
    -- 07E9
    ::L07E9::
    v56 = M.level11_inf_sub_06E8(a4, 94, 5, c54, (bp - 10), bp, 2031)
    -- 07EF
    F.l4 = i16(v56)
    -- 07F2
    ::L07F2::
    c57 = F.l4
    ctx = {}
    RET = i16(olol_setWallType(0, 0, 0, ctx))
    p58 = c54
    p59 = c57
    if ((((((c57) == (1)) and 1 or 0))) == 0) then
            goto L0808
        end
    -- 07FC
    ctx = {}
    RET = i16(olol_setGameFlag(a1, 0, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(c54, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0808
    ::L0808::
    RET = i16(0)
    return RET
end

-- the subroutine at 080E
function M.level11_inf_sub_080E(bp, sb, ra)
    local v60
    local ctx = {}
    -- 080E
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 0, i16((112) + (24)), 0, 8, i16((i16((8) | (32))) | (4)), ctx))
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L082F
        end
    -- 0823
    ctx = {}
    RET = i16(olol_giveItem(220, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(220, 1, ctx))
            goto L0835
    -- 082F
    ::L082F::
    ctx = {}
    RET = i16(olol_createHandItem(220, 0, 0, ctx))
    -- 0835
    ::L0835::
    v60 = M.level11_inf_sub_06E8(2, 58, 2, 0, (bp - 6), bp, 2107)
    -- 083B
    ctx = {}
    RET = i16(olol_setGameFlag(284, 1, ctx))
    return RET
end

-- the subroutine at 0842
function M.level11_inf_sub_0842(a1, bp, sb, ra)
    local F = M.frame(2114)
    local c13, c2, c3, c6, c61, c62, c63, c64, c68, p65, p66, p67, p69, p70, v71, v72, v73, v74, v75, v76, v77, v78, v79, v80, v81
    local ctx = {}
    -- 0842
    if ((a1) == 0) then
            goto L0850
        end
    -- 0846
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 108, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 1, ctx))
    -- 0850
    ::L0850::
    R[7] = i16(2)
    -- 0852
    ::L0852::
    ctx = {}
    RET = i16(olol_countAllMonsters(ctx))
    if ((((((((((i16((30) - (14))) <= (RET)) and 1 or 0))) ~= 0) and ((((((30) > (R[7])) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L086F
        end
    -- 085E
    ctx = {}
    RET = i16(olol_getMonsterStat(R[7], 0, ctx))
    if ((((((14) > (RET)) and 1 or 0))) == 0) then
            goto L086A
        end
    -- 0867
    ctx = {}
    RET = i16(olol_suspendMonster(R[7], ctx))
    -- 086A
    ::L086A::
    R[7] = i16(i16((R[7]) + (1)))
            goto L0852
    -- 086F
    ::L086F::
    ctx = {}
    RET = i16(olol_testGameFlag(284, ctx))
    c13 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    p65 = (F.l1 or 0)
    p66 = (F.l2 or 0)
    p67 = (F.l3 or 0)
    if ((((((c13) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08B2
        end
    -- 087F
    F.l1 = i16(0)
    ctx = {}
    ctx[1] = 1
    ctx[2] = 3
    ctx[3] = 0
    ctx[4] = (F.l3 or 0)
    RET = i16(olol_initMonster(109, 192, 192, 3, 2, F.l1, 7, ctx))
    F.l2 = i16(RET)
    c61 = F.l2
    ctx = {}
    RET = i16(olol_makeItem(220, 0, 0, ctx))
    F.l3 = i16(RET)
    c62 = F.l3
    c63 = F.l3
    ctx = {}
    RET = i16(olol_giveItemToMonster(c61, F.l3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    p65 = F.l1
    p66 = c61
    p67 = c63
    if ((((((50) > (RET)) and 1 or 0))) == 0) then
            goto L08B2
        end
    -- 08A7
    ctx = {}
    RET = i16(olol_makeItem(125, 0, 0, ctx))
    F.l3 = i16(RET)
    c6 = F.l3
    c64 = F.l3
    ctx = {}
    RET = i16(olol_giveItemToMonster(c61, F.l3, ctx))
    p65 = F.l1
    p66 = c61
    p67 = c64
    -- 08B2
    ::L08B2::
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c68 = F.l1
    c2 = F.l1
    ctx = {}
    ctx[1] = 1
    ctx[2] = 2
    ctx[3] = 0
    ctx[4] = p67
    RET = i16(olol_initMonster(109, 64, 192, 3, 2, F.l1, 7, ctx))
    F.l2 = i16(RET)
    c3 = F.l2
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    p69 = p67
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L08DF
        end
    -- 08D4
    ctx = {}
    RET = i16(olol_makeItem(124, 0, 0, ctx))
    F.l3 = i16(RET)
    c6 = F.l3
    c64 = F.l3
    ctx = {}
    RET = i16(olol_giveItemToMonster(c3, F.l3, ctx))
    p69 = c64
    -- 08DF
    ::L08DF::
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c68 = F.l1
    c2 = F.l1
    ctx = {}
    ctx[1] = 1
    ctx[2] = 2
    ctx[3] = 0
    ctx[4] = p69
    RET = i16(olol_initMonster(109, 64, 64, 3, 2, F.l1, 7, ctx))
    F.l2 = i16(RET)
    c3 = F.l2
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    p70 = p69
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L090B
        end
    -- 0900
    ctx = {}
    RET = i16(olol_makeItem(124, 0, 0, ctx))
    F.l3 = i16(RET)
    c6 = F.l3
    c64 = F.l3
    ctx = {}
    RET = i16(olol_giveItemToMonster(c3, F.l3, ctx))
    p70 = c64
    -- 090B
    ::L090B::
    ctx = {}
    RET = i16(olol_getMonsterStat(0, 0, ctx))
    if ((((((14) > (RET)) and 1 or 0))) == 0) then
            goto L0919
        end
    -- 0914
    ctx = {}
    RET = i16(olol_changeMonsterStat(0, 0, 7, ctx))
    -- 0919
    ::L0919::
    ctx = {}
    RET = i16(olol_getMonsterStat(1, 0, ctx))
    if ((((((14) > (RET)) and 1 or 0))) == 0) then
            goto L0927
        end
    -- 0922
    ctx = {}
    RET = i16(olol_changeMonsterStat(1, 0, 7, ctx))
    -- 0927
    ::L0927::
    v71 = M.level11_inf_sub_0040(199, 128, 128, 0, 3, (bp - 10), bp, 2353)
    -- 0931
    v72 = M.level11_inf_sub_0040(207, 128, 128, 3, 3, (bp - 10), bp, 2364)
    -- 093C
    v73 = M.level11_inf_sub_0040(68, 128, 128, 1, 3, (bp - 10), bp, 2374)
    -- 0946
    v74 = M.level11_inf_sub_0040(289, 128, 128, 0, 3, (bp - 10), bp, 2385)
    -- 0951
    v75 = M.level11_inf_sub_0040(572, 128, 128, 0, 3, (bp - 10), bp, 2396)
    -- 095C
    v76 = M.level11_inf_sub_0040(637, 128, 128, 0, 3, (bp - 10), bp, 2407)
    -- 0967
    v77 = M.level11_inf_sub_0040(425, 128, 128, 1, 3, (bp - 10), bp, 2418)
    -- 0972
    v78 = M.level11_inf_sub_0040(263, 128, 128, 2, 3, (bp - 10), bp, 2429)
    -- 097D
    v79 = M.level11_inf_sub_0040(285, 128, 128, 3, 3, (bp - 10), bp, 2440)
    -- 0988
    v80 = M.level11_inf_sub_0040(374, 128, 128, 1, 3, (bp - 10), bp, 2451)
    -- 0993
    ctx = {}
    RET = i16(olol_setGameFlag(84, 1, ctx))
    if ((a1) == 0) then
            goto L099D
        end
    -- 099B
    v81 = M.level11_inf_sub_0626((bp - 5), bp, 2461)
    -- 099D
    ::L099D::
    return RET
end

-- the subroutine at 099F
function M.level11_inf_sub_099F(bp, sb, ra)
    local c13, c82, v83, v84, v85, v86, v87, v88
    local ctx = {}
    -- 099F
    ctx = {}
    RET = i16(olol_testGameFlag(284, ctx))
    c13 = RET
    ctx = {}
    RET = i16(olol_testGameFlag(84, ctx))
    c82 = ((((c13) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((((((c82) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L09BB
        end
    -- 09B0
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 90, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 109, ctx))
    do
        return RET
    end
    -- 09BB
    ::L09BB::
    ctx = {}
    RET = i16(olol_loadSoundFile(280, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    v83 = M.level11_inf_sub_0600(3, 1, (bp - 4), bp, 2502)
    -- 09C6
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(4, 1, i16((112) + (64)), 16, 5, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(2, 2, i16((112) + (0)), 69, 6, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(5, 3, i16((112) + (144)), 70, 7, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(6, 4, i16((112) + (126)), 24, 7, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 4, 0, 0, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 3, 0, 0, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 1, 3, 0, 0, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 0, 1, 3, 0, 0, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(280, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(282, ctx))
    if ((RET) == 0) then
            goto L0A5E
        end
    -- 0A47
    ctx = {}
    RET = i16(olol_initAnimStruct(7, 0, i16((112) + (24)), 0, 8, i16((i16((8) | (32))) | (4)), ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v84 = M.level11_inf_sub_06E8(2, 56, 2, 0, (bp - 6), bp, 2652)
    -- 0A5C
            goto L0AC4
    -- 0A5E
    ::L0A5E::
    ctx = {}
    RET = i16(olol_testGameFlag(83, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0AAE
        end
    -- 0A66
    ctx = {}
    RET = i16(olol_initAnimStruct(8, 0, i16((112) + (24)), 0, 5, i16((i16((8) | (32))) | (4)), ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v85 = M.level11_inf_sub_06E8(4, 48, 1, 0, (bp - 6), bp, 2683)
    -- 0A7B
    v86 = M.level11_inf_sub_06F5(0, 49, 1, (bp - 5), bp, 2689)
    -- 0A81
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 10, 18, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(121, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 19, 21, 6, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(7, 0, i16((112) + (24)), 0, 5, i16((i16((8) | (32))) | (4)), ctx))
    v87 = M.level11_inf_sub_06E8(2, 50, 2, 0, (bp - 6), bp, 2728)
    -- 0AA8
    ctx = {}
    RET = i16(olol_setGameFlag(83, 1, ctx))
            goto L0AC4
    -- 0AAE
    ::L0AAE::
    ctx = {}
    RET = i16(olol_initAnimStruct(7, 0, i16((112) + (24)), 0, 5, i16((i16((8) | (32))) | (4)), ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v88 = M.level11_inf_sub_06E8(2, 48, 2, 0, (bp - 6), bp, 2755)
    -- 0AC3
    -- 0AC4
    ::L0AC4::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the subroutine at 0ACD
function M.level11_inf_sub_0ACD(bp, sb, ra)
    local F = M.frame(2765)
    local p94, v89, v90, v91, v92, v93, v95, v96
    local ctx = {}
    -- 0ACD
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(3, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(4, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(285, ctx))
    v89 = M.level11_inf_sub_0600(9, 1, (bp - 5), bp, 2786)
    -- 0AE2
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(285, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(10, 1, 176, 48, 7, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 3, 0, 0, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 1, 4, 6, 0, 2, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 2, 5, 7, 0, 0, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(11, 2, 224, 32, 12, i16((i16((8) | (32))) | (4)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 2, 0, 1, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 1, 3, 2, 0, 0, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 2, 11, 14, 0, 1, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(84, ctx))
    if ((RET) == 0) then
            goto L0B71
        end
    -- 0B5A
    v90 = M.level11_inf_sub_06E8(12, 93, 2, 0, (bp - 7), bp, 2912)
    -- 0B60
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    v91 = M.level11_inf_sub_0633(551, 2, (bp - 5), bp, 2922)
    -- 0B6A
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    do
        return RET
    end
    -- 0B71
    ::L0B71::
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((RET) == 0) then
            goto L0B81
        end
    -- 0B77
    v92 = M.level11_inf_sub_06E8(12, 16, 1, 0, (bp - 7), bp, 2941)
    -- 0B7D
    F.l1 = i16(50)
    p94 = F.l1
            goto L0B8A
    -- 0B81
    ::L0B81::
    v93 = M.level11_inf_sub_06E8(12, 6, 1, 0, (bp - 7), bp, 2951)
    -- 0B87
    F.l1 = i16(100)
    p94 = F.l1
    -- 0B8A
    ::L0B8A::
    ctx = {}
    RET = i16(olol_testGameFlag(80, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B9C
        end
    -- 0B92
    ctx = {}
    RET = i16(olol_setGameFlag(80, 1, ctx))
    v95 = M.level11_inf_sub_06F5(0, 7, 1, (bp - 6), bp, 2971)
    -- 0B9B
    -- 0B9C
    ::L0B9C::
    ctx = {}
    RET = i16(olol_setWallType(0, 0, 87, ctx))
    v96 = M.level11_inf_sub_06E8(12, 8, 2, p94, (bp - 7), bp, 2983)
    -- 0BA7
    ctx = {}
    RET = i16(olol_setWallType(0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level11_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 0BB8
    ctx = {}
    RET = i16(olol_setMusicTrack(284, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, 60, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((3) * (i16((60) * (60)))), ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, 8, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 0, 0, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level11_inf_f1025(bp, sb, ra)
    local F = M.frame(3028)
    local c13, c82
    local ctx = {}
    -- 0BD4
    ctx = {}
    RET = i16(olol_testGameFlag(270, ctx))
    c13 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkEquippedItemScriptFlags(ctx))
    c82 = ((((c13) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(271, ctx))
    if ((((((c82) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C03
        end
    -- 0BEB
    ctx = {}
    RET = i16(olol_checkBlockForMonster(135, 0, ctx))
    if ((((((RET) ~= (-1)) and 1 or 0))) == 0) then
            goto L0C03
        end
    -- 0BF5
    ctx = {}
    RET = i16(olol_moveMonster(0, 71, 128, 128, 2, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(271, 1, ctx))
    -- 0C03
    ::L0C03::
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level11_inf_f1026(bp, sb, ra)
    local c13, v97, v98, v99
    local ctx = {}
    -- 0C06
    ctx = {}
    RET = i16(olol_testGameFlag(284, ctx))
    c13 = RET
    ctx = {}
    RET = i16(olol_testGameFlag(84, ctx))
    if ((((((c13) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0C33
        end
    -- 0C12
    v97 = M.level11_inf_sub_0040(361, 128, 128, 0, 4, (bp - 7), bp, 3100)
    -- 0C1C
    v98 = M.level11_inf_sub_0040(475, 128, 128, 0, 4, (bp - 7), bp, 3111)
    -- 0C27
    v99 = M.level11_inf_sub_0040(455, 128, 128, 1, 4, (bp - 7), bp, 3122)
    -- 0C32
    -- 0C33
    ::L0C33::
    return RET
end

-- the subroutine at 0C34
function M.level11_inf_sub_0C34(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0C34
    if ((((((((((((((((((a1) == (i16((a2) + (1)))) and 1 or 0))) ~= 0) or ((((((a1) == (i16((a2) - (1)))) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((a1) == (i16((a2) - (32)))) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((a1) == (i16((a2) + (32)))) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C50
        end
    -- 0C4D
    RET = i16(1)
    do
        return RET
    end
    -- 0C50
    ::L0C50::
    RET = i16(0)
    return RET
end

-- the function 1027: the mask of the trigger 0xFFFF
function M.level11_inf_f1027(bp, sb, ra)
    local F = M.frame(3157)
    local c100, c101, c103, c4, p130, p131, p132, v102, v104, v105, v106, v107, v108, v109, v110, v111, v112, v113, v114, v115, v116, v117, v118, v119, v120, v121, v122, v123, v124, v125, v126, v127, v128, v129
    local ctx = {}
    -- 0C55
    ctx = {}
    RET = i16(olol_testGameFlag(418, ctx))
    p130 = (F.l1 or 0)
    p131 = (F.l2 or 0)
    p132 = (F.l3 or 0)
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0E2F
        end
    -- 0C5E
    ctx = {}
    RET = i16(olol_getWallType(131, 0, ctx))
    F.l1 = i16(i16((i16((RET) - (61))) + (1)))
    c4 = F.l1
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    F.l2 = i16(RET)
    F.l3 = i16(0)
    c100 = F.l2
    c101 = F.l2
    v102 = M.level11_inf_sub_0C34(131, c100, (bp - 8), bp, 3191)
    -- 0C77
    F.l3 = i16(i16((F.l3) | (v102)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(131, -1, c4, 5, ctx))
    v104 = M.level11_inf_sub_0C34(117, c101, (bp - 8), bp, 3212)
    -- 0C8C
    F.l3 = i16(i16((c103) | (v104)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(117, -1, c4, 5, ctx))
    v105 = M.level11_inf_sub_0C34(248, c101, (bp - 8), bp, 3233)
    -- 0CA1
    F.l3 = i16(i16((c103) | (v105)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(248, -1, c4, 5, ctx))
    v106 = M.level11_inf_sub_0C34(274, c101, (bp - 8), bp, 3255)
    -- 0CB7
    F.l3 = i16(i16((c103) | (v106)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(274, -1, c4, 5, ctx))
    v107 = M.level11_inf_sub_0C34(282, c101, (bp - 8), bp, 3277)
    -- 0CCD
    F.l3 = i16(i16((c103) | (v107)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(282, -1, c4, 5, ctx))
    v108 = M.level11_inf_sub_0C34(369, c101, (bp - 8), bp, 3299)
    -- 0CE3
    F.l3 = i16(i16((c103) | (v108)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(369, -1, c4, 5, ctx))
    v109 = M.level11_inf_sub_0C34(380, c101, (bp - 8), bp, 3321)
    -- 0CF9
    F.l3 = i16(i16((c103) | (v109)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(380, -1, c4, 5, ctx))
    v110 = M.level11_inf_sub_0C34(434, c101, (bp - 8), bp, 3343)
    -- 0D0F
    F.l3 = i16(i16((c103) | (v110)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(434, -1, c4, 5, ctx))
    v111 = M.level11_inf_sub_0C34(452, c101, (bp - 8), bp, 3365)
    -- 0D25
    F.l3 = i16(i16((c103) | (v111)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(452, -1, c4, 5, ctx))
    v112 = M.level11_inf_sub_0C34(497, c101, (bp - 8), bp, 3387)
    -- 0D3B
    F.l3 = i16(i16((c103) | (v112)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(497, -1, c4, 5, ctx))
    v113 = M.level11_inf_sub_0C34(498, c101, (bp - 8), bp, 3409)
    -- 0D51
    F.l3 = i16(i16((c103) | (v113)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(498, -1, c4, 5, ctx))
    v114 = M.level11_inf_sub_0C34(503, c101, (bp - 8), bp, 3431)
    -- 0D67
    F.l3 = i16(i16((c103) | (v114)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(503, -1, c4, 5, ctx))
    v115 = M.level11_inf_sub_0C34(530, c101, (bp - 8), bp, 3453)
    -- 0D7D
    F.l3 = i16(i16((c103) | (v115)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(530, -1, c4, 5, ctx))
    v116 = M.level11_inf_sub_0C34(560, c101, (bp - 8), bp, 3475)
    -- 0D93
    F.l3 = i16(i16((c103) | (v116)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(560, -1, c4, 5, ctx))
    v117 = M.level11_inf_sub_0C34(604, c101, (bp - 8), bp, 3497)
    -- 0DA9
    F.l3 = i16(i16((c103) | (v117)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(604, -1, c4, 5, ctx))
    v118 = M.level11_inf_sub_0C34(612, c101, (bp - 8), bp, 3519)
    -- 0DBF
    F.l3 = i16(i16((c103) | (v118)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(612, -1, c4, 5, ctx))
    v119 = M.level11_inf_sub_0C34(621, c101, (bp - 8), bp, 3541)
    -- 0DD5
    F.l3 = i16(i16((c103) | (v119)))
    c103 = F.l3
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(621, -1, c4, 5, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((c103) ~= 0) and ((((((20) > (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0DF4
        end
    -- 0DF1
    ctx = {}
    RET = i16(olol_playSoundEffect(107, ctx))
    -- 0DF4
    ::L0DF4::
    v120 = M.level11_inf_sub_0135(533, 3, (bp - 7), bp, 3577)
    -- 0DF9
    v121 = M.level11_inf_sub_0135(553, 2, (bp - 7), bp, 3583)
    -- 0DFF
    v122 = M.level11_inf_sub_0135(617, 0, (bp - 7), bp, 3589)
    -- 0E05
    v123 = M.level11_inf_sub_0135(463, 3, (bp - 7), bp, 3595)
    -- 0E0B
    v124 = M.level11_inf_sub_0135(426, 2, (bp - 7), bp, 3601)
    -- 0E11
    v125 = M.level11_inf_sub_0135(490, 0, (bp - 7), bp, 3607)
    -- 0E17
    v126 = M.level11_inf_sub_0135(168, 2, (bp - 7), bp, 3613)
    -- 0E1D
    v127 = M.level11_inf_sub_0135(106, 3, (bp - 7), bp, 3618)
    -- 0E22
    v128 = M.level11_inf_sub_0135(139, 0, (bp - 7), bp, 3624)
    -- 0E28
    v129 = M.level11_inf_sub_0135(500, 2, (bp - 7), bp, 3630)
    -- 0E2E
    p130 = c4
    p131 = c101
    p132 = c103
    -- 0E2F
    ::L0E2F::
    return RET
end

-- the function 673: the mask of the trigger 0x0083
function M.level11_inf_f673(bp, sb, ra)
    local v133
    local ctx = {}
    -- 0E32
    v133 = M.level11_inf_sub_0153(673, 641, 2, 10, 161, (bp - 7), bp, 3644)
    -- 0E3C
    return RET
end

-- the function 611: the mask of the trigger 0x0002
function M.level11_inf_f611(bp, sb, ra)
    local v134
    local ctx = {}
    -- 0E3F
    v134 = M.level11_inf_sub_0214(255, 0, 1, (bp - 5), bp, 3653)
    -- 0E45
    return RET
end

-- the function 453: the mask of the trigger 0x0002
function M.level11_inf_f453(bp, sb, ra)
    local v135
    local ctx = {}
    -- 0E48
    v135 = M.level11_inf_sub_0226(256, 4, 15, -1, (bp - 6), bp, 3663)
    -- 0E4F
    return RET
end

-- the function 523: the mask of the trigger 0x0002
function M.level11_inf_f523(bp, sb, ra)
    local v136
    local ctx = {}
    -- 0E52
    v136 = M.level11_inf_sub_0226(257, 5, 10, -1, (bp - 6), bp, 3673)
    -- 0E59
    return RET
end

-- the function 265: the mask of the trigger 0x0002
function M.level11_inf_f265(bp, sb, ra)
    local v137
    local ctx = {}
    -- 0E5C
    v137 = M.level11_inf_sub_0226(260, 45, 8, 0, (bp - 6), bp, 3683)
    -- 0E63
    return RET
end

-- the function 225: the mask of the trigger 0x0002
function M.level11_inf_f225(bp, sb, ra)
    local v138
    local ctx = {}
    -- 0E66
    v138 = M.level11_inf_sub_0226(261, 46, 6, -1, (bp - 6), bp, 3693)
    -- 0E6D
    return RET
end

-- the function 165: the mask of the trigger 0x0002
function M.level11_inf_f165(bp, sb, ra)
    local v139
    local ctx = {}
    -- 0E70
    v139 = M.level11_inf_sub_0226(262, 46, 3, -1, (bp - 6), bp, 3703)
    -- 0E77
    return RET
end

-- the function 113: the mask of the trigger 0x0002
function M.level11_inf_f113(bp, sb, ra)
    local v140
    local ctx = {}
    -- 0E7A
    v140 = M.level11_inf_sub_0226(263, 70, 5, 3, (bp - 6), bp, 3713)
    -- 0E81
    return RET
end

-- the function 432: the mask of the trigger 0x0002
function M.level11_inf_f432(bp, sb, ra)
    local v141
    local ctx = {}
    -- 0E84
    v141 = M.level11_inf_sub_0226(259, 29, 5, -1, (bp - 6), bp, 3723)
    -- 0E8B
    return RET
end

-- the function 561: the mask of the trigger 0x0002
function M.level11_inf_f561(bp, sb, ra)
    local v142
    local ctx = {}
    -- 0E8E
    v142 = M.level11_inf_sub_0226(258, 30, 5, 0, (bp - 6), bp, 3733)
    -- 0E95
    return RET
end

-- the function 208: the mask of the trigger 0x0002
function M.level11_inf_f208(bp, sb, ra)
    local v143
    local ctx = {}
    -- 0E98
    v143 = M.level11_inf_sub_0226(266, 71, 7, 0, (bp - 6), bp, 3743)
    -- 0E9F
    return RET
end

-- the function 277: the mask of the trigger 0x0002
function M.level11_inf_f277(bp, sb, ra)
    local v144
    local ctx = {}
    -- 0EA2
    v144 = M.level11_inf_sub_0226(264, 72, 9, 3, (bp - 6), bp, 3753)
    -- 0EA9
    return RET
end

-- the function 473: the mask of the trigger 0x0002
function M.level11_inf_f473(bp, sb, ra)
    local v145
    local ctx = {}
    -- 0EAC
    v145 = M.level11_inf_sub_0226(265, 73, 10, 6, (bp - 6), bp, 3763)
    -- 0EB3
    return RET
end

-- the function 284: the mask of the trigger 0x0002
function M.level11_inf_f284(bp, sb, ra)
    local v146
    local ctx = {}
    -- 0EB6
    v146 = M.level11_inf_sub_0226(267, 74, 7, 0, (bp - 6), bp, 3773)
    -- 0EBD
    return RET
end

-- the function 131: the mask of the trigger 0x02C2
function M.level11_inf_f131(bp, sb, ra)
    local v147
    local ctx = {}
    -- 0EC0
    v147 = M.level11_inf_sub_019B((bp - 3), bp, 3780)
    -- 0EC4
    return RET
end

-- the function 117: the mask of the trigger 0x02C2
function M.level11_inf_f117(bp, sb, ra)
    local v148
    local ctx = {}
    -- 0EC7
    v148 = M.level11_inf_sub_019B((bp - 3), bp, 3786)
    -- 0ECA
    return RET
end

-- the function 248: the mask of the trigger 0x02C2
function M.level11_inf_f248(bp, sb, ra)
    local v149
    local ctx = {}
    -- 0ECD
    v149 = M.level11_inf_sub_019B((bp - 3), bp, 3793)
    -- 0ED1
    return RET
end

-- the function 434: the mask of the trigger 0x02C2
function M.level11_inf_f434(bp, sb, ra)
    local v150
    local ctx = {}
    -- 0ED4
    v150 = M.level11_inf_sub_019B((bp - 3), bp, 3800)
    -- 0ED8
    return RET
end

-- the function 612: the mask of the trigger 0x02C2
function M.level11_inf_f612(bp, sb, ra)
    local v151
    local ctx = {}
    -- 0EDB
    v151 = M.level11_inf_sub_019B((bp - 3), bp, 3807)
    -- 0EDF
    return RET
end

-- the function 452: the mask of the trigger 0x02C2
function M.level11_inf_f452(bp, sb, ra)
    local v152
    local ctx = {}
    -- 0EE2
    v152 = M.level11_inf_sub_019B((bp - 3), bp, 3814)
    -- 0EE6
    return RET
end

-- the function 369: the mask of the trigger 0x02C2
function M.level11_inf_f369(bp, sb, ra)
    local v153
    local ctx = {}
    -- 0EE9
    v153 = M.level11_inf_sub_019B((bp - 3), bp, 3821)
    -- 0EED
    return RET
end

-- the function 497: the mask of the trigger 0x02C2
function M.level11_inf_f497(bp, sb, ra)
    local v154
    local ctx = {}
    -- 0EF0
    v154 = M.level11_inf_sub_019B((bp - 3), bp, 3828)
    -- 0EF4
    return RET
end

-- the function 498: the mask of the trigger 0x02C2
function M.level11_inf_f498(bp, sb, ra)
    local v155
    local ctx = {}
    -- 0EF7
    v155 = M.level11_inf_sub_019B((bp - 3), bp, 3835)
    -- 0EFB
    return RET
end

-- the function 530: the mask of the trigger 0x02C2
function M.level11_inf_f530(bp, sb, ra)
    local v156
    local ctx = {}
    -- 0EFE
    v156 = M.level11_inf_sub_019B((bp - 3), bp, 3842)
    -- 0F02
    return RET
end

-- the function 560: the mask of the trigger 0x02C2
function M.level11_inf_f560(bp, sb, ra)
    local v157
    local ctx = {}
    -- 0F05
    v157 = M.level11_inf_sub_019B((bp - 3), bp, 3849)
    -- 0F09
    return RET
end

-- the function 621: the mask of the trigger 0x02C2
function M.level11_inf_f621(bp, sb, ra)
    local v158
    local ctx = {}
    -- 0F0C
    v158 = M.level11_inf_sub_019B((bp - 3), bp, 3856)
    -- 0F10
    return RET
end

-- the function 274: the mask of the trigger 0x02C2
function M.level11_inf_f274(bp, sb, ra)
    local v159
    local ctx = {}
    -- 0F13
    v159 = M.level11_inf_sub_019B((bp - 3), bp, 3863)
    -- 0F17
    return RET
end

-- the function 380: the mask of the trigger 0x02C2
function M.level11_inf_f380(bp, sb, ra)
    local v160
    local ctx = {}
    -- 0F1A
    v160 = M.level11_inf_sub_019B((bp - 3), bp, 3870)
    -- 0F1E
    return RET
end

-- the function 503: the mask of the trigger 0x02C2
function M.level11_inf_f503(bp, sb, ra)
    local v161
    local ctx = {}
    -- 0F21
    v161 = M.level11_inf_sub_019B((bp - 3), bp, 3877)
    -- 0F25
    return RET
end

-- the function 282: the mask of the trigger 0x02C2
function M.level11_inf_f282(bp, sb, ra)
    local v162
    local ctx = {}
    -- 0F28
    v162 = M.level11_inf_sub_019B((bp - 3), bp, 3884)
    -- 0F2C
    return RET
end

-- the function 604: the mask of the trigger 0x02C2
function M.level11_inf_f604(bp, sb, ra)
    local v163
    local ctx = {}
    -- 0F2F
    v163 = M.level11_inf_sub_019B((bp - 3), bp, 3891)
    -- 0F33
    return RET
end

-- the function 577: the mask of the trigger 0x0040
function M.level11_inf_f577(bp, sb, ra)
    local v164
    local ctx = {}
    -- 0F36
    v164 = M.level11_inf_sub_0489((bp - 2), bp, 3896)
    -- 0F38
    return RET
end

-- the function 545: the mask of the trigger 0x0400
function M.level11_inf_f545(bp, sb, ra)
    local v165
    local ctx = {}
    -- 0F3A
    v165 = M.level11_inf_sub_0489((bp - 2), bp, 3900)
    -- 0F3C
    return RET
end

-- the function 454: the mask of the trigger 0x0002
function M.level11_inf_f454(bp, sb, ra)
    local v166
    local ctx = {}
    -- 0F3E
    v166 = M.level11_inf_sub_023A(454, 35, i16(shl((1), (7))), 0, 0, (bp - 7), bp, 3912)
    -- 0F48
    return RET
end

-- the function 555: the mask of the trigger 0x0002
function M.level11_inf_f555(bp, sb, ra)
    local v167
    local ctx = {}
    -- 0F4B
    v167 = M.level11_inf_sub_023A(555, 35, i16(shl((1), (7))), 0, 0, (bp - 7), bp, 3925)
    -- 0F55
    return RET
end

-- the function 433: the mask of the trigger 0x0002
function M.level11_inf_f433(bp, sb, ra)
    local v168
    local ctx = {}
    -- 0F58
    v168 = M.level11_inf_sub_023A(433, 35, i16(shl((1), (7))), 0, 0, (bp - 7), bp, 3938)
    -- 0F62
    return RET
end

-- the function 209: the mask of the trigger 0x0002
function M.level11_inf_f209(bp, sb, ra)
    local v169
    local ctx = {}
    -- 0F65
    v169 = M.level11_inf_sub_023A(593, 35, 0, 2, 5, (bp - 7), bp, 3949)
    -- 0F6D
    return RET
end

-- the function 309: the mask of the trigger 0x0002
function M.level11_inf_f309(bp, sb, ra)
    local v170
    local ctx = {}
    -- 0F70
    v170 = M.level11_inf_sub_023A(309, 35, 0, 2, 5, (bp - 7), bp, 3960)
    -- 0F78
    return RET
end

-- the function 474: the mask of the trigger 0x0002
function M.level11_inf_f474(bp, sb, ra)
    local v171
    local ctx = {}
    -- 0F7B
    v171 = M.level11_inf_sub_023A(474, 35, 0, 3, 6, (bp - 7), bp, 3971)
    -- 0F83
    return RET
end

-- the function 593: the mask of the trigger 0x0002
function M.level11_inf_f593(bp, sb, ra)
    local v172
    local ctx = {}
    -- 0F86
    v172 = M.level11_inf_sub_023A(593, 25, i16(shl((1), (12))), 0, 0, (bp - 7), bp, 3984)
    -- 0F90
    return RET
end

-- the function 264: the mask of the trigger 0x0002
function M.level11_inf_f264(bp, sb, ra)
    local v173
    local ctx = {}
    -- 0F93
    v173 = M.level11_inf_sub_023A(264, 35, i16(shl((1), (12))), 0, 0, (bp - 7), bp, 3997)
    -- 0F9D
    return RET
end

-- the function 193: the mask of the trigger 0x0002
function M.level11_inf_f193(bp, sb, ra)
    local v174
    local ctx = {}
    -- 0FA0
    v174 = M.level11_inf_sub_023A(193, 35, i16(shl((1), (12))), 0, 0, (bp - 7), bp, 4010)
    -- 0FAA
    return RET
end

-- the function 197: the mask of the trigger 0x0002
function M.level11_inf_f197(bp, sb, ra)
    local v175
    local ctx = {}
    -- 0FAD
    v175 = M.level11_inf_sub_023A(197, 35, i16(shl((1), (12))), 0, 0, (bp - 7), bp, 4023)
    -- 0FB7
    return RET
end

-- the function 114: the mask of the trigger 0x0002
function M.level11_inf_f114(bp, sb, ra)
    local v176
    local ctx = {}
    -- 0FBA
    v176 = M.level11_inf_sub_023A(114, 35, i16(shl((1), (7))), 0, 0, (bp - 7), bp, 4035)
    -- 0FC3
    return RET
end

-- the function 316: the mask of the trigger 0x0002
function M.level11_inf_f316(bp, sb, ra)
    local v177
    local ctx = {}
    -- 0FC6
    v177 = M.level11_inf_sub_023A(316, 35, 0, 3, 6, (bp - 7), bp, 4046)
    -- 0FCE
    return RET
end

-- the function 547: the mask of the trigger 0x0012
function M.level11_inf_f547(bp, sb, ra)
    local F = M.frame(4049)
    local c13, c82, v178, v179, v180
    local ctx = {}
    -- 0FD1
    ctx = {}
    RET = i16(olol_testGameFlag(269, ctx))
    c13 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c82 = ((((c13) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkBlockForMonster(515, 1, ctx))
    if ((((((c82) ~= 0) and ((((((RET) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1030
        end
    -- 0FE9
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(1, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 76, -1, -1, ctx))
    v178 = M.level11_inf_sub_02A3((bp - 3), bp, 4091)
    -- 0FFB
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 1, 2, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 76, -1, -1, ctx))
    v179 = M.level11_inf_sub_02A3((bp - 3), bp, 4104)
    -- 1008
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(3, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 77, -1, -1, ctx))
    v180 = M.level11_inf_sub_02A3((bp - 3), bp, 4116)
    -- 1014
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(0, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(1, 549, 128, 128, 0, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(2, 667, 128, 128, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(269, 1, ctx))
    -- 1030
    ::L1030::
    return RET
end

-- the function 700: the mask of the trigger 0x0012
function M.level11_inf_f700(bp, sb, ra)
    local F = M.frame(4147)
    local c13, c82, v181, v182, v183
    local ctx = {}
    -- 1033
    ctx = {}
    RET = i16(olol_testGameFlag(269, ctx))
    c13 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c82 = ((((c13) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkBlockForMonster(668, 2, ctx))
    if ((((((c82) ~= 0) and ((((((RET) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1092
        end
    -- 104B
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(1, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 76, -1, -1, ctx))
    v181 = M.level11_inf_sub_02A3((bp - 3), bp, 4189)
    -- 105D
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 1, 2, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 76, -1, -1, ctx))
    v182 = M.level11_inf_sub_02A3((bp - 3), bp, 4202)
    -- 106A
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(3, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 77, -1, -1, ctx))
    v183 = M.level11_inf_sub_02A3((bp - 3), bp, 4214)
    -- 1076
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(0, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(1, 549, 128, 128, 0, ctx))
    ctx = {}
    RET = i16(olol_moveMonster(2, 667, 128, 128, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(269, 1, ctx))
    -- 1092
    ::L1092::
    return RET
end

-- the function 167: the mask of the trigger 0x0012
function M.level11_inf_f167(bp, sb, ra)
    local F = M.frame(4245)
    local c13, c82, p185, v184
    local ctx = {}
    -- 1095
    ctx = {}
    RET = i16(olol_testGameFlag(271, ctx))
    c13 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c82 = ((((c13) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkBlockForMonster(135, 0, ctx))
    p185 = (F.l1 or 0)
    if ((((((c82) ~= 0) and ((((((RET) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L10E3
        end
    -- 10AD
    ctx = {}
    RET = i16(olol_checkEquippedItemScriptFlags(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L10CE
        end
    -- 10B3
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_initSceneWindowDialogue(1, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(47, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 77, -1, -1, ctx))
    v184 = M.level11_inf_sub_02A3((bp - 3), bp, 4293)
    -- 10C5
    ctx = {}
    RET = i16(olol_restoreAfterSceneWindowDialogue(0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(270, 1, ctx))
    p185 = (F.l1 or 0)
            goto L10E3
    -- 10CE
    ::L10CE::
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_moveMonster(F.l1, 71, 128, 128, 2, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(271, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(270, 1, ctx))
    p185 = F.l1
    -- 10E3
    ::L10E3::
    return RET
end

-- the function 583: the mask of the trigger 0x0001
function M.level11_inf_f583(bp, sb, ra)
    local v186
    local ctx = {}
    -- 10E6
    ctx = {}
    RET = i16(olol_getWallType(992, 0, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L10F2
        end
    -- 10F0
    v186 = M.level11_inf_sub_0626((bp - 2), bp, 4338)
    -- 10F2
    ::L10F2::
    return RET
end

-- the function 551: the mask of the trigger 0x4003
function M.level11_inf_f551(bp, sb, ra)
    local v187, v188
    local ctx = {}
    -- 10F4
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L1105
        end
    -- 10F9
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1104
        end
    -- 10FF
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 1104
    ::L1104::
    do
        return RET
    end
    -- 1105
    ::L1105::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L118B
        end
    -- 110B
    ctx = {}
    RET = i16(olol_getWallType(992, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L118A
        end
    -- 1115
    v187 = M.level11_inf_sub_05CF(13, 0, i16((1) | (2)), 0, (bp - 6), bp, 4381)
    -- 111D
    ctx = {}
    RET = i16(olol_initAnimStruct(14, 1, 112, 4, 5, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(15, 2, 184, 55, 7, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(16, 3, 208, 61, 6, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(17, 4, 208, 112, 6, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    -- 118A
    ::L118A::
    do
        return RET
    end
    -- 118B
    ::L118B::
    ctx = {}
    RET = i16(olol_getWallType(992, 0, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L1198
        end
    -- 1195
    v188 = M.level11_inf_sub_0626((bp - 2), bp, 4503)
    -- 1197
    do
        return RET
    end
    -- 1198
    ::L1198::
    return RET
end

-- the function 519: the mask of the trigger 0x0041
function M.level11_inf_f519(bp, sb, ra)
    local v189, v190
    local ctx = {}
    -- 119A
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L11B9
        end
    -- 119F
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L11B6
        end
    -- 11A5
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 551, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
            goto L11B8
    -- 11B6
    ::L11B6::
    v189 = M.level11_inf_sub_0ACD((bp - 2), bp, 4536)
    -- 11B8
    ::L11B8::
            goto L11CE
    -- 11B9
    ::L11B9::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(201, 36, 221, 67, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L11CE
        end
    -- 11C6
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 519, ctx))
    v190 = M.level11_inf_sub_0ACD((bp - 2), bp, 4558)
    -- 11CE
    ::L11CE::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    return RET
end

-- the function 487: the mask of the trigger 0x0040
function M.level11_inf_f487(bp, sb, ra)
    local F = M.frame(4565)
    local c7, p194, p200, p203, p205, p206, v191, v192, v193, v195, v196, v197, v198, v199, v201, v202, v204
    local ctx = {}
    -- 11D5
    ctx = {}
    RET = i16(olol_testGameFlag(84, ctx))
    if ((RET) == 0) then
            goto L11DE
        end
    -- 11DC
    do
        return RET
    end
    -- 11DE
    ::L11DE::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L11E6
        end
    -- 11E4
    do
        return RET
    end
    -- 11E6
    ::L11E6::
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L1220
        end
    -- 11FB
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((RET) == 0) then
            goto L120D
        end
    -- 1205
    v191 = M.level11_inf_sub_06E8(12, 17, 2, 0, (bp - 9), bp, 4619)
    -- 120B
            goto L1214
    -- 120D
    ::L120D::
    v192 = M.level11_inf_sub_06E8(12, 15, 2, 0, (bp - 9), bp, 4627)
    -- 1213
    -- 1214
    ::L1214::
    v193 = M.level11_inf_sub_0633(551, 2, (bp - 7), bp, 4633)
    -- 1219
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    do
        return RET
    end
    -- 1220
    ::L1220::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(234, 59, 272, 95, ctx))
    p205 = (F.l1 or 0)
    p206 = (F.l3 or 0)
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L12D8
        end
    -- 122D
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L12CC
        end
    -- 1235
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (241)) and 1 or 0))) == 0) then
            goto L12C2
        end
    -- 1241
    c7 = F.l1
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((RET) == 0) then
            goto L124A
        end
    -- 1247
    F.l3 = i16(50)
    p194 = F.l3
            goto L124C
    -- 124A
    ::L124A::
    F.l3 = i16(100)
    p194 = F.l3
    -- 124C
    ::L124C::
    ctx = {}
    RET = i16(olol_checkMoney(p194, ctx))
    if ((RET) == 0) then
            goto L12BB
        end
    -- 1252
    ctx = {}
    RET = i16(olol_testGameFlag(314, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1268
        end
    -- 125B
    ctx = {}
    RET = i16(olol_setGameFlag(314, 1, ctx))
    v195 = M.level11_inf_sub_06E8(12, 9, 2, 0, (bp - 9), bp, 4710)
    -- 1266
    p200 = p194
            goto L12B3
    -- 1268
    ::L1268::
    ctx = {}
    RET = i16(olol_testGameFlag(313, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L127E
        end
    -- 1271
    ctx = {}
    RET = i16(olol_setGameFlag(313, 1, ctx))
    v196 = M.level11_inf_sub_06E8(12, 10, 2, 0, (bp - 9), bp, 4732)
    -- 127C
    p200 = p194
            goto L12B3
    -- 127E
    ::L127E::
    ctx = {}
    RET = i16(olol_testGameFlag(316, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1294
        end
    -- 1287
    ctx = {}
    RET = i16(olol_setGameFlag(316, 1, ctx))
    v197 = M.level11_inf_sub_06E8(12, 11, 2, 0, (bp - 9), bp, 4754)
    -- 1292
    p200 = p194
            goto L12B3
    -- 1294
    ::L1294::
    ctx = {}
    RET = i16(olol_testGameFlag(315, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L12AA
        end
    -- 129D
    ctx = {}
    RET = i16(olol_setGameFlag(315, 1, ctx))
    v198 = M.level11_inf_sub_06E8(12, 12, 2, 0, (bp - 9), bp, 4776)
    -- 12A8
    p200 = p194
            goto L12B3
    -- 12AA
    ::L12AA::
    v199 = M.level11_inf_sub_06E8(12, 13, 2, 0, (bp - 9), bp, 4784)
    -- 12B0
    F.l3 = i16(0)
    p200 = F.l3
    -- 12B3
    ::L12B3::
    if ((p200) == 0) then
            goto L12BA
        end
    -- 12B6
    ctx = {}
    RET = i16(olol_giveTakeMoney(i16(-(p200)), ctx))
    -- 12BA
    ::L12BA::
            goto L12C1
    -- 12BB
    ::L12BB::
    v201 = M.level11_inf_sub_06F5(0, 89, 2, (bp - 8), bp, 4800)
    -- 12C0
    -- 12C1
    ::L12C1::
    p203 = p200
            goto L12CB
    -- 12C2
    ::L12C2::
    c7 = F.l1
    v202 = M.level11_inf_sub_06E8(12, 13, 2, 0, (bp - 9), bp, 4808)
    -- 12C8
    F.l3 = i16(0)
    p203 = F.l3
    -- 12CB
    ::L12CB::
    p205 = c7
    p206 = p203
            goto L12D8
    -- 12CC
    ::L12CC::
    v204 = M.level11_inf_sub_0705(-1, 232, 300, 12, 14, 7, 87, (bp - 12), bp, 4823)
    -- 12D7
    p205 = (F.l1 or 0)
    p206 = (F.l3 or 0)
    -- 12D8
    ::L12D8::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 2, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 366: the mask of the trigger 0x4003
function M.level11_inf_f366(bp, sb, ra)
    local v207, v208, v209, v210, v211, v212
    local ctx = {}
    -- 12E3
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L12F4
        end
    -- 12E8
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L12F3
        end
    -- 12EE
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 12F3
    ::L12F3::
    do
        return RET
    end
    -- 12F4
    ::L12F4::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1392
        end
    -- 12FA
    ctx = {}
    RET = i16(olol_loadSoundFile(283, ctx))
    v207 = M.level11_inf_sub_05CF(18, 2, 1, 1, (bp - 6), bp, 4868)
    -- 1304
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 0, ctx))
    v208 = M.level11_inf_sub_0576((bp - 2), bp, 4876)
    -- 130C
    ctx = {}
    RET = i16(olol_playMusicTrack(283, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(19, 1, i16((112) + (8)), 52, 10, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(20, 2, i16((112) + (88)), 91, 6, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 3, 10, ctx))
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(120, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 4, 6, 5, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 7, 9, 10, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 8, 7, 10, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 8, 9, 10, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(84, ctx))
    if ((RET) == 0) then
            goto L1379
        end
    -- 1363
    v209 = M.level11_inf_sub_06E8(21, 97, 2, 0, (bp - 6), bp, 4969)
    -- 1369
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    v210 = M.level11_inf_sub_0633(398, 2, (bp - 4), bp, 4979)
    -- 1373
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    do
        return RET
    end
    -- 1379
    ::L1379::
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((RET) == 0) then
            goto L1387
        end
    -- 137F
    v211 = M.level11_inf_sub_06E8(21, 27, 2, 0, (bp - 6), bp, 4997)
    -- 1385
            goto L138E
    -- 1387
    ::L1387::
    v212 = M.level11_inf_sub_06E8(21, 18, 2, 0, (bp - 6), bp, 5005)
    -- 138D
    -- 138E
    ::L138E::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 1392
    ::L1392::
    return RET
end

-- the function 334: the mask of the trigger 0x0040
function M.level11_inf_f334(bp, sb, ra)
    local F = M.frame(5012)
    local c13, c57, p216, p217, p218, p219, p220, p221, p223, p225, p227, p229, p231, p233, p234, p235, p236, v213, v214, v215, v222, v224, v226, v228, v230, v232, v237
    local ctx = {}
    -- 1394
    ctx = {}
    RET = i16(olol_testGameFlag(84, ctx))
    if ((RET) == 0) then
            goto L139D
        end
    -- 139B
    do
        return RET
    end
    -- 139D
    ::L139D::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L13D3
        end
    -- 13AE
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((RET) == 0) then
            goto L13C0
        end
    -- 13B8
    v213 = M.level11_inf_sub_06E8(21, 28, 2, 0, (bp - 11), bp, 5054)
    -- 13BE
            goto L13C7
    -- 13C0
    ::L13C0::
    v214 = M.level11_inf_sub_06E8(21, 26, 2, 0, (bp - 11), bp, 5062)
    -- 13C6
    -- 13C7
    ::L13C7::
    v215 = M.level11_inf_sub_0633(398, 2, (bp - 9), bp, 5068)
    -- 13CC
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    do
        return RET
    end
    -- 13D3
    ::L13D3::
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    F.l3 = i16(0)
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L1418
        end
    -- 13DE
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l4 = i16(RET)
    F.l5 = i16(0)
    F.l2 = i16(2)
    p216 = F.l2
    p217 = F.l5
    if ((((((F.l4) == (66)) and 1 or 0))) == 0) then
            goto L13F2
        end
    -- 13ED
    F.l5 = i16(274)
    F.l2 = i16(1)
    p216 = F.l2
    p217 = F.l5
    -- 13F2
    ::L13F2::
    p218 = p216
    p219 = p217
    if ((((((F.l4) == (35)) and 1 or 0))) == 0) then
            goto L13FC
        end
    -- 13F7
    F.l5 = i16(275)
    F.l2 = i16(1)
    p218 = F.l2
    p219 = F.l5
    -- 13FC
    ::L13FC::
    p220 = p218
    p221 = p219
    if ((((((F.l4) == (39)) and 1 or 0))) == 0) then
            goto L1406
        end
    -- 1401
    F.l5 = i16(276)
    F.l2 = i16(1)
    p220 = F.l2
    p221 = F.l5
    -- 1406
    ::L1406::
    c57 = F.l4
    v222 = M.level11_inf_sub_0791(p221, R[7], p220, 21, 83, (bp - 12), bp, 5133)
    -- 140D
    F.l1 = i16(v222)
    p223 = F.l3
    if ((((((F.l1) ~= 0) and ((p221) ~= 0)) and 1 or 0)) == 0) then
            goto L1417
        end
    -- 1415
    F.l3 = i16(1)
    p223 = F.l3
    -- 1417
    ::L1417::
    p233 = F.l1
    p234 = p220
    p235 = c57
    p236 = p221
            goto L14B0
    -- 1418
    ::L1418::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(159, 64, 185, 100, ctx))
    if ((RET) == 0) then
            goto L142B
        end
    -- 1423
    v224 = M.level11_inf_sub_06E8(21, 22, 2, 0, (bp - 11), bp, 5161)
    -- 1429
    p233 = (F.l1 or 0)
    p234 = (F.l2 or 0)
    p235 = (F.l4 or 0)
    p236 = (F.l5 or 0)
            goto L14B0
    -- 142B
    ::L142B::
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L1436
        end
    -- 1433
    F.l2 = i16(2)
    p225 = F.l2
            goto L1438
    -- 1436
    ::L1436::
    F.l2 = i16(1)
    p225 = F.l2
    -- 1438
    ::L1438::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (145)), 56, i16((112) + (154)), 88, ctx))
    c13 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (137)), 75, i16((112) + (144)), 82, ctx))
    p227 = F.l3
    if ((((((c13) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1465
        end
    -- 1455
    v226 = M.level11_inf_sub_0705(276, 39, i16(idiv((250), (p225))), 21, 21, 0, 83, (bp - 14), bp, 5218)
    -- 1462
    F.l3 = i16(v226)
    p227 = F.l3
    -- 1465
    ::L1465::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(212, 59, 219, 86, ctx))
    p229 = p227
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L1481
        end
    -- 1472
    v228 = M.level11_inf_sub_0705(275, 35, i16(idiv((100), (p225))), 21, 20, 0, 83, (bp - 14), bp, 5246)
    -- 147E
    F.l3 = i16(v228)
    p229 = F.l3
    -- 1481
    ::L1481::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(232, 59, 240, 98, ctx))
    p231 = p229
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L149E
        end
    -- 148E
    v230 = M.level11_inf_sub_0705(274, 66, i16(idiv((175), (p225))), 21, 19, 0, 83, (bp - 14), bp, 5275)
    -- 149B
    F.l3 = i16(v230)
    p231 = F.l3
    -- 149E
    ::L149E::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(113, 62, 121, 91, ctx))
    p233 = (F.l1 or 0)
    p234 = p225
    p235 = (F.l4 or 0)
    p236 = (F.l5 or 0)
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L14B0
        end
    -- 14A9
    v232 = M.level11_inf_sub_06E8(21, 23, 2, 0, (bp - 11), bp, 5295)
    -- 14AF
    p233 = (F.l1 or 0)
    p234 = p225
    p235 = (F.l4 or 0)
    p236 = (F.l5 or 0)
    -- 14B0
    ::L14B0::
    if ((p223) == 0) then
            goto L14B5
        end
    -- 14B3
    v237 = M.level11_inf_sub_0576((bp - 7), bp, 5301)
    -- 14B5
    ::L14B5::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 628: the mask of the trigger 0x4003
function M.level11_inf_f628(bp, sb, ra)
    local v238, v239, v240, v241, v242, v243, v244, v245, v246, v247
    local ctx = {}
    -- 14BC
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L14CD
        end
    -- 14C1
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L14CC
        end
    -- 14C7
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 14CC
    ::L14CC::
    do
        return RET
    end
    -- 14CD
    ::L14CD::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L15C6
        end
    -- 14D3
    ctx = {}
    RET = i16(olol_loadSoundFile(283, ctx))
    v238 = M.level11_inf_sub_05CF(22, 2, 1, 1, (bp - 6), bp, 5341)
    -- 14DD
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(283, ctx))
    v239 = M.level11_inf_sub_0503((bp - 2), bp, 5353)
    -- 14E9
    ctx = {}
    RET = i16(olol_initAnimStruct(23, 1, 192, 64, 5, i16((32) | (8)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(24, 2, 224, 40, 7, i16((32) | (8)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(25, 3, 264, 64, 6, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 3, 0, 0, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 4, 0, 1, 0, 0, 122, 2, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 1, 3, 4, 2, 2, 0, 0, 122, 3, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 2, 5, 8, 1, 3, 0, 0, 122, 7, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 3, 9, 11, 0, 0, 0, 0, 122, 9, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(84, ctx))
    if ((RET) == 0) then
            goto L157D
        end
    -- 1561
    v240 = M.level11_inf_sub_06E8(26, 96, 2, 0, (bp - 6), bp, 5479)
    -- 1567
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 660, ctx))
    v241 = M.level11_inf_sub_0633(596, 0, (bp - 4), bp, 5495)
    -- 1577
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    do
        return RET
    end
    -- 157D
    ::L157D::
    ctx = {}
    RET = i16(olol_testGameFlag(82, ctx))
    if ((RET) == 0) then
            goto L1599
        end
    -- 1583
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((RET) == 0) then
            goto L1591
        end
    -- 1589
    v242 = M.level11_inf_sub_06E8(26, 44, 2, 0, (bp - 6), bp, 5519)
    -- 158F
            goto L1598
    -- 1591
    ::L1591::
    v243 = M.level11_inf_sub_06E8(26, 41, 2, 0, (bp - 6), bp, 5527)
    -- 1597
    -- 1598
    ::L1598::
            goto L15BE
    -- 1599
    ::L1599::
    ctx = {}
    RET = i16(olol_setGameFlag(82, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((RET) == 0) then
            goto L15AB
        end
    -- 15A3
    v244 = M.level11_inf_sub_06E8(26, 42, 1, 0, (bp - 6), bp, 5545)
    -- 15A9
            goto L15B2
    -- 15AB
    ::L15AB::
    v245 = M.level11_inf_sub_06E8(26, 31, 1, 0, (bp - 6), bp, 5553)
    -- 15B1
    -- 15B2
    ::L15B2::
    v246 = M.level11_inf_sub_06F5(3, 32, 1, (bp - 5), bp, 5559)
    -- 15B7
    v247 = M.level11_inf_sub_06F5(0, 33, 2, (bp - 5), bp, 5565)
    -- 15BD
    -- 15BE
    ::L15BE::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 15C6
    ::L15C6::
    return RET
end

-- the function 660: the mask of the trigger 0x0040
function M.level11_inf_f660(bp, sb, ra)
    local F = M.frame(5576)
    local c13, c57, p251, p252, p253, p254, p255, p256, p257, p258, p260, p262, p264, p266, p268, p270, p272, p273, p274, p275, v248, v249, v250, v259, v261, v263, v265, v267, v269, v271, v276
    local ctx = {}
    -- 15C8
    ctx = {}
    RET = i16(olol_testGameFlag(84, ctx))
    if ((RET) == 0) then
            goto L15D1
        end
    -- 15CF
    do
        return RET
    end
    -- 15D1
    ::L15D1::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L160B
        end
    -- 15E6
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((RET) == 0) then
            goto L15F8
        end
    -- 15F0
    v248 = M.level11_inf_sub_06E8(26, 43, 2, 0, (bp - 11), bp, 5622)
    -- 15F6
            goto L15FF
    -- 15F8
    ::L15F8::
    v249 = M.level11_inf_sub_06E8(26, 40, 2, 0, (bp - 11), bp, 5630)
    -- 15FE
    -- 15FF
    ::L15FF::
    v250 = M.level11_inf_sub_0633(596, 0, (bp - 9), bp, 5636)
    -- 1604
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    do
        return RET
    end
    -- 160B
    ::L160B::
    F.l3 = i16(0)
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L165A
        end
    -- 1615
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l4 = i16(RET)
    F.l5 = i16(0)
    F.l2 = i16(2)
    p251 = F.l2
    p252 = F.l5
    if ((((((F.l4) == (124)) and 1 or 0))) == 0) then
            goto L1629
        end
    -- 1624
    F.l5 = i16(279)
    F.l2 = i16(1)
    p251 = F.l2
    p252 = F.l5
    -- 1629
    ::L1629::
    p253 = p251
    p254 = p252
    if ((((((F.l4) == (52)) and 1 or 0))) == 0) then
            goto L1633
        end
    -- 162E
    F.l5 = i16(277)
    F.l2 = i16(1)
    p253 = F.l2
    p254 = F.l5
    -- 1633
    ::L1633::
    p255 = p253
    p256 = p254
    if ((((((F.l4) == (70)) and 1 or 0))) == 0) then
            goto L163D
        end
    -- 1638
    F.l5 = i16(278)
    F.l2 = i16(1)
    p255 = F.l2
    p256 = F.l5
    -- 163D
    ::L163D::
    p257 = p255
    p258 = p256
    if ((((((F.l4) == (149)) and 1 or 0))) == 0) then
            goto L1648
        end
    -- 1643
    F.l5 = i16(280)
    F.l2 = i16(1)
    p257 = F.l2
    p258 = F.l5
    -- 1648
    ::L1648::
    c57 = F.l4
    v259 = M.level11_inf_sub_0791(p258, R[7], p257, 26, 71, (bp - 12), bp, 5711)
    -- 164F
    F.l1 = i16(v259)
    p260 = F.l3
    if ((((((F.l1) ~= 0) and ((p258) ~= 0)) and 1 or 0)) == 0) then
            goto L1659
        end
    -- 1657
    F.l3 = i16(1)
    p260 = F.l3
    -- 1659
    ::L1659::
    p272 = F.l1
    p273 = p257
    p274 = c57
    p275 = p258
            goto L170E
    -- 165A
    ::L165A::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(224, 41, 252, 64, ctx))
    if ((RET) == 0) then
            goto L166D
        end
    -- 1665
    v261 = M.level11_inf_sub_06E8(26, 34, 2, 0, (bp - 11), bp, 5739)
    -- 166B
    p272 = (F.l1 or 0)
    p273 = (F.l2 or 0)
    p274 = (F.l4 or 0)
    p275 = (F.l5 or 0)
            goto L170E
    -- 166D
    ::L166D::
    ctx = {}
    RET = i16(olol_testGameFlag(81, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L1678
        end
    -- 1675
    F.l2 = i16(2)
    p262 = F.l2
            goto L167A
    -- 1678
    ::L1678::
    F.l2 = i16(1)
    p262 = F.l2
    -- 167A
    ::L167A::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(154, 43, 165, 74, ctx))
    p264 = F.l3
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L1697
        end
    -- 1687
    v263 = M.level11_inf_sub_0705(278, 70, i16(idiv((300), (p262))), 26, 37, 0, 71, (bp - 14), bp, 5780)
    -- 1694
    F.l3 = i16(v263)
    p264 = F.l3
    -- 1697
    ::L1697::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(139, 43, 148, 75, ctx))
    p266 = p264
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L16B4
        end
    -- 16A4
    v265 = M.level11_inf_sub_0705(277, 52, i16(idiv((175), (p262))), 26, 36, 0, 71, (bp - 14), bp, 5809)
    -- 16B1
    F.l3 = i16(v265)
    p266 = F.l3
    -- 16B4
    ::L16B4::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(171, 43, 182, 71, ctx))
    p268 = p266
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L16D1
        end
    -- 16C1
    v267 = M.level11_inf_sub_0705(279, 124, i16(idiv((200), (p262))), 26, 38, 0, 71, (bp - 14), bp, 5838)
    -- 16CE
    F.l3 = i16(v267)
    p268 = F.l3
    -- 16D1
    ::L16D1::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(188, 44, 202, 61, ctx))
    p270 = p268
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L16EE
        end
    -- 16DE
    v269 = M.level11_inf_sub_0705(280, 149, i16(idiv((35), (p262))), 26, 39, 0, 71, (bp - 14), bp, 5867)
    -- 16EB
    F.l3 = i16(v269)
    p270 = F.l3
    -- 16EE
    ::L16EE::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(263, 67, 272, 73, ctx))
    c13 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(260, 73, 272, 79, ctx))
    p272 = (F.l1 or 0)
    p273 = p262
    p274 = (F.l4 or 0)
    p275 = (F.l5 or 0)
    if ((((((c13) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L170E
        end
    -- 1707
    v271 = M.level11_inf_sub_06E8(26, 35, 2, 0, (bp - 11), bp, 5901)
    -- 170D
    p272 = (F.l1 or 0)
    p273 = p262
    p274 = (F.l4 or 0)
    p275 = (F.l5 or 0)
    -- 170E
    ::L170E::
    if ((p260) == 0) then
            goto L1713
        end
    -- 1711
    v276 = M.level11_inf_sub_0503((bp - 7), bp, 5907)
    -- 1713
    ::L1713::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 321: the mask of the trigger 0x0040
function M.level11_inf_f321(bp, sb, ra)
    local v277
    local ctx = {}
    -- 171E
    v277 = M.level11_inf_sub_0433((bp - 2), bp, 5920)
    -- 1720
    return RET
end

-- the function 353: the mask of the trigger 0x0400
function M.level11_inf_f353(bp, sb, ra)
    local v278
    local ctx = {}
    -- 1722
    v278 = M.level11_inf_sub_0433((bp - 2), bp, 5924)
    -- 1724
    return RET
end

-- the function 108: the mask of the trigger 0x0001
function M.level11_inf_f108(bp, sb, ra)
    local v279
    local ctx = {}
    -- 1726
    ctx = {}
    RET = i16(olol_getWallType(992, 0, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L1732
        end
    -- 1730
    v279 = M.level11_inf_sub_0626((bp - 2), bp, 5938)
    -- 1732
    ::L1732::
    return RET
end

-- the function 109: the mask of the trigger 0x4001
function M.level11_inf_f109(bp, sb, ra)
    local v280, v281
    local ctx = {}
    -- 1734
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L176C
        end
    -- 173A
    ctx = {}
    RET = i16(olol_getWallType(992, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L176B
        end
    -- 1744
    v280 = M.level11_inf_sub_05CF(27, 0, i16((1) | (2)), 0, (bp - 6), bp, 5964)
    -- 174C
    ctx = {}
    RET = i16(olol_initAnimStruct(28, 0, 224, 32, 10, i16((i16((8) | (32))) | (4)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 3, 0, 0, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    -- 176B
    ::L176B::
    do
        return RET
    end
    -- 176C
    ::L176C::
    ctx = {}
    RET = i16(olol_getWallType(992, 0, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L1779
        end
    -- 1776
    v281 = M.level11_inf_sub_0626((bp - 2), bp, 6008)
    -- 1778
    do
        return RET
    end
    -- 1779
    ::L1779::
    return RET
end

-- the function 77: the mask of the trigger 0x0041
function M.level11_inf_f77(bp, sb, ra)
    local v282, v283
    local ctx = {}
    -- 177B
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L1799
        end
    -- 1780
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L1796
        end
    -- 1786
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 109, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
            goto L1798
    -- 1796
    ::L1796::
    v282 = M.level11_inf_sub_099F((bp - 2), bp, 6040)
    -- 1798
    ::L1798::
            goto L17AD
    -- 1799
    ::L1799::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(202, 9, 218, 39, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L17AD
        end
    -- 17A6
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 77, ctx))
    v283 = M.level11_inf_sub_099F((bp - 2), bp, 6061)
    -- 17AD
    ::L17AD::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    return RET
end

-- the function 45: the mask of the trigger 0x0040
function M.level11_inf_f45(bp, sb, ra)
    local F = M.frame(6068)
    local c313, c5, c6, c7, p301, p302, p304, p311, v284, v285, v286, v287, v288, v289, v290, v291, v292, v293, v294, v295, v296, v297, v298, v299, v300, v303, v305, v306, v307, v308, v309, v310, v312, v314
    local ctx = {}
    -- 17B4
    ctx = {}
    RET = i16(olol_testGameFlag(84, ctx))
    if ((RET) == 0) then
            goto L17BD
        end
    -- 17BB
    do
        return RET
    end
    -- 17BD
    ::L17BD::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L17DD
        end
    -- 17CE
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    v284 = M.level11_inf_sub_0633(109, 3, (bp - 6), bp, 6102)
    -- 17D6
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    do
        return RET
    end
    -- 17DD
    ::L17DD::
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    p301 = F.l1
    p302 = (F.l2 or 0)
    if ((R[7]) == 0) then
            goto L190B
        end
    -- 17E9
    ctx = {}
    RET = i16(olol_testGameFlag(282, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L18A4
        end
    -- 17F2
    ctx = {}
    RET = i16(olol_setGameFlag(83, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(86, 1, ctx))
    v285 = M.level11_inf_sub_06E8(2, 51, 1, 0, (bp - 8), bp, 6144)
    -- 1800
    v286 = M.level11_inf_sub_06F5(0, 52, 1, (bp - 7), bp, 6150)
    -- 1806
    v287 = M.level11_inf_sub_06E8(2, 53, 1, 0, (bp - 8), bp, 6157)
    -- 180D
    v288 = M.level11_inf_sub_06E8(2, 54, 4, 0, (bp - 8), bp, 6164)
    -- 1814
    F.l1 = i16(v288)
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L1863
        end
    -- 181C
    c7 = F.l1
    v289 = M.level11_inf_sub_06E8(2, 55, 2, 0, (bp - 8), bp, 6178)
    -- 1822
    ctx = {}
    RET = i16(olol_setGameFlag(282, 1, ctx))
    ctx = {}
    RET = i16(olol_countAllMonsters(ctx))
    if ((((((RET) == (30)) and 1 or 0))) == 0) then
            goto L183A
        end
    -- 182E
    ctx = {}
    RET = i16(olol_getMonsterStat(10, 0, ctx))
    if ((((((14) > (RET)) and 1 or 0))) == 0) then
            goto L183A
        end
    -- 1837
    ctx = {}
    RET = i16(olol_suspendMonster(10, ctx))
    -- 183A
    ::L183A::
    v290 = M.level11_inf_sub_0024(659, 128, 128, 0, 4, (bp - 9), bp, 6212)
    -- 1844
    R[7] = i16(v290)
    ctx = {}
    RET = i16(olol_makeItem(259, 0, 0, ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(11, 109, 3, ctx))
            goto L1894
    -- 1863
    ::L1863::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L1876
        end
    -- 1868
    c7 = F.l1
    v291 = M.level11_inf_sub_06E8(2, 57, 2, 0, (bp - 8), bp, 6254)
    -- 186E
    v292 = M.level11_inf_sub_0842(1, (bp - 5), bp, 6258)
    -- 1872
    do
        return RET
    end
    -- 1876
    ::L1876::
    c7 = F.l1
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    c6 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    ctx[1] = 10
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((c6) ~= 0) and ((((((-1) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L1887
        end
    -- 1884
    v293 = M.level11_inf_sub_080E((bp - 4), bp, 6278)
    -- 1886
            goto L1894
    -- 1887
    ::L1887::
    v294 = M.level11_inf_sub_06E8(2, 59, 2, 0, (bp - 8), bp, 6285)
    -- 188D
    v295 = M.level11_inf_sub_0842(1, (bp - 5), bp, 6289)
    -- 1891
    do
        return RET
    end
    -- 1894
    ::L1894::
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    v296 = M.level11_inf_sub_0633(109, 3, (bp - 6), bp, 6300)
    -- 189C
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    do
        return RET
    end
    -- 18A4
    ::L18A4::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((F.l2) == (259)) and 1 or 0))) == 0) then
            goto L1902
        end
    -- 18B0
    c5 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    v297 = M.level11_inf_sub_06E8(2, 61, 1, 0, (bp - 8), bp, 6327)
    -- 18B7
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 0, i16((112) + (24)), 0, 5, i16((i16((8) | (32))) | (4)), ctx))
    ctx = {}
    RET = i16(olol_createHandItem(220, 0, 0, ctx))
    v298 = M.level11_inf_sub_06E8(2, 62, 2, 0, (bp - 8), bp, 6357)
    -- 18D5
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    if ((RET) == 0) then
            goto L18E5
        end
    -- 18DA
    ctx = {}
    RET = i16(olol_createLevelItem(125, 0, 0, 11, 109, 64, 64, 0, ctx))
            goto L18EE
    -- 18E5
    ::L18E5::
    ctx = {}
    RET = i16(olol_giveItem(125, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(125, 1, ctx))
    -- 18EE
    ::L18EE::
    ctx = {}
    RET = i16(olol_setGameFlag(81, 1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    v299 = M.level11_inf_sub_0633(109, 3, (bp - 6), bp, 6394)
    -- 18FA
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    do
        return RET
    end
    -- 1902
    ::L1902::
    c5 = F.l2
    v300 = M.level11_inf_sub_06E8(2, 60, 2, 0, (bp - 8), bp, 6408)
    -- 1908
    -- 1909
    F.l1 = i16(1)
    p301 = F.l1
    p302 = c5
    -- 190B
    ::L190B::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (81)), 28, i16((i16((112) + (81))) + (i16((45) - (1)))), i16((28) + (i16((36) - (1)))), ctx))
    p304 = p301
    if (((((((((p301) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L192C
        end
    -- 1923
    v303 = M.level11_inf_sub_06E8(2, 66, 2, 0, (bp - 8), bp, 6441)
    -- 1929
    F.l1 = i16(1)
    p304 = F.l1
    -- 192C
    ::L192C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(214, 70, 226, 79, ctx))
    p311 = p304
    if (((((((((p304) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1990
        end
    -- 193A
    ctx = {}
    RET = i16(olol_testGameFlag(283, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1950
        end
    -- 1943
    ctx = {}
    RET = i16(olol_setGameFlag(283, 1, ctx))
    v305 = M.level11_inf_sub_06E8(2, 64, 2, 0, (bp - 8), bp, 6478)
    -- 194E
            goto L198E
    -- 1950
    ::L1950::
    ctx = {}
    ctx[1] = -30
    RET = i16(olol_characterSkillTest(1, ctx))
    c6 = ((((-1) < (RET)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    if ((((((c6) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L196F
        end
    -- 195E
    v306 = M.level11_inf_sub_080E((bp - 4), bp, 6496)
    -- 1960
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    v307 = M.level11_inf_sub_0633(109, 3, (bp - 6), bp, 6504)
    -- 1968
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    do
        return RET
    end
    -- 196F
    ::L196F::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((11) > (RET)) and 1 or 0))) == 0) then
            goto L1987
        end
    -- 1979
    v308 = M.level11_inf_sub_06E8(2, 63, 2, 0, (bp - 8), bp, 6527)
    -- 197F
    v309 = M.level11_inf_sub_0842(1, (bp - 5), bp, 6531)
    -- 1983
    do
        return RET
    end
    -- 1987
    ::L1987::
    v310 = M.level11_inf_sub_06E8(2, 65, 2, 0, (bp - 8), bp, 6541)
    -- 198D
    -- 198E
    ::L198E::
    F.l1 = i16(1)
    p311 = F.l1
    -- 1990
    ::L1990::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (56)), 8, i16((i16((112) + (56))) + (i16((96) - (1)))), i16((8) + (i16((88) - (1)))), ctx))
    if (((((((((((((p311) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) ~= 0) and ((((((p311) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L19B3
        end
    -- 19AC
    v312 = M.level11_inf_sub_06E8(2, 67, 2, 0, (bp - 8), bp, 6578)
    -- 19B2
    -- 19B3
    ::L19B3::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (26)), 49, i16((i16((112) + (26))) + (i16((27) - (1)))), i16((49) + (i16((43) - (1)))), ctx))
    c313 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(i16((112) + (154)), 46, i16((i16((112) + (154))) + (i16((22) - (1)))), i16((46) + (i16((32) - (1)))), ctx))
    if (((((((((p311) == 0) and 1 or 0)) ~= 0) and ((((((c313) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L19E8
        end
    -- 19E1
    v314 = M.level11_inf_sub_06E8(2, 68, 2, 0, (bp - 8), bp, 6631)
    -- 19E7
    -- 19E8
    ::L19E8::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    return RET
end

-- the function 735: the mask of the trigger 0x0083
function M.level11_inf_f735(bp, sb, ra)
    local v315
    local ctx = {}
    -- 19F3
    v315 = M.level11_inf_sub_0153(735, 734, 1, 17, 705, (bp - 7), bp, 6653)
    -- 19FD
    return RET
end

-- the function 734: the mask of the trigger 0x0002
function M.level11_inf_f734(bp, sb, ra)
    local ctx = {}
    -- 1A00
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(590, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1A16
        end
    -- 1A0C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 75, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(590, 1, ctx))
    -- 1A16
    ::L1A16::
    return RET
end

-- the function 281: the mask of the trigger 0x0040
function M.level11_inf_f281(bp, sb, ra)
    local v316
    local ctx = {}
    -- 1A18
    v316 = M.level11_inf_sub_0084(281, 1, 2, (bp - 5), bp, 6686)
    -- 1A1E
    return RET
end

-- the function 653: the mask of the trigger 0x0040
function M.level11_inf_f653(bp, sb, ra)
    local v317
    local ctx = {}
    -- 1A21
    v317 = M.level11_inf_sub_0084(653, 0, 1, (bp - 5), bp, 6695)
    -- 1A27
    return RET
end

-- the function 553: the mask of the trigger 0x0040
function M.level11_inf_f553(bp, sb, ra)
    local ctx = {}
    -- 1A2A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1A40
        end
    -- 1A30
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 31, 214, 102, ctx))
    if ((RET) == 0) then
            goto L1A40
        end
    -- 1A3B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 99, ctx))
    -- 1A40
    ::L1A40::
    return RET
end

-- the function 617: the mask of the trigger 0x0040
function M.level11_inf_f617(bp, sb, ra)
    local ctx = {}
    -- 1A42
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1A58
        end
    -- 1A48
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 31, 214, 102, ctx))
    if ((RET) == 0) then
            goto L1A58
        end
    -- 1A53
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 99, ctx))
    -- 1A58
    ::L1A58::
    return RET
end

-- the function 426: the mask of the trigger 0x0040
function M.level11_inf_f426(bp, sb, ra)
    local ctx = {}
    -- 1A5A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1A70
        end
    -- 1A60
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 31, 214, 102, ctx))
    if ((RET) == 0) then
            goto L1A70
        end
    -- 1A6B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 99, ctx))
    -- 1A70
    ::L1A70::
    return RET
end

-- the function 490: the mask of the trigger 0x0040
function M.level11_inf_f490(bp, sb, ra)
    local ctx = {}
    -- 1A72
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1A88
        end
    -- 1A78
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 31, 214, 102, ctx))
    if ((RET) == 0) then
            goto L1A88
        end
    -- 1A83
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 99, ctx))
    -- 1A88
    ::L1A88::
    return RET
end

-- the function 463: the mask of the trigger 0x0040
function M.level11_inf_f463(bp, sb, ra)
    local ctx = {}
    -- 1A8A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1AA0
        end
    -- 1A90
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 31, 214, 102, ctx))
    if ((RET) == 0) then
            goto L1AA0
        end
    -- 1A9B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 99, ctx))
    -- 1AA0
    ::L1AA0::
    return RET
end

-- the function 500: the mask of the trigger 0x0040
function M.level11_inf_f500(bp, sb, ra)
    local ctx = {}
    -- 1AA2
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1AB8
        end
    -- 1AA8
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 31, 214, 102, ctx))
    if ((RET) == 0) then
            goto L1AB8
        end
    -- 1AB3
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 99, ctx))
    -- 1AB8
    ::L1AB8::
    return RET
end

-- the function 531: the mask of the trigger 0x0040
function M.level11_inf_f531(bp, sb, ra)
    local ctx = {}
    -- 1ABA
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1AD0
        end
    -- 1AC0
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 31, 214, 102, ctx))
    if ((RET) == 0) then
            goto L1AD0
        end
    -- 1ACB
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 99, ctx))
    -- 1AD0
    ::L1AD0::
    return RET
end

-- the function 168: the mask of the trigger 0x0040
function M.level11_inf_f168(bp, sb, ra)
    local ctx = {}
    -- 1AD2
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1AE8
        end
    -- 1AD8
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 31, 214, 102, ctx))
    if ((RET) == 0) then
            goto L1AE8
        end
    -- 1AE3
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 99, ctx))
    -- 1AE8
    ::L1AE8::
    return RET
end

-- the function 106: the mask of the trigger 0x0040
function M.level11_inf_f106(bp, sb, ra)
    local ctx = {}
    -- 1AEA
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1B00
        end
    -- 1AF0
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 31, 214, 102, ctx))
    if ((RET) == 0) then
            goto L1B00
        end
    -- 1AFB
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 99, ctx))
    -- 1B00
    ::L1B00::
    return RET
end

-- the function 139: the mask of the trigger 0x0040
function M.level11_inf_f139(bp, sb, ra)
    local ctx = {}
    -- 1B02
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1B18
        end
    -- 1B08
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(186, 31, 214, 102, ctx))
    if ((RET) == 0) then
            goto L1B18
        end
    -- 1B13
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 99, ctx))
    -- 1B18
    ::L1B18::
    return RET
end

-- the function 613: the mask of the trigger 0x0040
function M.level11_inf_f613(bp, sb, ra)
    local ctx = {}
    -- 1B1A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1B30
        end
    -- 1B20
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1B30
        end
    -- 1B2B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1B30
    ::L1B30::
    return RET
end

-- the function 448: the mask of the trigger 0x0040
function M.level11_inf_f448(bp, sb, ra)
    local ctx = {}
    -- 1B32
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1B48
        end
    -- 1B38
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1B48
        end
    -- 1B43
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1B48
    ::L1B48::
    return RET
end

-- the function 42: the mask of the trigger 0x0040
function M.level11_inf_f42(bp, sb, ra)
    local ctx = {}
    -- 1B4A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1B60
        end
    -- 1B50
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1B60
        end
    -- 1B5B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1B60
    ::L1B60::
    return RET
end

-- the function 409: the mask of the trigger 0x0040
function M.level11_inf_f409(bp, sb, ra)
    local ctx = {}
    -- 1B62
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1B78
        end
    -- 1B68
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1B78
        end
    -- 1B73
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1B78
    ::L1B78::
    return RET
end

-- the function 415: the mask of the trigger 0x0040
function M.level11_inf_f415(bp, sb, ra)
    local ctx = {}
    -- 1B7A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1B90
        end
    -- 1B80
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1B90
        end
    -- 1B8B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1B90
    ::L1B90::
    return RET
end

-- the function 122: the mask of the trigger 0x0040
function M.level11_inf_f122(bp, sb, ra)
    local ctx = {}
    -- 1B92
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1BA8
        end
    -- 1B98
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1BA8
        end
    -- 1BA3
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1BA8
    ::L1BA8::
    return RET
end

-- the function 121: the mask of the trigger 0x0040
function M.level11_inf_f121(bp, sb, ra)
    local ctx = {}
    -- 1BAA
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1BC0
        end
    -- 1BB0
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1BC0
        end
    -- 1BBB
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1BC0
    ::L1BC0::
    return RET
end

-- the function 275: the mask of the trigger 0x0040
function M.level11_inf_f275(bp, sb, ra)
    local ctx = {}
    -- 1BC2
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1BD8
        end
    -- 1BC8
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1BD8
        end
    -- 1BD3
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1BD8
    ::L1BD8::
    return RET
end

-- the function 337: the mask of the trigger 0x0040
function M.level11_inf_f337(bp, sb, ra)
    local ctx = {}
    -- 1BDA
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1BF0
        end
    -- 1BE0
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1BF0
        end
    -- 1BEB
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1BF0
    ::L1BF0::
    return RET
end

-- the function 163: the mask of the trigger 0x0040
function M.level11_inf_f163(bp, sb, ra)
    local ctx = {}
    -- 1BF2
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1C08
        end
    -- 1BF8
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1C08
        end
    -- 1C03
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1C08
    ::L1C08::
    return RET
end

-- the function 290: the mask of the trigger 0x0040
function M.level11_inf_f290(bp, sb, ra)
    local ctx = {}
    -- 1C0A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1C20
        end
    -- 1C10
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1C20
        end
    -- 1C1B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1C20
    ::L1C20::
    return RET
end

-- the function 418: the mask of the trigger 0x0040
function M.level11_inf_f418(bp, sb, ra)
    local ctx = {}
    -- 1C22
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1C38
        end
    -- 1C28
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1C38
        end
    -- 1C33
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1C38
    ::L1C38::
    return RET
end

-- the function 451: the mask of the trigger 0x0040
function M.level11_inf_f451(bp, sb, ra)
    local ctx = {}
    -- 1C3A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1C50
        end
    -- 1C40
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1C50
        end
    -- 1C4B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1C50
    ::L1C50::
    return RET
end

-- the function 595: the mask of the trigger 0x0040
function M.level11_inf_f595(bp, sb, ra)
    local ctx = {}
    -- 1C52
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1C68
        end
    -- 1C58
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1C68
        end
    -- 1C63
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1C68
    ::L1C68::
    return RET
end

-- the function 272: the mask of the trigger 0x0040
function M.level11_inf_f272(bp, sb, ra)
    local ctx = {}
    -- 1C6A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1C80
        end
    -- 1C70
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1C80
        end
    -- 1C7B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1C80
    ::L1C80::
    return RET
end

-- the function 270: the mask of the trigger 0x0040
function M.level11_inf_f270(bp, sb, ra)
    local ctx = {}
    -- 1C82
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1C98
        end
    -- 1C88
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1C98
        end
    -- 1C93
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1C98
    ::L1C98::
    return RET
end

-- the function 689: the mask of the trigger 0x0040
function M.level11_inf_f689(bp, sb, ra)
    local ctx = {}
    -- 1C9A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1CB0
        end
    -- 1CA0
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1CB0
        end
    -- 1CAB
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1CB0
    ::L1CB0::
    return RET
end

-- the function 358: the mask of the trigger 0x0040
function M.level11_inf_f358(bp, sb, ra)
    local ctx = {}
    -- 1CB2
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1CC8
        end
    -- 1CB8
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 45, 225, 93, ctx))
    if ((RET) == 0) then
            goto L1CC8
        end
    -- 1CC3
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 98, ctx))
    -- 1CC8
    ::L1CC8::
    return RET
end

-- the subroutine at 1CC9
function M.level11_inf_sub_1CC9(bp, sb, ra)
    local v318
    local ctx = {}
    -- 1CC9
    ctx = {}
    RET = i16(olol_testGameFlag(84, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1CDE
        end
    -- 1CD1
    ctx = {}
    ctx[1] = 2
    RET = i16(olol_countSpecificMonsters(ctx))
    if ((((((RET) ~= (3)) and 1 or 0))) == 0) then
            goto L1CDE
        end
    -- 1CDA
    v318 = M.level11_inf_sub_0842(0, (bp - 3), bp, 7389)
    -- 1CDD
    -- 1CDE
    ::L1CDE::
    return RET
end

-- the function 135: the mask of the trigger 0x0002
function M.level11_inf_f135(bp, sb, ra)
    local v319
    local ctx = {}
    -- 1CE0
    v319 = M.level11_inf_sub_1CC9((bp - 2), bp, 7394)
    -- 1CE2
    return RET
end

-- the function 104: the mask of the trigger 0x0002
function M.level11_inf_f104(bp, sb, ra)
    local v320
    local ctx = {}
    -- 1CE4
    v320 = M.level11_inf_sub_1CC9((bp - 2), bp, 7398)
    -- 1CE6
    return RET
end

-- the function 515: the mask of the trigger 0x0002
function M.level11_inf_f515(bp, sb, ra)
    local v321
    local ctx = {}
    -- 1CE8
    v321 = M.level11_inf_sub_1CC9((bp - 2), bp, 7402)
    -- 1CEA
    return RET
end

-- the function 455: the mask of the trigger 0x0002
function M.level11_inf_f455(bp, sb, ra)
    local v322
    local ctx = {}
    -- 1CEC
    v322 = M.level11_inf_sub_1CC9((bp - 2), bp, 7406)
    -- 1CEE
    return RET
end

-- the function 475: the mask of the trigger 0x0002
function M.level11_inf_f475(bp, sb, ra)
    local v323
    local ctx = {}
    -- 1CF0
    v323 = M.level11_inf_sub_1CC9((bp - 2), bp, 7410)
    -- 1CF2
    return RET
end

-- the function 668: the mask of the trigger 0x0002
function M.level11_inf_f668(bp, sb, ra)
    local v324
    local ctx = {}
    -- 1CF4
    v324 = M.level11_inf_sub_1CC9((bp - 2), bp, 7414)
    -- 1CF6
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
    { name = "level11_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level11_inf_sub_0024", kind = "subroutine", index = 36, formals = 5, frame = 3 },
    { name = "level11_inf_sub_0040", kind = "subroutine", index = 64, formals = 5, frame = 3 },
    { name = "level11_inf_sub_0074", kind = "subroutine", index = 116, formals = 1, frame = 3 },
    { name = "level11_inf_sub_0084", kind = "subroutine", index = 132, formals = 3, frame = 3 },
    { name = "level11_inf_sub_0135", kind = "subroutine", index = 309, formals = 2, frame = 3 },
    { name = "level11_inf_sub_0153", kind = "subroutine", index = 339, formals = 5, frame = 3 },
    { name = "level11_inf_sub_019B", kind = "subroutine", index = 411, formals = 0, frame = 3 },
    { name = "level11_inf_sub_0214", kind = "subroutine", index = 532, formals = 3, frame = 3 },
    { name = "level11_inf_sub_0226", kind = "subroutine", index = 550, formals = 4, frame = 3 },
    { name = "level11_inf_sub_023A", kind = "subroutine", index = 570, formals = 5, frame = 3 },
    { name = "level11_inf_sub_02A3", kind = "subroutine", index = 675, formals = 0, frame = 3 },
    { name = "level11_inf_sub_02B0", kind = "subroutine", index = 688, formals = 10, frame = 3 },
    { name = "level11_inf_sub_0433", kind = "subroutine", index = 1075, formals = 0, frame = 3 },
    { name = "level11_inf_sub_0489", kind = "subroutine", index = 1161, formals = 0, frame = 3 },
    { name = "level11_inf_sub_0503", kind = "subroutine", index = 1283, formals = 0, frame = 3 },
    { name = "level11_inf_sub_0576", kind = "subroutine", index = 1398, formals = 0, frame = 3 },
    { name = "level11_inf_sub_05CF", kind = "subroutine", index = 1487, formals = 4, frame = 3 },
    { name = "level11_inf_sub_0600", kind = "subroutine", index = 1536, formals = 2, frame = 3 },
    { name = "level11_inf_sub_0626", kind = "subroutine", index = 1574, formals = 0, frame = 3 },
    { name = "level11_inf_sub_0633", kind = "subroutine", index = 1587, formals = 2, frame = 3 },
    { name = "level11_inf_sub_0640", kind = "subroutine", index = 1600, formals = 3, frame = 3 },
    { name = "level11_inf_sub_06A8", kind = "subroutine", index = 1704, formals = 5, frame = 3 },
    { name = "level11_inf_sub_06CF", kind = "subroutine", index = 1743, formals = 6, frame = 3 },
    { name = "level11_inf_sub_06E8", kind = "subroutine", index = 1768, formals = 4, frame = 3 },
    { name = "level11_inf_sub_06F5", kind = "subroutine", index = 1781, formals = 3, frame = 3 },
    { name = "level11_inf_sub_0705", kind = "subroutine", index = 1797, formals = 7, frame = 3 },
    { name = "level11_inf_sub_0791", kind = "subroutine", index = 1937, formals = 5, frame = 3 },
    { name = "level11_inf_sub_080E", kind = "subroutine", index = 2062, formals = 0, frame = 3 },
    { name = "level11_inf_sub_0842", kind = "subroutine", index = 2114, formals = 1, frame = 3 },
    { name = "level11_inf_sub_099F", kind = "subroutine", index = 2463, formals = 0, frame = 3 },
    { name = "level11_inf_sub_0ACD", kind = "subroutine", index = 2765, formals = 0, frame = 3 },
    { name = "level11_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level11_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level11_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level11_inf_sub_0C34", kind = "subroutine", index = 3124, formals = 2, frame = 3 },
    { name = "level11_inf_f1027", kind = "function", index = 1027, formals = 0, frame = 3 },
    { name = "level11_inf_f673", kind = "function", index = 673, formals = 0, frame = 3 },
    { name = "level11_inf_f611", kind = "function", index = 611, formals = 0, frame = 3 },
    { name = "level11_inf_f453", kind = "function", index = 453, formals = 0, frame = 3 },
    { name = "level11_inf_f523", kind = "function", index = 523, formals = 0, frame = 3 },
    { name = "level11_inf_f265", kind = "function", index = 265, formals = 0, frame = 3 },
    { name = "level11_inf_f225", kind = "function", index = 225, formals = 0, frame = 3 },
    { name = "level11_inf_f165", kind = "function", index = 165, formals = 0, frame = 3 },
    { name = "level11_inf_f113", kind = "function", index = 113, formals = 0, frame = 3 },
    { name = "level11_inf_f432", kind = "function", index = 432, formals = 0, frame = 3 },
    { name = "level11_inf_f561", kind = "function", index = 561, formals = 0, frame = 3 },
    { name = "level11_inf_f208", kind = "function", index = 208, formals = 0, frame = 3 },
    { name = "level11_inf_f277", kind = "function", index = 277, formals = 0, frame = 3 },
    { name = "level11_inf_f473", kind = "function", index = 473, formals = 0, frame = 3 },
    { name = "level11_inf_f284", kind = "function", index = 284, formals = 0, frame = 3 },
    { name = "level11_inf_f131", kind = "function", index = 131, formals = 0, frame = 3 },
    { name = "level11_inf_f117", kind = "function", index = 117, formals = 0, frame = 3 },
    { name = "level11_inf_f248", kind = "function", index = 248, formals = 0, frame = 3 },
    { name = "level11_inf_f434", kind = "function", index = 434, formals = 0, frame = 3 },
    { name = "level11_inf_f612", kind = "function", index = 612, formals = 0, frame = 3 },
    { name = "level11_inf_f452", kind = "function", index = 452, formals = 0, frame = 3 },
    { name = "level11_inf_f369", kind = "function", index = 369, formals = 0, frame = 3 },
    { name = "level11_inf_f497", kind = "function", index = 497, formals = 0, frame = 3 },
    { name = "level11_inf_f498", kind = "function", index = 498, formals = 0, frame = 3 },
    { name = "level11_inf_f530", kind = "function", index = 530, formals = 0, frame = 3 },
    { name = "level11_inf_f560", kind = "function", index = 560, formals = 0, frame = 3 },
    { name = "level11_inf_f621", kind = "function", index = 621, formals = 0, frame = 3 },
    { name = "level11_inf_f274", kind = "function", index = 274, formals = 0, frame = 3 },
    { name = "level11_inf_f380", kind = "function", index = 380, formals = 0, frame = 3 },
    { name = "level11_inf_f503", kind = "function", index = 503, formals = 0, frame = 3 },
    { name = "level11_inf_f282", kind = "function", index = 282, formals = 0, frame = 3 },
    { name = "level11_inf_f604", kind = "function", index = 604, formals = 0, frame = 3 },
    { name = "level11_inf_f577", kind = "function", index = 577, formals = 0, frame = 3 },
    { name = "level11_inf_f545", kind = "function", index = 545, formals = 0, frame = 3 },
    { name = "level11_inf_f454", kind = "function", index = 454, formals = 0, frame = 3 },
    { name = "level11_inf_f555", kind = "function", index = 555, formals = 0, frame = 3 },
    { name = "level11_inf_f433", kind = "function", index = 433, formals = 0, frame = 3 },
    { name = "level11_inf_f209", kind = "function", index = 209, formals = 0, frame = 3 },
    { name = "level11_inf_f309", kind = "function", index = 309, formals = 0, frame = 3 },
    { name = "level11_inf_f474", kind = "function", index = 474, formals = 0, frame = 3 },
    { name = "level11_inf_f593", kind = "function", index = 593, formals = 0, frame = 3 },
    { name = "level11_inf_f264", kind = "function", index = 264, formals = 0, frame = 3 },
    { name = "level11_inf_f193", kind = "function", index = 193, formals = 0, frame = 3 },
    { name = "level11_inf_f197", kind = "function", index = 197, formals = 0, frame = 3 },
    { name = "level11_inf_f114", kind = "function", index = 114, formals = 0, frame = 3 },
    { name = "level11_inf_f316", kind = "function", index = 316, formals = 0, frame = 3 },
    { name = "level11_inf_f547", kind = "function", index = 547, formals = 0, frame = 3 },
    { name = "level11_inf_f700", kind = "function", index = 700, formals = 0, frame = 3 },
    { name = "level11_inf_f167", kind = "function", index = 167, formals = 0, frame = 3 },
    { name = "level11_inf_f583", kind = "function", index = 583, formals = 0, frame = 3 },
    { name = "level11_inf_f551", kind = "function", index = 551, formals = 0, frame = 3 },
    { name = "level11_inf_f519", kind = "function", index = 519, formals = 0, frame = 3 },
    { name = "level11_inf_f487", kind = "function", index = 487, formals = 0, frame = 3 },
    { name = "level11_inf_f366", kind = "function", index = 366, formals = 0, frame = 3 },
    { name = "level11_inf_f334", kind = "function", index = 334, formals = 0, frame = 3 },
    { name = "level11_inf_f628", kind = "function", index = 628, formals = 0, frame = 3 },
    { name = "level11_inf_f660", kind = "function", index = 660, formals = 0, frame = 3 },
    { name = "level11_inf_f321", kind = "function", index = 321, formals = 0, frame = 3 },
    { name = "level11_inf_f353", kind = "function", index = 353, formals = 0, frame = 3 },
    { name = "level11_inf_f108", kind = "function", index = 108, formals = 0, frame = 3 },
    { name = "level11_inf_f109", kind = "function", index = 109, formals = 0, frame = 3 },
    { name = "level11_inf_f77", kind = "function", index = 77, formals = 0, frame = 3 },
    { name = "level11_inf_f45", kind = "function", index = 45, formals = 0, frame = 3 },
    { name = "level11_inf_f735", kind = "function", index = 735, formals = 0, frame = 3 },
    { name = "level11_inf_f734", kind = "function", index = 734, formals = 0, frame = 3 },
    { name = "level11_inf_f281", kind = "function", index = 281, formals = 0, frame = 3 },
    { name = "level11_inf_f653", kind = "function", index = 653, formals = 0, frame = 3 },
    { name = "level11_inf_f553", kind = "function", index = 553, formals = 0, frame = 3 },
    { name = "level11_inf_f617", kind = "function", index = 617, formals = 0, frame = 3 },
    { name = "level11_inf_f426", kind = "function", index = 426, formals = 0, frame = 3 },
    { name = "level11_inf_f490", kind = "function", index = 490, formals = 0, frame = 3 },
    { name = "level11_inf_f463", kind = "function", index = 463, formals = 0, frame = 3 },
    { name = "level11_inf_f500", kind = "function", index = 500, formals = 0, frame = 3 },
    { name = "level11_inf_f531", kind = "function", index = 531, formals = 0, frame = 3 },
    { name = "level11_inf_f168", kind = "function", index = 168, formals = 0, frame = 3 },
    { name = "level11_inf_f106", kind = "function", index = 106, formals = 0, frame = 3 },
    { name = "level11_inf_f139", kind = "function", index = 139, formals = 0, frame = 3 },
    { name = "level11_inf_f613", kind = "function", index = 613, formals = 0, frame = 3 },
    { name = "level11_inf_f448", kind = "function", index = 448, formals = 0, frame = 3 },
    { name = "level11_inf_f42", kind = "function", index = 42, formals = 0, frame = 3 },
    { name = "level11_inf_f409", kind = "function", index = 409, formals = 0, frame = 3 },
    { name = "level11_inf_f415", kind = "function", index = 415, formals = 0, frame = 3 },
    { name = "level11_inf_f122", kind = "function", index = 122, formals = 0, frame = 3 },
    { name = "level11_inf_f121", kind = "function", index = 121, formals = 0, frame = 3 },
    { name = "level11_inf_f275", kind = "function", index = 275, formals = 0, frame = 3 },
    { name = "level11_inf_f337", kind = "function", index = 337, formals = 0, frame = 3 },
    { name = "level11_inf_f163", kind = "function", index = 163, formals = 0, frame = 3 },
    { name = "level11_inf_f290", kind = "function", index = 290, formals = 0, frame = 3 },
    { name = "level11_inf_f418", kind = "function", index = 418, formals = 0, frame = 3 },
    { name = "level11_inf_f451", kind = "function", index = 451, formals = 0, frame = 3 },
    { name = "level11_inf_f595", kind = "function", index = 595, formals = 0, frame = 3 },
    { name = "level11_inf_f272", kind = "function", index = 272, formals = 0, frame = 3 },
    { name = "level11_inf_f270", kind = "function", index = 270, formals = 0, frame = 3 },
    { name = "level11_inf_f689", kind = "function", index = 689, formals = 0, frame = 3 },
    { name = "level11_inf_f358", kind = "function", index = 358, formals = 0, frame = 3 },
    { name = "level11_inf_sub_1CC9", kind = "subroutine", index = 7369, formals = 0, frame = 3 },
    { name = "level11_inf_f135", kind = "function", index = 135, formals = 0, frame = 3 },
    { name = "level11_inf_f104", kind = "function", index = 104, formals = 0, frame = 3 },
    { name = "level11_inf_f515", kind = "function", index = 515, formals = 0, frame = 3 },
    { name = "level11_inf_f455", kind = "function", index = 455, formals = 0, frame = 3 },
    { name = "level11_inf_f475", kind = "function", index = 475, formals = 0, frame = 3 },
    { name = "level11_inf_f668", kind = "function", index = 668, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "PGAS",
    "CHIEF0C",
    "CHIEF2",
    "CHIEF.CPS",
    "CHIEF1",
    "CHIEF3",
    "CHIEF4",
    "CHIEF0B",
    "CHIEF0A",
    "WDR.CPS",
    "WDR1",
    "WDR2",
    "WDR",
    "WDRHUT.CPS",
    "WDRHUT1",
    "WDRHUT2",
    "WDRHUT3",
    "WDRHUT4",
    "SFLETCH.CPS",
    "SFLETCH1",
    "SFLETCH2",
    "FLETCH",
    "SMITHY.CPS",
    "SMITHY1",
    "SMITHY2",
    "SMITHY3",
    "SMITHY",
    "KINGPAL.CPS",
    "KINGPAL",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [1026] = 65535,
    [1027] = 65535,
    [673] = 131,
    [611] = 2,
    [453] = 2,
    [523] = 2,
    [265] = 2,
    [225] = 2,
    [165] = 2,
    [113] = 2,
    [432] = 2,
    [561] = 2,
    [208] = 2,
    [277] = 2,
    [473] = 2,
    [284] = 2,
    [131] = 706,
    [117] = 706,
    [248] = 706,
    [434] = 706,
    [612] = 706,
    [452] = 706,
    [369] = 706,
    [497] = 706,
    [498] = 706,
    [530] = 706,
    [560] = 706,
    [621] = 706,
    [274] = 706,
    [380] = 706,
    [503] = 706,
    [282] = 706,
    [604] = 706,
    [577] = 64,
    [545] = 1024,
    [454] = 2,
    [555] = 2,
    [433] = 2,
    [209] = 2,
    [309] = 2,
    [474] = 2,
    [593] = 2,
    [264] = 2,
    [193] = 2,
    [197] = 2,
    [114] = 2,
    [316] = 2,
    [547] = 18,
    [700] = 18,
    [167] = 18,
    [583] = 1,
    [551] = 16387,
    [519] = 65,
    [487] = 64,
    [366] = 16387,
    [334] = 64,
    [628] = 16387,
    [660] = 64,
    [321] = 64,
    [353] = 1024,
    [108] = 1,
    [109] = 16385,
    [77] = 65,
    [45] = 64,
    [735] = 131,
    [734] = 2,
    [281] = 64,
    [653] = 64,
    [553] = 64,
    [617] = 64,
    [426] = 64,
    [490] = 64,
    [463] = 64,
    [500] = 64,
    [531] = 64,
    [168] = 64,
    [106] = 64,
    [139] = 64,
    [613] = 64,
    [448] = 64,
    [42] = 64,
    [409] = 64,
    [415] = 64,
    [122] = 64,
    [121] = 64,
    [275] = 64,
    [337] = 64,
    [163] = 64,
    [290] = 64,
    [418] = 64,
    [451] = 64,
    [595] = 64,
    [272] = 64,
    [270] = 64,
    [689] = 64,
    [358] = 64,
    [135] = 2,
    [104] = 2,
    [515] = 2,
    [455] = 2,
    [475] = 2,
    [668] = 2,
}

return M
