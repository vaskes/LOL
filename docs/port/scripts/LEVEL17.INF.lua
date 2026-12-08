-- Lands of Lore: the script LEVEL17.INF (the pack L17.PAK)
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
function M.level17_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    return RET
end

-- the subroutine at 0028
function M.level17_inf_sub_0028(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 0028
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a4, 1, 0, a3, 0, ctx))
    if ((((((a2) == (1)) and 1 or 0))) == 0) then
            goto L0049
        end
    -- 0045
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0049
    ::L0049::
    if ((((((a2) == (2)) and 1 or 0))) == 0) then
            goto L0052
        end
    -- 004E
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    -- 0052
    ::L0052::
    return RET
end

-- the subroutine at 007A
function M.level17_inf_sub_007A(bp, sb, ra)
    local ctx = {}
    -- 007A
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    return RET
end

-- the subroutine at 008E
function M.level17_inf_sub_008E(a1, a2, a3, bp, sb, ra)
    local F = M.frame(142)
    local p1
    local ctx = {}
    -- 008E
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L009C
        end
    -- 0096
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 8, -1, -1, ctx))
    -- 009C
    ::L009C::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L00A7
        end
    -- 00A1
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 9, -1, -1, ctx))
    -- 00A7
    ::L00A7::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L00AF
        end
    -- 00AC
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 00AF
    ::L00AF::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L00C4
        end
    -- 00B4
    ::L00B4::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L00C1
        end
    -- 00B9
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L00C0
        end
    -- 00BF
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 00C0
    ::L00C0::
            goto L00B4
    -- 00C1
    ::L00C1::
    F.l1 = i16(R[7])
    p1 = F.l1
            goto L00D6
    -- 00C4
    ::L00C4::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00D0
        end
    -- 00CD
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 00D0
    ::L00D0::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p1 = F.l1
    -- 00D6
    ::L00D6::
    if ((a3) == 0) then
            goto L00DA
        end
    -- 00D9
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 00DA
    ::L00DA::
    RET = i16(p1)
    return RET
end

-- the subroutine at 00E0
function M.level17_inf_sub_00E0(a1, a2, a3, a4, bp, sb, ra)
    local v2
    local ctx = {}
    -- 00E0
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L00EF
        end
    -- 00E5
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 00EF
    ::L00EF::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v2 = M.level17_inf_sub_008E(a3, -1, 1, (bp - 5), bp, 251)
    -- 00FB
    RET = i16(v2)
    return RET
end

-- the subroutine at 0100
function M.level17_inf_sub_0100(a1, a2, a3, a4, a5, bp, sb, ra)
    local v3
    local ctx = {}
    -- 0100
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L010D
        end
    -- 0108
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 010D
    ::L010D::
    v3 = M.level17_inf_sub_008E(a1, a2, a3, (bp - 5), bp, 274)
    -- 0112
    RET = i16(v3)
    return RET
end

-- the subroutine at 0117
function M.level17_inf_sub_0117(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(279)
    local c5, v4
    local ctx = {}
    -- 0117
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v4 = M.level17_inf_sub_0100(a4, a1, a5, a3, a6, (bp - 8), bp, 292)
    -- 0124
    F.l1 = i16(v4)
    c5 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c5)
    return RET
end

-- the subroutine at 0130
function M.level17_inf_sub_0130(a1, a2, a3, a4, bp, sb, ra)
    local v6
    local ctx = {}
    -- 0130
    v6 = M.level17_inf_sub_0117(0, a1, a2, a3, 1, a4, (bp - 8), bp, 312)
    -- 0138
    RET = i16(v6)
    return RET
end

-- the subroutine at 013D
function M.level17_inf_sub_013D(a1, a2, a3, a4, bp, sb, ra)
    local c7
    local ctx = {}
    -- 013D
    ctx = {}
    RET = i16(olol_testGameFlag(a1, ctx))
    c7 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c7) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0153
        end
    -- 0148
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L014D
        end
    -- 014C
    do
        return RET
    end
    -- 014D
    ::L014D::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 12, ctx))
    do
        return RET
    end
    -- 0153
    ::L0153::
    ctx = {}
    RET = i16(olol_setGameFlag(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((a2) >= (RET)) and 1 or 0))) == 0) then
            goto L0167
        end
    -- 0161
    ctx = {}
    RET = i16(olol_createHandItem(a3, a4, 0, ctx))
            goto L016C
    -- 0167
    ::L0167::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 12, ctx))
    -- 016C
    ::L016C::
    return RET
end

-- the subroutine at 016D
function M.level17_inf_sub_016D(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 016D
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L017C
        end
    -- 0173
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 017C
    ::L017C::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L019B
        end
    -- 0186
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
            goto L01B8
    -- 019B
    ::L019B::
    if ((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (64)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L01B3
        end
    -- 01A4
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L01B8
    -- 01B3
    ::L01B3::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 01B8
    ::L01B8::
    return RET
end

-- the subroutine at 01B9
function M.level17_inf_sub_01B9(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 01B9
    ctx = {}
    RET = i16(olol_testGameFlag(a3, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L01D4
        end
    -- 01C1
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((a1) == (-1)) and 1 or 0))) ~= 0) or ((((((RET) == (a1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L01D4
        end
    -- 01CB
    ctx = {}
    RET = i16(olol_setGameFlag(a3, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(a4, 0, a2, ctx))
    -- 01D4
    ::L01D4::
    return RET
end

-- the subroutine at 01D5
function M.level17_inf_sub_01D5(a1, a2, a3, a4, a5, bp, sb, ra)
    local c8
    local ctx = {}
    -- 01D5
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c8 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, i16((RET) - (1)), a5, ctx))
    return RET
end

-- the subroutine at 01E7
function M.level17_inf_sub_01E7(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(487)
    local c10, c7, c9
    local ctx = {}
    -- 01E7
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L01F4
        end
    -- 01F0
    RET = i16(0)
    do
        return RET
    end
    -- 01F4
    ::L01F4::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c9 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0307
        end
    -- 0200
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c9) == (69)) and 1 or 0))) ~= 0) or ((((((c9) == (72)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02C0
        end
    -- 0212
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L0269
        end
    -- 0218
    if ((a4) == 0) then
            goto L025C
        end
    -- 021B
    c10 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0248
        end
    -- 0224
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c9) == (69)) and 1 or 0))) == 0) then
            goto L0232
        end
    -- 022C
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
            goto L0237
    -- 0232
    ::L0232::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    -- 0237
    ::L0237::
    if ((((((a8) ~= (-1)) and 1 or 0))) == 0) then
            goto L0242
        end
    -- 023C
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0247
    -- 0242
    ::L0242::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
    -- 0247
    ::L0247::
            goto L0257
    -- 0248
    ::L0248::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c10
    ctx[5] = c9
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0257
    ::L0257::
    RET = i16(0)
    do
        return RET
    end
    -- 025C
    ::L025C::
    c10 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0269
    ::L0269::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L0296
        end
    -- 026E
    c10 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c9) == (69)) and 1 or 0))) == 0) then
            goto L027D
        end
    -- 0277
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
            goto L0282
    -- 027D
    ::L027D::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    -- 0282
    ::L0282::
    if ((((((a8) ~= (-1)) and 1 or 0))) == 0) then
            goto L028D
        end
    -- 0287
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0292
    -- 028D
    ::L028D::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
    -- 0292
    ::L0292::
    RET = i16(0)
    do
        return RET
    end
    -- 0296
    ::L0296::
    c10 = F.l2
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((c9) == (69)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02AC
        end
    -- 02A2
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 10, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L02B1
    -- 02AC
    ::L02AC::
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 11, ctx))
    -- 02B1
    ::L02B1::
    if ((((((0) < (c10)) and 1 or 0))) == 0) then
            goto L02BB
        end
    -- 02B6
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 02BB
    ::L02BB::
    RET = i16(0)
    do
        return RET
    end
    -- 02C0
    ::L02C0::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L02CF
        end
    -- 02C5
    c10 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c9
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
    -- 02CF
    ::L02CF::
    c10 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L02EE
        end
    -- 02DA
    if ((((((c9) == (70)) and 1 or 0))) == 0) then
            goto L02E5
        end
    -- 02DF
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 12, ctx))
            goto L02EA
    -- 02E5
    ::L02E5::
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 13, ctx))
    -- 02EA
    ::L02EA::
    RET = i16(0)
    do
        return RET
    end
    -- 02EE
    ::L02EE::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L02FB
        end
    -- 02F5
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L0302
    -- 02FB
    ::L02FB::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 0302
    ::L0302::
    RET = i16(R[7])
    do
        return RET
    end
    -- 0307
    ::L0307::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0385
        end
    -- 030D
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0385
        end
    -- 0316
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L0360
        end
    -- 0323
    if ((((((c9) == (69)) and 1 or 0))) == 0) then
            goto L0351
        end
    -- 0328
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L0347
        end
    -- 032D
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    if ((((((a8) ~= (-1)) and 1 or 0))) == 0) then
            goto L0341
        end
    -- 033B
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0346
    -- 0341
    ::L0341::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
    -- 0346
    ::L0346::
            goto L0350
    -- 0347
    ::L0347::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0350
    ::L0350::
            goto L035F
    -- 0351
    ::L0351::
    if ((((((c9) == (70)) and 1 or 0))) == 0) then
            goto L035F
        end
    -- 0356
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 035F
    ::L035F::
            goto L0367
    -- 0360
    ::L0360::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    -- 0367
    ::L0367::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c7 = ((((RET) ~= (69)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0382
        end
    -- 0378
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L0385
    -- 0382
    ::L0382::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 0385
    ::L0385::
    RET = i16(0)
    return RET
end

-- the subroutine at 038B
function M.level17_inf_sub_038B(bp, sb, ra)
    local F = M.frame(907)
    local c13, c9, v11, v12
    local ctx = {}
    -- 038B
    ctx = {}
    RET = i16(olol_getWallType(992, 2, ctx))
    F.l1 = i16(RET)
    c9 = F.l1
    v11 = M.level17_inf_sub_01E7(326, 2, -1, 1, -30, 1, 2, 3, 992, 321, (bp - 13), bp, 930)
    -- 03A2
    R[7] = i16(v11)
    ctx = {}
    RET = i16(olol_getWallType(992, 2, ctx))
    if ((((((((((c9) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03C6
        end
    -- 03B3
    v12 = M.level17_inf_main((bp - 3), bp, 949)
    -- 03B5
    ctx = {}
    RET = i16(olol_rollDice(1, 12, ctx))
    c13 = i16((RET) + (4))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (4)), -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 03C6
    ::L03C6::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L03EA
        end
    -- 03CB
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L03DC
        end
    -- 03D5
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L03E2
    -- 03DC
    ::L03DC::
    ctx = {}
    RET = i16(olol_createHandItem(262, 1, 0, ctx))
    -- 03E2
    ::L03E2::
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    do
        return RET
    end
    -- 03EA
    ::L03EA::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L03F7
        end
    -- 03EF
    ctx = {}
    RET = i16(olol_createHandItem(219, 1, 0, ctx))
    do
        return RET
    end
    -- 03F7
    ::L03F7::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0404
        end
    -- 03FC
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(0, 0, 17, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(28, ctx))
    -- 0404
    ::L0404::
    return RET
end

-- the subroutine at 0406
function M.level17_inf_sub_0406(bp, sb, ra)
    local v14
    local ctx = {}
    -- 0406
    v14 = M.level17_inf_sub_01E7(517, 1, -1, 1, 25, 1, 1, 4, 993, 322, (bp - 12), bp, 1045)
    -- 0415
    R[7] = i16(v14)
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    if ((((((RET) == (-1)) and 1 or 0))) == 0) then
            goto L0429
        end
    -- 0422
    ctx = {}
    RET = i16(olol_setWallType(993, 2, 0, ctx))
    do
        return RET
    end
    -- 0429
    ::L0429::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0435
        end
    -- 042E
    ctx = {}
    RET = i16(olol_createHandItem(231, 5, 0, ctx))
    do
        return RET
    end
    -- 0435
    ::L0435::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0442
        end
    -- 043A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 18, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(10, ctx))
    -- 0442
    ::L0442::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L044D
        end
    -- 0447
    ctx = {}
    RET = i16(olol_createHandItem(266, 0, 0, ctx))
    -- 044D
    ::L044D::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0458
        end
    -- 0452
    ctx = {}
    RET = i16(olol_createHandItem(274, 0, 0, ctx))
    -- 0458
    ::L0458::
    return RET
end

-- the subroutine at 0459
function M.level17_inf_sub_0459(bp, sb, ra)
    local v15
    local ctx = {}
    -- 0459
    v15 = M.level17_inf_sub_01E7(569, 3, 186, 1, -25, 0, 4, -1, 994, 323, (bp - 12), bp, 1129)
    -- 0469
    return RET
end

-- the subroutine at 046B
function M.level17_inf_sub_046B(bp, sb, ra)
    local F = M.frame(1131)
    local c13, c9, v16, v17
    local ctx = {}
    -- 046B
    ctx = {}
    RET = i16(olol_getWallType(995, 2, ctx))
    F.l1 = i16(RET)
    c9 = F.l1
    v16 = M.level17_inf_sub_01E7(188, 3, -1, 1, -35, 1, 2, 3, 995, 324, (bp - 13), bp, 1154)
    -- 0482
    R[7] = i16(v16)
    ctx = {}
    RET = i16(olol_getWallType(995, 2, ctx))
    if ((((((((((c9) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04A6
        end
    -- 0493
    v17 = M.level17_inf_main((bp - 3), bp, 1173)
    -- 0495
    ctx = {}
    RET = i16(olol_rollDice(1, 10, ctx))
    c13 = i16((RET) + (7))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (7)), -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 04A6
    ::L04A6::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L04B2
        end
    -- 04AB
    ctx = {}
    RET = i16(olol_createHandItem(40, 0, 0, ctx))
    do
        return RET
    end
    -- 04B2
    ::L04B2::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L04BF
        end
    -- 04B7
    ctx = {}
    RET = i16(olol_createHandItem(135, 0, 0, ctx))
    do
        return RET
    end
    -- 04BF
    ::L04BF::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L04CC
        end
    -- 04C4
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(0, 0, 19, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(23, ctx))
    -- 04CC
    ::L04CC::
    return RET
end

-- the subroutine at 04CE
function M.level17_inf_sub_04CE(bp, sb, ra)
    local c18
    local ctx = {}
    -- 04CE
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c18 = RET
    ctx = {}
    RET = i16(olol_getItemPara(RET, 4, ctx))
    if ((((((RET) == (211)) and 1 or 0))) == 0) then
            goto L04E6
        end
    -- 04D9
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_createHandItem(213, 0, 0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 21, ctx))
            goto L04EB
    -- 04E6
    ::L04E6::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 20, ctx))
    -- 04EB
    ::L04EB::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level17_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 04ED
    ctx = {}
    RET = i16(olol_setMusicTrack(329, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level17_inf_f1025(bp, sb, ra)
    local v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30
    local ctx = {}
    -- 04F9
    ctx = {}
    RET = i16(olol_getWallType(462, 3, ctx))
    if ((((((RET) ~= (79)) and 1 or 0))) == 0) then
            goto L052D
        end
    -- 0503
    v19 = M.level17_inf_sub_01D5(460, 192, 64, 3, 4, (bp - 7), bp, 1292)
    -- 050C
    v20 = M.level17_inf_sub_01D5(460, 192, 192, 3, 4, (bp - 7), bp, 1303)
    -- 0517
    v21 = M.level17_inf_sub_01D5(461, 192, 64, 3, 4, (bp - 7), bp, 1313)
    -- 0521
    v22 = M.level17_inf_sub_01D5(461, 192, 192, 3, 4, (bp - 7), bp, 1324)
    -- 052C
    -- 052D
    ::L052D::
    ctx = {}
    RET = i16(olol_getWallType(586, 1, ctx))
    if ((((((RET) ~= (79)) and 1 or 0))) == 0) then
            goto L0561
        end
    -- 0537
    v23 = M.level17_inf_sub_01D5(587, 192, 64, 1, 4, (bp - 7), bp, 1344)
    -- 0540
    v24 = M.level17_inf_sub_01D5(587, 192, 192, 1, 4, (bp - 7), bp, 1355)
    -- 054B
    v25 = M.level17_inf_sub_01D5(588, 192, 64, 1, 4, (bp - 7), bp, 1365)
    -- 0555
    v26 = M.level17_inf_sub_01D5(588, 192, 192, 1, 4, (bp - 7), bp, 1376)
    -- 0560
    -- 0561
    ::L0561::
    ctx = {}
    RET = i16(olol_getWallType(412, 2, ctx))
    if ((((((RET) ~= (79)) and 1 or 0))) == 0) then
            goto L0591
        end
    -- 056B
    v27 = M.level17_inf_sub_01D5(444, 64, 64, 2, 4, (bp - 7), bp, 1395)
    -- 0573
    v28 = M.level17_inf_sub_01D5(444, 64, 192, 2, 4, (bp - 7), bp, 1405)
    -- 057D
    v29 = M.level17_inf_sub_01D5(476, 64, 64, 2, 4, (bp - 7), bp, 1414)
    -- 0586
    v30 = M.level17_inf_sub_01D5(476, 64, 192, 2, 4, (bp - 7), bp, 1424)
    -- 0590
    -- 0591
    ::L0591::
    return RET
end

-- the function 78: the mask of the trigger 0x0083
function M.level17_inf_f78(bp, sb, ra)
    local v31
    local ctx = {}
    -- 0593
    v31 = M.level17_inf_sub_016D(78, 110, 0, 24, 910, (bp - 7), bp, 1435)
    -- 059B
    return RET
end

-- the function 704: the mask of the trigger 0x0003
function M.level17_inf_f704(bp, sb, ra)
    local v32
    local ctx = {}
    -- 059E
    v32 = M.level17_inf_sub_016D(704, 705, 3, 11, 734, (bp - 7), bp, 1448)
    -- 05A8
    return RET
end

-- the function 728: the mask of the trigger 0x0001
function M.level17_inf_f728(bp, sb, ra)
    local v33
    local ctx = {}
    -- 05AB
    v33 = M.level17_inf_sub_007A((bp - 2), bp, 1453)
    -- 05AD
    return RET
end

-- the function 760: the mask of the trigger 0x4003
function M.level17_inf_f760(bp, sb, ra)
    local v34, v35, v36
    local ctx = {}
    -- 05B0
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L05C1
        end
    -- 05B5
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L05C0
        end
    -- 05BB
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 05C0
    ::L05C0::
    do
        return RET
    end
    -- 05C1
    ::L05C1::
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L05C8
        end
    -- 05C5
    v34 = M.level17_inf_sub_007A((bp - 2), bp, 1479)
    -- 05C7
    do
        return RET
    end
    -- 05C8
    ::L05C8::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16384)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L05E9
        end
    -- 05D7
    v35 = M.level17_inf_sub_0028(1, 0, i16((1) | (2)), 0, (bp - 6), bp, 1503)
    -- 05DF
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v36 = M.level17_inf_sub_01B9(2, 1, 319, 0, (bp - 6), bp, 1512)
    -- 05E8
    -- 05E9
    ::L05E9::
    return RET
end

-- the function 792: the mask of the trigger 0x0043
function M.level17_inf_f792(bp, sb, ra)
    local F = M.frame(1515)
    local p37, p38, v39
    local ctx = {}
    -- 05EB
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0602
        end
    -- 05F1
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(228, 36, 253, 57, ctx))
    p37 = F.l1
    if ((RET) == 0) then
            goto L0601
        end
    -- 05FE
    F.l1 = i16(760)
    p37 = F.l1
    -- 0601
    ::L0601::
    p38 = p37
            goto L0605
    -- 0602
    ::L0602::
    F.l1 = i16(792)
    p38 = F.l1
    -- 0605
    ::L0605::
    if ((p38) == 0) then
            goto L061E
        end
    -- 0608
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0615
        end
    -- 060E
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 0, 1, 0, ctx))
    -- 0615
    ::L0615::
    v39 = M.level17_inf_sub_016D(p38, 760, 2, 12, 124, (bp - 8), bp, 1565)
    -- 061D
    -- 061E
    ::L061E::
    return RET
end

-- the function 705: the mask of the trigger 0x0012
function M.level17_inf_f705(bp, sb, ra)
    local v40
    local ctx = {}
    -- 0621
    v40 = M.level17_inf_sub_01B9(3, 0, 318, 0, (bp - 6), bp, 1576)
    -- 0628
    return RET
end

-- the function 326: the mask of the trigger 0x0040
function M.level17_inf_f326(bp, sb, ra)
    local v41
    local ctx = {}
    -- 062B
    v41 = M.level17_inf_sub_038B((bp - 2), bp, 1581)
    -- 062D
    return RET
end

-- the function 358: the mask of the trigger 0x0400
function M.level17_inf_f358(bp, sb, ra)
    local v42
    local ctx = {}
    -- 062F
    v42 = M.level17_inf_sub_038B((bp - 2), bp, 1585)
    -- 0631
    return RET
end

-- the function 517: the mask of the trigger 0x0040
function M.level17_inf_f517(bp, sb, ra)
    local v43
    local ctx = {}
    -- 0633
    v43 = M.level17_inf_sub_0406((bp - 2), bp, 1589)
    -- 0635
    return RET
end

-- the function 549: the mask of the trigger 0x0400
function M.level17_inf_f549(bp, sb, ra)
    local v44
    local ctx = {}
    -- 0637
    v44 = M.level17_inf_sub_0406((bp - 2), bp, 1593)
    -- 0639
    return RET
end

-- the function 569: the mask of the trigger 0x0040
function M.level17_inf_f569(bp, sb, ra)
    local v45
    local ctx = {}
    -- 063B
    v45 = M.level17_inf_sub_0459((bp - 2), bp, 1597)
    -- 063D
    return RET
end

-- the function 568: the mask of the trigger 0x0400
function M.level17_inf_f568(bp, sb, ra)
    local v46
    local ctx = {}
    -- 063F
    v46 = M.level17_inf_sub_0459((bp - 2), bp, 1601)
    -- 0641
    return RET
end

-- the function 188: the mask of the trigger 0x0040
function M.level17_inf_f188(bp, sb, ra)
    local v47
    local ctx = {}
    -- 0643
    v47 = M.level17_inf_sub_046B((bp - 2), bp, 1605)
    -- 0645
    return RET
end

-- the function 187: the mask of the trigger 0x0400
function M.level17_inf_f187(bp, sb, ra)
    local v48
    local ctx = {}
    -- 0647
    v48 = M.level17_inf_sub_046B((bp - 2), bp, 1609)
    -- 0649
    return RET
end

-- the subroutine at 064A
function M.level17_inf_sub_064A(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 064A
    if ((((((a1) <= (a2)) and 1 or 0))) == 0) then
            goto L0653
        end
    -- 064F
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a3, ctx))
    -- 0653
    ::L0653::
    return RET
end

-- the subroutine at 0654
function M.level17_inf_sub_0654(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0654
    if ((((((a1) <= (a2)) and 1 or 0))) == 0) then
            goto L0663
        end
    -- 0659
    ctx = {}
    RET = i16(olol_runTimScript(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0663
    ::L0663::
    RET = i16(0)
    return RET
end

-- the subroutine at 0667
function M.level17_inf_sub_0667(bp, sb, ra)
    local F = M.frame(1639)
    local c49, c7, p50, p51, v52, v53, v54, v55, v56, v57
    local ctx = {}
    -- 0667
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c7 = ((((RET) ~= (272)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c49 = ((((c7) ~= 0) or ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(240, 2, ctx))
    if ((((((c49) ~= 0) or ((((((RET) ~= (47)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0682
        end
    -- 0680
    do
        return RET
    end
    -- 0682
    ::L0682::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0697
        end
    -- 0688
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    F.l1 = i16(RET)
    p50 = F.l1
    if ((((((F.l1) ~= (263)) and 1 or 0))) == 0) then
            goto L0696
        end
    -- 0694
    F.l1 = i16(0)
    p50 = F.l1
    -- 0696
    ::L0696::
    p51 = p50
            goto L0699
    -- 0697
    ::L0697::
    F.l1 = i16(0)
    p51 = F.l1
    -- 0699
    ::L0699::
    if ((((((p51) ~= (0)) and 1 or 0))) == 0) then
            goto L0703
        end
    -- 069E
    ctx = {}
    RET = i16(olol_getWallType(240, 3, ctx))
    R[7] = i16(i16((RET) + (1)))
    ctx = {}
    RET = i16(olol_setWallType(240, 3, R[7], ctx))
    ctx = {}
    RET = i16(olol_setWallType(240, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(2, 1, 112, 0, 0, i16((i16((16384) | (8))) | (128)), ctx))
    v52 = M.level17_inf_sub_064A(1, R[7], 3, (bp - 6), bp, 1741)
    -- 06CD
    v53 = M.level17_inf_sub_064A(2, R[7], 4, (bp - 6), bp, 1747)
    -- 06D3
    v54 = M.level17_inf_sub_0654(1, R[7], (bp - 5), bp, 1752)
    -- 06D8
    v55 = M.level17_inf_sub_0654(2, R[7], (bp - 5), bp, 1757)
    -- 06DD
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L06FB
        end
    -- 06E7
    v56 = M.level17_inf_sub_00E0(0, 6, 0, 0, (bp - 7), bp, 1773)
    -- 06ED
    ctx = {}
    RET = i16(olol_setWallType(240, 2, 47, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
            goto L0702
    -- 06FB
    ::L06FB::
    ctx = {}
    RET = i16(olol_setWallType(240, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 0702
    ::L0702::
            goto L071A
    -- 0703
    ::L0703::
    ctx = {}
    RET = i16(olol_getWallType(240, 1, ctx))
    if ((((((RET) ~= (47)) and 1 or 0))) == 0) then
            goto L071A
        end
    -- 070D
    ctx = {}
    RET = i16(olol_setWallType(240, 1, 47, ctx))
    v57 = M.level17_inf_sub_00E0(3, 5, 0, 0, (bp - 7), bp, 1817)
    -- 0719
    -- 071A
    ::L071A::
    return RET
end

-- the function 240: the mask of the trigger 0x0041
function M.level17_inf_f240(bp, sb, ra)
    local v58
    local ctx = {}
    -- 071D
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0725
        end
    -- 0722
    v58 = M.level17_inf_sub_0667((bp - 2), bp, 1828)
    -- 0724
    do
        return RET
    end
    -- 0725
    ::L0725::
    ctx = {}
    RET = i16(olol_testGameFlag(325, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0743
        end
    -- 072E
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
    RET = i16(olol_setGlobalVar(0, 0, 272, ctx))
    -- 0743
    ::L0743::
    return RET
end

-- the function 272: the mask of the trigger 0x0412
function M.level17_inf_f272(bp, sb, ra)
    local v59, v60, v61, v62, v63
    local ctx = {}
    -- 0745
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L074E
        end
    -- 074B
    v59 = M.level17_inf_sub_0667((bp - 2), bp, 1869)
    -- 074D
    do
        return RET
    end
    -- 074E
    ::L074E::
    ctx = {}
    RET = i16(olol_testGameFlag(325, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0835
        end
    -- 0757
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0835
        end
    -- 075D
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(325, 1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(287, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 5, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(287, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    v60 = M.level17_inf_sub_0028(6, 0, 1, 0, (bp - 6), bp, 1923)
    -- 0783
    ctx = {}
    RET = i16(olol_initAnimStruct(7, 2, 112, 64, 6, i16((i16((1) | (8))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(8, 1, i16((112) + (48)), 32, 6, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 5, 0, 1, 20, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 1, 5, 12, 1, 2, 10, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 2, 13, 15, 0, 3, 20, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 3, 15, 13, 0, 4, 10, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 4, 12, 6, 0, 5, 10, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 5, 5, 1, 0, 0, 200, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    v61 = M.level17_inf_sub_0130(8, 2, 1, 0, (bp - 6), bp, 2034)
    -- 07F2
    v62 = M.level17_inf_sub_0130(7, 3, 2, 0, (bp - 6), bp, 2041)
    -- 07F9
    ctx = {}
    RET = i16(olol_loadSoundFile(286, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 9, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(286, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_setWallType(240, 2, 47, ctx))
    ctx = {}
    RET = i16(olol_setWallType(240, 3, 0, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(329, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    v63 = M.level17_inf_sub_00E0(0, 4, 0, 0, (bp - 6), bp, 2096)
    -- 0830
    ctx = {}
    RET = i16(olol_playMusicTrack(329, ctx))
    -- 0835
    ::L0835::
    return RET
end

-- the function 133: the mask of the trigger 0x0040
function M.level17_inf_f133(bp, sb, ra)
    local v64
    local ctx = {}
    -- 0837
    v64 = M.level17_inf_sub_013D(506, 25, 267, 0, (bp - 6), bp, 2111)
    -- 083F
    return RET
end

-- the function 356: the mask of the trigger 0x0040
function M.level17_inf_f356(bp, sb, ra)
    local v65
    local ctx = {}
    -- 0842
    v65 = M.level17_inf_sub_013D(507, 25, 218, 0, (bp - 6), bp, 2122)
    -- 084A
    return RET
end

-- the function 282: the mask of the trigger 0x0040
function M.level17_inf_f282(bp, sb, ra)
    local v66
    local ctx = {}
    -- 084D
    v66 = M.level17_inf_sub_013D(508, 25, 225, 0, (bp - 6), bp, 2133)
    -- 0855
    return RET
end

-- the function 679: the mask of the trigger 0x0040
function M.level17_inf_f679(bp, sb, ra)
    local v67
    local ctx = {}
    -- 0858
    v67 = M.level17_inf_sub_013D(509, 25, 217, 0, (bp - 6), bp, 2144)
    -- 0860
    return RET
end

-- the function 631: the mask of the trigger 0x0040
function M.level17_inf_f631(bp, sb, ra)
    local v68
    local ctx = {}
    -- 0863
    v68 = M.level17_inf_sub_013D(510, 25, 216, 0, (bp - 6), bp, 2155)
    -- 086B
    return RET
end

-- the function 372: the mask of the trigger 0x0040
function M.level17_inf_f372(bp, sb, ra)
    local v69
    local ctx = {}
    -- 086E
    v69 = M.level17_inf_sub_013D(511, 25, 216, 0, (bp - 6), bp, 2166)
    -- 0876
    return RET
end

-- the function 228: the mask of the trigger 0x0040
function M.level17_inf_f228(bp, sb, ra)
    local c7, v70
    local ctx = {}
    -- 0879
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c7 = i16((RET) + (3))
    v70 = M.level17_inf_sub_013D(512, 25, 243, c7, (bp - 6), bp, 2184)
    -- 0888
    return RET
end

-- the function 627: the mask of the trigger 0x0040
function M.level17_inf_f627(bp, sb, ra)
    local v71
    local ctx = {}
    -- 088B
    v71 = M.level17_inf_sub_013D(513, 25, 216, 0, (bp - 6), bp, 2195)
    -- 0893
    return RET
end

-- the function 319: the mask of the trigger 0x0040
function M.level17_inf_f319(bp, sb, ra)
    local v72
    local ctx = {}
    -- 0896
    v72 = M.level17_inf_sub_013D(514, 25, 267, 0, (bp - 6), bp, 2206)
    -- 089E
    return RET
end

-- the function 346: the mask of the trigger 0x0040
function M.level17_inf_f346(bp, sb, ra)
    local v73
    local ctx = {}
    -- 08A1
    v73 = M.level17_inf_sub_013D(515, 25, 216, 0, (bp - 6), bp, 2217)
    -- 08A9
    return RET
end

-- the function 745: the mask of the trigger 0x0040
function M.level17_inf_f745(bp, sb, ra)
    local c7, v74
    local ctx = {}
    -- 08AC
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c7 = RET
    v74 = M.level17_inf_sub_013D(516, 25, 243, c7, (bp - 6), bp, 2233)
    -- 08B9
    return RET
end

-- the function 748: the mask of the trigger 0x0040
function M.level17_inf_f748(bp, sb, ra)
    local c7, v75
    local ctx = {}
    -- 08BC
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c7 = RET
    v75 = M.level17_inf_sub_013D(517, 25, 243, c7, (bp - 6), bp, 2249)
    -- 08C9
    return RET
end

-- the function 482: the mask of the trigger 0x0040
function M.level17_inf_f482(bp, sb, ra)
    local c7, v76
    local ctx = {}
    -- 08CC
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c7 = RET
    v76 = M.level17_inf_sub_013D(518, 25, 243, c7, (bp - 6), bp, 2265)
    -- 08D9
    return RET
end

-- the function 615: the mask of the trigger 0x0040
function M.level17_inf_f615(bp, sb, ra)
    local c7, v77
    local ctx = {}
    -- 08DC
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c7 = RET
    v77 = M.level17_inf_sub_013D(532, 25, 243, c7, (bp - 6), bp, 2281)
    -- 08E9
    return RET
end

-- the function 298: the mask of the trigger 0x0040
function M.level17_inf_f298(bp, sb, ra)
    local c7, v78
    local ctx = {}
    -- 08EC
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c7 = i16((RET) + (1))
    v78 = M.level17_inf_sub_013D(533, 25, 243, c7, (bp - 6), bp, 2299)
    -- 08FB
    return RET
end

-- the function 201: the mask of the trigger 0x0040
function M.level17_inf_f201(bp, sb, ra)
    local c7, v79
    local ctx = {}
    -- 08FE
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c7 = i16((RET) + (2))
    v79 = M.level17_inf_sub_013D(534, 25, 243, c7, (bp - 6), bp, 2317)
    -- 090D
    return RET
end

-- the function 256: the mask of the trigger 0x0040
function M.level17_inf_f256(bp, sb, ra)
    local c7, v80
    local ctx = {}
    -- 0910
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c7 = i16((RET) + (3))
    v80 = M.level17_inf_sub_013D(535, 25, 243, c7, (bp - 6), bp, 2335)
    -- 091F
    return RET
end

-- the function 557: the mask of the trigger 0x0040
function M.level17_inf_f557(bp, sb, ra)
    local c7, v81
    local ctx = {}
    -- 0922
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c7 = i16((RET) + (4))
    v81 = M.level17_inf_sub_013D(536, 25, 243, c7, (bp - 6), bp, 2353)
    -- 0931
    return RET
end

-- the function 480: the mask of the trigger 0x0040
function M.level17_inf_f480(bp, sb, ra)
    local c7, v82
    local ctx = {}
    -- 0934
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c7 = i16((RET) + (5))
    v82 = M.level17_inf_sub_013D(537, 25, 243, c7, (bp - 6), bp, 2371)
    -- 0943
    return RET
end

-- the function 260: the mask of the trigger 0x0040
function M.level17_inf_f260(bp, sb, ra)
    local c7, v83
    local ctx = {}
    -- 0946
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c7 = i16((RET) + (6))
    v83 = M.level17_inf_sub_013D(538, 25, 243, c7, (bp - 6), bp, 2389)
    -- 0955
    return RET
end

-- the function 463: the mask of the trigger 0x0200
function M.level17_inf_f463(bp, sb, ra)
    local ctx = {}
    -- 0958
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (9)) and 1 or 0))) == 0) then
            goto L0967
        end
    -- 0961
    ctx = {}
    RET = i16(olol_setWallType(462, 3, 79, ctx))
    -- 0967
    ::L0967::
    return RET
end

-- the function 462: the mask of the trigger 0x0040
function M.level17_inf_f462(bp, sb, ra)
    local v84
    local ctx = {}
    -- 0969
    v84 = M.level17_inf_sub_04CE((bp - 2), bp, 2411)
    -- 096B
    return RET
end

-- the function 587: the mask of the trigger 0x0200
function M.level17_inf_f587(bp, sb, ra)
    local ctx = {}
    -- 096D
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (9)) and 1 or 0))) == 0) then
            goto L097C
        end
    -- 0976
    ctx = {}
    RET = i16(olol_setWallType(586, 1, 79, ctx))
    -- 097C
    ::L097C::
    return RET
end

-- the function 586: the mask of the trigger 0x0040
function M.level17_inf_f586(bp, sb, ra)
    local v85
    local ctx = {}
    -- 097E
    v85 = M.level17_inf_sub_04CE((bp - 2), bp, 2432)
    -- 0980
    return RET
end

-- the function 444: the mask of the trigger 0x0200
function M.level17_inf_f444(bp, sb, ra)
    local ctx = {}
    -- 0982
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (9)) and 1 or 0))) == 0) then
            goto L0991
        end
    -- 098B
    ctx = {}
    RET = i16(olol_setWallType(412, 2, 79, ctx))
    -- 0991
    ::L0991::
    return RET
end

-- the function 412: the mask of the trigger 0x0040
function M.level17_inf_f412(bp, sb, ra)
    local v86
    local ctx = {}
    -- 0993
    v86 = M.level17_inf_sub_04CE((bp - 2), bp, 2453)
    -- 0995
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
    { name = "level17_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level17_inf_sub_0028", kind = "subroutine", index = 40, formals = 4, frame = 3 },
    { name = "level17_inf_sub_007A", kind = "subroutine", index = 122, formals = 0, frame = 3 },
    { name = "level17_inf_sub_008E", kind = "subroutine", index = 142, formals = 3, frame = 3 },
    { name = "level17_inf_sub_00E0", kind = "subroutine", index = 224, formals = 4, frame = 3 },
    { name = "level17_inf_sub_0100", kind = "subroutine", index = 256, formals = 5, frame = 3 },
    { name = "level17_inf_sub_0117", kind = "subroutine", index = 279, formals = 6, frame = 3 },
    { name = "level17_inf_sub_0130", kind = "subroutine", index = 304, formals = 4, frame = 3 },
    { name = "level17_inf_sub_013D", kind = "subroutine", index = 317, formals = 4, frame = 3 },
    { name = "level17_inf_sub_016D", kind = "subroutine", index = 365, formals = 5, frame = 3 },
    { name = "level17_inf_sub_01B9", kind = "subroutine", index = 441, formals = 4, frame = 3 },
    { name = "level17_inf_sub_01D5", kind = "subroutine", index = 469, formals = 5, frame = 3 },
    { name = "level17_inf_sub_01E7", kind = "subroutine", index = 487, formals = 10, frame = 3 },
    { name = "level17_inf_sub_038B", kind = "subroutine", index = 907, formals = 0, frame = 3 },
    { name = "level17_inf_sub_0406", kind = "subroutine", index = 1030, formals = 0, frame = 3 },
    { name = "level17_inf_sub_0459", kind = "subroutine", index = 1113, formals = 0, frame = 3 },
    { name = "level17_inf_sub_046B", kind = "subroutine", index = 1131, formals = 0, frame = 3 },
    { name = "level17_inf_sub_04CE", kind = "subroutine", index = 1230, formals = 0, frame = 3 },
    { name = "level17_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level17_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level17_inf_f78", kind = "function", index = 78, formals = 0, frame = 3 },
    { name = "level17_inf_f704", kind = "function", index = 704, formals = 0, frame = 3 },
    { name = "level17_inf_f728", kind = "function", index = 728, formals = 0, frame = 3 },
    { name = "level17_inf_f760", kind = "function", index = 760, formals = 0, frame = 3 },
    { name = "level17_inf_f792", kind = "function", index = 792, formals = 0, frame = 3 },
    { name = "level17_inf_f705", kind = "function", index = 705, formals = 0, frame = 3 },
    { name = "level17_inf_f326", kind = "function", index = 326, formals = 0, frame = 3 },
    { name = "level17_inf_f358", kind = "function", index = 358, formals = 0, frame = 3 },
    { name = "level17_inf_f517", kind = "function", index = 517, formals = 0, frame = 3 },
    { name = "level17_inf_f549", kind = "function", index = 549, formals = 0, frame = 3 },
    { name = "level17_inf_f569", kind = "function", index = 569, formals = 0, frame = 3 },
    { name = "level17_inf_f568", kind = "function", index = 568, formals = 0, frame = 3 },
    { name = "level17_inf_f188", kind = "function", index = 188, formals = 0, frame = 3 },
    { name = "level17_inf_f187", kind = "function", index = 187, formals = 0, frame = 3 },
    { name = "level17_inf_sub_064A", kind = "subroutine", index = 1610, formals = 3, frame = 3 },
    { name = "level17_inf_sub_0654", kind = "subroutine", index = 1620, formals = 2, frame = 3 },
    { name = "level17_inf_sub_0667", kind = "subroutine", index = 1639, formals = 0, frame = 3 },
    { name = "level17_inf_f240", kind = "function", index = 240, formals = 0, frame = 3 },
    { name = "level17_inf_f272", kind = "function", index = 272, formals = 0, frame = 3 },
    { name = "level17_inf_f133", kind = "function", index = 133, formals = 0, frame = 3 },
    { name = "level17_inf_f356", kind = "function", index = 356, formals = 0, frame = 3 },
    { name = "level17_inf_f282", kind = "function", index = 282, formals = 0, frame = 3 },
    { name = "level17_inf_f679", kind = "function", index = 679, formals = 0, frame = 3 },
    { name = "level17_inf_f631", kind = "function", index = 631, formals = 0, frame = 3 },
    { name = "level17_inf_f372", kind = "function", index = 372, formals = 0, frame = 3 },
    { name = "level17_inf_f228", kind = "function", index = 228, formals = 0, frame = 3 },
    { name = "level17_inf_f627", kind = "function", index = 627, formals = 0, frame = 3 },
    { name = "level17_inf_f319", kind = "function", index = 319, formals = 0, frame = 3 },
    { name = "level17_inf_f346", kind = "function", index = 346, formals = 0, frame = 3 },
    { name = "level17_inf_f745", kind = "function", index = 745, formals = 0, frame = 3 },
    { name = "level17_inf_f748", kind = "function", index = 748, formals = 0, frame = 3 },
    { name = "level17_inf_f482", kind = "function", index = 482, formals = 0, frame = 3 },
    { name = "level17_inf_f615", kind = "function", index = 615, formals = 0, frame = 3 },
    { name = "level17_inf_f298", kind = "function", index = 298, formals = 0, frame = 3 },
    { name = "level17_inf_f201", kind = "function", index = 201, formals = 0, frame = 3 },
    { name = "level17_inf_f256", kind = "function", index = 256, formals = 0, frame = 3 },
    { name = "level17_inf_f557", kind = "function", index = 557, formals = 0, frame = 3 },
    { name = "level17_inf_f480", kind = "function", index = 480, formals = 0, frame = 3 },
    { name = "level17_inf_f260", kind = "function", index = 260, formals = 0, frame = 3 },
    { name = "level17_inf_f463", kind = "function", index = 463, formals = 0, frame = 3 },
    { name = "level17_inf_f462", kind = "function", index = 462, formals = 0, frame = 3 },
    { name = "level17_inf_f587", kind = "function", index = 587, formals = 0, frame = 3 },
    { name = "level17_inf_f586", kind = "function", index = 586, formals = 0, frame = 3 },
    { name = "level17_inf_f444", kind = "function", index = 444, formals = 0, frame = 3 },
    { name = "level17_inf_f412", kind = "function", index = 412, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "PGAS",
    "FORSTMIN.CPS",
    "UNBARIER",
    "UNBAR1",
    "UNBAR2",
    "HAG_S",
    "HAG.CPS",
    "HAG2",
    "HAG1",
    "BARRIER",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [78] = 131,
    [704] = 3,
    [728] = 1,
    [760] = 16387,
    [792] = 67,
    [705] = 18,
    [326] = 64,
    [358] = 1024,
    [517] = 64,
    [549] = 1024,
    [569] = 64,
    [568] = 1024,
    [188] = 64,
    [187] = 1024,
    [240] = 65,
    [272] = 1042,
    [133] = 64,
    [356] = 64,
    [282] = 64,
    [679] = 64,
    [631] = 64,
    [372] = 64,
    [228] = 64,
    [627] = 64,
    [319] = 64,
    [346] = 64,
    [745] = 64,
    [748] = 64,
    [482] = 64,
    [615] = 64,
    [298] = 64,
    [201] = 64,
    [256] = 64,
    [557] = 64,
    [480] = 64,
    [260] = 64,
    [463] = 512,
    [462] = 64,
    [587] = 512,
    [586] = 64,
    [444] = 512,
    [412] = 64,
}

return M
