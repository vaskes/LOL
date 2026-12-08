-- Lands of Lore: the script LEVEL26.INF (the pack L26.PAK)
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
function M.level26_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 128, 0, 4, ctx))
    return RET
end

-- the subroutine at 001A
function M.level26_inf_sub_001A(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 001A
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a4, 1, 0, a3, 0, ctx))
    if ((((((a2) == (1)) and 1 or 0))) == 0) then
            goto L003B
        end
    -- 0037
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 003B
    ::L003B::
    if ((((((a2) == (2)) and 1 or 0))) == 0) then
            goto L0044
        end
    -- 0040
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    -- 0044
    ::L0044::
    return RET
end

-- the subroutine at 0045
function M.level26_inf_sub_0045(bp, sb, ra)
    local ctx = {}
    -- 0045
    ctx = {}
    RET = i16(olol_loadSoundFile(306, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_delay(30, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(306, ctx))
    return RET
end

-- the subroutine at 0057
function M.level26_inf_sub_0057(a1, a2, a3, bp, sb, ra)
    local F = M.frame(87)
    local p1
    local ctx = {}
    -- 0057
    R[7] = i16(0)
    if ((((((a1) == (4)) and 1 or 0))) == 0) then
            goto L0065
        end
    -- 005F
    ctx = {}
    RET = i16(olol_setupDialogueButtons(3, 35, 34, 36, ctx))
    -- 0065
    ::L0065::
    if ((((((a1) == (5)) and 1 or 0))) == 0) then
            goto L0070
        end
    -- 006A
    ctx = {}
    RET = i16(olol_setupDialogueButtons(2, 35, 36, -1, ctx))
    -- 0070
    ::L0070::
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L007B
        end
    -- 0075
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 26, -1, -1, ctx))
    -- 007B
    ::L007B::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0086
        end
    -- 0080
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 27, -1, -1, ctx))
    -- 0086
    ::L0086::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L008E
        end
    -- 008B
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 008E
    ::L008E::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L00A3
        end
    -- 0093
    ::L0093::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L00A0
        end
    -- 0098
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L009F
        end
    -- 009E
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 009F
    ::L009F::
            goto L0093
    -- 00A0
    ::L00A0::
    F.l1 = i16(R[7])
    p1 = F.l1
            goto L00B5
    -- 00A3
    ::L00A3::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00AF
        end
    -- 00AC
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 00AF
    ::L00AF::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p1 = F.l1
    -- 00B5
    ::L00B5::
    if ((a3) == 0) then
            goto L00B9
        end
    -- 00B8
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 00B9
    ::L00B9::
    RET = i16(p1)
    return RET
end

-- the subroutine at 00BF
function M.level26_inf_sub_00BF(a1, a2, a3, a4, a5, bp, sb, ra)
    local v2
    local ctx = {}
    -- 00BF
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L00CD
        end
    -- 00C7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 00CD
    ::L00CD::
    v2 = M.level26_inf_sub_0057(a1, a2, a3, (bp - 5), bp, 210)
    -- 00D2
    RET = i16(v2)
    return RET
end

-- the subroutine at 00D7
function M.level26_inf_sub_00D7(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(215)
    local c4, v3
    local ctx = {}
    -- 00D7
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v3 = M.level26_inf_sub_00BF(a4, a1, a5, a3, a6, (bp - 8), bp, 228)
    -- 00E4
    F.l1 = i16(v3)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c4)
    return RET
end

-- the subroutine at 00F0
function M.level26_inf_sub_00F0(a1, a2, a3, a4, bp, sb, ra)
    local v5
    local ctx = {}
    -- 00F0
    v5 = M.level26_inf_sub_00D7(0, a1, a2, a3, 1, a4, (bp - 8), bp, 248)
    -- 00F8
    RET = i16(v5)
    return RET
end

-- the subroutine at 00FD
function M.level26_inf_sub_00FD(a1, a2, a3, a4, bp, sb, ra)
    local v6
    local ctx = {}
    -- 00FD
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L010C
        end
    -- 0102
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 010C
    ::L010C::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v6 = M.level26_inf_sub_0057(a3, -1, 1, (bp - 5), bp, 280)
    -- 0118
    RET = i16(v6)
    return RET
end

-- the subroutine at 011D
function M.level26_inf_sub_011D(a1, a2, bp, sb, ra)
    local c7
    local ctx = {}
    -- 011D
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c7 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c7) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0145
        end
    -- 012D
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L0141
        end
    -- 0136
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 28, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 0141
    ::L0141::
    RET = i16(1)
    do
        return RET
    end
    -- 0145
    ::L0145::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (28)) and 1 or 0))) == 0) then
            goto L0159
        end
    -- 014E
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 27, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 0159
    ::L0159::
    RET = i16(0)
    return RET
end

-- the subroutine at 015D
function M.level26_inf_sub_015D(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(349)
    local c7, c8
    local ctx = {}
    -- 015D
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(a3, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(a3, a4, ctx))
    -- 0165
    ::L0165::
    ctx = {}
    RET = i16(olol_getAnimationLastPart(a3, ctx))
    if ((((((RET) == (-1)) and 1 or 0))) == 0) then
            goto L016F
        end
    -- 016D
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0165
    -- 016F
    ::L016F::
    ctx = {}
    RET = i16(olol_getCharacterStat(a1, 6, 0, ctx))
    c7 = RET
    ctx = {}
    RET = i16(olol_getCharacterStat(a1, 5, 0, ctx))
    F.l1 = i16(i16((c7) - (RET)))
    c8 = F.l1
    ctx = {}
    RET = i16(olol_removeCharacterEffects(a1, 4, 4, ctx))
    ctx = {}
    RET = i16(olol_healCharacter(a1, c8, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_increaseSkill(a1, a2, ctx))
    ctx = {}
    RET = i16(olol_delay(i16((3) * (60)), ctx))
    return RET
end

-- the subroutine at 0193
function M.level26_inf_sub_0193(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 0193
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L01A5
        end
    -- 0199
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a2, 26, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 01A5
    ::L01A5::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L01AB
        end
    -- 01AA
    do
        return RET
    end
    -- 01AB
    ::L01AB::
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
    RET = i16(olol_setGlobalVar(0, 0, a2, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_setPaletteBrightness(R[7], 1, ctx))
    return RET
end

-- the subroutine at 01D0
function M.level26_inf_sub_01D0(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(464)
    local c9
    local ctx = {}
    -- 01D0
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L01E2
        end
    -- 01D9
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 25, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 01E2
    ::L01E2::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L01FE
        end
    -- 01F2
    c9 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 24, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 01FE
    ::L01FE::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L020A
        end
    -- 0203
    c9 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L0210
    -- 020A
    ::L020A::
    c9 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 0210
    ::L0210::
    if ((((((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) and ((((((a4) ~= (-2)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((((((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (13)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0237
        end
    -- 022D
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 23, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0237
    ::L0237::
    if ((((((c9) == (245)) and 1 or 0))) == 0) then
            goto L0267
        end
    -- 023D
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L024F
        end
    -- 0242
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 024F
    ::L024F::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L0266
        end
    -- 0258
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c9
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
    -- 0266
    ::L0266::
            goto L0268
    -- 0267
    ::L0267::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 0268
    ::L0268::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L027F
        end
    -- 026D
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L0277
        end
    -- 0272
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L027F
    -- 0277
    ::L0277::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 027F
    ::L027F::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c9) == (a1)) and 1 or 0))) == 0) then
            goto L028C
        end
    -- 0287
    RET = i16(2)
    do
        return RET
    end
    -- 028C
    ::L028C::
    RET = i16(1)
    return RET
end

-- the subroutine at 0292
function M.level26_inf_sub_0292(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(658)
    local c10, c11, c7
    local ctx = {}
    -- 0292
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L029F
        end
    -- 029B
    RET = i16(0)
    do
        return RET
    end
    -- 029F
    ::L029F::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c10 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L03BC
        end
    -- 02AB
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c10) == (32)) and 1 or 0))) ~= 0) or ((((((c10) == (35)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0373
        end
    -- 02BD
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L0309
        end
    -- 02C3
    if ((a4) == 0) then
            goto L02FC
        end
    -- 02C6
    c11 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L02E8
        end
    -- 02CF
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c10) == (32)) and 1 or 0))) == 0) then
            goto L02DD
        end
    -- 02D7
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
            goto L02E2
    -- 02DD
    ::L02DD::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 02E2
    ::L02E2::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L02F7
    -- 02E8
    ::L02E8::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c11
    ctx[5] = c10
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 02F7
    ::L02F7::
    RET = i16(0)
    do
        return RET
    end
    -- 02FC
    ::L02FC::
    c11 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0309
    ::L0309::
    if ((((((((((F.l2) == (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L032F
        end
    -- 0312
    c11 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c10) == (32)) and 1 or 0))) == 0) then
            goto L0321
        end
    -- 031B
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
            goto L0326
    -- 0321
    ::L0321::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 0326
    ::L0326::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 032F
    ::L032F::
    c11 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L0343
        end
    -- 0339
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0343
    ::L0343::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c10) == (32)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L035E
        end
    -- 0353
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0364
    -- 035E
    ::L035E::
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    -- 0364
    ::L0364::
    if ((((((0) < (c11)) and 1 or 0))) == 0) then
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
    c11 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c10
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
    c11 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L03A3
        end
    -- 038D
    if ((((((c10) == (33)) and 1 or 0))) == 0) then
            goto L0399
        end
    -- 0392
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L039F
    -- 0399
    ::L0399::
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 039F
    ::L039F::
    RET = i16(0)
    do
        return RET
    end
    -- 03A3
    ::L03A3::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L03B0
        end
    -- 03AA
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L03B7
    -- 03B0
    ::L03B0::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 03B7
    ::L03B7::
    RET = i16(R[7])
    do
        return RET
    end
    -- 03BC
    ::L03BC::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0434
        end
    -- 03C2
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0434
        end
    -- 03CB
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L040A
        end
    -- 03D8
    if ((((((c10) == (32)) and 1 or 0))) == 0) then
            goto L03FB
        end
    -- 03DD
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L03F1
        end
    -- 03E2
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L03FA
    -- 03F1
    ::L03F1::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 35, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 03FA
    ::L03FA::
            goto L0409
    -- 03FB
    ::L03FB::
    if ((((((c10) == (33)) and 1 or 0))) == 0) then
            goto L0409
        end
    -- 0400
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0409
    ::L0409::
            goto L0416
    -- 040A
    ::L040A::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 0416
    ::L0416::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c7 = ((((RET) ~= (32)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0431
        end
    -- 0427
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L0434
    -- 0431
    ::L0431::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 0434
    ::L0434::
    RET = i16(0)
    return RET
end

-- the subroutine at 043A
function M.level26_inf_sub_043A(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(1082)
    local c11, c7, c9
    local ctx = {}
    -- 043A
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L0447
        end
    -- 0443
    RET = i16(0)
    do
        return RET
    end
    -- 0447
    ::L0447::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0563
        end
    -- 0452
    c9 = F.l1
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c9) == (47)) and 1 or 0))) ~= 0) or ((((((c9) == (50)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L051A
        end
    -- 0464
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L04B0
        end
    -- 046A
    if ((a4) == 0) then
            goto L04A3
        end
    -- 046D
    c11 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L048F
        end
    -- 0476
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c9) == (47)) and 1 or 0))) == 0) then
            goto L0484
        end
    -- 047E
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 48, ctx))
            goto L0489
    -- 0484
    ::L0484::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 49, ctx))
    -- 0489
    ::L0489::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L049E
    -- 048F
    ::L048F::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c11
    ctx[5] = c9
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 049E
    ::L049E::
    RET = i16(0)
    do
        return RET
    end
    -- 04A3
    ::L04A3::
    c11 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 04B0
    ::L04B0::
    if ((((((((((F.l2) == (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04D6
        end
    -- 04B9
    c11 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c9) == (47)) and 1 or 0))) == 0) then
            goto L04C8
        end
    -- 04C2
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 48, ctx))
            goto L04CD
    -- 04C8
    ::L04C8::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 49, ctx))
    -- 04CD
    ::L04CD::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 04D6
    ::L04D6::
    c11 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L04EA
        end
    -- 04E0
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 04EA
    ::L04EA::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c9) == (47)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0505
        end
    -- 04FA
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(0, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L050B
    -- 0505
    ::L0505::
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(0, 0, 16512, ctx))
    -- 050B
    ::L050B::
    if ((((((0) < (c11)) and 1 or 0))) == 0) then
            goto L0515
        end
    -- 0510
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0515
    ::L0515::
    RET = i16(0)
    do
        return RET
    end
    -- 051A
    ::L051A::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0529
        end
    -- 051F
    c11 = F.l2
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
    -- 0529
    ::L0529::
    c11 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L054A
        end
    -- 0534
    if ((((((c9) == (48)) and 1 or 0))) == 0) then
            goto L0540
        end
    -- 0539
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(0, 0, 16514, ctx))
            goto L0546
    -- 0540
    ::L0540::
    ctx = {}
    ctx[1] = c11
    RET = i16(olol_playCharacterScriptChat(0, 0, 16515, ctx))
    -- 0546
    ::L0546::
    RET = i16(0)
    do
        return RET
    end
    -- 054A
    ::L054A::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L0557
        end
    -- 0551
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L055E
    -- 0557
    ::L0557::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 055E
    ::L055E::
    RET = i16(R[7])
    do
        return RET
    end
    -- 0563
    ::L0563::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L05CF
        end
    -- 0569
    c9 = F.l1
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05CF
        end
    -- 0572
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L05A5
        end
    -- 057F
    if ((((((c9) == (47)) and 1 or 0))) == 0) then
            goto L059A
        end
    -- 0584
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L0594
        end
    -- 0589
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 49, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0599
    -- 0594
    ::L0594::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 50, ctx))
    -- 0599
    ::L0599::
            goto L05A4
    -- 059A
    ::L059A::
    if ((((((c9) == (48)) and 1 or 0))) == 0) then
            goto L05A4
        end
    -- 059F
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 49, ctx))
    -- 05A4
    ::L05A4::
            goto L05B1
    -- 05A5
    ::L05A5::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 05B1
    ::L05B1::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c7 = ((((RET) ~= (47)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L05CC
        end
    -- 05C2
    ctx = {}
    RET = i16(olol_playSoundEffect(131, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L05CF
    -- 05CC
    ::L05CC::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 05CF
    ::L05CF::
    c9 = F.l1
    RET = i16(0)
    return RET
end

-- the subroutine at 05D5
function M.level26_inf_sub_05D5(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local ctx = {}
    -- 05D5
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L05E4
        end
    -- 05DB
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 05E4
    ::L05E4::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0603
        end
    -- 05EE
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
            goto L061C
    -- 0603
    ::L0603::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0617
        end
    -- 0608
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a6, ctx))
            goto L061C
    -- 0617
    ::L0617::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 061C
    ::L061C::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level26_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 061E
    ctx = {}
    RET = i16(olol_testGameFlag(46, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L062D
        end
    -- 0626
    ctx = {}
    RET = i16(olol_pitDrop(1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(46, 0, ctx))
    -- 062D
    ::L062D::
    ctx = {}
    RET = i16(olol_setMusicTrack(306, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((120) * (60)), ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level26_inf_f1025(bp, sb, ra)
    local c12, c13, c14, c15
    local ctx = {}
    -- 0639
    ctx = {}
    RET = i16(olol_getWallType(0, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    ctx[1] = 1
    RET = i16(olol_countSpecificMonsters(ctx))
    if ((((((((((5) > (R[7])) and 1 or 0))) ~= 0) and ((((((22) > (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L069D
        end
    -- 064C
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c12 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(984, 64, 192, 0, 1, i16((RET) - (1)), 7, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c13 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(984, 192, 64, 0, 1, i16((RET) - (1)), 7, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c14 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(82, 64, 192, 3, 1, i16((RET) - (1)), 7, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c15 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(82, 192, 64, 3, 1, i16((RET) - (1)), 7, ctx))
    ctx = {}
    RET = i16(olol_setWallType(0, 0, i16((R[7]) + (1)), ctx))
    -- 069D
    ::L069D::
    return RET
end

-- the function 254: the mask of the trigger 0x0083
function M.level26_inf_f254(bp, sb, ra)
    local v16
    local ctx = {}
    -- 069F
    v16 = M.level26_inf_sub_05D5(254, 253, 1, 24, 395, 0, (bp - 8), bp, 1706)
    -- 06AA
    return RET
end

-- the function 252: the mask of the trigger 0x0040
function M.level26_inf_f252(bp, sb, ra)
    local ctx = {}
    -- 06AD
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(252, -1, 0, ctx))
    return RET
end

-- the function 251: the mask of the trigger 0x0002
function M.level26_inf_f251(bp, sb, ra)
    local ctx = {}
    -- 06B8
    ctx = {}
    RET = i16(olol_getWallType(252, 1, ctx))
    if ((((((RET) ~= (29)) and 1 or 0))) == 0) then
            goto L06D1
        end
    -- 06C2
    ctx = {}
    RET = i16(olol_setWallType(252, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(252, 1, 40, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 06D1
    ::L06D1::
    return RET
end

-- the function 334: the mask of the trigger 0x0040
function M.level26_inf_f334(bp, sb, ra)
    local c18, v17
    local ctx = {}
    -- 06D3
    v17 = M.level26_inf_sub_0292(334, 1, -1, 1, 0, 1, 2, 5, 32, -1, (bp - 12), bp, 1760)
    -- 06E0
    R[7] = i16(v17)
    ctx = {}
    RET = i16(olol_getWallType(32, 2, ctx))
    c18 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(409, ctx))
    if ((((((c18) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L06F9
        end
    -- 06F4
    ctx = {}
    RET = i16(olol_setGameFlag(409, 1, ctx))
    -- 06F9
    ::L06F9::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0703
        end
    -- 06FE
    ctx = {}
    RET = i16(olol_createHandItem(126, 0, 0, ctx))
    -- 0703
    ::L0703::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L070B
        end
    -- 0708
    ctx = {}
    RET = i16(olol_giveTakeMoney(50, ctx))
    -- 070B
    ::L070B::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0716
        end
    -- 0710
    ctx = {}
    RET = i16(olol_createHandItem(158, 0, 0, ctx))
    -- 0716
    ::L0716::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0721
        end
    -- 071B
    ctx = {}
    RET = i16(olol_createHandItem(215, 0, 0, ctx))
    -- 0721
    ::L0721::
    if ((((((R[7]) == (5)) and 1 or 0))) == 0) then
            goto L072C
        end
    -- 0726
    ctx = {}
    RET = i16(olol_createHandItem(215, 0, 0, ctx))
    -- 072C
    ::L072C::
    return RET
end

-- the function 335: the mask of the trigger 0x0400
function M.level26_inf_f335(bp, sb, ra)
    local c7, v19
    local ctx = {}
    -- 072E
    v19 = M.level26_inf_sub_0292(334, 1, -1, 1, 0, 1, 2, 5, 32, -1, (bp - 12), bp, 1851)
    -- 073B
    ctx = {}
    RET = i16(olol_getWallType(32, 2, ctx))
    c7 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(409, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0752
        end
    -- 074D
    ctx = {}
    RET = i16(olol_setGameFlag(409, 1, ctx))
    -- 0752
    ::L0752::
    return RET
end

-- the function 786: the mask of the trigger 0x0040
function M.level26_inf_f786(bp, sb, ra)
    local ctx = {}
    -- 0754
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(817, -1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(850, 0, 31, 1, ctx))
    return RET
end

-- the function 850: the mask of the trigger 0x0080
function M.level26_inf_f850(bp, sb, ra)
    local ctx = {}
    -- 0767
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(850, 820, 28, 0, 0, 1, ctx))
    return RET
end

-- the function 812: the mask of the trigger 0x0040
function M.level26_inf_f812(bp, sb, ra)
    local ctx = {}
    -- 0776
    ctx = {}
    RET = i16(olol_updateBlockAnimations(814, 3, 31, 1, ctx))
    return RET
end

-- the function 933: the mask of the trigger 0x0040
function M.level26_inf_f933(bp, sb, ra)
    local ctx = {}
    -- 077F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 33, ctx))
    return RET
end

-- the function 131: the mask of the trigger 0x0040
function M.level26_inf_f131(bp, sb, ra)
    local ctx = {}
    -- 0786
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 33, ctx))
    return RET
end

-- the function 109: the mask of the trigger 0x0040
function M.level26_inf_f109(bp, sb, ra)
    local v20
    local ctx = {}
    -- 078D
    v20 = M.level26_inf_sub_0292(109, 2, -1, 1, 20, 1, 1, 4, 64, -1, (bp - 12), bp, 1945)
    -- 0799
    R[7] = i16(v20)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L07A7
        end
    -- 07A1
    ctx = {}
    RET = i16(olol_createHandItem(278, 0, 0, ctx))
    -- 07A7
    ::L07A7::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L07B2
        end
    -- 07AC
    ctx = {}
    RET = i16(olol_createHandItem(271, 0, 0, ctx))
    -- 07B2
    ::L07B2::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L07BD
        end
    -- 07B7
    ctx = {}
    RET = i16(olol_createHandItem(269, 0, 0, ctx))
    -- 07BD
    ::L07BD::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L07C8
        end
    -- 07C2
    ctx = {}
    RET = i16(olol_createHandItem(269, 0, 0, ctx))
    -- 07C8
    ::L07C8::
    return RET
end

-- the function 141: the mask of the trigger 0x0400
function M.level26_inf_f141(bp, sb, ra)
    local v21
    local ctx = {}
    -- 07CA
    v21 = M.level26_inf_sub_0292(109, 2, -1, 1, 20, 1, 1, 0, 64, -1, (bp - 12), bp, 2006)
    -- 07D6
    return RET
end

-- the function 526: the mask of the trigger 0x0040
function M.level26_inf_f526(bp, sb, ra)
    local c18, v22
    local ctx = {}
    -- 07D9
    v22 = M.level26_inf_sub_0292(526, 3, -1, 1, -50, 1, 4, 2, 96, -1, (bp - 12), bp, 2022)
    -- 07E6
    R[7] = i16(v22)
    ctx = {}
    RET = i16(olol_getWallType(96, 2, ctx))
    c18 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(410, ctx))
    if ((((((c18) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L07FF
        end
    -- 07FA
    ctx = {}
    RET = i16(olol_setGameFlag(410, 1, ctx))
    -- 07FF
    ::L07FF::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L080A
        end
    -- 0804
    ctx = {}
    RET = i16(olol_createHandItem(216, 0, 0, ctx))
    -- 080A
    ::L080A::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0815
        end
    -- 080F
    ctx = {}
    RET = i16(olol_createHandItem(221, 0, 0, ctx))
    -- 0815
    ::L0815::
    return RET
end

-- the function 525: the mask of the trigger 0x0400
function M.level26_inf_f525(bp, sb, ra)
    local c7, v23
    local ctx = {}
    -- 0817
    v23 = M.level26_inf_sub_0292(526, 3, -1, 1, -50, 1, 4, 2, 96, -1, (bp - 12), bp, 2084)
    -- 0824
    ctx = {}
    RET = i16(olol_getWallType(96, 2, ctx))
    c7 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(410, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L083B
        end
    -- 0836
    ctx = {}
    RET = i16(olol_setGameFlag(410, 1, ctx))
    -- 083B
    ::L083B::
    return RET
end

-- the function 591: the mask of the trigger 0x0040
function M.level26_inf_f591(bp, sb, ra)
    local ctx = {}
    -- 083D
    ctx = {}
    RET = i16(olol_playSoundEffect(29, ctx))
    return RET
end

-- the function 592: the mask of the trigger 0x0002
function M.level26_inf_f592(bp, sb, ra)
    local ctx = {}
    -- 0842
    ctx = {}
    RET = i16(olol_getWallType(623, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0855
        end
    -- 084C
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(623, -1, 1, ctx))
    -- 0855
    ::L0855::
    return RET
end

-- the function 625: the mask of the trigger 0x0040
function M.level26_inf_f625(bp, sb, ra)
    local c24, c7
    local ctx = {}
    -- 0857
    ctx = {}
    RET = i16(olol_getWallType(623, 0, ctx))
    c7 = ((((RET) ~= (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(592, 0, ctx))
    c24 = ((((c7) ~= 0) and ((((((RET) == (17)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(591, 0, ctx))
    if ((((((c24) ~= 0) and ((((((RET) == (39)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L087C
        end
    -- 0873
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(623, -1, 0, ctx))
    -- 087C
    ::L087C::
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(592, 0, ctx))
    return RET
end

-- the function 656: the mask of the trigger 0x0040
function M.level26_inf_f656(bp, sb, ra)
    local c18, v25
    local ctx = {}
    -- 0883
    v25 = M.level26_inf_sub_043A(656, 0, -1, 1, -60, 1, 10, 2, 128, -1, (bp - 12), bp, 2193)
    -- 0891
    R[7] = i16(v25)
    ctx = {}
    RET = i16(olol_getWallType(128, 2, ctx))
    c18 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(411, ctx))
    if ((((((c18) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08AB
        end
    -- 08A6
    ctx = {}
    RET = i16(olol_setGameFlag(411, 1, ctx))
    -- 08AB
    ::L08AB::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L08B5
        end
    -- 08B0
    ctx = {}
    RET = i16(olol_createHandItem(34, 0, 0, ctx))
    -- 08B5
    ::L08B5::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L08C0
        end
    -- 08BA
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    -- 08C0
    ::L08C0::
    return RET
end

-- the function 624: the mask of the trigger 0x0400
function M.level26_inf_f624(bp, sb, ra)
    local c7, v26
    local ctx = {}
    -- 08C2
    v26 = M.level26_inf_sub_043A(656, 0, -1, 1, -60, 1, 10, 2, 128, -1, (bp - 12), bp, 2256)
    -- 08D0
    ctx = {}
    RET = i16(olol_getWallType(128, 2, ctx))
    c7 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(411, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08E8
        end
    -- 08E3
    ctx = {}
    RET = i16(olol_setGameFlag(411, 1, ctx))
    -- 08E8
    ::L08E8::
    return RET
end

-- the function 622: the mask of the trigger 0x018A
function M.level26_inf_f622(bp, sb, ra)
    local v27
    local ctx = {}
    -- 08EA
    v27 = M.level26_inf_sub_011D(622, 0, (bp - 4), bp, 2287)
    -- 08EF
    if ((((((v27) ~= (2)) and 1 or 0))) == 0) then
            goto L08F6
        end
    -- 08F5
    do
        return RET
    end
    -- 08F6
    ::L08F6::
    ctx = {}
    RET = i16(olol_getWallType(623, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0906
        end
    -- 0900
    ctx = {}
    RET = i16(olol_setWallType(623, -1, 0, ctx))
    -- 0906
    ::L0906::
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0923
        end
    -- 0910
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 615, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 616, 128, 128, 8, 1, -1, -1, ctx))
    -- 0923
    ::L0923::
    return RET
end

-- the function 619: the mask of the trigger 0x018A
function M.level26_inf_f619(bp, sb, ra)
    local v28
    local ctx = {}
    -- 0925
    v28 = M.level26_inf_sub_011D(619, 0, (bp - 4), bp, 2346)
    -- 092A
    if ((((((v28) ~= (2)) and 1 or 0))) == 0) then
            goto L0931
        end
    -- 0930
    do
        return RET
    end
    -- 0931
    ::L0931::
    ctx = {}
    RET = i16(olol_makeItem(9, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L094E
        end
    -- 093B
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 615, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 616, 128, 128, 8, 1, -1, -1, ctx))
    -- 094E
    ::L094E::
    return RET
end

-- the function 615: the mask of the trigger 0x0040
function M.level26_inf_f615(bp, sb, ra)
    local ctx = {}
    -- 0950
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 33, ctx))
    return RET
end

-- the function 658: the mask of the trigger 0x0040
function M.level26_inf_f658(bp, sb, ra)
    local c18, v29, v30
    local ctx = {}
    -- 0957
    v29 = M.level26_inf_sub_043A(658, 0, -1, 1, -65, 0, 0, 2, 160, -1, (bp - 12), bp, 2405)
    -- 0965
    R[7] = i16(v29)
    ctx = {}
    RET = i16(olol_getWallType(160, 2, ctx))
    c18 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(412, ctx))
    if ((((((c18) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0986
        end
    -- 097A
    ctx = {}
    RET = i16(olol_setGameFlag(412, 1, ctx))
    v30 = M.level26_inf_sub_0193(658, 503, (bp - 4), bp, 2437)
    -- 0985
    -- 0986
    ::L0986::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0990
        end
    -- 098B
    ctx = {}
    RET = i16(olol_createHandItem(42, 0, 0, ctx))
    -- 0990
    ::L0990::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L099B
        end
    -- 0995
    ctx = {}
    RET = i16(olol_createHandItem(142, 0, 0, ctx))
    -- 099B
    ::L099B::
    return RET
end

-- the function 626: the mask of the trigger 0x0400
function M.level26_inf_f626(bp, sb, ra)
    local c7, v31, v32
    local ctx = {}
    -- 099D
    v31 = M.level26_inf_sub_043A(658, 0, -1, 1, -65, 0, 0, 2, 160, -1, (bp - 12), bp, 2475)
    -- 09AB
    ctx = {}
    RET = i16(olol_getWallType(160, 2, ctx))
    c7 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(412, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L09CA
        end
    -- 09BE
    ctx = {}
    RET = i16(olol_setGameFlag(412, 1, ctx))
    v32 = M.level26_inf_sub_0193(626, 503, (bp - 4), bp, 2505)
    -- 09C9
    -- 09CA
    ::L09CA::
    return RET
end

-- the function 566: the mask of the trigger 0x0040
function M.level26_inf_f566(bp, sb, ra)
    local v33, v34
    local ctx = {}
    -- 09CC
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (180)) and 1 or 0))) == 0) then
            goto L09E7
        end
    -- 09DB
    v33 = M.level26_inf_sub_01D0(180, 533, 0, -2, 0, 0, (bp - 8), bp, 2533)
    -- 09E5
            goto L09F2
    -- 09E7
    ::L09E7::
    v34 = M.level26_inf_sub_01D0(181, 533, 0, -2, 0, 0, (bp - 8), bp, 2545)
    -- 09F1
    -- 09F2
    ::L09F2::
    return RET
end

-- the function 469: the mask of the trigger 0x0083
function M.level26_inf_f469(bp, sb, ra)
    local v35
    local ctx = {}
    -- 09F4
    v35 = M.level26_inf_sub_05D5(469, 501, 0, 27, 437, 0, (bp - 8), bp, 2559)
    -- 09FF
    return RET
end

-- the function 599: the mask of the trigger 0x0040
function M.level26_inf_f599(bp, sb, ra)
    local v36
    local ctx = {}
    -- 0A02
    v36 = M.level26_inf_sub_01D0(178, 568, 0, -2, 1, -50, (bp - 8), bp, 2572)
    -- 0A0C
    return RET
end

-- the function 696: the mask of the trigger 0x0040
function M.level26_inf_f696(bp, sb, ra)
    local v37
    local ctx = {}
    -- 0A0F
    v37 = M.level26_inf_sub_01D0(171, 663, 0, -2, 1, -50, (bp - 8), bp, 2585)
    -- 0A19
    return RET
end

-- the function 691: the mask of the trigger 0x0040
function M.level26_inf_f691(bp, sb, ra)
    local v38
    local ctx = {}
    -- 0A1C
    v38 = M.level26_inf_sub_01D0(171, 723, 1, -2, 1, -40, (bp - 8), bp, 2598)
    -- 0A26
    return RET
end

-- the function 754: the mask of the trigger 0x0083
function M.level26_inf_f754(bp, sb, ra)
    local v39
    local ctx = {}
    -- 0A29
    v39 = M.level26_inf_sub_0193(754, 565, (bp - 4), bp, 2607)
    -- 0A2F
    return RET
end

-- the function 134: the mask of the trigger 0x0002
function M.level26_inf_f134(bp, sb, ra)
    local ctx = {}
    -- 0A32
    ctx = {}
    RET = i16(olol_makeItem(11, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L0A4F
        end
    -- 0A3C
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 132, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 132, 128, 128, 8, 1, -1, -1, ctx))
    -- 0A4F
    ::L0A4F::
    return RET
end

-- the function 867: the mask of the trigger 0x0040
function M.level26_inf_f867(bp, sb, ra)
    local v40
    local ctx = {}
    -- 0A51
    v40 = M.level26_inf_sub_01D0(179, 866, 2, -2, 0, 0, (bp - 8), bp, 2651)
    -- 0A5B
    return RET
end

-- the function 479: the mask of the trigger 0x0040
function M.level26_inf_f479(bp, sb, ra)
    local v41
    local ctx = {}
    -- 0A5E
    v41 = M.level26_inf_sub_01D0(183, 446, 0, -2, 0, 0, (bp - 8), bp, 2664)
    -- 0A68
    return RET
end

-- the function 896: the mask of the trigger 0x0040
function M.level26_inf_f896(bp, sb, ra)
    local c18, v42
    local ctx = {}
    -- 0A6B
    v42 = M.level26_inf_sub_043A(896, 1, -1, 1, -65, 0, 0, 2, 192, -1, (bp - 12), bp, 2681)
    -- 0A79
    R[7] = i16(v42)
    ctx = {}
    RET = i16(olol_getWallType(192, 2, ctx))
    c18 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(413, ctx))
    if ((((((c18) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0A93
        end
    -- 0A8E
    ctx = {}
    RET = i16(olol_setGameFlag(413, 1, ctx))
    -- 0A93
    ::L0A93::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0A9E
        end
    -- 0A98
    ctx = {}
    RET = i16(olol_createHandItem(150, 0, 0, ctx))
    -- 0A9E
    ::L0A9E::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0AA9
        end
    -- 0AA3
    ctx = {}
    RET = i16(olol_createHandItem(136, 0, 0, ctx))
    -- 0AA9
    ::L0AA9::
    return RET
end

-- the function 897: the mask of the trigger 0x0400
function M.level26_inf_f897(bp, sb, ra)
    local c7, v43
    local ctx = {}
    -- 0AAB
    v43 = M.level26_inf_sub_043A(896, 1, -1, 1, -65, 0, 0, 2, 192, -1, (bp - 12), bp, 2745)
    -- 0AB9
    ctx = {}
    RET = i16(olol_getWallType(192, 2, ctx))
    c7 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(413, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0AD1
        end
    -- 0ACC
    ctx = {}
    RET = i16(olol_setGameFlag(413, 1, ctx))
    -- 0AD1
    ::L0AD1::
    return RET
end

-- the function 59: the mask of the trigger 0x0040
function M.level26_inf_f59(bp, sb, ra)
    local c18, v44
    local ctx = {}
    -- 0AD3
    v44 = M.level26_inf_sub_0292(59, 3, -1, 1, -50, 0, 0, 2, 224, -1, (bp - 12), bp, 2784)
    -- 0AE0
    R[7] = i16(v44)
    ctx = {}
    RET = i16(olol_getWallType(224, 2, ctx))
    c18 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(414, ctx))
    if ((((((c18) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0AFA
        end
    -- 0AF5
    ctx = {}
    RET = i16(olol_setGameFlag(414, 1, ctx))
    -- 0AFA
    ::L0AFA::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0B05
        end
    -- 0AFF
    ctx = {}
    RET = i16(olol_createHandItem(130, 0, 0, ctx))
    -- 0B05
    ::L0B05::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0B10
        end
    -- 0B0A
    ctx = {}
    RET = i16(olol_createHandItem(157, 0, 0, ctx))
    -- 0B10
    ::L0B10::
    return RET
end

-- the function 58: the mask of the trigger 0x0400
function M.level26_inf_f58(bp, sb, ra)
    local c7, v45
    local ctx = {}
    -- 0B12
    v45 = M.level26_inf_sub_0292(59, 3, -1, 1, -50, 0, 0, 2, 224, -1, (bp - 12), bp, 2847)
    -- 0B1F
    ctx = {}
    RET = i16(olol_getWallType(224, 2, ctx))
    c7 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(414, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0B37
        end
    -- 0B32
    ctx = {}
    RET = i16(olol_setGameFlag(414, 1, ctx))
    -- 0B37
    ::L0B37::
    return RET
end

-- the subroutine at 0B38
function M.level26_inf_sub_0B38(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(2872)
    local c4, v46
    local ctx = {}
    -- 0B38
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    v46 = M.level26_inf_sub_00F0(a1, a2, a3, a4, (bp - 7), bp, 2882)
    -- 0B42
    F.l1 = i16(v46)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    RET = i16(c4)
    return RET
end

-- the function 834: the mask of the trigger 0x4002
function M.level26_inf_f834(bp, sb, ra)
    local F = M.frame(2896)
    local c55, c56, c57, c58, c59, p50, p67, v47, v48, v49, v51, v52, v53, v54, v60, v61, v62, v63, v64, v65, v66
    local ctx = {}
    -- 0B50
    ctx = {}
    RET = i16(olol_testGameFlag(583, ctx))
    p67 = (F.l1 or 0)
    if ((RET) == 0) then
            goto L0D02
        end
    -- 0B58
    ctx = {}
    RET = i16(olol_testGameFlag(416, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B76
        end
    -- 0B61
    ctx = {}
    RET = i16(olol_testGameFlag(422, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B74
        end
    -- 0B6A
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(6, 0, 22, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(422, 1, ctx))
    -- 0B74
    ::L0B74::
    do
        return RET
    end
    -- 0B76
    ::L0B76::
    ctx = {}
    RET = i16(olol_testGameFlag(415, ctx))
    p67 = (F.l1 or 0)
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0D02
        end
    -- 0B7E
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(324, ctx))
    v47 = M.level26_inf_sub_001A(0, 2, 1, 1, (bp - 7), bp, 2955)
    -- 0B8B
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 0, i16((112) + (74)), 0, 8, i16((32) | (8)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 9, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(2, 1, i16((112) + (0)), 37, 10, i16((32) | (8)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 7, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 1, 22, 25, 0, 0, 0, 1, 68, 23, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(324, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    ctx[1] = 1
    RET = i16(olol_countSpecificMonsters(ctx))
    if ((RET) == 0) then
            goto L0CA3
        end
    -- 0BE1
    v48 = M.level26_inf_sub_0B38(1, 0, 1, 0, (bp - 7), bp, 3047)
    -- 0BE7
    ctx = {}
    RET = i16(olol_testGameFlag(417, ctx))
    if ((RET) == 0) then
            goto L0C00
        end
    -- 0BEF
    v49 = M.level26_inf_sub_0B38(1, 1, 5, 0, (bp - 7), bp, 3061)
    -- 0BF5
    F.l1 = i16(v49)
    p50 = F.l1
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L0BFF
        end
    -- 0BFD
    F.l1 = i16(3)
    p50 = F.l1
    -- 0BFF
    ::L0BFF::
            goto L0C09
    -- 0C00
    ::L0C00::
    v51 = M.level26_inf_sub_0B38(1, 1, 4, 0, (bp - 7), bp, 3078)
    -- 0C06
    F.l1 = i16(v51)
    -- 0C09
    ::L0C09::
    if ((((((p50) == (1)) and 1 or 0))) == 0) then
            goto L0C22
        end
    -- 0C0E
    v52 = M.level26_inf_sub_00FD(0, 2, 1, 0, (bp - 7), bp, 3092)
    -- 0C14
    v53 = M.level26_inf_sub_0B38(1, 3, 2, 0, (bp - 7), bp, 3099)
    -- 0C1B
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0C22
    ::L0C22::
    if ((((((p50) == (2)) and 1 or 0))) == 0) then
            goto L0C96
        end
    -- 0C27
    ctx = {}
    RET = i16(olol_setGameFlag(416, 1, ctx))
    v54 = M.level26_inf_sub_00FD(0, 9, 2, 0, (bp - 7), bp, 3122)
    -- 0C32
    ctx = {}
    RET = i16(olol_setWallType(834, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 866, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c55 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = p50
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(835, 192, 64, 3, 2, i16((RET) - (1)), 7, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(180, 0, 0, ctx))
    c56 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c57 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = p50
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(835, 64, 192, 3, 2, i16((RET) - (1)), 7, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(264, 0, 0, ctx))
    c58 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c59 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = p50
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(834, 128, 128, 2, 2, i16((RET) - (1)), 7, ctx))
    -- 0C96
    ::L0C96::
    if ((((((p50) == (3)) and 1 or 0))) == 0) then
            goto L0CA0
        end
    -- 0C9B
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 2, ctx))
    -- 0CA0
    ::L0CA0::
    v60 = M.level26_inf_sub_0045((bp - 3), bp, 3234)
    -- 0CA2
    p67 = p50
            goto L0D02
    -- 0CA3
    ::L0CA3::
    ctx = {}
    RET = i16(olol_setGameFlag(415, 1, ctx))
    v61 = M.level26_inf_sub_0B38(1, 10, 2, 0, (bp - 7), bp, 3246)
    -- 0CAE
    ctx = {}
    RET = i16(olol_createLevelItem(264, 0, 0, 26, 834, 128, 128, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(180, 0, 0, 26, 834, 128, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(74, 0, 0, 26, 834, 128, 128, 0, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    v62 = M.level26_inf_sub_015D(0, 0, 1, 1, (bp - 7), bp, 3296)
    -- 0CE0
    v63 = M.level26_inf_sub_015D(1, 0, 1, 1, (bp - 7), bp, 3303)
    -- 0CE7
    v64 = M.level26_inf_sub_015D(2, 0, 1, 1, (bp - 7), bp, 3310)
    -- 0CEE
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    v65 = M.level26_inf_sub_00FD(0, 11, 2, 0, (bp - 7), bp, 3321)
    -- 0CF9
    ctx = {}
    RET = i16(olol_setWallType(834, -1, 0, ctx))
    v66 = M.level26_inf_sub_0045((bp - 3), bp, 3330)
    p67 = (F.l1 or 0)
    -- 0D02
    ::L0D02::
    return RET
end

-- the function 835: the mask of the trigger 0x0041
function M.level26_inf_f835(bp, sb, ra)
    local F = M.frame(3333)
    local c68, c71, p70, p74, p76, p78, p80, v69, v72, v73, v75, v77, v79
    local ctx = {}
    -- 0D05
    ctx = {}
    RET = i16(olol_testGameFlag(583, ctx))
    p80 = (F.l1 or 0)
    if ((RET) == 0) then
            goto L0DD6
        end
    -- 0D0D
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0D3B
        end
    -- 0D12
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(415, ctx))
    c68 = (((RET) == 0) and 1 or 0)
    ctx = {}
    RET = i16(olol_testGameFlag(416, ctx))
    if ((((((c68) ~= 0) and (((((RET) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0D39
        end
    -- 0D24
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = (F.l1 or 0)
    ctx[5] = sb
    ctx[6] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 834, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 0D39
    ::L0D39::
    do
        return RET
    end
    -- 0D3B
    ::L0D3B::
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    p80 = (F.l1 or 0)
    if ((RET) == 0) then
            goto L0DD6
        end
    -- 0D3F
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    p70 = F.l1
    if ((RET) == 0) then
            goto L0D55
        end
    -- 0D4C
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 2, ctx))
    v69 = M.level26_inf_sub_0045((bp - 3), bp, 3411)
    -- 0D53
    F.l1 = i16(1)
    p70 = F.l1
    -- 0D55
    ::L0D55::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(155, 41, 190, 116, ctx))
    c71 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(135, 98, 207, 115, ctx))
    p74 = p70
    if (((((((((p70) == 0) and 1 or 0)) ~= 0) and ((((((c71) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0D7D
        end
    -- 0D6D
    v72 = M.level26_inf_sub_00FD(3, 4, 1, 0, (bp - 7), bp, 3443)
    -- 0D73
    v73 = M.level26_inf_sub_0B38(1, 5, 2, 0, (bp - 7), bp, 3450)
    -- 0D7A
    F.l1 = i16(1)
    p74 = F.l1
    -- 0D7D
    ::L0D7D::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(215, 4, 235, 23, ctx))
    p76 = p74
    if (((((((((p74) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0D94
        end
    -- 0D8B
    v75 = M.level26_inf_sub_00FD(0, 6, 2, 0, (bp - 7), bp, 3473)
    -- 0D91
    F.l1 = i16(1)
    p76 = F.l1
    -- 0D94
    ::L0D94::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(210, 67, 244, 65, ctx))
    c71 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(198, 65, 250, 119, ctx))
    p78 = p76
    if (((((((((p76) == 0) and 1 or 0)) ~= 0) and ((((((c71) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0DB5
        end
    -- 0DAC
    v77 = M.level26_inf_sub_00FD(0, 7, 2, 0, (bp - 7), bp, 3506)
    -- 0DB2
    F.l1 = i16(1)
    p78 = F.l1
    -- 0DB5
    ::L0DB5::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(196, 16, 209, 35, ctx))
    c71 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(241, 14, 256, 35, ctx))
    p80 = p78
    if (((((((((p78) == 0) and 1 or 0)) ~= 0) and ((((((c71) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0DD6
        end
    -- 0DCD
    v79 = M.level26_inf_sub_00FD(0, 8, 2, 0, (bp - 7), bp, 3539)
    -- 0DD3
    F.l1 = i16(1)
    p80 = F.l1
    -- 0DD6
    ::L0DD6::
    return RET
end

-- the subroutine at 0DD8
function M.level26_inf_sub_0DD8(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(3544)
    local c4, v81
    local ctx = {}
    -- 0DD8
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    v81 = M.level26_inf_sub_00F0(a1, a2, a3, a4, (bp - 7), bp, 3554)
    -- 0DE2
    F.l1 = i16(v81)
    c4 = F.l1
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    RET = i16(c4)
    return RET
end

-- the function 414: the mask of the trigger 0x4002
function M.level26_inf_f414(bp, sb, ra)
    local F = M.frame(3568)
    local c7, c90, c91, c92, c93, c94, p102, p85, v100, v101, v82, v83, v84, v86, v87, v88, v89, v95, v96, v97, v98, v99
    local ctx = {}
    -- 0DF0
    ctx = {}
    RET = i16(olol_testGameFlag(582, ctx))
    p102 = (F.l1 or 0)
    if ((RET) == 0) then
            goto L0FBF
        end
    -- 0DF8
    ctx = {}
    RET = i16(olol_testGameFlag(415, ctx))
    c7 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(417, ctx))
    p102 = (F.l1 or 0)
    if ((((((c7) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0FBF
        end
    -- 0E09
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(324, ctx))
    v82 = M.level26_inf_sub_001A(3, 2, 1, 1, (bp - 7), bp, 3606)
    -- 0E16
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(4, 1, i16((112) + (77)), 4, 10, i16((32) | (8)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 19, 22, 5, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 1, 1, 2, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 2, 3, 11, 0, 0, 0, 1, 68, 4, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(5, 2, i16((112) + (13)), 48, 8, i16((32) | (8)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 4, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(6, 3, i16((112) + (11)), 4, 8, i16((32) | (8)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 1, 4, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(324, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    ctx[1] = 1
    RET = i16(olol_countSpecificMonsters(ctx))
    if ((RET) == 0) then
            goto L0F5C
        end
    -- 0E94
    v83 = M.level26_inf_sub_0DD8(7, 12, 1, 0, (bp - 7), bp, 3738)
    -- 0E9A
    ctx = {}
    RET = i16(olol_testGameFlag(416, ctx))
    if ((RET) == 0) then
            goto L0EB3
        end
    -- 0EA2
    v84 = M.level26_inf_sub_0DD8(7, 13, 5, 0, (bp - 7), bp, 3752)
    -- 0EA8
    F.l1 = i16(v84)
    p85 = F.l1
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L0EB2
        end
    -- 0EB0
    F.l1 = i16(3)
    p85 = F.l1
    -- 0EB2
    ::L0EB2::
            goto L0EBC
    -- 0EB3
    ::L0EB3::
    v86 = M.level26_inf_sub_0DD8(7, 13, 4, 0, (bp - 7), bp, 3769)
    -- 0EB9
    F.l1 = i16(v86)
    -- 0EBC
    ::L0EBC::
    if ((((((p85) == (1)) and 1 or 0))) == 0) then
            goto L0ED5
        end
    -- 0EC1
    v87 = M.level26_inf_sub_00FD(0, 2, 1, 0, (bp - 7), bp, 3783)
    -- 0EC7
    v88 = M.level26_inf_sub_0DD8(7, 14, 2, 0, (bp - 7), bp, 3790)
    -- 0ECE
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0ED5
    ::L0ED5::
    if ((((((p85) == (2)) and 1 or 0))) == 0) then
            goto L0F49
        end
    -- 0EDA
    ctx = {}
    RET = i16(olol_setGameFlag(417, 1, ctx))
    v89 = M.level26_inf_sub_00FD(0, 9, 2, 0, (bp - 7), bp, 3813)
    -- 0EE5
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 414, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c90 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = p85
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(382, 128, 128, 2, 2, i16((RET) - (1)), 7, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(181, 0, 0, ctx))
    c91 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c92 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = p85
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(381, 64, 192, 2, 2, i16((RET) - (1)), 7, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(264, 0, 0, ctx))
    c93 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c94 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = p85
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(413, 192, 64, 1, 2, i16((RET) - (1)), 7, ctx))
    ctx = {}
    RET = i16(olol_setWallType(414, -1, 0, ctx))
    -- 0F49
    ::L0F49::
    if ((((((p85) == (3)) and 1 or 0))) == 0) then
            goto L0F59
        end
    -- 0F4E
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 446, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 2, ctx))
    -- 0F59
    ::L0F59::
    v95 = M.level26_inf_sub_0045((bp - 3), bp, 3931)
    -- 0F5B
    p102 = p85
            goto L0FBF
    -- 0F5C
    ::L0F5C::
    ctx = {}
    RET = i16(olol_setGameFlag(415, 1, ctx))
    v96 = M.level26_inf_sub_0DD8(7, 20, 2, 0, (bp - 7), bp, 3943)
    -- 0F67
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 2, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(264, 0, 0, 26, 414, 64, 128, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(181, 0, 0, 26, 414, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(114, 0, 0, 26, 414, 128, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    v97 = M.level26_inf_sub_015D(0, 2, 1, 2, (bp - 7), bp, 3997)
    -- 0F9D
    v98 = M.level26_inf_sub_015D(1, 2, 1, 2, (bp - 7), bp, 4004)
    -- 0FA4
    v99 = M.level26_inf_sub_015D(2, 2, 1, 2, (bp - 7), bp, 4011)
    -- 0FAB
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    v100 = M.level26_inf_sub_00FD(0, 11, 2, 0, (bp - 7), bp, 4022)
    -- 0FB6
    v101 = M.level26_inf_sub_0045((bp - 3), bp, 4025)
    -- 0FB9
    ctx = {}
    RET = i16(olol_setWallType(414, -1, 0, ctx))
    p102 = (F.l1 or 0)
    -- 0FBF
    ::L0FBF::
    return RET
end

-- the function 382: the mask of the trigger 0x0042
function M.level26_inf_f382(bp, sb, ra)
    local F = M.frame(4034)
    local c105, c68, c71, p104, p108, p110, p112, p114, v103, v106, v107, v109, v111, v113
    local ctx = {}
    -- 0FC2
    ctx = {}
    RET = i16(olol_testGameFlag(582, ctx))
    p114 = (F.l1 or 0)
    if ((RET) == 0) then
            goto L10A4
        end
    -- 0FCA
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0FEE
        end
    -- 0FCF
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(417, ctx))
    c68 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(423, ctx))
    if ((((((c68) ~= 0) and (((((RET) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0FEC
        end
    -- 0FE2
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(3, 0, 21, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(423, 1, ctx))
    -- 0FEC
    ::L0FEC::
    do
        return RET
    end
    -- 0FEE
    ::L0FEE::
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    p114 = (F.l1 or 0)
    if ((RET) == 0) then
            goto L10A4
        end
    -- 0FF2
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    p104 = F.l1
    if ((RET) == 0) then
            goto L100E
        end
    -- 0FFF
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 446, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 2, ctx))
    v103 = M.level26_inf_sub_0045((bp - 3), bp, 4108)
    -- 100C
    F.l1 = i16(1)
    p104 = F.l1
    -- 100E
    ::L100E::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(207, 14, 258, 51, ctx))
    c71 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(204, 44, 233, 95, ctx))
    c105 = ((((c71) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(197, 62, 239, 94, ctx))
    p108 = p104
    if (((((((((p104) == 0) and 1 or 0)) ~= 0) and ((((((c105) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L1040
        end
    -- 1030
    v106 = M.level26_inf_sub_00FD(0, 15, 1, 0, (bp - 7), bp, 4150)
    -- 1036
    v107 = M.level26_inf_sub_0DD8(7, 16, 2, 0, (bp - 7), bp, 4157)
    -- 103D
    F.l1 = i16(1)
    p108 = F.l1
    -- 1040
    ::L1040::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(140, 78, 205, 92, ctx))
    c71 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(173, 91, 198, 117, ctx))
    c105 = ((((c71) ~= 0) or ((RET) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(155, 92, 235, 102, ctx))
    p110 = p108
    if (((((((((p108) == 0) and 1 or 0)) ~= 0) and ((((((c105) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L106B
        end
    -- 1062
    v109 = M.level26_inf_sub_00FD(3, 17, 2, 0, (bp - 7), bp, 4200)
    -- 1068
    F.l1 = i16(1)
    p110 = F.l1
    -- 106B
    ::L106B::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(117, 17, 173, 36, ctx))
    p112 = p110
    if (((((((((p110) == 0) and 1 or 0)) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L1081
        end
    -- 1078
    v111 = M.level26_inf_sub_00FD(0, 18, 2, 0, (bp - 7), bp, 4222)
    -- 107E
    F.l1 = i16(1)
    p112 = F.l1
    -- 1081
    ::L1081::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(130, 57, 149, 71, ctx))
    c71 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(146, 68, 160, 75, ctx))
    p114 = p112
    if (((((((((p112) == 0) and 1 or 0)) ~= 0) and ((((((c71) ~= 0) or ((RET) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L10A4
        end
    -- 1099
    v113 = M.level26_inf_sub_00FD(i16((3) | (112)), 19, 2, 0, (bp - 7), bp, 4257)
    -- 10A1
    F.l1 = i16(1)
    p114 = F.l1
    -- 10A4
    ::L10A4::
    return RET
end

-- the function 253: the mask of the trigger 0x0002
function M.level26_inf_f253(bp, sb, ra)
    local ctx = {}
    -- 10A7
    ctx = {}
    RET = i16(olol_testGameFlag(415, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L10CD
        end
    -- 10B0
    ctx = {}
    RET = i16(olol_setGameFlag(415, 1, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(180, 0, 0, 26, 835, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(181, 0, 0, 26, 380, 64, 64, 0, ctx))
    -- 10CD
    ::L10CD::
    return RET
end

-- the function 46: the mask of the trigger 0x0040
function M.level26_inf_f46(bp, sb, ra)
    local ctx = {}
    -- 10CF
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(77, -1, 0, 1, ctx))
    return RET
end

-- the function 265: the mask of the trigger 0x0002
function M.level26_inf_f265(bp, sb, ra)
    local ctx = {}
    -- 10DA
    ctx = {}
    RET = i16(olol_makeItem(11, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L10F7
        end
    -- 10E4
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 329, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 329, 128, 128, 8, 0, -1, -1, ctx))
    -- 10F7
    ::L10F7::
    return RET
end

-- the function 773: the mask of the trigger 0x0002
function M.level26_inf_f773(bp, sb, ra)
    local ctx = {}
    -- 10F9
    ctx = {}
    RET = i16(olol_makeItem(10, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L1116
        end
    -- 1103
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(18, 901, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 901, 128, 128, 8, 0, -1, -1, ctx))
    -- 1116
    ::L1116::
    return RET
end

-- the function 734: the mask of the trigger 0x0082
function M.level26_inf_f734(bp, sb, ra)
    local c7
    local ctx = {}
    -- 1118
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L112D
        end
    -- 1121
    ctx = {}
    RET = i16(olol_moveBlockObjects(734, 857, 23, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 112D
    ::L112D::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c7 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(23, 857, RET, ctx))
    -- 1134
    return RET
end

-- the function 628: the mask of the trigger 0x0083
function M.level26_inf_f628(bp, sb, ra)
    local v115
    local ctx = {}
    -- 1136
    v115 = M.level26_inf_sub_0193(628, 535, (bp - 4), bp, 4412)
    -- 113C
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
    { name = "level26_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level26_inf_sub_001A", kind = "subroutine", index = 26, formals = 4, frame = 3 },
    { name = "level26_inf_sub_0045", kind = "subroutine", index = 69, formals = 0, frame = 3 },
    { name = "level26_inf_sub_0057", kind = "subroutine", index = 87, formals = 3, frame = 3 },
    { name = "level26_inf_sub_00BF", kind = "subroutine", index = 191, formals = 5, frame = 3 },
    { name = "level26_inf_sub_00D7", kind = "subroutine", index = 215, formals = 6, frame = 3 },
    { name = "level26_inf_sub_00F0", kind = "subroutine", index = 240, formals = 4, frame = 3 },
    { name = "level26_inf_sub_00FD", kind = "subroutine", index = 253, formals = 4, frame = 3 },
    { name = "level26_inf_sub_011D", kind = "subroutine", index = 285, formals = 2, frame = 3 },
    { name = "level26_inf_sub_015D", kind = "subroutine", index = 349, formals = 4, frame = 3 },
    { name = "level26_inf_sub_0193", kind = "subroutine", index = 403, formals = 2, frame = 3 },
    { name = "level26_inf_sub_01D0", kind = "subroutine", index = 464, formals = 6, frame = 3 },
    { name = "level26_inf_sub_0292", kind = "subroutine", index = 658, formals = 10, frame = 3 },
    { name = "level26_inf_sub_043A", kind = "subroutine", index = 1082, formals = 10, frame = 3 },
    { name = "level26_inf_sub_05D5", kind = "subroutine", index = 1493, formals = 6, frame = 3 },
    { name = "level26_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level26_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level26_inf_f254", kind = "function", index = 254, formals = 0, frame = 3 },
    { name = "level26_inf_f252", kind = "function", index = 252, formals = 0, frame = 3 },
    { name = "level26_inf_f251", kind = "function", index = 251, formals = 0, frame = 3 },
    { name = "level26_inf_f334", kind = "function", index = 334, formals = 0, frame = 3 },
    { name = "level26_inf_f335", kind = "function", index = 335, formals = 0, frame = 3 },
    { name = "level26_inf_f786", kind = "function", index = 786, formals = 0, frame = 3 },
    { name = "level26_inf_f850", kind = "function", index = 850, formals = 0, frame = 3 },
    { name = "level26_inf_f812", kind = "function", index = 812, formals = 0, frame = 3 },
    { name = "level26_inf_f933", kind = "function", index = 933, formals = 0, frame = 3 },
    { name = "level26_inf_f131", kind = "function", index = 131, formals = 0, frame = 3 },
    { name = "level26_inf_f109", kind = "function", index = 109, formals = 0, frame = 3 },
    { name = "level26_inf_f141", kind = "function", index = 141, formals = 0, frame = 3 },
    { name = "level26_inf_f526", kind = "function", index = 526, formals = 0, frame = 3 },
    { name = "level26_inf_f525", kind = "function", index = 525, formals = 0, frame = 3 },
    { name = "level26_inf_f591", kind = "function", index = 591, formals = 0, frame = 3 },
    { name = "level26_inf_f592", kind = "function", index = 592, formals = 0, frame = 3 },
    { name = "level26_inf_f625", kind = "function", index = 625, formals = 0, frame = 3 },
    { name = "level26_inf_f656", kind = "function", index = 656, formals = 0, frame = 3 },
    { name = "level26_inf_f624", kind = "function", index = 624, formals = 0, frame = 3 },
    { name = "level26_inf_f622", kind = "function", index = 622, formals = 0, frame = 3 },
    { name = "level26_inf_f619", kind = "function", index = 619, formals = 0, frame = 3 },
    { name = "level26_inf_f615", kind = "function", index = 615, formals = 0, frame = 3 },
    { name = "level26_inf_f658", kind = "function", index = 658, formals = 0, frame = 3 },
    { name = "level26_inf_f626", kind = "function", index = 626, formals = 0, frame = 3 },
    { name = "level26_inf_f566", kind = "function", index = 566, formals = 0, frame = 3 },
    { name = "level26_inf_f469", kind = "function", index = 469, formals = 0, frame = 3 },
    { name = "level26_inf_f599", kind = "function", index = 599, formals = 0, frame = 3 },
    { name = "level26_inf_f696", kind = "function", index = 696, formals = 0, frame = 3 },
    { name = "level26_inf_f691", kind = "function", index = 691, formals = 0, frame = 3 },
    { name = "level26_inf_f754", kind = "function", index = 754, formals = 0, frame = 3 },
    { name = "level26_inf_f134", kind = "function", index = 134, formals = 0, frame = 3 },
    { name = "level26_inf_f867", kind = "function", index = 867, formals = 0, frame = 3 },
    { name = "level26_inf_f479", kind = "function", index = 479, formals = 0, frame = 3 },
    { name = "level26_inf_f896", kind = "function", index = 896, formals = 0, frame = 3 },
    { name = "level26_inf_f897", kind = "function", index = 897, formals = 0, frame = 3 },
    { name = "level26_inf_f59", kind = "function", index = 59, formals = 0, frame = 3 },
    { name = "level26_inf_f58", kind = "function", index = 58, formals = 0, frame = 3 },
    { name = "level26_inf_sub_0B38", kind = "subroutine", index = 2872, formals = 4, frame = 3 },
    { name = "level26_inf_f834", kind = "function", index = 834, formals = 0, frame = 3 },
    { name = "level26_inf_f835", kind = "function", index = 835, formals = 0, frame = 3 },
    { name = "level26_inf_sub_0DD8", kind = "subroutine", index = 3544, formals = 4, frame = 3 },
    { name = "level26_inf_f414", kind = "function", index = 414, formals = 0, frame = 3 },
    { name = "level26_inf_f382", kind = "function", index = 382, formals = 0, frame = 3 },
    { name = "level26_inf_f253", kind = "function", index = 253, formals = 0, frame = 3 },
    { name = "level26_inf_f46", kind = "function", index = 46, formals = 0, frame = 3 },
    { name = "level26_inf_f265", kind = "function", index = 265, formals = 0, frame = 3 },
    { name = "level26_inf_f773", kind = "function", index = 773, formals = 0, frame = 3 },
    { name = "level26_inf_f734", kind = "function", index = 734, formals = 0, frame = 3 },
    { name = "level26_inf_f628", kind = "function", index = 628, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "XEOBCLB.CPS",
    "XEOBCLB",
    "XEOBCLB1",
    "KNWLFNT.CPS",
    "KNWLFNT1",
    "KNWLFNT2",
    "KNWLFNT3",
    "KNWLFNT",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [254] = 131,
    [252] = 64,
    [251] = 2,
    [334] = 64,
    [335] = 1024,
    [786] = 64,
    [850] = 128,
    [812] = 64,
    [933] = 64,
    [131] = 64,
    [109] = 64,
    [141] = 1024,
    [526] = 64,
    [525] = 1024,
    [591] = 64,
    [592] = 2,
    [625] = 64,
    [656] = 64,
    [624] = 1024,
    [622] = 394,
    [619] = 394,
    [615] = 64,
    [658] = 64,
    [626] = 1024,
    [566] = 64,
    [469] = 131,
    [599] = 64,
    [696] = 64,
    [691] = 64,
    [754] = 131,
    [134] = 2,
    [867] = 64,
    [479] = 64,
    [896] = 64,
    [897] = 1024,
    [59] = 64,
    [58] = 1024,
    [834] = 16386,
    [835] = 65,
    [414] = 16386,
    [382] = 66,
    [253] = 2,
    [46] = 64,
    [265] = 2,
    [773] = 2,
    [734] = 130,
    [628] = 131,
}

return M
