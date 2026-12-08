-- Lands of Lore: the script LEVEL10.INI (the pack L10.PAK)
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
function M.level10_ini_main(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(0)
    local c4, c5, c6, p1, p2, p3
    local ctx = {}
    -- 0000
    if ((((((a6) ~= (0)) and 1 or 0))) == 0) then
            goto L0009
        end
    -- 0006
    F.l2 = i16(3)
    p1 = F.l2
            goto L0018
    -- 0009
    ::L0009::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) > (RET)) and 1 or 0))) == 0) then
            goto L0016
        end
    -- 0013
    F.l2 = i16(3)
    p1 = F.l2
            goto L0018
    -- 0016
    ::L0016::
    F.l2 = i16(0)
    p1 = F.l2
    -- 0018
    ::L0018::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L0025
        end
    -- 0022
    F.l3 = i16(1)
    p2 = F.l3
            goto L0027
    -- 0025
    ::L0025::
    F.l3 = i16(0)
    p2 = F.l3
    -- 0027
    ::L0027::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L0034
        end
    -- 0031
    F.l4 = i16(2)
    p3 = F.l4
            goto L0036
    -- 0034
    ::L0034::
    F.l4 = i16(0)
    p3 = F.l4
    -- 0036
    ::L0036::
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c4 = F.l1
    c5 = F.l1
    ctx = {}
    ctx[1] = p1
    ctx[2] = p2
    ctx[3] = p3
    ctx[4] = 0
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, F.l1, a5, ctx))
    R[7] = i16(RET)
    if ((a6) == 0) then
            goto L005A
        end
    -- 0051
    ctx = {}
    RET = i16(olol_makeItem(a6, 0, 0, ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    -- 005A
    ::L005A::
    return RET
end

-- the subroutine at 005C
function M.level10_ini_sub_005C(a1, a2, a3, a4, a5, a6, a7, bp, sb, ra)
    local F = M.frame(92)
    local c5, c6, c7
    local ctx = {}
    -- 005C
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c7 = F.l1
    c5 = F.l1
    ctx = {}
    ctx[1] = 1
    ctx[2] = 2
    ctx[3] = 0
    ctx[4] = F.l1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, F.l1, a5, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((i16((a6) + (1))) > (RET)) and 1 or 0))) == 0) then
            goto L0089
        end
    -- 0080
    ctx = {}
    RET = i16(olol_makeItem(a7, 0, 0, ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    -- 0089
    ::L0089::
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level10_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 008C
    ctx = {}
    RET = i16(olol_setPaletteBrightness(0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(0, 1, 12, -1, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_loadLangFile(1, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(2, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(3, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(4, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 100, 0, 0, 0, 5, 0, 5, 0, 0, 0, 0, 0, 100, 100, 110, 100, 100, 100, 100, 100, 8, 15, i16((i16((16) | (0))) | (128)), 1, 26, -1, 1, i16((44) | (-32768)), 0, 0, 0, 0, 0, 0, 202, 218, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(5, 202, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 90, 100, 40, 100, 0, 0, 0, 56, 0, 0, 0, 0, 0, 0, 0, 100, 100, 100, 50, 200, 100, 100, 100, 25, 78, i16((16) | (2)), 0, 50, -1, 1, i16((2) | (-32768)), 0, 0, 0, 0, 0, 0, 203, 217, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 203, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 217, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(261, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level10_ini_f1(bp, sb, ra)
    local F = M.frame(312)
    local p8, p9, v10, v11, v12, v13, v14, v15, v16, v17, v18
    local ctx = {}
    -- 0138
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    if ((i16((RET) - (1))) == 0) then
            goto L0148
        end
    -- 0143
    F.l1 = i16(0)
    F.l2 = i16(92)
    p8 = F.l1
    p9 = F.l2
            goto L014C
    -- 0148
    ::L0148::
    F.l1 = i16(92)
    F.l2 = i16(0)
    p8 = F.l1
    p9 = F.l2
    -- 014C
    ::L014C::
    v10 = M.level10_ini_main(619, 192, 64, 3, 3, 0, (bp - 10), bp, 342)
    -- 0156
    v11 = M.level10_ini_main(619, 192, 192, 3, 3, p8, (bp - 10), bp, 354)
    -- 0162
    v12 = M.level10_ini_main(613, 192, 64, 1, 3, 0, (bp - 10), bp, 365)
    -- 016D
    v13 = M.level10_ini_main(613, 192, 192, 1, 3, p9, (bp - 10), bp, 377)
    -- 0179
    v14 = M.level10_ini_sub_005C(418, 128, 128, 3, 3, 5, 75, (bp - 11), bp, 390)
    -- 0186
    v15 = M.level10_ini_sub_005C(421, 128, 128, 2, 3, 5, 75, (bp - 11), bp, 403)
    -- 0193
    v16 = M.level10_ini_sub_005C(165, 128, 128, 3, 3, 0, 0, (bp - 11), bp, 416)
    -- 01A0
    v17 = M.level10_ini_sub_005C(536, 128, 128, 3, 3, 5, 75, (bp - 11), bp, 429)
    -- 01AD
    v18 = M.level10_ini_sub_005C(156, 128, 128, 3, 3, 0, 0, (bp - 11), bp, 442)
    -- 01BA
    ctx = {}
    RET = i16(olol_createLevelItem(116, 0, 0, 10, 321, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(101, 0, 0, 10, 549, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(84, 0, 0, 10, 472, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(62, 0, 0, 10, 732, 194, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 3, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setNextFunc(681, ctx))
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
    { name = "level10_ini_main", kind = "main", index = -1, formals = 6, frame = 3 },
    { name = "level10_ini_sub_005C", kind = "subroutine", index = 92, formals = 7, frame = 3 },
    { name = "level10_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level10_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "FOREST1",
    "LEVEL10",
    "LEVEL10.CMZ",
    "ORC.SHP",
    "PENTROG.SHP",
    "WOKGRVL1",
    "SWING6",
    "ORC",
    "WOKGRVL4",
    "PENTROGA",
    "PENTROGM",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
