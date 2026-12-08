-- Lands of Lore: the script LEVEL24.INI (the pack L24.PAK)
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
function M.level24_ini_main(bp, sb, ra)
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level24_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 0001
    ctx = {}
    RET = i16(olol_setPaletteBrightness(0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(1, 1, 12, -1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLangFile(2, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(4, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(5, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(3, 1, 150, 100, 75, 100, 150, 100, 150, 0, 0, 80, 0, 0, 0, 0, 0, 90, 90, 90, 90, 90, 90, 90, 90, 85, 250, i16((i16((i16((16384) | (128))) | (16))) | (2)), 15, 200, -1, 1, 1, 0, 0, 10, 6, 0, 0, 203, 232, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 203, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 232, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 160, 100, 50, 100, 0, 0, 0, 50, 0, 0, 0, 0, 0, 0, 0, 100, 100, 0, 100, 100, 100, 100, 100, 40, 200, i16((16) | (0)), 5, 80, -1, 1, i16((44) | (-32768)), 0, 0, 0, 0, 0, 0, 202, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 202, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 235, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 0, 110, 100, 55, 105, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, 100, 85, 100, 100, 100, 100, 100, 100, 20, 50, i16((i16((16) | (0))) | (128)), 5, 34, -1, 1, i16((44) | (-32768)), 0, 0, 0, 0, 0, 0, 202, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 202, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(329, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level24_ini_f1(bp, sb, ra)
    local c1, c2, c3, c4, c5, c6
    local ctx = {}
    -- 00F9
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(210, 64, 192, 0, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c2 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(210, 192, 192, 0, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c3 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(338, 192, 64, 2, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c4 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(338, 64, 64, 2, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c5 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(340, 64, 192, 2, 2, i16((RET) - (1)), 3, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(264, 0, 0, ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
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
    { name = "level24_ini_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level24_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level24_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "ALTPAL1.PAL",
    "FOREST1",
    "LEVEL24",
    "LEVEL24.CMZ",
    "GRTORC.SHP",
    "LIZARD.SHP",
    "WOKGRVL4",
    "SCAVEAT1",
    "SCAVMOV2",
    "WOKGRVL1",
    "SWING6",
    "ORC",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
