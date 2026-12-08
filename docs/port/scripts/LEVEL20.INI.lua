-- Lands of Lore: the script LEVEL20.INI (the pack L20.PAK)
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
function M.level20_ini_main(bp, sb, ra)
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level20_ini_f0(bp, sb, ra)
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
    RET = i16(olol_loadDoorShapes(2, 0, 0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(4, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(5, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelShapes(7, 6, ctx))
    ctx = {}
    RET = i16(olol_assignLevelDecorationShape(35, ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 86, 100, 55, 100, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 0, 100, 100, 100, 200, 100, 100, 100, 100, 15, 40, i16((16) | (0)), 0, 60, -1, 1, i16((9) | (-32768)), 0, 0, 0, 0, 0, 0, 206, 229, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 206, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 229, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 125, 100, 50, 100, 25, 50, 100, 0, 0, 80, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 100, 100, 35, 450, 0, 5, 450, 0, 0, 0, 0, 0, 0, 0, 0, 0, 203, 217, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 203, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 217, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(291, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level20_ini_f1(bp, sb, ra)
    local F = M.frame(185)
    local c1, c2, c3, c4, c5, c6, c7
    local ctx = {}
    -- 00B9
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = (F.l2 or 0)
    ctx[4] = (F.l1 or 0)
    RET = i16(olol_initMonster(105, 128, 128, 0, 2, 1, 2, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_makeItem(64, 0, 0, ctx))
    F.l2 = i16(RET)
    c3 = F.l2
    c4 = F.l2
    ctx = {}
    RET = i16(olol_giveItemToMonster(c2, F.l2, ctx))
    ctx = {}
    RET = i16(olol_makeItem(172, 0, 0, ctx))
    F.l2 = i16(RET)
    c1 = F.l2
    c5 = F.l2
    ctx = {}
    RET = i16(olol_giveItemToMonster(c2, F.l2, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) > (RET)) and 1 or 0))) == 0) then
            goto L00F6
        end
    -- 00EA
    ctx = {}
    RET = i16(olol_makeItem(165, 0, 0, ctx))
    F.l2 = i16(RET)
    c6 = F.l2
    c7 = F.l2
    ctx = {}
    RET = i16(olol_giveItemToMonster(c2, F.l2, ctx))
    -- 00F6
    ::L00F6::
    ctx = {}
    RET = i16(olol_createLevelItem(195, 0, 0, 20, 335, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(97, 0, 0, 20, 209, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(147, 0, 0, 20, 77, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(196, 0, 0, 20, 398, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(197, 0, 0, 20, 300, 128, 255, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(197, 0, 0, 20, 321, 128, 255, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(236, 0, 0, 20, 450, 0, 128, 8, ctx))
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
    { name = "level20_ini_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level20_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level20_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "TOWER1",
    "LEVEL20",
    "TOW1DOOR.SHP",
    "LEVEL20.CMZ",
    "STARK.SHP",
    "MINOTAUR.SHP",
    "TOWER1.DAT",
    "TOWER1.SHP",
    "FLUTTER3",
    "STARKA2",
    "STARKD1",
    "ORCLDR1",
    "SWING1",
    "MINOTD",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
