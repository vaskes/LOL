-- Lands of Lore: the script LEVEL18.INF (the pack L18.PAK)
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
function M.level18_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    return RET
end

-- the subroutine at 0024
function M.level18_inf_sub_0024(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 0024
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, a4, 1, 0, a3, 0, ctx))
    if ((((((a2) == (1)) and 1 or 0))) == 0) then
            goto L0045
        end
    -- 0041
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    -- 0045
    ::L0045::
    if ((((((a2) == (2)) and 1 or 0))) == 0) then
            goto L004E
        end
    -- 004A
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    -- 004E
    ::L004E::
    return RET
end

-- the subroutine at 004F
function M.level18_inf_sub_004F(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 004F
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(a1, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    if ((a3) == 0) then
            goto L0068
        end
    -- 0067
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    -- 0068
    ::L0068::
    return RET
end

-- the subroutine at 0069
function M.level18_inf_sub_0069(bp, sb, ra)
    local ctx = {}
    -- 0069
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    return RET
end

-- the subroutine at 0070
function M.level18_inf_sub_0070(a1, a2, bp, sb, ra)
    local v1
    local ctx = {}
    -- 0070
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a1, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a2, ctx))
    v1 = M.level18_inf_sub_0069((bp - 2), bp, 124)
    -- 007C
    return RET
end

-- the subroutine at 007D
function M.level18_inf_sub_007D(a1, a2, a3, bp, sb, ra)
    local F = M.frame(125)
    local p2
    local ctx = {}
    -- 007D
    R[7] = i16(0)
    if ((((((a1) == (4)) and 1 or 0))) == 0) then
            goto L008B
        end
    -- 0085
    ctx = {}
    RET = i16(olol_setupDialogueButtons(3, 6, 7, 8, ctx))
    -- 008B
    ::L008B::
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0096
        end
    -- 0090
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 32, -1, -1, ctx))
    -- 0096
    ::L0096::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L00A1
        end
    -- 009B
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 33, -1, -1, ctx))
    -- 00A1
    ::L00A1::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L00A9
        end
    -- 00A6
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 00A9
    ::L00A9::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L00BE
        end
    -- 00AE
    ::L00AE::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L00BB
        end
    -- 00B3
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L00BA
        end
    -- 00B9
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 00BA
    ::L00BA::
            goto L00AE
    -- 00BB
    ::L00BB::
    F.l1 = i16(R[7])
    p2 = F.l1
            goto L00D0
    -- 00BE
    ::L00BE::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L00CA
        end
    -- 00C7
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 00CA
    ::L00CA::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p2 = F.l1
    -- 00D0
    ::L00D0::
    if ((a3) == 0) then
            goto L00D4
        end
    -- 00D3
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 00D4
    ::L00D4::
    RET = i16(p2)
    return RET
end

-- the subroutine at 00DA
function M.level18_inf_sub_00DA(a1, a2, a3, a4, a5, bp, sb, ra)
    local v3
    local ctx = {}
    -- 00DA
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L00E7
        end
    -- 00E2
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 00E7
    ::L00E7::
    v3 = M.level18_inf_sub_007D(a1, a2, a3, (bp - 5), bp, 236)
    -- 00EC
    RET = i16(v3)
    return RET
end

-- the subroutine at 00F1
function M.level18_inf_sub_00F1(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(241)
    local c5, v4
    local ctx = {}
    -- 00F1
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v4 = M.level18_inf_sub_00DA(a4, a1, a5, a3, a6, (bp - 8), bp, 254)
    -- 00FE
    F.l1 = i16(v4)
    c5 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c5)
    return RET
end

-- the subroutine at 010A
function M.level18_inf_sub_010A(a1, a2, a3, a4, bp, sb, ra)
    local v6
    local ctx = {}
    -- 010A
    v6 = M.level18_inf_sub_00F1(0, a1, a2, a3, 1, a4, (bp - 8), bp, 274)
    -- 0112
    RET = i16(v6)
    return RET
end

-- the subroutine at 0117
function M.level18_inf_sub_0117(a1, a2, a3, a4, bp, sb, ra)
    local v7
    local ctx = {}
    -- 0117
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L0126
        end
    -- 011C
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0126
    ::L0126::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v7 = M.level18_inf_sub_007D(a3, -1, 1, (bp - 5), bp, 306)
    -- 0132
    RET = i16(v7)
    return RET
end

-- the subroutine at 0137
function M.level18_inf_sub_0137(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 0137
    if ((((((((((R[0]) == (128)) and 1 or 0))) ~= 0) or ((((((R[0]) == (512)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L014B
        end
    -- 0142
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 014B
    ::L014B::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L016A
        end
    -- 0155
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
            goto L0183
    -- 016A
    ::L016A::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L017E
        end
    -- 016F
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L0183
    -- 017E
    ::L017E::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0183
    ::L0183::
    return RET
end

-- the subroutine at 0184
function M.level18_inf_sub_0184(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(388)
    local c10, c8, c9
    local ctx = {}
    -- 0184
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L0191
        end
    -- 018D
    RET = i16(0)
    do
        return RET
    end
    -- 0191
    ::L0191::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c8 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L028E
        end
    -- 019D
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c8) == (31)) and 1 or 0))) ~= 0) or ((((((c8) == (34)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0247
        end
    -- 01AF
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L01FB
        end
    -- 01B5
    if ((a4) == 0) then
            goto L01EE
        end
    -- 01B8
    c9 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L01DA
        end
    -- 01C1
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c8) == (31)) and 1 or 0))) == 0) then
            goto L01CF
        end
    -- 01C9
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 32, ctx))
            goto L01D4
    -- 01CF
    ::L01CF::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    -- 01D4
    ::L01D4::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L01E9
    -- 01DA
    ::L01DA::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c9
    ctx[5] = c8
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 01E9
    ::L01E9::
    RET = i16(0)
    do
        return RET
    end
    -- 01EE
    ::L01EE::
    c9 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 01FB
    ::L01FB::
    if ((((((F.l2) == (a3)) and 1 or 0))) == 0) then
            goto L021D
        end
    -- 0200
    c9 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c8) == (31)) and 1 or 0))) == 0) then
            goto L020F
        end
    -- 0209
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 32, ctx))
            goto L0214
    -- 020F
    ::L020F::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    -- 0214
    ::L0214::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 021D
    ::L021D::
    c9 = F.l2
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((c8) == (31)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0233
        end
    -- 0229
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 34, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0238
    -- 0233
    ::L0233::
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 35, ctx))
    -- 0238
    ::L0238::
    if ((((((0) < (c9)) and 1 or 0))) == 0) then
            goto L0242
        end
    -- 023D
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0242
    ::L0242::
    RET = i16(0)
    do
        return RET
    end
    -- 0247
    ::L0247::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0256
        end
    -- 024C
    c9 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c8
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
    -- 0256
    ::L0256::
    c9 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0275
        end
    -- 0261
    if ((((((c8) == (32)) and 1 or 0))) == 0) then
            goto L026C
        end
    -- 0266
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 36, ctx))
            goto L0271
    -- 026C
    ::L026C::
    ctx = {}
    ctx[1] = c9
    RET = i16(olol_playCharacterScriptChat(1, 0, 37, ctx))
    -- 0271
    ::L0271::
    RET = i16(0)
    do
        return RET
    end
    -- 0275
    ::L0275::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L0282
        end
    -- 027C
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L0289
    -- 0282
    ::L0282::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 0289
    ::L0289::
    RET = i16(R[7])
    do
        return RET
    end
    -- 028E
    ::L028E::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0301
        end
    -- 0294
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0301
        end
    -- 029D
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L02DC
        end
    -- 02AA
    if ((((((c8) == (31)) and 1 or 0))) == 0) then
            goto L02CD
        end
    -- 02AF
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L02C3
        end
    -- 02B4
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L02CC
    -- 02C3
    ::L02C3::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 02CC
    ::L02CC::
            goto L02DB
    -- 02CD
    ::L02CD::
    if ((((((c8) == (32)) and 1 or 0))) == 0) then
            goto L02DB
        end
    -- 02D2
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 02DB
    ::L02DB::
            goto L02E3
    -- 02DC
    ::L02DC::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    -- 02E3
    ::L02E3::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c10 = ((((RET) ~= (31)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c10) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L02FE
        end
    -- 02F4
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L0301
    -- 02FE
    ::L02FE::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 0301
    ::L0301::
    RET = i16(0)
    return RET
end

-- the subroutine at 0307
function M.level18_inf_sub_0307(bp, sb, ra)
    local v11
    local ctx = {}
    -- 0307
    v11 = M.level18_inf_sub_0184(201, 2, -1, 1, -30, 0, 3, 3, 992, 326, (bp - 12), bp, 790)
    -- 0316
    R[7] = i16(v11)
    ctx = {}
    RET = i16(olol_getWallType(992, 2, ctx))
    if ((((((RET) == (-1)) and 1 or 0))) == 0) then
            goto L032A
        end
    -- 0323
    ctx = {}
    RET = i16(olol_setWallType(993, 2, 0, ctx))
    do
        return RET
    end
    -- 032A
    ::L032A::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L0336
        end
    -- 032F
    ctx = {}
    RET = i16(olol_createHandItem(151, 0, 0, ctx))
    do
        return RET
    end
    -- 0336
    ::L0336::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L0359
        end
    -- 033B
    ctx = {}
    RET = i16(olol_getWallType(992, 3, ctx))
    if ((((((RET) == (-2)) and 1 or 0))) == 0) then
            goto L034C
        end
    -- 0345
    ctx = {}
    RET = i16(olol_createHandItem(247, 0, 0, ctx))
            goto L0352
    -- 034C
    ::L034C::
    ctx = {}
    RET = i16(olol_createHandItem(248, 0, 0, ctx))
    -- 0352
    ::L0352::
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    do
        return RET
    end
    -- 0359
    ::L0359::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L0363
        end
    -- 035E
    ctx = {}
    RET = i16(olol_createHandItem(118, 0, 0, ctx))
    -- 0363
    ::L0363::
    return RET
end

-- the subroutine at 0364
function M.level18_inf_sub_0364(bp, sb, ra)
    local F = M.frame(868)
    local c8, v12, v13
    local ctx = {}
    -- 0364
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    F.l1 = i16(RET)
    c8 = F.l1
    v12 = M.level18_inf_sub_0184(494, 0, -1, 1, -25, 0, 3, 2, 993, 327, (bp - 13), bp, 891)
    -- 037B
    R[7] = i16(v12)
    ctx = {}
    RET = i16(olol_getWallType(993, 2, ctx))
    if ((((((RET) == (-1)) and 1 or 0))) == 0) then
            goto L039A
        end
    -- 0388
    v13 = M.level18_inf_main((bp - 3), bp, 906)
    -- 038A
    ctx = {}
    RET = i16(olol_inflictDamage(-1, 2, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 2, 0, ctx))
    do
        return RET
    end
    -- 039A
    ::L039A::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L03A7
        end
    -- 039F
    ctx = {}
    RET = i16(olol_createHandItem(143, 0, 0, ctx))
    do
        return RET
    end
    -- 03A7
    ::L03A7::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L03B2
        end
    -- 03AC
    ctx = {}
    RET = i16(olol_createHandItem(219, 3, 0, ctx))
    -- 03B2
    ::L03B2::
    return RET
end

-- the subroutine at 03B4
function M.level18_inf_sub_03B4(a1, a2, a3, a4, a5, bp, sb, ra)
    local c14
    local ctx = {}
    -- 03B4
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c14 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 3, i16((RET) - (1)), a5, ctx))
    return RET
end

-- the subroutine at 03C6
function M.level18_inf_sub_03C6(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(966)
    local c15
    local ctx = {}
    -- 03C6
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L03D8
        end
    -- 03CF
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 40, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 03D8
    ::L03D8::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L03F4
        end
    -- 03E8
    c15 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c15
    RET = i16(olol_playCharacterScriptChat(1, 0, 39, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 03F4
    ::L03F4::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L0400
        end
    -- 03F9
    c15 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L0406
    -- 0400
    ::L0400::
    c15 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 0406
    ::L0406::
    if ((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L0421
        end
    -- 0417
    ctx = {}
    ctx[1] = c15
    RET = i16(olol_playCharacterScriptChat(1, 0, 38, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0421
    ::L0421::
    if ((((((c15) == (245)) and 1 or 0))) == 0) then
            goto L0451
        end
    -- 0427
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L0439
        end
    -- 042C
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c15
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0439
    ::L0439::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L0450
        end
    -- 0442
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c15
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
    -- 0450
    ::L0450::
            goto L0452
    -- 0451
    ::L0451::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 0452
    ::L0452::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L0466
        end
    -- 0457
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L0461
        end
    -- 045C
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L0466
    -- 0461
    ::L0461::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    -- 0466
    ::L0466::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c15) == (a1)) and 1 or 0))) == 0) then
            goto L0473
        end
    -- 046E
    RET = i16(2)
    do
        return RET
    end
    -- 0473
    ::L0473::
    RET = i16(1)
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level18_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 047A
    ctx = {}
    RET = i16(olol_testGameFlag(46, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0489
        end
    -- 0482
    ctx = {}
    RET = i16(olol_pitDrop(1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(46, 0, ctx))
    -- 0489
    ::L0489::
    ctx = {}
    RET = i16(olol_setMusicTrack(290, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((30) * (60)), ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level18_inf_f1025(bp, sb, ra)
    local v16, v17
    local ctx = {}
    -- 0495
    ctx = {}
    RET = i16(olol_getWallType(177, 2, ctx))
    if ((((((RET) == (71)) and 1 or 0))) == 0) then
            goto L04AA
        end
    -- 049F
    v16 = M.level18_inf_sub_03B4(209, 128, 128, 2, 4, (bp - 7), bp, 1193)
    -- 04A9
    -- 04AA
    ::L04AA::
    ctx = {}
    RET = i16(olol_getWallType(489, 3, ctx))
    if ((((((RET) == (71)) and 1 or 0))) == 0) then
            goto L04BF
        end
    -- 04B4
    v17 = M.level18_inf_sub_03B4(488, 128, 128, 3, 4, (bp - 7), bp, 1214)
    -- 04BE
    -- 04BF
    ::L04BF::
    return RET
end

-- the function 620: the mask of the trigger 0x0283
function M.level18_inf_f620(bp, sb, ra)
    local v18
    local ctx = {}
    -- 04C1
    v18 = M.level18_inf_sub_0137(620, 588, 2, 24, 689, (bp - 7), bp, 1227)
    -- 04CB
    return RET
end

-- the function 449: the mask of the trigger 0x0083
function M.level18_inf_f449(bp, sb, ra)
    local v19
    local ctx = {}
    -- 04CE
    v19 = M.level18_inf_sub_0137(449, 417, 2, 19, 198, (bp - 7), bp, 1240)
    -- 04D8
    return RET
end

-- the function 330: the mask of the trigger 0x0083
function M.level18_inf_f330(bp, sb, ra)
    local v20
    local ctx = {}
    -- 04DB
    v20 = M.level18_inf_sub_0137(330, 331, 3, 20, 329, (bp - 7), bp, 1253)
    -- 04E5
    return RET
end

-- the function 334: the mask of the trigger 0x0083
function M.level18_inf_f334(bp, sb, ra)
    local v21
    local ctx = {}
    -- 04E8
    v21 = M.level18_inf_sub_0137(334, 333, 1, 20, 335, (bp - 7), bp, 1266)
    -- 04F2
    return RET
end

-- the function 491: the mask of the trigger 0x0180
function M.level18_inf_f491(bp, sb, ra)
    local ctx = {}
    -- 04F5
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (226)) and 1 or 0))) == 0) then
            goto L051E
        end
    -- 04FF
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L050F
        end
    -- 0505
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(490, -1, 0, ctx))
            goto L051E
    -- 050F
    ::L050F::
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(490, 0, 77, ctx))
    ctx = {}
    RET = i16(olol_setWallType(490, 2, 76, ctx))
    -- 051E
    ::L051E::
    return RET
end

-- the function 264: the mask of the trigger 0x0040
function M.level18_inf_f264(bp, sb, ra)
    local ctx = {}
    -- 0520
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(266, 3, 76, 0, ctx))
    return RET
end

-- the function 397: the mask of the trigger 0x0040
function M.level18_inf_f397(bp, sb, ra)
    local c10, c22
    local ctx = {}
    -- 052C
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L055A
        end
    -- 0532
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    ctx = {}
    RET = i16(olol_getWallType(397, 3, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L0559
        end
    -- 053F
    ctx = {}
    RET = i16(olol_makeItem(10, 0, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(71, 268, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 268, 128, 128, 8, 2, -1, -1, ctx))
    -- 0559
    ::L0559::
            goto L05BF
    -- 055A
    ::L055A::
    ctx = {}
    RET = i16(olol_getWallType(397, 1, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (57)) and 1 or 0))) == 0) then
            goto L0575
        end
    -- 0566
    ctx = {}
    RET = i16(olol_playSoundEffect(31, ctx))
    ctx = {}
    RET = i16(olol_getWallType(995, 0, ctx))
    c22 = RET
    ctx = {}
    RET = i16(olol_setWallType(397, 1, RET, ctx))
    do
        return RET
    end
    -- 0575
    ::L0575::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(157, 47, 178, 75, ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(220, 47, 243, 75, ctx))
    if ((((((c10) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0594
        end
    -- 058A
    ctx = {}
    RET = i16(olol_playSoundEffect(33, ctx))
    ctx = {}
    RET = i16(olol_setWallType(397, 1, 57, ctx))
    do
        return RET
    end
    -- 0594
    ::L0594::
    ctx = {}
    RET = i16(olol_playSoundEffect(29, ctx))
    if ((((((R[7]) == (29)) and 1 or 0))) == 0) then
            goto L05AE
        end
    -- 059C
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(429, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(397, 1, 28, ctx))
    ctx = {}
    RET = i16(olol_setWallType(995, 0, 28, ctx))
    do
        return RET
    end
    -- 05AE
    ::L05AE::
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(429, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(397, 1, 29, ctx))
    ctx = {}
    RET = i16(olol_setWallType(995, 0, 29, ctx))
    -- 05BF
    ::L05BF::
    return RET
end

-- the function 201: the mask of the trigger 0x0040
function M.level18_inf_f201(bp, sb, ra)
    local v23
    local ctx = {}
    -- 05C1
    v23 = M.level18_inf_sub_0307((bp - 2), bp, 1475)
    -- 05C3
    return RET
end

-- the function 233: the mask of the trigger 0x0400
function M.level18_inf_f233(bp, sb, ra)
    local v24
    local ctx = {}
    -- 05C5
    v24 = M.level18_inf_sub_0307((bp - 2), bp, 1479)
    -- 05C7
    return RET
end

-- the function 494: the mask of the trigger 0x0040
function M.level18_inf_f494(bp, sb, ra)
    local v25
    local ctx = {}
    -- 05C9
    v25 = M.level18_inf_sub_0364((bp - 2), bp, 1483)
    -- 05CB
    return RET
end

-- the function 462: the mask of the trigger 0x0400
function M.level18_inf_f462(bp, sb, ra)
    local v26
    local ctx = {}
    -- 05CD
    v26 = M.level18_inf_sub_0364((bp - 2), bp, 1487)
    -- 05CF
    return RET
end

-- the function 206: the mask of the trigger 0x0040
function M.level18_inf_f206(bp, sb, ra)
    local v27
    local ctx = {}
    -- 05D1
    v27 = M.level18_inf_sub_03C6(192, 205, 2, -2, 1, -38, (bp - 8), bp, 1499)
    -- 05DB
    if ((((((v27) == (2)) and 1 or 0))) == 0) then
            goto L05E7
        end
    -- 05E1
    ctx = {}
    RET = i16(olol_setWallType(206, 2, 65, ctx))
    -- 05E7
    ::L05E7::
    return RET
end

-- the function 76: the mask of the trigger 0x0040
function M.level18_inf_f76(bp, sb, ra)
    local v28
    local ctx = {}
    -- 05E9
    v28 = M.level18_inf_sub_03C6(192, 64, 0, 0, 0, -1, (bp - 8), bp, 1522)
    -- 05F2
    if ((((((v28) == (2)) and 1 or 0))) == 0) then
            goto L05FD
        end
    -- 05F8
    ctx = {}
    RET = i16(olol_setWallType(76, 1, 65, ctx))
    -- 05FD
    ::L05FD::
    return RET
end

-- the function 137: the mask of the trigger 0x0040
function M.level18_inf_f137(bp, sb, ra)
    local v29
    local ctx = {}
    -- 05FF
    v29 = M.level18_inf_sub_03C6(197, 136, 2, -2, 0, -1, (bp - 8), bp, 1545)
    -- 0609
    if ((((((v29) == (2)) and 1 or 0))) == 0) then
            goto L0615
        end
    -- 060F
    ctx = {}
    RET = i16(olol_setWallType(137, 2, 64, ctx))
    -- 0615
    ::L0615::
    return RET
end

-- the function 386: the mask of the trigger 0x0040
function M.level18_inf_f386(bp, sb, ra)
    local v30
    local ctx = {}
    -- 0617
    v30 = M.level18_inf_sub_03C6(184, 385, 0, -2, 0, -1, (bp - 8), bp, 1569)
    -- 0621
    return RET
end

-- the function 389: the mask of the trigger 0x0040
function M.level18_inf_f389(bp, sb, ra)
    local v31
    local ctx = {}
    -- 0624
    v31 = M.level18_inf_sub_03C6(-1, 421, 1, -2, 1, 0, (bp - 8), bp, 1581)
    -- 062D
    return RET
end

-- the function 518: the mask of the trigger 0x0040
function M.level18_inf_f518(bp, sb, ra)
    local v32
    local ctx = {}
    -- 0630
    v32 = M.level18_inf_sub_03C6(193, 485, 3, -2, 1, -30, (bp - 8), bp, 1594)
    -- 063A
    if ((((((v32) == (2)) and 1 or 0))) == 0) then
            goto L0646
        end
    -- 0640
    ctx = {}
    RET = i16(olol_setWallType(518, 0, 62, ctx))
    -- 0646
    ::L0646::
    return RET
end

-- the function 140: the mask of the trigger 0x0040
function M.level18_inf_f140(bp, sb, ra)
    local ctx = {}
    -- 0648
    ctx = {}
    RET = i16(olol_getWallType(76, 1, ctx))
    if ((((((RET) == (65)) and 1 or 0))) == 0) then
            goto L0674
        end
    -- 0651
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    ctx = {}
    RET = i16(olol_getWallType(140, 1, ctx))
    if ((((((RET) == (54)) and 1 or 0))) == 0) then
            goto L0669
        end
    -- 065E
    ctx = {}
    RET = i16(olol_setWallType(140, 1, 55, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(108, 1, ctx))
            goto L0673
    -- 0669
    ::L0669::
    ctx = {}
    RET = i16(olol_setWallType(140, 1, 54, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(108, -1, ctx))
    -- 0673
    ::L0673::
            goto L0679
    -- 0674
    ::L0674::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 49, ctx))
    -- 0679
    ::L0679::
    return RET
end

-- the function 42: the mask of the trigger 0x0040
function M.level18_inf_f42(bp, sb, ra)
    local ctx = {}
    -- 067B
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(73, 1, 30, 56, ctx))
    return RET
end

-- the function 336: the mask of the trigger 0x0040
function M.level18_inf_f336(bp, sb, ra)
    local ctx = {}
    -- 0689
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    ctx = {}
    RET = i16(olol_getWallType(336, 2, ctx))
    if ((((((RET) == (47)) and 1 or 0))) == 0) then
            goto L069C
        end
    -- 0696
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(337, 1, ctx))
            goto L06A1
    -- 069C
    ::L069C::
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(337, -1, ctx))
    -- 06A1
    ::L06A1::
    return RET
end

-- the function 559: the mask of the trigger 0x0040
function M.level18_inf_f559(bp, sb, ra)
    local ctx = {}
    -- 06A3
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    ctx = {}
    RET = i16(olol_getWallType(559, 0, ctx))
    if ((((((RET) == (51)) and 1 or 0))) == 0) then
            goto L06B6
        end
    -- 06B0
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(526, 1, ctx))
            goto L06BB
    -- 06B6
    ::L06B6::
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(526, -1, ctx))
    -- 06BB
    ::L06BB::
    return RET
end

-- the subroutine at 06BC
function M.level18_inf_sub_06BC(a1, a2, bp, sb, ra)
    local c10, v33
    local ctx = {}
    -- 06BC
    v33 = M.level18_inf_sub_010A(1, a1, a2, 0, (bp - 6), bp, 1730)
    -- 06C2
    ctx = {}
    RET = i16(olol_checkInventoryFull(ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((((((c10) ~= 0) and ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L06DD
        end
    -- 06CA
    ctx = {}
    RET = i16(olol_createLevelItem(226, 0, 0, 18, 73, 255, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_setWallType(73, 1, 30, ctx))
            goto L06F3
    -- 06DD
    ::L06DD::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    if ((RET) == 0) then
            goto L06ED
        end
    -- 06E1
    ctx = {}
    RET = i16(olol_giveItem(226, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_placeInventoryItemInHand(226, 1, ctx))
            goto L06F3
    -- 06ED
    ::L06ED::
    ctx = {}
    RET = i16(olol_createHandItem(226, 0, 0, ctx))
    -- 06F3
    ::L06F3::
    return RET
end

-- the subroutine at 06F4
function M.level18_inf_sub_06F4(bp, sb, ra)
    local v34, v35
    local ctx = {}
    -- 06F4
    ctx = {}
    RET = i16(olol_loadSoundFile(289, ctx))
    v34 = M.level18_inf_sub_0024(2, 0, 1, 0, (bp - 6), bp, 1790)
    -- 06FE
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(289, ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    v35 = M.level18_inf_sub_004F(3, 1, 1, (bp - 5), bp, 1805)
    -- 070D
    ctx = {}
    RET = i16(olol_initAnimStruct(4, 0, i16((112) + (67)), 24, 6, i16((8) | (32)), ctx))
    return RET
end

-- the subroutine at 071B
function M.level18_inf_sub_071B(bp, sb, ra)
    local v36, v37
    local ctx = {}
    -- 071B
    ctx = {}
    RET = i16(olol_loadSoundFile(290, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    v36 = M.level18_inf_sub_004F(5, 1, 1, (bp - 5), bp, 1831)
    -- 0727
    ctx = {}
    RET = i16(olol_createLevelItem(226, 0, 0, 18, 73, 255, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(243, 10, 0, 18, 74, 64, 64, 0, ctx))
    v37 = M.level18_inf_sub_0070(74, 3, (bp - 4), bp, 1860)
    -- 0744
    ctx = {}
    RET = i16(olol_playMusicTrack(290, ctx))
    return RET
end

-- the subroutine at 074A
function M.level18_inf_sub_074A(a1, bp, sb, ra)
    local v38, v39
    local ctx = {}
    -- 074A
    ctx = {}
    RET = i16(olol_loadSoundFile(290, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(345, a1, ctx))
    if ((a1) == 0) then
            goto L075C
        end
    -- 0756
    v38 = M.level18_inf_sub_0070(75, 1, (bp - 4), bp, 1882)
    -- 075A
            goto L0761
    -- 075C
    ::L075C::
    v39 = M.level18_inf_sub_0070(75, 3, (bp - 4), bp, 1888)
    -- 0760
    -- 0761
    ::L0761::
    ctx = {}
    RET = i16(olol_playMusicTrack(290, ctx))
    return RET
end

-- the function 75: the mask of the trigger 0x4001
function M.level18_inf_f75(bp, sb, ra)
    local F = M.frame(1895)
    local c15, p77, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59, v60, v61, v62, v63, v64, v65, v66, v67, v68, v69, v70, v71, v72, v73, v74, v75, v76
    local ctx = {}
    -- 0767
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (3)) and 1 or 0))) == 0) then
            goto L0770
        end
    -- 076E
    do
        return RET
    end
    -- 0770
    ::L0770::
    ctx = {}
    RET = i16(olol_testGameFlag(346, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0868
        end
    -- 0779
    ctx = {}
    RET = i16(olol_setGameFlag(346, 1, ctx))
    v40 = M.level18_inf_sub_06F4((bp - 3), bp, 1920)
    -- 0780
    v41 = M.level18_inf_sub_010A(1, 0, 1, 0, (bp - 7), bp, 1926)
    -- 0786
    v42 = M.level18_inf_sub_0117(3, 1, 1, 0, (bp - 7), bp, 1933)
    -- 078D
    v43 = M.level18_inf_sub_010A(6, 2, 1, 0, (bp - 7), bp, 1940)
    -- 0794
    v44 = M.level18_inf_sub_0117(0, 3, 1, 0, (bp - 7), bp, 1947)
    -- 079B
    v45 = M.level18_inf_sub_010A(6, 4, 1, 0, (bp - 7), bp, 1954)
    -- 07A2
    v46 = M.level18_inf_sub_010A(6, 5, 4, 0, (bp - 7), bp, 1961)
    -- 07A9
    F.l1 = i16(v46)
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L07D3
        end
    -- 07B1
    c15 = F.l1
    v47 = M.level18_inf_sub_010A(1, 9, 1, 0, (bp - 7), bp, 1975)
    -- 07B7
    ctx = {}
    RET = i16(olol_giveTakeMoney(9, ctx))
    v48 = M.level18_inf_sub_010A(6, 10, 2, 0, (bp - 7), bp, 1985)
    -- 07C1
    ctx = {}
    RET = i16(olol_createLevelItem(226, 0, 0, 18, 73, 255, 128, 8, ctx))
    v49 = M.level18_inf_sub_074A(0, (bp - 4), bp, 2002)
    -- 07D2
    -- 07D3
    ::L07D3::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L07E8
        end
    -- 07D8
    c15 = F.l1
    v50 = M.level18_inf_sub_010A(6, 11, 1, 0, (bp - 7), bp, 2014)
    -- 07DE
    v51 = M.level18_inf_sub_0117(0, 12, 2, 0, (bp - 7), bp, 2021)
    -- 07E5
    v52 = M.level18_inf_sub_071B((bp - 3), bp, 2024)
    -- 07E8
    ::L07E8::
    if ((((((F.l1) == (3)) and 1 or 0))) == 0) then
            goto L0867
        end
    -- 07ED
    c15 = F.l1
    v53 = M.level18_inf_sub_010A(6, 13, 4, 0, (bp - 7), bp, 2035)
    -- 07F3
    F.l1 = i16(v53)
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L0815
        end
    -- 07FB
    c15 = F.l1
    v54 = M.level18_inf_sub_06BC(14, 1, (bp - 5), bp, 2047)
    -- 07FF
    v55 = M.level18_inf_sub_010A(1, 15, 1, 0, (bp - 7), bp, 2054)
    -- 0806
    ctx = {}
    RET = i16(olol_giveTakeMoney(8, ctx))
    v56 = M.level18_inf_sub_010A(6, 16, 2, 0, (bp - 7), bp, 2064)
    -- 0810
    v57 = M.level18_inf_sub_074A(0, (bp - 4), bp, 2068)
    -- 0814
    -- 0815
    ::L0815::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L0823
        end
    -- 081A
    c15 = F.l1
    v58 = M.level18_inf_sub_010A(6, 17, 1, 0, (bp - 7), bp, 2080)
    -- 0820
    v59 = M.level18_inf_sub_071B((bp - 3), bp, 2083)
    -- 0823
    ::L0823::
    if ((((((F.l1) == (3)) and 1 or 0))) == 0) then
            goto L0867
        end
    -- 0828
    c15 = F.l1
    v60 = M.level18_inf_sub_010A(6, 18, 4, 0, (bp - 7), bp, 2094)
    -- 082E
    F.l1 = i16(v60)
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L0842
        end
    -- 0836
    c15 = F.l1
    v61 = M.level18_inf_sub_06BC(19, 2, (bp - 5), bp, 2106)
    -- 083A
    ctx = {}
    RET = i16(olol_giveTakeMoney(5, ctx))
    v62 = M.level18_inf_sub_074A(0, (bp - 4), bp, 2113)
    -- 0841
    -- 0842
    ::L0842::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L0857
        end
    -- 0847
    c15 = F.l1
    v63 = M.level18_inf_sub_010A(6, 20, 1, 0, (bp - 7), bp, 2125)
    -- 084D
    v64 = M.level18_inf_sub_0117(0, 21, 2, 0, (bp - 7), bp, 2132)
    -- 0854
    v65 = M.level18_inf_sub_071B((bp - 3), bp, 2135)
    -- 0857
    ::L0857::
    if ((((((F.l1) == (3)) and 1 or 0))) == 0) then
            goto L0867
        end
    -- 085C
    c15 = F.l1
    v66 = M.level18_inf_sub_010A(6, 22, 2, 0, (bp - 7), bp, 2146)
    -- 0862
    v67 = M.level18_inf_sub_074A(1, (bp - 4), bp, 2150)
    -- 0866
    -- 0867
    ::L0867::
    p77 = F.l1
            goto L08B2
    -- 0868
    ::L0868::
    ctx = {}
    RET = i16(olol_testGameFlag(345, ctx))
    p77 = (F.l1 or 0)
    if ((RET) == 0) then
            goto L08B2
        end
    -- 086F
    ctx = {}
    RET = i16(olol_setGameFlag(345, 0, ctx))
    v68 = M.level18_inf_sub_06F4((bp - 3), bp, 2166)
    -- 0876
    v69 = M.level18_inf_sub_010A(6, 23, 4, 0, (bp - 7), bp, 2172)
    -- 087C
    F.l1 = i16(v69)
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L088D
        end
    -- 0884
    c15 = F.l1
    v70 = M.level18_inf_sub_06BC(24, 2, (bp - 5), bp, 2184)
    -- 0888
    v71 = M.level18_inf_sub_074A(0, (bp - 4), bp, 2188)
    -- 088C
    -- 088D
    ::L088D::
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L08A2
        end
    -- 0892
    c15 = F.l1
    v72 = M.level18_inf_sub_010A(6, 20, 1, 0, (bp - 7), bp, 2200)
    -- 0898
    v73 = M.level18_inf_sub_0117(0, 21, 2, 0, (bp - 7), bp, 2207)
    -- 089F
    v74 = M.level18_inf_sub_071B((bp - 3), bp, 2210)
    -- 08A2
    ::L08A2::
    p77 = F.l1
    if ((((((F.l1) == (3)) and 1 or 0))) == 0) then
            goto L08B2
        end
    -- 08A7
    c15 = F.l1
    v75 = M.level18_inf_sub_010A(6, 22, 2, 0, (bp - 7), bp, 2221)
    -- 08AD
    v76 = M.level18_inf_sub_074A(1, (bp - 4), bp, 2225)
    -- 08B1
    p77 = c15
    -- 08B2
    ::L08B2::
    return RET
end

-- the subroutine at 08B4
function M.level18_inf_sub_08B4(bp, sb, ra)
    local ctx = {}
    -- 08B4
    ctx = {}
    RET = i16(olol_testGameFlag(347, ctx))
    if ((RET) == 0) then
            goto L0909
        end
    -- 08BB
    ctx = {}
    RET = i16(olol_getWallType(996, 0, ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L08D5
        end
    -- 08C5
    ctx = {}
    RET = i16(olol_loadBitmap(7, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
            goto L0909
    -- 08D5
    ::L08D5::
    ctx = {}
    RET = i16(olol_initAnimStruct(8, 0, i16((112) + (49)), 14, 6, i16((i16((4) | (8))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 4, 0, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 1, 3, 2, 0, 0, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_getWallType(996, 0, ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0909
        end
    -- 0905
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    -- 0909
    ::L0909::
    return RET
end

-- the subroutine at 090A
function M.level18_inf_sub_090A(bp, sb, ra)
    local F = M.frame(2314)
    local c10, c15, c78, c79, p80, p81, p82, p83, p84, v85, v86, v87, v88
    local ctx = {}
    -- 090A
    ctx = {}
    RET = i16(olol_getWallType(994, 0, ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_getWallType(994, 1, ctx))
    c78 = i16((c10) + (RET))
    ctx = {}
    RET = i16(olol_getWallType(994, 2, ctx))
    c79 = i16((c78) + (RET))
    ctx = {}
    RET = i16(olol_getWallType(994, 3, ctx))
    F.l1 = i16(i16((c79) + (RET)))
    p80 = (F.l2 or 0)
    if ((((((F.l1) == (0)) and 1 or 0))) == 0) then
            goto L092E
        end
    -- 092C
    F.l2 = i16(4)
    p80 = F.l2
    -- 092E
    ::L092E::
    p81 = p80
    if ((((((F.l1) == (1)) and 1 or 0))) == 0) then
            goto L0935
        end
    -- 0933
    F.l2 = i16(7)
    p81 = F.l2
    -- 0935
    ::L0935::
    p82 = p81
    if ((((((F.l1) == (2)) and 1 or 0))) == 0) then
            goto L093C
        end
    -- 093A
    F.l2 = i16(11)
    p82 = F.l2
    -- 093C
    ::L093C::
    p83 = p82
    if ((((((F.l1) == (3)) and 1 or 0))) == 0) then
            goto L0943
        end
    -- 0941
    F.l2 = i16(15)
    p83 = F.l2
    -- 0943
    ::L0943::
    p84 = p83
    if ((((((F.l1) == (4)) and 1 or 0))) == 0) then
            goto L094A
        end
    -- 0948
    F.l2 = i16(19)
    p84 = F.l2
    -- 094A
    ::L094A::
    c15 = F.l1
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, 4, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 3, 1, 6, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, 1, p84, 6, ctx))
    if ((((((c15) == (4)) and 1 or 0))) == 0) then
            goto L09A5
        end
    -- 0961
    ctx = {}
    RET = i16(olol_playMusicTrack(321, ctx))
    ctx = {}
    RET = i16(olol_setWallType(996, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_initDialogueSequence(0, 0, ctx))
    v85 = M.level18_inf_sub_010A(8, 41, 1, 0, (bp - 8), bp, 2421)
    -- 0975
    v86 = M.level18_inf_sub_010A(8, 42, 1, 0, (bp - 8), bp, 2428)
    -- 097C
    v87 = M.level18_inf_sub_010A(8, 43, 1, 0, (bp - 8), bp, 2435)
    -- 0983
    v88 = M.level18_inf_sub_010A(8, 44, 1, 0, (bp - 8), bp, 2442)
    -- 098A
    ctx = {}
    RET = i16(olol_restoreAfterDialogueSequence(0, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(320, ctx))
    ctx = {}
    RET = i16(olol_playAnimationPart(0, p84, 1, 6, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(320, ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 09A5
    ::L09A5::
    ctx = {}
    RET = i16(olol_playAnimationPart(0, p84, 1, 3, ctx))
    RET = i16(0)
    return RET
end

-- the subroutine at 09B1
function M.level18_inf_sub_09B1(a1, bp, sb, ra)
    local F = M.frame(2481)
    local p89, p90, p91, p92, v93, v94, v95
    local ctx = {}
    -- 09B1
    F.l1 = i16(-1)
    p89 = F.l1
    if ((((((a1) == (273)) and 1 or 0))) == 0) then
            goto L09BC
        end
    -- 09BA
    F.l1 = i16(0)
    p89 = F.l1
    -- 09BC
    ::L09BC::
    p90 = p89
    if ((((((a1) == (212)) and 1 or 0))) == 0) then
            goto L09C4
        end
    -- 09C2
    F.l1 = i16(2)
    p90 = F.l1
    -- 09C4
    ::L09C4::
    p91 = p90
    if ((((((a1) == (213)) and 1 or 0))) == 0) then
            goto L09CC
        end
    -- 09CA
    F.l1 = i16(1)
    p91 = F.l1
    -- 09CC
    ::L09CC::
    p92 = p91
    if ((((((a1) == (214)) and 1 or 0))) == 0) then
            goto L09D4
        end
    -- 09D2
    F.l1 = i16(3)
    p92 = F.l1
    -- 09D4
    ::L09D4::
    if ((((((0) <= (p92)) and 1 or 0))) == 0) then
            goto L0A00
        end
    -- 09D9
    ctx = {}
    RET = i16(olol_setWallType(994, p92, 1, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(181, ctx))
    v93 = M.level18_inf_sub_090A((bp - 3), bp, 2534)
    -- 09E6
    ctx = {}
    RET = i16(olol_testGameFlag(348, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L09FB
        end
    -- 09EF
    ctx = {}
    RET = i16(olol_setGameFlag(348, 1, ctx))
    v94 = M.level18_inf_sub_0117(0, 27, 0, 0, (bp - 7), bp, 2554)
    -- 09FA
    -- 09FB
    ::L09FB::
    RET = i16(1)
    do
        return RET
    end
    -- 0A00
    ::L0A00::
    ctx = {}
    RET = i16(olol_testGameFlag(349, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A15
        end
    -- 0A09
    ctx = {}
    RET = i16(olol_setGameFlag(349, 1, ctx))
    v95 = M.level18_inf_sub_0117(3, 26, 0, 0, (bp - 7), bp, 2580)
    -- 0A14
    -- 0A15
    ::L0A15::
    RET = i16(0)
    return RET
end

-- the function 72: the mask of the trigger 0x4087
function M.level18_inf_f72(bp, sb, ra)
    local v96, v97, v98
    local ctx = {}
    -- 0A1C
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0A2D
        end
    -- 0A21
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A2C
        end
    -- 0A27
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0A2C
    ::L0A2C::
    do
        return RET
    end
    -- 0A2D
    ::L0A2D::
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0A40
        end
    -- 0A33
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(72, 167, 18, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0A40
    ::L0A40::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((R[0]) ~= (4)) and 1 or 0))) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0A5F
        end
    -- 0A4A
    ctx = {}
    RET = i16(olol_loadSoundFile(320, ctx))
    v96 = M.level18_inf_sub_0024(7, 0, i16((1) | (2)), 0, (bp - 6), bp, 2646)
    -- 0A56
    ctx = {}
    RET = i16(olol_playMusicTrack(320, ctx))
    v97 = M.level18_inf_sub_08B4((bp - 2), bp, 2653)
    -- 0A5D
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
            goto L0A72
    -- 0A5F
    ::L0A5F::
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L0A72
        end
    -- 0A63
    ctx = {}
    RET = i16(olol_loadSoundFile(290, ctx))
    v98 = M.level18_inf_sub_0069((bp - 2), bp, 2665)
    -- 0A69
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(290, ctx))
    -- 0A72
    ::L0A72::
    return RET
end

-- the function 40: the mask of the trigger 0x0040
function M.level18_inf_f40(bp, sb, ra)
    local F = M.frame(2676)
    local c10, c99, v100, v101, v102, v103, v104, v105, v106, v107, v108, v109
    local ctx = {}
    -- 0A74
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    c99 = F.l1
    ctx = {}
    RET = i16(olol_testGameFlag(347, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0AC2
        end
    -- 0A87
    if ((((((c99) == (260)) and 1 or 0))) == 0) then
            goto L0AC1
        end
    -- 0A8D
    ctx = {}
    RET = i16(olol_setGameFlag(347, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(996, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 3, 0, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(94, ctx))
    v100 = M.level18_inf_sub_08B4((bp - 3), bp, 2742)
    -- 0AB6
    v101 = M.level18_inf_sub_090A((bp - 3), bp, 2744)
    -- 0AB8
    v102 = M.level18_inf_sub_0117(0, 25, 0, 0, (bp - 7), bp, 2750)
    -- 0ABE
    do
        return RET
    end
    -- 0AC1
    ::L0AC1::
            goto L0B4C
    -- 0AC2
    ::L0AC2::
    ctx = {}
    RET = i16(olol_getWallType(996, 0, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0AE8
        end
    -- 0ACC
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(168, 19, 229, 78, ctx))
    if ((RET) == 0) then
            goto L0AE8
        end
    -- 0AD7
    if ((c99) == 0) then
            goto L0ADF
        end
    -- 0ADA
    v103 = M.level18_inf_sub_09B1(c99, (bp - 4), bp, 2781)
    -- 0ADD
            goto L0AE6
    -- 0ADF
    ::L0ADF::
    v104 = M.level18_inf_sub_0117(0, 48, 0, 0, (bp - 7), bp, 2789)
    -- 0AE5
    -- 0AE6
    ::L0AE6::
    do
        return RET
    end
    -- 0AE8
    ::L0AE8::
    ctx = {}
    RET = i16(olol_getWallType(996, 0, ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0B24
        end
    -- 0AF2
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(168, 19, 229, 78, ctx))
    if ((RET) == 0) then
            goto L0B24
        end
    -- 0AFD
    if ((((((c99) == (0)) and 1 or 0))) == 0) then
            goto L0B24
        end
    -- 0B02
    ctx = {}
    RET = i16(olol_setWallType(996, 0, 3, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(310, 1, ctx))
    ctx = {}
    RET = i16(olol_stopBackgroundAnimation(0, ctx))
    ctx = {}
    RET = i16(olol_freeAnimStruct(0, ctx))
    v105 = M.level18_inf_sub_08B4((bp - 3), bp, 2837)
    -- 0B15
    ctx = {}
    RET = i16(olol_createHandItem(260, 0, 0, ctx))
    v106 = M.level18_inf_sub_0117(0, 28, 0, 0, (bp - 7), bp, 2849)
    -- 0B21
    do
        return RET
    end
    -- 0B24
    ::L0B24::
    ctx = {}
    RET = i16(olol_getWallType(996, 0, ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L0B4C
        end
    -- 0B2E
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(158, 76, 227, 103, ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(188, 64, 214, 83, ctx))
    if ((((((c10) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0B4C
        end
    -- 0B43
    v107 = M.level18_inf_sub_0117(0, 45, 0, 0, (bp - 7), bp, 2889)
    -- 0B49
    do
        return RET
    end
    -- 0B4C
    ::L0B4C::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(268, 58, 287, 119, ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(111, 82, 122, 119, ctx))
    if ((((((c10) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0B68
        end
    -- 0B5F
    v108 = M.level18_inf_sub_0117(3, 46, 0, 0, (bp - 7), bp, 2917)
    -- 0B65
    do
        return RET
    end
    -- 0B68
    ::L0B68::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 0, 175, 58, ctx))
    c10 = RET
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(112, 0, 193, 41, ctx))
    if ((((((c10) ~= 0) or ((RET) ~= 0)) and 1 or 0)) == 0) then
            goto L0B82
        end
    -- 0B7B
    v109 = M.level18_inf_sub_0117(0, 47, 0, 0, (bp - 7), bp, 2945)
    -- 0B81
    -- 0B82
    ::L0B82::
    return RET
end

-- the subroutine at 0B84
function M.level18_inf_sub_0B84(a1, bp, sb, ra)
    local c110, c114, v111, v112, v113
    local ctx = {}
    -- 0B84
    ctx = {}
    RET = i16(olol_testGameFlag(350, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0BE7
        end
    -- 0B8D
    ctx = {}
    RET = i16(olol_setGameFlag(350, 1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(23, ctx))
    c110 = RET
    ctx = {}
    RET = i16(olol_changeMonsterStat(RET, 3, a1, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_delay(20, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(322, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 1, 1, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(9, 0, 112, 0, 6, i16((i16((i16((4) | (1))) | (8))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(322, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    v111 = M.level18_inf_sub_010A(9, 29, 1, 0, (bp - 6), bp, 3014)
    -- 0BC6
    v112 = M.level18_inf_sub_010A(9, 30, 1, 0, (bp - 6), bp, 3021)
    -- 0BCD
    v113 = M.level18_inf_sub_010A(9, 31, 2, 0, (bp - 6), bp, 3028)
    -- 0BD4
    ctx = {}
    RET = i16(olol_playMusicTrack(290, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_getGlobalScriptVar(23, ctx))
    c114 = RET
    ctx = {}
    RET = i16(olol_changeMonsterStat(RET, 0, 7, ctx))
    -- 0BE7
    ::L0BE7::
    return RET
end

-- the function 457: the mask of the trigger 0x0012
function M.level18_inf_f457(bp, sb, ra)
    local v115
    local ctx = {}
    -- 0BE9
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0BF3
        end
    -- 0BEF
    v115 = M.level18_inf_sub_0B84(2, (bp - 3), bp, 3058)
    -- 0BF2
    -- 0BF3
    ::L0BF3::
    return RET
end

-- the function 426: the mask of the trigger 0x0012
function M.level18_inf_f426(bp, sb, ra)
    local v116
    local ctx = {}
    -- 0BF5
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (3)) and 1 or 0))) == 0) then
            goto L0BFF
        end
    -- 0BFB
    v116 = M.level18_inf_sub_0B84(1, (bp - 3), bp, 3070)
    -- 0BFE
    -- 0BFF
    ::L0BFF::
    return RET
end

-- the function 393: the mask of the trigger 0x0100
function M.level18_inf_f393(bp, sb, ra)
    local ctx = {}
    -- 0C01
    ctx = {}
    RET = i16(olol_getWallType(424, 0, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0C14
        end
    -- 0C0B
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(424, -1, 0, ctx))
    -- 0C14
    ::L0C14::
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
    { name = "level18_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level18_inf_sub_0024", kind = "subroutine", index = 36, formals = 4, frame = 3 },
    { name = "level18_inf_sub_004F", kind = "subroutine", index = 79, formals = 3, frame = 3 },
    { name = "level18_inf_sub_0069", kind = "subroutine", index = 105, formals = 0, frame = 3 },
    { name = "level18_inf_sub_0070", kind = "subroutine", index = 112, formals = 2, frame = 3 },
    { name = "level18_inf_sub_007D", kind = "subroutine", index = 125, formals = 3, frame = 3 },
    { name = "level18_inf_sub_00DA", kind = "subroutine", index = 218, formals = 5, frame = 3 },
    { name = "level18_inf_sub_00F1", kind = "subroutine", index = 241, formals = 6, frame = 3 },
    { name = "level18_inf_sub_010A", kind = "subroutine", index = 266, formals = 4, frame = 3 },
    { name = "level18_inf_sub_0117", kind = "subroutine", index = 279, formals = 4, frame = 3 },
    { name = "level18_inf_sub_0137", kind = "subroutine", index = 311, formals = 5, frame = 3 },
    { name = "level18_inf_sub_0184", kind = "subroutine", index = 388, formals = 10, frame = 3 },
    { name = "level18_inf_sub_0307", kind = "subroutine", index = 775, formals = 0, frame = 3 },
    { name = "level18_inf_sub_0364", kind = "subroutine", index = 868, formals = 0, frame = 3 },
    { name = "level18_inf_sub_03B4", kind = "subroutine", index = 948, formals = 5, frame = 3 },
    { name = "level18_inf_sub_03C6", kind = "subroutine", index = 966, formals = 6, frame = 3 },
    { name = "level18_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level18_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level18_inf_f620", kind = "function", index = 620, formals = 0, frame = 3 },
    { name = "level18_inf_f449", kind = "function", index = 449, formals = 0, frame = 3 },
    { name = "level18_inf_f330", kind = "function", index = 330, formals = 0, frame = 3 },
    { name = "level18_inf_f334", kind = "function", index = 334, formals = 0, frame = 3 },
    { name = "level18_inf_f491", kind = "function", index = 491, formals = 0, frame = 3 },
    { name = "level18_inf_f264", kind = "function", index = 264, formals = 0, frame = 3 },
    { name = "level18_inf_f397", kind = "function", index = 397, formals = 0, frame = 3 },
    { name = "level18_inf_f201", kind = "function", index = 201, formals = 0, frame = 3 },
    { name = "level18_inf_f233", kind = "function", index = 233, formals = 0, frame = 3 },
    { name = "level18_inf_f494", kind = "function", index = 494, formals = 0, frame = 3 },
    { name = "level18_inf_f462", kind = "function", index = 462, formals = 0, frame = 3 },
    { name = "level18_inf_f206", kind = "function", index = 206, formals = 0, frame = 3 },
    { name = "level18_inf_f76", kind = "function", index = 76, formals = 0, frame = 3 },
    { name = "level18_inf_f137", kind = "function", index = 137, formals = 0, frame = 3 },
    { name = "level18_inf_f386", kind = "function", index = 386, formals = 0, frame = 3 },
    { name = "level18_inf_f389", kind = "function", index = 389, formals = 0, frame = 3 },
    { name = "level18_inf_f518", kind = "function", index = 518, formals = 0, frame = 3 },
    { name = "level18_inf_f140", kind = "function", index = 140, formals = 0, frame = 3 },
    { name = "level18_inf_f42", kind = "function", index = 42, formals = 0, frame = 3 },
    { name = "level18_inf_f336", kind = "function", index = 336, formals = 0, frame = 3 },
    { name = "level18_inf_f559", kind = "function", index = 559, formals = 0, frame = 3 },
    { name = "level18_inf_sub_06BC", kind = "subroutine", index = 1724, formals = 2, frame = 3 },
    { name = "level18_inf_sub_06F4", kind = "subroutine", index = 1780, formals = 0, frame = 3 },
    { name = "level18_inf_sub_071B", kind = "subroutine", index = 1819, formals = 0, frame = 3 },
    { name = "level18_inf_sub_074A", kind = "subroutine", index = 1866, formals = 1, frame = 3 },
    { name = "level18_inf_f75", kind = "function", index = 75, formals = 0, frame = 3 },
    { name = "level18_inf_sub_08B4", kind = "subroutine", index = 2228, formals = 0, frame = 3 },
    { name = "level18_inf_sub_090A", kind = "subroutine", index = 2314, formals = 0, frame = 3 },
    { name = "level18_inf_sub_09B1", kind = "subroutine", index = 2481, formals = 1, frame = 3 },
    { name = "level18_inf_f72", kind = "function", index = 72, formals = 0, frame = 3 },
    { name = "level18_inf_f40", kind = "function", index = 40, formals = 0, frame = 3 },
    { name = "level18_inf_sub_0B84", kind = "subroutine", index = 2948, formals = 1, frame = 3 },
    { name = "level18_inf_f457", kind = "function", index = 457, formals = 0, frame = 3 },
    { name = "level18_inf_f426", kind = "function", index = 426, formals = 0, frame = 3 },
    { name = "level18_inf_f393", kind = "function", index = 393, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "PGAS",
    "LYLESLY",
    "SMLYLE.CPS",
    "BIGLYLE.CPS",
    "LYLE",
    "DEDLYL.CPS",
    "LYLESAD",
    "MIX.CPS",
    "MIX",
    "JANA",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [620] = 643,
    [449] = 131,
    [330] = 131,
    [334] = 131,
    [491] = 384,
    [264] = 64,
    [397] = 64,
    [201] = 64,
    [233] = 1024,
    [494] = 64,
    [462] = 1024,
    [206] = 64,
    [76] = 64,
    [137] = 64,
    [386] = 64,
    [389] = 64,
    [518] = 64,
    [140] = 64,
    [42] = 64,
    [336] = 64,
    [559] = 64,
    [75] = 16385,
    [72] = 16519,
    [40] = 64,
    [457] = 18,
    [426] = 18,
    [393] = 256,
}

return M
