-- Lands of Lore: the script LEVEL21.INI (the pack L21.PAK)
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
function M.level21_ini_main(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, a5, a6, ctx))
    return RET
end

-- the subroutine at 000C
function M.level21_ini_sub_000C(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(12)
    local c1, c2
    local ctx = {}
    -- 000C
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = (F.l1 or 0)
    ctx[4] = sb
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, a5, a6, ctx))
    F.l1 = i16(RET)
    c1 = F.l1
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((6) > (RET)) and 1 or 0))) == 0) then
            goto L002D
        end
    -- 0024
    ctx = {}
    RET = i16(olol_makeItem(70, 0, 0, ctx))
    c2 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(c1, RET, ctx))
    -- 002D
    ::L002D::
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level21_ini_f0(bp, sb, ra)
    local c3
    local ctx = {}
    -- 0030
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
    c3 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 130, 100, 60, 100, 100, 50, 100, 0, 10, 0, 0, 0, 0, 0, 0, 50, 50, 50, 50, 50, 50, 50, 200, 50, 90, i16((i16((i16((-16384) | (4096))) | (0))) | (2048)), 0, 74, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 228, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 228, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 100, 100, 65, 100, 75, 25, 100, 64, 0, 0, 0, 0, 0, 0, 0, 50, 50, 50, 50, 50, 50, 50, 200, 40, 150, i16((i16((i16((i16((i16((-16384) | (8192))) | (16))) | (4096))) | (0))) | (2048)), 1, 89, -1, 3, i16((12) | (-32768)), 4, i16((12) | (-32768)), 0, 0, 0, 0, -1, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(291, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level21_ini_f1(bp, sb, ra)
    local v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v4, v5, v6, v7, v8, v9
    local ctx = {}
    -- 00F5
    v4 = M.level21_ini_sub_000C(487, 64, 64, 1, 0, 3, (bp - 8), bp, 254)
    -- 00FE
    v5 = M.level21_ini_sub_000C(487, 64, 192, 1, 1, 3, (bp - 8), bp, 265)
    -- 0109
    v6 = M.level21_ini_main(583, 64, 64, 3, 0, 3, (bp - 8), bp, 275)
    -- 0113
    v7 = M.level21_ini_main(583, 64, 192, 3, 1, 3, (bp - 8), bp, 286)
    -- 011E
    v8 = M.level21_ini_sub_000C(361, 64, 64, 3, 1, 3, (bp - 8), bp, 296)
    -- 0128
    v9 = M.level21_ini_sub_000C(361, 64, 192, 3, 0, 3, (bp - 8), bp, 307)
    -- 0133
    v10 = M.level21_ini_sub_000C(425, 64, 64, 3, 0, 3, (bp - 8), bp, 317)
    -- 013D
    v11 = M.level21_ini_sub_000C(425, 64, 192, 3, 1, 3, (bp - 8), bp, 328)
    -- 0148
    v12 = M.level21_ini_main(297, 64, 64, 3, 2, 3, (bp - 8), bp, 338)
    -- 0152
    v13 = M.level21_ini_main(297, 64, 192, 3, 1, 3, (bp - 8), bp, 349)
    -- 015D
    v14 = M.level21_ini_sub_000C(395, 64, 64, 0, 0, 3, (bp - 8), bp, 359)
    -- 0167
    v15 = M.level21_ini_sub_000C(395, 192, 64, 0, 1, 3, (bp - 8), bp, 370)
    -- 0172
    v16 = M.level21_ini_sub_000C(208, 64, 64, 3, 0, 3, (bp - 8), bp, 380)
    -- 017C
    v17 = M.level21_ini_sub_000C(208, 192, 64, 3, 1, 3, (bp - 8), bp, 391)
    -- 0187
    v18 = M.level21_ini_sub_000C(208, 64, 192, 3, 1, 3, (bp - 8), bp, 402)
    -- 0192
    v19 = M.level21_ini_sub_000C(208, 192, 192, 3, 0, 3, (bp - 8), bp, 414)
    -- 019E
    v20 = M.level21_ini_sub_000C(385, 128, 64, 0, 1, 3, (bp - 8), bp, 425)
    -- 01A9
    v21 = M.level21_ini_sub_000C(385, 64, 192, 0, 0, 3, (bp - 8), bp, 436)
    -- 01B4
    v22 = M.level21_ini_sub_000C(385, 192, 192, 0, 0, 3, (bp - 8), bp, 448)
    -- 01C0
    v23 = M.level21_ini_sub_000C(73, 64, 192, 2, 0, 3, (bp - 8), bp, 458)
    -- 01CA
    v24 = M.level21_ini_sub_000C(73, 192, 192, 2, 1, 3, (bp - 8), bp, 469)
    -- 01D5
    v25 = M.level21_ini_main(462, 64, 192, 0, 2, 3, (bp - 8), bp, 480)
    -- 01E0
    v26 = M.level21_ini_main(462, 192, 192, 0, 0, 3, (bp - 8), bp, 492)
    -- 01EC
    ctx = {}
    RET = i16(olol_createLevelItem(18, 0, 0, 21, 525, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(36, 0, 0, 21, 399, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(195, 0, 0, 21, 591, 0, 128, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(184, 0, 0, 21, 37, 128, 255, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(216, 0, 0, 21, 525, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(215, 0, 0, 21, 525, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 3, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(995, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(996, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(997, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(998, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(999, 0, 28, ctx))
    ctx = {}
    RET = i16(olol_setWallType(1000, 0, 28, ctx))
    ctx = {}
    RET = i16(olol_setNextFunc(586, ctx))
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
    { name = "level21_ini_main", kind = "main", index = -1, formals = 6, frame = 3 },
    { name = "level21_ini_sub_000C", kind = "subroutine", index = 12, formals = 6, frame = 3 },
    { name = "level21_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level21_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "TOWER1",
    "LEVEL21",
    "TOW1DOOR.SHP",
    "LEVEL21.CMZ",
    "APARITIN.SHP",
    "WRAITH.SHP",
    "TOWER1.DAT",
    "TOWER1.SHP",
    "SWING",
    "APPARD",
    "WRAITHA",
    "WRAITHD",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
