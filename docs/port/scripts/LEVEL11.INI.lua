-- Lands of Lore: the script LEVEL11.INI (the pack L11.PAK)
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
function M.level11_ini_main(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(0)
    local c1, c2
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c1 = F.l1
    c2 = F.l1
    ctx = {}
    ctx[1] = 0
    ctx[2] = F.l1
    ctx[3] = sb
    ctx[4] = ra
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, F.l1, a5, ctx))
    return RET
end

-- the subroutine at 0016
function M.level11_ini_sub_0016(a1, a2, a3, a4, a5, bp, sb, ra)
    local F = M.frame(22)
    local c3, c4
    local ctx = {}
    -- 0016
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    F.l1 = i16(i16((RET) - (1)))
    c3 = F.l1
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    F.l2 = i16(RET)
    if ((((((F.l2) == (1)) and 1 or 0))) == 0) then
            goto L0037
        end
    -- 002C
    c4 = F.l2
    ctx = {}
    ctx[1] = 1
    ctx[2] = 0
    ctx[3] = F.l2
    ctx[4] = c3
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, c3, a5, ctx))
    -- 0037
    ::L0037::
    if ((((((F.l2) == (2)) and 1 or 0))) == 0) then
            goto L0048
        end
    -- 003C
    c4 = F.l2
    ctx = {}
    ctx[1] = 1
    ctx[2] = 1
    ctx[3] = 0
    ctx[4] = F.l2
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, c3, a5, ctx))
    -- 0048
    ::L0048::
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level11_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 004B
    ctx = {}
    RET = i16(olol_setPaletteBrightness(0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(0, 107, 12, -1, -1, -1, ctx))
    ctx = {}
    RET = i16(olol_loadLangFile(1, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(2, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(86, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L006B
        end
    -- 0065
    ctx = {}
    RET = i16(olol_loadMonsterShapes(3, 0, 0, ctx))
            goto L0070
    -- 006B
    ::L006B::
    ctx = {}
    RET = i16(olol_loadMonsterShapes(4, 0, 0, ctx))
    -- 0070
    ::L0070::
    ctx = {}
    RET = i16(olol_loadMonsterShapes(5, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(86, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L00C5
        end
    -- 007D
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 90, 100, 25, 75, 0, 0, 0, 0, 0, 16, 0, 0, 0, 0, 4, 100, 25, 50, 200, 0, 50, 100, 100, 20, 95, i16((i16((16384) | (16))) | (0)), 3, 29, -1, 1, i16((7) | (-32768)), 0, 0, 0, 0, 0, 0, 208, 223, 233, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 208, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 223, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 233, ctx))
            goto L010A
    -- 00C5
    ::L00C5::
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 95, 100, 45, 90, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, 0, 100, 100, 100, 25, 100, 200, 25, 100, 25, 85, i16((i16((16384) | (8192))) | (0)), 1, 31, 0, 0, 0, 0, 0, 10, 4, 0, 0, 208, 223, 233, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 208, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 223, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 233, ctx))
    -- 010A
    ::L010A::
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 100, 100, 50, 100, 0, 0, 0, 0, 30, 0, 0, 0, 0, 0, 0, 125, 100, 100, 50, 50, 50, 0, 50, 15, 80, i16((i16((-32768) | (16))) | (0)), 5, 47, -1, 1, i16((8) | (-32768)), 0, 0, 0, 0, 0, 0, 210, 220, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 210, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 220, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(284, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(77, 1, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level11_ini_f1(bp, sb, ra)
    local F = M.frame(346)
    local v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v5, v6, v7, v8, v9
    local ctx = {}
    -- 015A
    v5 = M.level11_ini_sub_0016(135, 128, 128, 2, 2, (bp - 9), bp, 357)
    -- 0165
    v6 = M.level11_ini_sub_0016(515, 128, 128, 2, 2, (bp - 9), bp, 368)
    -- 0170
    v7 = M.level11_ini_sub_0016(668, 128, 128, 2, 2, (bp - 9), bp, 379)
    -- 017B
    v8 = M.level11_ini_main(545, 128, 128, 0, 3, (bp - 9), bp, 390)
    -- 0186
    v9 = M.level11_ini_main(449, 128, 128, 1, 3, (bp - 9), bp, 401)
    -- 0191
    v10 = M.level11_ini_main(521, 128, 128, 0, 3, (bp - 9), bp, 412)
    -- 019C
    v11 = M.level11_ini_main(357, 128, 128, 2, 3, (bp - 9), bp, 423)
    -- 01A7
    v12 = M.level11_ini_main(268, 128, 128, 2, 3, (bp - 9), bp, 434)
    -- 01B2
    v13 = M.level11_ini_main(271, 128, 128, 2, 3, (bp - 9), bp, 445)
    -- 01BD
    v14 = M.level11_ini_main(525, 128, 128, 2, 3, (bp - 9), bp, 456)
    -- 01C8
    v15 = M.level11_ini_main(387, 128, 128, 0, 4, (bp - 9), bp, 467)
    -- 01D3
    v16 = M.level11_ini_main(419, 128, 128, 0, 4, (bp - 9), bp, 478)
    -- 01DE
    v17 = M.level11_ini_main(385, 128, 128, 1, 3, (bp - 9), bp, 489)
    -- 01E9
    v18 = M.level11_ini_main(227, 128, 128, 3, 3, (bp - 9), bp, 500)
    -- 01F4
    v19 = M.level11_ini_main(170, 128, 128, 2, 3, (bp - 9), bp, 511)
    -- 01FF
    v20 = M.level11_ini_main(142, 128, 128, 1, 3, (bp - 9), bp, 522)
    -- 020A
    v21 = M.level11_ini_main(80, 128, 128, 2, 3, (bp - 9), bp, 532)
    -- 0214
    v22 = M.level11_ini_main(84, 128, 128, 2, 3, (bp - 9), bp, 542)
    -- 021E
    v23 = M.level11_ini_main(276, 128, 128, 1, 3, (bp - 9), bp, 553)
    -- 0229
    v24 = M.level11_ini_main(411, 128, 128, 0, 3, (bp - 9), bp, 564)
    -- 0234
    v25 = M.level11_ini_main(382, 128, 128, 0, 3, (bp - 9), bp, 575)
    -- 023F
    v26 = M.level11_ini_main(312, 128, 128, 1, 3, (bp - 9), bp, 586)
    -- 024A
    ctx = {}
    RET = i16(olol_createLevelItem(80, 0, 0, 11, 623, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(110, 0, 0, 11, 450, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(164, 0, 0, 11, 379, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(133, 0, 0, 11, 249, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(37, 0, 0, 11, 620, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(243, 4, 0, 11, 565, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 3, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 3, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 3, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 1, 0, ctx))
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
    { name = "level11_ini_main", kind = "main", index = -1, formals = 5, frame = 3 },
    { name = "level11_ini_sub_0016", kind = "subroutine", index = 22, formals = 5, frame = 3 },
    { name = "level11_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level11_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "SWAMP",
    "LEVEL11",
    "LEVEL11.CMZ",
    "SWAMPMON.SHP",
    "HURZELL.SHP",
    "SWAMPCIT.SHP",
    "GOOEY3",
    "GOOEY1",
    "WETWHAP",
    "HURZELM",
    "CHULLA",
    "HURZELD1",
    "STAB",
    "GHORKAD",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
