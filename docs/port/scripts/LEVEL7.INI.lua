-- Lands of Lore: the script LEVEL7.INI (the pack L07.PAK)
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
function M.level7_ini_main(bp, sb, ra)
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level7_ini_f0(bp, sb, ra)
    local c1
    local ctx = {}
    -- 0001
    ctx = {}
    RET = i16(olol_setPaletteBrightness(4, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(0, 1, 10, -1, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_loadDoorShapes(1, 0, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(2, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(64, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0025
        end
    -- 001F
    ctx = {}
    RET = i16(olol_loadMonsterShapes(3, 0, 0, ctx))
            goto L0037
    -- 0025
    ::L0025::
    ctx = {}
    RET = i16(olol_loadMonsterShapes(4, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(138, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0037
        end
    -- 0033
    ctx = {}
    RET = i16(olol_setNextFunc(455, ctx))
    -- 0037
    ::L0037::
    ctx = {}
    RET = i16(olol_loadMonsterShapes(5, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 45, 85, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 25, 200, 100, 100, 25, 100, 100, 100, 20, 75, i16((16) | (0)), 5, 34, 0, 0, 0, 0, 0, 30, 10, 0, 0, 203, 232, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 203, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 232, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 90, 100, 50, 75, 0, 0, 0, 0, 0, 40, 0, 0, 0, 0, 0, 100, 100, 100, 50, 100, 100, 100, 100, 5, 30, 0, 1, 23, 0, 0, 0, 0, 0, 0, 0, 35, 3, 201, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 201, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 235, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(3, 0, 110, 100, 65, 120, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 150, 100, 100, 100, 100, 100, 100, 100, 20, 35, 0, 4, 41, 0, 0, 0, 0, 0, 10, 2, 0, 0, 204, 220, 239, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 204, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 220, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(14, 239, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(64, ctx))
    if ((RET) == 0) then
            goto L0117
        end
    -- 0100
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(194, 192, 64, 0, 1, i16((RET) - (1)), 7, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(64, 0, ctx))
    -- 0117
    ::L0117::
    ctx = {}
    RET = i16(olol_loadLangFile(15, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(273, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level7_ini_f1(bp, sb, ra)
    local c1, c2, c3, c4, c5, c6, c7
    local ctx = {}
    -- 0120
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(488, 128, 128, 3, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c2 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(484, 64, 64, 1, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c3 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(484, 64, 192, 1, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c4 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(616, 192, 64, 0, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c5 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(616, 192, 192, 0, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c6 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(580, 192, 64, 3, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c7 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(580, 192, 192, 3, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 7, 229, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 7, 429, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 7, 369, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(153, 0, 0, 7, 103, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(243, 3, 0, 7, 463, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(59, 0, 0, 7, 196, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(46, 0, 0, 7, 463, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(116, 0, 0, 7, 555, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(169, 0, 0, 7, 335, 128, 255, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(275, 0, 0, 7, 268, 255, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(250, 0, 0, 7, 130, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(251, 0, 0, 7, 130, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(252, 0, 0, 7, 130, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(218, 0, 0, 7, 423, 255, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(995, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 3, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 3, -1, ctx))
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
    { name = "level7_ini_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level7_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level7_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "CAVE1",
    "CAVE1DR.SHP",
    "LEVEL7.CMZ",
    "SCAVNGR.SHP",
    "RATMAN.SHP",
    "CAVEDWLR.SHP",
    "WOKGRVL4",
    "SCAVEAT1",
    "SCAVMOV2",
    "CAVEMOV",
    "SWING6",
    "CAVEDAM",
    "RATWOK",
    "SWING",
    "RATMOV3",
    "LEVEL07",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
