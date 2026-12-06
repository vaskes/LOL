-- The runner of the translation of the scripts of the game.
--
-- The oracle of the scripts (the interpreter of the port, the tool
-- lolcore/tools/check_emc_trace.cpp) writes the trace of the calls of the
-- engine for the same runs.  The two traces have to be the same, word for
-- word: that is the gate of the translation.
--
-- Usage:
--   lua emc_trace.lua <the file of the runs> <the directory of the
--                       translations> <the module of the stubs>

local scenario_path = arg[1]
local scripts_dir = arg[2]
local stubs_path = arg[3]

if not scenario_path or not scripts_dir or not stubs_path then
    io.stderr:write("usage: emc_trace.lua <the file of the runs> <the directory> <the stubs>\n")
    os.exit(2)
end

local stubs = dofile(stubs_path)
local out = io.stdout

-- the trace of one call of the engine
local function trace(id, name, args, n)
    out:write(string.format("CALL %d %s", id, name))
    for i = 1, n do
        out:write(string.format(" %d", args[i]))
    end
    out:write("\n")
end

stubs.set_trace(trace)

-- the value of the EMC: the integer of 16 bits
local function i16(v)
    v = v % 65536
    if v >= 32768 then
        v = v - 65536
    end
    return v
end

local modules = {}

local function module_of(name)
    if not modules[name] then
        modules[name] = dofile(scripts_dir .. "/" .. name .. ".lua")
    end
    return modules[name]
end

local function entry_of(mod, func)
    for _, entry in ipairs(mod.entries) do
        if entry.kind == "function" and entry.index == func then
            return entry
        end
    end
    return nil
end

for line in io.lines(scenario_path) do
    local script, func, flags = line:match("^(%S+)%s+(%d+)%s+(%d+)")
    if script then
        func = tonumber(func)
        flags = tonumber(flags)
        out:write(string.format("SCRIPT %s\n", script))
        out:write(string.format("FUNC %d\n", func))

        local mod = module_of(script)
        mod.reset(true)
        stubs.reset_calls()
        mod.R[0] = i16(flags)
        mod.R[1] = 1
        for i = 2, 8 do
            mod.R[i] = 0
        end

        local entry = entry_of(mod, func)
        if not entry then
            out:write(string.format("ERROR the function %d is not in the script\n", func))
        else
            local args = {}
            for i = 1, entry.formals do
                args[i] = 0
            end
            -- the frame of the call: the frame pointer of the entry, the
            -- frame pointer that was saved and the address of the return
            for i = 1, entry.frame do
                args[entry.formals + i] = 0
            end
            args[entry.formals + 1] = 101
            local ok, err = pcall(mod[entry.name], table.unpack(args))
            if not ok then
                local message = tostring(err)
                if message:match("HALT") then
                    -- The call of the engine has stopped the script: the
                    -- interpreter of the EMC stops the script there, and
                    -- the value of the call is the value of the last call,
                    -- the way the interpreter of the EMC keeps it.
                    mod.set_ret(stubs.halted_value())
                elseif message:match("STOP") then
                    out:write(string.format("STOP calls=%d\n", stubs.calls()))
                    -- the call that broke the cap of the calls returns zero
                    -- in the EMC, and the interpreter keeps that value: the
                    -- translation has to agree with the oracle on it
                    mod.set_ret(0)
                else
                    out:write(string.format("ERROR %s\n", message))
                end
            end
        end

        out:write(string.format("END ret=%d regs=%d,%d,%d,%d,%d,%d,%d,%d\n", mod.ret(),
                                mod.R[0], mod.R[1], mod.R[2], mod.R[3], mod.R[4],
                                mod.R[5], mod.R[6], mod.R[7]))
    end
end
