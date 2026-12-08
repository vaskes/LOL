-- Lands of Lore: the script LEVEL8.INI (the pack L08.PAK)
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
function M.level8_ini_main(bp, sb, ra)
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level8_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 0001
    ctx = {}
    RET = i16(olol_setPaletteBrightness(4, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(0, 1, 10, -1, -1, -1, ctx))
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
    RET = i16(olol_loadMonsterProperties(1, 1, 105, 100, 75, 100, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 100, 100, 10, 20, i16((i16((16384) | (8192))) | (0)), 10, 27, 0, 0, 0, 0, 0, 10, 2, 0, 0, 206, 221, 238, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 206, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 221, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 238, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 0, 100, 100, 45, 85, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 25, 200, 100, 100, 25, 100, 100, 100, 20, 75, i16((16) | (0)), 5, 34, 0, 0, 0, 0, 0, 30, 10, 0, 0, 203, 232, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 203, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 232, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 235, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level8_ini_f1(bp, sb, ra)
    local c1, c2, c3, c4, c5, c6
    local ctx = {}
    -- 00AB
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(364, 128, 128, 0, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c2 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(400, 128, 128, 2, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c3 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(211, 128, 128, 2, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c4 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(304, 128, 128, 2, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c5 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(408, 128, 128, 0, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c6 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(379, 128, 128, 0, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(44, 0, 0, 8, 365, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(29, 0, 0, 8, 376, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(116, 0, 0, 8, 154, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(243, 3, 0, 8, 271, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(103, 0, 0, 8, 349, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(211, 0, 0, 8, 117, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(211, 0, 0, 8, 469, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(171, 0, 0, 8, 304, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(171, 0, 0, 8, 120, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 3, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 3, -1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(275, ctx))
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
    { name = "level8_ini_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level8_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level8_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "CAVE1",
    "LEVEL08",
    "CAVE1DR.SHP",
    "LEVEL8.CMZ",
    "SCAVNGR.SHP",
    "FLSPIDER.SHP",
    "FLYSPD2M",
    "FLYSPD2A",
    "FLYSPD1D",
    "WOKGRVL4",
    "SCAVEAT1",
    "SCAVMOV2",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
