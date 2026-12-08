-- Lands of Lore: the script LEVEL5.INI (the pack L05.PAK)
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
function M.level5_ini_main(bp, sb, ra)
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level5_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 0001
    ctx = {}
    RET = i16(olol_setPaletteBrightness(4, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(0, 1, 12, -1, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_loadLangFile(1, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(2, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(3, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelShapes(5, 4, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 55, 100, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 100, 100, 5, 20, 0, 1, 26, 0, 0, 0, 0, 0, 0, 0, 0, 0, 202, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 202, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(268, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level5_ini_f1(bp, sb, ra)
    local c1
    local ctx = {}
    -- 0061
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 5, 195, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 5, 102, 128, 128, 0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((31) > (RET)) and 1 or 0))) == 0) then
            goto L008F
        end
    -- 0083
    ctx = {}
    RET = i16(olol_createLevelItem(243, 2, 0, 5, 193, 64, 64, 0, ctx))
    -- 008F
    ::L008F::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((31) > (RET)) and 1 or 0))) == 0) then
            goto L00A6
        end
    -- 0099
    ctx = {}
    RET = i16(olol_createLevelItem(243, 2, 0, 5, 136, 128, 64, 0, ctx))
    -- 00A6
    ::L00A6::
    ctx = {}
    RET = i16(olol_createLevelItem(43, 0, 0, 5, 131, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(137, 0, 0, 5, 131, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(247, 0, 0, 5, 39, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(247, 0, 0, 5, 135, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(2, 3, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_createLevelItem(243, RET, 0, 5, 39, 128, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(167, 0, 0, 5, 165, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(251, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0107
        end
    -- 00FC
    ctx = {}
    RET = i16(olol_createLevelItem(249, 0, 0, 5, 97, 64, 64, 0, ctx))
    -- 0107
    ::L0107::
    ctx = {}
    RET = i16(olol_setWallType(992, 3, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 1, 0, ctx))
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
    { name = "level5_ini_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level5_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level5_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "CAVE1",
    "LEVEL05",
    "LEVEL5.CMZ",
    "THUG.SHP",
    "CAVE1.DAT",
    "CAVE1.SHP",
    "WOKGRVL5",
    "SWING6",
    "MALEOOF2",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
