-- Lands of Lore: the script LEVEL8.INF (the pack L08.PAK)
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
function M.level8_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L0039
        end
    -- 0004
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    if ((RET) == 0) then
            goto L002D
        end
    -- 0008
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L001F
        end
    -- 0010
    ctx = {}
    RET = i16(olol_createLevelItem(241, 0, 0, 8, 156, 128, 128, 0, ctx))
            goto L002C
    -- 001F
    ::L001F::
    ctx = {}
    RET = i16(olol_createLevelItem(241, 0, 0, 8, 253, 64, 128, 0, ctx))
    -- 002C
    ::L002C::
            goto L0038
    -- 002D
    ::L002D::
    ctx = {}
    RET = i16(olol_giveItem(241, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(241, 0, ctx))
    -- 0038
    ::L0038::
            goto L003F
    -- 0039
    ::L0039::
    ctx = {}
    RET = i16(olol_createHandItem(241, 0, 0, ctx))
    -- 003F
    ::L003F::
    return RET
end

-- the subroutine at 0040
function M.level8_inf_sub_0040(bp, sb, ra)
    local ctx = {}
    -- 0040
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 47, ctx))
    return RET
end

-- the subroutine at 0046
function M.level8_inf_sub_0046(bp, sb, ra)
    local ctx = {}
    -- 0046
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(2, ctx))
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(2, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(2, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the subroutine at 0063
function M.level8_inf_sub_0063(bp, sb, ra)
    local c2, v1, v3, v4, v5, v6
    local ctx = {}
    -- 0063
    ctx = {}
    RET = i16(olol_loadSoundFile(275, ctx))
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(0, 1, 216, 56, 70, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 2, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 2, 147, 24, 5, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 3, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(2, 3, 75, 51, 5, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 1, 5, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(1, 4, 147, 24, 5, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 0, 4, 4, 0, 1, 401, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 1, 5, 5, 0, 0, 199, 1, -1, 0, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(3, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 0, 0, 320, 128, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(275, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(1, 1, 1, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(60, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L013B
        end
    -- 010E
    ctx = {}
    RET = i16(olol_testGameFlag(62, ctx))
    if ((RET) == 0) then
            goto L0123
        end
    -- 0114
    ctx = {}
    RET = i16(olol_loadTimScript(0, 4, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    v1 = M.level8_inf_sub_03E6((bp - 2), bp, 289)
    -- 0121
    do
        return RET
    end
    -- 0123
    ::L0123::
    ctx = {}
    RET = i16(olol_testGameFlag(309, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L013A
        end
    -- 012B
    ctx = {}
    RET = i16(olol_loadTimScript(0, 5, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(63, 1, ctx))
    -- 013A
    ::L013A::
            goto L02C4
    -- 013B
    ::L013B::
    ctx = {}
    RET = i16(olol_testGameFlag(61, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L023D
        end
    -- 0142
    ctx = {}
    RET = i16(olol_copyRegion(104, 0, 104, 0, 130, 110, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(4, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(6, 0, 248, 40, 0, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(116, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 8, 6, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(4, ctx))
    if ((RET) == 0) then
            goto L017F
        end
    -- 0174
    ctx = {}
    RET = i16(olol_loadTimScript(0, 7, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    -- 017F
    ::L017F::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 2, 23, ctx))
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 36, -1, -1, ctx))
    R[7] = i16(0)
    -- 018C
    ::L018C::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0196
        end
    -- 0191
    ctx = {}
    RET = i16(olol_update(ctx))
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
            goto L018C
    -- 0196
    ::L0196::
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(3, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 8, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 51, 0, ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 246, 0, ctx))
    if ((((((c2) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L01CD
        end
    -- 01B4
    ctx = {}
    RET = i16(olol_setGameFlag(61, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(60, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
            goto L023D
    -- 01CD
    ::L01CD::
    ctx = {}
    RET = i16(olol_copyRegion(104, 0, 104, 0, 130, 110, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(3, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(4, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 9, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(104, 0, 104, 0, 130, 110, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(4, ctx))
    if ((RET) == 0) then
            goto L021B
        end
    -- 0210
    ctx = {}
    RET = i16(olol_loadTimScript(0, 10, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    -- 021B
    ::L021B::
    ctx = {}
    RET = i16(olol_copyRegion(104, 0, 104, 0, 130, 110, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 11, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    v3 = M.level8_inf_main((bp - 2), bp, 563)
    -- 0233
    ctx = {}
    RET = i16(olol_addRemoveCharacter(-4, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(67, 1, ctx))
    v4 = M.level8_inf_sub_03E6((bp - 2), bp, 572)
    -- 023C
    do
        return RET
    end
    -- 023D
    ::L023D::
    ctx = {}
    RET = i16(olol_testGameFlag(60, ctx))
    if ((RET) == 0) then
            goto L02C4
        end
    -- 0243
    ctx = {}
    RET = i16(olol_copyRegion(104, 0, 104, 0, 130, 110, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(1, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(2, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(4, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(6, 0, 248, 40, 0, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(116, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 8, 6, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(3, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 12, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(104, 0, 104, 0, 130, 110, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(4, ctx))
    if ((RET) == 0) then
            goto L02A9
        end
    -- 029E
    ctx = {}
    RET = i16(olol_loadTimScript(0, 10, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    -- 02A9
    ::L02A9::
    ctx = {}
    RET = i16(olol_loadTimScript(0, 11, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    v5 = M.level8_inf_main((bp - 2), bp, 698)
    -- 02BA
    ctx = {}
    RET = i16(olol_addRemoveCharacter(-4, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(67, 1, ctx))
    v6 = M.level8_inf_sub_03E6((bp - 2), bp, 707)
    -- 02C3
    do
        return RET
    end
    -- 02C4
    ::L02C4::
    ctx = {}
    RET = i16(olol_drawExitButton(1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(13, 0, 168, 104, 300, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 2, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    return RET
end

-- the subroutine at 02E6
function M.level8_inf_sub_02E6(bp, sb, ra)
    local ctx = {}
    -- 02E6
    ctx = {}
    RET = i16(olol_setGameFlag(62, 1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 255, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(14, 0, 112, 80, 8, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 20, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(15, 1, i16((112) + (136)), 80, 13, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(1, 0, 1, 20, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(16, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(60, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L036B
        end
    -- 0342
    ctx = {}
    RET = i16(olol_initAnimStruct(17, 2, i16((112) + (56)), 24, 8, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 0, 1, 9, 0, 1, 0, 1, 117, 3, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(2, 1, 100, 100, 0, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(2, 0, ctx))
    -- 036B
    ::L036B::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(1, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 1, 1, 1, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(60, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L038C
        end
    -- 0387
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 1, 17, ctx))
    -- 038C
    ::L038C::
    return RET
end

-- the subroutine at 038D
function M.level8_inf_sub_038D(a1, a2, bp, sb, ra)
    local c7
    local ctx = {}
    -- 038D
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c7 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c7) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03B5
        end
    -- 039D
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (35)) and 1 or 0))) == 0) then
            goto L03B1
        end
    -- 03A6
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 36, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 03B1
    ::L03B1::
    RET = i16(1)
    do
        return RET
    end
    -- 03B5
    ::L03B5::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (36)) and 1 or 0))) == 0) then
            goto L03C9
        end
    -- 03BE
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 35, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 03C9
    ::L03C9::
    RET = i16(0)
    return RET
end

-- the subroutine at 03CD
function M.level8_inf_sub_03CD(bp, sb, ra)
    local v8
    local ctx = {}
    -- 03CD
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 254, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 1, ctx))
    v8 = M.level8_inf_sub_0063((bp - 2), bp, 997)
    -- 03E5
    return RET
end

-- the subroutine at 03E6
function M.level8_inf_sub_03E6(bp, sb, ra)
    local ctx = {}
    -- 03E6
    ctx = {}
    RET = i16(olol_loadSoundFile(272, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(1, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(309, 1, ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0408
        end
    -- 03FC
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 156, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 1, ctx))
            goto L0413
    -- 0408
    ::L0408::
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 253, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 1, ctx))
    -- 0413
    ::L0413::
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(272, ctx))
    return RET
end

-- the subroutine at 0420
function M.level8_inf_sub_0420(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 0420
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L042F
        end
    -- 0426
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 042F
    ::L042F::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L044E
        end
    -- 0439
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
            goto L0463
    -- 044E
    ::L044E::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L045E
        end
    -- 0453
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L0463
    -- 045E
    ::L045E::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0463
    ::L0463::
    return RET
end

-- the subroutine at 0464
function M.level8_inf_sub_0464(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(1124)
    local c10, c7, c9
    local ctx = {}
    -- 0464
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L0471
        end
    -- 046D
    RET = i16(0)
    do
        return RET
    end
    -- 0471
    ::L0471::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c9 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L058A
        end
    -- 047D
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c9) == (53)) and 1 or 0))) ~= 0) or ((((((c9) == (73)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0541
        end
    -- 048F
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L04DB
        end
    -- 0495
    if ((a4) == 0) then
            goto L04CE
        end
    -- 0498
    c10 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L04BA
        end
    -- 04A1
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c9) == (53)) and 1 or 0))) == 0) then
            goto L04AF
        end
    -- 04A9
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
            goto L04B4
    -- 04AF
    ::L04AF::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    -- 04B4
    ::L04B4::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L04C9
    -- 04BA
    ::L04BA::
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
    -- 04C9
    ::L04C9::
    RET = i16(0)
    do
        return RET
    end
    -- 04CE
    ::L04CE::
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
    -- 04DB
    ::L04DB::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L04FD
        end
    -- 04E0
    c10 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c9) == (53)) and 1 or 0))) == 0) then
            goto L04EF
        end
    -- 04E9
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
            goto L04F4
    -- 04EF
    ::L04EF::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    -- 04F4
    ::L04F4::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 04FD
    ::L04FD::
    c10 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L0511
        end
    -- 0507
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0511
    ::L0511::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c9) == (53)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L052C
        end
    -- 0521
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0532
    -- 052C
    ::L052C::
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    -- 0532
    ::L0532::
    if ((((((0) < (c10)) and 1 or 0))) == 0) then
            goto L053C
        end
    -- 0537
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 053C
    ::L053C::
    RET = i16(0)
    do
        return RET
    end
    -- 0541
    ::L0541::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0550
        end
    -- 0546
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
    -- 0550
    ::L0550::
    c10 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0571
        end
    -- 055B
    if ((((((c9) == (72)) and 1 or 0))) == 0) then
            goto L0567
        end
    -- 0560
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L056D
    -- 0567
    ::L0567::
    ctx = {}
    ctx[1] = c10
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 056D
    ::L056D::
    RET = i16(0)
    do
        return RET
    end
    -- 0571
    ::L0571::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L057E
        end
    -- 0578
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L0585
    -- 057E
    ::L057E::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 0585
    ::L0585::
    RET = i16(R[7])
    do
        return RET
    end
    -- 058A
    ::L058A::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0602
        end
    -- 0590
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0602
        end
    -- 0599
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L05D8
        end
    -- 05A6
    if ((((((c9) == (53)) and 1 or 0))) == 0) then
            goto L05C9
        end
    -- 05AB
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L05BF
        end
    -- 05B0
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L05C8
    -- 05BF
    ::L05BF::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 73, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 05C8
    ::L05C8::
            goto L05D7
    -- 05C9
    ::L05C9::
    if ((((((c9) == (72)) and 1 or 0))) == 0) then
            goto L05D7
        end
    -- 05CE
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 05D7
    ::L05D7::
            goto L05E4
    -- 05D8
    ::L05D8::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 05E4
    ::L05E4::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c7 = ((((RET) ~= (53)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L05FF
        end
    -- 05F5
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L0602
    -- 05FF
    ::L05FF::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 0602
    ::L0602::
    RET = i16(0)
    return RET
end

-- the subroutine at 0608
function M.level8_inf_sub_0608(bp, sb, ra)
    local c11, c7, v12
    local ctx = {}
    -- 0608
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c7 = ((((((((R[0]) == (64)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(277, 0, ctx))
    c11 = ((((c7) ~= 0) and ((((((RET) == (53)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(2, ctx))
    if ((((((c11) ~= 0) and ((((((-1) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L062C
        end
    -- 0623
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 5, ctx))
    if ((RET) == 0) then
            goto L062C
        end
    -- 062B
    do
        return RET
    end
    -- 062C
    ::L062C::
    v12 = M.level8_inf_sub_0464(277, 0, 171, 1, -15, 0, 3, 4, 992, -1, (bp - 12), bp, 1595)
    -- 063B
    R[7] = i16(v12)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L064A
        end
    -- 0643
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    do
        return RET
    end
    -- 064A
    ::L064A::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0655
        end
    -- 064F
    ctx = {}
    RET = i16(olol_createHandItem(95, 0, 0, ctx))
    do
        return RET
    end
    -- 0655
    ::L0655::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0660
        end
    -- 065A
    ctx = {}
    RET = i16(olol_createHandItem(163, 0, 0, ctx))
    -- 0660
    ::L0660::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L066B
        end
    -- 0665
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    -- 066B
    ::L066B::
    return RET
end

-- the subroutine at 066C
function M.level8_inf_sub_066C(bp, sb, ra)
    local c11, c7, v13
    local ctx = {}
    -- 066C
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c7 = ((((((((R[0]) == (64)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(440, 3, ctx))
    c11 = ((((c7) ~= 0) and ((((((RET) == (53)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(2, ctx))
    if ((((((c11) ~= 0) and ((((((-1) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0690
        end
    -- 0687
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 8, ctx))
    if ((RET) == 0) then
            goto L0690
        end
    -- 068F
    do
        return RET
    end
    -- 0690
    ::L0690::
    v13 = M.level8_inf_sub_0464(440, 3, 171, 1, -15, 0, 3, 4, 993, -1, (bp - 12), bp, 1695)
    -- 069F
    R[7] = i16(v13)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L06AE
        end
    -- 06A7
    ctx = {}
    RET = i16(olol_createHandItem(243, 11, 0, ctx))
    do
        return RET
    end
    -- 06AE
    ::L06AE::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L06B9
        end
    -- 06B3
    ctx = {}
    RET = i16(olol_createHandItem(96, 0, 0, ctx))
    do
        return RET
    end
    -- 06B9
    ::L06B9::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L06C4
        end
    -- 06BE
    ctx = {}
    RET = i16(olol_createHandItem(163, 0, 0, ctx))
    -- 06C4
    ::L06C4::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L06CF
        end
    -- 06C9
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    -- 06CF
    ::L06CF::
    return RET
end

-- the subroutine at 06D0
function M.level8_inf_sub_06D0(bp, sb, ra)
    local c11, c7, v14
    local ctx = {}
    -- 06D0
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    c7 = ((((((((R[0]) == (64)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_getWallType(501, 1, ctx))
    c11 = ((((c7) ~= 0) and ((((((RET) == (53)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(2, ctx))
    if ((((((c11) ~= 0) and ((((((-1) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L06F4
        end
    -- 06EB
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 11, ctx))
    if ((RET) == 0) then
            goto L06F4
        end
    -- 06F3
    do
        return RET
    end
    -- 06F4
    ::L06F4::
    v14 = M.level8_inf_sub_0464(501, 1, 171, 1, -5, 1, 2, 4, 994, -1, (bp - 12), bp, 1795)
    -- 0703
    R[7] = i16(v14)
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0712
        end
    -- 070B
    ctx = {}
    RET = i16(olol_createHandItem(170, 11, 0, ctx))
    do
        return RET
    end
    -- 0712
    ::L0712::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L071E
        end
    -- 0717
    ctx = {}
    RET = i16(olol_createHandItem(217, 0, 0, ctx))
    do
        return RET
    end
    -- 071E
    ::L071E::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0729
        end
    -- 0723
    ctx = {}
    RET = i16(olol_createHandItem(129, 0, 0, ctx))
    -- 0729
    ::L0729::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0734
        end
    -- 072E
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    -- 0734
    ::L0734::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level8_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 0736
    ctx = {}
    RET = i16(olol_testGameFlag(46, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0745
        end
    -- 073E
    ctx = {}
    RET = i16(olol_pitDrop(1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(46, 0, ctx))
    -- 0745
    ::L0745::
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(272, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level8_inf_f1025(bp, sb, ra)
    local c15, c16, c17, c18, c19, c20
    local ctx = {}
    -- 0751
    ctx = {}
    RET = i16(olol_testGameFlag(130, ctx))
    if ((RET) == 0) then
            goto L0772
        end
    -- 0758
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c15 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(268, 128, 128, 2, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(130, 0, ctx))
            goto L0777
    -- 0772
    ::L0772::
    ctx = {}
    RET = i16(olol_setGameFlag(130, 0, ctx))
    -- 0777
    ::L0777::
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c15 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(119, 128, 64, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c16 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(119, 128, 192, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(278, 64, 192, 2, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c18 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(278, 192, 192, 2, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(472, 64, 192, 2, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c20 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(472, 192, 192, 2, 1, i16((RET) - (1)), 4, ctx))
    return RET
end

-- the function 209: the mask of the trigger 0x0002
function M.level8_inf_f209(bp, sb, ra)
    local ctx = {}
    -- 07EC
    ctx = {}
    RET = i16(olol_setWallType(32, 2, 1, ctx))
    return RET
end

-- the function 592: the mask of the trigger 0x0002
function M.level8_inf_f592(bp, sb, ra)
    local ctx = {}
    -- 07F3
    ctx = {}
    RET = i16(olol_setWallType(32, 2, 2, ctx))
    return RET
end

-- the function 207: the mask of the trigger 0x0083
function M.level8_inf_f207(bp, sb, ra)
    local v21
    local ctx = {}
    -- 07FA
    v21 = M.level8_inf_sub_0420(207, 208, 3, 7, 206, (bp - 7), bp, 2052)
    -- 0804
    return RET
end

-- the function 81: the mask of the trigger 0x0040
function M.level8_inf_f81(bp, sb, ra)
    local ctx = {}
    -- 0807
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0816
        end
    -- 080F
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 37, ctx))
    do
        return RET
    end
    -- 0816
    ::L0816::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (245)) and 1 or 0))) == 0) then
            goto L082B
        end
    -- 0820
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    do
        return RET
    end
    -- 082B
    ::L082B::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (169)) and 1 or 0))) == 0) then
            goto L0853
        end
    -- 0835
    ctx = {}
    RET = i16(olol_getWallFlags(172, 1, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0846
        end
    -- 0841
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 37, ctx))
    -- 0846
    ::L0846::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(114, -1, 0, ctx))
            goto L085B
    -- 0853
    ::L0853::
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 39, ctx))
    -- 085B
    ::L085B::
    return RET
end

-- the function 366: the mask of the trigger 0x0002
function M.level8_inf_f366(bp, sb, ra)
    local v22
    local ctx = {}
    -- 085D
    v22 = M.level8_inf_sub_0046((bp - 2), bp, 2143)
    -- 085F
    return RET
end

-- the function 335: the mask of the trigger 0x0040
function M.level8_inf_f335(bp, sb, ra)
    local ctx = {}
    -- 0861
    ctx = {}
    RET = i16(olol_getWallType(368, 3, ctx))
    if ((((((RET) ~= (45)) and 1 or 0))) == 0) then
            goto L0881
        end
    -- 086B
    ctx = {}
    RET = i16(olol_setWallType(368, 3, 45, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(234, 0, 0, 8, 368, 0, 128, 8, ctx))
    -- 0881
    ::L0881::
    return RET
end

-- the function 367: the mask of the trigger 0x0002
function M.level8_inf_f367(bp, sb, ra)
    local c23, c7
    local ctx = {}
    -- 0883
    ctx = {}
    RET = i16(olol_getWallType(335, 2, ctx))
    c7 = ((((RET) ~= (43)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(152, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08C2
        end
    -- 0895
    ctx = {}
    ctx[1] = -10
    RET = i16(olol_characterSkillTest(1, ctx))
    c23 = ((((-1) < (RET)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c23) ~= 0) and ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08AE
        end
    -- 08A3
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(152, 1, ctx))
    do
        return RET
    end
    -- 08AE
    ::L08AE::
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(2, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L08C2
        end
    -- 08B7
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(152, 1, ctx))
    do
        return RET
    end
    -- 08C2
    ::L08C2::
    return RET
end

-- the function 115: the mask of the trigger 0x0012
function M.level8_inf_f115(bp, sb, ra)
    local c23
    local ctx = {}
    -- 08C4
    ctx = {}
    RET = i16(olol_testGameFlag(153, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L08FF
        end
    -- 08CD
    ctx = {}
    ctx[1] = -10
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L08E6
        end
    -- 08D6
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(153, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(154, 1, ctx))
    do
        return RET
    end
    -- 08E6
    ::L08E6::
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(2, ctx))
    c23 = ((((-1) < (RET)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c23) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08FF
        end
    -- 08F4
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 3, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(153, 1, ctx))
    do
        return RET
    end
    -- 08FF
    ::L08FF::
    ctx = {}
    RET = i16(olol_setWallType(114, -1, 1, ctx))
    return RET
end

-- the function 116: the mask of the trigger 0x0002
function M.level8_inf_f116(bp, sb, ra)
    local c7
    local ctx = {}
    -- 0906
    ctx = {}
    RET = i16(olol_testGameFlag(153, ctx))
    c7 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(154, ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0921
        end
    -- 0917
    ctx = {}
    RET = i16(olol_setGameFlag(154, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 4, ctx))
    -- 0921
    ::L0921::
    return RET
end

-- the function 245: the mask of the trigger 0x0400
function M.level8_inf_f245(bp, sb, ra)
    local v24
    local ctx = {}
    -- 0923
    v24 = M.level8_inf_sub_0608((bp - 2), bp, 2341)
    -- 0925
    return RET
end

-- the function 277: the mask of the trigger 0x0040
function M.level8_inf_f277(bp, sb, ra)
    local v25
    local ctx = {}
    -- 0927
    v25 = M.level8_inf_sub_0608((bp - 2), bp, 2345)
    -- 0929
    return RET
end

-- the function 281: the mask of the trigger 0x0040
function M.level8_inf_f281(bp, sb, ra)
    local ctx = {}
    -- 092B
    ctx = {}
    RET = i16(olol_setWallType(280, -1, 0, ctx))
    return RET
end

-- the function 495: the mask of the trigger 0x0083
function M.level8_inf_f495(bp, sb, ra)
    local v26
    local ctx = {}
    -- 0933
    v26 = M.level8_inf_sub_0420(495, 527, 0, 7, 463, (bp - 7), bp, 2365)
    -- 093D
    return RET
end

-- the function 437: the mask of the trigger 0x0012
function M.level8_inf_f437(bp, sb, ra)
    local ctx = {}
    -- 0940
    return RET
end

-- the function 438: the mask of the trigger 0x0002
function M.level8_inf_f438(bp, sb, ra)
    local ctx = {}
    -- 0942
    ctx = {}
    RET = i16(olol_setGameFlag(155, 1, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(156, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L095A
        end
    -- 0950
    ctx = {}
    RET = i16(olol_setGameFlag(156, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 43, ctx))
    -- 095A
    ::L095A::
    return RET
end

-- the function 440: the mask of the trigger 0x0040
function M.level8_inf_f440(bp, sb, ra)
    local v27, v28
    local ctx = {}
    -- 095C
    v27 = M.level8_inf_sub_066C((bp - 2), bp, 2398)
    -- 095E
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0968
        end
    -- 0964
    v28 = M.level8_inf_sub_0040((bp - 3), bp, 2407)
    -- 0967
    -- 0968
    ::L0968::
    return RET
end

-- the function 439: the mask of the trigger 0x0400
function M.level8_inf_f439(bp, sb, ra)
    local v29
    local ctx = {}
    -- 096A
    v29 = M.level8_inf_sub_066C((bp - 2), bp, 2412)
    -- 096C
    return RET
end

-- the function 428: the mask of the trigger 0x0040
function M.level8_inf_f428(bp, sb, ra)
    local ctx = {}
    -- 096E
    ctx = {}
    RET = i16(olol_testGameFlag(49, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L099E
        end
    -- 0976
    ctx = {}
    RET = i16(olol_setGameFlag(49, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(397, 2, 45, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(49, 0, 0, 8, 397, 128, 255, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(217, 0, 0, 8, 397, 128, 255, 8, ctx))
    -- 099E
    ::L099E::
    return RET
end

-- the function 342: the mask of the trigger 0x0040
function M.level8_inf_f342(bp, sb, ra)
    local ctx = {}
    -- 09A0
    ctx = {}
    RET = i16(olol_updateBlockAnimations(311, -1, 0, 1, ctx))
    return RET
end

-- the function 311: the mask of the trigger 0x0002
function M.level8_inf_f311(bp, sb, ra)
    local ctx = {}
    -- 09A9
    ctx = {}
    RET = i16(olol_setGameFlag(157, 1, ctx))
    return RET
end

-- the function 312: the mask of the trigger 0x0002
function M.level8_inf_f312(bp, sb, ra)
    local ctx = {}
    -- 09B0
    ctx = {}
    RET = i16(olol_testGameFlag(157, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L09E6
        end
    -- 09B9
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(2, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L09CD
        end
    -- 09C2
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 9, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(157, 1, ctx))
    do
        return RET
    end
    -- 09CD
    ::L09CD::
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L09E1
        end
    -- 09D6
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 10, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(157, 1, ctx))
    do
        return RET
    end
    -- 09E1
    ::L09E1::
    ctx = {}
    RET = i16(olol_setGameFlag(157, 1, ctx))
    -- 09E6
    ::L09E6::
    return RET
end

-- the function 442: the mask of the trigger 0x0002
function M.level8_inf_f442(bp, sb, ra)
    local v30
    local ctx = {}
    -- 09E8
    v30 = M.level8_inf_sub_0046((bp - 2), bp, 2538)
    -- 09EA
    return RET
end

-- the function 501: the mask of the trigger 0x0040
function M.level8_inf_f501(bp, sb, ra)
    local v31, v32
    local ctx = {}
    -- 09EC
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L09F7
        end
    -- 09F2
    v31 = M.level8_inf_sub_0040((bp - 3), bp, 2549)
    -- 09F5
    do
        return RET
    end
    -- 09F7
    ::L09F7::
    v32 = M.level8_inf_sub_06D0((bp - 2), bp, 2553)
    -- 09F9
    return RET
end

-- the function 502: the mask of the trigger 0x0400
function M.level8_inf_f502(bp, sb, ra)
    local v33
    local ctx = {}
    -- 09FB
    v33 = M.level8_inf_sub_06D0((bp - 2), bp, 2557)
    -- 09FD
    return RET
end

-- the function 538: the mask of the trigger 0x0040
function M.level8_inf_f538(bp, sb, ra)
    local ctx = {}
    -- 09FF
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0A0E
        end
    -- 0A07
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 45, ctx))
    do
        return RET
    end
    -- 0A0E
    ::L0A0E::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (245)) and 1 or 0))) == 0) then
            goto L0A45
        end
    -- 0A18
    ctx = {}
    RET = i16(olol_testGameFlag(66, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A3A
        end
    -- 0A20
    ctx = {}
    RET = i16(olol_setGameFlag(66, 1, ctx))
    ctx = {}
    ctx[1] = -50
    RET = i16(olol_characterSkillTest(1, ctx))
    R[7] = i16(RET)
    if ((((((-1) < (R[7])) and 1 or 0))) == 0) then
            goto L0A39
        end
    -- 0A2F
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(537, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 0A39
    ::L0A39::
            goto L0A45
    -- 0A3A
    ::L0A3A::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    do
        return RET
    end
    -- 0A45
    ::L0A45::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (170)) and 1 or 0))) == 0) then
            goto L0A69
        end
    -- 0A4F
    ctx = {}
    RET = i16(olol_getWallType(537, 3, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A5E
        end
    -- 0A59
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 38, ctx))
    -- 0A5E
    ::L0A5E::
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(537, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
            goto L0A6E
    -- 0A69
    ::L0A69::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 39, ctx))
    -- 0A6E
    ::L0A6E::
    return RET
end

-- the function 566: the mask of the trigger 0x018A
function M.level8_inf_f566(bp, sb, ra)
    local v34
    local ctx = {}
    -- 0A70
    v34 = M.level8_inf_sub_038D(566, 0, (bp - 4), bp, 2677)
    -- 0A75
    if ((((((1) < (v34)) and 1 or 0))) == 0) then
            goto L0A85
        end
    -- 0A7B
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(562, 1, 45, 1, ctx))
    -- 0A85
    ::L0A85::
    return RET
end

-- the function 562: the mask of the trigger 0x0080
function M.level8_inf_f562(bp, sb, ra)
    local c7
    local ctx = {}
    -- 0A87
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    c7 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 16, ctx))
    if ((((((c7) ~= 0) and (((((i16((RET) & (4))) == 0) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0AB7
        end
    -- 0A99
    ctx = {}
    RET = i16(olol_testGameFlag(65, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0AB7
        end
    -- 0AA0
    ctx = {}
    RET = i16(olol_setGameFlag(65, 1, ctx))
    ctx = {}
    RET = i16(olol_deleteLevelItem(R[2], ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(47, 0, 0, 8, 562, 255, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    -- 0AB7
    ::L0AB7::
    return RET
end

-- the function 563: the mask of the trigger 0x001A
function M.level8_inf_f563(bp, sb, ra)
    local c7
    local ctx = {}
    -- 0AB9
    if ((((((R[0]) == (8)) and 1 or 0))) == 0) then
            goto L0AC3
        end
    -- 0ABE
    ctx = {}
    RET = i16(olol_setGameFlag(158, 1, ctx))
    -- 0AC3
    ::L0AC3::
    ctx = {}
    RET = i16(olol_testGameFlag(158, ctx))
    c7 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c7) ~= 0) and ((((((RET) == (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0AE4
        end
    -- 0AD1
    ctx = {}
    RET = i16(olol_setGameFlag(158, 1, ctx))
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0AE4
        end
    -- 0ADF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(4, 0, 12, ctx))
    -- 0AE4
    ::L0AE4::
    return RET
end

-- the function 509: the mask of the trigger 0x0083
function M.level8_inf_f509(bp, sb, ra)
    local v35
    local ctx = {}
    -- 0AE6
    v35 = M.level8_inf_sub_0420(509, 541, 0, 9, 477, (bp - 7), bp, 2800)
    -- 0AF0
    return RET
end

-- the function 218: the mask of the trigger 0x0083
function M.level8_inf_f218(bp, sb, ra)
    local v36
    local ctx = {}
    -- 0AF3
    v36 = M.level8_inf_sub_0420(218, 219, 3, 9, 217, (bp - 7), bp, 2813)
    -- 0AFD
    return RET
end

-- the function 124: the mask of the trigger 0x0083
function M.level8_inf_f124(bp, sb, ra)
    local v37
    local ctx = {}
    -- 0B00
    v37 = M.level8_inf_sub_0420(124, 156, 0, 7, 92, (bp - 7), bp, 2824)
    -- 0B08
    return RET
end

-- the function 254: the mask of the trigger 0x00C3
function M.level8_inf_f254(bp, sb, ra)
    local v38
    local ctx = {}
    -- 0B0B
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0B1C
        end
    -- 0B11
    ctx = {}
    RET = i16(olol_moveBlockObjects(254, 253, 8, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0B1C
    ::L0B1C::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0B54
        end
    -- 0B21
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L0B3D
        end
    -- 0B27
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 253, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
            goto L0B53
    -- 0B3D
    ::L0B3D::
    ctx = {}
    RET = i16(olol_setGameFlag(588, 1, ctx))
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0B53
        end
    -- 0B47
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B52
        end
    -- 0B4D
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0B52
    ::L0B52::
    do
        return RET
    end
    -- 0B53
    ::L0B53::
    do
        return RET
    end
    -- 0B54
    ::L0B54::
    ctx = {}
    RET = i16(olol_setGameFlag(62, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(63, 0, ctx))
    v38 = M.level8_inf_sub_0063((bp - 2), bp, 2910)
    -- 0B5E
    return RET
end

-- the function 255: the mask of the trigger 0x0042
function M.level8_inf_f255(bp, sb, ra)
    local c11, c40, c41, c7, v39, v42
    local ctx = {}
    -- 0B60
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(262, 112, 321, 130, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0B72
        end
    -- 0B6F
    v39 = M.level8_inf_sub_03E6((bp - 2), bp, 2929)
    -- 0B71
    do
        return RET
    end
    -- 0B72
    ::L0B72::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(96, 41, 128, 51, ctx))
    c7 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(88, 51, 131, 63, ctx))
    c11 = ((((c7) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(83, 63, 123, 84, ctx))
    c40 = ((((c11) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(123, 63, 136, 78, ctx))
    c41 = ((((c40) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(78, 85, 118, 127, ctx))
    if ((((((c41) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0BB2
        end
    -- 0BA8
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_fadeToBlack(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 0, ctx))
    v42 = M.level8_inf_sub_02E6((bp - 2), bp, 2993)
    -- 0BB1
    do
        return RET
    end
    -- 0BB2
    ::L0BB2::
    ctx = {}
    RET = i16(olol_testGameFlag(63, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0BE8
        end
    -- 0BB9
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 18, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(63, 1, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(13, 0, 168, 104, 300, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 2, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    -- 0BE8
    ::L0BE8::
    return RET
end

-- the function 223: the mask of the trigger 0x0040
function M.level8_inf_f223(bp, sb, ra)
    local c7, v43
    local ctx = {}
    -- 0BEA
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0BFA
        end
    -- 0BF7
    v43 = M.level8_inf_sub_03CD((bp - 2), bp, 3065)
    -- 0BF9
    do
        return RET
    end
    -- 0BFA
    ::L0BFA::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(183, 32, 215, 58, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0C6B
        end
    -- 0C07
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0C6B
        end
    -- 0C0F
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    c7 = ((((RET) == (246)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((c7) ~= 0) or ((((((RET) == (51)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C66
        end
    -- 0C21
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(19, 2, 112, 24, 10, i16((8) | (128)), ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(118, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(2, 1, 12, 7, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(2, 11, 9, 7, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(2, 10, 12, 7, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(2, 11, 9, 7, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(2, 10, 12, 7, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(2, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 1, 18, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(60, 1, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
            goto L0C6B
    -- 0C66
    ::L0C66::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 1, 19, ctx))
    -- 0C6B
    ::L0C6B::
    return RET
end

-- the function 236: the mask of the trigger 0x0040
function M.level8_inf_f236(bp, sb, ra)
    local v44
    local ctx = {}
    -- 0C6D
    v44 = M.level8_inf_sub_0040((bp - 3), bp, 3184)
    -- 0C70
    return RET
end

-- the function 179: the mask of the trigger 0x0040
function M.level8_inf_f179(bp, sb, ra)
    local v45
    local ctx = {}
    -- 0C73
    v45 = M.level8_inf_sub_0040((bp - 3), bp, 3190)
    -- 0C76
    return RET
end

-- the function 272: the mask of the trigger 0x0040
function M.level8_inf_f272(bp, sb, ra)
    local v46
    local ctx = {}
    -- 0C79
    v46 = M.level8_inf_sub_0040((bp - 3), bp, 3196)
    -- 0C7C
    return RET
end

-- the function 246: the mask of the trigger 0x0040
function M.level8_inf_f246(bp, sb, ra)
    local v47
    local ctx = {}
    -- 0C7F
    v47 = M.level8_inf_sub_0040((bp - 3), bp, 3202)
    -- 0C82
    return RET
end

-- the function 411: the mask of the trigger 0x0040
function M.level8_inf_f411(bp, sb, ra)
    local v48
    local ctx = {}
    -- 0C85
    v48 = M.level8_inf_sub_0040((bp - 3), bp, 3208)
    -- 0C88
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
    { name = "level8_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level8_inf_sub_0040", kind = "subroutine", index = 64, formals = 0, frame = 3 },
    { name = "level8_inf_sub_0046", kind = "subroutine", index = 70, formals = 0, frame = 3 },
    { name = "level8_inf_sub_0063", kind = "subroutine", index = 99, formals = 0, frame = 3 },
    { name = "level8_inf_sub_02E6", kind = "subroutine", index = 742, formals = 0, frame = 3 },
    { name = "level8_inf_sub_038D", kind = "subroutine", index = 909, formals = 2, frame = 3 },
    { name = "level8_inf_sub_03CD", kind = "subroutine", index = 973, formals = 0, frame = 3 },
    { name = "level8_inf_sub_03E6", kind = "subroutine", index = 998, formals = 0, frame = 3 },
    { name = "level8_inf_sub_0420", kind = "subroutine", index = 1056, formals = 5, frame = 3 },
    { name = "level8_inf_sub_0464", kind = "subroutine", index = 1124, formals = 10, frame = 3 },
    { name = "level8_inf_sub_0608", kind = "subroutine", index = 1544, formals = 0, frame = 3 },
    { name = "level8_inf_sub_066C", kind = "subroutine", index = 1644, formals = 0, frame = 3 },
    { name = "level8_inf_sub_06D0", kind = "subroutine", index = 1744, formals = 0, frame = 3 },
    { name = "level8_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level8_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level8_inf_f209", kind = "function", index = 209, formals = 0, frame = 3 },
    { name = "level8_inf_f592", kind = "function", index = 592, formals = 0, frame = 3 },
    { name = "level8_inf_f207", kind = "function", index = 207, formals = 0, frame = 3 },
    { name = "level8_inf_f81", kind = "function", index = 81, formals = 0, frame = 3 },
    { name = "level8_inf_f366", kind = "function", index = 366, formals = 0, frame = 3 },
    { name = "level8_inf_f335", kind = "function", index = 335, formals = 0, frame = 3 },
    { name = "level8_inf_f367", kind = "function", index = 367, formals = 0, frame = 3 },
    { name = "level8_inf_f115", kind = "function", index = 115, formals = 0, frame = 3 },
    { name = "level8_inf_f116", kind = "function", index = 116, formals = 0, frame = 3 },
    { name = "level8_inf_f245", kind = "function", index = 245, formals = 0, frame = 3 },
    { name = "level8_inf_f277", kind = "function", index = 277, formals = 0, frame = 3 },
    { name = "level8_inf_f281", kind = "function", index = 281, formals = 0, frame = 3 },
    { name = "level8_inf_f495", kind = "function", index = 495, formals = 0, frame = 3 },
    { name = "level8_inf_f437", kind = "function", index = 437, formals = 0, frame = 3 },
    { name = "level8_inf_f438", kind = "function", index = 438, formals = 0, frame = 3 },
    { name = "level8_inf_f440", kind = "function", index = 440, formals = 0, frame = 3 },
    { name = "level8_inf_f439", kind = "function", index = 439, formals = 0, frame = 3 },
    { name = "level8_inf_f428", kind = "function", index = 428, formals = 0, frame = 3 },
    { name = "level8_inf_f342", kind = "function", index = 342, formals = 0, frame = 3 },
    { name = "level8_inf_f311", kind = "function", index = 311, formals = 0, frame = 3 },
    { name = "level8_inf_f312", kind = "function", index = 312, formals = 0, frame = 3 },
    { name = "level8_inf_f442", kind = "function", index = 442, formals = 0, frame = 3 },
    { name = "level8_inf_f501", kind = "function", index = 501, formals = 0, frame = 3 },
    { name = "level8_inf_f502", kind = "function", index = 502, formals = 0, frame = 3 },
    { name = "level8_inf_f538", kind = "function", index = 538, formals = 0, frame = 3 },
    { name = "level8_inf_f566", kind = "function", index = 566, formals = 0, frame = 3 },
    { name = "level8_inf_f562", kind = "function", index = 562, formals = 0, frame = 3 },
    { name = "level8_inf_f563", kind = "function", index = 563, formals = 0, frame = 3 },
    { name = "level8_inf_f509", kind = "function", index = 509, formals = 0, frame = 3 },
    { name = "level8_inf_f218", kind = "function", index = 218, formals = 0, frame = 3 },
    { name = "level8_inf_f124", kind = "function", index = 124, formals = 0, frame = 3 },
    { name = "level8_inf_f254", kind = "function", index = 254, formals = 0, frame = 3 },
    { name = "level8_inf_f255", kind = "function", index = 255, formals = 0, frame = 3 },
    { name = "level8_inf_f223", kind = "function", index = 223, formals = 0, frame = 3 },
    { name = "level8_inf_f236", kind = "function", index = 236, formals = 0, frame = 3 },
    { name = "level8_inf_f179", kind = "function", index = 179, formals = 0, frame = 3 },
    { name = "level8_inf_f272", kind = "function", index = 272, formals = 0, frame = 3 },
    { name = "level8_inf_f246", kind = "function", index = 246, formals = 0, frame = 3 },
    { name = "level8_inf_f411", kind = "function", index = 411, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "DRA_HAND",
    "DRA_FACE",
    "FIRE",
    "DRARACLE.CPS",
    "DRARCLE4",
    "DRARCLE1",
    "TOADY",
    "DRARCLE7",
    "DRARCLE2",
    "DRARCLE5",
    "DRARCLE8",
    "DRARCLE9",
    "DRARCLE6",
    "DRA_FOOT",
    "GLITTER1",
    "GLITTER2",
    "PEDESTAL.CPS",
    "OPEN",
    "DRARCLE3",
    "ACCEPT",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [209] = 2,
    [592] = 2,
    [207] = 131,
    [81] = 64,
    [366] = 2,
    [335] = 64,
    [367] = 2,
    [115] = 18,
    [116] = 2,
    [245] = 1024,
    [277] = 64,
    [281] = 64,
    [495] = 131,
    [437] = 18,
    [438] = 2,
    [440] = 64,
    [439] = 1024,
    [428] = 64,
    [342] = 64,
    [311] = 2,
    [312] = 2,
    [442] = 2,
    [501] = 64,
    [502] = 1024,
    [538] = 64,
    [566] = 394,
    [562] = 128,
    [563] = 26,
    [509] = 131,
    [218] = 131,
    [124] = 131,
    [254] = 195,
    [255] = 66,
    [223] = 64,
    [236] = 64,
    [179] = 64,
    [272] = 64,
    [246] = 64,
    [411] = 64,
}

return M
