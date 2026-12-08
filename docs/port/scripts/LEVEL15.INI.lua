-- Lands of Lore: the script LEVEL15.INI (the pack L15.PAK)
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
function M.level15_ini_main(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(0)
    local c1, c2
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, i16((6) - (1)), ctx))
    F.l1 = i16(i16((RET) - (1)))
    c1 = F.l1
    c2 = F.l1
    ctx = {}
    ctx[1] = 0
    ctx[2] = (F.l3 or 0)
    ctx[3] = (F.l2 or 0)
    ctx[4] = F.l1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, F.l1, a5, ctx))
    F.l2 = i16(RET)
    return RET
end

-- the subroutine at 001A
function M.level15_ini_sub_001A(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(26)
    local c3
    local ctx = {}
    -- 001A
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c3 = F.l1
    ctx = {}
    ctx[1] = 0
    ctx[2] = (F.l3 or 0)
    ctx[3] = (F.l2 or 0)
    ctx[4] = F.l1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, 0, a5, ctx))
    F.l2 = i16(RET)
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level15_ini_f0(bp, sb, ra)
    local c4
    local ctx = {}
    -- 0033
    ctx = {}
    RET = i16(olol_setPaletteBrightness(4, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(0, 1, 12, -1, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_loadLangFile(1, ctx))
    ctx = {}
    RET = i16(olol_loadDoorShapes(2, 0, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(4, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(5, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelShapes(7, 6, ctx))
    ctx = {}
    RET = i16(olol_assignLevelDecorationShape(1, ctx))
    c4 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 80, 0, 0, 0, 0, 0, 40, 0, 0, 0, 0, 0, 0, 0, 100, 250, 0, 0, 100, 0, 40, 95, i16((i16((i16((-16384) | (8192))) | (16))) | (0)), 0, 41, -1, 1, i16((99) | (-32768)), 0, 0, 0, 0, 0, 0, 232, 205, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 232, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 205, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 100, 100, 70, 100, 0, 0, 0, 16, 0, 10, 0, 0, 0, 0, 0, 50, 50, 50, 100, 100, 100, 100, 100, 30, 55, 0, 10, 31, 0, 0, 0, 0, 0, 0, 0, 0, 0, 224, 206, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 224, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 206, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 235, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(52, 1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(272, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level15_ini_f1(bp, sb, ra)
    local v10, v11, v12, v13, v14, v15, v5, v6, v7, v8, v9
    local ctx = {}
    -- 00F3
    v5 = M.level15_ini_sub_001A(389, 64, 64, 0, 4, (bp - 7), bp, 251)
    -- 00FB
    v6 = M.level15_ini_sub_001A(389, 192, 192, 0, 4, (bp - 7), bp, 262)
    -- 0106
    v7 = M.level15_ini_sub_001A(389, 192, 64, 0, 4, (bp - 7), bp, 272)
    -- 0110
    v8 = M.level15_ini_sub_001A(389, 64, 192, 0, 4, (bp - 7), bp, 282)
    -- 011A
    v9 = M.level15_ini_main(100, 128, 128, 2, 3, (bp - 7), bp, 292)
    -- 0124
    v10 = M.level15_ini_main(214, 128, 128, 2, 3, (bp - 7), bp, 303)
    -- 012F
    v11 = M.level15_ini_main(365, 128, 128, 0, 3, (bp - 7), bp, 314)
    -- 013A
    v12 = M.level15_ini_main(302, 128, 128, 2, 3, (bp - 7), bp, 325)
    -- 0145
    v13 = M.level15_ini_main(391, 128, 128, 1, 3, (bp - 7), bp, 336)
    -- 0150
    v14 = M.level15_ini_main(330, 128, 128, 2, 3, (bp - 7), bp, 347)
    -- 015B
    v15 = M.level15_ini_main(395, 128, 128, 3, 3, (bp - 7), bp, 358)
    -- 0166
    ctx = {}
    RET = i16(olol_createLevelItem(173, 0, 0, 15, 55, 0, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(257, 0, 0, 15, 156, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(209, 0, 0, 15, 229, 128, 255, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 15, 168, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 15, 50, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(28, 0, 0, 15, 35, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(250, 0, 0, 15, 35, 64, 64, 0, ctx))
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
    { name = "level15_ini_main", kind = "main", index = -1, formals = 5, frame = 3 },
    { name = "level15_ini_sub_001A", kind = "subroutine", index = 26, formals = 5, frame = 3 },
    { name = "level15_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level15_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "MINE1",
    "LEVEL15",
    "MINEDOOR.SHP",
    "LEVEL15.CMZ",
    "ROCKLING.SHP",
    "AVIANWRM.SHP",
    "MINE1.DAT",
    "MINE1.SHP",
    "ROKEAT1",
    "ROKMOV1",
    "ROKD1",
    "WORMEAT2",
    "WORMMOV",
    "MILLD",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
