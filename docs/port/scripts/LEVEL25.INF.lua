-- Lands of Lore: the script LEVEL25.INF (the pack L25.PAK)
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
function M.level25_inf_main(a1, a2, a3, bp, sb, ra)
    local c1
    local ctx = {}
    -- 0000
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0012
        end
    -- 0006
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 0012
    ::L0012::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0028
        end
    -- 0017
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_delay(90, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c1 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
    -- 0028
    ::L0028::
    return RET
end

-- the subroutine at 0029
function M.level25_inf_sub_0029(a1, a2, a3, a4, a5, a6, bp, sb, ra)
    local ctx = {}
    -- 0029
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0038
        end
    -- 002F
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0038
    ::L0038::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0057
        end
    -- 0042
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    ctx[6] = a1
    ctx[7] = a2
    ctx[8] = a3
    ctx[9] = a4
    ctx[10] = a5
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a2, ctx))
            goto L0070
    -- 0057
    ::L0057::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L006B
        end
    -- 005C
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a6, ctx))
            goto L0070
    -- 006B
    ::L006B::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 0070
    ::L0070::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level25_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 0072
    ctx = {}
    RET = i16(olol_testGameFlag(46, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0081
        end
    -- 007A
    ctx = {}
    RET = i16(olol_pitDrop(1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(46, 0, ctx))
    -- 0081
    ::L0081::
    ctx = {}
    RET = i16(olol_setMusicTrack(268, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((180) * (60)), ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level25_inf_f1025(bp, sb, ra)
    local c2, c3, c4
    local ctx = {}
    -- 008E
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c2 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(896, 192, 192, 0, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c3 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(672, 64, 192, 2, 1, i16((RET) - (1)), 4, ctx))
    ctx = {}
    RET = i16(olol_rollDice(1, 6, ctx))
    c4 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    RET = i16(olol_initMonster(196, 64, 192, 2, 1, i16((RET) - (1)), 4, ctx))
    return RET
end

-- the function 325: the mask of the trigger 0x0083
function M.level25_inf_f325(bp, sb, ra)
    local v5
    local ctx = {}
    -- 00CA
    v5 = M.level25_inf_sub_0029(325, 293, 2, 23, 293, 0, (bp - 8), bp, 213)
    -- 00D5
    return RET
end

-- the function 771: the mask of the trigger 0x0083
function M.level25_inf_f771(bp, sb, ra)
    local c6, v7
    local ctx = {}
    -- 00D8
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c6 = RET
    v7 = M.level25_inf_main(771, 23, 801, (bp - 6), bp, 225)
    -- 00E1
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
    { name = "level25_inf_main", kind = "main", index = -1, formals = 3, frame = 3 },
    { name = "level25_inf_sub_0029", kind = "subroutine", index = 41, formals = 6, frame = 3 },
    { name = "level25_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level25_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level25_inf_f325", kind = "function", index = 325, formals = 0, frame = 3 },
    { name = "level25_inf_f771", kind = "function", index = 771, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [1024] = 65535,
    [1025] = 65535,
    [325] = 131,
    [771] = 131,
}

return M
