-- Lands of Lore: the script LEVEL18.INI (the pack L18.PAK)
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
function M.level18_ini_main(a1, a2, a3, a4, a5, a6, a7, bp, sb, ra)
    local F = M.frame(0)
    local c1, c2, c3, c4
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c1 = F.l1
    c2 = F.l1
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = (F.l2 or 0)
    ctx[4] = F.l1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, F.l1, a5, ctx))
    F.l2 = i16(RET)
    c3 = F.l2
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((i16((a6) + (1))) > (RET)) and 1 or 0))) == 0) then
            goto L002C
        end
    -- 0023
    ctx = {}
    RET = i16(olol_makeItem(a7, 0, 0, ctx))
    c4 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(c3, RET, ctx))
    -- 002C
    ::L002C::
    RET = i16(c3)
    return RET
end

-- the subroutine at 0032
function M.level18_ini_sub_0032(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(50)
    local c4
    local ctx = {}
    -- 0032
    F.l1 = i16(i16((3) - (1)))
    ctx = {}
    ctx[1] = 1
    ctx[2] = 2
    ctx[3] = 0
    ctx[4] = F.l1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, F.l1, a5, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(23, R[7], ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((86) > (RET)) and 1 or 0))) == 0) then
            goto L005C
        end
    -- 0053
    ctx = {}
    RET = i16(olol_makeItem(71, 0, 0, ctx))
    c4 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    -- 005C
    ::L005C::
    return RET
end

-- the subroutine at 005E
function M.level18_ini_sub_005E(a1, a2, a3, a4, a5, bp, sb, ra)
    local c5
    local ctx = {}
    -- 005E
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c5 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 3, i16((RET) - (1)), a5, ctx))
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level18_ini_f0(bp, sb, ra)
    local c6
    local ctx = {}
    -- 0071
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
    RET = i16(olol_loadDoorShapes(5, 0, 1, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_loadLevelShapes(7, 6, ctx))
    ctx = {}
    RET = i16(olol_assignLevelDecorationShape(35, ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 80, 200, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 100, 100, 100, 200, 100, 100, 100, 100, 20, 100, i16((i16((16) | (128))) | (0)), 5, 132, -1, 1, i16((6) | (-32768)), 0, 0, 0, 0, 0, 0, 203, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 203, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 235, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 0, 120, 100, 90, 200, 0, 0, 0, 54, 0, 0, 0, 0, 0, 0, 5, 100, 100, 100, 150, 100, 100, 100, 100, 50, 250, i16((i16((16) | (128))) | (0)), 5, 500, -1, 1, i16((6) | (-32768)), 0, 0, 0, 0, 0, 0, 203, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 203, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 235, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(3, 1, 82, 100, 50, 100, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 100, 50, 200, 100, 100, 0, 100, 100, 10, 34, i16((0) | (16)), 5, 39, -1, 1, i16((2) | (-32768)), 0, 0, 0, 0, 0, 0, 214, 227, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 214, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 227, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 241, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(290, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level18_ini_f1(bp, sb, ra)
    local c11, v10, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32, v33, v34, v35, v36, v37, v7, v8, v9
    local ctx = {}
    -- 017C
    v7 = M.level18_ini_main(550, 64, 64, 1, 3, 10, 86, (bp - 9), bp, 390)
    -- 0186
    v8 = M.level18_ini_main(550, 192, 64, 1, 3, 10, 86, (bp - 9), bp, 402)
    -- 0192
    v9 = M.level18_ini_main(550, 192, 192, 1, 3, 10, 86, (bp - 9), bp, 415)
    -- 019F
    v10 = M.level18_ini_main(550, 64, 192, 1, 3, 10, 86, (bp - 9), bp, 427)
    -- 01AB
    R[7] = i16(v10)
    ctx = {}
    RET = i16(olol_makeItem(193, 0, 0, ctx))
    c11 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    v12 = M.level18_ini_main(176, 64, 64, 3, 3, 10, 85, (bp - 9), bp, 450)
    -- 01C2
    v13 = M.level18_ini_main(176, 64, 192, 3, 3, 10, 85, (bp - 9), bp, 462)
    -- 01CE
    v14 = M.level18_ini_main(176, 192, 64, 3, 3, 10, 85, (bp - 9), bp, 474)
    -- 01DA
    v15 = M.level18_ini_main(176, 192, 192, 3, 3, 10, 85, (bp - 9), bp, 487)
    -- 01E7
    v16 = M.level18_ini_main(172, 64, 64, 1, 3, 5, 81, (bp - 9), bp, 498)
    -- 01F2
    v17 = M.level18_ini_main(172, 64, 192, 1, 3, 5, 81, (bp - 9), bp, 510)
    -- 01FE
    v18 = M.level18_ini_main(77, 64, 192, 2, 3, 5, 81, (bp - 9), bp, 521)
    -- 0209
    v19 = M.level18_ini_main(77, 192, 192, 2, 3, 5, 81, (bp - 9), bp, 533)
    -- 0215
    R[7] = i16(v19)
    ctx = {}
    RET = i16(olol_makeItem(192, 0, 0, ctx))
    c11 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    v20 = M.level18_ini_main(110, 64, 64, 3, 3, 5, 81, (bp - 9), bp, 555)
    -- 022B
    v21 = M.level18_ini_main(110, 64, 192, 3, 3, 5, 81, (bp - 9), bp, 566)
    -- 0236
    v22 = M.level18_ini_main(70, 64, 64, 3, 3, 10, 87, (bp - 9), bp, 576)
    -- 0240
    v23 = M.level18_ini_main(70, 64, 192, 3, 3, 10, 87, (bp - 9), bp, 587)
    -- 024B
    v24 = M.level18_ini_main(70, 192, 64, 3, 3, 10, 87, (bp - 9), bp, 598)
    -- 0256
    v25 = M.level18_ini_main(70, 192, 192, 3, 3, 10, 87, (bp - 9), bp, 610)
    -- 0262
    v26 = M.level18_ini_main(162, 64, 64, 2, 3, 5, 81, (bp - 9), bp, 621)
    -- 026D
    v27 = M.level18_ini_main(162, 64, 192, 2, 3, 5, 81, (bp - 9), bp, 633)
    -- 0279
    v28 = M.level18_ini_main(162, 192, 64, 2, 3, 5, 81, (bp - 9), bp, 645)
    -- 0285
    v29 = M.level18_ini_main(162, 192, 192, 2, 3, 5, 81, (bp - 9), bp, 658)
    -- 0292
    v30 = M.level18_ini_main(290, 64, 64, 0, 3, 5, 81, (bp - 9), bp, 669)
    -- 029D
    v31 = M.level18_ini_main(290, 64, 192, 0, 3, 5, 81, (bp - 9), bp, 681)
    -- 02A9
    v32 = M.level18_ini_main(290, 192, 64, 0, 3, 5, 81, (bp - 9), bp, 693)
    -- 02B5
    v33 = M.level18_ini_main(290, 192, 192, 0, 3, 5, 81, (bp - 9), bp, 706)
    -- 02C2
    v34 = M.level18_ini_sub_0032(425, 128, 128, 2, 2, (bp - 7), bp, 717)
    -- 02CD
    v35 = M.level18_ini_sub_005E(304, 128, 128, 1, 3, (bp - 7), bp, 728)
    -- 02D8
    v36 = M.level18_ini_sub_005E(368, 128, 128, 1, 3, (bp - 7), bp, 739)
    -- 02E3
    v37 = M.level18_ini_main(527, 128, 128, 0, 3, 5, 81, (bp - 9), bp, 752)
    -- 02F0
    ctx = {}
    RET = i16(olol_createLevelItem(97, 0, 0, 18, 586, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(120, 0, 0, 18, 268, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(245, 0, 0, 18, 110, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(44, 0, 0, 18, 110, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(192, 0, 0, 18, 548, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(196, 0, 0, 18, 393, 128, 255, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(268, 0, 0, 18, 491, 128, 255, 8, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 3, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(995, 0, 28, ctx))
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
    { name = "level18_ini_main", kind = "main", index = -1, formals = 7, frame = 3 },
    { name = "level18_ini_sub_0032", kind = "subroutine", index = 50, formals = 5, frame = 3 },
    { name = "level18_ini_sub_005E", kind = "subroutine", index = 94, formals = 5, frame = 3 },
    { name = "level18_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level18_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "TOWER1",
    "LEVEL18",
    "LEVEL18.CMZ",
    "AMAZON.SHP",
    "ARCHRSLG.SHP",
    "TOW1DOOR.SHP",
    "TOWER1.DAT",
    "TOWER1.SHP",
    "ORCLDR1",
    "SWING",
    "FEYELL1",
    "GOOEY3",
    "BOW2",
    "WETWHAP",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
