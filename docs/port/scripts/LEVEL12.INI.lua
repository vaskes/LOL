-- Lands of Lore: the script LEVEL12.INI (the pack L12.PAK)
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
function M.level12_ini_main(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(0)
    local c1, c2
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    F.l2 = i16(i16((RET) - (1)))
    c1 = F.l2
    c2 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = (F.l3 or 0)
    ctx[3] = F.l2
    ctx[4] = (F.l1 or 0)
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, F.l2, a5, ctx))
    F.l1 = i16(RET)
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level12_ini_f0(bp, sb, ra)
    local c3
    local ctx = {}
    -- 0019
    ctx = {}
    RET = i16(olol_setPaletteBrightness(0, 0, ctx))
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
    RET = i16(olol_loadMonsterShapes(5, 1, 1, ctx))
    ctx = {}
    RET = i16(olol_loadLevelShapes(7, 6, ctx))
    ctx = {}
    RET = i16(olol_assignLevelDecorationShape(1, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 100, 0, 0, 0, 0, 0, 35, 0, 0, 0, 0, 0, 100, 200, 50, 100, 200, 100, 100, 100, 30, 110, i16((i16((i16((-32768) | (8192))) | (0))) | (512)), 4, 59, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 221, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 221, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 235, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 100, 100, 45, 150, 200, 200, 100, 28, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 100, 0, 25, 80, i16((i16((8192) | (16))) | (0)), 5, 1000, -1, 1, 1, 0, 0, 0, 0, 0, 0, 203, 225, 237, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 203, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 225, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 237, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(288, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level12_ini_f1(bp, sb, ra)
    local v4, v5, v6
    local ctx = {}
    -- 00D7
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(249, 128, 128, 1, 2, 0, 7, ctx))
    v4 = M.level12_ini_main(357, 128, 128, 3, 4, (bp - 7), bp, 238)
    -- 00EE
    v5 = M.level12_ini_main(356, 128, 128, 0, 4, (bp - 7), bp, 249)
    -- 00F9
    v6 = M.level12_ini_main(86, 128, 128, 2, 3, (bp - 7), bp, 259)
    -- 0103
    ctx = {}
    RET = i16(olol_createLevelItem(243, 2, 0, 12, 368, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(145, 0, 0, 12, 105, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(245, 0, 0, 12, 140, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) >= (RET)) and 1 or 0))) == 0) then
            goto L0142
        end
    -- 0135
    ctx = {}
    RET = i16(olol_createLevelItem(60, 0, 0, 12, 195, 128, 255, 8, ctx))
    -- 0142
    ::L0142::
    ctx = {}
    RET = i16(olol_setWallType(992, 3, 0, ctx))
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
    { name = "level12_ini_main", kind = "main", index = -1, formals = 5, frame = 3 },
    { name = "level12_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level12_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "URBISH",
    "LEVEL12",
    "URBDOOR.SHP",
    "LEVEL12.CMZ",
    "TREZ.SHP",
    "LARKHON.SHP",
    "URBISH.DAT",
    "URBISH.SHP",
    "TREZA1",
    "TREZD1",
    "WOKGRVL4",
    "LARKA",
    "MORIEAT2",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
