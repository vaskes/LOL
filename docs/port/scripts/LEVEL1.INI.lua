-- Lands of Lore: the script LEVEL1.INI (the pack L01.PAK)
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
function M.level1_ini_main(a1, a2, a3, a4, a5, a6, a7, a8, bp, sb, ra)
    local F = M.frame(0)
    local c1, c2, c3
    local ctx = {}
    -- 0000
    ctx = {}
    ctx[1] = a8
    ctx[2] = 0
    ctx[3] = (F.l2 or 0)
    ctx[4] = (F.l1 or 0)
    RET = i16(olol_initMonster(a1, a2, a3, a4, a5, a6, a7, ctx))
    F.l1 = i16(RET)
    c1 = F.l1
    ctx = {}
    RET = i16(olol_makeItem(75, 0, 0, ctx))
    F.l2 = i16(RET)
    c2 = F.l2
    c3 = F.l2
    ctx = {}
    RET = i16(olol_giveItemToMonster(c1, F.l2, ctx))
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level1_ini_f0(bp, sb, ra)
    local c4
    local ctx = {}
    -- 001C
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
    RET = i16(olol_loadLevelShapes(6, 5, ctx))
    ctx = {}
    RET = i16(olol_assignLevelDecorationShape(1, ctx))
    c4 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 200, 100, 100, 200, 0, 0, 0, 90, 0, 0, 0, 0, 0, 0, 0, 50, 50, 50, 50, 50, 50, 50, 50, 10, 200, i16((i16((0) | (128))) | (256)), 10, 768, 0, 0, 0, 0, 0, 10, 4, 0, 0, 200, 217, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 200, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 217, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 235, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(39, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L009A
        end
    -- 0095
    ctx = {}
    RET = i16(olol_loadSoundFile(250, ctx))
            goto L009E
    -- 009A
    ::L009A::
    ctx = {}
    RET = i16(olol_loadSoundFile(250, ctx))
    -- 009E
    ::L009E::
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level1_ini_f1(bp, sb, ra)
    local c9, v5, v6, v7, v8
    local ctx = {}
    -- 00A0
    v5 = M.level1_ini_main(589, 128, 128, 0, 1, 0, 1, 0, (bp - 10), bp, 173)
    -- 00AD
    v6 = M.level1_ini_main(525, 128, 128, 2, 1, 0, 1, 0, (bp - 10), bp, 187)
    -- 00BB
    v7 = M.level1_ini_main(271, 128, 64, 3, 1, 0, 1, 2, (bp - 10), bp, 200)
    -- 00C8
    v8 = M.level1_ini_main(271, 128, 192, 3, 1, 0, 1, 1, (bp - 10), bp, 214)
    -- 00D6
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 557, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c9 = RET
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(5, RET, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((10) < (RET)) and 1 or 0))) == 0) then
            goto L00FA
        end
    -- 00F5
    ctx = {}
    RET = i16(olol_setGameFlag(108, 0, ctx))
            goto L00FE
    -- 00FA
    ::L00FA::
    ctx = {}
    RET = i16(olol_setGameFlag(108, 1, ctx))
    -- 00FE
    ::L00FE::
    ctx = {}
    RET = i16(olol_setNextFunc(557, ctx))
    ctx = {}
    RET = i16(olol_resetPortraitsAndDisableSysTimer(ctx))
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
    { name = "level1_ini_main", kind = "main", index = -1, formals = 8, frame = 3 },
    { name = "level1_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level1_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "KEEP",
    "LEVEL01",
    "KEEPDOOR.SHP",
    "LEVEL1.CMZ",
    "GUARD.SHP",
    "KEEP.DAT",
    "KEEP.SHP",
    "ORCLDR1",
    "SWING1",
    "MALEOOF2",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
