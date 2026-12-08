-- Lands of Lore: the script LEVEL29.INI (the pack L29.PAK)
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
function M.level29_ini_main(bp, sb, ra)
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level29_ini_f0(bp, sb, ra)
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
    RET = i16(olol_loadLevelShapes(5, 4, ctx))
    ctx = {}
    RET = i16(olol_assignLevelDecorationShape(38, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(576, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L007A
        end
    -- 002E
    ctx = {}
    RET = i16(olol_loadMonsterShapes(6, 0, 3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 150, 100, 75, 200, 150, 100, 150, 0, 0, 25, 0, 0, 0, 0, 0, 90, 90, 90, 90, 90, 90, 90, 90, 50, 250, i16((16) | (0)), 7, 200, -1, 1, 1, 0, 0, 0, 0, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 216, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 231, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 240, ctx))
            goto L029D
    -- 007A
    ::L007A::
    ctx = {}
    RET = i16(olol_testGameFlag(573, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L010F
        end
    -- 0083
    ctx = {}
    RET = i16(olol_loadMonsterShapes(10, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(6, 1, 3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 100, 200, 200, 175, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 30000, i16((16384) | (0)), 1, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 150, 100, 75, 100, 150, 100, 150, 0, 0, 80, 0, 0, 0, 0, 0, 90, 90, 90, 90, 90, 90, 90, 90, 85, 250, i16((i16((i16((16384) | (128))) | (16))) | (2)), 15, 200, -1, 1, 1, 0, 0, 10, 6, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 216, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 231, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 240, ctx))
    -- 010F
    ::L010F::
    ctx = {}
    RET = i16(olol_testGameFlag(574, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L01A7
        end
    -- 0118
    ctx = {}
    RET = i16(olol_loadMonsterShapes(11, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(12, 1, 3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 100, 200, 200, 175, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 30000, i16((16384) | (0)), 1, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 200, 100, 85, 75, 150, 100, 150, 0, 120, 0, 0, 0, 0, 0, 0, 100, 100, 100, 50, 50, 50, 50, 50, 45, 350, i16((i16((i16((16384) | (128))) | (16))) | (2)), 10, 500, -1, 2, i16((12) | (-32768)), 4, 0, 25, 3, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 216, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(14, 231, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(15, 240, ctx))
    -- 01A7
    ::L01A7::
    ctx = {}
    RET = i16(olol_testGameFlag(575, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0240
        end
    -- 01B0
    ctx = {}
    RET = i16(olol_loadMonsterShapes(16, 0, 2, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(17, 1, 3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 100, 200, 200, 175, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 50, 30000, i16((16384) | (0)), 1, 1000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 75, 100, 90, 50, 150, 150, 150, 50, 0, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 9999, i16((i16((i16((128) | (8192))) | (16))) | (2)), 5, 1000, -1, 2, 1, i16((9) | (-32768)), 0, 0, 0, 0, 0, 216, 231, 240, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(18, 216, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(19, 231, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(20, 240, ctx))
    -- 0240
    ::L0240::
    ctx = {}
    RET = i16(olol_testGameFlag(589, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L029D
        end
    -- 0249
    ctx = {}
    RET = i16(olol_loadMonsterShapes(21, 1, 3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 100, 100, 50, 200, 200, 200, 175, 0, 5, 0, 0, 0, 0, 0, 0, 50, 25, 25, 25, 10, 10, 10, 50, 100, 600, i16((i16((i16((128) | (16384))) | (16))) | (0)), 1, 1000, -1, 3, 1, i16((12) | (-32768)), 4, 0, 0, 0, 0, 216, 217, 240, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(22, 217, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(23, 216, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(24, 240, ctx))
    -- 029D
    ::L029D::
    ctx = {}
    RET = i16(olol_setGlobalVar(11, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(306, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level29_ini_f1(bp, sb, ra)
    local ctx = {}
    -- 02A8
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(2, 128, 128, 2, 1, 0, 7, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(247, 128, 128, 3, 1, 0, 2, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(257, 128, 128, 1, 1, 0, 2, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(78, 128, 128, 0, 1, 0, 2, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(123, 128, 128, 2, 1, 0, 2, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(94, 128, 128, 2, 1, 0, 2, ctx))
    ctx = {}
    ctx[1] = 0
    ctx[2] = 0
    ctx[3] = 0
    ctx[4] = sb
    RET = i16(olol_initMonster(4, 128, 128, 2, 1, 0, 7, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(202, 0, 0, 29, 211, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(205, 0, 0, 29, 200, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(22, 0, 0, 29, 1021, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(179, 0, 0, 29, 915, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(204, 0, 0, 29, 995, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(474, 1, ctx))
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
    { name = "level29_ini_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level29_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level29_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "CIMMERIA",
    "LEVEL29",
    "CIMDOOR.SHP",
    "LEVEL29.CMZ",
    "CIMMERIA.DAT",
    "CIMMERIA.SHP",
    "TOAD.SHP",
    "GRAZERM",
    "LARKA",
    "SCAVMOV2",
    "SCO_TOAD.SHP",
    "TOADSERP.SHP",
    "VIPER.SHP",
    "LIZLISP",
    "CHULLM",
    "LIZBITE",
    "SERP_EXE.SHP",
    "EXECTNR.SHP",
    "MINOTD",
    "LION1",
    "GRAZERD",
    "HAG.SHP",
    "SWING",
    "ORCLDR1",
    "BLUDCURL",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
