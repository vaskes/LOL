-- Lands of Lore: the script LEVEL25.INI (the pack L25.PAK)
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
function M.level25_ini_main(a1, a2, a3, a4, a5, a6, a7, a8, bp, sb, ra)
    local F = M.frame(0)
    local c3, p1, p2
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((i16((a8) + (1))) > (RET)) and 1 or 0))) == 0) then
            goto L0012
        end
    -- 000D
    F.l1 = i16(1)
    F.l2 = i16(90)
    p2 = F.l2
            goto L0023
    -- 0012
    ::L0012::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) > (RET)) and 1 or 0))) == 0) then
            goto L001F
        end
    -- 001C
    F.l1 = i16(1)
    p1 = F.l1
            goto L0021
    -- 001F
    ::L001F::
    F.l1 = i16(0)
    p1 = F.l1
    -- 0021
    ::L0021::
    F.l2 = i16(0)
    p2 = F.l2
    -- 0023
    ::L0023::
    ctx = {}
    ctx[1] = F.l1
    ctx[2] = 0
    ctx[3] = p2
    ctx[4] = F.l1
    RET = i16(olol_initMonster(a1, a2, a3, a4, a5, a6, a7, ctx))
    R[7] = i16(RET)
    if ((p2) == 0) then
            goto L003C
        end
    -- 0033
    ctx = {}
    RET = i16(olol_makeItem(p2, 0, 0, ctx))
    c3 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    -- 003C
    ::L003C::
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level25_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 003F
    ctx = {}
    RET = i16(olol_setPaletteBrightness(4, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(1, 1, 12, -1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLangFile(2, ctx))
    ctx = {}
    RET = i16(olol_loadDoorShapes(3, 0, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(4, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(5, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(6, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 125, 100, 43, 100, 0, 0, 0, 35, 0, 0, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 100, 100, 40, 100, 0, 5, 54, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 200, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 235, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 100, 100, 95, 100, 0, 0, 0, 0, 0, 0, 0, 0, 28, 0, 0, 0, 0, 0, 0, 0, 200, 0, 0, 10, 40, i16((i16((-16384) | (8192))) | (0)), 0, 105, 0, 0, 0, 0, 0, 100, 6, 0, 0, 215, 226, 234, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 215, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 226, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 234, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(268, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level25_ini_f1(bp, sb, ra)
    local c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c4, c5, c6, c7, c8, c9
    local ctx = {}
    -- 00EB
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c4 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(943, 64, 192, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c5 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(943, 192, 64, 1, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c6 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(946, 192, 64, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c7 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(946, 192, 192, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c8 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(946, 64, 64, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c9 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(946, 64, 192, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c10 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(843, 64, 192, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c11 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(843, 64, 64, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c12 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(846, 64, 64, 1, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c13 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(846, 64, 192, 1, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c14 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(819, 64, 192, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c15 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(819, 192, 192, 2, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c16 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(866, 64, 192, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(898, 64, 64, 3, 1, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c18 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(673, 64, 64, 1, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c19 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(545, 64, 64, 2, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c20 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(546, 192, 64, 2, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c21 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(240, 192, 64, 3, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c22 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(241, 192, 64, 2, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c23 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(242, 192, 64, 2, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c24 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(774, 192, 192, 2, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c25 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(774, 64, 192, 2, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c26 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(680, 64, 192, 3, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c27 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(680, 64, 64, 3, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 1, ctx))
    c28 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(728, 64, 64, 3, 1, i16((RET) - (1)), 4, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_makeItem(187, 0, 0, ctx))
    c29 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_setWallType(160, 0, R[7], ctx))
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
    { name = "level25_ini_main", kind = "main", index = -1, formals = 8, frame = 3 },
    { name = "level25_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level25_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "CAV_PLT3.PAL",
    "CAVE1",
    "LEVEL25",
    "CATDOOR.SHP",
    "LEVEL25.CMZ",
    "CABAL.SHP",
    "NECROSAP.SHP",
    "ORCLDR1",
    "SWING1",
    "MALEOOF2",
    "NECROM",
    "NECROA",
    "EXPLODE",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
