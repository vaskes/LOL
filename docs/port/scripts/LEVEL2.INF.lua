-- Lands of Lore: the script LEVEL2.INF (the pack L02.PAK)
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
function M.level2_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((RET) == 0) then
            goto L000B
        end
    -- 0006
    RET = i16(329)
    do
        return RET
    end
    -- 000B
    ::L000B::
    RET = i16(258)
    return RET
end

-- the subroutine at 0010
function M.level2_inf_sub_0010(a1, a2, a3, a4, a5, a6, a7, a8, bp, sb, ra)
    local F = M.frame(16)
    local c3, p1, p2
    local ctx = {}
    -- 0010
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((i16((a8) + (1))) > (RET)) and 1 or 0))) == 0) then
            goto L0022
        end
    -- 001D
    F.l1 = i16(3)
    F.l2 = i16(90)
    p2 = F.l2
            goto L0033
    -- 0022
    ::L0022::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) > (RET)) and 1 or 0))) == 0) then
            goto L002F
        end
    -- 002C
    F.l1 = i16(3)
    p1 = F.l1
            goto L0031
    -- 002F
    ::L002F::
    F.l1 = i16(0)
    p1 = F.l1
    -- 0031
    ::L0031::
    F.l2 = i16(0)
    p2 = F.l2
    -- 0033
    ::L0033::
    ctx = {}
    ctx[1] = F.l1
    ctx[2] = 0
    ctx[3] = p2
    ctx[4] = F.l1
    RET = i16(olol_initMonster(a1, a2, a3, a4, a5, a6, a7, ctx))
    R[7] = i16(RET)
    if ((p2) == 0) then
            goto L004C
        end
    -- 0043
    ctx = {}
    RET = i16(olol_makeItem(p2, 0, 0, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    -- 004C
    ::L004C::
    return RET
end

-- the subroutine at 004E
function M.level2_inf_sub_004E(a1, a2, a3, bp, sb, ra)
    local F = M.frame(78)
    local p4
    local ctx = {}
    -- 004E
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L005C
        end
    -- 0056
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 50, -1, -1, ctx))
    -- 005C
    ::L005C::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0067
        end
    -- 0061
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 49, -1, -1, ctx))
    -- 0067
    ::L0067::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L006F
        end
    -- 006C
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 006F
    ::L006F::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0084
        end
    -- 0074
    ::L0074::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0081
        end
    -- 0079
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L0080
        end
    -- 007F
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0080
    ::L0080::
            goto L0074
    -- 0081
    ::L0081::
    F.l1 = i16(R[7])
    p4 = F.l1
            goto L0096
    -- 0084
    ::L0084::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0090
        end
    -- 008D
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 0090
    ::L0090::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p4 = F.l1
    -- 0096
    ::L0096::
    if ((a3) == 0) then
            goto L009A
        end
    -- 0099
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 009A
    ::L009A::
    RET = i16(p4)
    return RET
end

-- the subroutine at 00A0
function M.level2_inf_sub_00A0(a1, a2, a3, a4, a5, bp, sb, ra)
    local v5
    local ctx = {}
    -- 00A0
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L00AD
        end
    -- 00A8
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 00AD
    ::L00AD::
    v5 = M.level2_inf_sub_004E(a1, a2, a3, (bp - 5), bp, 178)
    -- 00B2
    RET = i16(v5)
    return RET
end

-- the subroutine at 00B7
function M.level2_inf_sub_00B7(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(183)
    local c7, v6
    local ctx = {}
    -- 00B7
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v6 = M.level2_inf_sub_00A0(a4, a1, a5, a3, a6, (bp - 8), bp, 196)
    -- 00C4
    F.l1 = i16(v6)
    c7 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c7)
    return RET
end

-- the subroutine at 00D0
function M.level2_inf_sub_00D0(a1, a2, a3, a4, bp, sb, ra)
    local v8
    local ctx = {}
    -- 00D0
    v8 = M.level2_inf_sub_00B7(0, a1, a2, a3, 1, a4, (bp - 8), bp, 216)
    -- 00D8
    RET = i16(v8)
    return RET
end

-- the subroutine at 00DD
function M.level2_inf_sub_00DD(a1, a2, a3, a4, bp, sb, ra)
    local v9
    local ctx = {}
    -- 00DD
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L00EC
        end
    -- 00E2
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 00EC
    ::L00EC::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v9 = M.level2_inf_sub_004E(a3, -1, 1, (bp - 5), bp, 248)
    -- 00F8
    RET = i16(v9)
    return RET
end

-- the subroutine at 00FD
function M.level2_inf_sub_00FD(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 00FD
    ctx = {}
    RET = i16(olol_stopTimScript(a1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(a2, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(a1, 1, ctx))
    return RET
end

-- the subroutine at 0109
function M.level2_inf_sub_0109(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(265)
    local ctx = {}
    -- 0109
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a3, 1, 0, a2, a4, ctx))
    return RET
end

-- the subroutine at 0128
function M.level2_inf_sub_0128(a1, bp, sb, ra)
    local ctx = {}
    -- 0128
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(a1, a1, 1, 0, ctx))
    return RET
end

-- the subroutine at 012F
function M.level2_inf_sub_012F(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 012F
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L013C
        end
    -- 0136
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 50, -1, -1, ctx))
    -- 013C
    ::L013C::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0147
        end
    -- 0141
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 49, -1, -1, ctx))
    -- 0147
    ::L0147::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L014F
        end
    -- 014C
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 014F
    ::L014F::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0165
        end
    -- 0154
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L0160
        end
    -- 015C
    ctx = {}
    RET = i16(olol_runTimScript(a2, 0, ctx))
    -- 0160
    ::L0160::
    if ((a3) == 0) then
            goto L0164
        end
    -- 0163
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0164
    ::L0164::
            goto L014F
    -- 0165
    ::L0165::
    if ((a3) == 0) then
            goto L0169
        end
    -- 0168
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 0169
    ::L0169::
    return RET
end

-- the subroutine at 016A
function M.level2_inf_sub_016A(bp, sb, ra)
    local F = M.frame(362)
    local c10, v11, v12, v13, v14, v15
    local ctx = {}
    -- 016A
    ctx = {}
    RET = i16(olol_disableControls(0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L017D
        end
    -- 0176
    ctx = {}
    ctx[1] = (F.l4 or 0)
    RET = i16(olol_playCharacterScriptChat(3, 0, 85, ctx))
    do
        return RET
    end
    -- 017D
    ::L017D::
    ctx = {}
    RET = i16(olol_initAnimStruct(0, 0, 112, 0, 8, i16((i16((i16((8) | (1))) | (4))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(1, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(2, 2, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    RET = i16(olol_dummy1(ctx))
    F.l4 = i16(RET)
    if (((((F.l4) == 0) and 1 or 0)) == 0) then
            goto L01BA
        end
    -- 01A2
    c10 = F.l4
    v11 = M.level2_inf_sub_00FD(1, 2, (bp - 8), bp, 422)
    -- 01A6
    ctx = {}
    RET = i16(olol_playSoundEffect(110, ctx))
    ctx = {}
    RET = i16(olol_delay(9, ctx))
    ctx = {}
    RET = i16(olol_delay(9, ctx))
    ctx = {}
    RET = i16(olol_delay(9, ctx))
    ctx = {}
    RET = i16(olol_delay(9, ctx))
    ctx = {}
    RET = i16(olol_delay(9, ctx))
    ctx = {}
    RET = i16(olol_unimplemented_126(ctx))
    -- 01BA
    ::L01BA::
    c10 = F.l4
    ctx = {}
    RET = i16(olol_playSoundEffect(111, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(39, ctx))
    if ((RET) == 0) then
            goto L01D9
        end
    -- 01C3
    v12 = M.level2_inf_sub_00FD(1, 3, (bp - 8), bp, 455)
    -- 01C7
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(0, 1, 4, ctx))
    v13 = M.level2_inf_sub_012F(2, -1, 1, (bp - 9), bp, 466)
    -- 01D2
    v14 = M.level2_inf_sub_00FD(1, 5, (bp - 8), bp, 471)
    -- 01D7
            goto L01DE
    -- 01D9
    ::L01D9::
    v15 = M.level2_inf_sub_00FD(1, 1, (bp - 8), bp, 477)
    -- 01DD
    -- 01DE
    ::L01DE::
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(2, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_enableControls(ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(1, 589, 0, ctx))
    return RET
end

-- the subroutine at 01F4
function M.level2_inf_sub_01F4(a1, bp, sb, ra)
    local c3, v16, v17, v18, v19, v20, v21, v22, v23, v24
    local ctx = {}
    -- 01F4
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(6, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(3, 45, 46, 47, ctx))
    v16 = M.level2_inf_sub_012F(0, -1, 0, (bp - 5), bp, 514)
    -- 0202
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0250
        end
    -- 0208
    ctx = {}
    RET = i16(olol_checkMoney(1, ctx))
    if ((RET) == 0) then
            goto L0237
        end
    -- 020E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 7, ctx))
    v17 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 536)
    -- 0218
    ctx = {}
    RET = i16(olol_getGlobalVar(5, 0, ctx))
    c3 = i16((RET) * (-1))
    ctx = {}
    RET = i16(olol_giveTakeMoney(i16((RET) * (-1)), ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(8, ctx))
    v18 = M.level2_inf_sub_012F(2, -1, 0, (bp - 5), bp, 554)
    -- 022A
    ctx = {}
    RET = i16(olol_setGameFlag(189, 1, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(a1, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
            goto L0250
    -- 0237
    ::L0237::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 48, ctx))
    v19 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 577)
    -- 0241
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(11, ctx))
    v20 = M.level2_inf_sub_012F(2, -1, 0, (bp - 5), bp, 586)
    -- 024A
    ctx = {}
    RET = i16(olol_changeMonsterStat(a1, 0, 7, ctx))
    -- 0250
    ::L0250::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0290
        end
    -- 0255
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 10, ctx))
    v21 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 607)
    -- 025F
    ctx = {}
    RET = i16(olol_rollDice(1, 10, ctx))
    if ((((((6) > (RET)) and 1 or 0))) == 0) then
            goto L0282
        end
    -- 026A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(12, ctx))
    v22 = M.level2_inf_sub_012F(2, -1, 0, (bp - 5), bp, 626)
    -- 0272
    ctx = {}
    RET = i16(olol_setGameFlag(189, 1, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(-1, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(a1, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
            goto L0290
    -- 0282
    ::L0282::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(11, ctx))
    v23 = M.level2_inf_sub_012F(2, -1, 0, (bp - 5), bp, 650)
    -- 028A
    ctx = {}
    RET = i16(olol_changeMonsterStat(a1, 0, 7, ctx))
    -- 0290
    ::L0290::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L02A5
        end
    -- 0295
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 9, ctx))
    v24 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 671)
    -- 029F
    ctx = {}
    RET = i16(olol_changeMonsterStat(a1, 0, 7, ctx))
    -- 02A5
    ::L02A5::
    return RET
end

-- the subroutine at 02A6
function M.level2_inf_sub_02A6(a1, a2, a3, bp, sb, ra)
    local c27, c3, v25, v26, v28
    local ctx = {}
    -- 02A6
    ctx = {}
    RET = i16(olol_testGameFlag(14, ctx))
    c3 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (a1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02E2
        end
    -- 02B3
    ctx = {}
    RET = i16(olol_suspendMonster(a2, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(14, 1, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(a3, 3, i16((a1) ~ (2)), ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(265, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    v25 = M.level2_inf_sub_01F4(a3, (bp - 5), bp, 723)
    -- 02D3
    v26 = M.level2_inf_main((bp - 2), bp, 726)
    -- 02D6
    c27 = v26
    ctx = {}
    RET = i16(olol_loadSoundFile(v26, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    v28 = M.level2_inf_main((bp - 2), bp, 735)
    -- 02DF
    c27 = v28
    ctx = {}
    RET = i16(olol_playMusicTrack(v28, ctx))
    -- 02E2
    ::L02E2::
    return RET
end

-- the subroutine at 02E3
function M.level2_inf_sub_02E3(bp, sb, ra)
    local v29
    local ctx = {}
    -- 02E3
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(266, ctx))
    v29 = M.level2_inf_sub_0109(3, 1, 1, 1, (bp - 6), bp, 750)
    -- 02EE
    ctx = {}
    RET = i16(olol_playMusicTrack(266, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(116, 121, 116, 121, 198, 78, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(24, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L031A
        end
    -- 030A
    ctx = {}
    RET = i16(olol_setGameFlag(24, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 4, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
            goto L0325
    -- 031A
    ::L031A::
    ctx = {}
    RET = i16(olol_loadTimScript(0, 5, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    -- 0325
    ::L0325::
    ctx = {}
    RET = i16(olol_loadTimScript(1, 6, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 4, 0, 0, 100, 0, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the subroutine at 033E
function M.level2_inf_sub_033E(a1, a2, bp, sb, ra)
    local ctx = {}
    -- 033E
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) == (i16((a1) ~ (2)))) and 1 or 0))) ~= 0) or ((((((a1) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L034F
        end
    -- 034A
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, a2, ctx))
    -- 034F
    ::L034F::
    return RET
end

-- the subroutine at 0350
function M.level2_inf_sub_0350(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 0350
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) == (i16((a1) ~ (2)))) and 1 or 0))) ~= 0) or ((((((a1) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L037C
        end
    -- 035C
    ctx = {}
    RET = i16(olol_testGameFlag(a3, ctx))
    if ((RET) == 0) then
            goto L0377
        end
    -- 0362
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L036C
        end
    -- 0366
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, a5, ctx))
    do
        return RET
    end
    -- 036C
    ::L036C::
    ctx = {}
    RET = i16(olol_setGameFlag(a3, 0, ctx))
    ctx = {}
    RET = i16(olol_createHandItem(a4, 0, 0, ctx))
    do
        return RET
    end
    -- 0377
    ::L0377::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, a2, ctx))
    -- 037C
    ::L037C::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level2_inf_f1024(bp, sb, ra)
    local c27, c3, v30, v31, v32, v33, v34
    local ctx = {}
    -- 037E
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_testGameFlag(44, ctx))
    if ((((((c3) ~= 0) and (((((RET) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L03EF
        end
    -- 038A
    R[7] = i16(0)
    -- 038C
    ::L038C::
    ctx = {}
    RET = i16(olol_countAllMonsters(ctx))
    if ((((((i16((30) - (4))) <= (RET)) and 1 or 0))) == 0) then
            goto L03A5
        end
    -- 0394
    ctx = {}
    RET = i16(olol_getMonsterStat(R[7], 0, ctx))
    if ((((((14) > (RET)) and 1 or 0))) == 0) then
            goto L03A0
        end
    -- 039D
    ctx = {}
    RET = i16(olol_suspendMonster(R[7], ctx))
    -- 03A0
    ::L03A0::
    R[7] = i16(i16((R[7]) + (1)))
            goto L038C
    -- 03A5
    ::L03A5::
    v30 = M.level2_inf_sub_0010(109, 64, 64, 0, 3, 1, 3, 100, (bp - 10), bp, 943)
    -- 03AF
    v31 = M.level2_inf_sub_0010(109, 192, 64, 0, 3, 2, 3, 100, (bp - 10), bp, 955)
    -- 03BB
    v32 = M.level2_inf_sub_0010(109, 64, 192, 0, 3, 1, 3, 100, (bp - 10), bp, 967)
    -- 03C7
    ctx = {}
    RET = i16(olol_makeItem(216, 0, 0, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    v33 = M.level2_inf_sub_0010(109, 192, 192, 0, 3, 3, 3, 100, (bp - 10), bp, 990)
    -- 03DE
    ctx = {}
    RET = i16(olol_makeItem(243, 15, i16(shl((1), (13))), ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(44, 1, ctx))
    -- 03EF
    ::L03EF::
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((i16((4) * (60))) * (60)), ctx))
    v34 = M.level2_inf_main((bp - 2), bp, 1017)
    -- 03F9
    c27 = v34
    ctx = {}
    RET = i16(olol_setMusicTrack(v34, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level2_inf_f1025(bp, sb, ra)
    local c35
    local ctx = {}
    -- 03FE
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c35 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(136, 128, 128, 2, 2, i16((RET) - (1)), 7, ctx))
    return RET
end

-- the subroutine at 0413
function M.level2_inf_sub_0413(bp, sb, ra)
    local ctx = {}
    -- 0413
    return RET
end

-- the function 77: the mask of the trigger 0x0100
function M.level2_inf_f77(bp, sb, ra)
    local v36
    local ctx = {}
    -- 0415
    v36 = M.level2_inf_sub_0413((bp - 2), bp, 1047)
    -- 0417
    return RET
end

-- the function 109: the mask of the trigger 0x0100
function M.level2_inf_f109(bp, sb, ra)
    local v37
    local ctx = {}
    -- 0419
    v37 = M.level2_inf_sub_0413((bp - 2), bp, 1051)
    -- 041B
    return RET
end

-- the function 138: the mask of the trigger 0x0002
function M.level2_inf_f138(bp, sb, ra)
    local c3, v38, v39, v40
    local ctx = {}
    -- 041D
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    c3 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0467
        end
    -- 042C
    ctx = {}
    RET = i16(olol_testGameFlag(134, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0467
        end
    -- 0435
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 1, 85, ctx))
    v38 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 1095)
    -- 0447
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 101, ctx))
    v39 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 1106)
    -- 0452
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 1, 87, ctx))
    v40 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 1117)
    -- 045D
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(134, 1, ctx))
    -- 0467
    ::L0467::
    return RET
end

-- the function 170: the mask of the trigger 0x0002
function M.level2_inf_f170(bp, sb, ra)
    local c3, v41
    local ctx = {}
    -- 0469
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    c3 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L049D
        end
    -- 0478
    ctx = {}
    RET = i16(olol_testGameFlag(135, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L049D
        end
    -- 0481
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 1, 88, ctx))
    v41 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 1171)
    -- 0493
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(135, 1, ctx))
    -- 049D
    ::L049D::
    return RET
end

-- the function 45: the mask of the trigger 0x0012
function M.level2_inf_f45(bp, sb, ra)
    local c3, v42, v43, v44
    local ctx = {}
    -- 049F
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    c3 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0506
        end
    -- 04AE
    ctx = {}
    RET = i16(olol_testGameFlag(136, ctx))
    c3 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0506
        end
    -- 04BC
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 1, 89, ctx))
    v42 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 1230)
    -- 04CE
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 1, 97, ctx))
    v43 = M.level2_inf_sub_012F(2, -1, 1, (bp - 5), bp, 1241)
    -- 04D9
    ctx = {}
    RET = i16(olol_initAnimStruct(7, 0, 176, 34, 8, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(134, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 23, 8, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    v44 = M.level2_inf_sub_012F(2, -1, 1, (bp - 5), bp, 1271)
    -- 04F7
    ctx = {}
    RET = i16(olol_setGameFlag(136, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(13, 2, 63, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    -- 0506
    ::L0506::
    return RET
end

-- the function 74: the mask of the trigger 0x0041
function M.level2_inf_f74(bp, sb, ra)
    local c3, v45, v46
    local ctx = {}
    -- 0508
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0540
        end
    -- 0512
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L052D
        end
    -- 0519
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(189, 60, 199, 78, ctx))
    if ((RET) == 0) then
            goto L0527
        end
    -- 0524
    v45 = M.level2_inf_sub_016A((bp - 2), bp, 1318)
    -- 0526
            goto L052C
    -- 0527
    ::L0527::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 0, ctx))
    -- 052C
    ::L052C::
            goto L053F
    -- 052D
    ::L052D::
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L053A
        end
    -- 0534
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 95, ctx))
            goto L053F
    -- 053A
    ::L053A::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 94, ctx))
    -- 053F
    ::L053F::
    do
        return RET
    end
    -- 0540
    ::L0540::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c3 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0550
        end
    -- 054D
    v46 = M.level2_inf_sub_016A((bp - 2), bp, 1359)
    -- 054F
    do
        return RET
    end
    -- 0550
    ::L0550::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 106, ctx))
    return RET
end

-- the function 106: the mask of the trigger 0x4007
function M.level2_inf_f106(bp, sb, ra)
    local v47, v48, v49, v50
    local ctx = {}
    -- 0561
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0572
        end
    -- 0566
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0571
        end
    -- 056C
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0571
    ::L0571::
    do
        return RET
    end
    -- 0572
    ::L0572::
    if ((((((R[0]) == (4)) and 1 or 0))) == 0) then
            goto L0581
        end
    -- 0577
    if ((((((R[6]) == (2)) and 1 or 0))) == 0) then
            goto L0580
        end
    -- 057C
    v47 = M.level2_inf_sub_0128(1, (bp - 3), bp, 1407)
    -- 057F
    -- 0580
    ::L0580::
    do
        return RET
    end
    -- 0581
    ::L0581::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L058C
        end
    -- 0587
    v48 = M.level2_inf_sub_0128(1, (bp - 3), bp, 1418)
    -- 058A
    do
        return RET
    end
    -- 058C
    ::L058C::
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((RET) == 0) then
            goto L05BE
        end
    -- 0592
    v49 = M.level2_inf_sub_0109(8, i16((2) | (1)), 0, 0, (bp - 6), bp, 1434)
    -- 059A
    ctx = {}
    RET = i16(olol_initAnimStruct(9, 1, i16((112) + (63)), 0, 8, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 8, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 44, ctx))
            goto L05D4
    -- 05BE
    ::L05BE::
    v50 = M.level2_inf_sub_0109(10, i16((2) | (1)), 0, 1, (bp - 6), bp, 1478)
    -- 05C6
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L05D4
        end
    -- 05CF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 83, ctx))
    -- 05D4
    ::L05D4::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    return RET
end

-- the function 260: the mask of the trigger 0x0012
function M.level2_inf_f260(bp, sb, ra)
    local v51
    local ctx = {}
    -- 05DB
    v51 = M.level2_inf_sub_02A6(0, 1, 0, (bp - 6), bp, 1506)
    -- 05E2
    return RET
end

-- the function 227: the mask of the trigger 0x0012
function M.level2_inf_f227(bp, sb, ra)
    local v52
    local ctx = {}
    -- 05E5
    v52 = M.level2_inf_sub_02A6(1, 1, 0, (bp - 6), bp, 1516)
    -- 05EC
    return RET
end

-- the function 328: the mask of the trigger 0x4007
function M.level2_inf_f328(bp, sb, ra)
    local v53, v54, v55, v56
    local ctx = {}
    -- 05EF
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0600
        end
    -- 05F4
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L05FF
        end
    -- 05FA
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 05FF
    ::L05FF::
    do
        return RET
    end
    -- 0600
    ::L0600::
    if ((((((R[0]) == (4)) and 1 or 0))) == 0) then
            goto L060F
        end
    -- 0605
    if ((((((R[6]) == (0)) and 1 or 0))) == 0) then
            goto L060E
        end
    -- 060A
    v53 = M.level2_inf_sub_0128(1, (bp - 3), bp, 1549)
    -- 060D
    -- 060E
    ::L060E::
    do
        return RET
    end
    -- 060F
    ::L060F::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (2)) and 1 or 0))) == 0) then
            goto L061A
        end
    -- 0615
    v54 = M.level2_inf_sub_0128(1, (bp - 3), bp, 1560)
    -- 0618
    do
        return RET
    end
    -- 061A
    ::L061A::
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L062C
        end
    -- 0622
    v55 = M.level2_inf_sub_0109(11, i16((2) | (1)), 0, 1, (bp - 6), bp, 1578)
    -- 062A
            goto L0635
    -- 062C
    ::L062C::
    v56 = M.level2_inf_sub_0109(12, i16((2) | (1)), 0, 1, (bp - 6), bp, 1588)
    -- 0634
    -- 0635
    ::L0635::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    return RET
end

-- the function 360: the mask of the trigger 0x0041
function M.level2_inf_f360(bp, sb, ra)
    local v57, v58
    local ctx = {}
    -- 063C
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0666
        end
    -- 0644
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L064F
        end
    -- 0649
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 92, ctx))
            goto L0664
    -- 064F
    ::L064F::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 328, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 0664
    ::L0664::
    do
        return RET
    end
    -- 0666
    ::L0666::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L068A
        end
    -- 0670
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(160, 39, 184, 83, ctx))
    if ((RET) == 0) then
            goto L0684
        end
    -- 067B
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 360, ctx))
    v57 = M.level2_inf_sub_02E3((bp - 2), bp, 1667)
    -- 0683
            goto L0689
    -- 0684
    ::L0684::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 13, ctx))
    -- 0689
    ::L0689::
    do
        return RET
    end
    -- 068A
    ::L068A::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0693
        end
    -- 0690
    v58 = M.level2_inf_sub_02E3((bp - 2), bp, 1682)
    -- 0692
            goto L06A3
    -- 0693
    ::L0693::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 328, ctx))
    -- 06A3
    ::L06A3::
    return RET
end

-- the function 392: the mask of the trigger 0x0040
function M.level2_inf_f392(bp, sb, ra)
    local c27, c3, c59, c60, c61, c72, c73, c74, c75, c76, v62, v63, v64, v65, v66, v67, v68, v69, v70, v71, v77, v78, v79, v80
    local ctx = {}
    -- 06A5
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(237, 12, 263, 28, ctx))
    c59 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(237, 28, 274, 46, ctx))
    c60 = ((((c59) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(225, 46, 281, 75, ctx))
    c61 = ((((c60) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(207, 75, 287, 98, ctx))
    if ((((((c61) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L074B
        end
    -- 06DA
    ctx = {}
    RET = i16(olol_testGameFlag(41, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L073E
        end
    -- 06E2
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0735
        end
    -- 06EA
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 8, ctx))
    if ((((((RET) == (40)) and 1 or 0))) == 0) then
            goto L072C
        end
    -- 06F3
    ctx = {}
    RET = i16(olol_setGameFlag(25, 1, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    v62 = M.level2_inf_sub_00A0(2, 1, 1, 18, 0, (bp - 7), bp, 1791)
    -- 06FF
    ctx = {}
    RET = i16(olol_loadSoundFile(257, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 13, ctx))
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
    v63 = M.level2_inf_sub_0128(0, (bp - 3), bp, 1828)
    -- 0724
    ctx = {}
    RET = i16(olol_loadNewLevel(3, 526, 2, ctx))
            goto L0734
    -- 072C
    ::L072C::
    v64 = M.level2_inf_sub_00A0(2, 1, 1, 21, 0, (bp - 7), bp, 1843)
    -- 0733
    -- 0734
    ::L0734::
            goto L073D
    -- 0735
    ::L0735::
    v65 = M.level2_inf_sub_00A0(2, 1, 1, 20, 0, (bp - 7), bp, 1852)
    -- 073C
    -- 073D
    ::L073D::
            goto L0746
    -- 073E
    ::L073E::
    v66 = M.level2_inf_sub_00A0(2, 1, 1, 91, 0, (bp - 7), bp, 1861)
    -- 0745
    -- 0746
    ::L0746::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 074B
    ::L074B::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L077A
        end
    -- 0758
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    v67 = M.level2_inf_main((bp - 2), bp, 1885)
    -- 075D
    c27 = v67
    ctx = {}
    RET = i16(olol_loadSoundFile(v67, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 328, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    v68 = M.level2_inf_sub_0128(0, (bp - 3), bp, 1898)
    -- 076A
    v69 = M.level2_inf_sub_0109(12, i16((2) | (1)), 0, 1, (bp - 6), bp, 1907)
    -- 0773
    v70 = M.level2_inf_main((bp - 2), bp, 1910)
    -- 0776
    c27 = v70
    ctx = {}
    RET = i16(olol_playMusicTrack(v70, ctx))
    do
        return RET
    end
    -- 077A
    ::L077A::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 7, 132, 76, ctx))
    c3 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(132, 16, 151, 61, ctx))
    if ((((((c3) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L079F
        end
    -- 0792
    v71 = M.level2_inf_sub_00A0(2, 1, 1, 22, 0, (bp - 7), bp, 1945)
    -- 0799
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 079F
    ::L079F::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(162, 90, 187, 103, ctx))
    c3 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(153, 102, 171, 117, ctx))
    c72 = ((((c3) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(208, 81, 223, 103, ctx))
    c73 = ((((c72) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(198, 92, 214, 107, ctx))
    c74 = ((((c73) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(189, 99, 207, 113, ctx))
    c75 = ((((c74) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(180, 109, 201, 120, ctx))
    c76 = ((((c75) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(224, 99, 303, 119, ctx))
    if ((((((c76) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0801
        end
    -- 07F4
    v77 = M.level2_inf_sub_00A0(2, 1, 1, 23, 0, (bp - 7), bp, 2043)
    -- 07FB
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0801
    ::L0801::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(152, 16, 192, 56, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0827
        end
    -- 080E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 1, 24, ctx))
    v78 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 2073)
    -- 0819
    v79 = M.level2_inf_sub_00A0(2, 1, 1, 25, 0, (bp - 7), bp, 2081)
    -- 0821
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    do
        return RET
    end
    -- 0827
    ::L0827::
    v80 = M.level2_inf_sub_00A0(2, 1, 1, 26, 0, (bp - 7), bp, 2094)
    -- 082E
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 166: the mask of the trigger 0x0012
function M.level2_inf_f166(bp, sb, ra)
    local v81
    local ctx = {}
    -- 0835
    v81 = M.level2_inf_sub_02A6(3, 0, 1, (bp - 6), bp, 2108)
    -- 083C
    return RET
end

-- the function 136: the mask of the trigger 0x0100
function M.level2_inf_f136(bp, sb, ra)
    local c3
    local ctx = {}
    -- 083F
    ctx = {}
    RET = i16(olol_testGameFlag(187, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (43)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0853
        end
    -- 084E
    ctx = {}
    RET = i16(olol_setGameFlag(187, 0, ctx))
    -- 0853
    ::L0853::
    return RET
end

-- the function 261: the mask of the trigger 0x0040
function M.level2_inf_f261(bp, sb, ra)
    local ctx = {}
    -- 0855
    ctx = {}
    RET = i16(olol_testGameFlag(188, ctx))
    if ((RET) == 0) then
            goto L086A
        end
    -- 085C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 29, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(188, 0, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(3, ctx))
            goto L086F
    -- 086A
    ::L086A::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 28, ctx))
    -- 086F
    ::L086F::
    return RET
end

-- the function 232: the mask of the trigger 0x0012
function M.level2_inf_f232(bp, sb, ra)
    local c27, c3, v82
    local ctx = {}
    -- 0871
    ctx = {}
    RET = i16(olol_testGameFlag(15, ctx))
    c3 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08A3
        end
    -- 087E
    ctx = {}
    RET = i16(olol_setGameFlag(15, 1, ctx))
    ctx = {}
    RET = i16(olol_dummy1(ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 14, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(263, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_dummy1(ctx))
    v82 = M.level2_inf_main((bp - 2), bp, 2208)
    -- 08A0
    c27 = v82
    ctx = {}
    RET = i16(olol_playMusicTrack(v82, ctx))
    -- 08A3
    ::L08A3::
    return RET
end

-- the function 264: the mask of the trigger 0x0002
function M.level2_inf_f264(bp, sb, ra)
    local ctx = {}
    -- 08A5
    ctx = {}
    RET = i16(olol_testGameFlag(15, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L08BD
        end
    -- 08AD
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 232, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    -- 08BD
    ::L08BD::
    return RET
end

-- the function 13: the mask of the trigger 0x00C3
function M.level2_inf_f13(bp, sb, ra)
    local ctx = {}
    -- 08BF
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L08CF
        end
    -- 08C5
    ctx = {}
    RET = i16(olol_moveBlockObjects(13, 449, 6, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 08CF
    ::L08CF::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L08E0
        end
    -- 08D4
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L08DF
        end
    -- 08DA
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 08DF
    ::L08DF::
    do
        return RET
    end
    -- 08E0
    ::L08E0::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L08EB
        end
    -- 08E5
    ctx = {}
    RET = i16(olol_loadNewLevel(6, 449, 0, ctx))
    -- 08EB
    ::L08EB::
    return RET
end

-- the function 268: the mask of the trigger 0x0002
function M.level2_inf_f268(bp, sb, ra)
    local v83, v84
    local ctx = {}
    -- 08ED
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0920
        end
    -- 08F5
    ctx = {}
    RET = i16(olol_testGameFlag(131, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0920
        end
    -- 08FE
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(73, ctx))
    v83 = M.level2_inf_sub_012F(1, -1, 0, (bp - 5), bp, 2319)
    -- 090F
    v84 = M.level2_inf_sub_00DD(0, 74, 2, 0, (bp - 6), bp, 2326)
    -- 0916
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(131, 1, ctx))
    -- 0920
    ::L0920::
    return RET
end

-- the subroutine at 0921
function M.level2_inf_sub_0921(bp, sb, ra)
    local ctx = {}
    -- 0921
    ctx = {}
    RET = i16(olol_testGameFlag(133, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L092F
        end
    -- 092A
    ctx = {}
    RET = i16(olol_loadTimScript(0, 15, ctx))
            goto L0938
    -- 092F
    ::L092F::
    ctx = {}
    RET = i16(olol_setGameFlag(133, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 16, ctx))
    -- 0938
    ::L0938::
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    return RET
end

-- the subroutine at 0940
function M.level2_inf_sub_0940(bp, sb, ra)
    local c73, v85, v86
    local ctx = {}
    -- 0940
    ctx = {}
    RET = i16(olol_loadTimScript(0, 17, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    c73 = RET
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c73) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0968
        end
    -- 0952
    ctx = {}
    RET = i16(olol_createLevelItem(81, 0, 0, 2, 301, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(301, 713, 10, 0, 0, 1, ctx))
            goto L097B
    -- 0968
    ::L0968::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L0976
        end
    -- 096C
    ctx = {}
    RET = i16(olol_giveItem(81, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(81, 1, ctx))
            goto L097B
    -- 0976
    ::L0976::
    ctx = {}
    RET = i16(olol_createHandItem(81, 0, 0, ctx))
    -- 097B
    ::L097B::
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 241, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L099C
        end
    -- 0986
    ctx = {}
    RET = i16(olol_createLevelItem(241, 0, 0, 2, 301, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(301, 713, 10, 0, 0, 1, ctx))
    -- 099C
    ::L099C::
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(264, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(18, 0, 112, 0, 0, i16((i16((i16((i16((8) | (4))) | (1))) | (32))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(19, 1, 112, 56, 14, i16((i16((8) | (32))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(20, 2, 256, 64, 13, i16((i16((8) | (32))) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(264, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 6, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 6, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 7, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 7, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 7, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 7, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 8, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 8, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 9, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 9, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 11, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 11, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 11, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 11, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 11, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 11, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 13, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(139, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 8, 13, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 2, 15, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(21, 0, i16((112) + (88)), 24, 0, i16((i16((8) | (32))) | (128)), ctx))
    v85 = M.level2_inf_sub_00D0(22, 93, 2, 0, (bp - 6), bp, 2764)
    -- 0ACC
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    v86 = M.level2_inf_sub_0128(0, (bp - 3), bp, 2769)
    -- 0AD1
    ctx = {}
    RET = i16(olol_loadNewLevel(10, 713, 0, ctx))
    return RET
end

-- the function 300: the mask of the trigger 0x4047
function M.level2_inf_f300(bp, sb, ra)
    local c3, v87, v88, v89, v90, v91, v92, v93, v94, v95
    local ctx = {}
    -- 0ADA
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0B1C
        end
    -- 0ADF
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B1B
        end
    -- 0AE7
    ctx = {}
    RET = i16(olol_testGameFlag(132, ctx))
    c3 = ((((((((R[0]) == (2)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c3) ~= 0) and ((((((RET) ~= (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0B1B
        end
    -- 0AF9
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playDialogueTalkText(73, ctx))
    v87 = M.level2_inf_sub_012F(1, -1, 0, (bp - 5), bp, 2826)
    -- 0B0A
    v88 = M.level2_inf_sub_00DD(3, 75, 2, 0, (bp - 6), bp, 2833)
    -- 0B11
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(132, 1, ctx))
    -- 0B1B
    ::L0B1B::
    do
        return RET
    end
    -- 0B1C
    ::L0B1C::
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0B27
        end
    -- 0B21
    v89 = M.level2_inf_sub_033E(-1, 28, (bp - 4), bp, 2853)
    -- 0B25
    do
        return RET
    end
    -- 0B27
    ::L0B27::
    if ((((((R[0]) == (4)) and 1 or 0))) == 0) then
            goto L0B37
        end
    -- 0B2C
    if ((((((R[6]) == (0)) and 1 or 0))) == 0) then
            goto L0B36
        end
    -- 0B31
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    v90 = M.level2_inf_sub_0128(1, (bp - 3), bp, 2869)
    -- 0B35
    -- 0B36
    ::L0B36::
    do
        return RET
    end
    -- 0B37
    ::L0B37::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L0B43
        end
    -- 0B3D
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    v91 = M.level2_inf_sub_0128(1, (bp - 3), bp, 2881)
    -- 0B41
    do
        return RET
    end
    -- 0B43
    ::L0B43::
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B9A
        end
    -- 0B4B
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(23, 1, 216, 0, 15, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 5, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(24, 0, 112, 53, 10, i16((8) | (128)), ctx))
    v92 = M.level2_inf_sub_0109(25, 1, 0, 0, (bp - 6), bp, 2933)
    -- 0B75
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(133, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 16, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    v93 = M.level2_inf_sub_0921((bp - 2), bp, 2967)
    -- 0B97
    v94 = M.level2_inf_sub_0940((bp - 2), bp, 2969)
    -- 0B99
            goto L0BA3
    -- 0B9A
    ::L0B9A::
    v95 = M.level2_inf_sub_0109(26, i16((2) | (1)), 0, 1, (bp - 6), bp, 2978)
    -- 0BA2
    -- 0BA3
    ::L0BA3::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    return RET
end

-- the function 301: the mask of the trigger 0x0041
function M.level2_inf_f301(bp, sb, ra)
    local c3, v96, v97
    local ctx = {}
    -- 0BAA
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0BBA
        end
    -- 0BAF
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 300, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 0BBA
    ::L0BBA::
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0BED
        end
    -- 0BC2
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(230, 19, 287, 39, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0BD1
        end
    -- 0BCF
    v96 = M.level2_inf_sub_0940((bp - 2), bp, 3025)
    -- 0BD1
    ::L0BD1::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(146, 58, 174, 67, ctx))
    c3 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(131, 67, 193, 83, ctx))
    if ((((((c3) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0BEC
        end
    -- 0BEA
    v97 = M.level2_inf_sub_0921((bp - 2), bp, 3052)
    -- 0BEC
    ::L0BEC::
            goto L0BF2
    -- 0BED
    ::L0BED::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 35, ctx))
    -- 0BF2
    ::L0BF2::
    return RET
end

-- the function 99: the mask of the trigger 0x4001
function M.level2_inf_f99(bp, sb, ra)
    local v100, v101, v102, v103, v98, v99
    local ctx = {}
    -- 0BF4
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (3)) and 1 or 0))) == 0) then
            goto L0BFF
        end
    -- 0BFA
    v98 = M.level2_inf_sub_0128(1, (bp - 3), bp, 3069)
    -- 0BFD
    do
        return RET
    end
    -- 0BFF
    ::L0BFF::
    ctx = {}
    RET = i16(olol_testGameFlag(35, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0C09
        end
    -- 0C07
    do
        return RET
    end
    -- 0C09
    ::L0C09::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 0C0E
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(27, 1, 145, 35, 12, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(28, 2, 208, 37, 11, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 2, 3, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 1, 9, 11, 0, 2, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 2, 12, 13, 2, 3, 20, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 3, 14, 16, 0, 4, 10, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 4, 1, 2, 3, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 5, 3, 1, 10, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 1, 6, 9, 2, 2, 10, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 2, 1, 5, 5, 0, 10, 1, -1, 0, ctx))
    v99 = M.level2_inf_sub_0109(29, 1, 1, 0, (bp - 6), bp, 3213)
    -- 0C8D
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 1, 56, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(3, 53, 54, 55, ctx))
    R[7] = i16(0)
    -- 0CA5
    ::L0CA5::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0CAF
        end
    -- 0CAA
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L0CA5
    -- 0CAF
    ::L0CAF::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0CBF
        end
    -- 0CB4
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    v100 = M.level2_inf_sub_0128(1, (bp - 3), bp, 3261)
    -- 0CBD
    do
        return RET
    end
    -- 0CBF
    ::L0CBF::
    ctx = {}
    RET = i16(olol_setGameFlag(35, 1, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 9, 7, 3, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 5, 3, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0D08
        end
    -- 0CE4
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) > (RET)) and 1 or 0))) == 0) then
            goto L0D05
        end
    -- 0CEE
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    v101 = M.level2_inf_sub_0128(0, (bp - 3), bp, 3314)
    -- 0CF2
    ctx = {}
    RET = i16(olol_setGameFlag(38, 1, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(5, 260, 3, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(2, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(3, ctx))
    do
        return RET
    end
    -- 0D05
    ::L0D05::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(38, ctx))
    -- 0D08
    ::L0D08::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0D10
        end
    -- 0D0D
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playDialogueTalkText(36, ctx))
    -- 0D10
    ::L0D10::
    ctx = {}
    RET = i16(olol_changeMonsterStat(2, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_changeMonsterStat(3, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(189, ctx))
    if ((RET) == 0) then
            goto L0D2E
        end
    -- 0D21
    ctx = {}
    ctx[1] = 1
    ctx[2] = 3
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(97, 192, 64, 1, 1, 0, 7, ctx))
    -- 0D2E
    ::L0D2E::
    v102 = M.level2_inf_sub_012F(2, -1, 1, (bp - 5), bp, 3379)
    -- 0D33
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    v103 = M.level2_inf_sub_0128(1, (bp - 3), bp, 3384)
    -- 0D38
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    return RET
end

-- the function 98: the mask of the trigger 0x0001
function M.level2_inf_f98(bp, sb, ra)
    local ctx = {}
    -- 0D3E
    ctx = {}
    RET = i16(olol_testGameFlag(35, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0D47
        end
    -- 0D46
    do
        return RET
    end
    -- 0D47
    ::L0D47::
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 99, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    return RET
end

-- the function 96: the mask of the trigger 0x00C3
function M.level2_inf_f96(bp, sb, ra)
    local ctx = {}
    -- 0D5E
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0D6E
        end
    -- 0D64
    ctx = {}
    RET = i16(olol_moveBlockObjects(96, 260, 5, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0D6E
    ::L0D6E::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0D8E
        end
    -- 0D73
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (3)) and 1 or 0))) == 0) then
            goto L0D8E
        end
    -- 0D79
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 97, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    do
        return RET
    end
    -- 0D8E
    ::L0D8E::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0D9F
        end
    -- 0D93
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L0D9E
        end
    -- 0D99
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0D9E
    ::L0D9E::
    do
        return RET
    end
    -- 0D9F
    ::L0D9F::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L0DAB
        end
    -- 0DA5
    ctx = {}
    RET = i16(olol_loadNewLevel(5, 260, 3, ctx))
    -- 0DAB
    ::L0DAB::
    return RET
end

-- the function 76: the mask of the trigger 0x0040
function M.level2_inf_f76(bp, sb, ra)
    local v104
    local ctx = {}
    -- 0DAD
    v104 = M.level2_inf_sub_033E(1, 57, (bp - 4), bp, 3505)
    -- 0DB1
    return RET
end

-- the function 176: the mask of the trigger 0x0040
function M.level2_inf_f176(bp, sb, ra)
    local v105
    local ctx = {}
    -- 0DB4
    v105 = M.level2_inf_sub_033E(3, 57, (bp - 4), bp, 3512)
    -- 0DB8
    return RET
end

-- the function 193: the mask of the trigger 0x0040
function M.level2_inf_f193(bp, sb, ra)
    local v106
    local ctx = {}
    -- 0DBB
    v106 = M.level2_inf_sub_033E(1, 57, (bp - 4), bp, 3519)
    -- 0DBF
    return RET
end

-- the function 270: the mask of the trigger 0x0040
function M.level2_inf_f270(bp, sb, ra)
    local v107
    local ctx = {}
    -- 0DC2
    v107 = M.level2_inf_sub_033E(0, 40, (bp - 4), bp, 3526)
    -- 0DC6
    return RET
end

-- the function 104: the mask of the trigger 0x0040
function M.level2_inf_f104(bp, sb, ra)
    local v108
    local ctx = {}
    -- 0DC9
    v108 = M.level2_inf_sub_033E(3, 40, (bp - 4), bp, 3533)
    -- 0DCD
    return RET
end

-- the function 70: the mask of the trigger 0x0040
function M.level2_inf_f70(bp, sb, ra)
    local v109
    local ctx = {}
    -- 0DD0
    v109 = M.level2_inf_sub_033E(-1, 28, (bp - 4), bp, 3540)
    -- 0DD4
    return RET
end

-- the function 132: the mask of the trigger 0x0040
function M.level2_inf_f132(bp, sb, ra)
    local v110
    local ctx = {}
    -- 0DD7
    v110 = M.level2_inf_sub_033E(2, 41, (bp - 4), bp, 3547)
    -- 0DDB
    return RET
end

-- the function 239: the mask of the trigger 0x0040
function M.level2_inf_f239(bp, sb, ra)
    local v111
    local ctx = {}
    -- 0DDE
    v111 = M.level2_inf_sub_0350(3, 58, 190, 218, 59, (bp - 7), bp, 3559)
    -- 0DE7
    return RET
end

-- the function 71: the mask of the trigger 0x0040
function M.level2_inf_f71(bp, sb, ra)
    local v112
    local ctx = {}
    -- 0DEA
    v112 = M.level2_inf_sub_0350(2, 58, 191, 217, 59, (bp - 7), bp, 3571)
    -- 0DF3
    return RET
end

-- the function 141: the mask of the trigger 0x0002
function M.level2_inf_f141(bp, sb, ra)
    local c27, c3, v113, v114, v115, v116, v117
    local ctx = {}
    -- 0DF6
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    c3 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(70, ctx))
    if ((((((c3) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0E6D
        end
    -- 0E05
    ctx = {}
    RET = i16(olol_testGameFlag(35, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0E1F
        end
    -- 0E0D
    ctx = {}
    RET = i16(olol_setGameFlag(14, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(35, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(38, 1, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(2, ctx))
    ctx = {}
    RET = i16(olol_suspendMonster(3, ctx))
    -- 0E1F
    ::L0E1F::
    ctx = {}
    RET = i16(olol_loadSoundFile(270, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(70, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 30, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(270, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    v113 = M.level2_inf_main((bp - 2), bp, 3637)
    -- 0E35
    c27 = v113
    ctx = {}
    RET = i16(olol_loadSoundFile(v113, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    v114 = M.level2_inf_main((bp - 2), bp, 3650)
    -- 0E42
    c27 = v114
    ctx = {}
    RET = i16(olol_playMusicTrack(v114, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 1, 70, ctx))
    v115 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 3664)
    -- 0E50
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(3, 1, 71, ctx))
    v116 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 3676)
    -- 0E5C
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 1, 72, ctx))
    v117 = M.level2_inf_sub_012F(1, -1, 1, (bp - 5), bp, 3688)
    -- 0E68
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_enableSysTimer(ctx))
    -- 0E6D
    ::L0E6D::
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
    { name = "level2_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level2_inf_sub_0010", kind = "subroutine", index = 16, formals = 8, frame = 3 },
    { name = "level2_inf_sub_004E", kind = "subroutine", index = 78, formals = 3, frame = 3 },
    { name = "level2_inf_sub_00A0", kind = "subroutine", index = 160, formals = 5, frame = 3 },
    { name = "level2_inf_sub_00B7", kind = "subroutine", index = 183, formals = 6, frame = 3 },
    { name = "level2_inf_sub_00D0", kind = "subroutine", index = 208, formals = 4, frame = 3 },
    { name = "level2_inf_sub_00DD", kind = "subroutine", index = 221, formals = 4, frame = 3 },
    { name = "level2_inf_sub_00FD", kind = "subroutine", index = 253, formals = 2, frame = 3 },
    { name = "level2_inf_sub_0109", kind = "subroutine", index = 265, formals = 4, frame = 3 },
    { name = "level2_inf_sub_0128", kind = "subroutine", index = 296, formals = 1, frame = 3 },
    { name = "level2_inf_sub_012F", kind = "subroutine", index = 303, formals = 3, frame = 3 },
    { name = "level2_inf_sub_016A", kind = "subroutine", index = 362, formals = 0, frame = 3 },
    { name = "level2_inf_sub_01F4", kind = "subroutine", index = 500, formals = 1, frame = 3 },
    { name = "level2_inf_sub_02A6", kind = "subroutine", index = 678, formals = 3, frame = 3 },
    { name = "level2_inf_sub_02E3", kind = "subroutine", index = 739, formals = 0, frame = 3 },
    { name = "level2_inf_sub_033E", kind = "subroutine", index = 830, formals = 2, frame = 3 },
    { name = "level2_inf_sub_0350", kind = "subroutine", index = 848, formals = 5, frame = 3 },
    { name = "level2_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level2_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level2_inf_sub_0413", kind = "subroutine", index = 1043, formals = 0, frame = 3 },
    { name = "level2_inf_f77", kind = "function", index = 77, formals = 0, frame = 3 },
    { name = "level2_inf_f109", kind = "function", index = 109, formals = 0, frame = 3 },
    { name = "level2_inf_f138", kind = "function", index = 138, formals = 0, frame = 3 },
    { name = "level2_inf_f170", kind = "function", index = 170, formals = 0, frame = 3 },
    { name = "level2_inf_f45", kind = "function", index = 45, formals = 0, frame = 3 },
    { name = "level2_inf_f74", kind = "function", index = 74, formals = 0, frame = 3 },
    { name = "level2_inf_f106", kind = "function", index = 106, formals = 0, frame = 3 },
    { name = "level2_inf_f260", kind = "function", index = 260, formals = 0, frame = 3 },
    { name = "level2_inf_f227", kind = "function", index = 227, formals = 0, frame = 3 },
    { name = "level2_inf_f328", kind = "function", index = 328, formals = 0, frame = 3 },
    { name = "level2_inf_f360", kind = "function", index = 360, formals = 0, frame = 3 },
    { name = "level2_inf_f392", kind = "function", index = 392, formals = 0, frame = 3 },
    { name = "level2_inf_f166", kind = "function", index = 166, formals = 0, frame = 3 },
    { name = "level2_inf_f136", kind = "function", index = 136, formals = 0, frame = 3 },
    { name = "level2_inf_f261", kind = "function", index = 261, formals = 0, frame = 3 },
    { name = "level2_inf_f232", kind = "function", index = 232, formals = 0, frame = 3 },
    { name = "level2_inf_f264", kind = "function", index = 264, formals = 0, frame = 3 },
    { name = "level2_inf_f13", kind = "function", index = 13, formals = 0, frame = 3 },
    { name = "level2_inf_f268", kind = "function", index = 268, formals = 0, frame = 3 },
    { name = "level2_inf_sub_0921", kind = "subroutine", index = 2337, formals = 0, frame = 3 },
    { name = "level2_inf_sub_0940", kind = "subroutine", index = 2368, formals = 0, frame = 3 },
    { name = "level2_inf_f300", kind = "function", index = 300, formals = 0, frame = 3 },
    { name = "level2_inf_f301", kind = "function", index = 301, formals = 0, frame = 3 },
    { name = "level2_inf_f99", kind = "function", index = 99, formals = 0, frame = 3 },
    { name = "level2_inf_f98", kind = "function", index = 98, formals = 0, frame = 3 },
    { name = "level2_inf_f96", kind = "function", index = 96, formals = 0, frame = 3 },
    { name = "level2_inf_f76", kind = "function", index = 76, formals = 0, frame = 3 },
    { name = "level2_inf_f176", kind = "function", index = 176, formals = 0, frame = 3 },
    { name = "level2_inf_f193", kind = "function", index = 193, formals = 0, frame = 3 },
    { name = "level2_inf_f270", kind = "function", index = 270, formals = 0, frame = 3 },
    { name = "level2_inf_f104", kind = "function", index = 104, formals = 0, frame = 3 },
    { name = "level2_inf_f70", kind = "function", index = 70, formals = 0, frame = 3 },
    { name = "level2_inf_f132", kind = "function", index = 132, formals = 0, frame = 3 },
    { name = "level2_inf_f239", kind = "function", index = 239, formals = 0, frame = 3 },
    { name = "level2_inf_f71", kind = "function", index = 71, formals = 0, frame = 3 },
    { name = "level2_inf_f141", kind = "function", index = 141, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "GUARD",
    "GUARD4",
    "GUARD5",
    "LYNN.CPS",
    "LYNN1",
    "LYNN2",
    "LYNN3",
    "MELTDOWN",
    "KEEPBRN.CPS",
    "KEEPBRN",
    "KEEP.CPS",
    "MARINA_D.CPS",
    "MARINA2.CPS",
    "BOAT",
    "SCOTIA1",
    "VICTOR7",
    "VICTOR6",
    "VICTOR5",
    "DOM",
    "WATER",
    "WATER2",
    "DMPOINT",
    "DOM1",
    "VICBUSH2",
    "VICBUSH1",
    "VICBUSH.CPS",
    "VICBUSH1.CPS",
    "THUGCMP1",
    "THUGCMP2",
    "THUGCMP.CPS",
    "TIM1",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [77] = 256,
    [109] = 256,
    [138] = 2,
    [170] = 2,
    [45] = 18,
    [74] = 65,
    [106] = 16391,
    [260] = 18,
    [227] = 18,
    [328] = 16391,
    [360] = 65,
    [392] = 64,
    [166] = 18,
    [136] = 256,
    [261] = 64,
    [232] = 18,
    [264] = 2,
    [13] = 195,
    [268] = 2,
    [300] = 16455,
    [301] = 65,
    [99] = 16385,
    [98] = 1,
    [96] = 195,
    [76] = 64,
    [176] = 64,
    [193] = 64,
    [270] = 64,
    [104] = 64,
    [70] = 64,
    [132] = 64,
    [239] = 64,
    [71] = 64,
    [141] = 2,
}

return M
