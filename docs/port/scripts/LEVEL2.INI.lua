-- Lands of Lore: the script LEVEL2.INI (the pack L02.PAK)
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
function M.level2_ini_main(a1, a2, a3, a4, a5, a6, a7, a8, a9, bp, sb, ra)
    local F = M.frame(0)
    local c1, c2, c3, p4
    local ctx = {}
    -- 0000
    ctx = {}
    ctx[1] = a8
    ctx[2] = a9
    ctx[3] = 0
    ctx[4] = (F.l2 or 0)
    RET = i16(olol_initMonster(a1, a2, a3, a4, a5, a6, a7, ctx))
    F.l1 = i16(RET)
    c1 = F.l1
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    p4 = (F.l2 or 0)
    if ((((((3) > (RET)) and 1 or 0))) == 0) then
            goto L0024
        end
    -- 0019
    ctx = {}
    RET = i16(olol_makeItem(90, 0, 0, ctx))
    F.l2 = i16(RET)
    c2 = F.l2
    c3 = F.l2
    ctx = {}
    RET = i16(olol_giveItemToMonster(c1, F.l2, ctx))
    p4 = c3
    -- 0024
    ::L0024::
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level2_ini_f0(bp, sb, ra)
    local ctx = {}
    -- 0027
    ctx = {}
    RET = i16(olol_setPaletteBrightness(0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelGraphics(1, 1, 12, -1, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(2, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(3, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_testGameFlag(67, ctx))
    if ((RET) == 0) then
            goto L008D
        end
    -- 0041
    ctx = {}
    RET = i16(olol_loadMonsterShapes(4, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(3, 1, 100, 100, 50, 100, 0, 0, 0, 5, 0, 5, 0, 0, 0, 0, 0, 100, 100, 110, 100, 100, 100, 100, 100, 8, 15, i16((i16((16) | (0))) | (128)), 1, 26, -1, 1, i16((44) | (-32768)), 0, 0, 0, 0, 0, 0, 202, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(5, 202, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(7, 235, ctx))
            goto L00FF
    -- 008D
    ::L008D::
    ctx = {}
    RET = i16(olol_loadMonsterShapes(8, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 1, 100, 100, 55, 100, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 100, 100, 5, 20, 0, 1, 26, 0, 0, 0, 0, 0, 0, 0, 0, 0, 243, 218, 242, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(4, 1, 100, 100, 55, 100, 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 100, 100, 100, 100, 100, 100, 100, 100, 5, 20, 0, 1, 26, 0, 0, 0, 0, 0, 0, 0, 0, 0, 243, 218, 242, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 243, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(6, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 242, ctx))
    -- 00FF
    ::L00FF::
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 0, 90, 100, 35, 90, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 90, 110, 90, 100, 100, 100, 100, 100, 5, 15, 0, 1, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 201, 232, 241, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(11, 201, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(12, 232, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(13, 241, ctx))
    ctx = {}
    RET = i16(olol_loadLangFile(14, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(258, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level2_ini_f1(bp, sb, ra)
    local v5, v6, v7, v8
    local ctx = {}
    -- 0146
    v5 = M.level2_ini_main(228, 128, 128, 0, 1, 2, 2, 1, 3, (bp - 11), bp, 340)
    -- 0154
    v6 = M.level2_ini_main(165, 128, 128, 1, 1, 2, 2, 1, 3, (bp - 11), bp, 355)
    -- 0163
    v7 = M.level2_ini_main(97, 64, 64, 1, 1, 1, 2, 1, 2, (bp - 11), bp, 367)
    -- 016F
    v8 = M.level2_ini_main(97, 64, 192, 1, 1, 0, 2, 0, 0, (bp - 11), bp, 380)
    -- 017C
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(69, 128, 128, 1, 2, 0, 3, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) >= (RET)) and 1 or 0))) == 0) then
            goto L019E
        end
    -- 0193
    ctx = {}
    RET = i16(olol_createLevelItem(121, 0, 0, 2, 69, 64, 192, 0, ctx))
    -- 019E
    ::L019E::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) >= (RET)) and 1 or 0))) == 0) then
            goto L01B4
        end
    -- 01A8
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 2, 172, 64, 192, 0, ctx))
    -- 01B4
    ::L01B4::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((10) >= (RET)) and 1 or 0))) == 0) then
            goto L01C3
        end
    -- 01BE
    ctx = {}
    RET = i16(olol_setGameFlag(190, 1, ctx))
    -- 01C3
    ::L01C3::
    ctx = {}
    RET = i16(olol_setGameFlag(191, 1, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 2, 228, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(43, 0, 0, 2, 136, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(187, 1, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((i16((RET) & (1))) == 0) then
            goto L01FC
        end
    -- 01EF
    ctx = {}
    RET = i16(olol_createLevelItem(43, 0, 0, 2, 175, 192, 64, 0, ctx))
            goto L0209
    -- 01FC
    ::L01FC::
    ctx = {}
    RET = i16(olol_createLevelItem(243, 5, 0, 2, 175, 192, 64, 0, ctx))
    -- 0209
    ::L0209::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) >= (RET)) and 1 or 0))) == 0) then
            goto L0218
        end
    -- 0213
    ctx = {}
    RET = i16(olol_setGameFlag(188, 1, ctx))
    -- 0218
    ::L0218::
    ctx = {}
    RET = i16(olol_createLevelItem(267, 0, 0, 2, 69, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(267, 0, 0, 2, 194, 64, 192, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(267, 0, 0, 2, 175, 192, 192, 0, ctx))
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
    { name = "level2_ini_main", kind = "main", index = -1, formals = 9, frame = 3 },
    { name = "level2_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level2_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "ALTPAL2.PAL",
    "FOREST1",
    "LEVEL2.CMZ",
    "BOAR.SHP",
    "ORC.SHP",
    "WOKGRVL1",
    "SWING6",
    "ORC",
    "THUG.SHP",
    "WOKGRVL5",
    "MALEOOF2",
    "BOARMOVE",
    "BOARATAK",
    "BOARHIT",
    "LEVEL02",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
