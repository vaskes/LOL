-- Lands of Lore: the script LEVEL10.INF (the pack L10.PAK)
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
function M.level10_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    return RET
end

-- the subroutine at 0021
function M.level10_inf_sub_0021(a1, a2, a3, bp, sb, ra)
    local F = M.frame(33)
    local ctx = {}
    -- 0021
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a3, 1, 0, a2, 1, ctx))
    return RET
end

-- the subroutine at 0040
function M.level10_inf_sub_0040(a1, bp, sb, ra)
    local ctx = {}
    -- 0040
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(a1, a1, 1, 0, ctx))
    return RET
end

-- the subroutine at 0047
function M.level10_inf_sub_0047(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 0047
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
            goto L006E
        end
    -- 006A
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 006E
    ::L006E::
    if ((((((a2) == (2)) and 1 or 0))) == 0) then
            goto L0077
        end
    -- 0073
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    -- 0077
    ::L0077::
    return RET
end

-- the subroutine at 0078
function M.level10_inf_sub_0078(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 0078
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
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    if ((a3) == 0) then
            goto L009E
        end
    -- 009D
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    -- 009E
    ::L009E::
    return RET
end

-- the subroutine at 009F
function M.level10_inf_sub_009F(bp, sb, ra)
    local ctx = {}
    -- 009F
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 0, 0, ctx))
    return RET
end

-- the subroutine at 00AC
function M.level10_inf_sub_00AC(a1, a2, bp, sb, ra)
    local v1
    local ctx = {}
    -- 00AC
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a2, ctx))
    v1 = M.level10_inf_sub_009F((bp - 2), bp, 184)
    -- 00B8
    return RET
end

-- the subroutine at 00B9
function M.level10_inf_sub_00B9(a1, a2, a3, bp, sb, ra)
    local F = M.frame(185)
    local p2
    local ctx = {}
    -- 00B9
    R[7] = i16(0)
    if ((((((a1) == (4)) and 1 or 0))) == 0) then
            goto L00C7
        end
    -- 00C1
    ctx = {}
    RET = i16(olol_setupDialogueButtons(3, 69, 68, 71, ctx))
    -- 00C7
    ::L00C7::
    if ((((((a1) == (5)) and 1 or 0))) == 0) then
            goto L00D2
        end
    -- 00CC
    ctx = {}
    RET = i16(olol_setupDialogueButtons(3, 67, 70, 71, ctx))
    -- 00D2
    ::L00D2::
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L00DD
        end
    -- 00D7
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 73, -1, -1, ctx))
    -- 00DD
    ::L00DD::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L00E8
        end
    -- 00E2
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 72, -1, -1, ctx))
    -- 00E8
    ::L00E8::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L00F0
        end
    -- 00ED
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 00F0
    ::L00F0::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0105
        end
    -- 00F5
    ::L00F5::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0102
        end
    -- 00FA
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L0101
        end
    -- 0100
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0101
    ::L0101::
            goto L00F5
    -- 0102
    ::L0102::
    F.l1 = i16(R[7])
    p2 = F.l1
            goto L0117
    -- 0105
    ::L0105::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0111
        end
    -- 010E
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 0111
    ::L0111::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p2 = F.l1
    -- 0117
    ::L0117::
    if ((a3) == 0) then
            goto L011B
        end
    -- 011A
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 011B
    ::L011B::
    RET = i16(p2)
    return RET
end

-- the subroutine at 0121
function M.level10_inf_sub_0121(a1, a2, a3, a4, a5, bp, sb, ra)
    local v3
    local ctx = {}
    -- 0121
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L012E
        end
    -- 0129
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 012E
    ::L012E::
    v3 = M.level10_inf_sub_00B9(a1, a2, a3, (bp - 5), bp, 307)
    -- 0133
    RET = i16(v3)
    return RET
end

-- the subroutine at 0138
function M.level10_inf_sub_0138(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(312)
    local c5, v4
    local ctx = {}
    -- 0138
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v4 = M.level10_inf_sub_0121(a4, a1, a5, a3, a6, (bp - 8), bp, 325)
    -- 0145
    F.l1 = i16(v4)
    c5 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c5)
    return RET
end

-- the subroutine at 0151
function M.level10_inf_sub_0151(a1, a2, a3, a4, bp, sb, ra)
    local v6
    local ctx = {}
    -- 0151
    v6 = M.level10_inf_sub_0138(0, a1, a2, a3, 1, a4, (bp - 8), bp, 345)
    -- 0159
    RET = i16(v6)
    return RET
end

-- the subroutine at 015E
function M.level10_inf_sub_015E(a1, a2, a3, a4, bp, sb, ra)
    local v7
    local ctx = {}
    -- 015E
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v7 = M.level10_inf_sub_00B9(a3, -1, 1, (bp - 5), bp, 362)
    -- 016A
    RET = i16(v7)
    return RET
end

-- the subroutine at 016F
function M.level10_inf_sub_016F(a1, a2, a3, a4, bp, sb, ra)
    local c8
    local ctx = {}
    -- 016F
    ctx = {}
    RET = i16(olol_testGameFlag(a1, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c8) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0185
        end
    -- 017A
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L017F
        end
    -- 017E
    do
        return RET
    end
    -- 017F
    ::L017F::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 76, ctx))
    do
        return RET
    end
    -- 0185
    ::L0185::
    ctx = {}
    RET = i16(olol_setGameFlag(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((a2) >= (RET)) and 1 or 0))) == 0) then
            goto L0199
        end
    -- 0193
    ctx = {}
    RET = i16(olol_createHandItem(a3, a4, 0, ctx))
            goto L019E
    -- 0199
    ::L0199::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 76, ctx))
    -- 019E
    ::L019E::
    return RET
end

-- the subroutine at 019F
function M.level10_inf_sub_019F(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(415)
    local c12, p10, p11, p9
    local ctx = {}
    -- 019F
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) > (RET)) and 1 or 0))) == 0) then
            goto L01AD
        end
    -- 01AA
    F.l1 = i16(3)
    p9 = F.l1
            goto L01AF
    -- 01AD
    ::L01AD::
    F.l1 = i16(0)
    p9 = F.l1
    -- 01AF
    ::L01AF::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L01BC
        end
    -- 01B9
    F.l2 = i16(1)
    p10 = F.l2
            goto L01BE
    -- 01BC
    ::L01BC::
    F.l2 = i16(0)
    p10 = F.l2
    -- 01BE
    ::L01BE::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L01CB
        end
    -- 01C8
    F.l3 = i16(2)
    p11 = F.l3
            goto L01CD
    -- 01CB
    ::L01CB::
    F.l3 = i16(0)
    p11 = F.l3
    -- 01CD
    ::L01CD::
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c12 = i16((RET) - (1))
    ctx = {}
    ctx[1] = p9
    ctx[2] = p10
    ctx[3] = p11
    ctx[4] = 0
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, i16((RET) - (1)), a5, ctx))
    R[7] = i16(RET)
    return RET
end

-- the subroutine at 01E5
function M.level10_inf_sub_01E5(a1, a2, a3, a4, a5, a6, a7, bp, sb, ra)
    local F = M.frame(485)
    local c13, c14, c8
    local ctx = {}
    -- 01E5
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c13 = F.l1
    c14 = F.l1
    ctx = {}
    ctx[1] = 1
    ctx[2] = 2
    ctx[3] = 0
    ctx[4] = F.l1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, F.l1, a5, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((i16((a7) + (1))) > (RET)) and 1 or 0))) == 0) then
            goto L0212
        end
    -- 0209
    ctx = {}
    RET = i16(olol_makeItem(a6, 0, 0, ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    -- 0212
    ::L0212::
    return RET
end

-- the subroutine at 0214
function M.level10_inf_sub_0214(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 0214
    ctx = {}
    RET = i16(olol_testGameFlag(a3, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L022F
        end
    -- 021C
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((a1) == (-1)) and 1 or 0))) ~= 0) or ((((((RET) == (a1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L022F
        end
    -- 0226
    ctx = {}
    RET = i16(olol_setGameFlag(a3, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(a4, 0, a2, ctx))
    -- 022F
    ::L022F::
    return RET
end

-- the subroutine at 0230
function M.level10_inf_sub_0230(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(560)
    local c15, c16, c8
    local ctx = {}
    -- 0230
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L023D
        end
    -- 0239
    RET = i16(0)
    do
        return RET
    end
    -- 023D
    ::L023D::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c15 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L033A
        end
    -- 0249
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c15) == (69)) and 1 or 0))) ~= 0) or ((((((c15) == (72)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02F3
        end
    -- 025B
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L02A7
        end
    -- 0261
    if ((a4) == 0) then
            goto L029A
        end
    -- 0264
    c16 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L0286
        end
    -- 026D
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c15) == (69)) and 1 or 0))) == 0) then
            goto L027B
        end
    -- 0275
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
            goto L0280
    -- 027B
    ::L027B::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    -- 0280
    ::L0280::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0295
    -- 0286
    ::L0286::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c16
    ctx[5] = c15
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0295
    ::L0295::
    RET = i16(0)
    do
        return RET
    end
    -- 029A
    ::L029A::
    c16 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c16
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 02A7
    ::L02A7::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L02C9
        end
    -- 02AC
    c16 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c15) == (69)) and 1 or 0))) == 0) then
            goto L02BB
        end
    -- 02B5
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 70, ctx))
            goto L02C0
    -- 02BB
    ::L02BB::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    -- 02C0
    ::L02C0::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 02C9
    ::L02C9::
    c16 = F.l2
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((c15) == (69)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02DF
        end
    -- 02D5
    ctx = {}
    ctx[1] = c16
    RET = i16(olol_playCharacterScriptChat(1, 0, 74, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L02E4
    -- 02DF
    ::L02DF::
    ctx = {}
    ctx[1] = c16
    RET = i16(olol_playCharacterScriptChat(1, 0, 75, ctx))
    -- 02E4
    ::L02E4::
    if ((((((0) < (c16)) and 1 or 0))) == 0) then
            goto L02EE
        end
    -- 02E9
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 02EE
    ::L02EE::
    RET = i16(0)
    do
        return RET
    end
    -- 02F3
    ::L02F3::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0302
        end
    -- 02F8
    c16 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c15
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
    -- 0302
    ::L0302::
    c16 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0321
        end
    -- 030D
    if ((((((c15) == (70)) and 1 or 0))) == 0) then
            goto L0318
        end
    -- 0312
    ctx = {}
    ctx[1] = c16
    RET = i16(olol_playCharacterScriptChat(1, 0, 76, ctx))
            goto L031D
    -- 0318
    ::L0318::
    ctx = {}
    ctx[1] = c16
    RET = i16(olol_playCharacterScriptChat(1, 0, 77, ctx))
    -- 031D
    ::L031D::
    RET = i16(0)
    do
        return RET
    end
    -- 0321
    ::L0321::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L032E
        end
    -- 0328
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L0335
    -- 032E
    ::L032E::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 0335
    ::L0335::
    RET = i16(R[7])
    do
        return RET
    end
    -- 033A
    ::L033A::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L03B2
        end
    -- 0340
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L03B2
        end
    -- 0349
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L0388
        end
    -- 0356
    if ((((((c15) == (69)) and 1 or 0))) == 0) then
            goto L0379
        end
    -- 035B
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L036F
        end
    -- 0360
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0378
    -- 036F
    ::L036F::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 72, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0378
    ::L0378::
            goto L0387
    -- 0379
    ::L0379::
    if ((((((c15) == (70)) and 1 or 0))) == 0) then
            goto L0387
        end
    -- 037E
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 71, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0387
    ::L0387::
            goto L0394
    -- 0388
    ::L0388::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 0394
    ::L0394::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c8 = ((((RET) ~= (69)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c8) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03AF
        end
    -- 03A5
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L03B2
    -- 03AF
    ::L03AF::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 03B2
    ::L03B2::
    RET = i16(0)
    return RET
end

-- the subroutine at 03B8
function M.level10_inf_sub_03B8(bp, sb, ra)
    local F = M.frame(952)
    local c15, c19, v17, v18
    local ctx = {}
    -- 03B8
    ctx = {}
    RET = i16(olol_getWallType(992, 2, ctx))
    F.l1 = i16(RET)
    c15 = F.l1
    v17 = M.level10_inf_sub_0230(167, 3, -1, 1, -20, 0, 3, 4, 992, 300, (bp - 13), bp, 975)
    -- 03CF
    R[7] = i16(v17)
    ctx = {}
    RET = i16(olol_getWallType(992, 2, ctx))
    if ((((((((((c15) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03F3
        end
    -- 03E0
    v18 = M.level10_inf_main((bp - 3), bp, 994)
    -- 03E2
    ctx = {}
    RET = i16(olol_rollDice(1, 12, ctx))
    c19 = i16((RET) + (2))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (2)), -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 03F3
    ::L03F3::
    ctx = {}
    RET = i16(olol_testGameFlag(304, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0401
        end
    -- 03FC
    ctx = {}
    RET = i16(olol_setGameFlag(304, 0, ctx))
    -- 0401
    ::L0401::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L040D
        end
    -- 0406
    ctx = {}
    RET = i16(olol_createHandItem(104, 0, 0, ctx))
    do
        return RET
    end
    -- 040D
    ::L040D::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L042B
        end
    -- 0412
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L0423
        end
    -- 041C
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L0429
    -- 0423
    ::L0423::
    ctx = {}
    RET = i16(olol_createHandItem(216, 0, 0, ctx))
    -- 0429
    ::L0429::
    do
        return RET
    end
    -- 042B
    ::L042B::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L044D
        end
    -- 0430
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L0441
        end
    -- 043A
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L0447
    -- 0441
    ::L0441::
    ctx = {}
    RET = i16(olol_createHandItem(262, 1, 0, ctx))
    -- 0447
    ::L0447::
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    -- 044D
    ::L044D::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0458
        end
    -- 0452
    ctx = {}
    RET = i16(olol_createHandItem(277, 0, 0, ctx))
    -- 0458
    ::L0458::
    return RET
end

-- the subroutine at 045A
function M.level10_inf_sub_045A(bp, sb, ra)
    local F = M.frame(1114)
    local c15, c19, v20, v21
    local ctx = {}
    -- 045A
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    F.l1 = i16(RET)
    c15 = F.l1
    v20 = M.level10_inf_sub_0230(158, 3, -1, 1, -20, 0, 4, 2, 993, 301, (bp - 13), bp, 1137)
    -- 0471
    R[7] = i16(v20)
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    if ((((((((((c15) ~= (-1)) and 1 or 0))) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0495
        end
    -- 0482
    v21 = M.level10_inf_main((bp - 3), bp, 1156)
    -- 0484
    ctx = {}
    RET = i16(olol_rollDice(1, 12, ctx))
    c19 = i16((RET) + (2))
    ctx = {}
    RET = i16(olol_inflictDamage(-1, i16((RET) + (2)), -32768, 0, 2, ctx))
    do
        return RET
    end
    -- 0495
    ::L0495::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L04A0
        end
    -- 049A
    ctx = {}
    RET = i16(olol_createHandItem(155, 0, 0, ctx))
    -- 04A0
    ::L04A0::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L04AB
        end
    -- 04A5
    ctx = {}
    RET = i16(olol_createHandItem(235, 0, 0, ctx))
    -- 04AB
    ::L04AB::
    return RET
end

-- the subroutine at 04AD
function M.level10_inf_sub_04AD(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 04AD
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L04BC
        end
    -- 04B3
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 04BC
    ::L04BC::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04DB
        end
    -- 04C6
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
            goto L04F4
    -- 04DB
    ::L04DB::
    if ((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (64)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04EF
        end
    -- 04E4
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L04F4
    -- 04EF
    ::L04EF::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 04F4
    ::L04F4::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level10_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 0515
    ctx = {}
    RET = i16(olol_loadSoundFile(261, ctx))
    ctx = {}
    RET = i16(olol_setMusicTrack(261, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level10_inf_f1025(bp, sb, ra)
    local v22, v23, v24, v25, v26, v27, v28
    local ctx = {}
    -- 0525
    ctx = {}
    RET = i16(olol_testGameFlag(130, ctx))
    if ((RET) == 0) then
            goto L053F
        end
    -- 052C
    v22 = M.level10_inf_sub_01E5(518, 128, 128, 1, 4, 0, 0, (bp - 9), bp, 1336)
    -- 0538
    ctx = {}
    RET = i16(olol_setGameFlag(130, 0, ctx))
            goto L0544
    -- 053F
    ::L053F::
    ctx = {}
    RET = i16(olol_setGameFlag(130, 1, ctx))
    -- 0544
    ::L0544::
    v23 = M.level10_inf_sub_019F(590, 64, 192, 2, 4, (bp - 7), bp, 1357)
    -- 054D
    v24 = M.level10_inf_sub_019F(590, 192, 192, 2, 4, (bp - 7), bp, 1368)
    -- 0558
    v25 = M.level10_inf_sub_019F(675, 192, 64, 1, 4, (bp - 7), bp, 1378)
    -- 0562
    v26 = M.level10_inf_sub_019F(675, 192, 192, 1, 4, (bp - 7), bp, 1389)
    -- 056D
    v27 = M.level10_inf_sub_01E5(472, 128, 128, 1, 4, 0, 0, (bp - 9), bp, 1402)
    -- 057A
    v28 = M.level10_inf_sub_01E5(394, 128, 128, 1, 4, 0, 0, (bp - 9), bp, 1415)
    -- 0587
    return RET
end

-- the function 713: the mask of the trigger 0x4007
function M.level10_inf_f713(bp, sb, ra)
    local v29, v30, v31
    local ctx = {}
    -- 058A
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L059B
        end
    -- 058F
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L059A
        end
    -- 0595
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 059A
    ::L059A::
    do
        return RET
    end
    -- 059B
    ::L059B::
    if ((((((R[0]) == (4)) and 1 or 0))) == 0) then
            goto L05AA
        end
    -- 05A0
    if ((((((R[6]) ~= (2)) and 1 or 0))) == 0) then
            goto L05A9
        end
    -- 05A5
    v29 = M.level10_inf_sub_0040(1, (bp - 3), bp, 1448)
    -- 05A8
    -- 05A9
    ::L05A9::
    do
        return RET
    end
    -- 05AA
    ::L05AA::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (2)) and 1 or 0))) == 0) then
            goto L05B5
        end
    -- 05B0
    v30 = M.level10_inf_sub_0040(1, (bp - 3), bp, 1459)
    -- 05B3
    do
        return RET
    end
    -- 05B5
    ::L05B5::
    v31 = M.level10_inf_sub_0021(1, i16((1) | (2)), 0, (bp - 5), bp, 1468)
    -- 05BC
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    return RET
end

-- the function 745: the mask of the trigger 0x0041
function M.level10_inf_f745(bp, sb, ra)
    local c8
    local ctx = {}
    -- 05C4
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L05DF
        end
    -- 05C9
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 713, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
            goto L05ED
    -- 05DF
    ::L05DF::
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    c8 = i16((i16((1) + (RET))) - (1))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, i16((i16((1) + (RET))) - (1)), ctx))
    -- 05ED
    ::L05ED::
    return RET
end

-- the function 681: the mask of the trigger 0x0002
function M.level10_inf_f681(bp, sb, ra)
    local v32
    local ctx = {}
    -- 05EF
    v32 = M.level10_inf_sub_0214(0, 3, 306, 3, (bp - 6), bp, 1526)
    -- 05F6
    return RET
end

-- the function 485: the mask of the trigger 0x0016
function M.level10_inf_f485(bp, sb, ra)
    local ctx = {}
    -- 05F9
    return RET
end

-- the function 161: the mask of the trigger 0x0012
function M.level10_inf_f161(bp, sb, ra)
    local v33
    local ctx = {}
    -- 05FB
    v33 = M.level10_inf_sub_0214(0, 6, 308, 1, (bp - 6), bp, 1538)
    -- 0602
    return RET
end

-- the function 167: the mask of the trigger 0x0042
function M.level10_inf_f167(bp, sb, ra)
    local v34
    local ctx = {}
    -- 0605
    v34 = M.level10_inf_sub_03B8((bp - 2), bp, 1543)
    -- 0607
    return RET
end

-- the function 166: the mask of the trigger 0x0400
function M.level10_inf_f166(bp, sb, ra)
    local v35
    local ctx = {}
    -- 0609
    v35 = M.level10_inf_sub_03B8((bp - 2), bp, 1547)
    -- 060B
    return RET
end

-- the function 158: the mask of the trigger 0x0040
function M.level10_inf_f158(bp, sb, ra)
    local v36
    local ctx = {}
    -- 060D
    v36 = M.level10_inf_sub_045A((bp - 2), bp, 1551)
    -- 060F
    return RET
end

-- the function 157: the mask of the trigger 0x0400
function M.level10_inf_f157(bp, sb, ra)
    local v37
    local ctx = {}
    -- 0611
    v37 = M.level10_inf_sub_045A((bp - 2), bp, 1555)
    -- 0613
    return RET
end

-- the function 129: the mask of the trigger 0x0083
function M.level10_inf_f129(bp, sb, ra)
    local v38
    local ctx = {}
    -- 0615
    v38 = M.level10_inf_sub_04AD(129, 161, 0, 11, 641, (bp - 7), bp, 1567)
    -- 061F
    return RET
end

-- the function 701: the mask of the trigger 0x0001
function M.level10_inf_f701(bp, sb, ra)
    local v39
    local ctx = {}
    -- 0622
    v39 = M.level10_inf_sub_009F((bp - 2), bp, 1572)
    -- 0624
    return RET
end

-- the function 702: the mask of the trigger 0x4003
function M.level10_inf_f702(bp, sb, ra)
    local v40, v41, v42
    local ctx = {}
    -- 0627
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0638
        end
    -- 062C
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0637
        end
    -- 0632
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0637
    ::L0637::
    do
        return RET
    end
    -- 0638
    ::L0638::
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L063F
        end
    -- 063C
    v40 = M.level10_inf_sub_009F((bp - 2), bp, 1598)
    -- 063E
    do
        return RET
    end
    -- 063F
    ::L063F::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((((((R[0]) == (2)) and 1 or 0))) ~= 0) or ((((((R[0]) == (16384)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0660
        end
    -- 064E
    v41 = M.level10_inf_sub_0047(2, 0, i16((1) | (2)), 0, (bp - 6), bp, 1622)
    -- 0656
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v42 = M.level10_inf_sub_0214(1, 66, 303, 3, (bp - 6), bp, 1631)
    -- 065F
    -- 0660
    ::L0660::
    return RET
end

-- the function 703: the mask of the trigger 0x0043
function M.level10_inf_f703(bp, sb, ra)
    local F = M.frame(1634)
    local p43, p44, v45
    local ctx = {}
    -- 0662
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L0679
        end
    -- 0668
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(228, 36, 253, 57, ctx))
    p43 = F.l1
    if ((RET) == 0) then
            goto L0678
        end
    -- 0675
    F.l1 = i16(702)
    p43 = F.l1
    -- 0678
    ::L0678::
    p44 = p43
            goto L067C
    -- 0679
    ::L0679::
    F.l1 = i16(703)
    p44 = F.l1
    -- 067C
    ::L067C::
    if ((p44) == 0) then
            goto L0696
        end
    -- 067F
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L068C
        end
    -- 0685
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 0, 1, 0, ctx))
    -- 068C
    ::L068C::
    v45 = M.level10_inf_sub_04AD(p44, 702, 1, 12, 412, (bp - 8), bp, 1685)
    -- 0695
    -- 0696
    ::L0696::
    return RET
end

-- the function 625: the mask of the trigger 0x0040
function M.level10_inf_f625(bp, sb, ra)
    local v46
    local ctx = {}
    -- 0699
    v46 = M.level10_inf_sub_0214(1, 7, 302, 0, (bp - 6), bp, 1696)
    -- 06A0
    return RET
end

-- the subroutine at 06A2
function M.level10_inf_sub_06A2(bp, sb, ra)
    local ctx = {}
    -- 06A2
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    return RET
end

-- the function 330: the mask of the trigger 0x4003
function M.level10_inf_f330(bp, sb, ra)
    local F = M.frame(1716)
    local c49, c8, p62, v47, v48, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61
    local ctx = {}
    -- 06B4
    ctx = {}
    RET = i16(olol_testGameFlag(71, ctx))
    if ((RET) == 0) then
            goto L06BF
        end
    -- 06BB
    RET = i16(0)
    do
        return RET
    end
    -- 06BF
    ::L06BF::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L06D1
        end
    -- 06C4
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L06CF
        end
    -- 06CA
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 06CF
    ::L06CF::
    do
        return RET
    end
    -- 06D1
    ::L06D1::
    ctx = {}
    RET = i16(olol_testGameFlag(71, ctx))
    c8 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    p62 = (F.l1 or 0)
    if ((((((c8) ~= 0) and ((((((RET) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L07A0
        end
    -- 06DE
    ctx = {}
    RET = i16(olol_loadSoundFile(309, ctx))
    ctx = {}
    RET = i16(olol_setWallType(330, 0, 0, ctx))
    v47 = M.level10_inf_sub_0047(3, 2, 1, 1, (bp - 7), bp, 1774)
    -- 06EE
    ctx = {}
    RET = i16(olol_playMusicTrack(309, ctx))
    ctx = {}
    RET = i16(olol_dummy1(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(4, 0, 127, 10, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v48 = M.level10_inf_sub_0151(4, 8, 4, 0, (bp - 7), bp, 1800)
    -- 0708
    F.l1 = i16(v48)
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L072E
        end
    -- 0710
    c49 = F.l1
    ctx = {}
    RET = i16(olol_playMusicTrack(310, ctx))
    ctx = {}
    RET = i16(olol_setWallType(0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(377, 1, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    v50 = M.level10_inf_sub_0078(5, 1, 1, (bp - 6), bp, 1830)
    -- 0726
    v51 = M.level10_inf_sub_015E(3, 9, 2, 0, (bp - 7), bp, 1837)
    -- 072D
    -- 072E
    ::L072E::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L076F
        end
    -- 0733
    c49 = F.l1
    ctx = {}
    RET = i16(olol_checkMoney(1, ctx))
    if ((RET) == 0) then
            goto L0756
        end
    -- 0739
    ctx = {}
    RET = i16(olol_playMusicTrack(311, ctx))
    ctx = {}
    RET = i16(olol_setWallType(0, 0, 4, ctx))
    ctx = {}
    RET = i16(olol_giveTakeMoney(-5, ctx))
    v52 = M.level10_inf_sub_0151(4, 13, 1, 0, (bp - 7), bp, 1867)
    -- 074B
    v53 = M.level10_inf_sub_06A2((bp - 3), bp, 1870)
    -- 074E
    v54 = M.level10_inf_sub_015E(0, 14, 2, 0, (bp - 7), bp, 1876)
    -- 0754
            goto L076B
    -- 0756
    ::L0756::
    ctx = {}
    RET = i16(olol_setWallType(0, 0, 3, ctx))
    v55 = M.level10_inf_sub_015E(0, 15, 1, 0, (bp - 7), bp, 1889)
    -- 0761
    v56 = M.level10_inf_sub_0151(4, 16, 2, 0, (bp - 7), bp, 1896)
    -- 0768
    v57 = M.level10_inf_sub_06A2((bp - 3), bp, 1899)
    -- 076B
    ::L076B::
    ctx = {}
    RET = i16(olol_setGameFlag(72, 1, ctx))
    -- 076F
    ::L076F::
    if ((((((F.l1) == (3)) and 1 or 0))) == 0) then
            goto L079C
        end
    -- 0774
    c49 = F.l1
    v58 = M.level10_inf_sub_0151(4, 22, 1, 0, (bp - 7), bp, 1914)
    -- 077A
    v59 = M.level10_inf_sub_06A2((bp - 3), bp, 1917)
    -- 077D
    v60 = M.level10_inf_sub_015E(0, 23, 2, 0, (bp - 7), bp, 1923)
    -- 0783
    ctx = {}
    RET = i16(olol_loadSoundFile(261, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(71, 1, ctx))
    ctx = {}
    RET = i16(olol_dummy1(ctx))
    v61 = M.level10_inf_sub_00AC(330, 0, (bp - 5), bp, 1941)
    -- 0795
    ctx = {}
    RET = i16(olol_playMusicTrack(261, ctx))
    do
        return RET
    end
    -- 079C
    ::L079C::
    c49 = F.l1
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    p62 = c49
    -- 07A0
    ::L07A0::
    return RET
end

-- the function 362: the mask of the trigger 0x0040
function M.level10_inf_f362(bp, sb, ra)
    local c8, v63, v64, v65, v66, v67, v68, v69, v70, v71, v72, v73, v74
    local ctx = {}
    -- 07A3
    ctx = {}
    RET = i16(olol_testGameFlag(71, ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((c8) ~= 0) or ((((((RET) ~= (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L07AF
        end
    -- 07AE
    do
        return RET
    end
    -- 07AF
    ::L07AF::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L07D7
        end
    -- 07C0
    ctx = {}
    RET = i16(olol_loadSoundFile(261, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(71, 1, ctx))
    ctx = {}
    RET = i16(olol_dummy1(ctx))
    v63 = M.level10_inf_sub_00AC(330, 0, (bp - 4), bp, 2001)
    -- 07D1
    ctx = {}
    RET = i16(olol_playMusicTrack(261, ctx))
    do
        return RET
    end
    -- 07D7
    ::L07D7::
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_getWallType(0, 0, ctx))
    if ((((((2) > (RET)) and 1 or 0))) == 0) then
            goto L081E
        end
    -- 07E1
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(114, 90, 218, 108, ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(209, 87, 239, 101, ctx))
    if ((((((c8) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L081D
        end
    -- 07F5
    ctx = {}
    RET = i16(olol_getWallType(0, 0, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0805
        end
    -- 07FE
    v64 = M.level10_inf_sub_015E(3, 11, 2, 0, (bp - 6), bp, 2052)
    -- 0804
    -- 0805
    ::L0805::
    ctx = {}
    RET = i16(olol_getWallType(0, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L081D
        end
    -- 080E
    ctx = {}
    RET = i16(olol_giveTakeMoney(1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(0, 0, 1, ctx))
    v65 = M.level10_inf_sub_015E(0, 10, 2, 0, (bp - 6), bp, 2076)
    -- 081C
    -- 081D
    ::L081D::
            goto L0889
    -- 081E
    ::L081E::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(155, 54, 181, 69, ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(143, 68, 252, 106, ctx))
    if ((((((c8) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0889
        end
    -- 0833
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0880
        end
    -- 083B
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    c8 = ((((RET) == (241)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(315, ctx))
    if ((((((c8) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0876
        end
    -- 084D
    v66 = M.level10_inf_sub_0151(4, 17, 1, 0, (bp - 6), bp, 2131)
    -- 0853
    v67 = M.level10_inf_sub_0151(4, 18, 1, 0, (bp - 6), bp, 2138)
    -- 085A
    v68 = M.level10_inf_sub_0151(4, 19, 1, 0, (bp - 6), bp, 2145)
    -- 0861
    v69 = M.level10_inf_sub_06A2((bp - 2), bp, 2148)
    -- 0864
    v70 = M.level10_inf_sub_015E(0, 20, 2, 0, (bp - 6), bp, 2154)
    -- 086A
    ctx = {}
    RET = i16(olol_setWallType(0, 0, 5, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(315, 1, ctx))
            goto L087F
    -- 0876
    ::L0876::
    v71 = M.level10_inf_sub_0151(4, 21, 2, 0, (bp - 6), bp, 2172)
    -- 087C
    v72 = M.level10_inf_sub_06A2((bp - 2), bp, 2175)
    -- 087F
    ::L087F::
            goto L0889
    -- 0880
    ::L0880::
    v73 = M.level10_inf_sub_0151(4, 12, 2, 0, (bp - 6), bp, 2182)
    -- 0886
    v74 = M.level10_inf_sub_06A2((bp - 2), bp, 2185)
    -- 0889
    ::L0889::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the subroutine at 088E
function M.level10_inf_sub_088E(bp, sb, ra)
    local ctx = {}
    -- 088E
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(4, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(4, 6, 6, 1, ctx))
    ctx = {}
    RET = i16(olol_delay(10, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(4, 2, 1, 8, ctx))
    return RET
end

-- the subroutine at 08A1
function M.level10_inf_sub_08A1(bp, sb, ra)
    local c8
    local ctx = {}
    -- 08A1
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c8 = i16((0) + (i16((RET) - (1))))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, i16((0) + (i16((RET) - (1)))), ctx))
    return RET
end

-- the subroutine at 08AF
function M.level10_inf_sub_08AF(bp, sb, ra)
    local v75, v76
    local ctx = {}
    -- 08AF
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    v75 = M.level10_inf_sub_088E((bp - 2), bp, 2228)
    -- 08B4
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(3, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 1, 3, 6, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(140, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(1, 4, 10, 6, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    v76 = M.level10_inf_sub_08A1((bp - 2), bp, 2253)
    -- 08CD
    ::L08CD::
    ctx = {}
    RET = i16(olol_characterSays(-2, -1, -1, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L08D9
        end
    -- 08D7
    ctx = {}
    RET = i16(olol_update(ctx))
            goto L08CD
    -- 08D9
    ::L08D9::
    return RET
end

-- the subroutine at 08DA
function M.level10_inf_sub_08DA(a1, a2, a3, a4, bp, sb, ra)
    local F = M.frame(2266)
    local c5, v77, v78, v79
    local ctx = {}
    -- 08DA
    v77 = M.level10_inf_sub_088E((bp - 3), bp, 2269)
    -- 08DD
    v78 = M.level10_inf_sub_0151(a1, a2, a3, a4, (bp - 7), bp, 2275)
    -- 08E3
    F.l1 = i16(v78)
    c5 = F.l1
    v79 = M.level10_inf_sub_08A1((bp - 3), bp, 2280)
    -- 08E8
    RET = i16(c5)
    return RET
end

-- the subroutine at 08EE
function M.level10_inf_sub_08EE(a1, a2, bp, sb, ra)
    local c8
    local ctx = {}
    -- 08EE
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c8) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0906
        end
    -- 08F5
    ctx = {}
    RET = i16(olol_makeItem(a1, 0, 0, ctx))
    a1 = i16(RET)
    ctx = {}
    RET = i16(olol_placeMoveLevelItem(a1, 10, 556, 64, 64, 0, ctx))
            goto L0922
    -- 0906
    ::L0906::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L091A
        end
    -- 090A
    ctx = {}
    RET = i16(olol_giveItem(a1, 0, 0, ctx))
    if ((a2) == 0) then
            goto L0919
        end
    -- 0912
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_delay(40, ctx))
    -- 0919
    ::L0919::
            goto L0922
    -- 091A
    ::L091A::
    ctx = {}
    RET = i16(olol_createHandItem(a1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_delay(40, ctx))
    -- 0922
    ::L0922::
    return RET
end

-- the subroutine at 0923
function M.level10_inf_sub_0923(bp, sb, ra)
    local v80, v81, v82, v83, v84, v85, v86, v87, v88, v89, v90, v91, v92, v93, v94, v95, v96
    local ctx = {}
    -- 0923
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
    RET = i16(olol_loadSoundFile(281, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(281, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(6, 0, 112, 0, 0, i16((i16((4) | (32))) | (8)), ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(78, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L09C2
        end
    -- 0955
    ctx = {}
    RET = i16(olol_setGameFlag(78, 1, ctx))
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(6, ctx))
    if ((RET) == 0) then
            goto L0967
        end
    -- 095F
    v80 = M.level10_inf_sub_0151(6, 51, 1, 0, (bp - 6), bp, 2405)
    -- 0965
            goto L096E
    -- 0967
    ::L0967::
    v81 = M.level10_inf_sub_0151(6, 39, 1, 0, (bp - 6), bp, 2413)
    -- 096D
    -- 096E
    ::L096E::
    v82 = M.level10_inf_sub_015E(0, 40, 1, 0, (bp - 6), bp, 2420)
    -- 0974
    v83 = M.level10_inf_sub_015E(0, 41, 1, 0, (bp - 6), bp, 2427)
    -- 097B
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(6, ctx))
    if ((RET) == 0) then
            goto L0991
        end
    -- 0982
    v84 = M.level10_inf_sub_0151(6, 52, 1, 0, (bp - 6), bp, 2440)
    -- 0988
    v85 = M.level10_inf_sub_0151(6, 53, 1, 0, (bp - 6), bp, 2447)
    -- 098F
            goto L099F
    -- 0991
    ::L0991::
    v86 = M.level10_inf_sub_0151(6, 42, 1, 0, (bp - 6), bp, 2455)
    -- 0997
    v87 = M.level10_inf_sub_0151(6, 43, 1, 0, (bp - 6), bp, 2462)
    -- 099E
    -- 099F
    ::L099F::
    v88 = M.level10_inf_sub_08EE(198, 1, (bp - 4), bp, 2468)
    -- 09A4
    v89 = M.level10_inf_sub_015E(3, 44, 1, 0, (bp - 6), bp, 2475)
    -- 09AB
    v90 = M.level10_inf_sub_0151(6, 45, 1, 0, (bp - 6), bp, 2482)
    -- 09B2
    v91 = M.level10_inf_sub_015E(3, 46, 1, 0, (bp - 6), bp, 2489)
    -- 09B9
    v92 = M.level10_inf_sub_0151(6, 47, 1, 0, (bp - 6), bp, 2496)
    -- 09C0
            goto L09E1
    -- 09C2
    ::L09C2::
    v93 = M.level10_inf_sub_0151(6, 57, 1, 0, (bp - 6), bp, 2504)
    -- 09C8
    v94 = M.level10_inf_sub_015E(0, 58, 1, 0, (bp - 6), bp, 2511)
    -- 09CF
    v95 = M.level10_inf_sub_0151(6, 59, 2, 0, (bp - 6), bp, 2518)
    -- 09D6
    ctx = {}
    RET = i16(olol_playMusicTrack(284, ctx))
    v96 = M.level10_inf_sub_00AC(556, 0, (bp - 4), bp, 2528)
    -- 09E0
    -- 09E1
    ::L09E1::
    return RET
end

-- the function 556: the mask of the trigger 0x4003
function M.level10_inf_f556(bp, sb, ra)
    local v100, v101, v102, v103, v104, v105, v106, v107, v108, v109, v110, v111, v112, v113, v114, v115, v116, v117, v118, v119, v120, v121, v122, v123, v124, v97, v98, v99
    local ctx = {}
    -- 09E3
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L09F4
        end
    -- 09E8
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L09F3
        end
    -- 09EE
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 09F3
    ::L09F3::
    do
        return RET
    end
    -- 09F4
    ::L09F4::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0BAF
        end
    -- 09FA
    ctx = {}
    RET = i16(olol_testGameFlag(310, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B50
        end
    -- 0A03
    ctx = {}
    RET = i16(olol_loadSoundFile(282, ctx))
    v97 = M.level10_inf_sub_0047(7, 2, 1, 1, (bp - 6), bp, 2573)
    -- 0A0D
    ctx = {}
    RET = i16(olol_playMusicTrack(282, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(8, 0, i16((112) + (53)), 7, 0, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(9, 3, 260, 13, 1, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 0, 1, 4, 0, 1, 178, 1, 141, 3, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(3, 1, 5, 4, 0, 0, 103, 1, 141, 3, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(3, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(77, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A68
        end
    -- 0A50
    ctx = {}
    RET = i16(olol_initAnimStruct(10, 4, 165, 7, 6, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(11, 1, i16((112) + (104)), 8, 7, i16((8) | (32)), ctx))
            goto L0A7F
    -- 0A68
    ::L0A68::
    ctx = {}
    RET = i16(olol_initAnimStruct(12, 4, 166, 8, 6, i16((8) | (32)), ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(13, 1, i16((112) + (104)), 8, 7, i16((8) | (32)), ctx))
    -- 0A7F
    ::L0A7F::
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 0, 1, 6, 4, 1, 15, 1, 138, 3, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 1, 2, 3, 3, 2, 5, 1, 138, 3, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 2, 1, 6, 2, 3, 5, 1, 138, 3, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 3, 1, 2, 0, 4, 120, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(4, 4, 2, 3, 4, 0, 5, 1, 138, 3, ctx))
    v98 = M.level10_inf_sub_08A1((bp - 2), bp, 2753)
    -- 0AC1
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(73, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B0F
        end
    -- 0ACA
    ctx = {}
    RET = i16(olol_setGameFlag(73, 1, ctx))
    v99 = M.level10_inf_sub_08AF((bp - 2), bp, 2768)
    -- 0AD0
    v100 = M.level10_inf_sub_015E(3, 24, 1, 0, (bp - 6), bp, 2774)
    -- 0AD6
    v101 = M.level10_inf_sub_08DA(10, 25, 1, 0, (bp - 6), bp, 2781)
    -- 0ADD
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    v102 = M.level10_inf_sub_015E(0, 26, 1, 0, (bp - 6), bp, 2792)
    -- 0AE8
    v103 = M.level10_inf_sub_08DA(10, 27, 1, 0, (bp - 6), bp, 2799)
    -- 0AEF
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 220, 0, ctx))
    if ((RET) == 0) then
            goto L0B0C
        end
    -- 0AF9
    v104 = M.level10_inf_sub_015E(0, 37, 1, 0, (bp - 6), bp, 2815)
    -- 0AFF
    v105 = M.level10_inf_sub_08DA(10, 38, 1, 0, (bp - 6), bp, 2822)
    -- 0B06
    v106 = M.level10_inf_sub_08AF((bp - 2), bp, 2825)
    -- 0B09
    v107 = M.level10_inf_sub_0923((bp - 2), bp, 2827)
    -- 0B0B
            goto L0B0E
    -- 0B0C
    ::L0B0C::
    v108 = M.level10_inf_sub_08AF((bp - 2), bp, 2830)
    -- 0B0E
    ::L0B0E::
            goto L0B4F
    -- 0B0F
    ::L0B0F::
    ctx = {}
    RET = i16(olol_testGameFlag(78, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B44
        end
    -- 0B17
    v109 = M.level10_inf_sub_08DA(10, 34, 1, 0, (bp - 6), bp, 2845)
    -- 0B1D
    ctx = {}
    RET = i16(olol_checkPartyForItemType(-1, 220, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B31
        end
    -- 0B29
    v110 = M.level10_inf_sub_015E(0, 35, 2, 0, (bp - 6), bp, 2863)
    -- 0B2F
            goto L0B43
    -- 0B31
    ::L0B31::
    v111 = M.level10_inf_sub_015E(0, 37, 1, 0, (bp - 6), bp, 2871)
    -- 0B37
    v112 = M.level10_inf_sub_08DA(10, 38, 1, 0, (bp - 6), bp, 2878)
    -- 0B3E
    v113 = M.level10_inf_sub_08AF((bp - 2), bp, 2881)
    -- 0B41
    v114 = M.level10_inf_sub_0923((bp - 2), bp, 2883)
    -- 0B43
    ::L0B43::
            goto L0B4F
    -- 0B44
    ::L0B44::
    v115 = M.level10_inf_sub_08AF((bp - 2), bp, 2886)
    -- 0B46
    v116 = M.level10_inf_sub_08DA(10, 56, 2, 0, (bp - 6), bp, 2892)
    -- 0B4C
    v117 = M.level10_inf_sub_0923((bp - 2), bp, 2895)
    -- 0B4F
    ::L0B4F::
            goto L0BA7
    -- 0B50
    ::L0B50::
    ctx = {}
    RET = i16(olol_testGameFlag(311, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0B9F
        end
    -- 0B59
    ctx = {}
    RET = i16(olol_loadSoundFile(312, ctx))
    v118 = M.level10_inf_sub_0047(14, 2, 1, 1, (bp - 6), bp, 2915)
    -- 0B63
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(312, ctx))
    ctx = {}
    RET = i16(olol_dummy1(ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(15, 0, i16((112) + (10)), 10, 0, i16((8) | (32)), ctx))
    v119 = M.level10_inf_sub_0151(15, 60, 2, 0, (bp - 6), bp, 2943)
    -- 0B7F
    v120 = M.level10_inf_sub_06A2((bp - 2), bp, 2946)
    -- 0B82
    v121 = M.level10_inf_sub_015E(0, 61, 1, 0, (bp - 6), bp, 2952)
    -- 0B88
    v122 = M.level10_inf_sub_0151(15, 62, 2, 0, (bp - 6), bp, 2959)
    -- 0B8F
    v123 = M.level10_inf_sub_06A2((bp - 2), bp, 2962)
    -- 0B92
    ctx = {}
    RET = i16(olol_setGameFlag(311, 1, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(261, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
            goto L0BA7
    -- 0B9F
    ::L0B9F::
    v124 = M.level10_inf_sub_0047(14, 2, 1, 1, (bp - 6), bp, 2981)
    -- 0BA5
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    -- 0BA7
    ::L0BA7::
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L0BAF
        end
    -- 0BAB
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0BAF
    ::L0BAF::
    return RET
end

-- the function 588: the mask of the trigger 0x0040
function M.level10_inf_f588(bp, sb, ra)
    local c128, c8, v125, v126, v127, v129, v130, v131, v132, v133, v134, v135, v136, v137
    local ctx = {}
    -- 0BB1
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0BE5
        end
    -- 0BC2
    ctx = {}
    RET = i16(olol_testGameFlag(311, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0BD2
        end
    -- 0BCB
    v125 = M.level10_inf_sub_08DA(10, 33, 2, 0, (bp - 6), bp, 3025)
    -- 0BD1
    -- 0BD2
    ::L0BD2::
    ctx = {}
    RET = i16(olol_loadSoundFile(261, ctx))
    v126 = M.level10_inf_sub_00AC(556, 0, (bp - 4), bp, 3035)
    -- 0BDB
    ctx = {}
    RET = i16(olol_dummy1(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(261, ctx))
    do
        return RET
    end
    -- 0BE5
    ::L0BE5::
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(311, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0C9A
        end
    -- 0BF0
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 4, 139, 121, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0C03
        end
    -- 0BFC
    v127 = M.level10_inf_sub_08DA(10, 32, 1, 0, (bp - 6), bp, 3074)
    -- 0C02
    -- 0C03
    ::L0C03::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(147, 28, 166, 57, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(167, 9, 190, 76, ctx))
    c128 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(192, 47, 210, 73, ctx))
    if ((((((c128) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C43
        end
    -- 0C28
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0C38
        end
    -- 0C30
    v129 = M.level10_inf_sub_08DA(10, 31, 1, 0, (bp - 6), bp, 3126)
    -- 0C36
            goto L0C3F
    -- 0C38
    ::L0C38::
    v130 = M.level10_inf_sub_08DA(10, 29, 1, 0, (bp - 6), bp, 3134)
    -- 0C3E
    -- 0C3F
    ::L0C3F::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    -- 0C43
    ::L0C43::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 18, 270, 46, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(243, 23, 277, 46, ctx))
    c128 = ((((c8) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(226, 40, 255, 95, ctx))
    if ((((((c128) ~= 0) or ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0C71
        end
    -- 0C68
    v131 = M.level10_inf_sub_08AF((bp - 2), bp, 3178)
    -- 0C6A
    v132 = M.level10_inf_sub_015E(3, 28, 2, 0, (bp - 6), bp, 3184)
    -- 0C70
    -- 0C71
    ::L0C71::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(192, 9, 224, 53, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0C99
        end
    -- 0C7E
    ctx = {}
    RET = i16(olol_testGameFlag(77, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0C8E
        end
    -- 0C86
    v133 = M.level10_inf_sub_08DA(10, 30, 1, 0, (bp - 6), bp, 3212)
    -- 0C8C
            goto L0C95
    -- 0C8E
    ::L0C8E::
    v134 = M.level10_inf_sub_08DA(10, 36, 1, 0, (bp - 6), bp, 3220)
    -- 0C94
    -- 0C95
    ::L0C95::
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(4, 0, ctx))
    -- 0C99
    ::L0C99::
            goto L0CD5
    -- 0C9A
    ::L0C9A::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(113, 80, 249, 118, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0CAD
        end
    -- 0CA6
    v135 = M.level10_inf_sub_015E(3, 63, 2, 0, (bp - 6), bp, 3244)
    -- 0CAC
    -- 0CAD
    ::L0CAD::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(183, 15, 224, 68, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0CC2
        end
    -- 0CBA
    v136 = M.level10_inf_sub_015E(0, 65, 2, 0, (bp - 6), bp, 3264)
    -- 0CC0
            goto L0CD5
    -- 0CC2
    ::L0CC2::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 0, 226, 61, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0CD5
        end
    -- 0CCE
    v137 = M.level10_inf_sub_015E(0, 64, 2, 0, (bp - 6), bp, 3284)
    -- 0CD4
    -- 0CD5
    ::L0CD5::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 557: the mask of the trigger 0x0040
function M.level10_inf_f557(bp, sb, ra)
    local F = M.frame(3291)
    local c49, c8, p148, v138, v139, v140, v141, v142, v143, v144, v145, v146, v147
    local ctx = {}
    -- 0CDB
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0D2B
        end
    -- 0CEF
    v138 = M.level10_inf_sub_08EE(211, 0, (bp - 5), bp, 3316)
    -- 0CF4
    v139 = M.level10_inf_sub_08EE(211, 0, (bp - 5), bp, 3322)
    -- 0CFA
    v140 = M.level10_inf_sub_0151(6, 50, 2, 0, (bp - 7), bp, 3329)
    -- 0D01
    ctx = {}
    RET = i16(olol_checkForCertainPartyMember(6, ctx))
    if ((RET) == 0) then
            goto L0D15
        end
    -- 0D08
    v141 = M.level10_inf_sub_08EE(264, 0, (bp - 5), bp, 3341)
    -- 0D0D
    v142 = M.level10_inf_sub_0151(6, 55, 2, 0, (bp - 7), bp, 3348)
    -- 0D14
    -- 0D15
    ::L0D15::
    ctx = {}
    RET = i16(olol_loadSoundFile(261, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    v143 = M.level10_inf_sub_00AC(556, 0, (bp - 5), bp, 3361)
    -- 0D21
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(261, ctx))
    do
        return RET
    end
    -- 0D2B
    ::L0D2B::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(174, 69, 268, 108, ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(203, 38, 263, 71, ctx))
    p148 = (F.l1 or 0)
    if ((((((c8) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0D7B
        end
    -- 0D40
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((F.l1) == (241)) and 1 or 0))) == 0) then
            goto L0D74
        end
    -- 0D4F
    c49 = F.l1
    ctx = {}
    RET = i16(olol_testGameFlag(316, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D6C
        end
    -- 0D58
    v144 = M.level10_inf_sub_0151(6, 48, 1, 0, (bp - 7), bp, 3422)
    -- 0D5E
    v145 = M.level10_inf_sub_015E(0, 49, 2, 0, (bp - 7), bp, 3429)
    -- 0D65
    ctx = {}
    RET = i16(olol_setGameFlag(316, 1, ctx))
            goto L0D73
    -- 0D6C
    ::L0D6C::
    v146 = M.level10_inf_sub_0151(6, 54, 2, 0, (bp - 7), bp, 3442)
    -- 0D72
    -- 0D73
    ::L0D73::
    p148 = c49
            goto L0D7B
    -- 0D74
    ::L0D74::
    c49 = F.l1
    v147 = M.level10_inf_sub_0151(6, 79, 2, 0, (bp - 7), bp, 3450)
    -- 0D7A
    p148 = c49
    -- 0D7B
    ::L0D7B::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the function 265: the mask of the trigger 0x0040
function M.level10_inf_f265(bp, sb, ra)
    local v149
    local ctx = {}
    -- 0D82
    v149 = M.level10_inf_sub_016F(482, 25, 267, 0, (bp - 6), bp, 3466)
    -- 0D8A
    return RET
end

-- the function 302: the mask of the trigger 0x0040
function M.level10_inf_f302(bp, sb, ra)
    local v150
    local ctx = {}
    -- 0D8D
    v150 = M.level10_inf_sub_016F(483, 25, 218, 0, (bp - 6), bp, 3477)
    -- 0D95
    return RET
end

-- the function 317: the mask of the trigger 0x0040
function M.level10_inf_f317(bp, sb, ra)
    local v151
    local ctx = {}
    -- 0D98
    v151 = M.level10_inf_sub_016F(484, 25, 217, 0, (bp - 6), bp, 3488)
    -- 0DA0
    return RET
end

-- the function 322: the mask of the trigger 0x0040
function M.level10_inf_f322(bp, sb, ra)
    local v152
    local ctx = {}
    -- 0DA3
    v152 = M.level10_inf_sub_016F(485, 25, 216, 0, (bp - 6), bp, 3499)
    -- 0DAB
    return RET
end

-- the function 312: the mask of the trigger 0x0040
function M.level10_inf_f312(bp, sb, ra)
    local v153
    local ctx = {}
    -- 0DAE
    v153 = M.level10_inf_sub_016F(486, 100, 266, 0, (bp - 6), bp, 3510)
    -- 0DB6
    return RET
end

-- the function 236: the mask of the trigger 0x0040
function M.level10_inf_f236(bp, sb, ra)
    local v154
    local ctx = {}
    -- 0DB9
    v154 = M.level10_inf_sub_016F(487, 25, 225, 0, (bp - 6), bp, 3521)
    -- 0DC1
    return RET
end

-- the function 587: the mask of the trigger 0x0040
function M.level10_inf_f587(bp, sb, ra)
    local v155
    local ctx = {}
    -- 0DC4
    v155 = M.level10_inf_sub_016F(488, 25, 262, 3, (bp - 6), bp, 3532)
    -- 0DCC
    return RET
end

-- the function 643: the mask of the trigger 0x0040
function M.level10_inf_f643(bp, sb, ra)
    local v156
    local ctx = {}
    -- 0DCF
    v156 = M.level10_inf_sub_016F(489, 25, 267, 0, (bp - 6), bp, 3543)
    -- 0DD7
    return RET
end

-- the function 693: the mask of the trigger 0x0040
function M.level10_inf_f693(bp, sb, ra)
    local v157
    local ctx = {}
    -- 0DDA
    v157 = M.level10_inf_sub_016F(490, 25, 217, 0, (bp - 6), bp, 3554)
    -- 0DE2
    return RET
end

-- the function 505: the mask of the trigger 0x0040
function M.level10_inf_f505(bp, sb, ra)
    local v158
    local ctx = {}
    -- 0DE5
    v158 = M.level10_inf_sub_016F(491, 25, 218, 0, (bp - 6), bp, 3565)
    -- 0DED
    return RET
end

-- the function 598: the mask of the trigger 0x0040
function M.level10_inf_f598(bp, sb, ra)
    local c8, v159
    local ctx = {}
    -- 0DF0
    ctx = {}
    RET = i16(olol_rollDice(1, 7, ctx))
    c8 = i16((RET) + (2))
    v159 = M.level10_inf_sub_016F(492, 25, 243, c8, (bp - 6), bp, 3583)
    -- 0DFF
    return RET
end

-- the function 542: the mask of the trigger 0x0040
function M.level10_inf_f542(bp, sb, ra)
    local v160
    local ctx = {}
    -- 0E02
    v160 = M.level10_inf_sub_016F(493, 25, 119, 0, (bp - 6), bp, 3593)
    -- 0E09
    return RET
end

-- the function 482: the mask of the trigger 0x0040
function M.level10_inf_f482(bp, sb, ra)
    local v161
    local ctx = {}
    -- 0E0C
    v161 = M.level10_inf_sub_016F(494, 25, 267, 0, (bp - 6), bp, 3604)
    -- 0E14
    return RET
end

-- the function 199: the mask of the trigger 0x0040
function M.level10_inf_f199(bp, sb, ra)
    local c8, v162
    local ctx = {}
    -- 0E17
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c8 = i16((RET) + (3))
    v162 = M.level10_inf_sub_016F(495, 25, 243, c8, (bp - 6), bp, 3622)
    -- 0E26
    return RET
end

-- the function 717: the mask of the trigger 0x0040
function M.level10_inf_f717(bp, sb, ra)
    local F = M.frame(3625)
    local c13, c14, c8, p163, p164, p165
    local ctx = {}
    -- 0E29
    ctx = {}
    RET = i16(olol_testGameFlag(496, ctx))
    c8 = ((((RET) == (1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c8) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0E38
        end
    -- 0E36
    do
        return RET
    end
    -- 0E38
    ::L0E38::
    ctx = {}
    RET = i16(olol_setGameFlag(496, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    p164 = (F.l1 or 0)
    p165 = (F.l2 or 0)
    if ((((((90) >= (RET)) and 1 or 0))) == 0) then
            goto L0E7F
        end
    -- 0E47
    ctx = {}
    RET = i16(olol_getSelectedCharacter(ctx))
    F.l1 = i16(RET)
    c13 = F.l1
    c14 = F.l1
    ctx = {}
    RET = i16(olol_inflictDamage(F.l1, 2, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getCharacterStat(c14, 15, 0, ctx))
    F.l2 = i16(RET)
    p163 = F.l2
    if ((((((0) > (F.l2)) and 1 or 0))) == 0) then
            goto L0E60
        end
    -- 0E5E
    F.l2 = i16(0)
    p163 = F.l2
    -- 0E60
    ::L0E60::
    ctx = {}
    ctx[1] = p163
    RET = i16(olol_playCharacterScriptChat(p163, 0, 80, ctx))
    ctx = {}
    RET = i16(olol_checkPartyForItemType(c14, 225, 1, ctx))
    p164 = c14
    p165 = p163
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L0E7F
        end
    -- 0E70
    ctx = {}
    RET = i16(olol_paralyzePoisonCharacter(c14, i16(shl((1), (7))), i16((i16(shl((1), (3)))) | (i16(shl((1), (7))))), 100, 1, ctx))
    p164 = c14
    p165 = p163
    -- 0E7F
    ::L0E7F::
    return RET
end

-- the function 184: the mask of the trigger 0x0040
function M.level10_inf_f184(bp, sb, ra)
    local v166
    local ctx = {}
    -- 0E82
    v166 = M.level10_inf_sub_016F(497, 25, 267, 0, (bp - 6), bp, 3722)
    -- 0E8A
    return RET
end

-- the function 427: the mask of the trigger 0x0040
function M.level10_inf_f427(bp, sb, ra)
    local v167
    local ctx = {}
    -- 0E8D
    v167 = M.level10_inf_sub_016F(498, 25, 248, 0, (bp - 6), bp, 3733)
    -- 0E95
    return RET
end

-- the function 456: the mask of the trigger 0x0040
function M.level10_inf_f456(bp, sb, ra)
    local v168
    local ctx = {}
    -- 0E98
    v168 = M.level10_inf_sub_016F(499, 25, 218, 0, (bp - 6), bp, 3744)
    -- 0EA0
    return RET
end

-- the function 277: the mask of the trigger 0x0040
function M.level10_inf_f277(bp, sb, ra)
    local c8, v169
    local ctx = {}
    -- 0EA3
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c8 = i16((RET) + (4))
    v169 = M.level10_inf_sub_016F(500, 25, 243, c8, (bp - 6), bp, 3762)
    -- 0EB2
    return RET
end

-- the function 187: the mask of the trigger 0x0040
function M.level10_inf_f187(bp, sb, ra)
    local c8, v170
    local ctx = {}
    -- 0EB5
    ctx = {}
    RET = i16(olol_rollDice(1, 15, ctx))
    c8 = i16((RET) + (5))
    v170 = M.level10_inf_sub_016F(501, 25, 243, c8, (bp - 6), bp, 3780)
    -- 0EC4
    return RET
end

-- the function 247: the mask of the trigger 0x0040
function M.level10_inf_f247(bp, sb, ra)
    local c8, v171
    local ctx = {}
    -- 0EC7
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c8 = RET
    v171 = M.level10_inf_sub_016F(502, 25, 243, c8, (bp - 6), bp, 3796)
    -- 0ED4
    return RET
end

-- the function 108: the mask of the trigger 0x0040
function M.level10_inf_f108(bp, sb, ra)
    local c8, v172
    local ctx = {}
    -- 0ED7
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c8 = RET
    v172 = M.level10_inf_sub_016F(503, 25, 243, c8, (bp - 6), bp, 3812)
    -- 0EE4
    return RET
end

-- the function 293: the mask of the trigger 0x0040
function M.level10_inf_f293(bp, sb, ra)
    local c8, v173
    local ctx = {}
    -- 0EE7
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c8 = RET
    v173 = M.level10_inf_sub_016F(504, 25, 243, c8, (bp - 6), bp, 3828)
    -- 0EF4
    return RET
end

-- the function 486: the mask of the trigger 0x0040
function M.level10_inf_f486(bp, sb, ra)
    local c8, v174
    local ctx = {}
    -- 0EF7
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c8 = RET
    v174 = M.level10_inf_sub_016F(505, 25, 243, c8, (bp - 6), bp, 3844)
    -- 0F04
    return RET
end

-- the function 133: the mask of the trigger 0x0040
function M.level10_inf_f133(bp, sb, ra)
    local ctx = {}
    -- 0F07
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F1D
        end
    -- 0F0D
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0F1D
        end
    -- 0F18
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 81, ctx))
    -- 0F1D
    ::L0F1D::
    return RET
end

-- the function 314: the mask of the trigger 0x0040
function M.level10_inf_f314(bp, sb, ra)
    local ctx = {}
    -- 0F1F
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F35
        end
    -- 0F25
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0F35
        end
    -- 0F30
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 81, ctx))
    -- 0F35
    ::L0F35::
    return RET
end

-- the function 339: the mask of the trigger 0x0040
function M.level10_inf_f339(bp, sb, ra)
    local ctx = {}
    -- 0F37
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F4D
        end
    -- 0F3D
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0F4D
        end
    -- 0F48
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 81, ctx))
    -- 0F4D
    ::L0F4D::
    return RET
end

-- the function 117: the mask of the trigger 0x0040
function M.level10_inf_f117(bp, sb, ra)
    local ctx = {}
    -- 0F4F
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F65
        end
    -- 0F55
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0F65
        end
    -- 0F60
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 81, ctx))
    -- 0F65
    ::L0F65::
    return RET
end

-- the function 242: the mask of the trigger 0x0040
function M.level10_inf_f242(bp, sb, ra)
    local ctx = {}
    -- 0F67
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F7D
        end
    -- 0F6D
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0F7D
        end
    -- 0F78
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 81, ctx))
    -- 0F7D
    ::L0F7D::
    return RET
end

-- the function 368: the mask of the trigger 0x0040
function M.level10_inf_f368(bp, sb, ra)
    local ctx = {}
    -- 0F7F
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F95
        end
    -- 0F85
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0F95
        end
    -- 0F90
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 81, ctx))
    -- 0F95
    ::L0F95::
    return RET
end

-- the function 405: the mask of the trigger 0x0040
function M.level10_inf_f405(bp, sb, ra)
    local ctx = {}
    -- 0F97
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0FAD
        end
    -- 0F9D
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0FAD
        end
    -- 0FA8
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 81, ctx))
    -- 0FAD
    ::L0FAD::
    return RET
end

-- the function 410: the mask of the trigger 0x0040
function M.level10_inf_f410(bp, sb, ra)
    local ctx = {}
    -- 0FAF
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0FC5
        end
    -- 0FB5
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0FC5
        end
    -- 0FC0
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 81, ctx))
    -- 0FC5
    ::L0FC5::
    return RET
end

-- the function 580: the mask of the trigger 0x0040
function M.level10_inf_f580(bp, sb, ra)
    local ctx = {}
    -- 0FC7
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0FDD
        end
    -- 0FCD
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0FDD
        end
    -- 0FD8
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 82, ctx))
    -- 0FDD
    ::L0FDD::
    return RET
end

-- the function 267: the mask of the trigger 0x0040
function M.level10_inf_f267(bp, sb, ra)
    local ctx = {}
    -- 0FDF
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0FF5
        end
    -- 0FE5
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L0FF5
        end
    -- 0FF0
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 82, ctx))
    -- 0FF5
    ::L0FF5::
    return RET
end

-- the function 332: the mask of the trigger 0x0040
function M.level10_inf_f332(bp, sb, ra)
    local ctx = {}
    -- 0FF7
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L100D
        end
    -- 0FFD
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L100D
        end
    -- 1008
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 82, ctx))
    -- 100D
    ::L100D::
    return RET
end

-- the function 543: the mask of the trigger 0x0040
function M.level10_inf_f543(bp, sb, ra)
    local ctx = {}
    -- 100F
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1025
        end
    -- 1015
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L1025
        end
    -- 1020
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 82, ctx))
    -- 1025
    ::L1025::
    return RET
end

-- the function 370: the mask of the trigger 0x0040
function M.level10_inf_f370(bp, sb, ra)
    local ctx = {}
    -- 1027
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L103D
        end
    -- 102D
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(191, 48, 231, 97, ctx))
    if ((RET) == 0) then
            goto L103D
        end
    -- 1038
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 82, ctx))
    -- 103D
    ::L103D::
    return RET
end

-- the function 569: the mask of the trigger 0x0040
function M.level10_inf_f569(bp, sb, ra)
    local ctx = {}
    -- 103F
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1055
        end
    -- 1045
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(195, 71, 233, 102, ctx))
    if ((RET) == 0) then
            goto L1055
        end
    -- 1050
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 83, ctx))
    -- 1055
    ::L1055::
    return RET
end

-- the function 637: the mask of the trigger 0x0040
function M.level10_inf_f637(bp, sb, ra)
    local ctx = {}
    -- 1057
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L106D
        end
    -- 105D
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(195, 71, 233, 102, ctx))
    if ((RET) == 0) then
            goto L106D
        end
    -- 1068
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 83, ctx))
    -- 106D
    ::L106D::
    return RET
end

-- the function 732: the mask of the trigger 0x0040
function M.level10_inf_f732(bp, sb, ra)
    local ctx = {}
    -- 106F
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L1085
        end
    -- 1075
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(195, 71, 233, 102, ctx))
    if ((RET) == 0) then
            goto L1085
        end
    -- 1080
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 83, ctx))
    -- 1085
    ::L1085::
    return RET
end

-- the function 666: the mask of the trigger 0x0040
function M.level10_inf_f666(bp, sb, ra)
    local ctx = {}
    -- 1087
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L109D
        end
    -- 108D
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(195, 71, 233, 102, ctx))
    if ((RET) == 0) then
            goto L109D
        end
    -- 1098
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 83, ctx))
    -- 109D
    ::L109D::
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
    { name = "level10_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level10_inf_sub_0021", kind = "subroutine", index = 33, formals = 3, frame = 3 },
    { name = "level10_inf_sub_0040", kind = "subroutine", index = 64, formals = 1, frame = 3 },
    { name = "level10_inf_sub_0047", kind = "subroutine", index = 71, formals = 4, frame = 3 },
    { name = "level10_inf_sub_0078", kind = "subroutine", index = 120, formals = 3, frame = 3 },
    { name = "level10_inf_sub_009F", kind = "subroutine", index = 159, formals = 0, frame = 3 },
    { name = "level10_inf_sub_00AC", kind = "subroutine", index = 172, formals = 2, frame = 3 },
    { name = "level10_inf_sub_00B9", kind = "subroutine", index = 185, formals = 3, frame = 3 },
    { name = "level10_inf_sub_0121", kind = "subroutine", index = 289, formals = 5, frame = 3 },
    { name = "level10_inf_sub_0138", kind = "subroutine", index = 312, formals = 6, frame = 3 },
    { name = "level10_inf_sub_0151", kind = "subroutine", index = 337, formals = 4, frame = 3 },
    { name = "level10_inf_sub_015E", kind = "subroutine", index = 350, formals = 4, frame = 3 },
    { name = "level10_inf_sub_016F", kind = "subroutine", index = 367, formals = 4, frame = 3 },
    { name = "level10_inf_sub_019F", kind = "subroutine", index = 415, formals = 5, frame = 3 },
    { name = "level10_inf_sub_01E5", kind = "subroutine", index = 485, formals = 7, frame = 3 },
    { name = "level10_inf_sub_0214", kind = "subroutine", index = 532, formals = 4, frame = 3 },
    { name = "level10_inf_sub_0230", kind = "subroutine", index = 560, formals = 10, frame = 3 },
    { name = "level10_inf_sub_03B8", kind = "subroutine", index = 952, formals = 0, frame = 3 },
    { name = "level10_inf_sub_045A", kind = "subroutine", index = 1114, formals = 0, frame = 3 },
    { name = "level10_inf_sub_04AD", kind = "subroutine", index = 1197, formals = 5, frame = 3 },
    { name = "level10_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level10_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level10_inf_f713", kind = "function", index = 713, formals = 0, frame = 3 },
    { name = "level10_inf_f745", kind = "function", index = 745, formals = 0, frame = 3 },
    { name = "level10_inf_f681", kind = "function", index = 681, formals = 0, frame = 3 },
    { name = "level10_inf_f485", kind = "function", index = 485, formals = 0, frame = 3 },
    { name = "level10_inf_f161", kind = "function", index = 161, formals = 0, frame = 3 },
    { name = "level10_inf_f167", kind = "function", index = 167, formals = 0, frame = 3 },
    { name = "level10_inf_f166", kind = "function", index = 166, formals = 0, frame = 3 },
    { name = "level10_inf_f158", kind = "function", index = 158, formals = 0, frame = 3 },
    { name = "level10_inf_f157", kind = "function", index = 157, formals = 0, frame = 3 },
    { name = "level10_inf_f129", kind = "function", index = 129, formals = 0, frame = 3 },
    { name = "level10_inf_f701", kind = "function", index = 701, formals = 0, frame = 3 },
    { name = "level10_inf_f702", kind = "function", index = 702, formals = 0, frame = 3 },
    { name = "level10_inf_f703", kind = "function", index = 703, formals = 0, frame = 3 },
    { name = "level10_inf_f625", kind = "function", index = 625, formals = 0, frame = 3 },
    { name = "level10_inf_sub_06A2", kind = "subroutine", index = 1698, formals = 0, frame = 3 },
    { name = "level10_inf_f330", kind = "function", index = 330, formals = 0, frame = 3 },
    { name = "level10_inf_f362", kind = "function", index = 362, formals = 0, frame = 3 },
    { name = "level10_inf_sub_088E", kind = "subroutine", index = 2190, formals = 0, frame = 3 },
    { name = "level10_inf_sub_08A1", kind = "subroutine", index = 2209, formals = 0, frame = 3 },
    { name = "level10_inf_sub_08AF", kind = "subroutine", index = 2223, formals = 0, frame = 3 },
    { name = "level10_inf_sub_08DA", kind = "subroutine", index = 2266, formals = 4, frame = 3 },
    { name = "level10_inf_sub_08EE", kind = "subroutine", index = 2286, formals = 2, frame = 3 },
    { name = "level10_inf_sub_0923", kind = "subroutine", index = 2339, formals = 0, frame = 3 },
    { name = "level10_inf_f556", kind = "function", index = 556, formals = 0, frame = 3 },
    { name = "level10_inf_f588", kind = "function", index = 588, formals = 0, frame = 3 },
    { name = "level10_inf_f557", kind = "function", index = 557, formals = 0, frame = 3 },
    { name = "level10_inf_f265", kind = "function", index = 265, formals = 0, frame = 3 },
    { name = "level10_inf_f302", kind = "function", index = 302, formals = 0, frame = 3 },
    { name = "level10_inf_f317", kind = "function", index = 317, formals = 0, frame = 3 },
    { name = "level10_inf_f322", kind = "function", index = 322, formals = 0, frame = 3 },
    { name = "level10_inf_f312", kind = "function", index = 312, formals = 0, frame = 3 },
    { name = "level10_inf_f236", kind = "function", index = 236, formals = 0, frame = 3 },
    { name = "level10_inf_f587", kind = "function", index = 587, formals = 0, frame = 3 },
    { name = "level10_inf_f643", kind = "function", index = 643, formals = 0, frame = 3 },
    { name = "level10_inf_f693", kind = "function", index = 693, formals = 0, frame = 3 },
    { name = "level10_inf_f505", kind = "function", index = 505, formals = 0, frame = 3 },
    { name = "level10_inf_f598", kind = "function", index = 598, formals = 0, frame = 3 },
    { name = "level10_inf_f542", kind = "function", index = 542, formals = 0, frame = 3 },
    { name = "level10_inf_f482", kind = "function", index = 482, formals = 0, frame = 3 },
    { name = "level10_inf_f199", kind = "function", index = 199, formals = 0, frame = 3 },
    { name = "level10_inf_f717", kind = "function", index = 717, formals = 0, frame = 3 },
    { name = "level10_inf_f184", kind = "function", index = 184, formals = 0, frame = 3 },
    { name = "level10_inf_f427", kind = "function", index = 427, formals = 0, frame = 3 },
    { name = "level10_inf_f456", kind = "function", index = 456, formals = 0, frame = 3 },
    { name = "level10_inf_f277", kind = "function", index = 277, formals = 0, frame = 3 },
    { name = "level10_inf_f187", kind = "function", index = 187, formals = 0, frame = 3 },
    { name = "level10_inf_f247", kind = "function", index = 247, formals = 0, frame = 3 },
    { name = "level10_inf_f108", kind = "function", index = 108, formals = 0, frame = 3 },
    { name = "level10_inf_f293", kind = "function", index = 293, formals = 0, frame = 3 },
    { name = "level10_inf_f486", kind = "function", index = 486, formals = 0, frame = 3 },
    { name = "level10_inf_f133", kind = "function", index = 133, formals = 0, frame = 3 },
    { name = "level10_inf_f314", kind = "function", index = 314, formals = 0, frame = 3 },
    { name = "level10_inf_f339", kind = "function", index = 339, formals = 0, frame = 3 },
    { name = "level10_inf_f117", kind = "function", index = 117, formals = 0, frame = 3 },
    { name = "level10_inf_f242", kind = "function", index = 242, formals = 0, frame = 3 },
    { name = "level10_inf_f368", kind = "function", index = 368, formals = 0, frame = 3 },
    { name = "level10_inf_f405", kind = "function", index = 405, formals = 0, frame = 3 },
    { name = "level10_inf_f410", kind = "function", index = 410, formals = 0, frame = 3 },
    { name = "level10_inf_f580", kind = "function", index = 580, formals = 0, frame = 3 },
    { name = "level10_inf_f267", kind = "function", index = 267, formals = 0, frame = 3 },
    { name = "level10_inf_f332", kind = "function", index = 332, formals = 0, frame = 3 },
    { name = "level10_inf_f543", kind = "function", index = 543, formals = 0, frame = 3 },
    { name = "level10_inf_f370", kind = "function", index = 370, formals = 0, frame = 3 },
    { name = "level10_inf_f569", kind = "function", index = 569, formals = 0, frame = 3 },
    { name = "level10_inf_f637", kind = "function", index = 637, formals = 0, frame = 3 },
    { name = "level10_inf_f732", kind = "function", index = 732, formals = 0, frame = 3 },
    { name = "level10_inf_f666", kind = "function", index = 666, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "PGAS",
    "LAKEVIEW.CPS",
    "FORSTMIN.CPS",
    "FRANK.CPS",
    "FRANK",
    "DEDFRANK.CPS",
    "DAWN",
    "DROEK.CPS",
    "DROEK1D",
    "DROEK1C",
    "DROEK",
    "DROEKA",
    "DROEK1",
    "DROEK1A",
    "DEDROEK.CPS",
    "DEDROEK",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [713] = 16391,
    [745] = 65,
    [681] = 2,
    [485] = 22,
    [161] = 18,
    [167] = 66,
    [166] = 1024,
    [158] = 64,
    [157] = 1024,
    [129] = 131,
    [701] = 1,
    [702] = 16387,
    [703] = 67,
    [625] = 64,
    [330] = 16387,
    [362] = 64,
    [556] = 16387,
    [588] = 64,
    [557] = 64,
    [265] = 64,
    [302] = 64,
    [317] = 64,
    [322] = 64,
    [312] = 64,
    [236] = 64,
    [587] = 64,
    [643] = 64,
    [693] = 64,
    [505] = 64,
    [598] = 64,
    [542] = 64,
    [482] = 64,
    [199] = 64,
    [717] = 64,
    [184] = 64,
    [427] = 64,
    [456] = 64,
    [277] = 64,
    [187] = 64,
    [247] = 64,
    [108] = 64,
    [293] = 64,
    [486] = 64,
    [133] = 64,
    [314] = 64,
    [339] = 64,
    [117] = 64,
    [242] = 64,
    [368] = 64,
    [405] = 64,
    [410] = 64,
    [580] = 64,
    [267] = 64,
    [332] = 64,
    [543] = 64,
    [370] = 64,
    [569] = 64,
    [637] = 64,
    [732] = 64,
    [666] = 64,
}

return M
