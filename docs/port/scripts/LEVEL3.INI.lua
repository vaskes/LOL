-- Lands of Lore: the script LEVEL3.INI (the pack L03.PAK)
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
function M.level3_ini_main(a1, a2, a3, a4, a5, a6, a7, a8, bp, sb, ra)
    local F = M.frame(0)
    local c5, p1, p2, p3, p4
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((i16((a8) + (1))) > (RET)) and 1 or 0))) == 0) then
            goto L0012
        end
    -- 000D
    F.l1 = i16(3)
    F.l4 = i16(90)
    p2 = F.l4
            goto L0023
    -- 0012
    ::L0012::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) > (RET)) and 1 or 0))) == 0) then
            goto L001F
        end
    -- 001C
    F.l1 = i16(3)
    p1 = F.l1
            goto L0021
    -- 001F
    ::L001F::
    F.l1 = i16(0)
    p1 = F.l1
    -- 0021
    ::L0021::
    F.l4 = i16(0)
    p2 = F.l4
    -- 0023
    ::L0023::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L0030
        end
    -- 002D
    F.l2 = i16(1)
    p3 = F.l2
            goto L0032
    -- 0030
    ::L0030::
    F.l2 = i16(0)
    p3 = F.l2
    -- 0032
    ::L0032::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L003F
        end
    -- 003C
    F.l3 = i16(2)
    p4 = F.l3
            goto L0041
    -- 003F
    ::L003F::
    F.l3 = i16(0)
    p4 = F.l3
    -- 0041
    ::L0041::
    ctx = {}
    ctx[1] = F.l1
    ctx[2] = p3
    ctx[3] = p4
    ctx[4] = 0
    RET = i16(olol_initMonster(a1, a2, a3, a4, a5, a6, a7, ctx))
    R[7] = i16(RET)
    if ((p2) == 0) then
            goto L005C
        end
    -- 0053
    ctx = {}
    RET = i16(olol_makeItem(p2, 0, 0, ctx))
    c5 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    -- 005C
    ::L005C::
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level3_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 005F
    ctx = {}
    RET = i16(olol_setPaletteBrightness(0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(1, 1, 12, -1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLangFile(2, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(4, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(5, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelShapes(7, 6, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 100, 0, 0, 0, 5, 0, 5, 0, 0, 0, 0, 0, 100, 100, 110, 100, 100, 100, 100, 100, 8, 15, i16((i16((16) | (0))) | (128)), 1, 26, -1, 1, i16((44) | (-32768)), 0, 0, 0, 0, 0, 0, 202, 244, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 202, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 244, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 100, 100, 40, 75, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 0, 75, 75, 125, 100, 100, 100, 100, 100, 7, 40, 0, 2, 24, 0, 0, 0, 0, 0, 17, 1, 0, 0, 205, 219, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 205, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 219, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(258, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level3_ini_f1(bp, sb, ra)
    local c6, c7, c8, c9, v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21
    local ctx = {}
    -- 010A
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c6 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(752, 128, 128, 3, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c7 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(817, 128, 128, 3, 2, i16((RET) - (1)), 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c8 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(581, 128, 128, 3, 2, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c9 = i16((RET) - (1))
    v10 = M.level3_ini_main(544, 192, 64, 1, 1, c9, 3, 10, (bp - 10), bp, 345)
    -- 0159
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v11 = M.level3_ini_main(544, 192, 192, 1, 1, c6, 3, 10, (bp - 10), bp, 366)
    -- 016E
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v12 = M.level3_ini_main(610, 64, 64, 0, 1, c6, 3, 10, (bp - 10), bp, 385)
    -- 0181
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v13 = M.level3_ini_main(610, 64, 192, 0, 1, c6, 3, 10, (bp - 10), bp, 405)
    -- 0195
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v14 = M.level3_ini_main(610, 192, 128, 0, 1, c6, 3, 10, (bp - 10), bp, 426)
    -- 01AA
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v15 = M.level3_ini_main(676, 64, 64, 2, 1, c6, 3, 100, (bp - 10), bp, 445)
    -- 01BD
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v16 = M.level3_ini_main(676, 64, 192, 2, 1, c6, 3, 5, (bp - 10), bp, 465)
    -- 01D1
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v17 = M.level3_ini_main(676, 192, 64, 2, 1, c6, 3, 5, (bp - 10), bp, 485)
    -- 01E5
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v18 = M.level3_ini_main(676, 192, 192, 2, 1, c6, 3, 5, (bp - 10), bp, 506)
    -- 01FA
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v19 = M.level3_ini_main(770, 64, 64, 0, 1, c6, 3, 5, (bp - 10), bp, 525)
    -- 020D
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v20 = M.level3_ini_main(770, 64, 192, 0, 1, c6, 3, 5, (bp - 10), bp, 545)
    -- 0221
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c6 = i16((RET) - (1))
    v21 = M.level3_ini_main(770, 192, 192, 0, 1, c6, 3, 5, (bp - 10), bp, 566)
    -- 0236
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 3, 551, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((26) > (RET)) and 1 or 0))) == 0) then
            goto L0257
        end
    -- 024C
    ctx = {}
    RET = i16(olol_createLevelItem(79, 0, 0, 3, 817, 64, 64, 0, ctx))
    -- 0257
    ::L0257::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((26) > (RET)) and 1 or 0))) == 0) then
            goto L026D
        end
    -- 0261
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 3, 752, 64, 192, 0, ctx))
    -- 026D
    ::L026D::
    ctx = {}
    RET = i16(olol_createLevelItem(267, 0, 0, 3, 544, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(267, 0, 0, 3, 752, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(267, 0, 0, 3, 747, 192, 192, 0, ctx))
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
    { name = "level3_ini_main", kind = "main", index = -1, formals = 8, frame = 3 },
    { name = "level3_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level3_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "ALTPAL1.PAL",
    "FOREST1",
    "LEVEL03",
    "LEVEL2.CMZ",
    "ORC.SHP",
    "LIZARD.SHP",
    "FOREST1.DAT",
    "FOREST1.SHP",
    "WOKGRVL1",
    "SWING6",
    "ORC",
    "WOKOUT1",
    "LIZLISP",
    "LIZBITE",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
