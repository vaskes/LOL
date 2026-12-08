-- Lands of Lore: the script LEVEL26.INI (the pack L26.PAK)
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
function M.level26_ini_main(a1, a2, a3, a4, a5, a6, a7, a8, bp, sb, ra)
    local c1, c2
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((a8) < (RET)) and 1 or 0))) == 0) then
            goto L000C
        end
    -- 000A
    a7 = i16(0)
    -- 000C
    ::L000C::
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, a5, i16((RET) - (1)), a6, ctx))
    R[7] = i16(RET)
    if ((a7) == 0) then
            goto L002B
        end
    -- 0022
    ctx = {}
    RET = i16(olol_makeItem(a7, 0, 0, ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    -- 002B
    ::L002B::
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level26_ini_f0(bp, sb, ra)
    local c3
    local ctx = {}
    -- 002D
    ctx = {}
    RET = i16(olol_setPaletteBrightness(0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(0, 1, 12, -1, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_loadLangFile(1, ctx))
    ctx = {}
    RET = i16(olol_loadDoorShapes(2, 0, 1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(3, ctx))
    ctx = {}
    RET = i16(olol_loadLevelShapes(5, 4, ctx))
    ctx = {}
    RET = i16(olol_assignLevelDecorationShape(2, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(583, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L00DE
        end
    -- 005A
    ctx = {}
    RET = i16(olol_loadMonsterShapes(6, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 124, 100, 75, 150, 150, 100, 150, 0, 0, 16, 0, 0, 0, 0, 0, 100, 100, 100, 0, 100, 0, 100, 100, 12, 125, i16((16) | (0)), 1, 220, -1, 2, i16((9) | (-32768)), 1, 0, 15, 3, 0, 0, -1, 217, 233, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(7, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 124, 100, 75, 150, 150, 100, 150, 64, 0, 0, 0, 0, 0, 0, 0, 100, 100, 100, 50, 50, 50, 50, 50, 35, 180, i16((16) | (0)), 3, 264, -1, 2, i16((10) | (-32768)), i16((12) | (-32768)), 0, 15, 3, 0, 0, 210, 230, 237, ctx))
    ctx = {}
    RET = i16(olol_setWallType(834, -1, 37, ctx))
            goto L0161
    -- 00DE
    ::L00DE::
    ctx = {}
    RET = i16(olol_loadMonsterShapes(7, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 124, 100, 75, 150, 150, 100, 150, 64, 0, 0, 0, 0, 0, 0, 0, 100, 100, 100, 50, 50, 50, 50, 50, 35, 180, i16((16) | (0)), 3, 264, -1, 2, i16((10) | (-32768)), i16((12) | (-32768)), 0, 15, 3, 0, 0, 210, 230, 237, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(6, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 124, 100, 75, 150, 150, 100, 150, 0, 0, 16, 0, 0, 0, 0, 0, 100, 100, 100, 0, 100, 0, 100, 100, 12, 125, i16((16) | (0)), 1, 220, -1, 2, i16((9) | (-32768)), 1, 0, 15, 3, 0, 0, -1, 217, 233, ctx))
    ctx = {}
    RET = i16(olol_setWallType(414, -1, 37, ctx))
    -- 0161
    ::L0161::
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 217, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 233, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 210, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 230, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 237, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(306, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level26_ini_f1(bp, sb, ra)
    local c1, c10, c11, c12, c13, c14, c4, c5, c6, c7, c8, c9, v15, v16, v17, v18
    local ctx = {}
    -- 0180
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(122, 192, 64, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c4 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(122, 64, 192, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c5 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(346, 192, 64, 0, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c6 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(346, 64, 192, 0, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c7 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(371, 192, 64, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c8 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(371, 192, 192, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c9 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(823, 192, 64, 0, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c10 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(823, 192, 192, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c11 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(815, 192, 64, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c12 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(815, 64, 192, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c13 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(868, 192, 64, 1, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c14 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(868, 64, 192, 1, 1, i16((RET) - (1)), 3, ctx))
    v15 = M.level26_ini_main(630, 64, 192, 1, 1, 3, 178, 25, (bp - 10), bp, 625)
    -- 0271
    v16 = M.level26_ini_main(630, 192, 64, 1, 1, 3, 178, 25, (bp - 10), bp, 639)
    -- 027F
    v17 = M.level26_ini_main(726, 64, 192, 0, 1, 3, 171, 25, (bp - 10), bp, 653)
    -- 028D
    v18 = M.level26_ini_main(726, 192, 64, 0, 1, 3, 171, 25, (bp - 10), bp, 667)
    -- 029B
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(899, 192, 64, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c4 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(899, 64, 192, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c5 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(478, 192, 64, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c6 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(478, 192, 192, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c7 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(53, 192, 64, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c8 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(53, 192, 192, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c9 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(87, 192, 64, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c10 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(87, 192, 192, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(179, 0, 0, 26, 270, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(183, 0, 0, 26, 779, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(262, 4, 0, 26, 814, 0, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(199, 0, 0, 26, 75, 255, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(269, 3, 0, 26, 712, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(272, 0, 0, 26, 380, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(215, 0, 0, 26, 380, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(250, 0, 0, 26, 380, 64, 64, 0, ctx))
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
    { name = "level26_ini_main", kind = "main", index = -1, formals = 8, frame = 3 },
    { name = "level26_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level26_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "RUIN",
    "LEVEL26",
    "RUINDOOR.SHP",
    "LEVEL26.CMZ",
    "RUIN.DAT",
    "RUIN.SHP",
    "KNOWLES.SHP",
    "XEOB.SHP",
    "SWING6",
    "EXPLODE",
    "GOOEY3",
    "SWING1",
    "WETWHAP",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
