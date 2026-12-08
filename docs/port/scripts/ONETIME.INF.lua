-- Lands of Lore: the script ONETIME.INF (the pack STARTUP.PAK)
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
function M.onetime_inf_main(bp, sb, ra)
end

-- the function 0: the mask of the trigger 0x0000
function M.onetime_inf_f0(bp, sb, ra)
    local F = M.frame(1)
    local ctx = {}
    -- 0001
    ctx = {}
    RET = i16(olol_allocItemPropertiesBuffer(285, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(0, 16517, 0, 0, 255, 0, 0, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(1, 16630, 6, 0, 25, 8, 1, 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(2, 16518, 6, 0, 2, 10, 1, 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(3, 16518, 12, 0, 2, 15, 4, 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(4, 16519, 9, 0, 2, 15, 1, 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(5, 16963, 8, 0, 2, 10, 1, 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(6, 16963, 8, 0, 2, 10, 1, 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(7, 16966, 10, 0, 2, 10, 1, 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(8, 16967, 11, 0, 2, 22, 1, 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(9, 16744, 0, 0, 5, 35, 4, 0, i16((4096) | (16384)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(10, 16828, 1, 0, 27, 25, 3, 0, i16((4096) | (16384)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(11, 16829, 2, 0, 2, 15, 1, 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(12, 16942, 5, 0, 23, 25, i16(shl((1), (7))), 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(13, 16945, 4, 0, 26, 0, i16(shl((1), (7))), 0, i16((4096) | (16384)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(14, 16946, 3, 0, 25, 10, i16(shl((1), (7))), 0, 4096, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(15, 16945, 4, 0, 2, 15, i16(shl((1), (7))), 0, i16((4096) | (16384)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(20, 16948, 121, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(21, 16950, 123, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(22, 16949, 122, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(23, 16951, 124, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(24, 16520, 23, 5, 11, 4, 40, 0, i16((8) | (1024)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(25, 16521, 23, 5, 11, 4, 0, 0, i16((8) | (1024)), 30, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(26, 16525, 23, 5, 11, 4, 56, 0, i16((8) | (1024)), 500, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(27, 16526, 23, 5, 11, 4, 60, 0, i16((8) | (1024)), 560, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(28, 16528, 9, 5, 0, 7, 0, 0, i16((8) | (2)), 30, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(29, 16529, 1, 5, 0, 10, 0, 0, i16((8) | (2)), 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(30, 16530, 1, 5, 0, 10, 0, 0, i16((8) | (2)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(31, 16531, 1, 5, 0, 11, 0, 0, i16((8) | (2)), 75, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(32, 16532, 1, 5, 0, 11, 0, 0, i16((8) | (2)), 75, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(33, 16535, 1, 5, 0, 16, 0, 0, i16((8) | (2)), 80, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(34, 16536, 1, 5, 0, 15, 0, 0, i16((8) | (2)), 90, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(35, 16537, 25, 5, 11, 2, 10, 0, i16((8) | (1024)), 100, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(36, 16538, 25, 5, 11, 2, 10, 0, i16((8) | (1024)), 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(37, 16539, 25, 5, 11, 2, 11, 0, i16((8) | (1024)), 120, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(38, 16543, 25, 5, 11, 2, 15, 0, i16((8) | (1024)), 160, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(39, 16544, 23, 5, 11, 4, 15, 0, i16((8) | (1024)), 250, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(40, 16545, 23, 5, 11, 3, 15, 0, i16((8) | (1024)), 500, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(41, 16546, 23, 5, 11, 4, 17, 0, i16((8) | (1024)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(42, 16550, 23, 5, 11, 4, 23, 0, i16((8) | (1024)), 500, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(43, 16551, 7, 5, 0, 4, 1, 0, i16((i16((i16((8) | (2))) | (2048))) | (4096)), 5, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(44, 16552, 7, 5, 0, 10, 1, 0, i16((i16((i16((8) | (2))) | (2048))) | (4096)), 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(45, 16553, 7, 5, 0, 5, 1, 25, i16((i16((i16((8) | (2))) | (2048))) | (4096)), 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(46, 16554, 7, 5, 0, 6, 1, 0, i16((i16((i16((8) | (2))) | (2048))) | (4096)), 15, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(47, 16555, 7, 5, 0, 7, 1, 0, i16((i16((i16((8) | (2))) | (2048))) | (4096)), 20, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(48, 16556, 7, 5, 0, 8, 1, 0, i16((i16((i16((8) | (2))) | (2048))) | (4096)), 25, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(49, 16557, 7, 5, 0, 9, 1, 0, i16((i16((i16((8) | (2))) | (2048))) | (4096)), 35, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(50, 16558, 7, 5, 0, 12, 1, 0, i16((i16((i16((8) | (2))) | (2048))) | (4096)), 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(51, 16559, 53, 5, 0, 45, 1, 0, i16((i16((i16((i16((8) | (2))) | (2048))) | (4096))) | (4)), 3000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(52, 16560, 8, 5, 0, 30, 0, 0, i16((8) | (2)), 175, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(53, 16561, 8, 5, 0, 30, 0, 0, i16((8) | (2)), 350, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(54, 16562, 8, 5, 0, 30, 0, 0, i16((8) | (2)), 100, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(55, 16564, 8, 5, 0, 36, 0, 0, i16((8) | (2)), 225, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(56, 16565, 8, 5, 0, 39, 0, 0, i16((8) | (2)), 275, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(57, 16566, 8, 5, 0, 42, 0, 0, i16((8) | (2)), 325, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(58, 16567, 8, 5, 0, 45, 0, 0, i16((8) | (2)), 375, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(59, 16568, 56, 5, 0, 15, 2, 0, i16((8) | (2)), 25, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(60, 16569, 56, 5, 0, 40, 2, 0, i16((8) | (2)), 100, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(61, 16570, 56, 5, 0, 44, 2, 0, i16((8) | (2)), 125, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(62, 16571, 56, 5, 0, 48, 2, 0, i16((8) | (2)), 150, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(63, 16572, 56, 5, 0, 52, 2, 0, i16((8) | (2)), 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(64, 16573, 56, 5, 0, 56, 2, 0, i16((8) | (2)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(65, 16574, 56, 5, 0, 60, 2, 0, i16((8) | (2)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(66, 16575, 25, 5, 11, 2, 20, 0, i16((8) | (1024)), 175, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(67, 16576, 25, 5, 11, 2, 22, 0, i16((8) | (1024)), 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(68, 16577, 25, 5, 11, 2, 24, 0, i16((8) | (1024)), 225, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(69, 16580, 25, 5, 11, 2, 30, 0, i16((8) | (1024)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(70, 16581, 6, 5, 0, 40, 1, 0, i16((8) | (2)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(71, 16584, 6, 5, 0, 48, 1, 0, i16((8) | (2)), 350, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(72, 16585, 6, 5, 0, 52, 1, 0, i16((8) | (2)), 425, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(73, 16586, 6, 5, 0, 56, 1, 0, i16((8) | (2)), 475, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(74, 16587, 6, 5, 0, 60, 1, 0, i16((8) | (2)), 550, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(75, 16588, 13, 5, 0, 40, 0, 0, i16((8) | (2)), 250, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(76, 16589, 13, 5, 0, 44, 0, 0, i16((8) | (2)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(77, 16591, 13, 5, 0, 52, 0, 0, i16((8) | (2)), 125, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(78, 16593, 13, 5, 0, 60, 0, 0, i16((8) | (2)), 450, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(79, 16594, 38, 0, 255, 0, 0, 0, 2, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(80, 16595, 38, 0, 255, 0, 0, 0, 2, 5, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(16, 16597, 38, 0, 255, 0, 0, 0, 2, 8, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(81, 16598, 5, 5, 0, 20, 1, 0, i16((8) | (2)), 125, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(82, 16599, 45, 5, 0, 20, 1, 0, i16((8) | (2)), 250, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(83, 16600, 44, 5, 0, 20, 1, 5, i16((8) | (2)), 150, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(84, 16601, 47, 5, 0, 22, 1, 0, i16((8) | (2)), 175, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(85, 16602, 46, 5, 0, 27, 1, 0, i16((8) | (2)), 175, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(86, 16603, 44, 5, 0, 27, 1, 0, i16((8) | (2)), 175, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(87, 16604, 45, 5, 0, 24, 1, 0, i16((8) | (2)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(88, 16605, 46, 5, 0, 26, 1, 0, i16((8) | (2)), 250, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(89, 16607, 44, 5, 0, 30, 1, 0, i16((8) | (2)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(90, 16608, 2, 5, 0, 13, 2, 0, i16((8) | (2)), 40, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(91, 16609, 2, 5, 0, 16, 2, 1, i16((8) | (2)), 55, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(92, 16610, 2, 5, 0, 17, 2, 0, i16((8) | (2)), 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(93, 16612, 3, 5, 0, 16, 1, 3, i16((8) | (2)), 60, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(94, 16613, 3, 5, 0, 16, 1, 3, i16((8) | (2)), 150, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(95, 16614, 3, 5, 0, 18, 1, 3, i16((8) | (2)), 75, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(96, 16615, 3, 5, 0, 20, 1, 3, i16((8) | (2)), 90, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(97, 16616, 3, 5, 0, 23, 1, 3, i16((8) | (2)), 105, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(98, 16617, 55, 5, 2, 2, 2, 0, 8, 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(99, 16618, 35, 5, 2, 2, 2, 0, 8, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(100, 16619, 35, 5, 2, 3, 2, 0, 8, 1, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(101, 16621, 35, 5, 2, 3, 2, 0, 8, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(102, 16622, 4, 5, 0, 12, 0, 0, i16((8) | (2)), 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(103, 16625, 4, 5, 0, 13, 0, 13, i16((8) | (2)), 150, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(104, 16626, 4, 5, 0, 13, 0, 3, i16((8) | (2)), 150, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(105, 16627, 4, 5, 0, 14, 0, 3, i16((8) | (2)), 100, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(18, 16628, 4, 5, 0, 16, 0, 3, i16((8) | (2)), 125, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(106, 16629, 4, 5, 0, 17, 0, 3, i16((8) | (2)), 150, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(107, 16631, 4, 5, 0, 15, 0, 0, i16((8) | (2)), 20, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(108, 16633, 11, 5, 0, 10, 2, 5, 8, 25, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(109, 16635, 11, 5, 0, 10, 2, 5, 8, 5, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(110, 16636, 11, 5, 0, 11, 2, 5, 8, 35, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(111, 16637, 11, 5, 0, 12, 2, 5, 8, 45, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(112, 16638, 11, 5, 0, 13, 2, 5, 8, 55, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(113, 16639, 11, 5, 0, 14, 2, 5, 8, 65, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(114, 16640, 11, 5, 0, 15, 2, 5, 8, 150, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(115, 16641, 10, 5, 11, 5, 7, 0, i16((8) | (2)), 15, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(116, 16642, 10, 5, 11, 5, 8, 0, i16((8) | (2)), 20, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(117, 16643, 10, 5, 11, 5, 9, 0, i16((8) | (2)), 25, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(118, 16644, 10, 5, 11, 5, 10, 0, i16((8) | (2)), 30, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(119, 16645, 10, 5, 11, 5, 11, 0, i16((8) | (2)), 35, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(120, 16646, 10, 5, 11, 5, 12, 0, i16((8) | (2)), 75, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(121, 16648, 36, 5, 0, 2, 2, 0, 8, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(122, 16649, 36, 5, 0, 5, 2, 0, 8, 25, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(123, 16650, 36, 5, 0, 10, 2, 0, 8, 1000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(124, 16651, 12, 5, 0, 30, 0, 0, i16((8) | (2)), 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(125, 16653, 12, 5, 0, 36, 0, 0, i16((8) | (2)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(126, 16654, 12, 5, 0, 39, 0, 3, i16((8) | (2)), 450, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(127, 16655, 12, 5, 0, 42, 0, 0, i16((8) | (2)), 125, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(128, 16656, 12, 5, 0, 45, 0, 0, i16((8) | (2)), 500, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(129, 16657, 32, 256, 1, 0, 0, 5, 16, 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(130, 16659, 32, 256, 1, 0, 0, 7, 16, 75, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(131, 16661, 19, 10, 1, 0, 0, 5, 16, 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(132, 16663, 19, 10, 1, 0, 0, 6, 16, 100, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(133, 16664, 19, 10, 1, 0, 0, 7, 16, 15, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(134, 16666, 17, 32, 1, 0, 0, 30, i16((16) | (2)), 100, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(135, 16668, 78, 32, 1, 0, 0, 40, i16((16) | (2)), 125, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(136, 16669, 78, 32, 1, 0, 0, 45, i16((16) | (2)), 100, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(137, 16671, 14, 32, 1, 0, 0, 4, 16, 5, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(138, 16672, 14, 32, 1, 0, 0, 5, 16, 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(139, 16673, 14, 32, 1, 0, 0, 7, 16, 100, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(140, 16674, 22, 16, 1, 0, 0, 10, i16((16) | (2)), 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(141, 16675, 22, 16, 1, 0, 0, 10, i16((16) | (2)), 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(142, 16676, 22, 16, 1, 0, 0, 10, i16((16) | (2)), 5, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(143, 16677, 22, 16, 1, 0, 0, 15, i16((16) | (2)), 25, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(144, 16678, 22, 16, 1, 0, 0, 20, i16((16) | (2)), 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(145, 16679, 22, 16, 1, 0, 0, 5, i16((16) | (2)), 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(17, 16680, 22, 16, 1, 0, 0, 8, i16((16) | (2)), 15, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(146, 16681, 22, 16, 1, 0, 0, 7, i16((16) | (2)), 150, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(147, 16682, 22, 16, 1, 0, 0, 12, i16((16) | (2)), 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(148, 16683, 22, 16, 1, 0, 0, 11, i16((16) | (2)), 30, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(149, 16684, 39, 10, 1, 0, 0, 12, i16((16) | (2)), 35, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(150, 16685, 39, 10, 1, 0, 0, 14, i16((16) | (2)), 500, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(151, 16686, 20, 10, 1, 0, 0, 15, i16((16) | (2)), 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(152, 16687, 20, 10, 1, 0, 0, 25, i16((16) | (2)), 75, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(153, 16688, 15, 32, 1, 0, 0, 10, 16, 20, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(154, 16689, 110, 32, 1, 0, 0, 13, 16, 125, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(155, 16690, 15, 32, 1, 0, 0, 15, 16, 25, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(156, 16693, 18, 32, 1, 0, 0, 40, i16((16) | (2)), 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(157, 16694, 79, 32, 1, 0, 0, 40, i16((16) | (2)), 400, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(158, 16695, 79, 32, 1, 0, 0, 50, i16((16) | (2)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(159, 16696, 79, 32, 1, 0, 0, 50, i16((16) | (2)), 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(160, 16697, 79, 32, 1, 0, 0, 60, i16((16) | (2)), 400, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(161, 16698, 33, 256, 1, 0, 0, 0, 16, 100, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(162, 16699, 33, 256, 1, 0, 0, 1, 16, 5, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(163, 16701, 16, 32, 1, 0, 0, 20, i16((16) | (2)), 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(164, 16702, 77, 32, 1, 0, 0, 23, i16((16) | (2)), 60, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(165, 16703, 77, 32, 1, 0, 0, 28, i16((16) | (2)), 75, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(166, 16710, 59, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(167, 16711, 58, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(168, 16712, 60, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(169, 16713, 62, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(170, 16714, 61, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(171, 16715, 63, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(172, 16716, 85, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(173, 16717, 62, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(174, 16718, 62, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(175, 16719, 62, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(176, 16720, 62, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(177, 16721, 62, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(178, 16791, 115, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(179, 16792, 101, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(180, 16793, 99, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(181, 16794, 100, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(182, 16795, 117, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(183, 16796, 75, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(184, 16797, 74, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(185, 16709, 29, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(186, 16713, 64, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(187, 16830, 65, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(188, 16831, 101, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(189, 16832, 102, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(190, 16833, 119, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(191, 16834, 120, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(192, 16824, 86, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(193, 16824, 87, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(194, 16824, 88, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(195, 16824, 89, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(196, 16824, 90, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(197, 16824, 91, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(198, 16799, 41, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(200, 16819, 41, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(199, 16820, 41, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(201, 16818, 41, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(202, 16947, 83, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(203, 16952, 125, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(204, 16953, 126, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(205, 16954, 127, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(206, 16956, 61, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(207, 16959, 61, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(208, 16955, 118, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(209, 16964, 74, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(210, 16965, 75, 0, 255, 1, 0, 0, i16((4) | (256)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(211, 16753, 106, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(212, 16807, 107, 0, 32, 4, 16, 0, i16((1) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(213, 16808, 108, 0, 32, 4, 16, 0, i16((1) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(214, 16809, 109, 0, 32, 4, 16, 0, i16((1) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(215, 16821, 114, 0, 30, 0, 0, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(216, 16722, 30, 0, 4, 4, 16, 0, i16((1) | (32)), 20, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(217, 16724, 43, 0, 4, 1, 6, 0, i16((1) | (32)), 5, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(218, 16725, 42, 0, 4, 2, 6, 0, i16((1) | (32)), 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(219, 16804, 104, 64, 31, 0, 0, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(220, 16743, 105, 64, 31, 0, 0, 0, i16((4) | (1)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(221, 16805, 103, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(222, 16736, 49, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(223, 16737, 48, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(224, 16756, 81, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(225, 16741, 116, 1536, 255, 0, 0, 0, 4, 100, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(226, 16802, 82, 1536, 1, 0, 0, 5, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(227, 16827, 82, 1536, 255, 0, 0, 0, 4, 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(228, 16742, 82, 1536, 255, 0, 0, 0, 4, 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(229, 16957, 129, 1536, 255, 0, 0, 0, 4, 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(230, 16958, 129, 1536, 255, 0, 0, 0, 4, 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(231, 16634, 84, 0, 20, 9, 0, 0, i16((1) | (4)), 150, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(232, 16838, 28, 0, 20, 3, 0, 0, 1, 300, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(19, 16840, 27, 0, 20, 5, 0, 0, i16((1) | (4)), 1000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(233, 16839, 28, 5, 20, 6, 0, 0, 1, 1000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(234, 16728, 34, 0, 14, 2, 0, 0, i16((1) | (4)), 1000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(235, 16729, 34, 0, 14, 6, 0, 0, i16((1) | (4)), 1000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(236, 16730, 34, 0, 14, 3, 0, 0, i16((1) | (4)), 1000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(237, 16731, 34, 0, 14, 4, 0, 0, i16((1) | (4)), 1000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(238, 16732, 34, 0, 14, 5, 0, 0, i16((1) | (4)), 1000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(239, 16733, 34, 0, 14, 7, 0, 0, i16((1) | (4)), 1000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(240, 16747, 34, 0, 12, i16((16486) & (255)), i16(asr((i16((16486) & (-256))), (8))), 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(241, 16754, 34, 0, 17, 0, 0, 0, i16((1) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(242, 16751, 67, 0, 12, i16((16758) & (255)), i16(asr((i16((16758) & (-256))), (8))), 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(243, 16738, 45, 0, 9, 0, 0, 0, i16((128) | (64)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(244, 16726, 40, 0, 12, i16((16760) & (255)), i16(asr((i16((16760) & (-256))), (8))), 0, i16((1) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(245, 16735, 37, 0, 255, 0, 0, 0, 4, 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(246, 16739, 54, 0, 15, 255, 1, 0, i16((i16((1) | (32))) | (4)), 3000, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(247, 16740, 0, 0, 13, 0, 0, 0, i16((4) | (128)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(248, 16745, 31, 0, 8, 0, 0, 0, 1, 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(249, 16746, 44, 0, 10, 0, 0, 0, i16((i16((4) | (64))) | (128)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(250, 16706, 50, 5, 2, 2, 2, 0, 8, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(251, 16707, 51, 5, 2, 2, 2, 0, 8, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(252, 16708, 52, 5, 2, 2, 2, 0, 8, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(253, 16755, 24, 15, 2, 2, 2, 0, i16((8) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(254, 16811, 98, 5, 28, 0, 0, 5, i16((8) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(255, 16812, 96, 5, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(256, 16751, 67, 0, 12, i16((16758) & (255)), i16(asr((i16((16758) & (-256))), (8))), 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(257, 16751, 67, 0, 12, i16((16500) & (255)), i16(asr((i16((16500) & (-256))), (8))), 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(258, 16752, 67, 0, 12, i16((16510) & (255)), i16(asr((i16((16510) & (-256))), (8))), 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(259, 16825, 69, 16, 1, 0, 0, 5, i16((16) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(260, 16826, 80, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(261, 16751, 67, 0, 19, i16((16835) & (255)), i16(asr((i16((16835) & (-256))), (8))), 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(262, 16788, 92, 0, 18, 0, 0, 0, i16((i16((1) | (512))) | (32)), 1, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(263, 16841, 71, 0, 21, 0, 0, 0, i16((1) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(264, 16842, 70, 0, 21, 0, 0, 0, i16((1) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(266, 16844, 68, 5, 29, 8, 0, 0, i16((1) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(267, 16845, 72, 0, 24, 9, 0, 0, 1, 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(269, 16847, 76, 0, 24, 16, 0, 0, 1, 200, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(272, 16961, 130, 0, 24, 5, 3, 0, 1, 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(271, 16962, 131, 0, 24, 4, 4, 0, 1, 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(270, 16960, 132, 0, 30, 0, 0, 0, 1, 50, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(273, 16978, 134, 0, 255, 0, 0, 0, 4, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(274, 16981, 26, 5, 0, 25, i16((1) | (i16(shl((1), (7))))), 0, i16((i16((8) | (2))) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(275, 16751, 67, 0, 12, i16((16982) & (255)), i16(asr((i16((16982) & (-256))), (8))), 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(280, 17097, 73, 0, 31, 0, 0, 0, i16((1) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(281, 16991, 57, 1536, 255, 0, 0, 0, i16((1) | (4)), 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(277, 16992, 136, 128, 1, 0, 0, 5, 16, 10, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(278, 16993, 136, 128, 1, 0, 0, 10, 16, 20, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(279, 16994, 137, 128, 1, 0, 0, 15, 16, 30, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(282, 16985, 67, 0, 12, i16((16986) & (255)), i16(asr((i16((16986) & (-256))), (8))), 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(283, 16985, 67, 0, 12, 0, 0, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(284, 16985, 67, 0, 12, 0, 0, 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(276, 16985, 67, 0, 12, i16((16986) & (255)), i16(asr((i16((16986) & (-256))), (8))), 0, 1, 0, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(265, 16994, 137, 128, 1, 0, 0, 15, 16, 30, ctx))
    ctx = {}
    RET = i16(olol_setItemProperty(268, 16985, 67, 0, 12, i16((17102) & (255)), i16(asr((i16((17102) & (-256))), (8))), 0, 1, 0, ctx))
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
    { name = "onetime_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "onetime_inf_f0", kind = "function", index = 0, formals = 0, frame = 3 },
}

-- the strings of the script: the names of the files and of
-- the objects that the script uses (the chunk TEXT of the file
-- of 1994)
M.strings = {
}

-- the masks of the triggers of the functions: the word that
-- stands before the code of every function of the table ORDR
M.masks = {
    [0] = 0,
}

return M
