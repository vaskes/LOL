-- The script of the gate of the stop of the script.
--
-- The engine asks the script to stop by setting the instruction pointer of
-- the script to zero: the call of the level does it.  The interpreter of the
-- EMC stops the script there, and the runtime of the scripts in Lua has to
-- stop it as well.  The rest of the script would run with the state of the
-- game that the call has changed (the level of the game is another one), and
-- the game would break.
--
-- The script calls the engine and then it calls it again.  The second call
-- must not happen: the script has stopped at the first one.

local M = {}

local R = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
local RET = 0

-- the value of the EMC: the integer of 16 bits
local function i16(v)
    v = v % 65536
    if v >= 32768 then
        v = v - 65536
    end
    return v
end

-- the entry of the code: it calls the engine and then it calls it again
function M.halt_entry(bp, sb, ra)
    local ctx = {}
    -- the call of the level: the engine stops the script here
    RET = i16(olol_loadNewLevel(1, 2, 3, ctx))
    -- the call below must not happen: the script has stopped
    RET = i16(olol_suspendMonster(2, ctx))
    return RET
end

-- the state of the script: the registers and the value of the last call
M.R = R

function M.reset(clear)
    for i = 0, 29 do
        R[i] = 0
    end
    RET = 0
end

-- the value of the last call
function M.ret()
    return RET
end

-- the value of the last call, set from outside
function M.set_ret(v)
    RET = i16(v)
end

-- the entries of the code: the function of the table ORDR
M.entries = {
    { name = "halt_entry", kind = "function", index = 0, formals = 0, frame = 3 }
}

return M
