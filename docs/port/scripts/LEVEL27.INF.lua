-- Lands of Lore: the script LEVEL27.INF (the pack L27.PAK)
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
function M.level27_inf_main(a1, bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_testGameFlag(252, ctx))
    if ((((((a1) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L001B
        end
    -- 000B
    ctx = {}
    RET = i16(olol_setGameFlag(252, 1, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(1, 0, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(1, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    -- 001B
    ::L001B::
    ctx = {}
    RET = i16(olol_testGameFlag(252, ctx))
    if (((((((((a1) == 0) and 1 or 0)) ~= 0) and ((((((RET) == (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0037
        end
    -- 0027
    ctx = {}
    RET = i16(olol_setGameFlag(252, 0, ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(1, 1, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(1, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(1, ctx))
    -- 0037
    ::L0037::
    return RET
end

-- the subroutine at 0038
function M.level27_inf_sub_0038(a1, a2, a3, a4, a5, a6, a7, bp, sb, ra)
    local ctx = {}
    -- 0038
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((a6) > (RET)) and 1 or 0))) == 0) then
            goto L004A
        end
    -- 0042
    ctx = {}
    RET = i16(olol_makeItem(a7, 0, 0, ctx))
    a7 = i16(RET)
            goto L004C
    -- 004A
    ::L004A::
    a7 = i16(0)
    -- 004C
    ::L004C::
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, 0, a5, ctx))
    R[7] = i16(RET)
    if ((a7) == 0) then
            goto L0061
        end
    -- 005D
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], a7, ctx))
    -- 0061
    ::L0061::
    return RET
end

-- the subroutine at 0062
function M.level27_inf_sub_0062(a1, a2, bp, sb, ra)
    local c1
    local ctx = {}
    -- 0062
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c1 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c1) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L008A
        end
    -- 0072
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (27)) and 1 or 0))) == 0) then
            goto L0086
        end
    -- 007B
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 28, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 0086
    ::L0086::
    RET = i16(1)
    do
        return RET
    end
    -- 008A
    ::L008A::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (28)) and 1 or 0))) == 0) then
            goto L009E
        end
    -- 0093
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 27, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 009E
    ::L009E::
    RET = i16(0)
    return RET
end

-- the subroutine at 00A2
function M.level27_inf_sub_00A2(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(162)
    local c1, c2, c3
    local ctx = {}
    -- 00A2
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (i16((a2) ~ (2)))) and 1 or 0))) == 0) then
            goto L00AF
        end
    -- 00AB
    RET = i16(0)
    do
        return RET
    end
    -- 00AF
    ::L00AF::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L01CC
        end
    -- 00BB
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l2 = i16(RET)
    if ((((((((((c2) == (32)) and 1 or 0))) ~= 0) or ((((((c2) == (35)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0183
        end
    -- 00CD
    if ((((((F.l2) == (245)) and 1 or 0))) == 0) then
            goto L0119
        end
    -- 00D3
    if ((a4) == 0) then
            goto L010C
        end
    -- 00D6
    c3 = F.l2
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L00F8
        end
    -- 00DF
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c2) == (32)) and 1 or 0))) == 0) then
            goto L00ED
        end
    -- 00E7
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
            goto L00F2
    -- 00ED
    ::L00ED::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 00F2
    ::L00F2::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0107
    -- 00F8
    ::L00F8::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c3
    ctx[5] = c2
    ctx[6] = sb
    ctx[7] = ra
    ctx[8] = a1
    ctx[9] = a2
    ctx[10] = a3
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 0107
    ::L0107::
    RET = i16(0)
    do
        return RET
    end
    -- 010C
    ::L010C::
    c3 = F.l2
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0119
    ::L0119::
    if ((((((((((F.l2) == (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L013F
        end
    -- 0122
    c3 = F.l2
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c2) == (32)) and 1 or 0))) == 0) then
            goto L0131
        end
    -- 012B
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 33, ctx))
            goto L0136
    -- 0131
    ::L0131::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    -- 0136
    ::L0136::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 013F
    ::L013F::
    c3 = F.l2
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (256))) == 0) then
            goto L0153
        end
    -- 0149
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16516, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0153
    ::L0153::
    ctx = {}
    RET = i16(olol_testGameFlag(a10, ctx))
    if ((((((((((((((c2) == (32)) and 1 or 0))) ~= 0) and ((((((a10) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L016E
        end
    -- 0163
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16513, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(a10, 1, ctx))
            goto L0174
    -- 016E
    ::L016E::
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16512, ctx))
    -- 0174
    ::L0174::
    if ((((((0) < (c3)) and 1 or 0))) == 0) then
            goto L017E
        end
    -- 0179
    ctx = {}
    RET = i16(olol_setWallType(a9, 2, -1, ctx))
    -- 017E
    ::L017E::
    RET = i16(0)
    do
        return RET
    end
    -- 0183
    ::L0183::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0192
        end
    -- 0188
    c3 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = F.l2
    ctx[5] = c2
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
    -- 0192
    ::L0192::
    c3 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(a9, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L01B3
        end
    -- 019D
    if ((((((c2) == (33)) and 1 or 0))) == 0) then
            goto L01A9
        end
    -- 01A2
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L01AF
    -- 01A9
    ::L01A9::
    ctx = {}
    ctx[1] = c3
    RET = i16(olol_playCharacterScriptChat(1, 0, 16515, ctx))
    -- 01AF
    ::L01AF::
    RET = i16(0)
    do
        return RET
    end
    -- 01B3
    ::L01B3::
    if ((((((a8) < (i16((R[7]) + (1)))) and 1 or 0))) == 0) then
            goto L01C0
        end
    -- 01BA
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 0, ctx))
            goto L01C7
    -- 01C0
    ::L01C0::
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, i16((R[7]) + (1)), ctx))
    -- 01C7
    ::L01C7::
    RET = i16(R[7])
    do
        return RET
    end
    -- 01CC
    ::L01CC::
    if ((((((R[0]) == (1024)) and 1 or 0))) == 0) then
            goto L0240
        end
    -- 01D2
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0240
        end
    -- 01DB
    ctx = {}
    RET = i16(olol_getWallType(a9, 1, ctx))
    R[7] = i16(RET)
    if ((((((i16((R[7]) + (1))) == (a7)) and 1 or 0))) == 0) then
            goto L0216
        end
    -- 01E8
    if ((((((c2) == (32)) and 1 or 0))) == 0) then
            goto L0207
        end
    -- 01ED
    if ((((((a6) == (1)) and 1 or 0))) == 0) then
            goto L0201
        end
    -- 01F2
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 0, 1, ctx))
            goto L0206
    -- 0201
    ::L0201::
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 35, ctx))
    -- 0206
    ::L0206::
            goto L0215
    -- 0207
    ::L0207::
    if ((((((c2) == (33)) and 1 or 0))) == 0) then
            goto L0215
        end
    -- 020C
    ctx = {}
    RET = i16(olol_setWallType(a1, a2, 34, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(187, ctx))
    -- 0215
    ::L0215::
            goto L0222
    -- 0216
    ::L0216::
    ctx = {}
    RET = i16(olol_setWallType(a9, 1, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(304, 1, ctx))
    -- 0222
    ::L0222::
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    c1 = ((((RET) ~= (32)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(a9, 3, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L023D
        end
    -- 0233
    ctx = {}
    RET = i16(olol_playSoundEffect(188, ctx))
    ctx = {}
    RET = i16(olol_setWallType(a9, 3, -2, ctx))
            goto L0240
    -- 023D
    ::L023D::
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    -- 0240
    ::L0240::
    RET = i16(0)
    return RET
end

-- the subroutine at 0246
function M.level27_inf_sub_0246(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(582)
    local c4
    local ctx = {}
    -- 0246
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0258
        end
    -- 024F
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(1, 0, 25, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0258
    ::L0258::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    F.l1 = i16(RET)
    if ((((((((((F.l1) ~= (a1)) and 1 or 0))) ~= 0) and ((((((F.l1) ~= (245)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0274
        end
    -- 0268
    c4 = F.l1
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c4
    RET = i16(olol_playCharacterScriptChat(1, 0, 26, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0274
    ::L0274::
    if ((((((a3) == (-1)) and 1 or 0))) == 0) then
            goto L0280
        end
    -- 0279
    c4 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, 0, ctx))
    R[7] = i16(RET)
            goto L0286
    -- 0280
    ::L0280::
    c4 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(a2, a3, ctx))
    R[7] = i16(RET)
    -- 0286
    ::L0286::
    if ((((((((((((((R[7]) == (a4)) and 1 or 0))) ~= 0) and ((((((a4) ~= (-2)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((((((((((a4) == (-2)) and 1 or 0))) ~= 0) and ((((((R[7]) ~= (8)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) and ((((((R[7]) ~= (18)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0)) and 1 or 0)) == 0) then
            goto L02A5
        end
    -- 029B
    ctx = {}
    ctx[1] = c4
    RET = i16(olol_playCharacterScriptChat(1, 0, 27, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 02A5
    ::L02A5::
    if ((((((c4) == (245)) and 1 or 0))) == 0) then
            goto L02D5
        end
    -- 02AB
    if ((((((a5) == (0)) and 1 or 0))) == 0) then
            goto L02BD
        end
    -- 02B0
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = c4
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 02BD
    ::L02BD::
    ctx = {}
    ctx[1] = a6
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((0) > (RET)) and 1 or 0))) == 0) then
            goto L02D4
        end
    -- 02C6
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = c4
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
    -- 02D4
    ::L02D4::
            goto L02D6
    -- 02D5
    ::L02D5::
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    -- 02D6
    ::L02D6::
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L02ED
        end
    -- 02DB
    if ((((((a4) == (-2)) and 1 or 0))) == 0) then
            goto L02E5
        end
    -- 02E0
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(a2, 1, ctx))
            goto L02ED
    -- 02E5
    ::L02E5::
    ctx = {}
    RET = i16(olol_setWallType(a2, a3, a4, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    -- 02ED
    ::L02ED::
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    if ((((((c4) == (a1)) and 1 or 0))) == 0) then
            goto L02FA
        end
    -- 02F5
    RET = i16(2)
    do
        return RET
    end
    -- 02FA
    ::L02FA::
    RET = i16(1)
    return RET
end

-- the subroutine at 0300
function M.level27_inf_sub_0300(a1, a2, a3, bp, sb, ra)
    local c5, c6
    local ctx = {}
    -- 0300
    ctx = {}
    RET = i16(olol_playSoundEffect(37, ctx))
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (42)) and 1 or 0))) == 0) then
            goto L0312
        end
    -- 030C
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
            goto L0342
    -- 0312
    ::L0312::
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 42, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L0342
        end
    -- 0328
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c5 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
    -- 0342
    ::L0342::
    return RET
end

-- the subroutine at 0343
function M.level27_inf_sub_0343(a1, a2, a3, a4, bp, sb, ra)
    local ctx = {}
    -- 0343
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (37)) and 1 or 0))) == 0) then
            goto L0356
        end
    -- 034C
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(a1, 0, ctx))
            goto L039A
    -- 0356
    ::L0356::
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 37, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(a1, 1, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    if ((RET) == 0) then
            goto L036D
        end
    -- 036A
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    -- 036D
    ::L036D::
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    if ((((((RET) == (a1)) and 1 or 0))) == 0) then
            goto L039A
        end
    -- 0376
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
    RET = i16(olol_setGlobalVar(1, 0, a4, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a3, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_setPaletteBrightness(R[7], 1, ctx))
    -- 039A
    ::L039A::
    return RET
end

-- the subroutine at 039B
function M.level27_inf_sub_039B(a1, a2, a3, a4, bp, sb, ra)
    local c1, c5
    local ctx = {}
    -- 039B
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) == (42)) and 1 or 0))) == 0) then
            goto L03DA
        end
    -- 03A4
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L03CF
        end
    -- 03A9
    ctx = {}
    RET = i16(olol_setGameFlag(46, 1, ctx))
    ctx = {}
    RET = i16(olol_pitDrop(0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c5 = RET
    ctx = {}
    RET = i16(olol_inflictDamage(-1, RET, -32768, 0, 2, ctx))
    if ((a4) == 0) then
            goto L03C5
        end
    -- 03C0
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 0, ctx))
    -- 03C5
    ::L03C5::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 03CF
    ::L03CF::
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    RET = i16(1)
    do
        return RET
    end
    -- 03DA
    ::L03DA::
    RET = i16(0)
    return RET
end

-- the subroutine at 03DE
function M.level27_inf_sub_03DE(a1, a2, a3, a4, bp, sb, ra)
    local c7
    local ctx = {}
    -- 03DE
    ctx = {}
    RET = i16(olol_getWallType(a1, 0, ctx))
    if ((((((RET) ~= (37)) and 1 or 0))) == 0) then
            goto L03E8
        end
    -- 03E7
    do
        return RET
    end
    -- 03E8
    ::L03E8::
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L03FA
        end
    -- 03EE
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 03FA
    ::L03FA::
    if ((((((R[0]) == (1)) and 1 or 0))) == 0) then
            goto L0400
        end
    -- 03FF
    do
        return RET
    end
    -- 0400
    ::L0400::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_delay(90, ctx))
    if ((((((a2) ~= (27)) and 1 or 0))) == 0) then
            goto L041B
        end
    -- 0410
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_delay(90, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c7 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L043D
    -- 041B
    ::L041B::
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
    -- 043D
    ::L043D::
    return RET
end

-- the subroutine at 043E
function M.level27_inf_sub_043E(a1, a2, a3, a4, bp, sb, ra)
    local c1
    local ctx = {}
    -- 043E
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0450
        end
    -- 0444
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 0450
    ::L0450::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L048A
        end
    -- 0455
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_delay(90, ctx))
    if ((((((a2) ~= (27)) and 1 or 0))) == 0) then
            goto L046C
        end
    -- 0465
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L048A
    -- 046C
    ::L046C::
    ctx = {}
    RET = i16(olol_getGlobalVar(4, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setPaletteBrightness(8, 1, ctx))
    ctx = {}
    RET = i16(olol_delay(50, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a4, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a3, ctx))
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_setPaletteBrightness(R[7], 1, ctx))
    -- 048A
    ::L048A::
    return RET
end

-- the subroutine at 048B
function M.level27_inf_sub_048B(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 048B
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L049A
        end
    -- 0491
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 049A
    ::L049A::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04B9
        end
    -- 04A4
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
            goto L04D2
    -- 04B9
    ::L04B9::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L04CD
        end
    -- 04BE
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L04D2
    -- 04CD
    ::L04CD::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 04D2
    ::L04D2::
    return RET
end

-- the subroutine at 04D3
function M.level27_inf_sub_04D3(a1, bp, sb, ra)
    local ctx = {}
    -- 04D3
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(a1, 64, 64, 2, 2, 0, 4, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(a1, 64, 192, 2, 2, 0, 4, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(a1, 192, 64, 2, 2, 0, 4, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(a1, 192, 192, 2, 2, 0, 4, ctx))
    return RET
end

-- the subroutine at 0508
function M.level27_inf_sub_0508(a1, a2, bp, sb, ra)
    local F = M.frame(1288)
    local c10, c11, c8, c9, p12
    local ctx = {}
    -- 0508
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l2 = i16(RET)
    p12 = (F.l1 or 0)
    if ((((((((((((((F.l2) == (76)) and 1 or 0))) ~= 0) or ((((((F.l2) == (77)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (78)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0530
        end
    -- 051C
    c8 = i16((F.l2) - (76))
    c9 = F.l2
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    F.l1 = i16(i16((c8) + (RET)))
    c10 = F.l1
    c11 = F.l1
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(a1, a2, F.l1, 3, ctx))
    p12 = c11
    -- 0530
    ::L0530::
    return RET
end

-- the subroutine at 0532
function M.level27_inf_sub_0532(a1, a2, bp, sb, ra)
    local F = M.frame(1330)
    local c11, c13, c8, c9, p14
    local ctx = {}
    -- 0532
    ctx = {}
    RET = i16(olol_getWallType(a1, a2, ctx))
    F.l2 = i16(RET)
    p14 = (F.l1 or 0)
    if ((((((((((((((((((((((((((F.l2) == (45)) and 1 or 0))) ~= 0) or ((((((F.l2) == (46)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (47)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (48)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (49)) and 1 or 0))) ~= 0)) and 1 or 0)) ~= 0) or ((((((F.l2) == (50)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0569
        end
    -- 0552
    c8 = i16((F.l2) - (45))
    c9 = F.l2
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    F.l1 = i16(i16((c8) + (RET)))
    c13 = F.l1
    c11 = F.l1
    ctx = {}
    RET = i16(olol_updateBlockAnimations2(a1, a2, F.l1, 6, ctx))
    p14 = c11
    -- 0569
    ::L0569::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level27_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 056C
    ctx = {}
    RET = i16(olol_setMusicTrack(306, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(1, i16((i16((1) * (60))) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, 15, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, 10, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level27_inf_f1025(bp, sb, ra)
    local F = M.frame(1410)
    local c15, p16
    local ctx = {}
    -- 0582
    F.l1 = i16(0)
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c15 = ((((RET) == (227)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    p16 = F.l1
    if ((((((c15) ~= 0) or ((((((RET) == (291)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L059A
        end
    -- 0598
    F.l1 = i16(1)
    p16 = F.l1
    -- 059A
    ::L059A::
    ctx = {}
    RET = i16(olol_testGameFlag(425, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L05F4
        end
    -- 05A3
    ctx = {}
    RET = i16(olol_getWallType(259, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (72)) and 1 or 0))) == 0) then
            goto L05C1
        end
    -- 05AF
    if ((p16) == 0) then
            goto L05B5
        end
    -- 05B2
    ctx = {}
    RET = i16(olol_playSoundEffect(33, ctx))
    -- 05B5
    ::L05B5::
    ctx = {}
    RET = i16(olol_setWallType(259, -1, 71, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(426, 1, ctx))
            goto L05F4
    -- 05C1
    ::L05C1::
    if ((((((R[7]) == (12)) and 1 or 0))) == 0) then
            goto L05D8
        end
    -- 05C6
    if ((p16) == 0) then
            goto L05CC
        end
    -- 05C9
    ctx = {}
    RET = i16(olol_playSoundEffect(31, ctx))
    -- 05CC
    ::L05CC::
    ctx = {}
    RET = i16(olol_setWallType(259, -1, 71, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(426, 0, ctx))
            goto L05F4
    -- 05D8
    ::L05D8::
    if ((p16) == 0) then
            goto L05DE
        end
    -- 05DB
    ctx = {}
    RET = i16(olol_playSoundEffect(31, ctx))
    -- 05DE
    ::L05DE::
    ctx = {}
    RET = i16(olol_testGameFlag(426, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L05EE
        end
    -- 05E7
    ctx = {}
    RET = i16(olol_setWallType(259, -1, 12, ctx))
            goto L05F4
    -- 05EE
    ::L05EE::
    ctx = {}
    RET = i16(olol_setWallType(259, -1, 72, ctx))
    -- 05F4
    ::L05F4::
    return RET
end

-- the function 1026: the mask of the trigger 0xFFFF
function M.level27_inf_f1026(bp, sb, ra)
    local ctx = {}
    -- 05F7
    ctx = {}
    RET = i16(olol_testGameFlag(429, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L064A
        end
    -- 0600
    ctx = {}
    RET = i16(olol_setGameFlag(429, 1, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(135, 128, 128, 1, 2, 0, 4, ctx))
    ctx = {}
    RET = i16(olol_getWallType(145, 0, ctx))
    if ((((((RET) ~= (18)) and 1 or 0))) == 0) then
            goto L063A
        end
    -- 061E
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(147, 64, 192, 0, 2, 0, 4, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(147, 192, 64, 0, 2, 0, 4, ctx))
    -- 063A
    ::L063A::
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(331, 128, 128, 3, 1, 0, 4, ctx))
            goto L064F
    -- 064A
    ::L064A::
    ctx = {}
    RET = i16(olol_setGameFlag(429, 0, ctx))
    -- 064F
    ::L064F::
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(783, 128, 128, 2, 2, 0, 4, ctx))
    return RET
end

-- the function 1027: the mask of the trigger 0xFFFF
function M.level27_inf_f1027(bp, sb, ra)
    local c1, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50
    local ctx = {}
    -- 0660
    ctx = {}
    RET = i16(olol_testGameFlag(474, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L06CE
        end
    -- 0669
    v17 = M.level27_inf_sub_0508(134, 1, (bp - 4), bp, 1646)
    -- 066E
    v18 = M.level27_inf_sub_0508(172, 2, (bp - 4), bp, 1652)
    -- 0674
    v19 = M.level27_inf_sub_0508(241, 0, (bp - 4), bp, 1658)
    -- 067A
    v20 = M.level27_inf_sub_0508(83, 2, (bp - 4), bp, 1663)
    -- 067F
    v21 = M.level27_inf_sub_0508(364, 2, (bp - 4), bp, 1669)
    -- 0685
    v22 = M.level27_inf_sub_0508(347, 3, (bp - 4), bp, 1675)
    -- 068B
    v23 = M.level27_inf_sub_0508(411, 3, (bp - 4), bp, 1681)
    -- 0691
    v24 = M.level27_inf_sub_0508(933, 1, (bp - 4), bp, 1687)
    -- 0697
    v25 = M.level27_inf_sub_0508(912, 1, (bp - 4), bp, 1693)
    -- 069D
    v26 = M.level27_inf_sub_0508(659, 2, (bp - 4), bp, 1699)
    -- 06A3
    v27 = M.level27_inf_sub_0508(823, 0, (bp - 4), bp, 1705)
    -- 06A9
    v28 = M.level27_inf_sub_0508(731, 3, (bp - 4), bp, 1711)
    -- 06AF
    v29 = M.level27_inf_sub_0508(836, 1, (bp - 4), bp, 1717)
    -- 06B5
    v30 = M.level27_inf_sub_0508(748, 3, (bp - 4), bp, 1723)
    -- 06BB
    v31 = M.level27_inf_sub_0508(398, 1, (bp - 4), bp, 1729)
    -- 06C1
    v32 = M.level27_inf_sub_0508(112, 3, (bp - 4), bp, 1734)
    -- 06C6
    v33 = M.level27_inf_sub_0508(441, 0, (bp - 4), bp, 1740)
    -- 06CC
            goto L0732
    -- 06CE
    ::L06CE::
    v34 = M.level27_inf_sub_0532(134, 1, (bp - 4), bp, 1747)
    -- 06D3
    v35 = M.level27_inf_sub_0532(172, 2, (bp - 4), bp, 1753)
    -- 06D9
    v36 = M.level27_inf_sub_0532(241, 0, (bp - 4), bp, 1759)
    -- 06DF
    v37 = M.level27_inf_sub_0532(83, 2, (bp - 4), bp, 1764)
    -- 06E4
    v38 = M.level27_inf_sub_0532(364, 2, (bp - 4), bp, 1770)
    -- 06EA
    v39 = M.level27_inf_sub_0532(347, 3, (bp - 4), bp, 1776)
    -- 06F0
    v40 = M.level27_inf_sub_0532(411, 3, (bp - 4), bp, 1782)
    -- 06F6
    v41 = M.level27_inf_sub_0532(933, 1, (bp - 4), bp, 1788)
    -- 06FC
    v42 = M.level27_inf_sub_0532(912, 1, (bp - 4), bp, 1794)
    -- 0702
    v43 = M.level27_inf_sub_0532(659, 2, (bp - 4), bp, 1800)
    -- 0708
    v44 = M.level27_inf_sub_0532(823, 0, (bp - 4), bp, 1806)
    -- 070E
    v45 = M.level27_inf_sub_0532(731, 3, (bp - 4), bp, 1812)
    -- 0714
    v46 = M.level27_inf_sub_0532(836, 1, (bp - 4), bp, 1818)
    -- 071A
    v47 = M.level27_inf_sub_0532(748, 3, (bp - 4), bp, 1824)
    -- 0720
    v48 = M.level27_inf_sub_0532(398, 1, (bp - 4), bp, 1830)
    -- 0726
    v49 = M.level27_inf_sub_0532(112, 3, (bp - 4), bp, 1835)
    -- 072B
    v50 = M.level27_inf_sub_0532(441, 0, (bp - 4), bp, 1841)
    -- 0731
    -- 0732
    ::L0732::
    ctx = {}
    RET = i16(olol_rollDice(1, 13, ctx))
    c1 = i16((RET) + (5))
    ctx = {}
    RET = i16(olol_setScriptTimer(2, i16((RET) + (5)), ctx))
    return RET
end

-- the function 469: the mask of the trigger 0x0083
function M.level27_inf_f469(bp, sb, ra)
    local v51
    local ctx = {}
    -- 073F
    v51 = M.level27_inf_sub_048B(469, 437, 2, 26, 501, (bp - 7), bp, 1865)
    -- 0749
    return RET
end

-- the function 523: the mask of the trigger 0x0040
function M.level27_inf_f523(bp, sb, ra)
    local v52
    local ctx = {}
    -- 074C
    ctx = {}
    RET = i16(olol_playSoundEffect(179, ctx))
    v52 = M.level27_inf_sub_04D3(459, (bp - 3), bp, 1876)
    -- 0754
    return RET
end

-- the function 361: the mask of the trigger 0x0040
function M.level27_inf_f361(bp, sb, ra)
    local ctx = {}
    -- 0757
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(331, 64, 192, 3, 1, 0, 4, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(331, 192, 64, 3, 1, 0, 4, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 22, ctx))
    ctx = {}
    RET = i16(olol_blockDoor(1, ctx))
    return RET
end

-- the function 323: the mask of the trigger 0x0002
function M.level27_inf_f323(bp, sb, ra)
    local ctx = {}
    -- 077D
    ctx = {}
    RET = i16(olol_setGameFlag(425, 1, ctx))
    return RET
end

-- the function 292: the mask of the trigger 0x0040
function M.level27_inf_f292(bp, sb, ra)
    local ctx = {}
    -- 0784
    ctx = {}
    RET = i16(olol_setGameFlag(425, 0, ctx))
    return RET
end

-- the function 226: the mask of the trigger 0x0040
function M.level27_inf_f226(bp, sb, ra)
    local c1
    local ctx = {}
    -- 078B
    ctx = {}
    RET = i16(olol_testGameFlag(425, ctx))
    c1 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_setGameFlag(425, ((((RET) == (0)) and 1 or 0)), ctx))
    return RET
end

-- the function 230: the mask of the trigger 0x0040
function M.level27_inf_f230(bp, sb, ra)
    local v53
    local ctx = {}
    -- 0798
    v53 = M.level27_inf_sub_0246(207, 262, 3, 43, 0, 0, (bp - 8), bp, 1954)
    -- 07A2
    if ((((((v53) == (2)) and 1 or 0))) == 0) then
            goto L07AD
        end
    -- 07A8
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(197, 1, ctx))
    -- 07AD
    ::L07AD::
    return RET
end

-- the function 133: the mask of the trigger 0x0040
function M.level27_inf_f133(bp, sb, ra)
    local c15, v54
    local ctx = {}
    -- 07AF
    v54 = M.level27_inf_sub_00A2(133, 2, 189, 1, -75, 0, 0, 6, 0, -1, (bp - 12), bp, 1981)
    -- 07BD
    R[7] = i16(v54)
    ctx = {}
    RET = i16(olol_getWallType(0, 2, ctx))
    c15 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(427, ctx))
    if ((((((c15) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L07D6
        end
    -- 07D1
    ctx = {}
    RET = i16(olol_setGameFlag(427, 1, ctx))
    -- 07D6
    ::L07D6::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L07E0
        end
    -- 07DB
    ctx = {}
    RET = i16(olol_createHandItem(38, 0, 0, ctx))
    -- 07E0
    ::L07E0::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L07EB
        end
    -- 07E5
    ctx = {}
    RET = i16(olol_createHandItem(216, 0, 0, ctx))
    -- 07EB
    ::L07EB::
    if ((((((R[7]) == (3)) and 1 or 0))) == 0) then
            goto L07F6
        end
    -- 07F0
    ctx = {}
    RET = i16(olol_createHandItem(230, 0, 0, ctx))
    -- 07F6
    ::L07F6::
    if ((((((R[7]) == (4)) and 1 or 0))) == 0) then
            goto L0801
        end
    -- 07FB
    ctx = {}
    RET = i16(olol_createHandItem(216, 0, 0, ctx))
    -- 0801
    ::L0801::
    if ((((((R[7]) == (5)) and 1 or 0))) == 0) then
            goto L080C
        end
    -- 0806
    ctx = {}
    RET = i16(olol_createHandItem(215, 0, 0, ctx))
    -- 080C
    ::L080C::
    if ((((((R[7]) == (6)) and 1 or 0))) == 0) then
            goto L0817
        end
    -- 0811
    ctx = {}
    RET = i16(olol_createHandItem(215, 0, 0, ctx))
    -- 0817
    ::L0817::
    return RET
end

-- the function 165: the mask of the trigger 0x0400
function M.level27_inf_f165(bp, sb, ra)
    local c1, v55
    local ctx = {}
    -- 0819
    v55 = M.level27_inf_sub_00A2(133, 2, 189, 1, -75, 0, 0, 3, 0, -1, (bp - 12), bp, 2087)
    -- 0827
    ctx = {}
    RET = i16(olol_getWallType(0, 2, ctx))
    c1 = ((((RET) == (-1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(427, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L083E
        end
    -- 0839
    ctx = {}
    RET = i16(olol_setGameFlag(427, 1, ctx))
    -- 083E
    ::L083E::
    return RET
end

-- the function 233: the mask of the trigger 0x0040
function M.level27_inf_f233(bp, sb, ra)
    local ctx = {}
    -- 0840
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(169, 0, ctx))
    return RET
end

-- the function 202: the mask of the trigger 0x0002
function M.level27_inf_f202(bp, sb, ra)
    local ctx = {}
    -- 0847
    ctx = {}
    RET = i16(olol_getWallType(200, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0860
        end
    -- 0851
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(200, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(203, -1, 1, ctx))
    -- 0860
    ::L0860::
    return RET
end

-- the function 104: the mask of the trigger 0x0082
function M.level27_inf_f104(bp, sb, ra)
    local v56
    local ctx = {}
    -- 0862
    ctx = {}
    RET = i16(olol_getWallType(104, 0, ctx))
    if ((((((((((RET) == (42)) and 1 or 0))) ~= 0) and ((((((R[0]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L087B
        end
    -- 086F
    ctx = {}
    RET = i16(olol_setWallType(200, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(203, -1, 0, ctx))
    -- 087B
    ::L087B::
    v56 = M.level27_inf_sub_039B(104, 26, 104, 1, (bp - 6), bp, 2177)
    -- 0881
    return RET
end

-- the function 40: the mask of the trigger 0x0040
function M.level27_inf_f40(bp, sb, ra)
    local ctx = {}
    -- 0884
    ctx = {}
    RET = i16(olol_countBlockItems(73, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L0895
        end
    -- 088C
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(73, 3, 31, 1, ctx))
    -- 0895
    ::L0895::
    return RET
end

-- the function 72: the mask of the trigger 0x0002
function M.level27_inf_f72(bp, sb, ra)
    local v57
    local ctx = {}
    -- 0897
    ctx = {}
    RET = i16(olol_getWallType(104, 0, ctx))
    if ((((((RET) ~= (42)) and 1 or 0))) == 0) then
            goto L08A6
        end
    -- 08A0
    v57 = M.level27_inf_sub_0300(104, 26, 104, (bp - 5), bp, 2213)
    -- 08A5
    -- 08A6
    ::L08A6::
    return RET
end

-- the function 71: the mask of the trigger 0x0040
function M.level27_inf_f71(bp, sb, ra)
    local c1, v58
    local ctx = {}
    -- 08A8
    ctx = {}
    RET = i16(olol_getWallType(73, 3, ctx))
    c1 = ((((RET) ~= (31)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(73, ctx))
    if ((((((c1) ~= 0) and ((((((0) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08BE
        end
    -- 08B8
    v58 = M.level27_inf_sub_0300(104, 26, 104, (bp - 5), bp, 2237)
    -- 08BD
    -- 08BE
    ::L08BE::
    return RET
end

-- the function 236: the mask of the trigger 0x0040
function M.level27_inf_f236(bp, sb, ra)
    local ctx = {}
    -- 08C0
    ctx = {}
    RET = i16(olol_testGameFlag(430, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L08D2
        end
    -- 08C9
    ctx = {}
    RET = i16(olol_setGameFlag(430, 1, ctx))
    ctx = {}
    RET = i16(olol_blockDoor(1, ctx))
            goto L08D7
    -- 08D2
    ::L08D2::
    ctx = {}
    RET = i16(olol_setGameFlag(430, 0, ctx))
    -- 08D7
    ::L08D7::
    return RET
end

-- the function 332: the mask of the trigger 0x0040
function M.level27_inf_f332(bp, sb, ra)
    local v59
    local ctx = {}
    -- 08D9
    v59 = M.level27_inf_sub_0343(301, 27, 730, 2, (bp - 6), bp, 2273)
    -- 08E1
    return RET
end

-- the function 301: the mask of the trigger 0x0083
function M.level27_inf_f301(bp, sb, ra)
    local v60
    local ctx = {}
    -- 08E4
    v60 = M.level27_inf_sub_03DE(301, 27, 730, 2, (bp - 6), bp, 2284)
    -- 08EC
    return RET
end

-- the function 205: the mask of the trigger 0x0002
function M.level27_inf_f205(bp, sb, ra)
    local v61, v62
    local ctx = {}
    -- 08EF
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0919
        end
    -- 08F5
    ctx = {}
    RET = i16(olol_testGameFlag(428, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0919
        end
    -- 08FE
    v61 = M.level27_inf_sub_0038(109, 64, 192, 2, 4, 20, 72, (bp - 9), bp, 2312)
    -- 0908
    v62 = M.level27_inf_sub_0038(109, 192, 64, 2, 4, 20, 56, (bp - 9), bp, 2323)
    -- 0913
    ctx = {}
    RET = i16(olol_setGameFlag(428, 1, ctx))
    -- 0919
    ::L0919::
    return RET
end

-- the function 77: the mask of the trigger 0x80C0
function M.level27_inf_f77(bp, sb, ra)
    local ctx = {}
    -- 091B
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(141, 0, ctx))
    return RET
end

-- the function 45: the mask of the trigger 0x0040
function M.level27_inf_f45(bp, sb, ra)
    local ctx = {}
    -- 0922
    ctx = {}
    RET = i16(olol_testGameFlag(431, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0940
        end
    -- 092B
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L0940
        end
    -- 0935
    ctx = {}
    RET = i16(olol_createHandItem(73, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(431, 1, ctx))
    do
        return RET
    end
    -- 0940
    ::L0940::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 24, ctx))
    ctx = {}
    RET = i16(olol_inflictDamage(0, 2, -32768, 0, 0, ctx))
    return RET
end

-- the function 209: the mask of the trigger 0x0002
function M.level27_inf_f209(bp, sb, ra)
    local v63, v64
    local ctx = {}
    -- 094F
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0979
        end
    -- 0955
    ctx = {}
    RET = i16(olol_testGameFlag(432, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0979
        end
    -- 095E
    v63 = M.level27_inf_sub_0038(113, 64, 192, 2, 4, 20, 72, (bp - 9), bp, 2408)
    -- 0968
    v64 = M.level27_inf_sub_0038(113, 192, 64, 2, 4, 20, 56, (bp - 9), bp, 2419)
    -- 0973
    ctx = {}
    RET = i16(olol_setGameFlag(432, 1, ctx))
    -- 0979
    ::L0979::
    return RET
end

-- the function 81: the mask of the trigger 0x80C0
function M.level27_inf_f81(bp, sb, ra)
    local ctx = {}
    -- 097B
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(145, 0, ctx))
    return RET
end

-- the function 276: the mask of the trigger 0x0040
function M.level27_inf_f276(bp, sb, ra)
    local ctx = {}
    -- 0982
    ctx = {}
    RET = i16(olol_getWallType(403, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L099B
        end
    -- 098C
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(403, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(403, 1, 29, ctx))
    -- 099B
    ::L099B::
    return RET
end

-- the function 343: the mask of the trigger 0x0040
function M.level27_inf_f343(bp, sb, ra)
    local ctx = {}
    -- 099D
    ctx = {}
    RET = i16(olol_getWallType(341, 3, ctx))
    if ((((((RET) ~= (3)) and 1 or 0))) == 0) then
            goto L09AA
        end
    -- 09A7
    ctx = {}
    RET = i16(olol_blockDoor(1, ctx))
    -- 09AA
    ::L09AA::
    return RET
end

-- the function 786: the mask of the trigger 0x0040
function M.level27_inf_f786(bp, sb, ra)
    local c1, v65
    local ctx = {}
    -- 09AC
    ctx = {}
    RET = i16(olol_getWallType(786, 0, ctx))
    c1 = ((((RET) == (55)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(850, 2, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (57)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L09C7
        end
    -- 09BF
    v65 = M.level27_inf_sub_0300(818, 26, 818, (bp - 5), bp, 2502)
    -- 09C6
    -- 09C7
    ::L09C7::
    return RET
end

-- the function 818: the mask of the trigger 0x0082
function M.level27_inf_f818(bp, sb, ra)
    local v66
    local ctx = {}
    -- 09C9
    v66 = M.level27_inf_sub_039B(818, 26, 818, 0, (bp - 6), bp, 2513)
    -- 09D1
    return RET
end

-- the function 850: the mask of the trigger 0x0040
function M.level27_inf_f850(bp, sb, ra)
    local c1, v67
    local ctx = {}
    -- 09D4
    ctx = {}
    RET = i16(olol_getWallType(786, 0, ctx))
    c1 = ((((RET) == (55)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(850, 2, ctx))
    if ((((((c1) ~= 0) and ((((((RET) == (57)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L09EF
        end
    -- 09E7
    v67 = M.level27_inf_sub_0300(818, 26, 818, (bp - 5), bp, 2542)
    -- 09EE
    -- 09EF
    ::L09EF::
    return RET
end

-- the function 816: the mask of the trigger 0x0082
function M.level27_inf_f816(bp, sb, ra)
    local v68, v69
    local ctx = {}
    -- 09F1
    v68 = M.level27_inf_sub_039B(816, 26, 816, 0, (bp - 6), bp, 2553)
    -- 09F9
    if ((v68) == 0) then
            goto L0A05
        end
    -- 09FD
    v69 = M.level27_inf_sub_0300(816, 26, 816, (bp - 5), bp, 2564)
    -- 0A04
    -- 0A05
    ::L0A05::
    return RET
end

-- the function 813: the mask of the trigger 0x0080
function M.level27_inf_f813(bp, sb, ra)
    local ctx = {}
    -- 0A07
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(813, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 14, ctx))
    R[7] = i16(RET)
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L0A2C
        end
    -- 0A1B
    ctx = {}
    RET = i16(olol_deleteLevelItem(R[2], ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(243, R[7], 0, 27, 813, 255, 128, 8, ctx))
    -- 0A2C
    ::L0A2C::
    return RET
end

-- the function 845: the mask of the trigger 0x0040
function M.level27_inf_f845(bp, sb, ra)
    local ctx = {}
    -- 0A2E
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(813, 1, 31, 1, ctx))
    return RET
end

-- the function 654: the mask of the trigger 0x0002
function M.level27_inf_f654(bp, sb, ra)
    local ctx = {}
    -- 0A3A
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(655, -1, ctx))
    return RET
end

-- the function 686: the mask of the trigger 0x0040
function M.level27_inf_f686(bp, sb, ra)
    local ctx = {}
    -- 0A41
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    return RET
end

-- the function 621: the mask of the trigger 0x0040
function M.level27_inf_f621(bp, sb, ra)
    local ctx = {}
    -- 0A46
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    return RET
end

-- the function 684: the mask of the trigger 0x0040
function M.level27_inf_f684(bp, sb, ra)
    local ctx = {}
    -- 0A4B
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    return RET
end

-- the function 619: the mask of the trigger 0x0040
function M.level27_inf_f619(bp, sb, ra)
    local ctx = {}
    -- 0A50
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    return RET
end

-- the function 653: the mask of the trigger 0x0002
function M.level27_inf_f653(bp, sb, ra)
    local v70
    local ctx = {}
    -- 0A55
    ctx = {}
    RET = i16(olol_setGlobalVar(11, 0, 0, ctx))
    v70 = M.level27_inf_main(1, (bp - 3), bp, 2653)
    -- 0A5D
    return RET
end

-- the function 652: the mask of the trigger 0x0002
function M.level27_inf_f652(bp, sb, ra)
    local v71
    local ctx = {}
    -- 0A60
    ctx = {}
    RET = i16(olol_paletteFlash(7, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(11, 1, 1, ctx))
    v71 = M.level27_inf_main(0, (bp - 3), bp, 2667)
    -- 0A6B
    return RET
end

-- the function 650: the mask of the trigger 0x0083
function M.level27_inf_f650(bp, sb, ra)
    local c1, v72, v73, v74
    local ctx = {}
    -- 0A6E
    ctx = {}
    RET = i16(olol_getWallType(621, 2, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_getWallType(619, 2, ctx))
    if ((((((c1) == (RET)) and 1 or 0))) == 0) then
            goto L0A9D
        end
    -- 0A7D
    ctx = {}
    RET = i16(olol_getWallType(619, 2, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L0A92
        end
    -- 0A87
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    v72 = M.level27_inf_sub_043E(650, 27, 744, c1, (bp - 6), bp, 2704)
    -- 0A90
            goto L0A9C
    -- 0A92
    ::L0A92::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    v73 = M.level27_inf_sub_043E(650, 26, 503, c1, (bp - 6), bp, 2715)
    -- 0A9B
    -- 0A9C
    ::L0A9C::
            goto L0AA7
    -- 0A9D
    ::L0A9D::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    v74 = M.level27_inf_sub_043E(650, 27, 730, c1, (bp - 6), bp, 2726)
    -- 0AA6
    -- 0AA7
    ::L0AA7::
    return RET
end

-- the function 683: the mask of the trigger 0x0083
function M.level27_inf_f683(bp, sb, ra)
    local c1, v75, v76, v77
    local ctx = {}
    -- 0AA9
    ctx = {}
    RET = i16(olol_getWallType(684, 0, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_getWallType(686, 0, ctx))
    if ((((((c1) == (RET)) and 1 or 0))) == 0) then
            goto L0AD8
        end
    -- 0AB8
    ctx = {}
    RET = i16(olol_getWallType(619, 2, ctx))
    if ((((((RET) == (38)) and 1 or 0))) == 0) then
            goto L0ACD
        end
    -- 0AC2
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    v75 = M.level27_inf_sub_043E(683, 27, 744, c1, (bp - 6), bp, 2763)
    -- 0ACB
            goto L0AD7
    -- 0ACD
    ::L0ACD::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    v76 = M.level27_inf_sub_043E(683, 26, 503, c1, (bp - 6), bp, 2774)
    -- 0AD6
    -- 0AD7
    ::L0AD7::
            goto L0AE2
    -- 0AD8
    ::L0AD8::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    v77 = M.level27_inf_sub_043E(683, 27, 730, c1, (bp - 6), bp, 2785)
    -- 0AE1
    -- 0AE2
    ::L0AE2::
    return RET
end

-- the function 712: the mask of the trigger 0x0002
function M.level27_inf_f712(bp, sb, ra)
    local ctx = {}
    -- 0AE4
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 745: the mask of the trigger 0x0002
function M.level27_inf_f745(bp, sb, ra)
    local ctx = {}
    -- 0AF0
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 743: the mask of the trigger 0x0002
function M.level27_inf_f743(bp, sb, ra)
    local ctx = {}
    -- 0AFC
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 775: the mask of the trigger 0x0002
function M.level27_inf_f775(bp, sb, ra)
    local ctx = {}
    -- 0B08
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 774: the mask of the trigger 0x0002
function M.level27_inf_f774(bp, sb, ra)
    local ctx = {}
    -- 0B14
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 806: the mask of the trigger 0x018A
function M.level27_inf_f806(bp, sb, ra)
    local v78, v79
    local ctx = {}
    -- 0B20
    v78 = M.level27_inf_sub_0062(806, 0, (bp - 4), bp, 2853)
    -- 0B25
    R[7] = i16(v78)
    if ((((((((((R[7]) == (3)) and 1 or 0))) ~= 0) or ((((((R[7]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0B39
        end
    -- 0B31
    v79 = M.level27_inf_sub_0300(746, 26, 746, (bp - 5), bp, 2872)
    -- 0B38
    -- 0B39
    ::L0B39::
    return RET
end

-- the function 746: the mask of the trigger 0x0082
function M.level27_inf_f746(bp, sb, ra)
    local v80
    local ctx = {}
    -- 0B3B
    v80 = M.level27_inf_sub_039B(746, 26, 746, 0, (bp - 6), bp, 2883)
    -- 0B43
    return RET
end

-- the function 714: the mask of the trigger 0x0002
function M.level27_inf_f714(bp, sb, ra)
    local ctx = {}
    -- 0B46
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 682: the mask of the trigger 0x018A
function M.level27_inf_f682(bp, sb, ra)
    local v81, v82
    local ctx = {}
    -- 0B52
    v81 = M.level27_inf_sub_0062(682, 0, (bp - 4), bp, 2903)
    -- 0B57
    R[7] = i16(v81)
    if ((((((((((R[7]) == (3)) and 1 or 0))) ~= 0) or ((((((R[7]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0B6B
        end
    -- 0B63
    v82 = M.level27_inf_sub_0300(742, 26, 742, (bp - 5), bp, 2922)
    -- 0B6A
    -- 0B6B
    ::L0B6B::
    return RET
end

-- the function 742: the mask of the trigger 0x0082
function M.level27_inf_f742(bp, sb, ra)
    local v83
    local ctx = {}
    -- 0B6D
    v83 = M.level27_inf_sub_039B(742, 26, 742, 0, (bp - 6), bp, 2933)
    -- 0B75
    return RET
end

-- the function 710: the mask of the trigger 0x0002
function M.level27_inf_f710(bp, sb, ra)
    local ctx = {}
    -- 0B78
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 678: the mask of the trigger 0x018A
function M.level27_inf_f678(bp, sb, ra)
    local v84, v85
    local ctx = {}
    -- 0B84
    v84 = M.level27_inf_sub_0062(678, 0, (bp - 4), bp, 2953)
    -- 0B89
    R[7] = i16(v84)
    if ((((((((((R[7]) == (3)) and 1 or 0))) ~= 0) or ((((((R[7]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0B9D
        end
    -- 0B95
    v85 = M.level27_inf_sub_0300(810, 26, 810, (bp - 5), bp, 2972)
    -- 0B9C
    -- 0B9D
    ::L0B9D::
    return RET
end

-- the function 778: the mask of the trigger 0x0002
function M.level27_inf_f778(bp, sb, ra)
    local ctx = {}
    -- 0B9F
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 810: the mask of the trigger 0x0082
function M.level27_inf_f810(bp, sb, ra)
    local v86
    local ctx = {}
    -- 0BAB
    v86 = M.level27_inf_sub_039B(810, 26, 810, 0, (bp - 6), bp, 2995)
    -- 0BB3
    return RET
end

-- the function 842: the mask of the trigger 0x018A
function M.level27_inf_f842(bp, sb, ra)
    local v87, v88
    local ctx = {}
    -- 0BB6
    v87 = M.level27_inf_sub_0062(842, 0, (bp - 4), bp, 3003)
    -- 0BBB
    R[7] = i16(v87)
    if ((((((((((R[7]) == (3)) and 1 or 0))) ~= 0) or ((((((R[7]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0BCF
        end
    -- 0BC7
    v88 = M.level27_inf_sub_0300(840, 26, 840, (bp - 5), bp, 3022)
    -- 0BCE
    -- 0BCF
    ::L0BCF::
    return RET
end

-- the function 841: the mask of the trigger 0x0002
function M.level27_inf_f841(bp, sb, ra)
    local ctx = {}
    -- 0BD1
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 840: the mask of the trigger 0x0082
function M.level27_inf_f840(bp, sb, ra)
    local v89
    local ctx = {}
    -- 0BDD
    v89 = M.level27_inf_sub_039B(840, 26, 840, 0, (bp - 6), bp, 3045)
    -- 0BE5
    return RET
end

-- the function 811: the mask of the trigger 0x0082
function M.level27_inf_f811(bp, sb, ra)
    local v90
    local ctx = {}
    -- 0BE8
    v90 = M.level27_inf_sub_039B(811, 26, 811, 0, (bp - 6), bp, 3056)
    -- 0BF0
    return RET
end

-- the function 809: the mask of the trigger 0x0082
function M.level27_inf_f809(bp, sb, ra)
    local v91
    local ctx = {}
    -- 0BF3
    v91 = M.level27_inf_sub_039B(809, 26, 809, 0, (bp - 6), bp, 3067)
    -- 0BFB
    return RET
end

-- the function 807: the mask of the trigger 0x0082
function M.level27_inf_f807(bp, sb, ra)
    local v92
    local ctx = {}
    -- 0BFE
    v92 = M.level27_inf_sub_039B(807, 26, 807, 0, (bp - 6), bp, 3078)
    -- 0C06
    return RET
end

-- the function 805: the mask of the trigger 0x0082
function M.level27_inf_f805(bp, sb, ra)
    local v93
    local ctx = {}
    -- 0C09
    v93 = M.level27_inf_sub_039B(805, 26, 805, 0, (bp - 6), bp, 3089)
    -- 0C11
    return RET
end

-- the function 741: the mask of the trigger 0x0082
function M.level27_inf_f741(bp, sb, ra)
    local v94
    local ctx = {}
    -- 0C14
    v94 = M.level27_inf_sub_039B(741, 26, 741, 0, (bp - 6), bp, 3100)
    -- 0C1C
    return RET
end

-- the function 677: the mask of the trigger 0x0082
function M.level27_inf_f677(bp, sb, ra)
    local v95
    local ctx = {}
    -- 0C1F
    v95 = M.level27_inf_sub_039B(677, 26, 677, 0, (bp - 6), bp, 3111)
    -- 0C27
    return RET
end

-- the function 711: the mask of the trigger 0x0082
function M.level27_inf_f711(bp, sb, ra)
    local v96
    local ctx = {}
    -- 0C2A
    v96 = M.level27_inf_sub_039B(711, 26, 711, 0, (bp - 6), bp, 3122)
    -- 0C32
    return RET
end

-- the function 680: the mask of the trigger 0x0082
function M.level27_inf_f680(bp, sb, ra)
    local v97
    local ctx = {}
    -- 0C35
    v97 = M.level27_inf_sub_039B(680, 26, 680, 0, (bp - 6), bp, 3133)
    -- 0C3D
    return RET
end

-- the function 681: the mask of the trigger 0x0082
function M.level27_inf_f681(bp, sb, ra)
    local v98
    local ctx = {}
    -- 0C40
    v98 = M.level27_inf_sub_039B(681, 26, 681, 0, (bp - 6), bp, 3144)
    -- 0C48
    return RET
end

-- the function 713: the mask of the trigger 0x0082
function M.level27_inf_f713(bp, sb, ra)
    local v99
    local ctx = {}
    -- 0C4B
    v99 = M.level27_inf_sub_039B(713, 26, 713, 0, (bp - 6), bp, 3155)
    -- 0C53
    return RET
end

-- the function 776: the mask of the trigger 0x0082
function M.level27_inf_f776(bp, sb, ra)
    local v100
    local ctx = {}
    -- 0C56
    v100 = M.level27_inf_sub_039B(776, 26, 776, 0, (bp - 6), bp, 3166)
    -- 0C5E
    return RET
end

-- the function 715: the mask of the trigger 0x0082
function M.level27_inf_f715(bp, sb, ra)
    local v101
    local ctx = {}
    -- 0C61
    v101 = M.level27_inf_sub_039B(715, 26, 715, 0, (bp - 6), bp, 3177)
    -- 0C69
    return RET
end

-- the function 808: the mask of the trigger 0x0002
function M.level27_inf_f808(bp, sb, ra)
    local ctx = {}
    -- 0C6C
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 839: the mask of the trigger 0x0002
function M.level27_inf_f839(bp, sb, ra)
    local ctx = {}
    -- 0C78
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 709: the mask of the trigger 0x0002
function M.level27_inf_f709(bp, sb, ra)
    local ctx = {}
    -- 0C84
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 679: the mask of the trigger 0x0002
function M.level27_inf_f679(bp, sb, ra)
    local ctx = {}
    -- 0C90
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 647: the mask of the trigger 0x0002
function M.level27_inf_f647(bp, sb, ra)
    local ctx = {}
    -- 0C9C
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 648: the mask of the trigger 0x0002
function M.level27_inf_f648(bp, sb, ra)
    local ctx = {}
    -- 0CA8
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    return RET
end

-- the function 747: the mask of the trigger 0x0002
function M.level27_inf_f747(bp, sb, ra)
    local ctx = {}
    -- 0CB4
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    ctx = {}
    RET = i16(olol_moveParty(4, ctx))
    return RET
end

-- the function 906: the mask of the trigger 0x0040
function M.level27_inf_f906(bp, sb, ra)
    local ctx = {}
    -- 0CC0
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(906, -1, 0, ctx))
    return RET
end

-- the function 904: the mask of the trigger 0x0002
function M.level27_inf_f904(bp, sb, ra)
    local v102
    local ctx = {}
    -- 0CCB
    ctx = {}
    RET = i16(olol_setGlobalVar(11, 0, 0, ctx))
    v102 = M.level27_inf_main(1, (bp - 3), bp, 3283)
    -- 0CD3
    return RET
end

-- the function 936: the mask of the trigger 0x0083
function M.level27_inf_f936(bp, sb, ra)
    local v103
    local ctx = {}
    -- 0CD6
    v103 = M.level27_inf_sub_048B(936, 904, 2, 28, 936, (bp - 7), bp, 3296)
    -- 0CE0
    return RET
end

-- the function 971: the mask of the trigger 0x0040
function M.level27_inf_f971(bp, sb, ra)
    local ctx = {}
    -- 0CE3
    ctx = {}
    RET = i16(olol_countBlockItems(969, ctx))
    if ((((((0) < (RET)) and 1 or 0))) == 0) then
            goto L0CF6
        end
    -- 0CEC
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(969, 1, 31, 1, ctx))
    -- 0CF6
    ::L0CF6::
    return RET
end

-- the function 970: the mask of the trigger 0x0002
function M.level27_inf_f970(bp, sb, ra)
    local ctx = {}
    -- 0CF8
    ctx = {}
    RET = i16(olol_getWallType(906, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0D11
        end
    -- 0D02
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(906, -1, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(906, 0, 29, ctx))
    -- 0D11
    ::L0D11::
    return RET
end

-- the function 1002: the mask of the trigger 0x0040
function M.level27_inf_f1002(bp, sb, ra)
    local c1
    local ctx = {}
    -- 0D13
    ctx = {}
    RET = i16(olol_countBlockItems(969, ctx))
    c1 = ((((0) < (RET)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getWallType(969, 1, ctx))
    if ((((((c1) ~= 0) and ((((((RET) ~= (31)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0D2E
        end
    -- 0D25
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(906, -1, 0, ctx))
    -- 0D2E
    ::L0D2E::
    return RET
end

-- the function 403: the mask of the trigger 0x0040
function M.level27_inf_f403(bp, sb, ra)
    local ctx = {}
    -- 0D30
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(403, -1, 0, ctx))
    return RET
end

-- the function 338: the mask of the trigger 0x0040
function M.level27_inf_f338(bp, sb, ra)
    local ctx = {}
    -- 0D3B
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(341, 0, ctx))
    return RET
end

-- the subroutine at 0D41
function M.level27_inf_sub_0D41(a1, a2, a3, bp, sb, ra)
    local F = M.frame(3393)
    local p104
    local ctx = {}
    -- 0D41
    R[7] = i16(0)
    if ((((((a1) == (1)) and 1 or 0))) == 0) then
            goto L0D4F
        end
    -- 0D49
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 16, -1, -1, ctx))
    -- 0D4F
    ::L0D4F::
    if ((((((a1) == (2)) and 1 or 0))) == 0) then
            goto L0D5A
        end
    -- 0D54
    ctx = {}
    RET = i16(olol_setupDialogueButtons(1, 17, -1, -1, ctx))
    -- 0D5A
    ::L0D5A::
    if ((((((a2) ~= (-1)) and 1 or 0))) == 0) then
            goto L0D62
        end
    -- 0D5F
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    -- 0D62
    ::L0D62::
    if ((((((a2) == (-1)) and 1 or 0))) == 0) then
            goto L0D77
        end
    -- 0D67
    ::L0D67::
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0D74
        end
    -- 0D6C
    ctx = {}
    RET = i16(olol_processDialogue(ctx))
    R[7] = i16(RET)
    if ((a3) == 0) then
            goto L0D73
        end
    -- 0D72
    ctx = {}
    RET = i16(olol_update(ctx))
    -- 0D73
    ::L0D73::
            goto L0D67
    -- 0D74
    ::L0D74::
    F.l1 = i16(R[7])
    p104 = F.l1
            goto L0D89
    -- 0D77
    ::L0D77::
    if ((((((((((a1) ~= (0)) and 1 or 0))) ~= 0) or ((((((a1) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0D83
        end
    -- 0D80
    ctx = {}
    RET = i16(olol_resetTimDialogueState(a2, ctx))
    -- 0D83
    ::L0D83::
    ctx = {}
    RET = i16(olol_runTimScript(a2, 1, ctx))
    F.l1 = i16(RET)
    p104 = F.l1
    -- 0D89
    ::L0D89::
    if ((a3) == 0) then
            goto L0D8D
        end
    -- 0D8C
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    -- 0D8D
    ::L0D8D::
    RET = i16(p104)
    return RET
end

-- the subroutine at 0D93
function M.level27_inf_sub_0D93(a1, a2, a3, a4, a5, bp, sb, ra)
    local v105
    local ctx = {}
    -- 0D93
    ctx = {}
    RET = i16(olol_stopTimScript(a2, ctx))
    if ((((((a4) ~= (-1)) and 1 or 0))) == 0) then
            goto L0DA0
        end
    -- 0D9B
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a5
    RET = i16(olol_playDialogueTalkText(a4, ctx))
    -- 0DA0
    ::L0DA0::
    v105 = M.level27_inf_sub_0D41(a1, a2, a3, (bp - 5), bp, 3493)
    -- 0DA5
    RET = i16(v105)
    return RET
end

-- the subroutine at 0DAA
function M.level27_inf_sub_0DAA(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(3498)
    local c107, v106
    local ctx = {}
    -- 0DAA
    ctx = {}
    RET = i16(olol_loadTimScript(a1, a2, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_clearDialogueField(ctx))
    v106 = M.level27_inf_sub_0D93(a4, a1, a5, a3, a6, (bp - 8), bp, 3511)
    -- 0DB7
    F.l1 = i16(v106)
    c107 = F.l1
    ctx = {}
    RET = i16(olol_releaseTimScript(a1, ctx))
    RET = i16(c107)
    return RET
end

-- the subroutine at 0DC3
function M.level27_inf_sub_0DC3(a1, a2, a3, a4, bp, sb, ra)
    local v108
    local ctx = {}
    -- 0DC3
    v108 = M.level27_inf_sub_0DAA(0, a1, a2, a3, 1, a4, (bp - 8), bp, 3531)
    -- 0DCB
    RET = i16(v108)
    return RET
end

-- the subroutine at 0DD0
function M.level27_inf_sub_0DD0(a1, a2, a3, a4, bp, sb, ra)
    local v109
    local ctx = {}
    -- 0DD0
    if ((((((a3) == (0)) and 1 or 0))) == 0) then
            goto L0DDF
        end
    -- 0DD5
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 0, a2, ctx))
    RET = i16(0)
    do
        return RET
    end
    -- 0DDF
    ::L0DDF::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_clearDialogueField(ctx))
    ctx = {}
    ctx[1] = a4
    RET = i16(olol_playCharacterScriptChat(a1, 1, a2, ctx))
    v109 = M.level27_inf_sub_0D41(a3, -1, 1, (bp - 5), bp, 3563)
    -- 0DEB
    RET = i16(v109)
    return RET
end

-- the subroutine at 0DF0
function M.level27_inf_sub_0DF0(bp, sb, ra)
    local ctx = {}
    -- 0DF0
    ctx = {}
    RET = i16(olol_loadSoundFile(300, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(300, ctx))
    ctx = {}
    RET = i16(olol_loadBitmap(2, 2, ctx))
    ctx = {}
    RET = i16(olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 0, 1, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(3, 0, i16((112) + (0)), 0, 10, i16((i16((i16((4) | (1))) | (8))) | (32)), ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 0, 1, 9, 1, 1, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 1, 6, 5, 0, 2, 200, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 2, 9, 1, 3, 3, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 3, 6, 5, 0, 4, 100, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 4, 1, 9, 2, 5, 0, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_setupBackgroundAnimationPart(0, 5, 6, 5, 0, 0, 500, 1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_fadeSequencePalette(ctx))
    ctx = {}
    RET = i16(olol_startBackgroundAnimation(0, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(450, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0E88
        end
    -- 0E7C
    ctx = {}
    RET = i16(olol_setGameFlag(450, 1, ctx))
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(3, 0, 8, ctx))
            goto L0E8E
    -- 0E88
    ::L0E88::
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 0, 9, ctx))
    -- 0E8E
    ::L0E8E::
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
    return RET
end

-- the subroutine at 0E93
function M.level27_inf_sub_0E93(bp, sb, ra)
    local v110, v111, v112, v113
    local ctx = {}
    -- 0E93
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(451, 1, ctx))
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L0EA3
        end
    -- 0E9D
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(0, 1, 1, 0, ctx))
    -- 0EA3
    ::L0EA3::
    ctx = {}
    RET = i16(olol_savePage5(ctx))
    ctx = {}
    RET = i16(olol_loadTimScript(0, 4, ctx))
    ctx = {}
    RET = i16(olol_runTimScript(0, 1, ctx))
    ctx = {}
    RET = i16(olol_releaseTimScript(0, ctx))
    ctx = {}
    RET = i16(olol_restorePage5(ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(301, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_prepareSpecialScene(0, 1, 1, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(301, ctx))
    ctx = {}
    RET = i16(olol_initAnimStruct(5, 0, i16((112) + (0)), 0, 6, i16((i16((i16((4) | (1))) | (32))) | (8)), ctx))
    v110 = M.level27_inf_sub_0DC3(6, 11, 1, 0, (bp - 6), bp, 3799)
    -- 0ED7
    v111 = M.level27_inf_sub_0DC3(6, 12, 1, 0, (bp - 6), bp, 3806)
    -- 0EDE
    ctx = {}
    RET = i16(olol_testGameFlag(452, ctx))
    if ((RET) == 0) then
            goto L0EE9
        end
    -- 0EE6
    R[7] = i16(13)
            goto L0EEB
    -- 0EE9
    ::L0EE9::
    R[7] = i16(14)
    -- 0EEB
    ::L0EEB::
    v112 = M.level27_inf_sub_0DD0(0, R[7], 1, 0, (bp - 6), bp, 3825)
    -- 0EF1
    v113 = M.level27_inf_sub_0DC3(6, 15, 1, 0, (bp - 6), bp, 3832)
    -- 0EF8
    ctx = {}
    RET = i16(olol_setWallType(377, -1, 69, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(306, ctx))
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(306, ctx))
    return RET
end

-- the function 377: the mask of the trigger 0x0040
function M.level27_inf_f377(bp, sb, ra)
    local v114, v115
    local ctx = {}
    -- 0F10
    ctx = {}
    RET = i16(olol_testGameFlag(451, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0F8A
        end
    -- 0F19
    ctx = {}
    RET = i16(olol_checkNeedSceneRestore(ctx))
    if ((RET) == 0) then
            goto L0F59
        end
    -- 0F1D
    ctx = {}
    RET = i16(olol_stopPortraitSpeechAnim(ctx))
    ctx = {}
    RET = i16(olol_drawExitButton(0, 1, ctx))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(250, 104, 291, 122, ctx))
    if ((RET) == 0) then
            goto L0F3C
        end
    -- 0F2D
    ctx = {}
    RET = i16(olol_loadSoundFile(306, ctx))
    ctx = {}
    RET = i16(olol_restoreAfterSpecialScene(1, 1, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_playMusicTrack(306, ctx))
    do
        return RET
    end
    -- 0F3C
    ::L0F3C::
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (221)) and 1 or 0))) == 0) then
            goto L0F4E
        end
    -- 0F49
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    v114 = M.level27_inf_sub_0E93((bp - 2), bp, 3916)
    -- 0F4C
    do
        return RET
    end
    -- 0F4E
    ::L0F4E::
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 0, 10, ctx))
    -- 0F54
    ctx = {}
    RET = i16(olol_drawExitButton(0, 0, ctx))
            goto L0F8A
    -- 0F59
    ::L0F59::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(190, 47, 209, 92, ctx))
    if ((RET) == 0) then
            goto L0F6A
        end
    -- 0F64
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 0, 6, ctx))
    -- 0F6A
    ::L0F6A::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(190, 34, 208, 47, ctx))
    if ((RET) == 0) then
            goto L0F8A
        end
    -- 0F75
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 16, ctx))
    if ((i16((RET) & (8))) == 0) then
            goto L0F88
        end
    -- 0F81
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_playCharacterScriptChat(0, 0, 7, ctx))
            goto L0F8A
    -- 0F88
    ::L0F88::
    v115 = M.level27_inf_sub_0DF0((bp - 2), bp, 3978)
    -- 0F8A
    ::L0F8A::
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
    { name = "level27_inf_main", kind = "main", index = -1, formals = 1, frame = 3 },
    { name = "level27_inf_sub_0038", kind = "subroutine", index = 56, formals = 7, frame = 3 },
    { name = "level27_inf_sub_0062", kind = "subroutine", index = 98, formals = 2, frame = 3 },
    { name = "level27_inf_sub_00A2", kind = "subroutine", index = 162, formals = 10, frame = 3 },
    { name = "level27_inf_sub_0246", kind = "subroutine", index = 582, formals = 6, frame = 3 },
    { name = "level27_inf_sub_0300", kind = "subroutine", index = 768, formals = 3, frame = 3 },
    { name = "level27_inf_sub_0343", kind = "subroutine", index = 835, formals = 4, frame = 3 },
    { name = "level27_inf_sub_039B", kind = "subroutine", index = 923, formals = 4, frame = 3 },
    { name = "level27_inf_sub_03DE", kind = "subroutine", index = 990, formals = 4, frame = 3 },
    { name = "level27_inf_sub_043E", kind = "subroutine", index = 1086, formals = 4, frame = 3 },
    { name = "level27_inf_sub_048B", kind = "subroutine", index = 1163, formals = 5, frame = 3 },
    { name = "level27_inf_sub_04D3", kind = "subroutine", index = 1235, formals = 1, frame = 3 },
    { name = "level27_inf_sub_0508", kind = "subroutine", index = 1288, formals = 2, frame = 3 },
    { name = "level27_inf_sub_0532", kind = "subroutine", index = 1330, formals = 2, frame = 3 },
    { name = "level27_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level27_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level27_inf_f1026", kind = "function", index = 1026, formals = 0, frame = 3 },
    { name = "level27_inf_f1027", kind = "function", index = 1027, formals = 0, frame = 3 },
    { name = "level27_inf_f469", kind = "function", index = 469, formals = 0, frame = 3 },
    { name = "level27_inf_f523", kind = "function", index = 523, formals = 0, frame = 3 },
    { name = "level27_inf_f361", kind = "function", index = 361, formals = 0, frame = 3 },
    { name = "level27_inf_f323", kind = "function", index = 323, formals = 0, frame = 3 },
    { name = "level27_inf_f292", kind = "function", index = 292, formals = 0, frame = 3 },
    { name = "level27_inf_f226", kind = "function", index = 226, formals = 0, frame = 3 },
    { name = "level27_inf_f230", kind = "function", index = 230, formals = 0, frame = 3 },
    { name = "level27_inf_f133", kind = "function", index = 133, formals = 0, frame = 3 },
    { name = "level27_inf_f165", kind = "function", index = 165, formals = 0, frame = 3 },
    { name = "level27_inf_f233", kind = "function", index = 233, formals = 0, frame = 3 },
    { name = "level27_inf_f202", kind = "function", index = 202, formals = 0, frame = 3 },
    { name = "level27_inf_f104", kind = "function", index = 104, formals = 0, frame = 3 },
    { name = "level27_inf_f40", kind = "function", index = 40, formals = 0, frame = 3 },
    { name = "level27_inf_f72", kind = "function", index = 72, formals = 0, frame = 3 },
    { name = "level27_inf_f71", kind = "function", index = 71, formals = 0, frame = 3 },
    { name = "level27_inf_f236", kind = "function", index = 236, formals = 0, frame = 3 },
    { name = "level27_inf_f332", kind = "function", index = 332, formals = 0, frame = 3 },
    { name = "level27_inf_f301", kind = "function", index = 301, formals = 0, frame = 3 },
    { name = "level27_inf_f205", kind = "function", index = 205, formals = 0, frame = 3 },
    { name = "level27_inf_f77", kind = "function", index = 77, formals = 0, frame = 3 },
    { name = "level27_inf_f45", kind = "function", index = 45, formals = 0, frame = 3 },
    { name = "level27_inf_f209", kind = "function", index = 209, formals = 0, frame = 3 },
    { name = "level27_inf_f81", kind = "function", index = 81, formals = 0, frame = 3 },
    { name = "level27_inf_f276", kind = "function", index = 276, formals = 0, frame = 3 },
    { name = "level27_inf_f343", kind = "function", index = 343, formals = 0, frame = 3 },
    { name = "level27_inf_f786", kind = "function", index = 786, formals = 0, frame = 3 },
    { name = "level27_inf_f818", kind = "function", index = 818, formals = 0, frame = 3 },
    { name = "level27_inf_f850", kind = "function", index = 850, formals = 0, frame = 3 },
    { name = "level27_inf_f816", kind = "function", index = 816, formals = 0, frame = 3 },
    { name = "level27_inf_f813", kind = "function", index = 813, formals = 0, frame = 3 },
    { name = "level27_inf_f845", kind = "function", index = 845, formals = 0, frame = 3 },
    { name = "level27_inf_f654", kind = "function", index = 654, formals = 0, frame = 3 },
    { name = "level27_inf_f686", kind = "function", index = 686, formals = 0, frame = 3 },
    { name = "level27_inf_f621", kind = "function", index = 621, formals = 0, frame = 3 },
    { name = "level27_inf_f684", kind = "function", index = 684, formals = 0, frame = 3 },
    { name = "level27_inf_f619", kind = "function", index = 619, formals = 0, frame = 3 },
    { name = "level27_inf_f653", kind = "function", index = 653, formals = 0, frame = 3 },
    { name = "level27_inf_f652", kind = "function", index = 652, formals = 0, frame = 3 },
    { name = "level27_inf_f650", kind = "function", index = 650, formals = 0, frame = 3 },
    { name = "level27_inf_f683", kind = "function", index = 683, formals = 0, frame = 3 },
    { name = "level27_inf_f712", kind = "function", index = 712, formals = 0, frame = 3 },
    { name = "level27_inf_f745", kind = "function", index = 745, formals = 0, frame = 3 },
    { name = "level27_inf_f743", kind = "function", index = 743, formals = 0, frame = 3 },
    { name = "level27_inf_f775", kind = "function", index = 775, formals = 0, frame = 3 },
    { name = "level27_inf_f774", kind = "function", index = 774, formals = 0, frame = 3 },
    { name = "level27_inf_f806", kind = "function", index = 806, formals = 0, frame = 3 },
    { name = "level27_inf_f746", kind = "function", index = 746, formals = 0, frame = 3 },
    { name = "level27_inf_f714", kind = "function", index = 714, formals = 0, frame = 3 },
    { name = "level27_inf_f682", kind = "function", index = 682, formals = 0, frame = 3 },
    { name = "level27_inf_f742", kind = "function", index = 742, formals = 0, frame = 3 },
    { name = "level27_inf_f710", kind = "function", index = 710, formals = 0, frame = 3 },
    { name = "level27_inf_f678", kind = "function", index = 678, formals = 0, frame = 3 },
    { name = "level27_inf_f778", kind = "function", index = 778, formals = 0, frame = 3 },
    { name = "level27_inf_f810", kind = "function", index = 810, formals = 0, frame = 3 },
    { name = "level27_inf_f842", kind = "function", index = 842, formals = 0, frame = 3 },
    { name = "level27_inf_f841", kind = "function", index = 841, formals = 0, frame = 3 },
    { name = "level27_inf_f840", kind = "function", index = 840, formals = 0, frame = 3 },
    { name = "level27_inf_f811", kind = "function", index = 811, formals = 0, frame = 3 },
    { name = "level27_inf_f809", kind = "function", index = 809, formals = 0, frame = 3 },
    { name = "level27_inf_f807", kind = "function", index = 807, formals = 0, frame = 3 },
    { name = "level27_inf_f805", kind = "function", index = 805, formals = 0, frame = 3 },
    { name = "level27_inf_f741", kind = "function", index = 741, formals = 0, frame = 3 },
    { name = "level27_inf_f677", kind = "function", index = 677, formals = 0, frame = 3 },
    { name = "level27_inf_f711", kind = "function", index = 711, formals = 0, frame = 3 },
    { name = "level27_inf_f680", kind = "function", index = 680, formals = 0, frame = 3 },
    { name = "level27_inf_f681", kind = "function", index = 681, formals = 0, frame = 3 },
    { name = "level27_inf_f713", kind = "function", index = 713, formals = 0, frame = 3 },
    { name = "level27_inf_f776", kind = "function", index = 776, formals = 0, frame = 3 },
    { name = "level27_inf_f715", kind = "function", index = 715, formals = 0, frame = 3 },
    { name = "level27_inf_f808", kind = "function", index = 808, formals = 0, frame = 3 },
    { name = "level27_inf_f839", kind = "function", index = 839, formals = 0, frame = 3 },
    { name = "level27_inf_f709", kind = "function", index = 709, formals = 0, frame = 3 },
    { name = "level27_inf_f679", kind = "function", index = 679, formals = 0, frame = 3 },
    { name = "level27_inf_f647", kind = "function", index = 647, formals = 0, frame = 3 },
    { name = "level27_inf_f648", kind = "function", index = 648, formals = 0, frame = 3 },
    { name = "level27_inf_f747", kind = "function", index = 747, formals = 0, frame = 3 },
    { name = "level27_inf_f906", kind = "function", index = 906, formals = 0, frame = 3 },
    { name = "level27_inf_f904", kind = "function", index = 904, formals = 0, frame = 3 },
    { name = "level27_inf_f936", kind = "function", index = 936, formals = 0, frame = 3 },
    { name = "level27_inf_f971", kind = "function", index = 971, formals = 0, frame = 3 },
    { name = "level27_inf_f970", kind = "function", index = 970, formals = 0, frame = 3 },
    { name = "level27_inf_f1002", kind = "function", index = 1002, formals = 0, frame = 3 },
    { name = "level27_inf_f403", kind = "function", index = 403, formals = 0, frame = 3 },
    { name = "level27_inf_f338", kind = "function", index = 338, formals = 0, frame = 3 },
    { name = "level27_inf_sub_0D41", kind = "subroutine", index = 3393, formals = 3, frame = 3 },
    { name = "level27_inf_sub_0D93", kind = "subroutine", index = 3475, formals = 5, frame = 3 },
    { name = "level27_inf_sub_0DAA", kind = "subroutine", index = 3498, formals = 6, frame = 3 },
    { name = "level27_inf_sub_0DC3", kind = "subroutine", index = 3523, formals = 4, frame = 3 },
    { name = "level27_inf_sub_0DD0", kind = "subroutine", index = 3536, formals = 4, frame = 3 },
    { name = "level27_inf_sub_0DF0", kind = "subroutine", index = 3568, formals = 0, frame = 3 },
    { name = "level27_inf_sub_0E93", kind = "subroutine", index = 3731, formals = 0, frame = 3 },
    { name = "level27_inf_f377", kind = "function", index = 377, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "AUTOMAP",
    "AUTOMAP2",
    "ORB.CPS",
    "ORB",
    "ESCAPE",
    "RELEASED",
    "DAWNORB",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [1026] = 65535,
    [1027] = 65535,
    [469] = 131,
    [523] = 64,
    [361] = 64,
    [323] = 2,
    [292] = 64,
    [226] = 64,
    [230] = 64,
    [133] = 64,
    [165] = 1024,
    [233] = 64,
    [202] = 2,
    [104] = 130,
    [40] = 64,
    [72] = 2,
    [71] = 64,
    [236] = 64,
    [332] = 64,
    [301] = 131,
    [205] = 2,
    [77] = 32960,
    [45] = 64,
    [209] = 2,
    [81] = 32960,
    [276] = 64,
    [343] = 64,
    [786] = 64,
    [818] = 130,
    [850] = 64,
    [816] = 130,
    [813] = 128,
    [845] = 64,
    [654] = 2,
    [686] = 64,
    [621] = 64,
    [684] = 64,
    [619] = 64,
    [653] = 2,
    [652] = 2,
    [650] = 131,
    [683] = 131,
    [712] = 2,
    [745] = 2,
    [743] = 2,
    [775] = 2,
    [774] = 2,
    [806] = 394,
    [746] = 130,
    [714] = 2,
    [682] = 394,
    [742] = 130,
    [710] = 2,
    [678] = 394,
    [778] = 2,
    [810] = 130,
    [842] = 394,
    [841] = 2,
    [840] = 130,
    [811] = 130,
    [809] = 130,
    [807] = 130,
    [805] = 130,
    [741] = 130,
    [677] = 130,
    [711] = 130,
    [680] = 130,
    [681] = 130,
    [713] = 130,
    [776] = 130,
    [715] = 130,
    [808] = 2,
    [839] = 2,
    [709] = 2,
    [679] = 2,
    [647] = 2,
    [648] = 2,
    [747] = 2,
    [906] = 64,
    [904] = 2,
    [936] = 131,
    [971] = 64,
    [970] = 2,
    [1002] = 64,
    [403] = 64,
    [338] = 64,
    [377] = 64,
}

return M
