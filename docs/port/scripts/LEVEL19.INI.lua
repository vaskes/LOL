-- Lands of Lore: the script LEVEL19.INI (the pack L19.PAK)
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
function M.level19_ini_main(a1, a2, a3, a4, a5, a6, bp, sb, ra)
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
function M.level19_ini_sub_000C(a1, a2, a3, a4, a5, a6, bp, sb, ra)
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

-- the subroutine at 002F
function M.level19_ini_sub_002F(a1, a2, a3, bp, sb, ra)
    local ctx = {}
    -- 002F
    ctx = {}
    RET = i16(olol_setWallType(R[7], 0, a1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(R[7], 1, a2, ctx))
    ctx = {}
    RET = i16(olol_setWallType(R[7], 2, a3, ctx))
    R[7] = i16(i16((R[7]) + (1)))
    return RET
end

-- the subroutine at 0043
function M.level19_ini_sub_0043(a1, bp, sb, ra)
    local F = M.frame(67)
    local c3, c4, c5, c6, c7, c8, c9
    local ctx = {}
    -- 0043
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(17, 992, ctx))
    ctx = {}
    RET = i16(olol_getWallType(1011, a1, ctx))
    F.l1 = i16(RET)
    c3 = F.l1
    ctx = {}
    RET = i16(olol_getWallType(992, 0, ctx))
    F.l2 = i16(RET)
    c4 = F.l2
    ctx = {}
    RET = i16(olol_getWallType(992, 1, ctx))
    F.l3 = i16(RET)
    c5 = F.l3
    ctx = {}
    RET = i16(olol_getWallType(992, 2, ctx))
    F.l4 = i16(RET)
    c6 = F.l4
    c7 = F.l4
    ctx = {}
    RET = i16(olol_createLevelItem(c3, 0, 0, 19, c4, c5, F.l4, 0, ctx))
    F.l5 = i16(RET)
    c8 = F.l5
    c9 = F.l5
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(i16((18) + (a1)), F.l5, ctx))
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(22, c9, ctx))
    ctx = {}
    RET = i16(olol_setWallType(992, 3, a1, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, 70, ctx))
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level19_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 0088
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
    RET = i16(olol_loadMonsterProperties(1, 0, 130, 100, 60, 100, 100, 50, 100, 0, 10, 0, 0, 0, 0, 0, 0, 50, 50, 50, 50, 50, 50, 50, 200, 50, 90, i16((i16((i16((-16384) | (4096))) | (0))) | (2048)), 0, 74, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 228, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 228, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 100, 100, 65, 100, 75, 25, 100, 64, 0, 0, 0, 0, 0, 0, 0, 50, 50, 50, 50, 50, 50, 50, 200, 40, 150, i16((i16((i16((i16((i16((-16384) | (8192))) | (16))) | (4096))) | (0))) | (2048)), 1, 89, -1, 3, i16((12) | (-32768)), 4, i16((12) | (-32768)), 0, 0, 0, 0, -1, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(290, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level19_ini_f1(bp, sb, ra)
    local v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v30, v31, v32
    local ctx = {}
    -- 0142
    v10 = M.level19_ini_sub_000C(116, 192, 64, 3, 0, 3, (bp - 8), bp, 331)
    -- 014B
    v11 = M.level19_ini_sub_000C(116, 192, 192, 3, 1, 3, (bp - 8), bp, 342)
    -- 0156
    v12 = M.level19_ini_main(147, 64, 192, 0, 0, 3, (bp - 8), bp, 353)
    -- 0161
    v13 = M.level19_ini_main(147, 192, 192, 0, 1, 3, (bp - 8), bp, 365)
    -- 016D
    R[7] = i16(992)
    v14 = M.level19_ini_sub_002F(37, 192, 64, (bp - 5), bp, 375)
    -- 0177
    v15 = M.level19_ini_sub_002F(38, 64, 64, (bp - 5), bp, 381)
    -- 017D
    v16 = M.level19_ini_sub_002F(38, 192, 64, (bp - 5), bp, 388)
    -- 0184
    v17 = M.level19_ini_sub_002F(39, 64, 64, (bp - 5), bp, 394)
    -- 018A
    v18 = M.level19_ini_sub_002F(39, 64, 192, (bp - 5), bp, 401)
    -- 0191
    v19 = M.level19_ini_sub_002F(71, 64, 64, (bp - 5), bp, 407)
    -- 0197
    v20 = M.level19_ini_sub_002F(71, 64, 192, (bp - 5), bp, 414)
    -- 019E
    v21 = M.level19_ini_sub_002F(103, 64, 64, (bp - 5), bp, 420)
    -- 01A4
    v22 = M.level19_ini_sub_002F(103, 64, 192, (bp - 5), bp, 427)
    -- 01AB
    v23 = M.level19_ini_sub_002F(102, 192, 192, (bp - 5), bp, 435)
    -- 01B3
    v24 = M.level19_ini_sub_002F(102, 64, 192, (bp - 5), bp, 442)
    -- 01BA
    v25 = M.level19_ini_sub_002F(101, 192, 192, (bp - 5), bp, 450)
    -- 01C2
    v26 = M.level19_ini_sub_002F(101, 64, 192, (bp - 5), bp, 457)
    -- 01C9
    v27 = M.level19_ini_sub_002F(101, 64, 64, (bp - 5), bp, 463)
    -- 01CF
    v28 = M.level19_ini_sub_002F(69, 64, 192, (bp - 5), bp, 470)
    -- 01D6
    v29 = M.level19_ini_sub_002F(69, 64, 64, (bp - 5), bp, 476)
    -- 01DC
    v30 = M.level19_ini_sub_002F(37, 64, 192, (bp - 5), bp, 483)
    -- 01E3
    v31 = M.level19_ini_sub_002F(37, 64, 64, (bp - 5), bp, 489)
    -- 01E9
    v32 = M.level19_ini_sub_0043(0, (bp - 3), bp, 493)
    -- 01ED
    ctx = {}
    RET = i16(olol_createLevelItem(16, 0, 0, 19, 38, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(17, 0, 0, 19, 69, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(18, 0, 0, 19, 102, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(19, 6, 0, 19, 71, 64, 64, 0, ctx))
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
    { name = "level19_ini_main", kind = "main", index = -1, formals = 6, frame = 3 },
    { name = "level19_ini_sub_000C", kind = "subroutine", index = 12, formals = 6, frame = 3 },
    { name = "level19_ini_sub_002F", kind = "subroutine", index = 47, formals = 3, frame = 3 },
    { name = "level19_ini_sub_0043", kind = "subroutine", index = 67, formals = 1, frame = 3 },
    { name = "level19_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level19_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "TOWER1",
    "LEVEL19",
    "TOW1DOOR.SHP",
    "LEVEL19.CMZ",
    "APARITIN.SHP",
    "WRAITH.SHP",
    "WIND3",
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
