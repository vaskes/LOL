-- Lands of Lore: the script LEVEL4.INI (the pack L04.PAK)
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
function M.level4_ini_main(a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, bp, sb, ra)
    local F = M.frame(0)
    local c5, p1, p2, p3, p4
    local ctx = {}
    -- 0000
    if ((((((a5) == (1)) and 1 or 0))) == 0) then
            goto L002F
        end
    -- 0006
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((i16((a8) + (1))) > (RET)) and 1 or 0))) == 0) then
            goto L001D
        end
    -- 0012
    if ((((((a9) == (90)) and 1 or 0))) == 0) then
            goto L001A
        end
    -- 0017
    F.l1 = i16(3)
    p1 = F.l1
            goto L001C
    -- 001A
    ::L001A::
    F.l1 = i16(0)
    p1 = F.l1
    -- 001C
    ::L001C::
            goto L002E
    -- 001D
    ::L001D::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((50) > (RET)) and 1 or 0))) == 0) then
            goto L002A
        end
    -- 0027
    F.l1 = i16(3)
    p2 = F.l1
            goto L002C
    -- 002A
    ::L002A::
    F.l1 = i16(0)
    p2 = F.l1
    -- 002C
    ::L002C::
    a9 = i16(0)
    -- 002E
    ::L002E::
            goto L0031
    -- 002F
    ::L002F::
    F.l1 = i16(3)
    -- 0031
    ::L0031::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L003E
        end
    -- 003B
    F.l2 = i16(1)
    p3 = F.l2
            goto L0040
    -- 003E
    ::L003E::
    F.l2 = i16(0)
    p3 = F.l2
    -- 0040
    ::L0040::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((25) > (RET)) and 1 or 0))) == 0) then
            goto L004D
        end
    -- 004A
    F.l3 = i16(2)
    p4 = F.l3
            goto L004F
    -- 004D
    ::L004D::
    F.l3 = i16(0)
    p4 = F.l3
    -- 004F
    ::L004F::
    ctx = {}
    ctx[1] = p1
    ctx[2] = p3
    ctx[3] = p4
    ctx[4] = 0
    RET = i16(olol_initMonster(a1, a2, a3, a4, a5, a6, a7, ctx))
    R[7] = i16(RET)
    if ((a9) == 0) then
            goto L006A
        end
    -- 0061
    ctx = {}
    RET = i16(olol_makeItem(a9, a10, 0, ctx))
    c5 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    -- 006A
    ::L006A::
    RET = i16(R[7])
    return RET
end

-- the function 0: the mask of the trigger 0xFFFF
function M.level4_ini_f0(bp, sb, ra)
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
    RET = i16(olol_loadDoorShapes(2, 0, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadBlockProperties(3, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(4, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterShapes(5, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_loadLevelShapes(7, 6, ctx))
    ctx = {}
    RET = i16(olol_assignLevelDecorationShape(13, ctx))
    c6 = RET
    ctx = {}
    RET = i16(olol_resetBlockShapeAssignment(RET, ctx))
    ctx = {}
    RET = i16(olol_closeLevelShapeFile(ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(1, 0, 100, 100, 50, 100, 0, 0, 0, 5, 0, 5, 0, 0, 0, 0, 0, 100, 100, 110, 100, 100, 100, 100, 100, 8, 15, i16((i16((16) | (0))) | (128)), 1, 26, -1, 1, i16((44) | (-32768)), 0, 0, 0, 0, 0, 0, 202, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 202, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 235, ctx))
    ctx = {}
    RET = i16(olol_loadMonsterProperties(2, 1, 110, 100, 55, 105, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, 100, 85, 100, 100, 100, 100, 100, 100, 20, 50, i16((i16((16) | (0))) | (128)), 5, 34, -1, 1, i16((44) | (-32768)), 0, 0, 0, 0, 0, 0, 202, 218, 235, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(8, 202, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(9, 218, ctx))
    ctx = {}
    RET = i16(olol_assignCustomSfx(10, 235, ctx))
    ctx = {}
    RET = i16(olol_loadSoundFile(269, ctx))
    return RET
end

-- the function 1: the mask of the trigger 0xFFFF
function M.level4_ini_f1(bp, sb, ra)
    local c12, c13, c17, c18, c19, c5, c7, c9, v10, v11, v14, v15, v16, v8
    local ctx = {}
    -- 0131
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c5 = RET
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c7 = i16((RET) - (1))
    v8 = M.level4_ini_main(33, 128, 128, 2, 1, c7, 7, 10, 243, c5, (bp - 12), bp, 332)
    -- 014C
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c9 = i16((RET) - (1))
    v10 = M.level4_ini_main(196, 128, 128, 3, 1, c9, 7, 10, 218, 0, (bp - 12), bp, 356)
    -- 0164
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c9 = i16((RET) - (1))
    v11 = M.level4_ini_main(137, 128, 128, 3, 1, c9, 7, 10, 218, 0, (bp - 12), bp, 380)
    -- 017C
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c12 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(68, 128, 128, 1, 1, i16((RET) - (1)), 7, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c13 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(236, 128, 128, 3, 1, i16((RET) - (1)), 7, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((51) > (RET)) and 1 or 0))) == 0) then
            goto L01CA
        end
    -- 01AE
    ctx = {}
    RET = i16(olol_rollDice(1, 4, ctx))
    c5 = RET
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c7 = i16((RET) - (1))
    v14 = M.level4_ini_main(34, 128, 128, 2, 1, c7, 7, 10, 243, c5, (bp - 12), bp, 457)
    -- 01C9
    -- 01CA
    ::L01CA::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((51) > (RET)) and 1 or 0))) == 0) then
            goto L01EC
        end
    -- 01D4
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c9 = i16((RET) - (1))
    v15 = M.level4_ini_main(228, 128, 128, 3, 1, c9, 7, 10, 218, 0, (bp - 12), bp, 491)
    -- 01EB
    -- 01EC
    ::L01EC::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((51) > (RET)) and 1 or 0))) == 0) then
            goto L020E
        end
    -- 01F6
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c9 = i16((RET) - (1))
    v16 = M.level4_ini_main(133, 128, 128, 3, 1, c9, 7, 10, 218, 0, (bp - 12), bp, 525)
    -- 020D
    -- 020E
    ::L020E::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((51) > (RET)) and 1 or 0))) == 0) then
            goto L022B
        end
    -- 0218
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c12 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(36, 128, 128, 1, 1, i16((RET) - (1)), 7, ctx))
    -- 022B
    ::L022B::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((51) > (RET)) and 1 or 0))) == 0) then
            goto L0249
        end
    -- 0235
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c12 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(204, 128, 128, 3, 1, i16((RET) - (1)), 7, ctx))
    -- 0249
    ::L0249::
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 3
    ctx[2] = 1
    ctx[3] = 2
    ctx[4] = 0
    RET = i16(olol_initMonster(44, 64, 64, 2, 1, i16((RET) - (1)), 1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(10, R[7], ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((51) > (RET)) and 1 or 0))) == 0) then
            goto L0288
        end
    -- 026D
    ctx = {}
    RET = i16(olol_rollDice(1, 8, ctx))
    c17 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 3
    ctx[2] = 1
    ctx[3] = 2
    ctx[4] = 0
    RET = i16(olol_initMonster(44, 192, 64, 2, 1, i16((RET) - (1)), 1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(11, R[7], ctx))
    -- 0288
    ::L0288::
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(44, 128, 192, 2, 2, 0, 1, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setGlobalScriptVar(12, R[7], ctx))
    ctx = {}
    RET = i16(olol_makeItem(243, 6, 0, ctx))
    c18 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_makeItem(30, 1, 0, ctx))
    c19 = RET
    ctx = {}
    RET = i16(olol_giveItemToMonster(R[7], RET, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(166, 0, 0, 4, 41, 192, 64, 0, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(217, 0, 0, 4, 260, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 4, 260, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(248, 0, 0, 4, 260, 128, 0, 8, ctx))
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 4, 135, 128, 128, 0, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((11) > (RET)) and 1 or 0))) == 0) then
            goto L0303
        end
    -- 02F7
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 4, 65, 128, 128, 0, ctx))
    -- 0303
    ::L0303::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((11) > (RET)) and 1 or 0))) == 0) then
            goto L0319
        end
    -- 030D
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 4, 76, 128, 128, 0, ctx))
    -- 0319
    ::L0319::
    ctx = {}
    RET = i16(olol_rollDice(1, 100, ctx))
    if ((((((11) > (RET)) and 1 or 0))) == 0) then
            goto L032F
        end
    -- 0323
    ctx = {}
    RET = i16(olol_createLevelItem(99, 0, 0, 4, 68, 128, 128, 0, ctx))
    -- 032F
    ::L032F::
    ctx = {}
    RET = i16(olol_setWallType(992, 1, 0, ctx))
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
    { name = "level4_ini_main", kind = "main", index = -1, formals = 10, frame = 3 },
    { name = "level4_ini_f0", kind = "function", index = 0, formals = 0, frame = 3 },
    { name = "level4_ini_f1", kind = "function", index = 1, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
    "MANOR",
    "LEVEL04",
    "MANRDOOR.SHP",
    "LEVEL4.CMZ",
    "ORC.SHP",
    "ORCLDR.SHP",
    "MANOR.DAT",
    "MANOR.SHP",
    "WOKGRVL1",
    "SWING6",
    "ORC",
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 65535,
    [1] = 65535,
}

return M
