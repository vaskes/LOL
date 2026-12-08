-- Lands of Lore: the script LEVEL15.INF (the pack L15.PAK)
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
function M.level15_inf_main(bp, sb, ra)
    local ctx = {}
    -- 0000
    ctx = {}
    RET = i16(olol_assignSpecialGuiShape(72, 0, i16((112) + (18)), 96, 1, ctx))
    return RET
end

-- the subroutine at 000B
function M.level15_inf_sub_000B(bp, sb, ra)
    local ctx = {}
    -- 000B
    ctx = {}
    RET = i16(olol_assignSpecialGuiShape(0, 0, 0, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    return RET
end

-- the subroutine at 0019
function M.level15_inf_sub_0019(a1, a2, a3, a4, a5, bp, sb, ra)
    local c1
    local ctx = {}
    -- 0019
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 2, i16((RET) - (1)), a5, ctx))
    return RET
end

-- the subroutine at 002B
function M.level15_inf_sub_002B(a1, a2, a3, a4, a5, bp, sb, ra)
    local c1
    local ctx = {}
    -- 002B
    ctx = {}
    RET = i16(olol_rollDice(1, 3, ctx))
    c1 = i16((RET) - (1))
    ctx = {}
    ctx[1] = 0
    ctx[2] = sb
    ctx[3] = ra
    ctx[4] = a1
    RET = i16(olol_initMonster(a1, a2, a3, a4, 1, i16((RET) - (1)), a5, ctx))
    return RET
end

-- the subroutine at 003D
function M.level15_inf_sub_003D(a1, bp, sb, ra)
    local ctx = {}
    -- 003D
    ::L003D::
    if ((((((a1) ~= (0)) and 1 or 0))) == 0) then
            goto L005C
        end
    -- 0042
    ctx = {}
    RET = i16(olol_getGlobalVar(10, 0, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L004E
        end
    -- 004B
    ctx = {}
    RET = i16(olol_delay(15, ctx))
    -- 004E
    ::L004E::
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_moveParty(0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(102, ctx))
    a1 = i16(i16((a1) - (1)))
            goto L003D
    -- 005C
    ::L005C::
    return RET
end

-- the subroutine at 005D
function M.level15_inf_sub_005D(a1, bp, sb, ra)
    local ctx = {}
    -- 005D
    ctx = {}
    RET = i16(olol_playSoundEffect(102, ctx))
    ctx = {}
    RET = i16(olol_moveParty(a1, ctx))
    return RET
end

-- the subroutine at 0064
function M.level15_inf_sub_0064(bp, sb, ra)
    local v10, v11, v12, v13, v14, v15, v16, v17, v18, v19, v2, v20, v21, v22, v23, v24, v25, v26, v27, v28, v29, v3, v30, v4, v5, v6, v7, v8, v9
    local ctx = {}
    -- 0064
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    RET = i16(olol_setWallType(517, -1, 60, ctx))
    v2 = M.level15_inf_main((bp - 2), bp, 109)
    -- 006D
    v3 = M.level15_inf_sub_003D(3, (bp - 3), bp, 112)
    -- 0070
    v4 = M.level15_inf_sub_005D(5, (bp - 3), bp, 116)
    -- 0074
    v5 = M.level15_inf_sub_003D(2, (bp - 3), bp, 120)
    -- 0078
    v6 = M.level15_inf_sub_005D(5, (bp - 3), bp, 124)
    -- 007C
    v7 = M.level15_inf_sub_003D(2, (bp - 3), bp, 128)
    -- 0080
    v8 = M.level15_inf_sub_005D(4, (bp - 3), bp, 132)
    -- 0084
    v9 = M.level15_inf_sub_003D(2, (bp - 3), bp, 136)
    -- 0088
    v10 = M.level15_inf_sub_005D(4, (bp - 3), bp, 140)
    -- 008C
    v11 = M.level15_inf_sub_003D(5, (bp - 3), bp, 144)
    -- 0090
    v12 = M.level15_inf_sub_005D(5, (bp - 3), bp, 148)
    -- 0094
    v13 = M.level15_inf_sub_003D(2, (bp - 3), bp, 152)
    -- 0098
    v14 = M.level15_inf_sub_005D(4, (bp - 3), bp, 156)
    -- 009C
    v15 = M.level15_inf_sub_003D(4, (bp - 3), bp, 160)
    -- 00A0
    v16 = M.level15_inf_sub_005D(5, (bp - 3), bp, 164)
    -- 00A4
    v17 = M.level15_inf_sub_003D(3, (bp - 3), bp, 168)
    -- 00A8
    v18 = M.level15_inf_sub_005D(5, (bp - 3), bp, 172)
    -- 00AC
    v19 = M.level15_inf_sub_003D(3, (bp - 3), bp, 176)
    -- 00B0
    v20 = M.level15_inf_sub_005D(4, (bp - 3), bp, 180)
    -- 00B4
    v21 = M.level15_inf_sub_003D(3, (bp - 3), bp, 184)
    -- 00B8
    v22 = M.level15_inf_sub_005D(5, (bp - 3), bp, 188)
    -- 00BC
    v23 = M.level15_inf_sub_003D(2, (bp - 3), bp, 192)
    -- 00C0
    v24 = M.level15_inf_sub_005D(4, (bp - 3), bp, 196)
    -- 00C4
    v25 = M.level15_inf_sub_003D(2, (bp - 3), bp, 200)
    -- 00C8
    v26 = M.level15_inf_sub_005D(5, (bp - 3), bp, 204)
    -- 00CC
    v27 = M.level15_inf_sub_003D(2, (bp - 3), bp, 208)
    -- 00D0
    v28 = M.level15_inf_sub_005D(5, (bp - 3), bp, 212)
    -- 00D4
    v29 = M.level15_inf_sub_003D(4, (bp - 3), bp, 216)
    -- 00D8
    ctx = {}
    RET = i16(olol_setWallType(517, -1, 72, ctx))
    v30 = M.level15_inf_sub_000B((bp - 2), bp, 225)
    -- 00E1
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(518, 1, ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    return RET
end

-- the subroutine at 00E8
function M.level15_inf_sub_00E8(bp, sb, ra)
    local v31, v32, v33, v34, v35, v36, v37, v38, v39, v40, v41, v42, v43, v44, v45, v46, v47, v48, v49, v50, v51, v52, v53, v54, v55, v56, v57, v58, v59
    local ctx = {}
    -- 00E8
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    RET = i16(olol_setWallType(536, -1, 60, ctx))
    v31 = M.level15_inf_main((bp - 2), bp, 241)
    -- 00F1
    v32 = M.level15_inf_sub_003D(3, (bp - 3), bp, 244)
    -- 00F4
    v33 = M.level15_inf_sub_005D(4, (bp - 3), bp, 248)
    -- 00F8
    v34 = M.level15_inf_sub_003D(2, (bp - 3), bp, 252)
    -- 00FC
    v35 = M.level15_inf_sub_005D(5, (bp - 3), bp, 256)
    -- 0100
    v36 = M.level15_inf_sub_003D(3, (bp - 3), bp, 260)
    -- 0104
    v37 = M.level15_inf_sub_005D(4, (bp - 3), bp, 264)
    -- 0108
    v38 = M.level15_inf_sub_003D(2, (bp - 3), bp, 268)
    -- 010C
    v39 = M.level15_inf_sub_005D(5, (bp - 3), bp, 272)
    -- 0110
    v40 = M.level15_inf_sub_003D(2, (bp - 3), bp, 276)
    -- 0114
    v41 = M.level15_inf_sub_005D(4, (bp - 3), bp, 280)
    -- 0118
    v42 = M.level15_inf_sub_003D(2, (bp - 3), bp, 284)
    -- 011C
    v43 = M.level15_inf_sub_005D(5, (bp - 3), bp, 288)
    -- 0120
    v44 = M.level15_inf_sub_003D(2, (bp - 3), bp, 292)
    -- 0124
    v45 = M.level15_inf_sub_005D(4, (bp - 3), bp, 296)
    -- 0128
    v46 = M.level15_inf_sub_003D(2, (bp - 3), bp, 300)
    -- 012C
    v47 = M.level15_inf_sub_005D(4, (bp - 3), bp, 304)
    -- 0130
    v48 = M.level15_inf_sub_003D(3, (bp - 3), bp, 308)
    -- 0134
    v49 = M.level15_inf_sub_005D(5, (bp - 3), bp, 312)
    -- 0138
    v50 = M.level15_inf_sub_003D(2, (bp - 3), bp, 316)
    -- 013C
    v51 = M.level15_inf_sub_005D(4, (bp - 3), bp, 320)
    -- 0140
    v52 = M.level15_inf_sub_003D(2, (bp - 3), bp, 324)
    -- 0144
    v53 = M.level15_inf_sub_005D(5, (bp - 3), bp, 328)
    -- 0148
    v54 = M.level15_inf_sub_003D(2, (bp - 3), bp, 332)
    -- 014C
    v55 = M.level15_inf_sub_005D(4, (bp - 3), bp, 336)
    -- 0150
    v56 = M.level15_inf_sub_003D(2, (bp - 3), bp, 340)
    -- 0154
    v57 = M.level15_inf_sub_005D(4, (bp - 3), bp, 344)
    -- 0158
    v58 = M.level15_inf_sub_003D(3, (bp - 3), bp, 348)
    -- 015C
    ctx = {}
    RET = i16(olol_setWallType(536, -1, 72, ctx))
    v59 = M.level15_inf_sub_000B((bp - 2), bp, 357)
    -- 0165
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(535, 1, ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    return RET
end

-- the subroutine at 016C
function M.level15_inf_sub_016C(bp, sb, ra)
    local v60, v61, v62, v63, v64, v65, v66, v67, v68, v69, v70, v71, v72, v73, v74, v75, v76, v77, v78, v79, v80, v81, v82, v83, v84, v85, v86
    local ctx = {}
    -- 016C
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    RET = i16(olol_setWallType(879, -1, 60, ctx))
    v60 = M.level15_inf_main((bp - 2), bp, 373)
    -- 0175
    v61 = M.level15_inf_sub_003D(5, (bp - 3), bp, 376)
    -- 0178
    v62 = M.level15_inf_sub_005D(5, (bp - 3), bp, 380)
    -- 017C
    v63 = M.level15_inf_sub_003D(2, (bp - 3), bp, 384)
    -- 0180
    v64 = M.level15_inf_sub_005D(4, (bp - 3), bp, 388)
    -- 0184
    v65 = M.level15_inf_sub_003D(3, (bp - 3), bp, 392)
    -- 0188
    v66 = M.level15_inf_sub_005D(4, (bp - 3), bp, 396)
    -- 018C
    v67 = M.level15_inf_sub_003D(3, (bp - 3), bp, 400)
    -- 0190
    v68 = M.level15_inf_sub_005D(5, (bp - 3), bp, 404)
    -- 0194
    v69 = M.level15_inf_sub_003D(2, (bp - 3), bp, 408)
    -- 0198
    v70 = M.level15_inf_sub_005D(5, (bp - 3), bp, 412)
    -- 019C
    v71 = M.level15_inf_sub_003D(5, (bp - 3), bp, 416)
    -- 01A0
    v72 = M.level15_inf_sub_005D(4, (bp - 3), bp, 420)
    -- 01A4
    v73 = M.level15_inf_sub_003D(2, (bp - 3), bp, 424)
    -- 01A8
    v74 = M.level15_inf_sub_005D(5, (bp - 3), bp, 428)
    -- 01AC
    v75 = M.level15_inf_sub_003D(3, (bp - 3), bp, 432)
    -- 01B0
    v76 = M.level15_inf_sub_005D(4, (bp - 3), bp, 436)
    -- 01B4
    v77 = M.level15_inf_sub_003D(2, (bp - 3), bp, 440)
    -- 01B8
    v78 = M.level15_inf_sub_005D(4, (bp - 3), bp, 444)
    -- 01BC
    v79 = M.level15_inf_sub_003D(5, (bp - 3), bp, 448)
    -- 01C0
    v80 = M.level15_inf_sub_005D(4, (bp - 3), bp, 452)
    -- 01C4
    v81 = M.level15_inf_sub_003D(2, (bp - 3), bp, 456)
    -- 01C8
    v82 = M.level15_inf_sub_005D(5, (bp - 3), bp, 460)
    -- 01CC
    v83 = M.level15_inf_sub_003D(2, (bp - 3), bp, 464)
    -- 01D0
    v84 = M.level15_inf_sub_005D(5, (bp - 3), bp, 468)
    -- 01D4
    v85 = M.level15_inf_sub_003D(2, (bp - 3), bp, 472)
    -- 01D8
    ctx = {}
    RET = i16(olol_setWallType(879, -1, 72, ctx))
    v86 = M.level15_inf_sub_000B((bp - 2), bp, 481)
    -- 01E1
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(911, 1, ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    return RET
end

-- the subroutine at 01E8
function M.level15_inf_sub_01E8(bp, sb, ra)
    local v100, v101, v102, v103, v104, v105, v106, v107, v108, v109, v110, v111, v112, v113, v87, v88, v89, v90, v91, v92, v93, v94, v95, v96, v97, v98, v99
    local ctx = {}
    -- 01E8
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    RET = i16(olol_setWallType(399, -1, 60, ctx))
    v87 = M.level15_inf_main((bp - 2), bp, 497)
    -- 01F1
    v88 = M.level15_inf_sub_003D(1, (bp - 3), bp, 500)
    -- 01F4
    v89 = M.level15_inf_sub_005D(4, (bp - 3), bp, 504)
    -- 01F8
    v90 = M.level15_inf_sub_003D(2, (bp - 3), bp, 508)
    -- 01FC
    v91 = M.level15_inf_sub_005D(4, (bp - 3), bp, 512)
    -- 0200
    v92 = M.level15_inf_sub_003D(2, (bp - 3), bp, 516)
    -- 0204
    v93 = M.level15_inf_sub_005D(5, (bp - 3), bp, 520)
    -- 0208
    v94 = M.level15_inf_sub_003D(5, (bp - 3), bp, 524)
    -- 020C
    v95 = M.level15_inf_sub_005D(5, (bp - 3), bp, 528)
    -- 0210
    v96 = M.level15_inf_sub_003D(2, (bp - 3), bp, 532)
    -- 0214
    v97 = M.level15_inf_sub_005D(5, (bp - 3), bp, 536)
    -- 0218
    v98 = M.level15_inf_sub_003D(3, (bp - 3), bp, 540)
    -- 021C
    v99 = M.level15_inf_sub_005D(4, (bp - 3), bp, 544)
    -- 0220
    v100 = M.level15_inf_sub_003D(2, (bp - 3), bp, 548)
    -- 0224
    v101 = M.level15_inf_sub_005D(5, (bp - 3), bp, 552)
    -- 0228
    v102 = M.level15_inf_sub_003D(5, (bp - 3), bp, 556)
    -- 022C
    v103 = M.level15_inf_sub_005D(4, (bp - 3), bp, 560)
    -- 0230
    v104 = M.level15_inf_sub_003D(2, (bp - 3), bp, 564)
    -- 0234
    v105 = M.level15_inf_sub_005D(4, (bp - 3), bp, 568)
    -- 0238
    v106 = M.level15_inf_sub_003D(3, (bp - 3), bp, 572)
    -- 023C
    v107 = M.level15_inf_sub_005D(5, (bp - 3), bp, 576)
    -- 0240
    v108 = M.level15_inf_sub_003D(3, (bp - 3), bp, 580)
    -- 0244
    v109 = M.level15_inf_sub_005D(5, (bp - 3), bp, 584)
    -- 0248
    v110 = M.level15_inf_sub_003D(2, (bp - 3), bp, 588)
    -- 024C
    v111 = M.level15_inf_sub_005D(4, (bp - 3), bp, 592)
    -- 0250
    v112 = M.level15_inf_sub_003D(6, (bp - 3), bp, 596)
    -- 0254
    ctx = {}
    RET = i16(olol_setWallType(399, -1, 72, ctx))
    v113 = M.level15_inf_sub_000B((bp - 2), bp, 605)
    -- 025D
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(367, 1, ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    return RET
end

-- the subroutine at 0264
function M.level15_inf_sub_0264(bp, sb, ra)
    local v114, v115, v116, v117, v118, v119, v120, v121, v122, v123, v124, v125, v126, v127, v128, v129, v130, v131, v132, v133, v134, v135, v136, v137, v138, v139, v140, v141, v142
    local ctx = {}
    -- 0264
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    RET = i16(olol_setWallType(399, -1, 60, ctx))
    v114 = M.level15_inf_main((bp - 2), bp, 621)
    -- 026D
    v115 = M.level15_inf_sub_003D(3, (bp - 3), bp, 624)
    -- 0270
    v116 = M.level15_inf_sub_005D(4, (bp - 3), bp, 628)
    -- 0274
    v117 = M.level15_inf_sub_003D(2, (bp - 3), bp, 632)
    -- 0278
    v118 = M.level15_inf_sub_005D(4, (bp - 3), bp, 636)
    -- 027C
    v119 = M.level15_inf_sub_003D(2, (bp - 3), bp, 640)
    -- 0280
    v120 = M.level15_inf_sub_005D(5, (bp - 3), bp, 644)
    -- 0284
    v121 = M.level15_inf_sub_003D(2, (bp - 3), bp, 648)
    -- 0288
    v122 = M.level15_inf_sub_005D(4, (bp - 3), bp, 652)
    -- 028C
    v123 = M.level15_inf_sub_003D(3, (bp - 3), bp, 656)
    -- 0290
    v124 = M.level15_inf_sub_005D(5, (bp - 3), bp, 660)
    -- 0294
    v125 = M.level15_inf_sub_003D(3, (bp - 3), bp, 664)
    -- 0298
    v126 = M.level15_inf_sub_005D(4, (bp - 3), bp, 668)
    -- 029C
    v127 = M.level15_inf_sub_003D(3, (bp - 3), bp, 672)
    -- 02A0
    v128 = M.level15_inf_sub_005D(4, (bp - 3), bp, 676)
    -- 02A4
    v129 = M.level15_inf_sub_003D(4, (bp - 3), bp, 680)
    -- 02A8
    v130 = M.level15_inf_sub_005D(5, (bp - 3), bp, 684)
    -- 02AC
    v131 = M.level15_inf_sub_003D(2, (bp - 3), bp, 688)
    -- 02B0
    v132 = M.level15_inf_sub_005D(4, (bp - 3), bp, 692)
    -- 02B4
    v133 = M.level15_inf_sub_003D(5, (bp - 3), bp, 696)
    -- 02B8
    v134 = M.level15_inf_sub_005D(5, (bp - 3), bp, 700)
    -- 02BC
    v135 = M.level15_inf_sub_003D(2, (bp - 3), bp, 704)
    -- 02C0
    v136 = M.level15_inf_sub_005D(5, (bp - 3), bp, 708)
    -- 02C4
    v137 = M.level15_inf_sub_003D(2, (bp - 3), bp, 712)
    -- 02C8
    v138 = M.level15_inf_sub_005D(4, (bp - 3), bp, 716)
    -- 02CC
    v139 = M.level15_inf_sub_003D(2, (bp - 3), bp, 720)
    -- 02D0
    v140 = M.level15_inf_sub_005D(4, (bp - 3), bp, 724)
    -- 02D4
    v141 = M.level15_inf_sub_003D(4, (bp - 3), bp, 728)
    -- 02D8
    ctx = {}
    RET = i16(olol_setWallType(399, -1, 72, ctx))
    v142 = M.level15_inf_sub_000B((bp - 2), bp, 737)
    -- 02E1
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(367, 1, ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    return RET
end

-- the subroutine at 02E8
function M.level15_inf_sub_02E8(bp, sb, ra)
    local v143, v144, v145, v146, v147, v148, v149, v150, v151, v152, v153, v154, v155, v156, v157, v158, v159, v160, v161, v162, v163, v164, v165, v166, v167, v168, v169, v170, v171
    local ctx = {}
    -- 02E8
    ctx = {}
    RET = i16(o1_hideMouse(ctx))
    ctx = {}
    RET = i16(olol_setWallType(399, -1, 60, ctx))
    v143 = M.level15_inf_main((bp - 2), bp, 753)
    -- 02F1
    v144 = M.level15_inf_sub_003D(2, (bp - 3), bp, 756)
    -- 02F4
    v145 = M.level15_inf_sub_005D(5, (bp - 3), bp, 760)
    -- 02F8
    v146 = M.level15_inf_sub_003D(2, (bp - 3), bp, 764)
    -- 02FC
    v147 = M.level15_inf_sub_005D(5, (bp - 3), bp, 768)
    -- 0300
    v148 = M.level15_inf_sub_003D(2, (bp - 3), bp, 772)
    -- 0304
    v149 = M.level15_inf_sub_005D(4, (bp - 3), bp, 776)
    -- 0308
    v150 = M.level15_inf_sub_003D(2, (bp - 3), bp, 780)
    -- 030C
    v151 = M.level15_inf_sub_005D(5, (bp - 3), bp, 784)
    -- 0310
    v152 = M.level15_inf_sub_003D(2, (bp - 3), bp, 788)
    -- 0314
    v153 = M.level15_inf_sub_005D(4, (bp - 3), bp, 792)
    -- 0318
    v154 = M.level15_inf_sub_003D(3, (bp - 3), bp, 796)
    -- 031C
    v155 = M.level15_inf_sub_005D(5, (bp - 3), bp, 800)
    -- 0320
    v156 = M.level15_inf_sub_003D(2, (bp - 3), bp, 804)
    -- 0324
    v157 = M.level15_inf_sub_005D(5, (bp - 3), bp, 808)
    -- 0328
    v158 = M.level15_inf_sub_003D(2, (bp - 3), bp, 812)
    -- 032C
    v159 = M.level15_inf_sub_005D(4, (bp - 3), bp, 816)
    -- 0330
    v160 = M.level15_inf_sub_003D(2, (bp - 3), bp, 820)
    -- 0334
    v161 = M.level15_inf_sub_005D(5, (bp - 3), bp, 824)
    -- 0338
    v162 = M.level15_inf_sub_003D(2, (bp - 3), bp, 828)
    -- 033C
    v163 = M.level15_inf_sub_005D(4, (bp - 3), bp, 832)
    -- 0340
    v164 = M.level15_inf_sub_003D(2, (bp - 3), bp, 836)
    -- 0344
    v165 = M.level15_inf_sub_005D(5, (bp - 3), bp, 840)
    -- 0348
    v166 = M.level15_inf_sub_003D(3, (bp - 3), bp, 844)
    -- 034C
    v167 = M.level15_inf_sub_005D(4, (bp - 3), bp, 848)
    -- 0350
    v168 = M.level15_inf_sub_003D(2, (bp - 3), bp, 852)
    -- 0354
    v169 = M.level15_inf_sub_005D(5, (bp - 3), bp, 856)
    -- 0358
    v170 = M.level15_inf_sub_003D(4, (bp - 3), bp, 860)
    -- 035C
    ctx = {}
    RET = i16(olol_setWallType(399, -1, 72, ctx))
    v171 = M.level15_inf_sub_000B((bp - 2), bp, 869)
    -- 0365
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(367, 1, ctx))
    ctx = {}
    RET = i16(o1_showMouse(ctx))
    return RET
end

-- the subroutine at 036C
function M.level15_inf_sub_036C(bp, sb, ra)
    local ctx = {}
    -- 036C
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (2)) and 1 or 0))) == 0) then
            goto L0440
        end
    -- 0372
    if ((((((R[0]) == (64)) and 1 or 0))) == 0) then
            goto L040C
        end
    -- 0377
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getWallType(429, 0, ctx))
    if ((((((RET) == (56)) and 1 or 0))) == 0) then
            goto L03BE
        end
    -- 0384
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0390
        end
    -- 0389
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 13, ctx))
    do
        return RET
    end
    -- 0390
    ::L0390::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (245)) and 1 or 0))) == 0) then
            goto L03BD
        end
    -- 039A
    ctx = {}
    ctx[1] = -5
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L03B2
        end
    -- 03A3
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    ctx = {}
    RET = i16(olol_setWallType(429, 0, 57, ctx))
    ctx = {}
    RET = i16(olol_setWallType(32, 0, 1, ctx))
            goto L03BC
    -- 03B2
    ::L03B2::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    -- 03BC
    ::L03BC::
    do
        return RET
    end
    -- 03BD
    ::L03BD::
            goto L040B
    -- 03BE
    ::L03BE::
    if ((((((0) < (R[7])) and 1 or 0))) == 0) then
            goto L03CA
        end
    -- 03C3
    ctx = {}
    ctx[1] = 0
    ctx[2] = 16469
    ctx[3] = -1
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    do
        return RET
    end
    -- 03CA
    ::L03CA::
    ctx = {}
    RET = i16(olol_getWallType(32, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L03EB
        end
    -- 03D5
    ctx = {}
    RET = i16(olol_getWallType(429, 0, ctx))
    if ((((((RET) == (57)) and 1 or 0))) == 0) then
            goto L03E6
        end
    -- 03DF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 16514, ctx))
            goto L03EB
    -- 03E6
    ::L03E6::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 15, ctx))
    -- 03EB
    ::L03EB::
    if ((((((R[7]) == (1)) and 1 or 0))) == 0) then
            goto L03FB
        end
    -- 03F0
    ctx = {}
    RET = i16(olol_createHandItem(224, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(32, 0, 2, ctx))
    -- 03FB
    ::L03FB::
    if ((((((R[7]) == (2)) and 1 or 0))) == 0) then
            goto L040B
        end
    -- 0400
    ctx = {}
    RET = i16(olol_createHandItem(211, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_setWallType(32, 0, 0, ctx))
    -- 040B
    ::L040B::
            goto L0440
    -- 040C
    ::L040C::
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 10, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0440
        end
    -- 0415
    ctx = {}
    RET = i16(olol_playSoundEffect(19, ctx))
    ctx = {}
    RET = i16(olol_getWallType(32, 1, ctx))
    R[7] = i16(RET)
    if ((((((2) <= (R[7])) and 1 or 0))) == 0) then
            goto L0439
        end
    -- 0423
    ctx = {}
    RET = i16(olol_getWallType(429, 0, ctx))
    if ((((((RET) == (56)) and 1 or 0))) == 0) then
            goto L0432
        end
    -- 042D
    ctx = {}
    RET = i16(olol_setWallType(32, 0, 1, ctx))
    -- 0432
    ::L0432::
    ctx = {}
    RET = i16(olol_setWallType(429, 0, 58, ctx))
            goto L0440
    -- 0439
    ::L0439::
    ctx = {}
    RET = i16(olol_setWallType(32, 1, i16((R[7]) + (1)), ctx))
    -- 0440
    ::L0440::
    return RET
end

-- the subroutine at 0441
function M.level15_inf_sub_0441(a1, a2, bp, sb, ra)
    local c172
    local ctx = {}
    -- 0441
    ctx = {}
    RET = i16(olol_getGlobalVar(0, 0, ctx))
    c172 = ((((RET) == (a1)) and 1 or 0))
    ctx = {}
    RET = i16(olol_countBlockItems(a1, ctx))
    if ((((((c172) ~= 0) or ((((((a2) < (RET)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0469
        end
    -- 0451
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (35)) and 1 or 0))) == 0) then
            goto L0465
        end
    -- 045A
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 36, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(2)
    do
        return RET
    end
    -- 0465
    ::L0465::
    RET = i16(1)
    do
        return RET
    end
    -- 0469
    ::L0469::
    ctx = {}
    RET = i16(olol_getWallType(a1, 2, ctx))
    if ((((((RET) == (36)) and 1 or 0))) == 0) then
            goto L047D
        end
    -- 0472
    ctx = {}
    RET = i16(olol_setWallType(a1, -1, 35, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    RET = i16(3)
    do
        return RET
    end
    -- 047D
    ::L047D::
    RET = i16(0)
    return RET
end

-- the subroutine at 0481
function M.level15_inf_sub_0481(a1, a2, a3, a4, a5, bp, sb, ra)
    local ctx = {}
    -- 0481
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L0490
        end
    -- 0487
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a5, a4, 0, 0, 1, ctx))
    do
        return RET
    end
    -- 0490
    ::L0490::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((RET) ~= (a3)) and 1 or 0))) ~= 0) and ((((((a3) ~= (-1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L04AF
        end
    -- 049A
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
            goto L04C8
    -- 04AF
    ::L04AF::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L04C3
        end
    -- 04B4
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(137, ctx))
    ctx = {}
    RET = i16(olol_loadNewLevel(a4, a5, a3, ctx))
            goto L04C8
    -- 04C3
    ::L04C3::
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 2, ctx))
    -- 04C8
    ::L04C8::
    return RET
end

-- the subroutine at 04C9
function M.level15_inf_sub_04C9(a1, a2, a3, a4, bp, sb, ra)
    local c173
    local ctx = {}
    -- 04C9
    if ((((((R[0]) == (128)) and 1 or 0))) == 0) then
            goto L04DB
        end
    -- 04CF
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    ctx = {}
    RET = i16(olol_moveBlockObjects(a1, a3, a2, 1, 0, 1, ctx))
    do
        return RET
    end
    -- 04DB
    ::L04DB::
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L051A
        end
    -- 04E0
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(73, ctx))
    if ((((((a2) ~= (15)) and 1 or 0))) == 0) then
            goto L04F8
        end
    -- 04ED
    ctx = {}
    RET = i16(olol_fadeClearSceneWindow(ctx))
    ctx = {}
    RET = i16(olol_delay(90, ctx))
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c173 = RET
    ctx = {}
    RET = i16(olol_loadNewLevel(a2, a3, RET, ctx))
            goto L051A
    -- 04F8
    ::L04F8::
    ctx = {}
    RET = i16(olol_getGlobalVar(4, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setGlobalVar(1, 0, a4, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, a3, ctx))
    ctx = {}
    RET = i16(olol_drawScene(2, ctx))
    ctx = {}
    RET = i16(olol_crossFadeRegion(112, 0, 112, 0, i16((288) - (112)), i16((120) - (0)), 2, 0, ctx))
    -- 051A
    ::L051A::
    return RET
end

-- the function 1024: the mask of the trigger 0xFFFF
function M.level15_inf_f1024(bp, sb, ra)
    local ctx = {}
    -- 051C
    ctx = {}
    RET = i16(olol_testGameFlag(46, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L052B
        end
    -- 0524
    ctx = {}
    RET = i16(olol_pitDrop(1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(46, 0, ctx))
    -- 052B
    ::L052B::
    ctx = {}
    RET = i16(olol_setMusicTrack(272, ctx))
    ctx = {}
    RET = i16(olol_setScriptTimer(0, i16((60) * (60)), ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(216, 1, ctx))
    return RET
end

-- the function 1025: the mask of the trigger 0xFFFF
function M.level15_inf_f1025(bp, sb, ra)
    local v174, v175, v176, v177, v178, v179
    local ctx = {}
    -- 053C
    ctx = {}
    RET = i16(olol_testGameFlag(213, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0558
        end
    -- 0545
    v174 = M.level15_inf_sub_0019(389, 64, 64, 0, 4, (bp - 7), bp, 1357)
    -- 054D
    v175 = M.level15_inf_sub_0019(389, 64, 192, 0, 4, (bp - 7), bp, 1367)
    -- 0557
    -- 0558
    ::L0558::
    ctx = {}
    RET = i16(olol_testGameFlag(214, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0572
        end
    -- 0561
    v176 = M.level15_inf_sub_0019(110, 64, 64, 1, 4, (bp - 7), bp, 1384)
    -- 0568
    v177 = M.level15_inf_sub_0019(110, 64, 192, 1, 4, (bp - 7), bp, 1393)
    -- 0571
    -- 0572
    ::L0572::
    ctx = {}
    RET = i16(olol_testGameFlag(215, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L058C
        end
    -- 057B
    v178 = M.level15_inf_sub_0019(124, 64, 64, 1, 4, (bp - 7), bp, 1410)
    -- 0582
    v179 = M.level15_inf_sub_0019(124, 64, 192, 1, 4, (bp - 7), bp, 1419)
    -- 058B
    -- 058C
    ::L058C::
    return RET
end

-- the function 389: the mask of the trigger 0x0200
function M.level15_inf_f389(bp, sb, ra)
    local ctx = {}
    -- 058E
    ctx = {}
    RET = i16(olol_testGameFlag(213, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L05B9
        end
    -- 0597
    if ((((((R[0]) == (512)) and 1 or 0))) == 0) then
            goto L05B9
        end
    -- 059D
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (9)) and 1 or 0))) == 0) then
            goto L05B9
        end
    -- 05A8
    ctx = {}
    RET = i16(olol_setGameFlag(213, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(390, 3, 74, ctx))
    ctx = {}
    RET = i16(olol_setWallType(421, 0, 74, ctx))
    -- 05B9
    ::L05B9::
    return RET
end

-- the function 421: the mask of the trigger 0x0040
function M.level15_inf_f421(bp, sb, ra)
    local ctx = {}
    -- 05BB
    ctx = {}
    RET = i16(olol_testGameFlag(213, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L05CA
        end
    -- 05C4
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 18, ctx))
            goto L05CF
    -- 05CA
    ::L05CA::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 19, ctx))
    -- 05CF
    ::L05CF::
    return RET
end

-- the function 390: the mask of the trigger 0x0040
function M.level15_inf_f390(bp, sb, ra)
    local ctx = {}
    -- 05D1
    ctx = {}
    RET = i16(olol_testGameFlag(213, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L05E0
        end
    -- 05DA
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 18, ctx))
            goto L05E5
    -- 05E0
    ::L05E0::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 19, ctx))
    -- 05E5
    ::L05E5::
    return RET
end

-- the function 291: the mask of the trigger 0x0040
function M.level15_inf_f291(bp, sb, ra)
    local ctx = {}
    -- 05E7
    ctx = {}
    RET = i16(olol_setWallType(291, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    return RET
end

-- the function 227: the mask of the trigger 0x0002
function M.level15_inf_f227(bp, sb, ra)
    local v180
    local ctx = {}
    -- 05F2
    v180 = M.level15_inf_sub_0441(227, 0, (bp - 4), bp, 1527)
    -- 05F7
    if ((((((v180) == (2)) and 1 or 0))) == 0) then
            goto L061A
        end
    -- 05FD
    ctx = {}
    RET = i16(olol_makeItem(10, 10, 0, ctx))
    R[7] = i16(RET)
    if ((R[7]) == 0) then
            goto L061A
        end
    -- 0607
    ctx = {}
    RET = i16(olol_playEnvironmentalSfx(69, 163, ctx))
    ctx = {}
    RET = i16(olol_distanceAttack(1, R[7], 163, 128, 128, 8, 2, -1, -1, ctx))
    -- 061A
    ::L061A::
    return RET
end

-- the function 131: the mask of the trigger 0x0040
function M.level15_inf_f131(bp, sb, ra)
    local ctx = {}
    -- 061C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 8, ctx))
    return RET
end

-- the function 37: the mask of the trigger 0x0402
function M.level15_inf_f37(bp, sb, ra)
    local c181, c182, c183
    local ctx = {}
    -- 0623
    ctx = {}
    RET = i16(olol_getWallType(38, 3, ctx))
    if ((((((RET) ~= (0)) and 1 or 0))) == 0) then
            goto L0685
        end
    -- 062C
    if ((((((R[0]) == (2)) and 1 or 0))) == 0) then
            goto L0642
        end
    -- 0631
    ctx = {}
    ctx[1] = 0
    RET = i16(olol_characterSkillTest(1, ctx))
    R[7] = i16(RET)
    if ((((((-1) < (R[7])) and 1 or 0))) == 0) then
            goto L0641
        end
    -- 063C
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 0, ctx))
    -- 0641
    ::L0641::
            goto L0685
    -- 0642
    ::L0642::
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0685
        end
    -- 0648
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    if ((((((RET) == (28)) and 1 or 0))) == 0) then
            goto L065B
        end
    -- 0651
    ctx = {}
    RET = i16(olol_setWallType(38, -1, 0, ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(134, ctx))
            goto L0685
    -- 065B
    ::L065B::
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 10, 0, ctx))
    c181 = RET
    ctx = {}
    RET = i16(olol_getItemPara(RET, 4, ctx))
    c182 = ((((RET) == (28)) and 1 or 0))
    ctx = {}
    RET = i16(olol_getCharacterStat(R[1], 10, 2, ctx))
    c183 = RET
    ctx = {}
    RET = i16(olol_getItemPara(RET, 4, ctx))
    if ((((((c182) ~= 0) or ((((((RET) == (28)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0677
        end
    -- 0676
    do
        return RET
    end
    -- 0677
    ::L0677::
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 16, ctx))
    if ((i16((RET) & (8))) == 0) then
            goto L0685
        end
    -- 0680
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 23, ctx))
    -- 0685
    ::L0685::
    return RET
end

-- the function 110: the mask of the trigger 0x0200
function M.level15_inf_f110(bp, sb, ra)
    local ctx = {}
    -- 0687
    ctx = {}
    RET = i16(olol_testGameFlag(214, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L06B0
        end
    -- 0690
    if ((((((((((R[0]) == (512)) and 1 or 0))) ~= 0) or ((((((R[0]) == (128)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L06B0
        end
    -- 069B
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (9)) and 1 or 0))) == 0) then
            goto L06B0
        end
    -- 06A6
    ctx = {}
    RET = i16(olol_setGameFlag(214, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(109, 1, 74, ctx))
    -- 06B0
    ::L06B0::
    return RET
end

-- the function 109: the mask of the trigger 0x0040
function M.level15_inf_f109(bp, sb, ra)
    local ctx = {}
    -- 06B2
    ctx = {}
    RET = i16(olol_testGameFlag(214, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L06C1
        end
    -- 06BB
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 18, ctx))
            goto L06C6
    -- 06C1
    ::L06C1::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 19, ctx))
    -- 06C6
    ::L06C6::
    return RET
end

-- the function 115: the mask of the trigger 0x0040
function M.level15_inf_f115(bp, sb, ra)
    local ctx = {}
    -- 06C8
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(116, -1, 0, 1, ctx))
    return RET
end

-- the function 52: the mask of the trigger 0x0083
function M.level15_inf_f52(bp, sb, ra)
    local c172, v184
    local ctx = {}
    -- 06D3
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c172 = RET
    v184 = M.level15_inf_sub_04C9(52, 12, 246, c172, (bp - 6), bp, 1755)
    -- 06DB
    return RET
end

-- the function 117: the mask of the trigger 0x0040
function M.level15_inf_f117(bp, sb, ra)
    local ctx = {}
    -- 06DE
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getWallType(118, 0, ctx))
    if ((((((((((R[7]) == (0)) and 1 or 0))) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L06F5
        end
    -- 06EE
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 9, ctx))
    do
        return RET
    end
    -- 06F5
    ::L06F5::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (245)) and 1 or 0))) == 0) then
            goto L0709
        end
    -- 06FF
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 16485, ctx))
    do
        return RET
    end
    -- 0709
    ::L0709::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (173)) and 1 or 0))) == 0) then
            goto L0720
        end
    -- 0713
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(118, -1, 0, ctx))
            goto L0728
    -- 0720
    ::L0720::
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 10, ctx))
    -- 0728
    ::L0728::
    return RET
end

-- the function 92: the mask of the trigger 0x0200
function M.level15_inf_f92(bp, sb, ra)
    local ctx = {}
    -- 072A
    ctx = {}
    RET = i16(olol_testGameFlag(215, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0758
        end
    -- 0733
    if ((((((((((R[0]) == (512)) and 1 or 0))) ~= 0) or ((((((R[0]) == (128)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0758
        end
    -- 073E
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) == (9)) and 1 or 0))) == 0) then
            goto L0758
        end
    -- 0749
    ctx = {}
    RET = i16(olol_setGameFlag(215, 1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(124, 0, 74, ctx))
    ctx = {}
    RET = i16(olol_setWallType(91, 1, 74, ctx))
    -- 0758
    ::L0758::
    return RET
end

-- the function 124: the mask of the trigger 0x0040
function M.level15_inf_f124(bp, sb, ra)
    local ctx = {}
    -- 075A
    ctx = {}
    RET = i16(olol_testGameFlag(215, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0769
        end
    -- 0763
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 18, ctx))
            goto L076E
    -- 0769
    ::L0769::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 19, ctx))
    -- 076E
    ::L076E::
    return RET
end

-- the function 91: the mask of the trigger 0x0040
function M.level15_inf_f91(bp, sb, ra)
    local ctx = {}
    -- 0770
    ctx = {}
    RET = i16(olol_testGameFlag(215, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L077F
        end
    -- 0779
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 18, ctx))
            goto L0784
    -- 077F
    ::L077F::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 19, ctx))
    -- 0784
    ::L0784::
    return RET
end

-- the function 366: the mask of the trigger 0x0040
function M.level15_inf_f366(bp, sb, ra)
    local ctx = {}
    -- 0786
    ctx = {}
    RET = i16(olol_getWallType(366, 0, ctx))
    R[7] = i16(i16((RET) - (48)))
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(160, 30, 199, 80, ctx))
    if ((RET) == 0) then
            goto L079F
        end
    -- 079A
    R[7] = i16(i16((R[7]) ~ (2)))
            goto L07B0
    -- 079F
    ::L079F::
    ctx = {}
    RET = i16(olol_checkRectForMousePointer(200, 30, 240, 80, ctx))
    if ((RET) == 0) then
            goto L07AF
        end
    -- 07AA
    R[7] = i16(i16((R[7]) ~ (1)))
            goto L07B0
    -- 07AF
    ::L07AF::
    do
        return RET
    end
    -- 07B0
    ::L07B0::
    ctx = {}
    RET = i16(olol_getWallType(0, R[7], ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_setWallType(366, 0, R[7], ctx))
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    return RET
end

-- the function 368: the mask of the trigger 0x0040
function M.level15_inf_f368(bp, sb, ra)
    local ctx = {}
    -- 07C1
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[2] = i16(RET)
    if ((R[2]) == 0) then
            goto L07CD
        end
    -- 07C7
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    R[7] = i16(RET)
    -- 07CD
    ::L07CD::
    ctx = {}
    RET = i16(olol_getWallType(368, 0, ctx))
    if ((((((RET) == (76)) and 1 or 0))) == 0) then
            goto L07F7
        end
    -- 07D7
    if ((((((R[2]) == (0)) and 1 or 0))) == 0) then
            goto L07F1
        end
    -- 07DC
    ctx = {}
    RET = i16(olol_playSoundEffect(30, ctx))
    ctx = {}
    RET = i16(olol_createHandItem(224, 0, 0, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(367, -1, ctx))
    ctx = {}
    RET = i16(olol_setWallType(368, 0, 75, ctx))
            goto L07F6
    -- 07F1
    ::L07F1::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 11, ctx))
    -- 07F6
    ::L07F6::
            goto L0820
    -- 07F7
    ::L07F7::
    if ((((((R[7]) == (224)) and 1 or 0))) == 0) then
            goto L0812
        end
    -- 07FD
    ctx = {}
    RET = i16(olol_playSoundEffect(95, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 1, ctx))
    ctx = {}
    RET = i16(olol_deleteHandItem(ctx))
    ctx = {}
    RET = i16(olol_setWallType(368, 0, 76, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(367, 1, ctx))
            goto L0820
    -- 0812
    ::L0812::
    if ((R[2]) == 0) then
            goto L081B
        end
    -- 0815
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 2, ctx))
            goto L0820
    -- 081B
    ::L081B::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 17, ctx))
    -- 0820
    ::L0820::
    return RET
end

-- the function 399: the mask of the trigger 0x0040
function M.level15_inf_f399(bp, sb, ra)
    local ctx = {}
    -- 0822
    ctx = {}
    RET = i16(olol_testGameFlag(217, ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L0846
        end
    -- 082B
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((R[0]) == (1)) and 1 or 0))) ~= 0) and ((((((RET) ~= (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0846
        end
    -- 0835
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 367, ctx))
    do
        return RET
    end
    -- 0846
    ::L0846::
    return RET
end

-- the function 431: the mask of the trigger 0x0001
function M.level15_inf_f431(bp, sb, ra)
    local v185, v186, v187
    local ctx = {}
    -- 0848
    ctx = {}
    RET = i16(olol_testGameFlag(217, ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L08B7
        end
    -- 0851
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((RET) ~= (2)) and 1 or 0))) == 0) then
            goto L086D
        end
    -- 0857
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 399, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    do
        return RET
    end
    -- 086D
    ::L086D::
    ctx = {}
    RET = i16(olol_testGameFlag(216, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L08A7
        end
    -- 0876
    ctx = {}
    RET = i16(olol_getWallType(366, 0, ctx))
    R[7] = i16(RET)
    if ((((((R[7]) ~= (51)) and 1 or 0))) == 0) then
            goto L08A7
        end
    -- 0882
    ctx = {}
    RET = i16(olol_setGameFlag(217, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 12, ctx))
    if ((((((R[7]) == (49)) and 1 or 0))) == 0) then
            goto L0893
        end
    -- 0891
    v185 = M.level15_inf_sub_00E8((bp - 2), bp, 2195)
    -- 0893
    ::L0893::
    if ((((((R[7]) == (50)) and 1 or 0))) == 0) then
            goto L089A
        end
    -- 0898
    v186 = M.level15_inf_sub_0064((bp - 2), bp, 2202)
    -- 089A
    ::L089A::
    if ((((((R[7]) == (48)) and 1 or 0))) == 0) then
            goto L08A1
        end
    -- 089F
    v187 = M.level15_inf_sub_016C((bp - 2), bp, 2209)
    -- 08A1
    ::L08A1::
    ctx = {}
    RET = i16(olol_setGameFlag(217, 0, ctx))
    do
        return RET
    end
    -- 08A7
    ::L08A7::
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 399, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 16, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 08B7
    ::L08B7::
    return RET
end

-- the function 516: the mask of the trigger 0x0001
function M.level15_inf_f516(bp, sb, ra)
    local v188
    local ctx = {}
    -- 08B9
    ctx = {}
    RET = i16(olol_testGameFlag(217, ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L0908
        end
    -- 08C2
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((R[0]) == (1)) and 1 or 0))) ~= 0) and ((((((RET) ~= (3)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L08DD
        end
    -- 08CC
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 517, ctx))
    do
        return RET
    end
    -- 08DD
    ::L08DD::
    ctx = {}
    RET = i16(olol_testGameFlag(216, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L08F8
        end
    -- 08E6
    ctx = {}
    RET = i16(olol_setGameFlag(217, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 12, ctx))
    v188 = M.level15_inf_sub_0264((bp - 2), bp, 2290)
    -- 08F2
    ctx = {}
    RET = i16(olol_setGameFlag(217, 0, ctx))
    do
        return RET
    end
    -- 08F8
    ::L08F8::
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 517, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 16, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 0908
    ::L0908::
    return RET
end

-- the function 847: the mask of the trigger 0x0001
function M.level15_inf_f847(bp, sb, ra)
    local v189
    local ctx = {}
    -- 090A
    ctx = {}
    RET = i16(olol_testGameFlag(217, ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L0959
        end
    -- 0913
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((R[0]) == (1)) and 1 or 0))) ~= 0) and ((((((RET) ~= (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L092E
        end
    -- 091D
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 879, ctx))
    do
        return RET
    end
    -- 092E
    ::L092E::
    ctx = {}
    RET = i16(olol_testGameFlag(216, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0949
        end
    -- 0937
    ctx = {}
    RET = i16(olol_setGameFlag(217, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 12, ctx))
    v189 = M.level15_inf_sub_01E8((bp - 2), bp, 2371)
    -- 0943
    ctx = {}
    RET = i16(olol_setGameFlag(217, 0, ctx))
    do
        return RET
    end
    -- 0949
    ::L0949::
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 879, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 16, ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(10, 0, 0, ctx))
    -- 0959
    ::L0959::
    return RET
end

-- the function 537: the mask of the trigger 0x0001
function M.level15_inf_f537(bp, sb, ra)
    local v190
    local ctx = {}
    -- 095B
    ctx = {}
    RET = i16(olol_testGameFlag(217, ctx))
    if ((((((RET) ~= (1)) and 1 or 0))) == 0) then
            goto L0999
        end
    -- 0964
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    if ((((((((((R[0]) == (1)) and 1 or 0))) ~= 0) and ((((((RET) ~= (1)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L097F
        end
    -- 096E
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16447
    ctx[3] = 19
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    ctx = {}
    RET = i16(olol_setGlobalVar(0, 0, 536, ctx))
    do
        return RET
    end
    -- 097F
    ::L097F::
    ctx = {}
    RET = i16(olol_testGameFlag(216, ctx))
    if ((((((RET) == (1)) and 1 or 0))) == 0) then
            goto L0999
        end
    -- 0988
    ctx = {}
    RET = i16(olol_setGameFlag(217, 1, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 12, ctx))
    v190 = M.level15_inf_sub_02E8((bp - 2), bp, 2452)
    -- 0994
    ctx = {}
    RET = i16(olol_setGameFlag(217, 0, ctx))
    -- 0999
    ::L0999::
    return RET
end

-- the function 397: the mask of the trigger 0x0400
function M.level15_inf_f397(bp, sb, ra)
    local v191
    local ctx = {}
    -- 099B
    v191 = M.level15_inf_sub_036C((bp - 2), bp, 2461)
    -- 099D
    return RET
end

-- the function 429: the mask of the trigger 0x0040
function M.level15_inf_f429(bp, sb, ra)
    local v192
    local ctx = {}
    -- 099F
    v192 = M.level15_inf_sub_036C((bp - 2), bp, 2465)
    -- 09A1
    return RET
end

-- the function 424: the mask of the trigger 0x0040
function M.level15_inf_f424(bp, sb, ra)
    local ctx = {}
    -- 09A3
    ctx = {}
    RET = i16(olol_getItemInHand(ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getWallType(425, 0, ctx))
    if ((((((((((R[7]) == (0)) and 1 or 0))) ~= 0) or ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L09BB
        end
    -- 09B4
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(1, 0, 9, ctx))
    do
        return RET
    end
    -- 09BB
    ::L09BB::
    ctx = {}
    RET = i16(olol_getItemPara(R[7], 4, ctx))
    if ((((((RET) == (245)) and 1 or 0))) == 0) then
            goto L09E2
        end
    -- 09C5
    ctx = {}
    ctx[1] = -15
    RET = i16(olol_characterSkillTest(1, ctx))
    if ((((((-1) < (RET)) and 1 or 0))) == 0) then
            goto L09D7
        end
    -- 09CE
    ctx = {}
    RET = i16(olol_playSoundEffect(40, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(425, 1, ctx))
            goto L09E1
    -- 09D7
    ::L09D7::
    ctx = {}
    ctx[1] = i16((2) | (i16(shl((1), (15)))))
    ctx[2] = 16468
    ctx[3] = 41
    ctx[4] = sb
    ctx[5] = ra
    RET = i16(olol_printMessage(ctx))
    -- 09E1
    ::L09E1::
    do
        return RET
    end
    -- 09E2
    ::L09E2::
    ctx = {}
    RET = i16(olol_playSoundEffect(41, ctx))
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(0, 0, 10, ctx))
    -- 09EA
    return RET
end

-- the function 393: the mask of the trigger 0x0002
function M.level15_inf_f393(bp, sb, ra)
    local ctx = {}
    -- 09EC
    ctx = {}
    RET = i16(olol_testGameFlag(549, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A02
        end
    -- 09F5
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(425, -1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(549, 1, ctx))
    -- 0A02
    ::L0A02::
    return RET
end

-- the function 330: the mask of the trigger 0x0002
function M.level15_inf_f330(bp, sb, ra)
    local ctx = {}
    -- 0A04
    ctx = {}
    RET = i16(olol_testGameFlag(550, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A1F
        end
    -- 0A0D
    ctx = {}
    RET = i16(olol_playSoundEffect(80, ctx))
    ctx = {}
    RET = i16(olol_triggerDoorSwitch(425, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(549, 1, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(550, 1, ctx))
    -- 0A1F
    ::L0A1F::
    return RET
end

-- the function 328: the mask of the trigger 0x0083
function M.level15_inf_f328(bp, sb, ra)
    local v193
    local ctx = {}
    -- 0A21
    v193 = M.level15_inf_sub_0481(328, 329, 3, 16, 292, (bp - 7), bp, 2603)
    -- 0A2B
    return RET
end

-- the function 263: the mask of the trigger 0x0083
function M.level15_inf_f263(bp, sb, ra)
    local v194
    local ctx = {}
    -- 0A2E
    v194 = M.level15_inf_sub_0481(263, 262, 1, 14, 360, (bp - 7), bp, 2616)
    -- 0A38
    return RET
end

-- the function 261: the mask of the trigger 0x0012
function M.level15_inf_f261(bp, sb, ra)
    local ctx = {}
    -- 0A3B
    ctx = {}
    RET = i16(olol_testGameFlag(217, ctx))
    if ((((((RET) == (0)) and 1 or 0))) == 0) then
            goto L0A58
        end
    -- 0A44
    ctx = {}
    RET = i16(olol_drawScene(0, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(217, 1, ctx))
    ctx = {}
    RET = i16(olol_characterSurpriseFeedback(ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_moveParty(5, ctx))
    ctx = {}
    RET = i16(olol_setGameFlag(217, 0, ctx))
    -- 0A58
    ::L0A58::
    return RET
end

-- the function 260: the mask of the trigger 0x0040
function M.level15_inf_f260(bp, sb, ra)
    local ctx = {}
    -- 0A5A
    ctx = {}
    RET = i16(olol_playSoundEffect(79, ctx))
    ctx = {}
    RET = i16(olol_updateBlockAnimations(229, 2, 45, 1, ctx))
    return RET
end

-- the function 944: the mask of the trigger 0x0040
function M.level15_inf_f944(bp, sb, ra)
    local ctx = {}
    -- 0A66
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(944, -1, 0, ctx))
    return RET
end

-- the function 914: the mask of the trigger 0x0040
function M.level15_inf_f914(bp, sb, ra)
    local ctx = {}
    -- 0A71
    ctx = {}
    RET = i16(olol_playSoundEffect(38, ctx))
    ctx = {}
    RET = i16(olol_setWallType(914, -1, 0, ctx))
    return RET
end

-- the function 948: the mask of the trigger 0x0412
function M.level15_inf_f948(bp, sb, ra)
    local F = M.frame(2684)
    local c172, p196, p197, v195
    local ctx = {}
    -- 0A7C
    if ((((((((((R[0]) == (16)) and 1 or 0))) ~= 0) or ((((((R[0]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0AA0
        end
    -- 0A86
    ctx = {}
    RET = i16(olol_getDirection(ctx))
    c172 = ((((RET) == (2)) and 1 or 0))
    ctx = {}
    RET = i16(olol_testGameFlag(218, ctx))
    if ((((((c172) ~= 0) and ((((((RET) == (0)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0A9E
        end
    -- 0A94
    ctx = {}
    RET = i16(olol_setGameFlag(218, 1, ctx))
    ctx = {}
    ctx[1] = (F.l1 or 0)
    RET = i16(olol_playCharacterScriptChat(3, 0, 7, ctx))
    -- 0A9E
    ::L0A9E::
    do
        return RET
    end
    -- 0AA0
    ::L0AA0::
    ctx = {}
    RET = i16(olol_getWallType(64, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_getItemPara(R[2], 4, ctx))
    p197 = (F.l1 or 0)
    if ((((((RET) == (28)) and 1 or 0))) == 0) then
            goto L0AF3
        end
    -- 0AAF
    p197 = (F.l1 or 0)
    if ((((((5) > (R[7])) and 1 or 0))) == 0) then
            goto L0AF3
        end
    -- 0AB4
    ctx = {}
    RET = i16(olol_playSoundEffect(122, ctx))
    if ((((((R[7]) == (0)) and 1 or 0))) == 0) then
            goto L0AC7
        end
    -- 0ABC
    v195 = M.level15_inf_sub_002B(819, 128, 128, 2, 7, (bp - 8), bp, 2758)
    -- 0AC6
    -- 0AC7
    ::L0AC7::
    if ((((((((((R[7]) == (1)) and 1 or 0))) ~= 0) or ((((((R[7]) == (2)) and 1 or 0))) ~= 0)) and 1 or 0)) == 0) then
            goto L0AD3
        end
    -- 0AD0
    F.l1 = i16(64)
    p196 = F.l1
            goto L0AD6
    -- 0AD3
    ::L0AD3::
    F.l1 = i16(192)
    p196 = F.l1
    -- 0AD6
    ::L0AD6::
    ctx = {}
    RET = i16(olol_setWallType(64, 0, i16((R[7]) + (1)), ctx))
    ctx = {}
    RET = i16(olol_makeItem(98, 0, 0, ctx))
    R[7] = i16(RET)
    ctx = {}
    RET = i16(olol_placeMoveLevelItem(R[7], 15, 948, p196, 192, 0, ctx))
    ctx = {}
    ctx[1] = p196
    RET = i16(olol_playCharacterScriptChat(3, 0, 22, ctx))
    p197 = p196
    -- 0AF3
    ::L0AF3::
    return RET
end

-- the function 980: the mask of the trigger 0x0040
function M.level15_inf_f980(bp, sb, ra)
    local ctx = {}
    -- 0AF6
    ctx = {}
    RET = i16(olol_getWallType(64, 0, ctx))
    if ((((((5) > (RET)) and 1 or 0))) == 0) then
            goto L0B05
        end
    -- 0AFF
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 21, ctx))
            goto L0B0A
    -- 0B05
    ::L0B05::
    ctx = {}
    ctx[1] = sb
    RET = i16(olol_playCharacterScriptChat(3, 0, 20, ctx))
    -- 0B0A
    ::L0B0A::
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
    { name = "level15_inf_main", kind = "main", index = -1, formals = 0, frame = 3 },
    { name = "level15_inf_sub_000B", kind = "subroutine", index = 11, formals = 0, frame = 3 },
    { name = "level15_inf_sub_0019", kind = "subroutine", index = 25, formals = 5, frame = 3 },
    { name = "level15_inf_sub_002B", kind = "subroutine", index = 43, formals = 5, frame = 3 },
    { name = "level15_inf_sub_003D", kind = "subroutine", index = 61, formals = 1, frame = 3 },
    { name = "level15_inf_sub_005D", kind = "subroutine", index = 93, formals = 1, frame = 3 },
    { name = "level15_inf_sub_0064", kind = "subroutine", index = 100, formals = 0, frame = 3 },
    { name = "level15_inf_sub_00E8", kind = "subroutine", index = 232, formals = 0, frame = 3 },
    { name = "level15_inf_sub_016C", kind = "subroutine", index = 364, formals = 0, frame = 3 },
    { name = "level15_inf_sub_01E8", kind = "subroutine", index = 488, formals = 0, frame = 3 },
    { name = "level15_inf_sub_0264", kind = "subroutine", index = 612, formals = 0, frame = 3 },
    { name = "level15_inf_sub_02E8", kind = "subroutine", index = 744, formals = 0, frame = 3 },
    { name = "level15_inf_sub_036C", kind = "subroutine", index = 876, formals = 0, frame = 3 },
    { name = "level15_inf_sub_0441", kind = "subroutine", index = 1089, formals = 2, frame = 3 },
    { name = "level15_inf_sub_0481", kind = "subroutine", index = 1153, formals = 5, frame = 3 },
    { name = "level15_inf_sub_04C9", kind = "subroutine", index = 1225, formals = 4, frame = 3 },
    { name = "level15_inf_f1024", kind = "function", index = 1024, formals = 0, frame = 3 },
    { name = "level15_inf_f1025", kind = "function", index = 1025, formals = 0, frame = 3 },
    { name = "level15_inf_f389", kind = "function", index = 389, formals = 0, frame = 3 },
    { name = "level15_inf_f421", kind = "function", index = 421, formals = 0, frame = 3 },
    { name = "level15_inf_f390", kind = "function", index = 390, formals = 0, frame = 3 },
    { name = "level15_inf_f291", kind = "function", index = 291, formals = 0, frame = 3 },
    { name = "level15_inf_f227", kind = "function", index = 227, formals = 0, frame = 3 },
    { name = "level15_inf_f131", kind = "function", index = 131, formals = 0, frame = 3 },
    { name = "level15_inf_f37", kind = "function", index = 37, formals = 0, frame = 3 },
    { name = "level15_inf_f110", kind = "function", index = 110, formals = 0, frame = 3 },
    { name = "level15_inf_f109", kind = "function", index = 109, formals = 0, frame = 3 },
    { name = "level15_inf_f115", kind = "function", index = 115, formals = 0, frame = 3 },
    { name = "level15_inf_f52", kind = "function", index = 52, formals = 0, frame = 3 },
    { name = "level15_inf_f117", kind = "function", index = 117, formals = 0, frame = 3 },
    { name = "level15_inf_f92", kind = "function", index = 92, formals = 0, frame = 3 },
    { name = "level15_inf_f124", kind = "function", index = 124, formals = 0, frame = 3 },
    { name = "level15_inf_f91", kind = "function", index = 91, formals = 0, frame = 3 },
    { name = "level15_inf_f366", kind = "function", index = 366, formals = 0, frame = 3 },
    { name = "level15_inf_f368", kind = "function", index = 368, formals = 0, frame = 3 },
    { name = "level15_inf_f399", kind = "function", index = 399, formals = 0, frame = 3 },
    { name = "level15_inf_f431", kind = "function", index = 431, formals = 0, frame = 3 },
    { name = "level15_inf_f516", kind = "function", index = 516, formals = 0, frame = 3 },
    { name = "level15_inf_f847", kind = "function", index = 847, formals = 0, frame = 3 },
    { name = "level15_inf_f537", kind = "function", index = 537, formals = 0, frame = 3 },
    { name = "level15_inf_f397", kind = "function", index = 397, formals = 0, frame = 3 },
    { name = "level15_inf_f429", kind = "function", index = 429, formals = 0, frame = 3 },
    { name = "level15_inf_f424", kind = "function", index = 424, formals = 0, frame = 3 },
    { name = "level15_inf_f393", kind = "function", index = 393, formals = 0, frame = 3 },
    { name = "level15_inf_f330", kind = "function", index = 330, formals = 0, frame = 3 },
    { name = "level15_inf_f328", kind = "function", index = 328, formals = 0, frame = 3 },
    { name = "level15_inf_f263", kind = "function", index = 263, formals = 0, frame = 3 },
    { name = "level15_inf_f261", kind = "function", index = 261, formals = 0, frame = 3 },
    { name = "level15_inf_f260", kind = "function", index = 260, formals = 0, frame = 3 },
    { name = "level15_inf_f944", kind = "function", index = 944, formals = 0, frame = 3 },
    { name = "level15_inf_f914", kind = "function", index = 914, formals = 0, frame = 3 },
    { name = "level15_inf_f948", kind = "function", index = 948, formals = 0, frame = 3 },
    { name = "level15_inf_f980", kind = "function", index = 980, formals = 0, frame = 3 },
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
    [389] = 512,
    [421] = 64,
    [390] = 64,
    [291] = 64,
    [227] = 2,
    [131] = 64,
    [37] = 1026,
    [110] = 512,
    [109] = 64,
    [115] = 64,
    [52] = 131,
    [117] = 64,
    [92] = 512,
    [124] = 64,
    [91] = 64,
    [366] = 64,
    [368] = 64,
    [399] = 64,
    [431] = 1,
    [516] = 1,
    [847] = 1,
    [537] = 1,
    [397] = 1024,
    [429] = 64,
    [424] = 64,
    [393] = 2,
    [330] = 2,
    [328] = 131,
    [263] = 131,
    [261] = 18,
    [260] = 64,
    [944] = 64,
    [914] = 64,
    [948] = 1042,
    [980] = 64,
}

return M
