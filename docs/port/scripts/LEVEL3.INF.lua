-- Lands of Lore: the script LEVEL3.INF (the pack L03.PAK)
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
function M.level3_inf_main(a1, a2, a3, a4, bp, sb, ra)
    local c1
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_testGameFlag(a1, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c1) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L000C
        end
    -- 000B
    do
        return RET
    end
    -- 000C
    ::L000C::
    ctx = {}
    RET = i16(olol_setGameFlag(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((a2) >= (RET)) and 1 or 0))) == 0) then
            goto L001F
        end
    -- 001A
    ctx = {}
    RET = i16(olol_createHandItem(a3, a4, 0, ctx))
    -- 001F
    ::L001F::
    return RET
end

-- the subroutine at 0020
function M.level3_inf_sub_0020(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0020
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    return RET
end

-- the subroutine at 002C
function M.level3_inf_sub_002C(a1, a2, a3, bp, sb, ra)
    local F = M.frame(44)
    local c2, c3
    local ctx = {}
    -- 002C
    ctx = {}
    RET = i16(olol_setSequenceButtons(112, 0, i16((288) - (112)), i16((120) - (0)), a2, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(8, 0, ctx))
    F.l1 = i16(RET)
    c2 = i16((F.l1) | (1))
    c3 = F.l1
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, i16((F.l1) | (1)), ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    if ((a3) == 0) then
            goto L008A
        end
    -- 0062
    ctx = {}
    RET = i16(olol_getLanguage(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0076
        end
    -- 0068
    ctx = {}
    RET = i16(olol_copyRegion(0, 122, i16((112) + (16)), i16((0) + (58)), 32, 48, 2, 0, ctx))
    -- 0076
    ::L0076::
    ctx = {}
    RET = i16(olol_getLanguage(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L008A
        end
    -- 007C
    ctx = {}
    RET = i16(olol_copyRegion(36, 122, i16((112) + (16)), i16((0) + (58)), 32, 48, 2, 0, ctx))
    -- 008A
    ::L008A::
    ctx = {}
    RET = i16(olol_disableControls(a2, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    return RET
end

-- the subroutine at 0091
function M.level3_inf_sub_0091(bp, sb, ra)
    local ctx = {}
    -- 0091
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    return RET
end

-- the subroutine at 0097
function M.level3_inf_sub_0097(bp, sb, ra)
    local ctx = {}
    -- 0097
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    return RET
end

-- the subroutine at 009C
function M.level3_inf_sub_009C(a1, bp, sb, ra)
    local F = M.frame(156)
    local c4, c5, p6
    local ctx = {}
    -- 009C
    ctx = {}
    RET = i16(olol_getGlobalVar(8, 0, ctx))
    p6 = (F.l1 or 0)
    if ((i16((RET) & (1))) == 0) then
            goto L00D0
        end
    -- 00A6
    ctx = {}
    RET = i16(olol_getGlobalVar(8, 0, ctx))
    F.l1 = i16(RET)
    c4 = i16((F.l1) & (-2))
    c5 = F.l1
    ctx = {}
    RET = i16(olol_setGlobalVar(8, 0, i16((F.l1) & (-2)), ctx))
    ctx = {}
    RET = i16(olol_setDefaultButtonState(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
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
    RET = i16(olol_enableControls(ctx))
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L00CF
        end
    -- 00CE
    ctx = {}
    RET = i16(olol_redrawPlayfield(ctx))
    -- 00CF
    ::L00CF::
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    p6 = c5
    -- 00D0
    ::L00D0::
    return RET
end

-- the subroutine at 00D2
function M.level3_inf_sub_00D2(a1, a2, a3, bp, sb, ra)
    local F = M.frame(210)
    local p7
    local ctx = {}
    -- 00D2
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L00E0
        end
    -- 00DA
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 74, -1, -1, ctx))
    -- 00E0
    ::L00E0::
    if ((((((a1) == (4)) and 1 or 0))) == 0) then
            goto L00EB
        end
    -- 00E5
    ctx = {}
    RET = i16(olol_setupDialogueButtons(2, 75, 76, -1, ctx))
    -- 00EB
    ::L00EB::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L00F6
        end
    -- 00F0
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 73, -1, -1, ctx))
    -- 00F6
    ::L00F6::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L00FE
        end
    -- 00FB
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 00FE
    ::L00FE::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0113
        end
    -- 0103
    ::L0103::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0110
        end
    -- 0108
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L010F
        end
    -- 010E
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 010F
    ::L010F::
            goto L0103
    -- 0110
    ::L0110::
    F.l1 = i16(R[7])
    p7 = F.l1
            goto L0125
    -- 0113
    ::L0113::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) and ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L011F
        end
    -- 011C
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 011F
    ::L011F::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p7 = F.l1
    -- 0125
    ::L0125::
    if ((a3) == 0) then
            goto L0129
        end
    -- 0128
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 0129
    ::L0129::
    RET = i16(p7)
    return RET
end

-- the subroutine at 012F
function M.level3_inf_sub_012F(a1, a2, a3, a4, a5, bp, sb, ra)
    local v8
    local ctx = {}
    -- 012F
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L013C
        end
    -- 0137
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 013C
    ::L013C::
    v8 = M.level3_inf_sub_00D2(a1, a2, a3, (bp - 5), bp, 321)
    -- 0141
    RET = i16(v8)
    return RET
end

-- the subroutine at 0146
function M.level3_inf_sub_0146(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(326)
    local c10, v9
    local ctx = {}
    -- 0146
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v9 = M.level3_inf_sub_012F(a3, a1, a4, -1, 0, (bp - 8), bp, 339)
    -- 0153
    F.l1 = i16(v9)
    c10 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c10)
    return RET
end

-- the subroutine at 015F
function M.level3_inf_sub_015F(bp, sb, ra)
    local ctx = {}
    -- 015F
    ctx = {}
    RET = i16(olol_testGameFlag(31, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L017D
        end
    -- 0167
    ctx = {}
    RET = i16(olol_copyRegion(176, 0, 112, 40, 32, 72, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 120, 192, 96, 64, 24, 2, 0, ctx))
    -- 017D
    ::L017D::
    ctx = {}
    RET = i16(olol_testGameFlag(33, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0191
        end
    -- 0185
    ctx = {}
    RET = i16(olol_copyRegion(176, 72, 240, 72, 32, 24, 2, 0, ctx))
    -- 0191
    ::L0191::
    ctx = {}
    RET = i16(olol_testGameFlag(34, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L01A5
        end
    -- 0199
    ctx = {}
    RET = i16(olol_copyRegion(208, 0, 256, 0, 32, 40, 2, 0, ctx))
    -- 01A5
    ::L01A5::
    ctx = {}
    RET = i16(olol_testGameFlag(32, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L01BB
        end
    -- 01AD
    ctx = {}
    RET = i16(olol_copyRegion(208, 40, i16((112) + (131)), 4, 10, 12, 2, 0, ctx))
    -- 01BB
    ::L01BB::
    return RET
end

-- the subroutine at 01BC
function M.level3_inf_sub_01BC(bp, sb, ra)
    local F = M.frame(444)
    local c1, c2, p20, p26, v11, v12, v13, v14, v15, v16, v17, v18, v19, v21, v22, v23, v24, v25
    local ctx = {}
    -- 01BC
    ctx = {}
    RET = i16(olol_loadSoundFile(266, ctx))
    v11 = M.level3_inf_sub_002C(0, 1, 0, (bp - 6), bp, 454)
    -- 01C6
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(266, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(1, 1, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(2, 0, 224, 15, 0, i16((8) | (32)), ctx))
    v12 = M.level3_inf_sub_0091((bp - 3), bp, 480)
    -- 01E0
    ctx = {}
    RET = i16(olol_testGameFlag(27, ctx))
    c1 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(29, ctx))
    c2 = ((((c1) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(192, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L021B
        end
    -- 01F7
    v13 = M.level3_inf_sub_012F(1, 1, 0, 57, 0, (bp - 8), bp, 510)
    -- 01FE
    ctx = {}
    RET = i16(olol_testGameFlag(16, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L021A
        end
    -- 0207
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 1, 58, ctx))
    v14 = M.level3_inf_sub_00D2(1, -1, 1, (bp - 6), bp, 529)
    -- 0211
    v15 = M.level3_inf_sub_012F(1, 1, 0, 59, 0, (bp - 8), bp, 537)
    -- 0219
    -- 021A
    ::L021A::
    p26 = (F.l1 or 0)
            goto L02AE
    -- 021B
    ::L021B::
    v16 = M.level3_inf_sub_012F(1, 1, 0, 62, 0, (bp - 8), bp, 546)
    -- 0222
    ctx = {}
    RET = i16(olol_testGameFlag(29, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0238
        end
    -- 022B
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 1, 84, ctx))
    v17 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 6), bp, 565)
    -- 0235
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    p26 = (F.l1 or 0)
            goto L02AE
    -- 0238
    ::L0238::
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 1, 63, ctx))
    v18 = M.level3_inf_sub_00D2(1, -1, 1, (bp - 6), bp, 578)
    -- 0242
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v19 = M.level3_inf_sub_012F(4, 1, 0, 64, 100, (bp - 8), bp, 587)
    -- 024B
    R[7] = i16(v19)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L02A6
        end
    -- 0253
    F.l1 = i16(100)
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(2, ctx))
    p20 = F.l1
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0261
        end
    -- 025D
    F.l1 = i16(i16((F.l1) * (2)))
    p20 = F.l1
    -- 0261
    ::L0261::
    ctx = {}
    RET = i16(olol_checkMoney(p20, ctx))
    if ((RET) == 0) then
            goto L029D
        end
    -- 0267
    v21 = M.level3_inf_sub_012F(2, 1, 0, 65, 0, (bp - 8), bp, 622)
    -- 026E
    ctx = {}
    RET = i16(olol_giveTakeMoney(i16((-1) * (p20)), ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(257, ctx))
    v22 = M.level3_inf_sub_0097((bp - 3), bp, 640)
    -- 0280
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 3, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(257, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    v23 = M.level3_inf_sub_009C(0, (bp - 4), bp, 661)
    -- 0295
    ctx = {}
    RET = i16(olol_loadNewLevel(2, 328, 0, ctx))
            goto L02A5
    -- 029D
    ::L029D::
    v24 = M.level3_inf_sub_012F(2, 1, 0, 67, 0, (bp - 8), bp, 676)
    -- 02A4
    -- 02A5
    ::L02A5::
    p26 = p20
            goto L02AE
    -- 02A6
    ::L02A6::
    v25 = M.level3_inf_sub_012F(2, 1, 0, 66, 0, (bp - 8), bp, 685)
    -- 02AD
    p26 = (F.l1 or 0)
    -- 02AE
    ::L02AE::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the subroutine at 02B4
function M.level3_inf_sub_02B4(bp, sb, ra)
    local v27
    local ctx = {}
    -- 02B4
    ctx = {}
    RET = i16(olol_loadSoundFile(267, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(4, 0, 74, 77, 5, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(16, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L02FC
        end
    -- 02D8
    ctx = {}
    RET = i16(olol_initAnimStruct(5, 1, 137, 69, 5, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 8, 0, 1, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 1, 8, 9, 5, 0, 60, 1, -1, 0, ctx))
    -- 02FC
    ::L02FC::
    ctx = {}
    RET = i16(olol_initAnimStruct(6, 4, 190, 67, 5, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 0, 1, 9, 5, 1, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 1, 10, 12, 0, 2, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 2, 13, 31, 0, 3, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 3, 11, 11, 0, 4, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 4, 10, 10, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(7, 3, 238, 22, 5, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(8, 2, 225, 71, 5, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 6, 0, 1, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 1, 6, 1, 0, 0, 400, 1, -1, 0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(9, 0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(130, 60, 0, 0, 35, 50, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(1, 1, 1, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    v27 = M.level3_inf_sub_03AA((bp - 2), bp, 927)
    -- 039F
    ctx = {}
    RET = i16(olol_fadePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(267, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 2, 1, ctx))
    return RET
end

-- the subroutine at 03AA
function M.level3_inf_sub_03AA(bp, sb, ra)
    local ctx = {}
    -- 03AA
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(16, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L03C6
        end
    -- 03C2
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    -- 03C6
    ::L03C6::
    return RET
end

-- the subroutine at 03C7
function M.level3_inf_sub_03C7(a1, bp, sb, ra)
    local ctx = {}
    -- 03C7
    if ((i16((1) & (a1))) == 0) then
            goto L03CF
        end
    -- 03CC
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    -- 03CF
    ::L03CF::
    if ((i16((16) & (a1))) == 0) then
            goto L03D7
        end
    -- 03D4
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(3, ctx))
    -- 03D7
    ::L03D7::
    if ((i16((4) & (a1))) == 0) then
            goto L03DF
        end
    -- 03DC
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    -- 03DF
    ::L03DF::
    if ((i16((8) & (a1))) == 0) then
            goto L03E7
        end
    -- 03E4
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(4, ctx))
    -- 03E7
    ::L03E7::
    ctx = {}
    RET = i16(olol_testGameFlag(16, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L03F7
        end
    -- 03EF
    if ((i16((2) & (a1))) == 0) then
            goto L03F7
        end
    -- 03F4
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    -- 03F7
    ::L03F7::
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    return RET
end

-- the subroutine at 03F9
function M.level3_inf_sub_03F9(bp, sb, ra)
    local v28, v29, v30, v31
    local ctx = {}
    -- 03F9
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 744, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(10, 2, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    v28 = M.level3_inf_sub_015F((bp - 2), bp, 1041)
    -- 0411
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_setSpecialSceneButtons(112, 0, i16((288) - (112)), i16((120) - (0)), 1, ctx))
    ctx = {}
    RET = i16(olol_disableControls(1, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(11, 1, 144, 0, 0, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(12, 2, 192, 72, 8, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(13, 3, 176, 80, 0, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(14, 4, 144, 24, 0, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 3, 0, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 2, 1, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(259, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    v29 = M.level3_inf_sub_0091((bp - 2), bp, 1144)
    -- 0478
    ctx = {}
    RET = i16(olol_testGameFlag(27, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L048C
        end
    -- 0480
    v30 = M.level3_inf_sub_0146(0, 15, 3, 1, (bp - 6), bp, 1158)
    -- 0486
    ctx = {}
    RET = i16(olol_setGameFlag(27, 1, ctx))
            goto L0493
    -- 048C
    ::L048C::
    v31 = M.level3_inf_sub_0146(0, 16, 3, 1, (bp - 6), bp, 1170)
    -- 0492
    -- 0493
    ::L0493::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the subroutine at 0498
function M.level3_inf_sub_0498(a1, a2, bp, sb, ra)
    local v32, v33, v34
    local ctx = {}
    -- 0498
    v32 = M.level3_inf_sub_03C7(i16((i16((4) | (8))) | (16)), (bp - 3), bp, 1183)
    -- 049F
    ctx = {}
    RET = i16(olol_copyRegion(160, 10, 160, 10, 130, 100, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(1, a1, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(17, 2, 162, 10, 0, i16((i16((128) | (4))) | (8)), ctx))
    v33 = M.level3_inf_sub_012F(3, 1, 0, a2, 0, (bp - 7), bp, 1222)
    -- 04C6
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(160, 10, 160, 10, 130, 100, 2, 0, ctx))
    v34 = M.level3_inf_sub_03AA((bp - 2), bp, 1244)
    -- 04DC
    return RET
end

-- the subroutine at 04DD
function M.level3_inf_sub_04DD(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local v35, v36, v37
    local ctx = {}
    -- 04DD
    ctx = {}
    RET = i16(olol_getItemPrice(a4, ctx))
    a4 = i16(RET)
    ctx = {}
    RET = i16(olol_testGameFlag(a5, ctx))
    if ((((((((((a5) == (-1)) and 1 or 0))) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0542
        end
    -- 04EE
    ctx = {}
    RET = i16(olol_loadTimScript(2, 18, ctx))
    if ((((((a1) ~= (-1)) and 1 or 0))) == 0) then
            goto L0501
        end
    -- 04F7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(a1, ctx))
    v35 = M.level3_inf_sub_00D2(4, 2, 1, (bp - 5), bp, 1280)
    -- 0500
    -- 0501
    ::L0501::
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playDialogueTalkText(a2, ctx))
    ctx = {}
    RET = i16(olol_queueSpeech(a4, a6, ctx))
    v36 = M.level3_inf_sub_00D2(4, 2, 1, (bp - 5), bp, 1294)
    -- 050E
    R[7] = i16(v36)
    ctx = {}
    RET = i16(olol_releaseTimScript(2, ctx))
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0542
        end
    -- 0519
    ctx = {}
    RET = i16(olol_checkMoney(a4, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0537
        end
    -- 0521
    if ((((((a5) ~= (-1)) and 1 or 0))) == 0) then
            goto L052A
        end
    -- 0526
    ctx = {}
    RET = i16(olol_setGameFlag(a5, 1, ctx))
    -- 052A
    ::L052A::
    ctx = {}
    RET = i16(olol_giveTakeMoney(i16(-(a4)), ctx))
    ctx = {}
    RET = i16(olol_createHandItem(a3, 0, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 0537
    ::L0537::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 80, ctx))
    v37 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 5), bp, 1345)
    -- 0541
    -- 0542
    ::L0542::
    RET = i16(0)
    return RET
end

-- the subroutine at 0546
function M.level3_inf_sub_0546(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(1350)
    local c38, c39, c40, c42, c43, p45, v41, v44
    local ctx = {}
    -- 0546
    ctx = {}
    RET = i16(olol_getItemPara(a3, 4, ctx))
    F.l1 = i16(RET)
    c38 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(a3, 16, ctx))
    F.l2 = i16(RET)
    c39 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(a3, 14, ctx))
    F.l3 = i16(RET)
    if ((i16((c39) & (4))) == 0) then
            goto L0566
        end
    -- 055E
    c40 = F.l3
    v41 = M.level3_inf_sub_0146(a1, a4, 3, 1, (bp - 9), bp, 1380)
    -- 0564
    p45 = c40
            goto L058F
    -- 0566
    ::L0566::
    c40 = F.l3
    ctx = {}
    RET = i16(olol_loadTimScript(2, 18, ctx))
    ctx = {}
    RET = i16(olol_getItemPrice(c40, ctx))
    F.l3 = i16(RET)
    c42 = F.l3
    c43 = F.l3
    ctx = {}
    ctx[1] = F.l3
    RET = i16(olol_playDialogueTalkText(a2, ctx))
    ctx = {}
    RET = i16(olol_queueSpeech(c43, 66, ctx))
    v44 = M.level3_inf_sub_00D2(4, 2, 1, (bp - 8), bp, 1404)
    -- 057C
    R[7] = i16(v44)
    ctx = {}
    RET = i16(olol_releaseTimScript(2, ctx))
    p45 = c43
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L058F
        end
    -- 0587
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(c43, ctx))
    RET = i16(c38)
    do
        return RET
    end
    -- 058F
    ::L058F::
    RET = i16(-1)
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level3_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 0596
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((i16((2) * (60))) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(261, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level3_inf_f1025(bp, sb, ra)
    local ctx = {}
    -- 05A4
    return RET
end

-- the function 526: the mask of the trigger 0x4007
function M.level3_inf_f526(bp, sb, ra)
    local v46, v47, v48
    local ctx = {}
    -- 05A6
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L05B7
        end
    -- 05AB
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05B6
        end
    -- 05B1
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 05B6
    ::L05B6::
    do
        return RET
    end
    -- 05B7
    ::L05B7::
    if ((((((R[0]) == (4)) and 1 or 0))) == 0) then
            goto L05C6
        end
    -- 05BC
    if ((((((R[6]) == (2)) and 1 or 0))) == 0) then
            goto L05C5
        end
    -- 05C1
    v46 = M.level3_inf_sub_009C(1, (bp - 3), bp, 1476)
    -- 05C4
    -- 05C5
    ::L05C5::
    do
        return RET
    end
    -- 05C6
    ::L05C6::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L05D1
        end
    -- 05CC
    v47 = M.level3_inf_sub_009C(1, (bp - 3), bp, 1487)
    -- 05CF
    do
        return RET
    end
    -- 05D1
    ::L05D1::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    v48 = M.level3_inf_sub_002C(19, i16((2) | (1)), 0, (bp - 5), bp, 1501)
    -- 05DD
    return RET
end

-- the function 494: the mask of the trigger 0x0041
function M.level3_inf_f494(bp, sb, ra)
    local v49, v50
    local ctx = {}
    -- 05E0
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0604
        end
    -- 05EA
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(227, 62, 244, 94, ctx))
    if ((RET) == 0) then
            goto L05FE
        end
    -- 05F5
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 494, ctx))
    v49 = M.level3_inf_sub_01BC((bp - 2), bp, 1533)
    -- 05FD
            goto L0603
    -- 05FE
    ::L05FE::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 56, ctx))
    -- 0603
    ::L0603::
    do
        return RET
    end
    -- 0604
    ::L0604::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L060D
        end
    -- 060A
    v50 = M.level3_inf_sub_01BC((bp - 2), bp, 1548)
    -- 060C
            goto L061D
    -- 060D
    ::L060D::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 526, ctx))
    -- 061D
    ::L061D::
    return RET
end

-- the function 462: the mask of the trigger 0x0040
function M.level3_inf_f462(bp, sb, ra)
    local c1, v51, v52, v53, v54, v55, v56, v57, v58, v59
    local ctx = {}
    -- 061F
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L064D
        end
    -- 0630
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 526, ctx))
    v51 = M.level3_inf_sub_0097((bp - 2), bp, 1597)
    -- 063D
    ctx = {}
    RET = i16(olol_loadSoundFile(261, ctx))
    v52 = M.level3_inf_sub_009C(1, (bp - 3), bp, 1604)
    -- 0644
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(261, ctx))
    do
        return RET
    end
    -- 064D
    ::L064D::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(208, 33, 283, 80, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(227, 16, 258, 33, ctx))
    if ((((((c1) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0685
        end
    -- 0666
    ctx = {}
    RET = i16(olol_testGameFlag(193, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L067D
        end
    -- 066F
    v53 = M.level3_inf_sub_012F(1, 1, 0, 60, 0, (bp - 7), bp, 1654)
    -- 0676
    ctx = {}
    RET = i16(olol_setGameFlag(193, 1, ctx))
            goto L0685
    -- 067D
    ::L067D::
    v54 = M.level3_inf_sub_012F(1, 1, 0, 61, 0, (bp - 7), bp, 1668)
    -- 0684
    -- 0685
    ::L0685::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(169, 60, 190, 92, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(229, 81, 281, 91, ctx))
    if ((((((c1) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L06A6
        end
    -- 069E
    v55 = M.level3_inf_sub_012F(1, 1, 0, 71, 0, (bp - 7), bp, 1701)
    -- 06A5
    -- 06A6
    ::L06A6::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(121, 27, 131, 85, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 71, 119, 89, ctx))
    if ((((((c1) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L06C4
        end
    -- 06BC
    v56 = M.level3_inf_sub_012F(1, 1, 0, 70, 0, (bp - 7), bp, 1731)
    -- 06C3
    -- 06C4
    ::L06C4::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 86, 159, 116, ctx))
    if ((RET) == 0) then
            goto L06D9
        end
    -- 06CE
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 72, ctx))
    v57 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 5), bp, 1752)
    -- 06D8
    -- 06D9
    ::L06D9::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(149, 24, 174, 78, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L06EE
        end
    -- 06E6
    v58 = M.level3_inf_sub_012F(1, 1, 0, 69, 0, (bp - 7), bp, 1773)
    -- 06ED
    -- 06EE
    ::L06EE::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(135, 4, 282, 10, ctx))
    if ((RET) == 0) then
            goto L0704
        end
    -- 06F9
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 68, ctx))
    v59 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 5), bp, 1795)
    -- 0703
    -- 0704
    ::L0704::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 688: the mask of the trigger 0x4007
function M.level3_inf_f688(bp, sb, ra)
    local v60, v61, v62
    local ctx = {}
    -- 070A
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L071B
        end
    -- 070F
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L071A
        end
    -- 0715
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 071A
    ::L071A::
    do
        return RET
    end
    -- 071B
    ::L071B::
    if ((((((R[0]) == (4)) and 1 or 0))) == 0) then
            goto L072A
        end
    -- 0720
    if ((((((R[6]) == (3)) and 1 or 0))) == 0) then
            goto L0729
        end
    -- 0725
    v60 = M.level3_inf_sub_009C(1, (bp - 3), bp, 1832)
    -- 0728
    -- 0729
    ::L0729::
    do
        return RET
    end
    -- 072A
    ::L072A::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L0735
        end
    -- 0730
    v61 = M.level3_inf_sub_009C(1, (bp - 3), bp, 1843)
    -- 0733
    do
        return RET
    end
    -- 0735
    ::L0735::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    v62 = M.level3_inf_sub_002C(20, i16((2) | (1)), 1, (bp - 5), bp, 1857)
    -- 0741
    return RET
end

-- the function 689: the mask of the trigger 0x0041
function M.level3_inf_f689(bp, sb, ra)
    local v63, v64
    local ctx = {}
    -- 0744
    ctx = {}
    RET = i16(olol_setGameFlag(192, 1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L076D
        end
    -- 0753
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(184, 50, 194, 66, ctx))
    if ((RET) == 0) then
            goto L0767
        end
    -- 075E
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 689, ctx))
    v63 = M.level3_inf_sub_02B4((bp - 2), bp, 1894)
    -- 0766
            goto L076C
    -- 0767
    ::L0767::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 0, ctx))
    -- 076C
    ::L076C::
    do
        return RET
    end
    -- 076D
    ::L076D::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0776
        end
    -- 0773
    v64 = M.level3_inf_sub_02B4((bp - 2), bp, 1909)
    -- 0775
            goto L0786
    -- 0776
    ::L0776::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 688, ctx))
    -- 0786
    ::L0786::
    return RET
end

-- the function 690: the mask of the trigger 0x0040
function M.level3_inf_f690(bp, sb, ra)
    local F = M.frame(1928)
    local c1, c2, c42, c65, c66, p70, v100, v101, v102, v103, v104, v105, v67, v68, v69, v71, v72, v73, v74, v75, v76, v77, v78, v79, v80, v81, v82, v83, v84, v85, v86, v87, v88, v89, v90, v91, v92, v93, v94, v95, v96, v97, v98, v99
    local ctx = {}
    -- 0788
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(262, 112, 321, 130, ctx))
    c65 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(8, 40, 40, 116, ctx))
    if ((((((c65) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0816
        end
    -- 07A5
    ctx = {}
    RET = i16(olol_loadSoundFile(261, ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 688, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 3, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(204, ctx))
    p70 = (F.l1 or 0)
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L07F2
        end
    -- 07C7
    ctx = {}
    RET = i16(olol_getLanguage(ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (0)) and 1 or 0))) == 0) then
            goto L07D4
        end
    -- 07CF
    c66 = F.l1
    v67 = M.level3_inf_sub_0020(0, 21, (bp - 5), bp, 2003)
    -- 07D3
    -- 07D4
    ::L07D4::
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L07DE
        end
    -- 07D9
    c66 = F.l1
    v68 = M.level3_inf_sub_0020(0, 22, (bp - 5), bp, 2013)
    -- 07DD
    -- 07DE
    ::L07DE::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L07E8
        end
    -- 07E3
    c66 = F.l1
    v69 = M.level3_inf_sub_0020(0, 23, (bp - 5), bp, 2023)
    -- 07E7
    -- 07E8
    ::L07E8::
    c66 = F.l1
    ctx = {}
    RET = i16(olol_setGameFlag(254, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(204, 0, ctx))
    p70 = c66
    -- 07F2
    ::L07F2::
    ctx = {}
    RET = i16(olol_testGameFlag(30, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0810
        end
    -- 07FA
    ctx = {}
    RET = i16(olol_setGameFlag(30, 0, ctx))
    ctx = {}
    RET = i16(olol_addRemoveCharacter(2, ctx))
    v71 = M.level3_inf_sub_0091((bp - 3), bp, 2051)
    -- 0803
    ctx = {}
    ctx[1] = p70
    RET = i16(olol_playCharacterScriptChat(2, 1, 32, ctx))
    v72 = M.level3_inf_sub_00D2(1, -1, 1, (bp - 6), bp, 2061)
    -- 080D
    v73 = M.level3_inf_sub_0097((bp - 3), bp, 2064)
    -- 0810
    ::L0810::
    ctx = {}
    RET = i16(olol_playMusicTrack(261, ctx))
    do
        return RET
    end
    -- 0816
    ::L0816::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(184, 60, 250, 76, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(193, 67, 217, 86, ctx))
    c2 = ((((c1) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(219, 70, 244, 118, ctx))
    if ((((((c2) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0840
        end
    -- 083B
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 29, ctx))
    -- 0840
    ::L0840::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(183, 32, 235, 44, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0852
        end
    -- 084D
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 27, ctx))
    -- 0852
    ::L0852::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(236, 24, 284, 44, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(244, 18, 273, 24, ctx))
    c2 = ((((c1) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 0, 267, 18, ctx))
    if ((((((c2) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L087C
        end
    -- 0877
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 28, ctx))
    -- 087C
    ::L087C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(83, 78, 119, 89, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(75, 89, 125, 106, ctx))
    if ((((((c1) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0896
        end
    -- 0891
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 22, ctx))
    -- 0896
    ::L0896::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(65, 78, 72, 106, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(78, 74, 80, 81, ctx))
    if ((((((c1) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08B0
        end
    -- 08AB
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 21, ctx))
    -- 08B0
    ::L08B0::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(259, 56, 267, 67, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(166, 52, 177, 66, ctx))
    c2 = ((((c1) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(81, 57, 91, 68, ctx))
    if ((((((c2) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08D8
        end
    -- 08D3
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 23, ctx))
    -- 08D8
    ::L08D8::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(260, 98, 276, 113, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L08EA
        end
    -- 08E5
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 31, ctx))
    -- 08EA
    ::L08EA::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(261, 68, 275, 88, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L08FC
        end
    -- 08F7
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 30, ctx))
    -- 08FC
    ::L08FC::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(28, 0, 51, 17, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L090C
        end
    -- 0907
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 20, ctx))
    -- 090C
    ::L090C::
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(136, 68, 161, 112, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L09C6
        end
    -- 091C
    ctx = {}
    RET = i16(olol_testGameFlag(16, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L09C6
        end
    -- 0924
    ctx = {}
    RET = i16(olol_copyRegion(80, 10, 80, 10, 130, 100, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(24, 2, 80, 10, 0, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 25, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(111, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0992
        end
    -- 0946
    ctx = {}
    RET = i16(olol_setGameFlag(111, 1, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 5, ctx))
    v74 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 6), bp, 2388)
    -- 0954
    v75 = M.level3_inf_sub_03C7(i16((i16((1) | (2))) | (8)), (bp - 4), bp, 2396)
    -- 095C
    v76 = M.level3_inf_sub_012F(3, 0, 0, 6, 0, (bp - 8), bp, 2404)
    -- 0964
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 2, 7, ctx))
    v77 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 6), bp, 2416)
    -- 0970
    ctx = {}
    RET = i16(olol_testGameFlag(29, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0989
        end
    -- 0978
    v78 = M.level3_inf_sub_012F(3, 0, 0, 8, 0, (bp - 8), bp, 2431)
    -- 097F
    ctx = {}
    RET = i16(olol_setGameFlag(16, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(30, 1, ctx))
            goto L0991
    -- 0989
    ::L0989::
    v79 = M.level3_inf_sub_012F(3, 0, 0, 9, 0, (bp - 8), bp, 2448)
    -- 0990
    -- 0991
    ::L0991::
            goto L09A2
    -- 0992
    ::L0992::
    v80 = M.level3_inf_sub_03C7(i16((i16((1) | (2))) | (8)), (bp - 4), bp, 2457)
    -- 0999
    v81 = M.level3_inf_sub_012F(3, 0, 0, 77, 0, (bp - 8), bp, 2465)
    -- 09A1
    -- 09A2
    ::L09A2::
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(80, 10, 80, 10, 130, 100, 2, 0, ctx))
    v82 = M.level3_inf_sub_03AA((bp - 3), bp, 2485)
    -- 09B5
    ctx = {}
    RET = i16(olol_testGameFlag(30, ctx))
    if ((RET) == 0) then
            goto L09C6
        end
    -- 09BB
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 130, 60, 35, 50, 2, 0, ctx))
    -- 09C6
    ::L09C6::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(193, 67, 217, 86, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0A48
        end
    -- 09D3
    ctx = {}
    RET = i16(olol_copyRegion(160, 10, 160, 10, 130, 100, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(17, 2, 162, 10, 0, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(111, ctx))
    c42 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(112, ctx))
    if ((((((c42) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0A1F
        end
    -- 09FB
    ctx = {}
    RET = i16(olol_setGameFlag(112, 1, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 2, ctx))
    v83 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 6), bp, 2569)
    -- 0A09
    v84 = M.level3_inf_sub_03C7(i16((i16((4) | (8))) | (16)), (bp - 4), bp, 2577)
    -- 0A11
    ctx = {}
    RET = i16(olol_loadTimScript(1, 26, ctx))
    v85 = M.level3_inf_sub_012F(3, 1, 0, 3, 0, (bp - 8), bp, 2589)
    -- 0A1D
            goto L0A33
    -- 0A1F
    ::L0A1F::
    v86 = M.level3_inf_sub_03C7(i16((i16((4) | (8))) | (16)), (bp - 4), bp, 2598)
    -- 0A26
    ctx = {}
    RET = i16(olol_loadTimScript(1, 27, ctx))
    v87 = M.level3_inf_sub_012F(3, 1, 0, 4, 0, (bp - 8), bp, 2610)
    -- 0A32
    -- 0A33
    ::L0A33::
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(160, 10, 160, 10, 130, 100, 2, 0, ctx))
    v88 = M.level3_inf_sub_03AA((bp - 3), bp, 2632)
    -- 0A48
    ::L0A48::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(286, 49, 320, 110, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B3D
        end
    -- 0A55
    ctx = {}
    RET = i16(olol_playSoundEffect(104, ctx))
    v89 = M.level3_inf_sub_03C7(i16((i16((4) | (8))) | (16)), (bp - 4), bp, 2655)
    -- 0A5F
    ctx = {}
    RET = i16(olol_copyRegion(188, 10, 188, 10, 130, 100, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(28, 2, 188, 10, 0, i16((i16((4) | (8))) | (128)), ctx))
    v90 = M.level3_inf_sub_0020(0, 29, (bp - 5), bp, 2687)
    -- 0A7F
    ctx = {}
    RET = i16(olol_loadTimScript(0, 30, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(114, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B0D
        end
    -- 0A8C
    ctx = {}
    RET = i16(olol_testGameFlag(111, ctx))
    c1 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(113, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0AC2
        end
    -- 0A9B
    v91 = M.level3_inf_sub_012F(3, 0, 0, 10, 0, (bp - 8), bp, 2722)
    -- 0AA2
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 5, ctx))
    v92 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 6), bp, 2733)
    -- 0AAD
    v93 = M.level3_inf_sub_012F(3, 0, 0, 11, 0, (bp - 8), bp, 2741)
    -- 0AB5
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 12, ctx))
    v94 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 6), bp, 2752)
    -- 0AC0
            goto L0ACD
    -- 0AC2
    ::L0AC2::
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 13, ctx))
    v95 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 6), bp, 2764)
    -- 0ACC
    -- 0ACD
    ::L0ACD::
    ctx = {}
    RET = i16(olol_testGameFlag(254, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0AE4
        end
    -- 0AD6
    v96 = M.level3_inf_sub_012F(3, 0, 0, 14, 0, (bp - 8), bp, 2781)
    -- 0ADD
    ctx = {}
    RET = i16(olol_setGameFlag(204, 1, ctx))
            goto L0B08
    -- 0AE4
    ::L0AE4::
    ctx = {}
    RET = i16(olol_testGameFlag(111, ctx))
    c1 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(113, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0B00
        end
    -- 0AF3
    v97 = M.level3_inf_sub_012F(3, 0, 0, 16, 0, (bp - 8), bp, 2810)
    -- 0AFA
    ctx = {}
    RET = i16(olol_setGameFlag(113, 1, ctx))
            goto L0B08
    -- 0B00
    ::L0B00::
    v98 = M.level3_inf_sub_012F(3, 0, 0, 15, 0, (bp - 8), bp, 2823)
    -- 0B07
    -- 0B08
    ::L0B08::
    ctx = {}
    RET = i16(olol_setGameFlag(114, 1, ctx))
            goto L0B28
    -- 0B0D
    ::L0B0D::
    v99 = M.level3_inf_sub_012F(3, 0, 0, 17, 0, (bp - 8), bp, 2836)
    -- 0B14
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 2, 18, ctx))
    v100 = M.level3_inf_sub_00D2(2, -1, 1, (bp - 6), bp, 2847)
    -- 0B1F
    v101 = M.level3_inf_sub_012F(3, 0, 0, 19, 0, (bp - 8), bp, 2855)
    -- 0B27
    -- 0B28
    ::L0B28::
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(188, 10, 188, 10, 130, 100, 2, 0, ctx))
    v102 = M.level3_inf_sub_03AA((bp - 3), bp, 2877)
    -- 0B3D
    ::L0B3D::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(141, 55, 164, 71, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B4F
        end
    -- 0B4A
    v103 = M.level3_inf_sub_0498(31, 25, (bp - 5), bp, 2894)
    -- 0B4E
    -- 0B4F
    ::L0B4F::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(219, 70, 244, 118, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B61
        end
    -- 0B5C
    v104 = M.level3_inf_sub_0498(32, 26, (bp - 5), bp, 2912)
    -- 0B60
    -- 0B61
    ::L0B61::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(96, 35, 131, 59, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(98, 59, 112, 64, ctx))
    if ((((((c1) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0B7C
        end
    -- 0B77
    v105 = M.level3_inf_sub_0498(33, 24, (bp - 5), bp, 2939)
    -- 0B7B
    -- 0B7C
    ::L0B7C::
    ctx = {}
    RET = i16(olol_initAnimStruct(8, 2, 225, 71, 5, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 6, 0, 1, 0, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 1, 6, 1, 0, 0, 400, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    return RET
end

-- the function 804: the mask of the trigger 0x4007
function M.level3_inf_f804(bp, sb, ra)
    local v106, v107, v108
    local ctx = {}
    -- 0BAC
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0BBD
        end
    -- 0BB1
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0BBC
        end
    -- 0BB7
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0BBC
    ::L0BBC::
    do
        return RET
    end
    -- 0BBD
    ::L0BBD::
    if ((((((R[0]) == (4)) and 1 or 0))) == 0) then
            goto L0BDD
        end
    -- 0BC2
    ctx = {}
    RET = i16(olol_testGameFlag(7, ctx))
    if ((((((((((R[6]) == (2)) and 1 or 0))) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0BDC
        end
    -- 0BCC
    ctx = {}
    RET = i16(olol_loadSoundFile(261, ctx))
    v106 = M.level3_inf_sub_009C(1, (bp - 3), bp, 3027)
    -- 0BD3
    ctx = {}
    RET = i16(olol_playMusicTrack(261, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(7, 0, ctx))
    -- 0BDC
    ::L0BDC::
    do
        return RET
    end
    -- 0BDD
    ::L0BDD::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0BFA
        end
    -- 0BE3
    ctx = {}
    RET = i16(olol_testGameFlag(7, ctx))
    if ((RET) == 0) then
            goto L0BF9
        end
    -- 0BE9
    ctx = {}
    RET = i16(olol_loadSoundFile(261, ctx))
    v107 = M.level3_inf_sub_009C(1, (bp - 3), bp, 3056)
    -- 0BF0
    ctx = {}
    RET = i16(olol_playMusicTrack(261, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(7, 0, ctx))
    -- 0BF9
    ::L0BF9::
    do
        return RET
    end
    -- 0BFA
    ::L0BFA::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(260, ctx))
    v108 = M.level3_inf_sub_002C(34, i16((2) | (1)), 0, (bp - 5), bp, 3082)
    -- 0C0A
    ctx = {}
    RET = i16(olol_playMusicTrack(260, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(7, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(37, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0C31
        end
    -- 0C1A
    ctx = {}
    RET = i16(olol_testGameFlag(16, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0C28
        end
    -- 0C22
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(2, 0, 53, ctx))
            goto L0C2D
    -- 0C28
    ::L0C28::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 54, ctx))
    -- 0C2D
    ::L0C2D::
    ctx = {}
    RET = i16(olol_setGameFlag(37, 1, ctx))
    -- 0C31
    ::L0C31::
    return RET
end

-- the function 772: the mask of the trigger 0x0041
function M.level3_inf_f772(bp, sb, ra)
    local v109
    local ctx = {}
    -- 0C33
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(174, 45, 184, 55, ctx))
    if ((((((((((R[0]) == (1)) and 1 or 0))) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0C7A
        end
    -- 0C47
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0C69
        end
    -- 0C4D
    ::L0C4D::
    ctx = {}
    RET = i16(olol_characterSays(-2, -1, -1, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L0C59
        end
    -- 0C57
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0C4D
    -- 0C59
    ::L0C59::
    v109 = M.level3_inf_sub_009C(0, (bp - 3), bp, 3164)
    -- 0C5C
    ctx = {}
    RET = i16(olol_setGameFlag(7, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(4, 167, 0, ctx))
    do
        return RET
    end
    -- 0C69
    ::L0C69::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 804, ctx))
    do
        return RET
    end
    -- 0C7A
    ::L0C7A::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(188, 81, 216, 91, ctx))
    if ((RET) == 0) then
            goto L0C8A
        end
    -- 0C85
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 55, ctx))
    -- 0C8A
    ::L0C8A::
    return RET
end

-- the function 712: the mask of the trigger 0x4007
function M.level3_inf_f712(bp, sb, ra)
    local v110, v111, v112
    local ctx = {}
    -- 0C8C
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0C9D
        end
    -- 0C91
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0C9C
        end
    -- 0C97
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0C9C
    ::L0C9C::
    do
        return RET
    end
    -- 0C9D
    ::L0C9D::
    if ((((((R[0]) == (4)) and 1 or 0))) == 0) then
            goto L0CB5
        end
    -- 0CA2
    ctx = {}
    RET = i16(olol_testGameFlag(7, ctx))
    if ((((((((((R[6]) == (0)) and 1 or 0))) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0CB4
        end
    -- 0CAC
    v110 = M.level3_inf_sub_009C(1, (bp - 3), bp, 3247)
    -- 0CAF
    ctx = {}
    RET = i16(olol_setGameFlag(7, 0, ctx))
    -- 0CB4
    ::L0CB4::
    do
        return RET
    end
    -- 0CB5
    ::L0CB5::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (2)) and 1 or 0))) == 0) then
            goto L0CCA
        end
    -- 0CBB
    ctx = {}
    RET = i16(olol_testGameFlag(7, ctx))
    if ((RET) == 0) then
            goto L0CC9
        end
    -- 0CC1
    v111 = M.level3_inf_sub_009C(1, (bp - 3), bp, 3268)
    -- 0CC4
    ctx = {}
    RET = i16(olol_setGameFlag(7, 0, ctx))
    -- 0CC9
    ::L0CC9::
    do
        return RET
    end
    -- 0CCA
    ::L0CCA::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    v112 = M.level3_inf_sub_002C(35, i16((2) | (1)), 0, (bp - 5), bp, 3286)
    -- 0CD6
    ctx = {}
    RET = i16(olol_setGameFlag(7, 1, ctx))
    return RET
end

-- the function 744: the mask of the trigger 0x0041
function M.level3_inf_f744(bp, sb, ra)
    local c1, c115, c2, v113, v114, v116
    local ctx = {}
    -- 0CDD
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0D76
        end
    -- 0CE2
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(182, 54, 192, 74, ctx))
    if ((RET) == 0) then
            goto L0CF9
        end
    -- 0CED
    ctx = {}
    RET = i16(olol_playSoundEffect(108, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 712, ctx))
    v113 = M.level3_inf_sub_03F9((bp - 2), bp, 3320)
    -- 0CF8
    do
        return RET
    end
    -- 0CF9
    ::L0CF9::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(197, 56, 225, 85, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(197, 85, 216, 96, ctx))
    if ((((((c1) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0D17
        end
    -- 0D0E
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 712, ctx))
    v114 = M.level3_inf_sub_03F9((bp - 2), bp, 3350)
    -- 0D16
    do
        return RET
    end
    -- 0D17
    ::L0D17::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(121, 68, 134, 90, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(137, 66, 153, 81, ctx))
    c2 = ((((c1) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(162, 65, 168, 86, ctx))
    c115 = ((((c2) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(172, 84, 182, 96, ctx))
    if ((((((c115) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0D45
        end
    -- 0D3F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 35, ctx))
    do
        return RET
    end
    -- 0D45
    ::L0D45::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(239, 59, 270, 89, ctx))
    if ((RET) == 0) then
            goto L0D56
        end
    -- 0D50
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 34, ctx))
    do
        return RET
    end
    -- 0D56
    ::L0D56::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(185, 86, 195, 96, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 90, 143, 106, ctx))
    if ((((((c1) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0D70
        end
    -- 0D6A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 36, ctx))
    do
        return RET
    end
    -- 0D70
    ::L0D70::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 33, ctx))
    do
        return RET
    end
    -- 0D76
    ::L0D76::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0D84
        end
    -- 0D81
    v116 = M.level3_inf_sub_03F9((bp - 2), bp, 3459)
    -- 0D83
            goto L0D94
    -- 0D84
    ::L0D84::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 712, ctx))
    -- 0D94
    ::L0D94::
    return RET
end

-- the function 776: the mask of the trigger 0x0040
function M.level3_inf_f776(bp, sb, ra)
    local F = M.frame(3478)
    local c1, c10, c115, c123, c2, c66, v117, v118, v119, v120, v121, v122, v124, v125, v126, v127, v128, v129, v130, v131, v132, v133, v134, v135, v136, v137, v138, v139, v140
    local ctx = {}
    -- 0D96
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0DC7
        end
    -- 0DA8
    v117 = M.level3_inf_sub_0146(0, 36, 3, 1, (bp - 7), bp, 3502)
    -- 0DAE
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 712, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    v118 = M.level3_inf_sub_0097((bp - 3), bp, 3517)
    -- 0DBD
    v119 = M.level3_inf_sub_009C(1, (bp - 4), bp, 3520)
    -- 0DC0
    ctx = {}
    RET = i16(olol_playMusicTrack(261, ctx))
    do
        return RET
    end
    -- 0DC7
    ::L0DC7::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0E4C
        end
    -- 0DCD
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (35)) and 1 or 0))) == 0) then
            goto L0DE2
        end
    -- 0DD8
    c66 = F.l1
    v120 = M.level3_inf_sub_0546(0, 51, R[7], 37, (bp - 7), bp, 3550)
    -- 0DDE
    F.l1 = i16(v120)
            goto L0E09
    -- 0DE2
    ::L0DE2::
    if ((((((((((((((F.l1) == (216)) and 1 or 0))) ~= 0) or ((((((F.l1) == (129)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l1) == (131)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0DFC
        end
    -- 0DF2
    c66 = F.l1
    v121 = M.level3_inf_sub_0546(0, 50, R[7], 37, (bp - 7), bp, 3576)
    -- 0DF8
    F.l1 = i16(v121)
            goto L0E09
    -- 0DFC
    ::L0DFC::
    c66 = F.l1
    v122 = M.level3_inf_sub_0146(0, 37, 3, 1, (bp - 7), bp, 3586)
    -- 0E02
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0E09
    ::L0E09::
    c123 = ((((F.l1) == (216)) and 1 or 0))
    c10 = F.l1
    ctx = {}
    RET = i16(olol_testGameFlag(32, ctx))
    if ((((((c123) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0E18
        end
    -- 0E14
    ctx = {}
    RET = i16(olol_setGameFlag(32, 0, ctx))
    -- 0E18
    ::L0E18::
    ctx = {}
    RET = i16(olol_testGameFlag(33, ctx))
    if ((((((((((c10) == (129)) and 1 or 0))) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0E27
        end
    -- 0E23
    ctx = {}
    RET = i16(olol_setGameFlag(33, 0, ctx))
    -- 0E27
    ::L0E27::
    ctx = {}
    RET = i16(olol_testGameFlag(34, ctx))
    if ((((((((((c10) == (131)) and 1 or 0))) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0E36
        end
    -- 0E32
    ctx = {}
    RET = i16(olol_setGameFlag(34, 0, ctx))
    -- 0E36
    ::L0E36::
    ctx = {}
    RET = i16(olol_testGameFlag(31, ctx))
    if ((((((((((c10) == (35)) and 1 or 0))) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0E44
        end
    -- 0E40
    ctx = {}
    RET = i16(olol_setGameFlag(31, 0, ctx))
    -- 0E44
    ::L0E44::
    v124 = M.level3_inf_sub_015F((bp - 3), bp, 3654)
    -- 0E46
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0E4C
    ::L0E4C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(160, 27, 174, 39, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(143, 41, 152, 52, ctx))
    c2 = ((((c1) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(152, 37, 160, 61, ctx))
    c115 = ((((c2) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(160, 39, 189, 71, ctx))
    if ((((((c115) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0E8A
        end
    -- 0E7D
    v125 = M.level3_inf_sub_0146(0, 38, 3, 1, (bp - 7), bp, 3715)
    -- 0E83
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0E8A
    ::L0E8A::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(243, 4, 253, 16, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0EA9
        end
    -- 0E97
    v126 = M.level3_inf_sub_04DD(-1, 40, 216, 20, 32, 66, (bp - 9), bp, 3744)
    -- 0EA0
    v127 = M.level3_inf_sub_015F((bp - 3), bp, 3747)
    -- 0EA3
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0EA9
    ::L0EA9::
    ctx = {}
    RET = i16(olol_testGameFlag(31, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F00
        end
    -- 0EB1
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(119, 83, 134, 107, ctx))
    c1 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(128, 43, 140, 86, ctx))
    if ((((((c1) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0EE6
        end
    -- 0EC9
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 1, 41, ctx))
    v128 = M.level3_inf_sub_00D2(1, -1, 1, (bp - 6), bp, 3796)
    -- 0ED4
    v129 = M.level3_inf_sub_04DD(-1, 42, 35, 100, 31, 66, (bp - 9), bp, 3805)
    -- 0EDD
    v130 = M.level3_inf_sub_015F((bp - 3), bp, 3808)
    -- 0EE0
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0EE6
    ::L0EE6::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(199, 99, 256, 118, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0F00
        end
    -- 0EF3
    v131 = M.level3_inf_sub_0146(0, 39, 3, 1, (bp - 7), bp, 3833)
    -- 0EF9
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0F00
    ::L0F00::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(257, 6, 284, 34, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0F1F
        end
    -- 0F0D
    v132 = M.level3_inf_sub_04DD(-1, 43, 131, 10, 34, 66, (bp - 9), bp, 3862)
    -- 0F16
    v133 = M.level3_inf_sub_015F((bp - 3), bp, 3865)
    -- 0F19
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0F1F
    ::L0F1F::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(242, 72, 272, 92, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0F3E
        end
    -- 0F2C
    v134 = M.level3_inf_sub_04DD(-1, 44, 129, 10, 33, 66, (bp - 9), bp, 3893)
    -- 0F35
    v135 = M.level3_inf_sub_015F((bp - 3), bp, 3896)
    -- 0F38
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0F3E
    ::L0F3E::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(153, 79, 167, 98, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0F58
        end
    -- 0F4B
    v136 = M.level3_inf_sub_0146(0, 40, 3, 1, (bp - 7), bp, 3921)
    -- 0F51
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0F58
    ::L0F58::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(199, 73, 224, 94, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0F72
        end
    -- 0F65
    v137 = M.level3_inf_sub_0146(0, 41, 3, 1, (bp - 7), bp, 3947)
    -- 0F6B
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0F72
    ::L0F72::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 40, 263, 56, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0F8C
        end
    -- 0F7F
    v138 = M.level3_inf_sub_0146(0, 42, 3, 1, (bp - 7), bp, 3973)
    -- 0F85
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0F8C
    ::L0F8C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(206, 53, 225, 73, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0FB2
        end
    -- 0F99
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(0, 1, 48, ctx))
    v139 = M.level3_inf_sub_00D2(1, -1, 1, (bp - 6), bp, 4004)
    -- 0FA4
    v140 = M.level3_inf_sub_0146(0, 43, 3, 1, (bp - 7), bp, 4011)
    -- 0FAB
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0FB2
    ::L0FB2::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 771: the mask of the trigger 0x0040
function M.level3_inf_f771(bp, sb, ra)
    local v141
    local ctx = {}
    -- 0FB9
    v141 = M.level3_inf_main(475, 25, 218, 0, (bp - 6), bp, 4033)
    -- 0FC1
    return RET
end

-- the function 648: the mask of the trigger 0x0040
function M.level3_inf_f648(bp, sb, ra)
    local v142
    local ctx = {}
    -- 0FC4
    v142 = M.level3_inf_main(476, 25, 217, 0, (bp - 6), bp, 4044)
    -- 0FCC
    return RET
end

-- the function 586: the mask of the trigger 0x0040
function M.level3_inf_f586(bp, sb, ra)
    local c1, v143
    local ctx = {}
    -- 0FCF
    ctx = {}
    RET = i16(olol_rollDice(1, 7, ctx))
    c1 = i16((RET) + (1))
    v143 = M.level3_inf_main(477, 25, 243, c1, (bp - 6), bp, 4062)
    -- 0FDE
    return RET
end

-- the function 642: the mask of the trigger 0x0040
function M.level3_inf_f642(bp, sb, ra)
    local v144
    local ctx = {}
    -- 0FE1
    v144 = M.level3_inf_main(478, 25, 218, 0, (bp - 6), bp, 4073)
    -- 0FE9
    return RET
end

-- the function 718: the mask of the trigger 0x0040
function M.level3_inf_f718(bp, sb, ra)
    local v145
    local ctx = {}
    -- 0FEC
    v145 = M.level3_inf_main(479, 25, 29, 0, (bp - 6), bp, 4083)
    -- 0FF3
    return RET
end

-- the function 520: the mask of the trigger 0x0040
function M.level3_inf_f520(bp, sb, ra)
    local v146
    local ctx = {}
    -- 0FF6
    v146 = M.level3_inf_main(480, 25, 217, 0, (bp - 6), bp, 4094)
    -- 0FFE
    return RET
end

-- the function 513: the mask of the trigger 0x0040
function M.level3_inf_f513(bp, sb, ra)
    local v147
    local ctx = {}
    -- 1001
    v147 = M.level3_inf_main(481, 25, 243, 3, (bp - 6), bp, 4105)
    -- 1009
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
    { name = "level3_inf_main", kind = "main", index = -1, formals = 4, frame = 3 },
    { name = "level3_inf_sub_0020", kind = "subroutine", index = 32, formals = 2, frame = 3 },
    { name = "level3_inf_sub_002C", kind = "subroutine", index = 44, formals = 3, frame = 3 },
    { name = "level3_inf_sub_0091", kind = "subroutine", index = 145, formals = 0, frame = 3 },
    { name = "level3_inf_sub_0097", kind = "subroutine", index = 151, formals = 0, frame = 3 },
    { name = "level3_inf_sub_009C", kind = "subroutine", index = 156, formals = 1, frame = 3 },
    { name = "level3_inf_sub_00D2", kind = "subroutine", index = 210, formals = 3, frame = 3 },
    { name = "level3_inf_sub_012F", kind = "subroutine", index = 303, formals = 5, frame = 3 },
    { name = "level3_inf_sub_0146", kind = "subroutine", index = 326, formals = 4, frame = 3 },
    { name = "level3_inf_sub_015F", kind = "subroutine", index = 351, formals = 0, frame = 3 },
    { name = "level3_inf_sub_01BC", kind = "subroutine", index = 444, formals = 0, frame = 3 },
    { name = "level3_inf_sub_02B4", kind = "subroutine", index = 692, formals = 0, frame = 3 },
    { name = "level3_inf_sub_03AA", kind = "subroutine", index = 938, formals = 0, frame = 3 },
    { name = "level3_inf_sub_03C7", kind = "subroutine", index = 967, formals = 1, frame = 3 },
    { name = "level3_inf_sub_03F9", kind = "subroutine", index = 1017, formals = 0, frame = 3 },
    { name = "level3_inf_sub_0498", kind = "subroutine", index = 1176, formals = 2, frame = 3 },
    { name = "level3_inf_sub_04DD", kind = "subroutine", index = 1245, formals = 6, frame = 3 },
    { name = "level3_inf_sub_0546", kind = "subroutine", index = 1350, formals = 4, frame = 3 },
    { name = "level3_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level3_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level3_inf_f526", kind = "function", index = 526, formals = 0, frame = 3 },
    { name = "level3_inf_f494", kind = "function", index = 494, formals = 0, frame = 3 },
    { name = "level3_inf_f462", kind = "function", index = 462, formals = 0, frame = 3 },
    { name = "level3_inf_f688", kind = "function", index = 688, formals = 0, frame = 3 },
    { name = "level3_inf_f689", kind = "function", index = 689, formals = 0, frame = 3 },
    { name = "level3_inf_f690", kind = "function", index = 690, formals = 0, frame = 3 },
    { name = "level3_inf_f804", kind = "function", index = 804, formals = 0, frame = 3 },
    { name = "level3_inf_f772", kind = "function", index = 772, formals = 0, frame = 3 },
    { name = "level3_inf_f712", kind = "function", index = 712, formals = 0, frame = 3 },
    { name = "level3_inf_f744", kind = "function", index = 744, formals = 0, frame = 3 },
    { name = "level3_inf_f776", kind = "function", index = 776, formals = 0, frame = 3 },
    { name = "level3_inf_f771", kind = "function", index = 771, formals = 0, frame = 3 },
    { name = "level3_inf_f648", kind = "function", index = 648, formals = 0, frame = 3 },
    { name = "level3_inf_f586", kind = "function", index = 586, formals = 0, frame = 3 },
    { name = "level3_inf_f642", kind = "function", index = 642, formals = 0, frame = 3 },
    { name = "level3_inf_f718", kind = "function", index = 718, formals = 0, frame = 3 },
    { name = "level3_inf_f520", kind = "function", index = 520, formals = 0, frame = 3 },
    { name = "level3_inf_f513", kind = "function", index = 513, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "PETRICIA.CPS",
    "THOMGOG3",
    "PETRICA1",
    "BOAT",
    "FIREPLCE",
    "TIMOTHYS",
    "TYRUS_S",
    "CHANDELR",
    "PATRON",
    "TAVERN.CPS",
    "BUCK.CPS",
    "BUCK1",
    "BUCK2",
    "BUCK3",
    "BUCK4",
    "BUCK01",
    "BUCK13",
    "TYRUS_L",
    "BUCKBUY",
    "MARINA1.CPS",
    "GREYEAGL.CPS",
    "COMPASSE",
    "COMPASSF",
    "COMPASSG",
    "TIMOTHYL",
    "INN1",
    "TYRUS1",
    "TYRUS2",
    "PHILIP",
    "INN3",
    "INN4",
    "TYRUS3",
    "TYRUS4",
    "TYRUS5",
    "ROLRECK.CPS",
    "BUCKHUT.CPS",
    "BUCK12",
    "BUCK15",
    "BUCK02",
    "BUCK16",
    "BUCK06",
    "BUCK07",
    "BUCK08",
    "BUCK09",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [526] = 16391,
    [494] = 65,
    [462] = 64,
    [688] = 16391,
    [689] = 65,
    [690] = 64,
    [804] = 16391,
    [772] = 65,
    [712] = 16391,
    [744] = 65,
    [776] = 64,
    [771] = 64,
    [648] = 64,
    [586] = 64,
    [642] = 64,
    [718] = 64,
    [520] = 64,
    [513] = 64,
}

return M
