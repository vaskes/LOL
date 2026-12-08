-- Lands of Lore: the script LEVEL13.INI (the pack L13.PAK)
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
function M.level13_ini_main(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(0)
    local c1, c2
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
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

-- the subroutine at 0018
function M.level13_ini_sub_0018(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(24)
    local c1, c2
    local ctx = {}
    -- 0018
    ctx = {}
    RET = i16(olol_rollDice(1, 7, ctx))
    F.l2 = i16(i16((RET) - (1)))
    c1 = F.l2
    c2 = F.l2
    ctx = {}
    ctx[1] = 0
    ctx[2] = (F.l3 or 0)
    ctx[3] = F.l2
    ctx[4] = (F.l1 or 0)
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, F.l2, a5, ctx))
    F.l1 = i16(RET)
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level13_ini_f0(bp, sb, ra)
    local c3
    local ctx = {}
    -- 0031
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
    c3 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 90, 100, 60, 100, 0, 0, 0, 0, 5, 10, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 100, 100, 15, 30, i16((16) | (0)), 10, 25, -1, 1, i16((5) | (-32768)), 0, 0, 30, 2, 0, 0, 204, 220, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 204, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 220, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 78, 100, 50, 100, 0, 0, 0, 0, 0, 32, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 25, 100, 30, 90, 0, 4, 41, 0, 0, 0, 0, 0, 15, 3, 0, 0, 212, 232, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 212, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 232, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(288, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level13_ini_f1(bp, sb, ra)
    local v10, v11, v12, v4, v5, v6, v7, v8, v9
    local ctx = {}
    -- 00E6
    v4 = M.level13_ini_sub_0018(147, 64, 64, 2, 4, (bp - 7), bp, 238)
    -- 00EE
    v5 = M.level13_ini_sub_0018(107, 64, 64, 1, 4, (bp - 7), bp, 246)
    -- 00F6
    v6 = M.level13_ini_sub_0018(485, 64, 64, 1, 3, (bp - 7), bp, 255)
    -- 00FF
    v7 = M.level13_ini_sub_0018(456, 64, 64, 0, 3, (bp - 7), bp, 264)
    -- 0108
    v8 = M.level13_ini_sub_0018(493, 64, 64, 1, 3, (bp - 7), bp, 273)
    -- 0111
    v9 = M.level13_ini_main(497, 64, 64, 1, 4, (bp - 7), bp, 282)
    -- 011A
    v10 = M.level13_ini_main(497, 192, 64, 1, 4, (bp - 7), bp, 292)
    -- 0124
    v11 = M.level13_ini_main(497, 64, 192, 1, 4, (bp - 7), bp, 302)
    -- 012E
    v12 = M.level13_ini_main(497, 192, 192, 1, 4, (bp - 7), bp, 313)
    -- 0139
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 13, 293, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(92, 0, 0, 13, 369, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(250, 0, 0, 13, 246, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(174, 0, 0, 13, 246, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(274, 0, 0, 13, 246, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(105, 0, 0, 13, 369, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(256, 0, 0, 13, 162, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(174, 0, 0, 13, 378, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(175, 0, 0, 13, 379, 255, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_setWallType(0, 1, 0, ctx))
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
    { name = "level13_ini_main", kind = "main", index = -1, formals = 5, frame = 3 },
    { name = "level13_ini_sub_0018", kind = "subroutine", index = 24, formals = 5, frame = 3 },
    { name = "level13_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level13_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "MINE1",
    "LEVEL13",
    "MINEDOOR.SHP",
    "LEVEL13.CMZ",
    "GIMLET.SHP",
    "IRONGRZR.SHP",
    "MINE1.DAT",
    "MINE1.SHP",
    "GIMLETM2",
    "STAB",
    "GIMLETD2",
    "GRAZERM",
    "GRAZERA",
    "GRAZERD",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
