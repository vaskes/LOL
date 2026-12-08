-- Lands of Lore: the script LEVEL28.INI (the pack L28.PAK)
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
function M.level28_ini_main(bp, sb, ra)
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level28_ini_f0(bp, sb, ra)
    local c1
    local ctx = {}
    -- 0001
    ctx = {}
    RET = i16(olol_setPaletteBrightness(0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(0, 1, 12, -1, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_loadLangFile(1, ctx))
    ctx = {}
    RET = i16(olol_loadDoorShapes(2, 0, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(4, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(5, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelShapes(7, 6, ctx))
    ctx = {}
    RET = i16(olol_assignLevelDecorationShape(38, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 175, 100, 80, 125, 0, 0, 0, 0, 80, 0, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 100, 100, 40, 100, 0, 5, 183, 0, 0, 0, 0, 0, 30, 8, 0, 0, 204, 224, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 204, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 224, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 235, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 185, 100, 80, 200, 0, 0, 0, 25, 20, 0, 0, 0, 0, 0, 0, 100, 100, 100, 100, 80, 100, 100, 100, 40, 105, 0, 4, 535, 0, 0, 0, 0, 0, 10, 3, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 216, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 231, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 240, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(11, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(306, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level28_ini_f1(bp, sb, ra)
    local ctx = {}
    -- 00BB
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(902, 128, 128, 2, 2, 0, 3, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(974, 128, 128, 0, 1, 0, 3, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(248, 128, 128, 1, 2, 0, 3, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(245, 128, 128, 0, 2, 0, 3, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(235, 128, 128, 0, 2, 0, 3, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(590, 128, 128, 0, 1, 0, 3, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(654, 128, 128, 0, 2, 0, 3, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(529, 128, 128, 2, 2, 0, 3, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(593, 128, 128, 0, 1, 0, 3, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(127, 0, 0, 28, 1014, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(23, 0, 0, 28, 828, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(208, 0, 0, 28, 107, 255, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(203, 0, 0, 28, 642, 128, 255, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(206, 0, 0, 28, 650, 255, 128, 8, ctx))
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
    { name = "level28_ini_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level28_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level28_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "CIMMERIA",
    "LEVEL28",
    "CIMDOOR.SHP",
    "LEVEL28.CMZ",
    "MANTHA.SHP",
    "DETHDISK.SHP",
    "CIMMERIA.DAT",
    "CIMMERIA.SHP",
    "MANTHAM",
    "CHULLA",
    "MANTHAD",
    "DETHDSKM",
    "WORMMOV",
    "DETHDSKD",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
