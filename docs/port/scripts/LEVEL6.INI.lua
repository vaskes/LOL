-- Lands of Lore: the script LEVEL6.INI (the pack L06.PAK)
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
function M.level6_ini_main(bp, sb, ra)
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level6_ini_f0(bp, sb, ra)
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
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 65, 125, 0, 0, 0, 0, 0, 10, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 100, 100, 12, 40, 0, 2, 44, 0, 0, 0, 0, 0, 5, 4, 0, 0, 202, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 202, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 235, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(3, 1, 110, 100, 65, 120, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 150, 100, 100, 100, 100, 100, 100, 100, 20, 35, 0, 4, 41, 0, 0, 0, 0, 0, 10, 2, 0, 0, 204, 220, 239, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 204, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 220, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 239, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(272, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level6_ini_f1(bp, sb, ra)
    local c1, c10, c11, c12, c13, c14, c15, c16, c17, c2, c3, c4, c5, c6, c7, c8, c9
    local ctx = {}
    -- 00A7
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(229, 64, 64, 0, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c2 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 3
    ctx[2] = 0
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(229, 192, 64, 0, 1, i16((RET) - (1)), 3, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(243, 5, 0, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_makeItem(108, 0, 0, ctx))
    c4 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c5 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(198, 192, 192, 3, 1, i16((RET) - (1)), 3, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(153, 0, 0, ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c7 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 2
    ctx[2] = 0
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(198, 192, 64, 3, 1, i16((RET) - (1)), 3, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(145, 0, 0, ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_makeItem(243, 4, 0, ctx))
    c9 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c10 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(235, 128, 128, 0, 3, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c11 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(267, 128, 128, 0, 3, i16((RET) - (1)), 3, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(222, 0, 0, ctx))
    c12 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c13 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(233, 128, 128, 1, 3, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c14 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(425, 128, 128, 0, 3, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c15 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(427, 128, 128, 3, 3, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c16 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(426, 128, 128, 0, 3, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(358, 128, 128, 2, 3, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(247, 0, 0, 6, 167, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(245, 0, 0, 6, 168, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 6, 168, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(218, 0, 0, 6, 168, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 6, 296, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(218, 0, 0, 6, 296, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(218, 0, 0, 6, 296, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(251, ctx))
    if (((((RET) == 0) and 1 or 0)) == 0) then
            goto L0234
        end
    -- 0227
    ctx = {}
    RET = i16(olol_createLevelItem(249, 0, 0, 6, 483, 128, 0, 0, ctx))
    -- 0234
    ::L0234::
    ctx = {}
    RET = i16(olol_setNextFunc(449, ctx))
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
    { name = "level6_ini_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level6_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level6_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "CAVE1",
    "LEVEL06",
    "CAVE1DR.SHP",
    "LEVEL6.CMZ",
    "BANDIT.SHP",
    "RATMAN.SHP",
    "WOKGRVL5",
    "SWING6",
    "YELL1",
    "RATWOK",
    "SWING",
    "RATMOV3",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
