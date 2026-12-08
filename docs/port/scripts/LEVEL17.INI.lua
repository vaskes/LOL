-- Lands of Lore: the script LEVEL17.INI (the pack L17.PAK)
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
function M.level17_ini_main(a1, a2, a3, a4, a5, bp, sb, ra)
    local c1
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_rollDice(1, 5, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, i16((RET) - (1)), a5, ctx))
    return RET
end

-- the subroutine at 0012
function M.level17_ini_sub_0012(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local F = M.frame(18)
    local c4, c5, c6, c7, c8, p2, p3
    local ctx = {}
    -- 0012
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((6) > (RET)) and 1 or 0))) == 0) then
            goto L0022
        end
    -- 001D
    F.l1 = i16(1)
    F.l4 = i16(52)
    p2 = F.l1
    p3 = F.l4
            goto L003A
    -- 0022
    ::L0022::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((6) > (RET)) and 1 or 0))) == 0) then
            goto L0031
        end
    -- 002C
    F.l1 = i16(2)
    F.l4 = i16(107)
    p2 = F.l1
    p3 = F.l4
            goto L003A
    -- 0031
    ::L0031::
    F.l4 = i16(0)
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    F.l1 = i16(RET)
    p2 = F.l1
    p3 = F.l4
    -- 003A
    ::L003A::
    ctx = {}
    RET = i16(olol_rollDice(1, 2, ctx))
    F.l2 = i16(i16((RET) * (3)))
    c4 = F.l2
    c5 = F.l2
    ctx = {}
    ctx[1] = p2
    ctx[2] = F.l2
    ctx[3] = 0
    ctx[4] = p3
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, 0, a5, ctx))
    F.l3 = i16(RET)
    if ((p3) == 0) then
            goto L005D
        end
    -- 0054
    c6 = F.l3
    ctx = {}
    RET = i16(olol_makeItem(p3, 0, 0, ctx))
    c7 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(c6, RET, ctx))
    -- 005D
    ::L005D::
    c6 = F.l3
    ctx = {}
    RET = i16(olol_testGameFlag(317, ctx))
    c7 = ((((RET) == (0)) and 1 or 0))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((c7) ~= 0) and ((((((a6) > (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L007E
        end
    -- 006F
    ctx = {}
    RET = i16(olol_setGameFlag(317, 1, ctx))
    ctx = {}
    RET = i16(olol_makeItem(186, 0, 0, ctx))
    c8 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(c6, RET, ctx))
    -- 007E
    ::L007E::
    RET = i16(c6)
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level17_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 0085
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
    RET = i16(olol_loadMonsterProperties(1, 0, 66, 100, 80, 125, 0, 0, 0, 0, 24, 0, 0, 0, 0, 0, 0, 100, 100, 100, 100, 200, 100, 100, 100, 20, 34, i16((i16((16384) | (8192))) | (0)), 5, 28, 0, 0, 0, 0, 0, 0, 0, 0, 0, 213, 224, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(5, 213, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 224, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 115, 100, 37, 80, 0, 0, 0, 10, 0, 0, 0, 0, 0, 0, 0, 100, 100, 100, 0, 200, 100, 0, 100, 20, 200, i16((16384) | (0)), 1, 68, 0, 0, 0, 0, 0, 0, 0, 0, 0, 201, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 201, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(329, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level17_ini_f1(bp, sb, ra)
    local v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v9
    local ctx = {}
    -- 012F
    v9 = M.level17_ini_sub_0012(581, 64, 192, 2, 3, 10, (bp - 8), bp, 313)
    -- 0139
    v10 = M.level17_ini_sub_0012(581, 192, 64, 2, 3, 10, (bp - 8), bp, 324)
    -- 0144
    v11 = M.level17_ini_sub_0012(420, 64, 64, 3, 3, 10, (bp - 8), bp, 334)
    -- 014E
    v12 = M.level17_ini_sub_0012(420, 192, 192, 2, 3, 10, (bp - 8), bp, 346)
    -- 015A
    v13 = M.level17_ini_sub_0012(392, 64, 64, 3, 3, 10, (bp - 8), bp, 356)
    -- 0164
    v14 = M.level17_ini_sub_0012(392, 64, 192, 3, 3, 10, (bp - 8), bp, 367)
    -- 016F
    v15 = M.level17_ini_sub_0012(519, 64, 64, 0, 3, 10, (bp - 8), bp, 377)
    -- 0179
    v16 = M.level17_ini_sub_0012(519, 192, 64, 0, 3, 10, (bp - 8), bp, 388)
    -- 0184
    v17 = M.level17_ini_sub_0012(135, 128, 128, 2, 3, 20, (bp - 8), bp, 400)
    -- 0190
    v18 = M.level17_ini_sub_0012(501, 64, 64, 0, 3, 10, (bp - 8), bp, 410)
    -- 019A
    v19 = M.level17_ini_sub_0012(501, 192, 64, 0, 3, 10, (bp - 8), bp, 421)
    -- 01A5
    v20 = M.level17_ini_sub_0012(567, 128, 128, 3, 3, 10, (bp - 8), bp, 433)
    -- 01B1
    v21 = M.level17_ini_sub_0012(186, 64, 128, 3, 3, 10, (bp - 8), bp, 444)
    -- 01BC
    v22 = M.level17_ini_sub_0012(186, 192, 64, 3, 3, 10, (bp - 8), bp, 455)
    -- 01C7
    v23 = M.level17_ini_sub_0012(187, 192, 192, 3, 3, 10, (bp - 8), bp, 467)
    -- 01D3
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 17, 715, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 17, 606, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 17, 292, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(121, 0, 0, 17, 458, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(121, 0, 0, 17, 609, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(121, 0, 0, 17, 376, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(50, 0, 0, 17, 596, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(267, 0, 0, 17, 461, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(267, 0, 0, 17, 587, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(267, 0, 0, 17, 444, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(993, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(994, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(995, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 3, -1, ctx))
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
    { name = "level17_ini_main", kind = "main", index = -1, formals = 5, frame = 3 },
    { name = "level17_ini_sub_0012", kind = "subroutine", index = 18, formals = 6, frame = 3 },
    { name = "level17_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level17_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "FOREST1",
    "LEVEL17",
    "LEVEL17.CMZ",
    "HORNET.SHP",
    "MOLDER.SHP",
    "HORNETM",
    "CHULLA",
    "HORNETD",
    "SKELWOK1",
    "SWING1",
    "TREZD1",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
