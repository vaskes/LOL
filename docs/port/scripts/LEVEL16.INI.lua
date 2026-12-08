-- Lands of Lore: the script LEVEL16.INI (the pack L16.PAK)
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
function M.level16_ini_main(a1, a2, a3, a4, a5, bp, sb, ra)
    local c1
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c1 = i16((4) + (RET))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, i16((4) + (RET)), a5, ctx))
    return RET
end

-- the subroutine at 0012
function M.level16_ini_sub_0012(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(18)
    local c2, c3
    local ctx = {}
    -- 0012
    ctx = {}
    ctx[1] = 0
    ctx[2] = (F.l1 or 0)
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, 5, a5, ctx))
    F.l1 = i16(RET)
    c2 = F.l1
    ctx = {}
    RET = i16(olol_makeItem(273, 0, 0, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(c2, RET, ctx))
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level16_ini_f0(bp, sb, ra)
    local c4
    local ctx = {}
    -- 002C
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
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 80, 0, 0, 0, 0, 0, 40, 0, 0, 0, 0, 0, 0, 0, 100, 150, 0, 0, 100, 0, 50, 145, i16((i16((i16((-16384) | (8192))) | (16))) | (0)), 0, 71, -1, 1, i16((99) | (-32768)), 0, 0, 0, 0, 0, 0, 232, 205, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 205, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 232, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 100, 100, 50, 100, 0, 0, 0, 0, 0, 35, 0, 0, 0, 0, 0, 100, 200, 50, 100, 200, 100, 100, 100, 30, 110, i16((i16((i16((-32768) | (8192))) | (0))) | (512)), 4, 59, 0, 0, 0, 0, 0, 0, 0, 0, 0, 221, -1, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 221, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 235, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(174, 1, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(207, 1, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(238, 1, ctx))
    ctx = {}
    RET = i16(olol_setDoorState(141, 1, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(273, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level16_ini_f1(bp, sb, ra)
    local v5, v6, v7, v8
    local ctx = {}
    -- 0102
    v5 = M.level16_ini_main(72, 128, 128, 3, 3, (bp - 7), bp, 267)
    -- 010B
    v6 = M.level16_ini_main(110, 128, 128, 0, 3, (bp - 7), bp, 277)
    -- 0115
    v7 = M.level16_ini_sub_0012(226, 128, 128, 0, 3, (bp - 7), bp, 288)
    -- 0120
    v8 = M.level16_ini_sub_0012(271, 128, 128, 2, 3, (bp - 7), bp, 299)
    -- 012B
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 16, 611, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 16, 611, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 16, 611, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(262, 4, 0, 16, 611, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(176, 0, 0, 16, 611, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(33, 0, 0, 16, 611, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(149, 0, 0, 16, 611, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(130, 0, 0, 16, 611, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(140, 0, 0, 16, 611, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(134, 0, 0, 16, 611, 64, 192, 0, ctx))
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
    { name = "level16_ini_main", kind = "main", index = -1, formals = 5, frame = 3 },
    { name = "level16_ini_sub_0012", kind = "subroutine", index = 18, formals = 5, frame = 3 },
    { name = "level16_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level16_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "MINE1",
    "LEVEL16",
    "MINEDOOR.SHP",
    "LEVEL16.CMZ",
    "ROCKLING.SHP",
    "TREZ.SHP",
    "MINE1.DAT",
    "MINE1.SHP",
    "ROKMOV1",
    "ROKEAT1",
    "ROKD1",
    "TREZA1",
    "TREZD1",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
