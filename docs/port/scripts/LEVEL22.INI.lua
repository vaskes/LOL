-- Lands of Lore: the script LEVEL22.INI (the pack L22.PAK)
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
function M.level22_ini_main(a1, a2, a3, a4, a5, a6, a7, a8, bp, sb, ra)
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
function M.level22_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 003F
    ctx = {}
    RET = i16(olol_setPaletteBrightness(0, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(357, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0061
        end
    -- 004C
    ctx = {}
    RET = i16(olol_loadLevelGraphics(0, 102, 12, -15536, 4500, -1, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(1, 102, 12, -15536, 4500, -1, ctx))
            goto L006B
    -- 0061
    ::L0061::
    ctx = {}
    RET = i16(olol_loadLevelGraphics(0, 102, 12, -15536, 4500, -1, ctx))
    -- 006B
    ::L006B::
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
    RET = i16(olol_loadMonsterProperties(1, 0, 160, 100, 50, 100, 0, 0, 0, 50, 0, 0, 0, 0, 0, 0, 0, 100, 100, 0, 100, 100, 100, 100, 100, 40, 200, i16((16) | (0)), 5, 80, -1, 1, i16((44) | (-32768)), 0, 0, 0, 0, 0, 0, 202, 218, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 202, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 241, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 125, 100, 43, 100, 0, 0, 0, 35, 0, 0, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 100, 100, 40, 100, 0, 5, 54, 0, 0, 0, 0, 0, 0, 0, 0, 0, 200, 244, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 200, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 244, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(258, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level22_ini_f1(bp, sb, ra)
    local ctx = {}
    -- 0109
    ctx = {}
    RET = i16(olol_createLevelItem(154, 0, 0, 22, 378, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(76, 0, 0, 22, 133, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(77, 0, 0, 22, 166, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(190, 0, 0, 22, 730, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(237, 0, 0, 22, 730, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(191, 0, 0, 22, 297, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(156, 0, 0, 22, 264, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(140, 0, 0, 22, 298, 192, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(149, 0, 0, 22, 264, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(137, 0, 0, 22, 941, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(271, 3, 0, 22, 943, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(247, 0, 0, 22, 794, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(162, 0, 0, 22, 270, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(138, 0, 0, 22, 673, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 22, 771, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(272, 3, 0, 22, 771, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 22, 455, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(137, 0, 0, 22, 520, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(26, 0, 0, 22, 271, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(148, 0, 0, 22, 226, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(148, 0, 0, 22, 98, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(247, 0, 0, 22, 98, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(137, 0, 0, 22, 3, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 22, 305, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(158, 0, 0, 22, 538, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(247, 0, 0, 22, 106, 64, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(270, 3, 0, 22, 110, 64, 64, 0, ctx))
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
    { name = "level22_ini_main", kind = "main", index = -1, formals = 8, frame = 3 },
    { name = "level22_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level22_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "YVEL1",
    "YVEL2",
    "LEVEL22",
    "LEVEL22.CMZ",
    "GRTORC.SHP",
    "CABAL.SHP",
    "YVEL1.DAT",
    "YVEL1.SHP",
    "WOKGRVL1",
    "SWING6",
    "ORC",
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
