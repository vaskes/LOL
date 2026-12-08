; Lands of Lore: the script LEVEL1.INF (the pack L01.PAK), the type EMC2
; the strings (TEXT): 35 names
; the code (DATA): 4896 words
; the functions (ORDR): 45 (982 free)
; the disassembler: tools/script_disasm.py

=== the main code of the script: the words 0..940
L0000:
0000: 4701  pushBPAdd 1       ; the frame
0001: 4E59  sysCall 89        ; olol_stopTimScript(?) [the id 89]
0002: 4C01  addSP 1           
0003: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
0004: 4400  pushb 0           
0005: 4702  pushBPAdd 2       ; the frame
0006: 4E7A  sysCall 122       ; olol_playDialogueTalkText(?) [the id 122]
0007: 4C02  addSP 2           
0008: 4401  pushb 1           
0009: 4701  pushBPAdd 1       ; the frame
000A: 4E4F  sysCall 79        ; olol_runTimScript(?, 1) [the id 79]
000B: 4C02  addSP 2           
000C: 4801  popRetOrPos 1     
L000D:
000D: 4412  pushb 18          
000E: 4E08  sysCall 8         ; olol_testGameFlag(18) [the id 8]
000F: 4C01  addSP 1           
0010: 4200  pushRetOrPos 0    
0011: 4401  pushb 1           
0012: 5102  eval 2            ; the operation 2
0013: 2F00  ifNotJmp.w L0025  ; the jump to L0025 if the value is false
0014: 8025  .word 32805
0015: 4400  pushb 0           
0016: 4406  pushb 6           
0017: 4439  pushb 57          
0018: 440C  pushb 12          
0019: 4400  pushb 0           
001A: 4407  pushb 7           
001B: 5108  eval 8            ; the operation 8
001C: 4470  pushb 112         
001D: 2300  push.w 136        
001E: 0088  .word 136
001F: 5108  eval 8            ; the operation 8
0020: 4400  pushb 0           
0021: 2300  push.w 176        
0022: 00B0  .word 176
0023: 4E37  sysCall 55        ; olol_copyRegion(176, 0, ?, ?, 12, 57, 6, 0) [the id 55]
0024: 4C08  addSP 8           
L0025:
0025: 4413  pushb 19          
0026: 4E08  sysCall 8         ; olol_testGameFlag(19) [the id 8]
0027: 4C01  addSP 1           
0028: 4200  pushRetOrPos 0    
0029: 4401  pushb 1           
002A: 5102  eval 2            ; the operation 2
002B: 2F00  ifNotJmp.w L003D  ; the jump to L003D if the value is false
002C: 803D  .word 32829
002D: 4400  pushb 0           
002E: 4406  pushb 6           
002F: 4428  pushb 40          
0030: 440B  pushb 11          
0031: 4400  pushb 0           
0032: 440A  pushb 10          
0033: 5108  eval 8            ; the operation 8
0034: 4470  pushb 112         
0035: 2300  push.w 150        
0036: 0096  .word 150
0037: 5108  eval 8            ; the operation 8
0038: 4400  pushb 0           
0039: 2300  push.w 189        
003A: 00BD  .word 189
003B: 4E37  sysCall 55        ; olol_copyRegion(189, 0, ?, ?, 11, 40, 6, 0) [the id 55]
003C: 4C08  addSP 8           
L003D:
003D: 4414  pushb 20          
003E: 4E08  sysCall 8         ; olol_testGameFlag(20) [the id 8]
003F: 4C01  addSP 1           
0040: 4200  pushRetOrPos 0    
0041: 4401  pushb 1           
0042: 5102  eval 2            ; the operation 2
0043: 2F00  ifNotJmp.w L0055  ; the jump to L0055 if the value is false
0044: 8055  .word 32853
0045: 4400  pushb 0           
0046: 4406  pushb 6           
0047: 442A  pushb 42          
0048: 440C  pushb 12          
0049: 4400  pushb 0           
004A: 4408  pushb 8           
004B: 5108  eval 8            ; the operation 8
004C: 4470  pushb 112         
004D: 2300  push.w 164        
004E: 00A4  .word 164
004F: 5108  eval 8            ; the operation 8
0050: 4400  pushb 0           
0051: 2300  push.w 201        
0052: 00C9  .word 201
0053: 4E37  sysCall 55        ; olol_copyRegion(201, 0, ?, ?, 12, 42, 6, 0) [the id 55]
0054: 4C08  addSP 8           
L0055:
0055: 4415  pushb 21          
0056: 4E08  sysCall 8         ; olol_testGameFlag(21) [the id 8]
0057: 4C01  addSP 1           
0058: 4200  pushRetOrPos 0    
0059: 4401  pushb 1           
005A: 5102  eval 2            ; the operation 2
005B: 2F00  ifNotJmp.w L006D  ; the jump to L006D if the value is false
005C: 806D  .word 32877
005D: 4400  pushb 0           
005E: 4406  pushb 6           
005F: 4406  pushb 6           
0060: 4417  pushb 23          
0061: 4400  pushb 0           
0062: 4442  pushb 66          
0063: 5108  eval 8            ; the operation 8
0064: 4470  pushb 112         
0065: 2300  push.w 147        
0066: 0093  .word 147
0067: 5108  eval 8            ; the operation 8
0068: 4400  pushb 0           
0069: 2300  push.w 214        
006A: 00D6  .word 214
006B: 4E37  sysCall 55        ; olol_copyRegion(214, 0, ?, ?, 23, 6, 6, 0) [the id 55]
006C: 4C08  addSP 8           
L006D:
006D: 4801  popRetOrPos 1     
L006E:
006E: 4E53  sysCall 83        ; olol_getItemInHand() [the id 83]
006F: 4200  pushRetOrPos 0    
0070: 4907  popReg 7          
0071: 4702  pushBPAdd 2       ; the frame
0072: 4E46  sysCall 70        ; olol_giveTakeMoney(?) [the id 70]
0073: 4C01  addSP 1           
0074: 4404  pushb 4           
0075: 4507  pushReg 7         ; the register 7
0076: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
0077: 4C02  addSP 2           
0078: 4200  pushRetOrPos 0    
0079: 4907  popReg 7          
007A: 4507  pushReg 7         ; the register 7
007B: 4451  pushb 81          
007C: 5102  eval 2            ; the operation 2
007D: 2F00  ifNotJmp.w L0093  ; the jump to L0093 if the value is false
007E: 8093  .word 32915
007F: 4400  pushb 0           
0080: 4412  pushb 18          
0081: 4E07  sysCall 7         ; olol_setGameFlag(18, 0) [the id 7]
0082: 4C02  addSP 2           
0083: 4400  pushb 0           
0084: 4406  pushb 6           
0085: 4439  pushb 57          
0086: 440C  pushb 12          
0087: 4400  pushb 0           
0088: 4407  pushb 7           
0089: 5108  eval 8            ; the operation 8
008A: 4470  pushb 112         
008B: 2300  push.w 136        
008C: 0088  .word 136
008D: 5108  eval 8            ; the operation 8
008E: 4407  pushb 7           
008F: 2300  push.w 136        
0090: 0088  .word 136
0091: 4E37  sysCall 55        ; olol_copyRegion(136, 7, ?, ?, 12, 57, 6, 0) [the id 55]
0092: 4C08  addSP 8           
L0093:
0093: 4507  pushReg 7         ; the register 7
0094: 445A  pushb 90          
0095: 5102  eval 2            ; the operation 2
0096: 2F00  ifNotJmp.w L00AC  ; the jump to L00AC if the value is false
0097: 80AC  .word 32940
0098: 4400  pushb 0           
0099: 4413  pushb 19          
009A: 4E07  sysCall 7         ; olol_setGameFlag(19, 0) [the id 7]
009B: 4C02  addSP 2           
009C: 4400  pushb 0           
009D: 4406  pushb 6           
009E: 4428  pushb 40          
009F: 440B  pushb 11          
00A0: 4400  pushb 0           
00A1: 440A  pushb 10          
00A2: 5108  eval 8            ; the operation 8
00A3: 4470  pushb 112         
00A4: 2300  push.w 150        
00A5: 0096  .word 150
00A6: 5108  eval 8            ; the operation 8
00A7: 440A  pushb 10          
00A8: 2300  push.w 150        
00A9: 0096  .word 150
00AA: 4E37  sysCall 55        ; olol_copyRegion(150, 10, ?, ?, 11, 40, 6, 0) [the id 55]
00AB: 4C08  addSP 8           
L00AC:
00AC: 4507  pushReg 7         ; the register 7
00AD: 445D  pushb 93          
00AE: 5102  eval 2            ; the operation 2
00AF: 2F00  ifNotJmp.w L00C5  ; the jump to L00C5 if the value is false
00B0: 80C5  .word 32965
00B1: 4400  pushb 0           
00B2: 4414  pushb 20          
00B3: 4E07  sysCall 7         ; olol_setGameFlag(20, 0) [the id 7]
00B4: 4C02  addSP 2           
00B5: 4400  pushb 0           
00B6: 4406  pushb 6           
00B7: 442A  pushb 42          
00B8: 440C  pushb 12          
00B9: 4400  pushb 0           
00BA: 4408  pushb 8           
00BB: 5108  eval 8            ; the operation 8
00BC: 4470  pushb 112         
00BD: 2300  push.w 164        
00BE: 00A4  .word 164
00BF: 5108  eval 8            ; the operation 8
00C0: 4408  pushb 8           
00C1: 2300  push.w 164        
00C2: 00A4  .word 164
00C3: 4E37  sysCall 55        ; olol_copyRegion(164, 8, ?, ?, 12, 42, 6, 0) [the id 55]
00C4: 4C08  addSP 8           
L00C5:
00C5: 4507  pushReg 7         ; the register 7
00C6: 442C  pushb 44          
00C7: 5102  eval 2            ; the operation 2
00C8: 2F00  ifNotJmp.w L00DE  ; the jump to L00DE if the value is false
00C9: 80DE  .word 32990
00CA: 4400  pushb 0           
00CB: 4415  pushb 21          
00CC: 4E07  sysCall 7         ; olol_setGameFlag(21, 0) [the id 7]
00CD: 4C02  addSP 2           
00CE: 4400  pushb 0           
00CF: 4406  pushb 6           
00D0: 4406  pushb 6           
00D1: 4417  pushb 23          
00D2: 4400  pushb 0           
00D3: 4442  pushb 66          
00D4: 5108  eval 8            ; the operation 8
00D5: 4470  pushb 112         
00D6: 2300  push.w 147        
00D7: 0093  .word 147
00D8: 5108  eval 8            ; the operation 8
00D9: 4442  pushb 66          
00DA: 2300  push.w 147        
00DB: 0093  .word 147
00DC: 4E37  sysCall 55        ; olol_copyRegion(147, 66, ?, ?, 23, 6, 6, 0) [the id 55]
00DD: 4C08  addSP 8           
L00DE:
00DE: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
00DF: 4201  pushRetOrPos 1    
00E0: 800D  jmp L000D         ; the jump
00E1: 4801  popRetOrPos 1     
L00E2:
00E2: 4400  pushb 0           
00E3: 4907  popReg 7          
00E4: 4702  pushBPAdd 2       ; the frame
00E5: 44FF  pushb -1          
00E6: 5103  eval 3            ; the operation 3
00E7: 2F00  ifNotJmp.w L00F6  ; the jump to L00F6 if the value is false
00E8: 80F6  .word 33014
00E9: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
00EA: 4702  pushBPAdd 2       ; the frame
00EB: 4E7A  sysCall 122       ; olol_playDialogueTalkText(?) [the id 122]
00EC: 4C01  addSP 1           
00ED: 44FF  pushb -1          
00EE: 44FF  pushb -1          
00EF: 445A  pushb 90          
00F0: 4401  pushb 1           
00F1: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
00F2: 4C04  addSP 4           
00F3: 4701  pushBPAdd 1       ; the frame
00F4: 4E87  sysCall -121      ; olol_resetTimDialogueState(?) [the id 135]
00F5: 4C01  addSP 1           
L00F6:
00F6: 4701  pushBPAdd 1       ; the frame
00F7: 4E59  sysCall 89        ; olol_stopTimScript(?) [the id 89]
00F8: 4C01  addSP 1           
00F9: 4401  pushb 1           
00FA: 4701  pushBPAdd 1       ; the frame
00FB: 4E4F  sysCall 79        ; olol_runTimScript(?, 1) [the id 79]
00FC: 4C02  addSP 2           
00FD: 4200  pushRetOrPos 0    
00FE: 4907  popReg 7          
00FF: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
0100: 4801  popRetOrPos 1     
L0101:
0101: 4400  pushb 0           
0102: 4907  popReg 7          
0103: 4401  pushb 1           
0104: 4E59  sysCall 89        ; olol_stopTimScript(1) [the id 89]
0105: 4C01  addSP 1           
0106: 4401  pushb 1           
0107: 4E87  sysCall -121      ; olol_resetTimDialogueState(1) [the id 135]
0108: 4C01  addSP 1           
0109: 4401  pushb 1           
010A: 4401  pushb 1           
010B: 4E4F  sysCall 79        ; olol_runTimScript(1, 1) [the id 79]
010C: 4C02  addSP 2           
010D: 4200  pushRetOrPos 0    
010E: 4907  popReg 7          
010F: 4801  popRetOrPos 1     
L0110:
0110: 4400  pushb 0           
0111: 4907  popReg 7          
L0112:
0112: 4507  pushReg 7         ; the register 7
0113: 4400  pushb 0           
0114: 5102  eval 2            ; the operation 2
0115: 2F00  ifNotJmp.w L011C  ; the jump to L011C if the value is false
0116: 811C  .word 33052
0117: 4E58  sysCall 88        ; olol_processDialogue() [the id 88]
0118: 4200  pushRetOrPos 0    
0119: 4907  popReg 7          
011A: 4E5F  sysCall 95        ; olol_update() [the id 95]
011B: 8112  jmp L0112         ; the jump
L011C:
011C: 4E6A  sysCall 106       ; olol_stopPortraitSpeechAnim() [the id 106]
011D: 4801  popRetOrPos 1     
L011E:
011E: 4400  pushb 0           
011F: 4E2D  sysCall 45        ; olol_getGlobalScriptVar(0) [the id 45]
0120: 4C01  addSP 1           
0121: 4200  pushRetOrPos 0    
0122: 4907  popReg 7          
0123: 4507  pushReg 7         ; the register 7
0124: 4401  pushb 1           
0125: 5102  eval 2            ; the operation 2
0126: 2F00  ifNotJmp.w L0137  ; the jump to L0137 if the value is false
0127: 8137  .word 33079
0128: 4400  pushb 0           
0129: 4402  pushb 2           
012A: 4420  pushb 32          
012B: 4428  pushb 40          
012C: 4448  pushb 72          
012D: 4470  pushb 112         
012E: 2300  push.w 136        
012F: 0088  .word 136
0130: 5108  eval 8            ; the operation 8
0131: 4470  pushb 112         
0132: 2300  push.w 216        
0133: 00D8  .word 216
0134: 4E37  sysCall 55        ; olol_copyRegion(216, 112, ?, 72, 40, 32, 2, 0) [the id 55]
0135: 4C08  addSP 8           
0136: 8186  jmp L0186         ; the jump
L0137:
0137: 4507  pushReg 7         ; the register 7
0138: 4402  pushb 2           
0139: 5102  eval 2            ; the operation 2
013A: 2F00  ifNotJmp.w L014B  ; the jump to L014B if the value is false
013B: 814B  .word 33099
013C: 4400  pushb 0           
013D: 4402  pushb 2           
013E: 4420  pushb 32          
013F: 4428  pushb 40          
0140: 4448  pushb 72          
0141: 4470  pushb 112         
0142: 2300  push.w 136        
0143: 0088  .word 136
0144: 5108  eval 8            ; the operation 8
0145: 4470  pushb 112         
0146: 2300  push.w 176        
0147: 00B0  .word 176
0148: 4E37  sysCall 55        ; olol_copyRegion(176, 112, ?, 72, 40, 32, 2, 0) [the id 55]
0149: 4C08  addSP 8           
014A: 8186  jmp L0186         ; the jump
L014B:
014B: 4507  pushReg 7         ; the register 7
014C: 4403  pushb 3           
014D: 5102  eval 2            ; the operation 2
014E: 2F00  ifNotJmp.w L015F  ; the jump to L015F if the value is false
014F: 815F  .word 33119
0150: 4400  pushb 0           
0151: 4402  pushb 2           
0152: 4420  pushb 32          
0153: 4428  pushb 40          
0154: 4448  pushb 72          
0155: 4470  pushb 112         
0156: 2300  push.w 136        
0157: 0088  .word 136
0158: 5108  eval 8            ; the operation 8
0159: 4450  pushb 80          
015A: 2300  push.w 256        
015B: 0100  .word 256
015C: 4E37  sysCall 55        ; olol_copyRegion(256, 80, ?, 72, 40, 32, 2, 0) [the id 55]
015D: 4C08  addSP 8           
015E: 8186  jmp L0186         ; the jump
L015F:
015F: 4507  pushReg 7         ; the register 7
0160: 4404  pushb 4           
0161: 5102  eval 2            ; the operation 2
0162: 2F00  ifNotJmp.w L0173  ; the jump to L0173 if the value is false
0163: 8173  .word 33139
0164: 4400  pushb 0           
0165: 4402  pushb 2           
0166: 4420  pushb 32          
0167: 4428  pushb 40          
0168: 4448  pushb 72          
0169: 4470  pushb 112         
016A: 2300  push.w 136        
016B: 0088  .word 136
016C: 5108  eval 8            ; the operation 8
016D: 4450  pushb 80          
016E: 2300  push.w 216        
016F: 00D8  .word 216
0170: 4E37  sysCall 55        ; olol_copyRegion(216, 80, ?, 72, 40, 32, 2, 0) [the id 55]
0171: 4C08  addSP 8           
0172: 8186  jmp L0186         ; the jump
L0173:
0173: 4507  pushReg 7         ; the register 7
0174: 4405  pushb 5           
0175: 5102  eval 2            ; the operation 2
0176: 2F00  ifNotJmp.w L0186  ; the jump to L0186 if the value is false
0177: 8186  .word 33158
0178: 4400  pushb 0           
0179: 4402  pushb 2           
017A: 4420  pushb 32          
017B: 4428  pushb 40          
017C: 4448  pushb 72          
017D: 4470  pushb 112         
017E: 2300  push.w 136        
017F: 0088  .word 136
0180: 5108  eval 8            ; the operation 8
0181: 4450  pushb 80          
0182: 2300  push.w 176        
0183: 00B0  .word 176
0184: 4E37  sysCall 55        ; olol_copyRegion(176, 80, ?, 72, 40, 32, 2, 0) [the id 55]
0185: 4C08  addSP 8           
L0186:
0186: 4401  pushb 1           
0187: 4E2D  sysCall 45        ; olol_getGlobalScriptVar(1) [the id 45]
0188: 4C01  addSP 1           
0189: 4200  pushRetOrPos 0    
018A: 4907  popReg 7          
018B: 4507  pushReg 7         ; the register 7
018C: 4401  pushb 1           
018D: 5102  eval 2            ; the operation 2
018E: 2F00  ifNotJmp.w L019E  ; the jump to L019E if the value is false
018F: 819E  .word 33182
0190: 4400  pushb 0           
0191: 4402  pushb 2           
0192: 4428  pushb 40          
0193: 4428  pushb 40          
0194: 4450  pushb 80          
0195: 4470  pushb 112         
0196: 4460  pushb 96          
0197: 5108  eval 8            ; the operation 8
0198: 4428  pushb 40          
0199: 2300  push.w 216        
019A: 00D8  .word 216
019B: 4E37  sysCall 55        ; olol_copyRegion(216, 40, ?, 80, 40, 40, 2, 0) [the id 55]
019C: 4C08  addSP 8           
019D: 81E9  jmp L01E9         ; the jump
L019E:
019E: 4507  pushReg 7         ; the register 7
019F: 4402  pushb 2           
01A0: 5102  eval 2            ; the operation 2
01A1: 2F00  ifNotJmp.w L01B1  ; the jump to L01B1 if the value is false
01A2: 81B1  .word 33201
01A3: 4400  pushb 0           
01A4: 4402  pushb 2           
01A5: 4428  pushb 40          
01A6: 4428  pushb 40          
01A7: 4450  pushb 80          
01A8: 4470  pushb 112         
01A9: 4460  pushb 96          
01AA: 5108  eval 8            ; the operation 8
01AB: 4428  pushb 40          
01AC: 2300  push.w 176        
01AD: 00B0  .word 176
01AE: 4E37  sysCall 55        ; olol_copyRegion(176, 40, ?, 80, 40, 40, 2, 0) [the id 55]
01AF: 4C08  addSP 8           
01B0: 81E9  jmp L01E9         ; the jump
L01B1:
01B1: 4507  pushReg 7         ; the register 7
01B2: 4403  pushb 3           
01B3: 5102  eval 2            ; the operation 2
01B4: 2F00  ifNotJmp.w L01C4  ; the jump to L01C4 if the value is false
01B5: 81C4  .word 33220
01B6: 4400  pushb 0           
01B7: 4402  pushb 2           
01B8: 4428  pushb 40          
01B9: 4428  pushb 40          
01BA: 4450  pushb 80          
01BB: 4470  pushb 112         
01BC: 4460  pushb 96          
01BD: 5108  eval 8            ; the operation 8
01BE: 4400  pushb 0           
01BF: 2300  push.w 256        
01C0: 0100  .word 256
01C1: 4E37  sysCall 55        ; olol_copyRegion(256, 0, ?, 80, 40, 40, 2, 0) [the id 55]
01C2: 4C08  addSP 8           
01C3: 81E9  jmp L01E9         ; the jump
L01C4:
01C4: 4507  pushReg 7         ; the register 7
01C5: 4404  pushb 4           
01C6: 5102  eval 2            ; the operation 2
01C7: 2F00  ifNotJmp.w L01D7  ; the jump to L01D7 if the value is false
01C8: 81D7  .word 33239
01C9: 4400  pushb 0           
01CA: 4402  pushb 2           
01CB: 4428  pushb 40          
01CC: 4428  pushb 40          
01CD: 4450  pushb 80          
01CE: 4470  pushb 112         
01CF: 4460  pushb 96          
01D0: 5108  eval 8            ; the operation 8
01D1: 4400  pushb 0           
01D2: 2300  push.w 216        
01D3: 00D8  .word 216
01D4: 4E37  sysCall 55        ; olol_copyRegion(216, 0, ?, 80, 40, 40, 2, 0) [the id 55]
01D5: 4C08  addSP 8           
01D6: 81E9  jmp L01E9         ; the jump
L01D7:
01D7: 4507  pushReg 7         ; the register 7
01D8: 4405  pushb 5           
01D9: 5102  eval 2            ; the operation 2
01DA: 2F00  ifNotJmp.w L01E9  ; the jump to L01E9 if the value is false
01DB: 81E9  .word 33257
01DC: 4400  pushb 0           
01DD: 4402  pushb 2           
01DE: 4428  pushb 40          
01DF: 4428  pushb 40          
01E0: 4450  pushb 80          
01E1: 4470  pushb 112         
01E2: 4460  pushb 96          
01E3: 5108  eval 8            ; the operation 8
01E4: 4400  pushb 0           
01E5: 2300  push.w 176        
01E6: 00B0  .word 176
01E7: 4E37  sysCall 55        ; olol_copyRegion(176, 0, ?, 80, 40, 40, 2, 0) [the id 55]
01E8: 4C08  addSP 8           
L01E9:
01E9: 4402  pushb 2           
01EA: 4E2D  sysCall 45        ; olol_getGlobalScriptVar(2) [the id 45]
01EB: 4C01  addSP 1           
01EC: 4200  pushRetOrPos 0    
01ED: 4907  popReg 7          
01EE: 4507  pushReg 7         ; the register 7
01EF: 4401  pushb 1           
01F0: 5102  eval 2            ; the operation 2
01F1: 2F00  ifNotJmp.w L0201  ; the jump to L0201 if the value is false
01F2: 8201  .word 33281
01F3: 4400  pushb 0           
01F4: 4402  pushb 2           
01F5: 4430  pushb 48          
01F6: 4428  pushb 40          
01F7: 4448  pushb 72          
01F8: 4470  pushb 112         
01F9: 4400  pushb 0           
01FA: 5108  eval 8            ; the operation 8
01FB: 2300  push.w 144        
01FC: 0090  .word 144
01FD: 4400  pushb 0           
01FE: 4E37  sysCall 55        ; olol_copyRegion(0, 144, ?, 72, 40, 48, 2, 0) [the id 55]
01FF: 4C08  addSP 8           
0200: 8239  jmp L0239         ; the jump
L0201:
0201: 4507  pushReg 7         ; the register 7
0202: 4402  pushb 2           
0203: 5102  eval 2            ; the operation 2
0204: 2F00  ifNotJmp.w L0214  ; the jump to L0214 if the value is false
0205: 8214  .word 33300
0206: 4400  pushb 0           
0207: 4402  pushb 2           
0208: 4430  pushb 48          
0209: 4428  pushb 40          
020A: 4448  pushb 72          
020B: 4470  pushb 112         
020C: 4400  pushb 0           
020D: 5108  eval 8            ; the operation 8
020E: 2300  push.w 144        
020F: 0090  .word 144
0210: 4428  pushb 40          
0211: 4E37  sysCall 55        ; olol_copyRegion(40, 144, ?, 72, 40, 48, 2, 0) [the id 55]
0212: 4C08  addSP 8           
0213: 8239  jmp L0239         ; the jump
L0214:
0214: 4507  pushReg 7         ; the register 7
0215: 4403  pushb 3           
0216: 5102  eval 2            ; the operation 2
0217: 2F00  ifNotJmp.w L0227  ; the jump to L0227 if the value is false
0218: 8227  .word 33319
0219: 4400  pushb 0           
021A: 4402  pushb 2           
021B: 4430  pushb 48          
021C: 4428  pushb 40          
021D: 4448  pushb 72          
021E: 4470  pushb 112         
021F: 4400  pushb 0           
0220: 5108  eval 8            ; the operation 8
0221: 2300  push.w 144        
0222: 0090  .word 144
0223: 4450  pushb 80          
0224: 4E37  sysCall 55        ; olol_copyRegion(80, 144, ?, 72, 40, 48, 2, 0) [the id 55]
0225: 4C08  addSP 8           
0226: 8239  jmp L0239         ; the jump
L0227:
0227: 4507  pushReg 7         ; the register 7
0228: 4404  pushb 4           
0229: 5102  eval 2            ; the operation 2
022A: 2F00  ifNotJmp.w L0239  ; the jump to L0239 if the value is false
022B: 8239  .word 33337
022C: 4400  pushb 0           
022D: 4402  pushb 2           
022E: 4430  pushb 48          
022F: 4428  pushb 40          
0230: 4448  pushb 72          
0231: 4470  pushb 112         
0232: 4400  pushb 0           
0233: 5108  eval 8            ; the operation 8
0234: 2300  push.w 144        
0235: 0090  .word 144
0236: 4478  pushb 120         
0237: 4E37  sysCall 55        ; olol_copyRegion(120, 144, ?, 72, 40, 48, 2, 0) [the id 55]
0238: 4C08  addSP 8           
L0239:
0239: 4801  popRetOrPos 1     
L023A:
023A: 4E53  sysCall 83        ; olol_getItemInHand() [the id 83]
023B: 4200  pushRetOrPos 0    
023C: 4907  popReg 7          
023D: 4E6A  sysCall 106       ; olol_stopPortraitSpeechAnim() [the id 106]
023E: 4507  pushReg 7         ; the register 7
023F: 4400  pushb 0           
0240: 5102  eval 2            ; the operation 2
0241: 2F00  ifNotJmp.w L024A  ; the jump to L024A if the value is false
0242: 824A  .word 33354
0243: 444D  pushb 77          
0244: 4400  pushb 0           
0245: 4401  pushb 1           
0246: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(1, 0, 77) [the id 94]
0247: 4C03  addSP 3           
0248: 4801  popRetOrPos 1     
0249: 8278  jmp L0278         ; the jump
L024A:
024A: 4404  pushb 4           
024B: 4507  pushReg 7         ; the register 7
024C: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
024D: 4C02  addSP 2           
024E: 4200  pushRetOrPos 0    
024F: 4703  pushBPAdd 3       ; the frame
0250: 5102  eval 2            ; the operation 2
0251: 2F00  ifNotJmp.w L0270  ; the jump to L0270 if the value is false
0252: 8270  .word 33392
0253: 4702  pushBPAdd 2       ; the frame
0254: 4701  pushBPAdd 1       ; the frame
0255: 4E5A  sysCall 90        ; olol_getWallFlags(?, ?) [the id 90]
0256: 4C02  addSP 2           
0257: 4200  pushRetOrPos 0    
0258: 4907  popReg 7          
0259: 4507  pushReg 7         ; the register 7
025A: 4400  pushb 0           
025B: 510E  eval 14           ; the operation 14
025C: 2F00  ifNotJmp.w L0264  ; the jump to L0264 if the value is false
025D: 8264  .word 33380
025E: 444E  pushb 78          
025F: 4400  pushb 0           
0260: 4401  pushb 1           
0261: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(1, 0, 78) [the id 94]
0262: 4C03  addSP 3           
0263: 4801  popRetOrPos 1     
L0264:
0264: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
0265: 4428  pushb 40          
0266: 4E57  sysCall 87        ; olol_playSoundEffect(40) [the id 87]
0267: 4C01  addSP 1           
0268: 441E  pushb 30          
0269: 4E06  sysCall 6         ; olol_delay(30) [the id 6]
026A: 4C01  addSP 1           
026B: 4401  pushb 1           
026C: 4701  pushBPAdd 1       ; the frame
026D: 4E31  sysCall 49        ; olol_triggerDoorSwitch(?, 1) [the id 49]
026E: 4C02  addSP 2           
026F: 8278  jmp L0278         ; the jump
L0270:
0270: 444F  pushb 79          
0271: 4400  pushb 0           
0272: 4401  pushb 1           
0273: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(1, 0, 79) [the id 94]
0274: 4C03  addSP 3           
0275: 4429  pushb 41          
0276: 4E57  sysCall 87        ; olol_playSoundEffect(41) [the id 87]
0277: 4C01  addSP 1           
L0278:
0278: 4801  popRetOrPos 1     
L0279:
0279: 4402  pushb 2           
027A: 4400  pushb 0           
027B: 4460  pushb 96          
027C: 2300  push.w 128        
027D: 0080  .word 128
027E: 4400  pushb 0           
027F: 4400  pushb 0           
0280: 4706  pushBPAdd 6       ; the frame
0281: 4705  pushBPAdd 5       ; the frame
0282: 4E37  sysCall 55        ; olol_copyRegion(?, ?, 0, 0, 128, 96, 0, 2) [the id 55]
0283: 4C08  addSP 8           
0284: 4701  pushBPAdd 1       ; the frame
0285: 4401  pushb 1           
0286: 4E4E  sysCall 78        ; olol_loadTimScript(1, ?) [the id 78]
0287: 4C02  addSP 2           
0288: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
0289: 4704  pushBPAdd 4       ; the frame
028A: 44FF  pushb -1          
028B: 5102  eval 2            ; the operation 2
028C: 4704  pushBPAdd 4       ; the frame
028D: 4E08  sysCall 8         ; olol_testGameFlag(?) [the id 8]
028E: 4C01  addSP 1           
028F: 4200  pushRetOrPos 0    
0290: 4400  pushb 0           
0291: 5102  eval 2            ; the operation 2
0292: 5101  eval 1            ; the operation 1
0293: 2F00  ifNotJmp.w L02A3  ; the jump to L02A3 if the value is false
0294: 82A3  .word 33443
0295: 4400  pushb 0           
0296: 4702  pushBPAdd 2       ; the frame
0297: 4E7A  sysCall 122       ; olol_playDialogueTalkText(?) [the id 122]
0298: 4C02  addSP 2           
0299: 4704  pushBPAdd 4       ; the frame
029A: 44FF  pushb -1          
029B: 5103  eval 3            ; the operation 3
029C: 2F00  ifNotJmp.w L02A2  ; the jump to L02A2 if the value is false
029D: 82A2  .word 33442
029E: 4401  pushb 1           
029F: 4704  pushBPAdd 4       ; the frame
02A0: 4E07  sysCall 7         ; olol_setGameFlag(?, 1) [the id 7]
02A1: 4C02  addSP 2           
L02A2:
02A2: 82A7  jmp L02A7         ; the jump
L02A3:
02A3: 4400  pushb 0           
02A4: 4703  pushBPAdd 3       ; the frame
02A5: 4E7A  sysCall 122       ; olol_playDialogueTalkText(?) [the id 122]
02A6: 4C02  addSP 2           
L02A7:
02A7: 4401  pushb 1           
02A8: 4401  pushb 1           
02A9: 4E4F  sysCall 79        ; olol_runTimScript(1, 1) [the id 79]
02AA: 4C02  addSP 2           
02AB: 4401  pushb 1           
02AC: 4E50  sysCall 80        ; olol_releaseTimScript(1) [the id 80]
02AD: 4C01  addSP 1           
02AE: 4400  pushb 0           
02AF: 4402  pushb 2           
02B0: 4460  pushb 96          
02B1: 2300  push.w 128        
02B2: 0080  .word 128
02B3: 4706  pushBPAdd 6       ; the frame
02B4: 4705  pushBPAdd 5       ; the frame
02B5: 4400  pushb 0           
02B6: 4400  pushb 0           
02B7: 4E37  sysCall 55        ; olol_copyRegion(0, 0, ?, ?, 128, 96, 2, 0) [the id 55]
02B8: 4C08  addSP 8           
02B9: 4801  popRetOrPos 1     
L02BA:
02BA: 4429  pushb 41          
02BB: 4E08  sysCall 8         ; olol_testGameFlag(41) [the id 8]
02BC: 4C01  addSP 1           
02BD: 4200  pushRetOrPos 0    
02BE: 4401  pushb 1           
02BF: 5102  eval 2            ; the operation 2
02C0: 2F00  ifNotJmp.w L02C7  ; the jump to L02C7 if the value is false
02C1: 82C7  .word 33479
02C2: 2300  push.w 254        
02C3: 00FE  .word 254
02C4: 4E64  sysCall 100       ; olol_playMusicTrack(254) [the id 100]
02C5: 4C01  addSP 1           
02C6: 82CB  jmp L02CB         ; the jump
L02C7:
02C7: 2300  push.w 250        
02C8: 00FA  .word 250
02C9: 4E64  sysCall 100       ; olol_playMusicTrack(250) [the id 100]
02CA: 4C01  addSP 1           
L02CB:
02CB: 4801  popRetOrPos 1     
L02CC:
02CC: 4458  pushb 88          
02CD: 4E08  sysCall 8         ; olol_testGameFlag(88) [the id 8]
02CE: 4C01  addSP 1           
02CF: 4200  pushRetOrPos 0    
02D0: 2F00  ifNotJmp.w L02DD  ; the jump to L02DD if the value is false
02D1: 82DD  .word 33501
02D2: 2300  push.w 128        
02D3: 0080  .word 128
02D4: 4400  pushb 0           
02D5: 4400  pushb 0           
02D6: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 128) [the id 94]
02D7: 4C03  addSP 3           
02D8: 4400  pushb 0           
02D9: 4458  pushb 88          
02DA: 4E07  sysCall 7         ; olol_setGameFlag(88, 0) [the id 7]
02DB: 4C02  addSP 2           
02DC: 82E7  jmp L02E7         ; the jump
L02DD:
02DD: 2300  push.w 129        
02DE: 0081  .word 129
02DF: 4400  pushb 0           
02E0: 4400  pushb 0           
02E1: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 129) [the id 94]
02E2: 4C03  addSP 3           
02E3: 4401  pushb 1           
02E4: 4458  pushb 88          
02E5: 4E07  sysCall 7         ; olol_setGameFlag(88, 1) [the id 7]
02E6: 4C02  addSP 2           
L02E7:
02E7: 4801  popRetOrPos 1     
L02E8:
02E8: 4701  pushBPAdd 1       ; the frame
02E9: 44FF  pushb -1          
02EA: 5102  eval 2            ; the operation 2
02EB: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
02EC: 4200  pushRetOrPos 0    
02ED: 4701  pushBPAdd 1       ; the frame
02EE: 4402  pushb 2           
02EF: 5111  eval 17           ; the operation 17
02F0: 5102  eval 2            ; the operation 2
02F1: 5101  eval 1            ; the operation 1
02F2: 2F00  ifNotJmp.w L031A  ; the jump to L031A if the value is false
02F3: 831A  .word 33562
02F4: 4427  pushb 39          
02F5: 4E08  sysCall 8         ; olol_testGameFlag(39) [the id 8]
02F6: 4C01  addSP 1           
02F7: 4200  pushRetOrPos 0    
02F8: 4400  pushb 0           
02F9: 5102  eval 2            ; the operation 2
02FA: 2F00  ifNotJmp.w L0318  ; the jump to L0318 if the value is false
02FB: 8318  .word 33560
02FC: 4704  pushBPAdd 4       ; the frame
02FD: 4E08  sysCall 8         ; olol_testGameFlag(?) [the id 8]
02FE: 4C01  addSP 1           
02FF: 4200  pushRetOrPos 0    
0300: 4400  pushb 0           
0301: 5102  eval 2            ; the operation 2
0302: 2F00  ifNotJmp.w L030E  ; the jump to L030E if the value is false
0303: 830E  .word 33550
0304: 4702  pushBPAdd 2       ; the frame
0305: 4400  pushb 0           
0306: 4400  pushb 0           
0307: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, ?) [the id 94]
0308: 4C03  addSP 3           
0309: 4401  pushb 1           
030A: 4704  pushBPAdd 4       ; the frame
030B: 4E07  sysCall 7         ; olol_setGameFlag(?, 1) [the id 7]
030C: 4C02  addSP 2           
030D: 8317  jmp L0317         ; the jump
L030E:
030E: 4703  pushBPAdd 3       ; the frame
030F: 4400  pushb 0           
0310: 4400  pushb 0           
0311: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, ?) [the id 94]
0312: 4C03  addSP 3           
0313: 4400  pushb 0           
0314: 4704  pushBPAdd 4       ; the frame
0315: 4E07  sysCall 7         ; olol_setGameFlag(?, 0) [the id 7]
0316: 4C02  addSP 2           
L0317:
0317: 831A  jmp L031A         ; the jump
L0318:
0318: 4201  pushRetOrPos 1    
0319: 82CC  jmp L02CC         ; the jump
L031A:
031A: 4801  popRetOrPos 1     
L031B:
031B: 4400  pushb 0           
031C: 4401  pushb 1           
031D: 4E2F  sysCall 47        ; olol_getGlobalVar(1, 0) [the id 47]
031E: 4C02  addSP 2           
031F: 4200  pushRetOrPos 0    
0320: 4701  pushBPAdd 1       ; the frame
0321: 4402  pushb 2           
0322: 5111  eval 17           ; the operation 17
0323: 5102  eval 2            ; the operation 2
0324: 2F00  ifNotJmp.w L0336  ; the jump to L0336 if the value is false
0325: 8336  .word 33590
0326: 4427  pushb 39          
0327: 4E08  sysCall 8         ; olol_testGameFlag(39) [the id 8]
0328: 4C01  addSP 1           
0329: 4200  pushRetOrPos 0    
032A: 4400  pushb 0           
032B: 5102  eval 2            ; the operation 2
032C: 2F00  ifNotJmp.w L0334  ; the jump to L0334 if the value is false
032D: 8334  .word 33588
032E: 4702  pushBPAdd 2       ; the frame
032F: 4400  pushb 0           
0330: 4400  pushb 0           
0331: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, ?) [the id 94]
0332: 4C03  addSP 3           
0333: 8336  jmp L0336         ; the jump
L0334:
0334: 4201  pushRetOrPos 1    
0335: 82CC  jmp L02CC         ; the jump
L0336:
0336: 4801  popRetOrPos 1     
L0337:
0337: 4704  pushBPAdd 4       ; the frame
0338: 4EBD  sysCall -67       ; olol_getItemPrice(?) [the id 189]
0339: 4C01  addSP 1           
033A: 4200  pushRetOrPos 0    
033B: 4B04  popBPAdd 4        ; the frame
033C: 4705  pushBPAdd 5       ; the frame
033D: 44FF  pushb -1          
033E: 5102  eval 2            ; the operation 2
033F: 4705  pushBPAdd 5       ; the frame
0340: 4E08  sysCall 8         ; olol_testGameFlag(?) [the id 8]
0341: 4C01  addSP 1           
0342: 4200  pushRetOrPos 0    
0343: 4400  pushb 0           
0344: 5102  eval 2            ; the operation 2
0345: 5101  eval 1            ; the operation 1
0346: 2F00  ifNotJmp.w L0399  ; the jump to L0399 if the value is false
0347: 8399  .word 33689
0348: 4701  pushBPAdd 1       ; the frame
0349: 44FF  pushb -1          
034A: 5103  eval 3            ; the operation 3
034B: 2F00  ifNotJmp.w L0359  ; the jump to L0359 if the value is false
034C: 8359  .word 33625
034D: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
034E: 4701  pushBPAdd 1       ; the frame
034F: 4E7A  sysCall 122       ; olol_playDialogueTalkText(?) [the id 122]
0350: 4C01  addSP 1           
0351: 44FF  pushb -1          
0352: 44FF  pushb -1          
0353: 445A  pushb 90          
0354: 4401  pushb 1           
0355: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
0356: 4C04  addSP 4           
0357: 4201  pushRetOrPos 1    
0358: 8101  jmp L0101         ; the jump
L0359:
0359: 4704  pushBPAdd 4       ; the frame
035A: 4702  pushBPAdd 2       ; the frame
035B: 4E7A  sysCall 122       ; olol_playDialogueTalkText(?) [the id 122]
035C: 4C02  addSP 2           
035D: 4706  pushBPAdd 6       ; the frame
035E: 4704  pushBPAdd 4       ; the frame
035F: 4EBC  sysCall -68       ; olol_queueSpeech(?, ?) [the id 188]
0360: 4C02  addSP 2           
0361: 44FF  pushb -1          
0362: 445D  pushb 93          
0363: 445C  pushb 92          
0364: 4402  pushb 2           
0365: 4E45  sysCall 69        ; olol_setupDialogueButtons(2, 92, 93, -1) [the id 69]
0366: 4C04  addSP 4           
0367: 4201  pushRetOrPos 1    
0368: 8101  jmp L0101         ; the jump
0369: 4507  pushReg 7         ; the register 7
036A: 4401  pushb 1           
036B: 5102  eval 2            ; the operation 2
036C: 2F00  ifNotJmp.w L0399  ; the jump to L0399 if the value is false
036D: 8399  .word 33689
036E: 4704  pushBPAdd 4       ; the frame
036F: 4E47  sysCall 71        ; olol_checkMoney(?) [the id 71]
0370: 4C01  addSP 1           
0371: 4200  pushRetOrPos 0    
0372: 4401  pushb 1           
0373: 5102  eval 2            ; the operation 2
0374: 2F00  ifNotJmp.w L038C  ; the jump to L038C if the value is false
0375: 838C  .word 33676
0376: 4705  pushBPAdd 5       ; the frame
0377: 44FF  pushb -1          
0378: 5103  eval 3            ; the operation 3
0379: 2F00  ifNotJmp.w L037F  ; the jump to L037F if the value is false
037A: 837F  .word 33663
037B: 4401  pushb 1           
037C: 4705  pushBPAdd 5       ; the frame
037D: 4E07  sysCall 7         ; olol_setGameFlag(?, 1) [the id 7]
037E: 4C02  addSP 2           
L037F:
037F: 4704  pushBPAdd 4       ; the frame
0380: 5001  negate 1          
0381: 4E46  sysCall 70        ; olol_giveTakeMoney(?) [the id 70]
0382: 4C01  addSP 1           
0383: 4400  pushb 0           
0384: 4400  pushb 0           
0385: 4703  pushBPAdd 3       ; the frame
0386: 4E49  sysCall 73        ; olol_createHandItem(?, 0, 0) [the id 73]
0387: 4C03  addSP 3           
0388: 4401  pushb 1           
0389: 4800  popRetOrPos 0     
038A: 4801  popRetOrPos 1     
038B: 8399  jmp L0399         ; the jump
L038C:
038C: 4457  pushb 87          
038D: 4401  pushb 1           
038E: 4400  pushb 0           
038F: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 1, 87) [the id 94]
0390: 4C03  addSP 3           
0391: 44FF  pushb -1          
0392: 44FF  pushb -1          
0393: 445A  pushb 90          
0394: 4401  pushb 1           
0395: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
0396: 4C04  addSP 4           
0397: 4201  pushRetOrPos 1    
0398: 8110  jmp L0110         ; the jump
L0399:
0399: 4400  pushb 0           
039A: 4800  popRetOrPos 0     
039B: 4801  popRetOrPos 1     
039C: 4801  popRetOrPos 1     
L039D:
039D: 4405  pushb 5           
039E: 4404  pushb 4           
039F: 4401  pushb 1           
03A0: 4402  pushb 2           
03A1: 4E1A  sysCall 26        ; olol_playAnimationPart(2, 1, 4, 5) [the id 26]
03A2: 4C04  addSP 4           
03A3: 4400  pushb 0           
03A4: 4400  pushb 0           
03A5: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
03A6: 4C02  addSP 2           
03A7: 4458  pushb 88          
03A8: 4401  pushb 1           
03A9: 4201  pushRetOrPos 1    
03AA: 80E2  jmp L00E2         ; the jump
03AB: 4C02  addSP 2           
03AC: 4801  popRetOrPos 1     
03AD: FFFF  .word 65535         ; the mask of the trigger of the function 1024
=== the function 1024: the descriptor 0xFFFF at the word 941, the code at 942
L03AE:
03AE: 4401  pushb 1           
03AF: 4E08  sysCall 8         ; olol_testGameFlag(1) [the id 8]
03B0: 4C01  addSP 1           
03B1: 4200  pushRetOrPos 0    
03B2: 4400  pushb 0           
03B3: 5102  eval 2            ; the operation 2
03B4: 2F00  ifNotJmp.w L03C2  ; the jump to L03C2 if the value is false
03B5: 83C2  .word 33730
03B6: 4400  pushb 0           
03B7: 4400  pushb 0           
03B8: 4E2E  sysCall 46        ; olol_setGlobalScriptVar(0, 0) [the id 46]
03B9: 4C02  addSP 2           
03BA: 4400  pushb 0           
03BB: 4402  pushb 2           
03BC: 4E2E  sysCall 46        ; olol_setGlobalScriptVar(2, 0) [the id 46]
03BD: 4C02  addSP 2           
03BE: 4400  pushb 0           
03BF: 4401  pushb 1           
03C0: 4E2E  sysCall 46        ; olol_setGlobalScriptVar(1, 0) [the id 46]
03C1: 4C02  addSP 2           
L03C2:
03C2: 4427  pushb 39          
03C3: 4E08  sysCall 8         ; olol_testGameFlag(39) [the id 8]
03C4: 4C01  addSP 1           
03C5: 4200  pushRetOrPos 0    
03C6: 4401  pushb 1           
03C7: 5102  eval 2            ; the operation 2
03C8: 4428  pushb 40          
03C9: 4E08  sysCall 8         ; olol_testGameFlag(40) [the id 8]
03CA: 4C01  addSP 1           
03CB: 4200  pushRetOrPos 0    
03CC: 4400  pushb 0           
03CD: 5102  eval 2            ; the operation 2
03CE: 5100  eval 0            ; the operation 0
03CF: 2F00  ifNotJmp.w L03E6  ; the jump to L03E6 if the value is false
03D0: 83E6  .word 33766
03D1: 2300  push.w 557        
03D2: 022D  .word 557
03D3: 4402  pushb 2           
03D4: 4400  pushb 0           
03D5: 4E5B  sysCall 91        ; olol_changeMonsterStat(0, 2, 557) [the id 91]
03D6: 4C03  addSP 3           
03D7: 4402  pushb 2           
03D8: 4403  pushb 3           
03D9: 4400  pushb 0           
03DA: 4E5B  sysCall 91        ; olol_changeMonsterStat(0, 3, 2) [the id 91]
03DB: 4C03  addSP 3           
03DC: 4403  pushb 3           
03DD: 2300  push.w 128        
03DE: 0080  .word 128
03DF: 2300  push.w 128        
03E0: 0080  .word 128
03E1: 2300  push.w 558        
03E2: 022E  .word 558
03E3: 4400  pushb 0           
03E4: 4E44  sysCall 68        ; olol_moveMonster(0, 558, 128, 128, 3) [the id 68]
03E5: 4C05  addSP 5           
L03E6:
03E6: 440F  pushb 15          
03E7: 4400  pushb 0           
03E8: 4E48  sysCall 72        ; olol_setScriptTimer(0, 15) [the id 72]
03E9: 4C02  addSP 2           
03EA: 443C  pushb 60          
03EB: 4401  pushb 1           
03EC: 4E48  sysCall 72        ; olol_setScriptTimer(1, 60) [the id 72]
03ED: 4C02  addSP 2           
03EE: 4429  pushb 41          
03EF: 4E08  sysCall 8         ; olol_testGameFlag(41) [the id 8]
03F0: 4C01  addSP 1           
03F1: 4200  pushRetOrPos 0    
03F2: 4401  pushb 1           
03F3: 5102  eval 2            ; the operation 2
03F4: 2F00  ifNotJmp.w L03FB  ; the jump to L03FB if the value is false
03F5: 83FB  .word 33787
03F6: 2300  push.w 254        
03F7: 00FE  .word 254
03F8: 4E1E  sysCall 30        ; olol_setMusicTrack(254) [the id 30]
03F9: 4C01  addSP 1           
03FA: 83FF  jmp L03FF         ; the jump
L03FB:
03FB: 2300  push.w 250        
03FC: 00FA  .word 250
03FD: 4E1E  sysCall 30        ; olol_setMusicTrack(250) [the id 30]
03FE: 4C01  addSP 1           
L03FF:
03FF: 4801  popRetOrPos 1     
0400: FFFF  .word 65535         ; the mask of the trigger of the function 1025
=== the function 1025: the descriptor 0xFFFF at the word 1024, the code at 1025
L0401:
0401: 4445  pushb 69          
0402: 4444  pushb 68          
0403: 44FF  pushb -1          
0404: 2300  push.w 429        
0405: 01AD  .word 429
0406: 4E34  sysCall 52        ; olol_updateBlockAnimations(429, -1, 68, 69) [the id 52]
0407: 4C04  addSP 4           
0408: 4801  popRetOrPos 1     
0409: FFFF  .word 65535         ; the mask of the trigger of the function 1026
=== the function 1026: the descriptor 0xFFFF at the word 1033, the code at 1034
L040A:
040A: 4801  popRetOrPos 1     
040B: 0012  .word 18            ; the mask of the trigger of the function 557
=== the function 557: the descriptor 0x0012 at the word 1035, the code at 1036
L040C:
040C: 446E  pushb 110         
040D: 4E08  sysCall 8         ; olol_testGameFlag(110) [the id 8]
040E: 4C01  addSP 1           
040F: 4200  pushRetOrPos 0    
0410: 4400  pushb 0           
0411: 5102  eval 2            ; the operation 2
0412: 2F00  ifNotJmp.w L0447  ; the jump to L0447 if the value is false
0413: 8447  .word 33863
0414: 4400  pushb 0           
0415: 4401  pushb 1           
0416: 4E4E  sysCall 78        ; olol_loadTimScript(1, 0 "b'GUARD6'") [the id 78]
0417: 4C02  addSP 2           
0418: 4408  pushb 8           
0419: 4401  pushb 1           
041A: 510F  eval 15           ; the operation 15
041B: 4404  pushb 4           
041C: 510F  eval 15           ; the operation 15
041D: 4420  pushb 32          
041E: 510F  eval 15           ; the operation 15
041F: 4408  pushb 8           
0420: 4400  pushb 0           
0421: 4470  pushb 112         
0422: 4400  pushb 0           
0423: 4401  pushb 1           
0424: 4E19  sysCall 25        ; olol_initAnimStruct(1 "b'GUARD'", 0, 112, 0, 8, ?) [the id 25]
0425: 4C06  addSP 6           
0426: 4401  pushb 1           
0427: 4E51  sysCall 81        ; olol_initSceneWindowDialogue(1) [the id 81]
0428: 4C01  addSP 1           
0429: 4400  pushb 0           
042A: 4401  pushb 1           
042B: 4201  pushRetOrPos 1    
042C: 8000  jmp L0000         ; the call of the main code of the script
042D: 4C02  addSP 2           
042E: 4E9B  sysCall -101      ; olol_enableSysTimer() [the id 155]
042F: 4401  pushb 1           
0430: 4E52  sysCall 82        ; olol_restoreAfterSceneWindowDialogue(1) [the id 82]
0431: 4C01  addSP 1           
0432: 4400  pushb 0           
0433: 4E1B  sysCall 27        ; olol_freeAnimStruct(0) [the id 27]
0434: 4C01  addSP 1           
0435: 4401  pushb 1           
0436: 4E50  sysCall 80        ; olol_releaseTimScript(1) [the id 80]
0437: 4C01  addSP 1           
0438: 4402  pushb 2           
0439: 2300  push.w 128        
043A: 0080  .word 128
043B: 2300  push.w 128        
043C: 0080  .word 128
043D: 2300  push.w 524        
043E: 020C  .word 524
043F: 4401  pushb 1           
0440: 4E44  sysCall 68        ; olol_moveMonster(1, 524, 128, 128, 2) [the id 68]
0441: 4C05  addSP 5           
0442: 4401  pushb 1           
0443: 446E  pushb 110         
0444: 4E07  sysCall 7         ; olol_setGameFlag(110, 1) [the id 7]
0445: 4C02  addSP 2           
0446: 4801  popRetOrPos 1     
L0447:
0447: 440B  pushb 11          
0448: 4E08  sysCall 8         ; olol_testGameFlag(11) [the id 8]
0449: 4C01  addSP 1           
044A: 4200  pushRetOrPos 0    
044B: 4400  pushb 0           
044C: 5102  eval 2            ; the operation 2
044D: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
044E: 4200  pushRetOrPos 0    
044F: 4402  pushb 2           
0450: 5102  eval 2            ; the operation 2
0451: 5100  eval 0            ; the operation 0
0452: 44FF  pushb -1          
0453: 4E7B  sysCall 123       ; olol_checkMonsterTypeHostility(-1) [the id 123]
0454: 4C01  addSP 1           
0455: 4200  pushRetOrPos 0    
0456: 4400  pushb 0           
0457: 5102  eval 2            ; the operation 2
0458: 5100  eval 0            ; the operation 0
0459: 2F00  ifNotJmp.w L048E  ; the jump to L048E if the value is false
045A: 848E  .word 33934
045B: 4400  pushb 0           
045C: 4401  pushb 1           
045D: 4E4E  sysCall 78        ; olol_loadTimScript(1, 0 "b'GUARD6'") [the id 78]
045E: 4C02  addSP 2           
045F: 4408  pushb 8           
0460: 4401  pushb 1           
0461: 510F  eval 15           ; the operation 15
0462: 4404  pushb 4           
0463: 510F  eval 15           ; the operation 15
0464: 4420  pushb 32          
0465: 510F  eval 15           ; the operation 15
0466: 4408  pushb 8           
0467: 4400  pushb 0           
0468: 4470  pushb 112         
0469: 4400  pushb 0           
046A: 4401  pushb 1           
046B: 4E19  sysCall 25        ; olol_initAnimStruct(1 "b'GUARD'", 0, 112, 0, 8, ?) [the id 25]
046C: 4C06  addSP 6           
046D: 4401  pushb 1           
046E: 4E51  sysCall 81        ; olol_initSceneWindowDialogue(1) [the id 81]
046F: 4C01  addSP 1           
0470: 4404  pushb 4           
0471: 4E08  sysCall 8         ; olol_testGameFlag(4) [the id 8]
0472: 4C01  addSP 1           
0473: 4200  pushRetOrPos 0    
0474: 4400  pushb 0           
0475: 5102  eval 2            ; the operation 2
0476: 2F00  ifNotJmp.w L047E  ; the jump to L047E if the value is false
0477: 847E  .word 33918
0478: 4401  pushb 1           
0479: 4401  pushb 1           
047A: 4201  pushRetOrPos 1    
047B: 8000  jmp L0000         ; the call of the main code of the script
047C: 4C02  addSP 2           
047D: 8483  jmp L0483         ; the jump
L047E:
047E: 444B  pushb 75          
047F: 4401  pushb 1           
0480: 4201  pushRetOrPos 1    
0481: 8000  jmp L0000         ; the call of the main code of the script
0482: 4C02  addSP 2           
L0483:
0483: 4E9B  sysCall -101      ; olol_enableSysTimer() [the id 155]
0484: 4401  pushb 1           
0485: 4E52  sysCall 82        ; olol_restoreAfterSceneWindowDialogue(1) [the id 82]
0486: 4C01  addSP 1           
0487: 4400  pushb 0           
0488: 4E1B  sysCall 27        ; olol_freeAnimStruct(0) [the id 27]
0489: 4C01  addSP 1           
048A: 4401  pushb 1           
048B: 4E50  sysCall 80        ; olol_releaseTimScript(1) [the id 80]
048C: 4C01  addSP 1           
048D: 4801  popRetOrPos 1     
L048E:
048E: 4801  popRetOrPos 1     
048F: 0002  .word 2             ; the mask of the trigger of the function 526
=== the function 526: the descriptor 0x0002 at the word 1167, the code at 1168
L0490:
0490: 4801  popRetOrPos 1     
0491: 0002  .word 2             ; the mask of the trigger of the function 269
=== the function 269: the descriptor 0x0002 at the word 1169, the code at 1170
L0492:
0492: 4417  pushb 23          
0493: 4E08  sysCall 8         ; olol_testGameFlag(23) [the id 8]
0494: 4C01  addSP 1           
0495: 4200  pushRetOrPos 0    
0496: 2F00  ifNotJmp.w L04AF  ; the jump to L04AF if the value is false
0497: 84AF  .word 33967
0498: 4400  pushb 0           
0499: 4417  pushb 23          
049A: 4E07  sysCall 7         ; olol_setGameFlag(23, 0) [the id 7]
049B: 4C02  addSP 2           
049C: 4403  pushb 3           
049D: 4440  pushb 64          
049E: 2300  push.w 128        
049F: 0080  .word 128
04A0: 2300  push.w 271        
04A1: 010F  .word 271
04A2: 4402  pushb 2           
04A3: 4E44  sysCall 68        ; olol_moveMonster(2, 271, 128, 64, 3) [the id 68]
04A4: 4C05  addSP 5           
04A5: 4403  pushb 3           
04A6: 2300  push.w 192        
04A7: 00C0  .word 192
04A8: 2300  push.w 128        
04A9: 0080  .word 128
04AA: 2300  push.w 271        
04AB: 010F  .word 271
04AC: 4403  pushb 3           
04AD: 4E44  sysCall 68        ; olol_moveMonster(3, 271, 128, 192, 3) [the id 68]
04AE: 4C05  addSP 5           
L04AF:
04AF: 4801  popRetOrPos 1     
04B0: 0012  .word 18            ; the mask of the trigger of the function 270
=== the function 270: the descriptor 0x0012 at the word 1200, the code at 1201
L04B1:
04B1: 44FF  pushb -1          
04B2: 4E7B  sysCall 123       ; olol_checkMonsterTypeHostility(-1) [the id 123]
04B3: 4C01  addSP 1           
04B4: 4200  pushRetOrPos 0    
04B5: 2F00  ifNotJmp.w L04B8  ; the jump to L04B8 if the value is false
04B6: 84B8  .word 33976
04B7: 4801  popRetOrPos 1     
L04B8:
04B8: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
04B9: 4200  pushRetOrPos 0    
04BA: 4401  pushb 1           
04BB: 5103  eval 3            ; the operation 3
04BC: 4417  pushb 23          
04BD: 4E08  sysCall 8         ; olol_testGameFlag(23) [the id 8]
04BE: 4C01  addSP 1           
04BF: 4200  pushRetOrPos 0    
04C0: 5101  eval 1            ; the operation 1
04C1: 2F00  ifNotJmp.w L04C4  ; the jump to L04C4 if the value is false
04C2: 84C4  .word 33988
04C3: 4801  popRetOrPos 1     
L04C4:
04C4: 4404  pushb 4           
04C5: 4E08  sysCall 8         ; olol_testGameFlag(4) [the id 8]
04C6: 4C01  addSP 1           
04C7: 4200  pushRetOrPos 0    
04C8: 4400  pushb 0           
04C9: 5102  eval 2            ; the operation 2
04CA: 2F00  ifNotJmp.w L0508  ; the jump to L0508 if the value is false
04CB: 8508  .word 34056
04CC: 4400  pushb 0           
04CD: 4E02  sysCall 2         ; olol_drawScene(0) [the id 2]
04CE: 4C01  addSP 1           
04CF: 4400  pushb 0           
04D0: 4404  pushb 4           
04D1: 4401  pushb 1           
04D2: 4E03  sysCall 3         ; olol_rollDice(1, 4) [the id 3]
04D3: 4C03  addSP 3           
04D4: 4200  pushRetOrPos 0    
04D5: 4403  pushb 3           
04D6: 5104  eval 4            ; the operation 4
04D7: 2F00  ifNotJmp.w L04E5  ; the jump to L04E5 if the value is false
04D8: 84E5  .word 34021
04D9: 4402  pushb 2           
04DA: 4400  pushb 0           
04DB: 4E4E  sysCall 78        ; olol_loadTimScript(0, 2 "b'GUARD1'") [the id 78]
04DC: 4C02  addSP 2           
04DD: 4401  pushb 1           
04DE: 4400  pushb 0           
04DF: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
04E0: 4C02  addSP 2           
04E1: 4400  pushb 0           
04E2: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
04E3: 4C01  addSP 1           
04E4: 84F0  jmp L04F0         ; the jump
L04E5:
04E5: 4403  pushb 3           
04E6: 4400  pushb 0           
04E7: 4E4E  sysCall 78        ; olol_loadTimScript(0, 3 "b'GUARD2'") [the id 78]
04E8: 4C02  addSP 2           
04E9: 4401  pushb 1           
04EA: 4400  pushb 0           
04EB: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
04EC: 4C02  addSP 2           
04ED: 4400  pushb 0           
04EE: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
04EF: 4C01  addSP 1           
L04F0:
04F0: 4401  pushb 1           
04F1: 4417  pushb 23          
04F2: 4E07  sysCall 7         ; olol_setGameFlag(23, 1) [the id 7]
04F3: 4C02  addSP 2           
04F4: 4402  pushb 2           
04F5: 2300  push.w 192        
04F6: 00C0  .word 192
04F7: 2300  push.w 128        
04F8: 0080  .word 128
04F9: 2300  push.w 239        
04FA: 00EF  .word 239
04FB: 4402  pushb 2           
04FC: 4E44  sysCall 68        ; olol_moveMonster(2, 239, 128, 192, 2) [the id 68]
04FD: 4C05  addSP 5           
04FE: 4400  pushb 0           
04FF: 4440  pushb 64          
0500: 2300  push.w 128        
0501: 0080  .word 128
0502: 2300  push.w 303        
0503: 012F  .word 303
0504: 4403  pushb 3           
0505: 4E44  sysCall 68        ; olol_moveMonster(3, 303, 128, 64, 0) [the id 68]
0506: 4C05  addSP 5           
0507: 4801  popRetOrPos 1     
L0508:
0508: 4400  pushb 0           
0509: 4401  pushb 1           
050A: 4E4E  sysCall 78        ; olol_loadTimScript(1, 0 "b'GUARD6'") [the id 78]
050B: 4C02  addSP 2           
050C: 4400  pushb 0           
050D: 4404  pushb 4           
050E: 4401  pushb 1           
050F: 4E03  sysCall 3         ; olol_rollDice(1, 4) [the id 3]
0510: 4C03  addSP 3           
0511: 4200  pushRetOrPos 0    
0512: 4403  pushb 3           
0513: 5104  eval 4            ; the operation 4
0514: 2F00  ifNotJmp.w L0525  ; the jump to L0525 if the value is false
0515: 8525  .word 34085
0516: 4408  pushb 8           
0517: 4401  pushb 1           
0518: 510F  eval 15           ; the operation 15
0519: 4404  pushb 4           
051A: 510F  eval 15           ; the operation 15
051B: 4420  pushb 32          
051C: 510F  eval 15           ; the operation 15
051D: 4408  pushb 8           
051E: 4400  pushb 0           
051F: 4470  pushb 112         
0520: 4400  pushb 0           
0521: 4401  pushb 1           
0522: 4E19  sysCall 25        ; olol_initAnimStruct(1 "b'GUARD'", 0, 112, 0, 8, ?) [the id 25]
0523: 4C06  addSP 6           
0524: 8533  jmp L0533         ; the jump
L0525:
0525: 4408  pushb 8           
0526: 4401  pushb 1           
0527: 510F  eval 15           ; the operation 15
0528: 4404  pushb 4           
0529: 510F  eval 15           ; the operation 15
052A: 4420  pushb 32          
052B: 510F  eval 15           ; the operation 15
052C: 4408  pushb 8           
052D: 4400  pushb 0           
052E: 4470  pushb 112         
052F: 4400  pushb 0           
0530: 4404  pushb 4           
0531: 4E19  sysCall 25        ; olol_initAnimStruct(4 "b'CLEANGD'", 0, 112, 0, 8, ?) [the id 25]
0532: 4C06  addSP 6           
L0533:
0533: 4401  pushb 1           
0534: 4E51  sysCall 81        ; olol_initSceneWindowDialogue(1) [the id 81]
0535: 4C01  addSP 1           
0536: 4427  pushb 39          
0537: 4E08  sysCall 8         ; olol_testGameFlag(39) [the id 8]
0538: 4C01  addSP 1           
0539: 4200  pushRetOrPos 0    
053A: 4400  pushb 0           
053B: 5102  eval 2            ; the operation 2
053C: 2F00  ifNotJmp.w L0559  ; the jump to L0559 if the value is false
053D: 8559  .word 34137
053E: 2300  push.w 139        
053F: 008B  .word 139
0540: 4401  pushb 1           
0541: 4201  pushRetOrPos 1    
0542: 8000  jmp L0000         ; the call of the main code of the script
0543: 4C02  addSP 2           
0544: 2300  push.w 140        
0545: 008C  .word 140
0546: 4401  pushb 1           
0547: 4400  pushb 0           
0548: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 1, 140) [the id 94]
0549: 4C03  addSP 3           
054A: 44FF  pushb -1          
054B: 44FF  pushb -1          
054C: 445B  pushb 91          
054D: 4401  pushb 1           
054E: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 91, -1, -1) [the id 69]
054F: 4C04  addSP 4           
0550: 4201  pushRetOrPos 1    
0551: 8110  jmp L0110         ; the jump
0552: 2300  push.w 141        
0553: 008D  .word 141
0554: 4401  pushb 1           
0555: 4201  pushRetOrPos 1    
0556: 8000  jmp L0000         ; the call of the main code of the script
0557: 4C02  addSP 2           
0558: 8599  jmp L0599         ; the jump
L0559:
0559: 4429  pushb 41          
055A: 4E08  sysCall 8         ; olol_testGameFlag(41) [the id 8]
055B: 4C01  addSP 1           
055C: 4200  pushRetOrPos 0    
055D: 4400  pushb 0           
055E: 5102  eval 2            ; the operation 2
055F: 2F00  ifNotJmp.w L0593  ; the jump to L0593 if the value is false
0560: 8593  .word 34195
0561: 2300  push.w 142        
0562: 008E  .word 142
0563: 4401  pushb 1           
0564: 4201  pushRetOrPos 1    
0565: 8000  jmp L0000         ; the call of the main code of the script
0566: 4C02  addSP 2           
0567: 2300  push.w 143        
0568: 008F  .word 143
0569: 4401  pushb 1           
056A: 4400  pushb 0           
056B: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 1, 143) [the id 94]
056C: 4C03  addSP 3           
056D: 44FF  pushb -1          
056E: 44FF  pushb -1          
056F: 445B  pushb 91          
0570: 4401  pushb 1           
0571: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 91, -1, -1) [the id 69]
0572: 4C04  addSP 4           
0573: 4201  pushRetOrPos 1    
0574: 8110  jmp L0110         ; the jump
0575: 2300  push.w 144        
0576: 0090  .word 144
0577: 4401  pushb 1           
0578: 4201  pushRetOrPos 1    
0579: 8000  jmp L0000         ; the call of the main code of the script
057A: 4C02  addSP 2           
057B: 4401  pushb 1           
057C: 4417  pushb 23          
057D: 4E07  sysCall 7         ; olol_setGameFlag(23, 1) [the id 7]
057E: 4C02  addSP 2           
057F: 4402  pushb 2           
0580: 2300  push.w 192        
0581: 00C0  .word 192
0582: 2300  push.w 128        
0583: 0080  .word 128
0584: 2300  push.w 239        
0585: 00EF  .word 239
0586: 4402  pushb 2           
0587: 4E44  sysCall 68        ; olol_moveMonster(2, 239, 128, 192, 2) [the id 68]
0588: 4C05  addSP 5           
0589: 4400  pushb 0           
058A: 4440  pushb 64          
058B: 2300  push.w 128        
058C: 0080  .word 128
058D: 2300  push.w 303        
058E: 012F  .word 303
058F: 4403  pushb 3           
0590: 4E44  sysCall 68        ; olol_moveMonster(3, 303, 128, 64, 0) [the id 68]
0591: 4C05  addSP 5           
0592: 8599  jmp L0599         ; the jump
L0593:
0593: 2300  push.w 145        
0594: 0091  .word 145
0595: 4401  pushb 1           
0596: 4201  pushRetOrPos 1    
0597: 8000  jmp L0000         ; the call of the main code of the script
0598: 4C02  addSP 2           
L0599:
0599: 4E9B  sysCall -101      ; olol_enableSysTimer() [the id 155]
059A: 4401  pushb 1           
059B: 4E52  sysCall 82        ; olol_restoreAfterSceneWindowDialogue(1) [the id 82]
059C: 4C01  addSP 1           
059D: 4400  pushb 0           
059E: 4E1B  sysCall 27        ; olol_freeAnimStruct(0) [the id 27]
059F: 4C01  addSP 1           
05A0: 4401  pushb 1           
05A1: 4E50  sysCall 80        ; olol_releaseTimScript(1) [the id 80]
05A2: 4C01  addSP 1           
05A3: 4801  popRetOrPos 1     
05A4: 0002  .word 2             ; the mask of the trigger of the function 272
=== the function 272: the descriptor 0x0002 at the word 1444, the code at 1445
L05A5:
05A5: 4417  pushb 23          
05A6: 4E08  sysCall 8         ; olol_testGameFlag(23) [the id 8]
05A7: 4C01  addSP 1           
05A8: 4200  pushRetOrPos 0    
05A9: 5000  negate 0          
05AA: 2F00  ifNotJmp.w L05C3  ; the jump to L05C3 if the value is false
05AB: 85C3  .word 34243
05AC: 4401  pushb 1           
05AD: 4417  pushb 23          
05AE: 4E07  sysCall 7         ; olol_setGameFlag(23, 1) [the id 7]
05AF: 4C02  addSP 2           
05B0: 4402  pushb 2           
05B1: 2300  push.w 192        
05B2: 00C0  .word 192
05B3: 2300  push.w 128        
05B4: 0080  .word 128
05B5: 2300  push.w 239        
05B6: 00EF  .word 239
05B7: 4402  pushb 2           
05B8: 4E44  sysCall 68        ; olol_moveMonster(2, 239, 128, 192, 2) [the id 68]
05B9: 4C05  addSP 5           
05BA: 4400  pushb 0           
05BB: 4440  pushb 64          
05BC: 2300  push.w 128        
05BD: 0080  .word 128
05BE: 2300  push.w 303        
05BF: 012F  .word 303
05C0: 4403  pushb 3           
05C1: 4E44  sysCall 68        ; olol_moveMonster(3, 303, 128, 64, 0) [the id 68]
05C2: 4C05  addSP 5           
L05C3:
05C3: 4801  popRetOrPos 1     
05C4: 0041  .word 65            ; the mask of the trigger of the function 273
=== the function 273: the descriptor 0x0041 at the word 1476, the code at 1477
L05C5:
05C5: 4400  pushb 0           
05C6: 4400  pushb 0           
05C7: 440A  pushb 10          
05C8: 4E30  sysCall 48        ; olol_setGlobalVar(10, 0, 0) [the id 48]
05C9: 4C03  addSP 3           
05CA: 44FF  pushb -1          
05CB: 4E7B  sysCall 123       ; olol_checkMonsterTypeHostility(-1) [the id 123]
05CC: 4C01  addSP 1           
05CD: 4200  pushRetOrPos 0    
05CE: 2F00  ifNotJmp.w L05DC  ; the jump to L05DC if the value is false
05CF: 85DC  .word 34268
05D0: 2300  push.w 272        
05D1: 0110  .word 272
05D2: 4400  pushb 0           
05D3: 4400  pushb 0           
05D4: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 272) [the id 48]
05D5: 4C03  addSP 3           
05D6: 4450  pushb 80          
05D7: 4400  pushb 0           
05D8: 4400  pushb 0           
05D9: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 80) [the id 94]
05DA: 4C03  addSP 3           
05DB: 4801  popRetOrPos 1     
L05DC:
05DC: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
05DD: 4200  pushRetOrPos 0    
05DE: 4401  pushb 1           
05DF: 5103  eval 3            ; the operation 3
05E0: 2F00  ifNotJmp.w L05F3  ; the jump to L05F3 if the value is false
05E1: 85F3  .word 34291
05E2: 2300  push.w 272        
05E3: 0110  .word 272
05E4: 4400  pushb 0           
05E5: 4400  pushb 0           
05E6: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 272) [the id 48]
05E7: 4C03  addSP 3           
05E8: 4413  pushb 19          
05E9: 2300  push.w 16447      
05EA: 403F  .word 16447
05EB: 4402  pushb 2           
05EC: 4401  pushb 1           
05ED: 440F  pushb 15          
05EE: 510D  eval 13           ; the operation 13
05EF: 510F  eval 15           ; the operation 15
05F0: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
05F1: 4C03  addSP 3           
05F2: 4801  popRetOrPos 1     
L05F3:
05F3: 4404  pushb 4           
05F4: 4E08  sysCall 8         ; olol_testGameFlag(4) [the id 8]
05F5: 4C01  addSP 1           
05F6: 4200  pushRetOrPos 0    
05F7: 4400  pushb 0           
05F8: 5102  eval 2            ; the operation 2
05F9: 2F00  ifNotJmp.w L060B  ; the jump to L060B if the value is false
05FA: 860B  .word 34315
05FB: 4401  pushb 1           
05FC: 4404  pushb 4           
05FD: 4E07  sysCall 7         ; olol_setGameFlag(4, 1) [the id 7]
05FE: 4C02  addSP 2           
05FF: 4405  pushb 5           
0600: 4400  pushb 0           
0601: 4E4E  sysCall 78        ; olol_loadTimScript(0, 5 "b'KING1'") [the id 78]
0602: 4C02  addSP 2           
0603: 4401  pushb 1           
0604: 4400  pushb 0           
0605: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0606: 4C02  addSP 2           
0607: 4400  pushb 0           
0608: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0609: 4C01  addSP 1           
060A: 4801  popRetOrPos 1     
L060B:
060B: 4427  pushb 39          
060C: 4E08  sysCall 8         ; olol_testGameFlag(39) [the id 8]
060D: 4C01  addSP 1           
060E: 4200  pushRetOrPos 0    
060F: 4400  pushb 0           
0610: 5102  eval 2            ; the operation 2
0611: 2F00  ifNotJmp.w L061F  ; the jump to L061F if the value is false
0612: 861F  .word 34335
0613: 2300  push.w 272        
0614: 0110  .word 272
0615: 4400  pushb 0           
0616: 4400  pushb 0           
0617: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 272) [the id 48]
0618: 4C03  addSP 3           
0619: 444C  pushb 76          
061A: 4400  pushb 0           
061B: 4400  pushb 0           
061C: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 76) [the id 94]
061D: 4C03  addSP 3           
061E: 4801  popRetOrPos 1     
L061F:
061F: 4429  pushb 41          
0620: 4E08  sysCall 8         ; olol_testGameFlag(41) [the id 8]
0621: 4C01  addSP 1           
0622: 4200  pushRetOrPos 0    
0623: 4400  pushb 0           
0624: 5102  eval 2            ; the operation 2
0625: 2F00  ifNotJmp.w L0679  ; the jump to L0679 if the value is false
0626: 8679  .word 34425
0627: 2300  push.w 273        
0628: 0111  .word 273
0629: 4400  pushb 0           
062A: 4400  pushb 0           
062B: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 273) [the id 48]
062C: 4C03  addSP 3           
062D: 4E8A  sysCall -118      ; olol_savePage5() [the id 138]
062E: 4E25  sysCall 37        ; o1_hideMouse() [the id 37]
062F: 4E27  sysCall 39        ; olol_fadeToBlack() [the id 39]
0630: 4400  pushb 0           
0631: 4406  pushb 6           
0632: 4E29  sysCall 41        ; olol_loadBitmap(6 "b'CONFRONT.CPS'", 0) [the id 41]
0633: 4C02  addSP 2           
0634: 4400  pushb 0           
0635: 4400  pushb 0           
0636: 4400  pushb 0           
0637: 4401  pushb 1           
0638: 4401  pushb 1           
0639: 4401  pushb 1           
063A: 4402  pushb 2           
063B: 510F  eval 15           ; the operation 15
063C: 4E92  sysCall -110      ; olol_prepareSpecialScene(?, 1, 1, 0, 0, 0) [the id 146]
063D: 4C06  addSP 6           
063E: 4407  pushb 7           
063F: 4400  pushb 0           
0640: 4E4E  sysCall 78        ; olol_loadTimScript(0, 7 "b'CONFRONT'") [the id 78]
0641: 4C02  addSP 2           
0642: 4401  pushb 1           
0643: 4400  pushb 0           
0644: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0645: 4C02  addSP 2           
0646: 4400  pushb 0           
0647: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0648: 4C01  addSP 1           
0649: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
064A: 4E27  sysCall 39        ; olol_fadeToBlack() [the id 39]
064B: 4400  pushb 0           
064C: 4401  pushb 1           
064D: 4E8C  sysCall -116      ; olol_initDialogueSequence(1, 0) [the id 140]
064E: 4C02  addSP 2           
064F: 4402  pushb 2           
0650: 4408  pushb 8           
0651: 4E29  sysCall 41        ; olol_loadBitmap(8 "b'TALAMSCA.CPS'", 2) [the id 41]
0652: 4C02  addSP 2           
0653: 4400  pushb 0           
0654: 4402  pushb 2           
0655: 2300  push.w 128        
0656: 0080  .word 128
0657: 2300  push.w 320        
0658: 0140  .word 320
0659: 4400  pushb 0           
065A: 4400  pushb 0           
065B: 4400  pushb 0           
065C: 4400  pushb 0           
065D: 4E37  sysCall 55        ; olol_copyRegion(0, 0, 0, 0, 320, 128, 2, 0) [the id 55]
065E: 4C08  addSP 8           
065F: 4401  pushb 1           
0660: 4401  pushb 1           
0661: 4E62  sysCall 98        ; olol_drawExitButton(1, 1) [the id 98]
0662: 4C02  addSP 2           
0663: 4409  pushb 9           
0664: 4400  pushb 0           
0665: 4E4E  sysCall 78        ; olol_loadTimScript(0, 9 "b'TALAMSCA'") [the id 78]
0666: 4C02  addSP 2           
0667: 4401  pushb 1           
0668: 4400  pushb 0           
0669: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
066A: 4C02  addSP 2           
066B: 2300  push.w 327        
066C: 0147  .word 327
066D: 4E64  sysCall 100       ; olol_playMusicTrack(327) [the id 100]
066E: 4C01  addSP 1           
066F: 4400  pushb 0           
0670: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0671: 4C01  addSP 1           
0672: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
0673: 4400  pushb 0           
0674: 4401  pushb 1           
0675: 4E62  sysCall 98        ; olol_drawExitButton(1, 0) [the id 98]
0676: 4C02  addSP 2           
0677: 4E26  sysCall 38        ; o1_showMouse() [the id 38]
0678: 868A  jmp L068A         ; the jump
L0679:
0679: 2300  push.w 272        
067A: 0110  .word 272
067B: 4400  pushb 0           
067C: 4400  pushb 0           
067D: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 272) [the id 48]
067E: 4C03  addSP 3           
067F: 2300  push.w 135        
0680: 0087  .word 135
0681: 4400  pushb 0           
0682: 4403  pushb 3           
0683: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(3 Baccata, 0, 135) [the id 94]
0684: 4C03  addSP 3           
0685: 4400  pushb 0           
0686: 4400  pushb 0           
0687: 440A  pushb 10          
0688: 4E30  sysCall 48        ; olol_setGlobalVar(10, 0, 0) [the id 48]
0689: 4C03  addSP 3           
L068A:
068A: 4801  popRetOrPos 1     
068B: 0040  .word 64            ; the mask of the trigger of the function 274
=== the function 274: the descriptor 0x0040 at the word 1675, the code at 1676
L068C:
068C: 4D01  subSP 1           
068D: 4401  pushb 1           
068E: 4401  pushb 1           
068F: 4E62  sysCall 98        ; olol_drawExitButton(1, 1) [the id 98]
0690: 4C02  addSP 2           
0691: 2300  push.w 130        
0692: 0082  .word 130
0693: 2300  push.w 321        
0694: 0141  .word 321
0695: 4470  pushb 112         
0696: 2300  push.w 262        
0697: 0106  .word 262
0698: 4E21  sysCall 33        ; olol_checkRectForMousePointer(262, 112, 321, 130) [the id 33]
0699: 4C04  addSP 4           
069A: 4200  pushRetOrPos 0    
069B: 4401  pushb 1           
069C: 5102  eval 2            ; the operation 2
069D: 2F00  ifNotJmp.w L0775  ; the jump to L0775 if the value is false
069E: 8775  .word 34677
069F: 4400  pushb 0           
06A0: 4428  pushb 40          
06A1: 44FF  pushb -1          
06A2: 44FF  pushb -1          
06A3: 4476  pushb 118         
06A4: 440A  pushb 10          
06A5: 4201  pushRetOrPos 1    
06A6: 8279  jmp L0279         ; the jump
06A7: 4C06  addSP 6           
06A8: 4410  pushb 16          
06A9: 4E08  sysCall 8         ; olol_testGameFlag(16) [the id 8]
06AA: 4C01  addSP 1           
06AB: 4200  pushRetOrPos 0    
06AC: 2F00  ifNotJmp.w L06EB  ; the jump to L06EB if the value is false
06AD: 86EB  .word 34539
06AE: 4477  pushb 119         
06AF: 4402  pushb 2           
06B0: 4400  pushb 0           
06B1: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 2 Timothy, 119) [the id 94]
06B2: 4C03  addSP 3           
06B3: 44FF  pushb -1          
06B4: 44FF  pushb -1          
06B5: 445A  pushb 90          
06B6: 4401  pushb 1           
06B7: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
06B8: 4C04  addSP 4           
06B9: 4201  pushRetOrPos 1    
06BA: 8110  jmp L0110         ; the jump
06BB: 4400  pushb 0           
06BC: 4428  pushb 40          
06BD: 44FF  pushb -1          
06BE: 44FF  pushb -1          
06BF: 4479  pushb 121         
06C0: 440A  pushb 10          
06C1: 4201  pushRetOrPos 1    
06C2: 8279  jmp L0279         ; the jump
06C3: 4C06  addSP 6           
06C4: 447B  pushb 123         
06C5: 4402  pushb 2           
06C6: 4400  pushb 0           
06C7: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 2 Timothy, 123) [the id 94]
06C8: 4C03  addSP 3           
06C9: 44FF  pushb -1          
06CA: 44FF  pushb -1          
06CB: 445A  pushb 90          
06CC: 4401  pushb 1           
06CD: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
06CE: 4C04  addSP 4           
06CF: 4201  pushRetOrPos 1    
06D0: 8110  jmp L0110         ; the jump
06D1: 4400  pushb 0           
06D2: 4400  pushb 0           
06D3: 44FF  pushb -1          
06D4: 44FF  pushb -1          
06D5: 447D  pushb 125         
06D6: 440B  pushb 11          
06D7: 4201  pushRetOrPos 1    
06D8: 8279  jmp L0279         ; the jump
06D9: 4C06  addSP 6           
06DA: 4400  pushb 0           
06DB: 447E  pushb 126         
06DC: 4402  pushb 2           
06DD: 4402  pushb 2           
06DE: 4470  pushb 112         
06DF: 510F  eval 15           ; the operation 15
06E0: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(?, 2 Timothy, 126) [the id 94]
06E1: 4C04  addSP 4           
06E2: 44FF  pushb -1          
06E3: 44FF  pushb -1          
06E4: 445A  pushb 90          
06E5: 4401  pushb 1           
06E6: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
06E7: 4C04  addSP 4           
06E8: 4201  pushRetOrPos 1    
06E9: 8110  jmp L0110         ; the jump
06EA: 8721  jmp L0721         ; the jump
L06EB:
06EB: 4478  pushb 120         
06EC: 4402  pushb 2           
06ED: 4400  pushb 0           
06EE: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 2 Timothy, 120) [the id 94]
06EF: 4C03  addSP 3           
06F0: 44FF  pushb -1          
06F1: 44FF  pushb -1          
06F2: 445A  pushb 90          
06F3: 4401  pushb 1           
06F4: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
06F5: 4C04  addSP 4           
06F6: 4201  pushRetOrPos 1    
06F7: 8110  jmp L0110         ; the jump
06F8: 4400  pushb 0           
06F9: 4428  pushb 40          
06FA: 44FF  pushb -1          
06FB: 44FF  pushb -1          
06FC: 447A  pushb 122         
06FD: 440A  pushb 10          
06FE: 4201  pushRetOrPos 1    
06FF: 8279  jmp L0279         ; the jump
0700: 4C06  addSP 6           
0701: 447C  pushb 124         
0702: 4402  pushb 2           
0703: 4400  pushb 0           
0704: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 2 Timothy, 124) [the id 94]
0705: 4C03  addSP 3           
0706: 44FF  pushb -1          
0707: 44FF  pushb -1          
0708: 445A  pushb 90          
0709: 4401  pushb 1           
070A: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
070B: 4C04  addSP 4           
070C: 4201  pushRetOrPos 1    
070D: 8110  jmp L0110         ; the jump
070E: 4400  pushb 0           
070F: 4400  pushb 0           
0710: 44FF  pushb -1          
0711: 44FF  pushb -1          
0712: 447D  pushb 125         
0713: 440B  pushb 11          
0714: 4201  pushRetOrPos 1    
0715: 8279  jmp L0279         ; the jump
0716: 4C06  addSP 6           
0717: 4400  pushb 0           
0718: 4428  pushb 40          
0719: 44FF  pushb -1          
071A: 44FF  pushb -1          
071B: 2300  push.w 136        
071C: 0088  .word 136
071D: 440A  pushb 10          
071E: 4201  pushRetOrPos 1    
071F: 8279  jmp L0279         ; the jump
0720: 4C06  addSP 6           
L0721:
0721: 4400  pushb 0           
0722: 4428  pushb 40          
0723: 44FF  pushb -1          
0724: 44FF  pushb -1          
0725: 447F  pushb 127         
0726: 440A  pushb 10          
0727: 4201  pushRetOrPos 1    
0728: 8279  jmp L0279         ; the jump
0729: 4C06  addSP 6           
072A: 44FE  pushb -2          
072B: 4E4B  sysCall 75        ; olol_addRemoveCharacter(-2) [the id 75]
072C: 4C01  addSP 1           
072D: 4403  pushb 3           
072E: 4E4B  sysCall 75        ; olol_addRemoveCharacter(3) [the id 75]
072F: 4C01  addSP 1           
0730: 4401  pushb 1           
0731: 4429  pushb 41          
0732: 4E07  sysCall 7         ; olol_setGameFlag(41, 1) [the id 7]
0733: 4C02  addSP 2           
0734: 4E27  sysCall 39        ; olol_fadeToBlack() [the id 39]
0735: 4400  pushb 0           
0736: 4401  pushb 1           
0737: 4400  pushb 0           
0738: 4400  pushb 0           
0739: 4E93  sysCall -109      ; olol_restoreAfterSpecialScene(0, 0, 1, 0) [the id 147]
073A: 4C04  addSP 4           
073B: 4E8B  sysCall -117      ; olol_restorePage5() [the id 139]
073C: 2300  push.w 272        
073D: 0110  .word 272
073E: 4400  pushb 0           
073F: 4400  pushb 0           
0740: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 272) [the id 48]
0741: 4C03  addSP 3           
0742: 4E3B  sysCall 59        ; olol_redrawPlayfield() [the id 59]
0743: 4EBE  sysCall -66       ; olol_getLanguage() [the id 190]
0744: 4200  pushRetOrPos 0    
0745: 4A01  popBPNeg 1        ; the frame
0746: 4601  pushBPNeg 1       ; the frame
0747: 4400  pushb 0           
0748: 5102  eval 2            ; the operation 2
0749: 2F00  ifNotJmp.w L074F  ; the jump to L074F if the value is false
074A: 874F  .word 34639
074B: 440C  pushb 12          
074C: 4400  pushb 0           
074D: 4E4E  sysCall 78        ; olol_loadTimScript(0, 12 "b'SPELLBKE'") [the id 78]
074E: 4C02  addSP 2           
L074F:
074F: 4601  pushBPNeg 1       ; the frame
0750: 4401  pushb 1           
0751: 5102  eval 2            ; the operation 2
0752: 2F00  ifNotJmp.w L0758  ; the jump to L0758 if the value is false
0753: 8758  .word 34648
0754: 440D  pushb 13          
0755: 4400  pushb 0           
0756: 4E4E  sysCall 78        ; olol_loadTimScript(0, 13 "b'SPELLBKF'") [the id 78]
0757: 4C02  addSP 2           
L0758:
0758: 4601  pushBPNeg 1       ; the frame
0759: 4402  pushb 2           
075A: 5102  eval 2            ; the operation 2
075B: 2F00  ifNotJmp.w L0761  ; the jump to L0761 if the value is false
075C: 8761  .word 34657
075D: 440E  pushb 14          
075E: 4400  pushb 0           
075F: 4E4E  sysCall 78        ; olol_loadTimScript(0, 14 "b'SPELLBKG'") [the id 78]
0760: 4C02  addSP 2           
L0761:
0761: 4401  pushb 1           
0762: 4400  pushb 0           
0763: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0764: 4C02  addSP 2           
0765: 4400  pushb 0           
0766: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0767: 4C01  addSP 1           
0768: 4401  pushb 1           
0769: 2300  push.w 253        
076A: 00FD  .word 253
076B: 4E07  sysCall 7         ; olol_setGameFlag(253, 1) [the id 7]
076C: 4C02  addSP 2           
076D: 4400  pushb 0           
076E: 4401  pushb 1           
076F: 4E78  sysCall 120       ; olol_addSpellToScroll(1 Heal, 0 Spark) [the id 120]
0770: 4C02  addSP 2           
0771: 4201  pushRetOrPos 1    
0772: 82BA  jmp L02BA         ; the jump
0773: 4C01  addSP 1           
0774: 4801  popRetOrPos 1     
L0775:
0775: 443A  pushb 58          
0776: 4473  pushb 115         
0777: 4433  pushb 51          
0778: 4469  pushb 105         
0779: 4E21  sysCall 33        ; olol_checkRectForMousePointer(105, 51, 115, 58) [the id 33]
077A: 4C04  addSP 4           
077B: 4200  pushRetOrPos 0    
077C: 4401  pushb 1           
077D: 5102  eval 2            ; the operation 2
077E: 443F  pushb 63          
077F: 2300  push.w 141        
0780: 008D  .word 141
0781: 4437  pushb 55          
0782: 2300  push.w 129        
0783: 0081  .word 129
0784: 4E21  sysCall 33        ; olol_checkRectForMousePointer(129, 55, 141, 63) [the id 33]
0785: 4C04  addSP 4           
0786: 4200  pushRetOrPos 0    
0787: 4401  pushb 1           
0788: 5102  eval 2            ; the operation 2
0789: 5101  eval 1            ; the operation 1
078A: 4431  pushb 49          
078B: 2300  push.w 191        
078C: 00BF  .word 191
078D: 442B  pushb 43          
078E: 2300  push.w 183        
078F: 00B7  .word 183
0790: 4E21  sysCall 33        ; olol_checkRectForMousePointer(183, 43, 191, 49) [the id 33]
0791: 4C04  addSP 4           
0792: 4200  pushRetOrPos 0    
0793: 4401  pushb 1           
0794: 5102  eval 2            ; the operation 2
0795: 5101  eval 1            ; the operation 1
0796: 4435  pushb 53          
0797: 2300  push.w 222        
0798: 00DE  .word 222
0799: 442F  pushb 47          
079A: 2300  push.w 214        
079B: 00D6  .word 214
079C: 4E21  sysCall 33        ; olol_checkRectForMousePointer(214, 47, 222, 53) [the id 33]
079D: 4C04  addSP 4           
079E: 4200  pushRetOrPos 0    
079F: 4401  pushb 1           
07A0: 5102  eval 2            ; the operation 2
07A1: 5101  eval 1            ; the operation 1
07A2: 2F00  ifNotJmp.w L07C1  ; the jump to L07C1 if the value is false
07A3: 87C1  .word 34753
07A4: 4400  pushb 0           
07A5: 4464  pushb 100         
07A6: 4401  pushb 1           
07A7: 4E03  sysCall 3         ; olol_rollDice(1, 100) [the id 3]
07A8: 4C03  addSP 3           
07A9: 4200  pushRetOrPos 0    
07AA: 4432  pushb 50          
07AB: 5104  eval 4            ; the operation 4
07AC: 2F00  ifNotJmp.w L07B8  ; the jump to L07B8 if the value is false
07AD: 87B8  .word 34744
07AE: 4400  pushb 0           
07AF: 4428  pushb 40          
07B0: 44FF  pushb -1          
07B1: 44FF  pushb -1          
07B2: 446A  pushb 106         
07B3: 440A  pushb 10          
07B4: 4201  pushRetOrPos 1    
07B5: 8279  jmp L0279         ; the jump
07B6: 4C06  addSP 6           
07B7: 87C1  jmp L07C1         ; the jump
L07B8:
07B8: 4400  pushb 0           
07B9: 4428  pushb 40          
07BA: 44FF  pushb -1          
07BB: 44FF  pushb -1          
07BC: 446B  pushb 107         
07BD: 440A  pushb 10          
07BE: 4201  pushRetOrPos 1    
07BF: 8279  jmp L0279         ; the jump
07C0: 4C06  addSP 6           
L07C1:
07C1: 4437  pushb 55          
07C2: 2300  push.w 152        
07C3: 0098  .word 152
07C4: 4433  pushb 51          
07C5: 447B  pushb 123         
07C6: 4E21  sysCall 33        ; olol_checkRectForMousePointer(123, 51, 152, 55) [the id 33]
07C7: 4C04  addSP 4           
07C8: 4200  pushRetOrPos 0    
07C9: 4401  pushb 1           
07CA: 5102  eval 2            ; the operation 2
07CB: 4437  pushb 55          
07CC: 2300  push.w 209        
07CD: 00D1  .word 209
07CE: 4430  pushb 48          
07CF: 2300  push.w 152        
07D0: 0098  .word 152
07D1: 4E21  sysCall 33        ; olol_checkRectForMousePointer(152, 48, 209, 55) [the id 33]
07D2: 4C04  addSP 4           
07D3: 4200  pushRetOrPos 0    
07D4: 4401  pushb 1           
07D5: 5102  eval 2            ; the operation 2
07D6: 5101  eval 1            ; the operation 1
07D7: 4437  pushb 55          
07D8: 2300  push.w 227        
07D9: 00E3  .word 227
07DA: 4432  pushb 50          
07DB: 2300  push.w 209        
07DC: 00D1  .word 209
07DD: 4E21  sysCall 33        ; olol_checkRectForMousePointer(209, 50, 227, 55) [the id 33]
07DE: 4C04  addSP 4           
07DF: 4200  pushRetOrPos 0    
07E0: 4401  pushb 1           
07E1: 5102  eval 2            ; the operation 2
07E2: 5101  eval 1            ; the operation 1
07E3: 445B  pushb 91          
07E4: 2300  push.w 133        
07E5: 0085  .word 133
07E6: 4437  pushb 55          
07E7: 4462  pushb 98          
07E8: 4E21  sysCall 33        ; olol_checkRectForMousePointer(98, 55, 133, 91) [the id 33]
07E9: 4C04  addSP 4           
07EA: 4200  pushRetOrPos 0    
07EB: 4401  pushb 1           
07EC: 5102  eval 2            ; the operation 2
07ED: 5101  eval 1            ; the operation 1
07EE: 445A  pushb 90          
07EF: 2300  push.w 159        
07F0: 009F  .word 159
07F1: 4437  pushb 55          
07F2: 2300  push.w 133        
07F3: 0085  .word 133
07F4: 4E21  sysCall 33        ; olol_checkRectForMousePointer(133, 55, 159, 90) [the id 33]
07F5: 4C04  addSP 4           
07F6: 4200  pushRetOrPos 0    
07F7: 4401  pushb 1           
07F8: 5102  eval 2            ; the operation 2
07F9: 5101  eval 1            ; the operation 1
07FA: 4455  pushb 85          
07FB: 2300  push.w 187        
07FC: 00BB  .word 187
07FD: 4437  pushb 55          
07FE: 2300  push.w 160        
07FF: 00A0  .word 160
0800: 4E21  sysCall 33        ; olol_checkRectForMousePointer(160, 55, 187, 85) [the id 33]
0801: 4C04  addSP 4           
0802: 4200  pushRetOrPos 0    
0803: 4401  pushb 1           
0804: 5102  eval 2            ; the operation 2
0805: 5101  eval 1            ; the operation 1
0806: 4451  pushb 81          
0807: 2300  push.w 212        
0808: 00D4  .word 212
0809: 4437  pushb 55          
080A: 2300  push.w 187        
080B: 00BB  .word 187
080C: 4E21  sysCall 33        ; olol_checkRectForMousePointer(187, 55, 212, 81) [the id 33]
080D: 4C04  addSP 4           
080E: 4200  pushRetOrPos 0    
080F: 4401  pushb 1           
0810: 5102  eval 2            ; the operation 2
0811: 5101  eval 1            ; the operation 1
0812: 444C  pushb 76          
0813: 2300  push.w 227        
0814: 00E3  .word 227
0815: 4437  pushb 55          
0816: 2300  push.w 212        
0817: 00D4  .word 212
0818: 4E21  sysCall 33        ; olol_checkRectForMousePointer(212, 55, 227, 76) [the id 33]
0819: 4C04  addSP 4           
081A: 4200  pushRetOrPos 0    
081B: 4401  pushb 1           
081C: 5102  eval 2            ; the operation 2
081D: 5101  eval 1            ; the operation 1
081E: 2F00  ifNotJmp.w L0841  ; the jump to L0841 if the value is false
081F: 8841  .word 34881
0820: 2300  push.w 195        
0821: 00C3  .word 195
0822: 4E08  sysCall 8         ; olol_testGameFlag(195) [the id 8]
0823: 4C01  addSP 1           
0824: 4200  pushRetOrPos 0    
0825: 4400  pushb 0           
0826: 5102  eval 2            ; the operation 2
0827: 2F00  ifNotJmp.w L0838  ; the jump to L0838 if the value is false
0828: 8838  .word 34872
0829: 4401  pushb 1           
082A: 2300  push.w 195        
082B: 00C3  .word 195
082C: 4E07  sysCall 7         ; olol_setGameFlag(195, 1) [the id 7]
082D: 4C02  addSP 2           
082E: 4400  pushb 0           
082F: 4428  pushb 40          
0830: 44FF  pushb -1          
0831: 44FF  pushb -1          
0832: 4468  pushb 104         
0833: 440A  pushb 10          
0834: 4201  pushRetOrPos 1    
0835: 8279  jmp L0279         ; the jump
0836: 4C06  addSP 6           
0837: 8841  jmp L0841         ; the jump
L0838:
0838: 4400  pushb 0           
0839: 4428  pushb 40          
083A: 44FF  pushb -1          
083B: 44FF  pushb -1          
083C: 4469  pushb 105         
083D: 440A  pushb 10          
083E: 4201  pushRetOrPos 1    
083F: 8279  jmp L0279         ; the jump
0840: 4C06  addSP 6           
L0841:
0841: 4423  pushb 35          
0842: 447D  pushb 125         
0843: 4416  pushb 22          
0844: 4466  pushb 102         
0845: 4E21  sysCall 33        ; olol_checkRectForMousePointer(102, 22, 125, 35) [the id 33]
0846: 4C04  addSP 4           
0847: 4200  pushRetOrPos 0    
0848: 4401  pushb 1           
0849: 5102  eval 2            ; the operation 2
084A: 4436  pushb 54          
084B: 447D  pushb 125         
084C: 4423  pushb 35          
084D: 445E  pushb 94          
084E: 4E21  sysCall 33        ; olol_checkRectForMousePointer(94, 35, 125, 54) [the id 33]
084F: 4C04  addSP 4           
0850: 4200  pushRetOrPos 0    
0851: 4401  pushb 1           
0852: 5102  eval 2            ; the operation 2
0853: 5101  eval 1            ; the operation 1
0854: 2F00  ifNotJmp.w L085F  ; the jump to L085F if the value is false
0855: 885F  .word 34911
0856: 4400  pushb 0           
0857: 4428  pushb 40          
0858: 44FF  pushb -1          
0859: 44FF  pushb -1          
085A: 4467  pushb 103         
085B: 440A  pushb 10          
085C: 4201  pushRetOrPos 1    
085D: 8279  jmp L0279         ; the jump
085E: 4C06  addSP 6           
L085F:
085F: 4416  pushb 22          
0860: 441F  pushb 31          
0861: 4406  pushb 6           
0862: 440C  pushb 12          
0863: 4E21  sysCall 33        ; olol_checkRectForMousePointer(12, 6, 31, 22) [the id 33]
0864: 4C04  addSP 4           
0865: 4200  pushRetOrPos 0    
0866: 4401  pushb 1           
0867: 5102  eval 2            ; the operation 2
0868: 4456  pushb 86          
0869: 442C  pushb 44          
086A: 4416  pushb 22          
086B: 4405  pushb 5           
086C: 4E21  sysCall 33        ; olol_checkRectForMousePointer(5, 22, 44, 86) [the id 33]
086D: 4C04  addSP 4           
086E: 4200  pushRetOrPos 0    
086F: 4401  pushb 1           
0870: 5102  eval 2            ; the operation 2
0871: 5101  eval 1            ; the operation 1
0872: 2F00  ifNotJmp.w L087E  ; the jump to L087E if the value is false
0873: 887E  .word 34942
0874: 4400  pushb 0           
0875: 4400  pushb 0           
0876: 2300  push.w 197        
0877: 00C5  .word 197
0878: 446D  pushb 109         
0879: 446C  pushb 108         
087A: 440B  pushb 11          
087B: 4201  pushRetOrPos 1    
087C: 8279  jmp L0279         ; the jump
087D: 4C06  addSP 6           
L087E:
087E: 4437  pushb 55          
087F: 2300  push.w 297        
0880: 0129  .word 297
0881: 4429  pushb 41          
0882: 2300  push.w 273        
0883: 0111  .word 273
0884: 4E21  sysCall 33        ; olol_checkRectForMousePointer(273, 41, 297, 55) [the id 33]
0885: 4C04  addSP 4           
0886: 4200  pushRetOrPos 0    
0887: 4401  pushb 1           
0888: 5102  eval 2            ; the operation 2
0889: 4450  pushb 80          
088A: 2300  push.w 303        
088B: 012F  .word 303
088C: 4438  pushb 56          
088D: 2300  push.w 272        
088E: 0110  .word 272
088F: 4E21  sysCall 33        ; olol_checkRectForMousePointer(272, 56, 303, 80) [the id 33]
0890: 4C04  addSP 4           
0891: 4200  pushRetOrPos 0    
0892: 4401  pushb 1           
0893: 5102  eval 2            ; the operation 2
0894: 5101  eval 1            ; the operation 1
0895: 2F00  ifNotJmp.w L08A2  ; the jump to L08A2 if the value is false
0896: 88A2  .word 34978
0897: 4410  pushb 16          
0898: 2300  push.w 192        
0899: 00C0  .word 192
089A: 2300  push.w 200        
089B: 00C8  .word 200
089C: 4475  pushb 117         
089D: 4474  pushb 116         
089E: 440F  pushb 15          
089F: 4201  pushRetOrPos 1    
08A0: 8279  jmp L0279         ; the jump
08A1: 4C06  addSP 6           
L08A2:
08A2: 441B  pushb 27          
08A3: 2300  push.w 201        
08A4: 00C9  .word 201
08A5: 440C  pushb 12          
08A6: 2300  push.w 180        
08A7: 00B4  .word 180
08A8: 4E21  sysCall 33        ; olol_checkRectForMousePointer(180, 12, 201, 27) [the id 33]
08A9: 4C04  addSP 4           
08AA: 4200  pushRetOrPos 0    
08AB: 4401  pushb 1           
08AC: 5102  eval 2            ; the operation 2
08AD: 4424  pushb 36          
08AE: 2300  push.w 211        
08AF: 00D3  .word 211
08B0: 441B  pushb 27          
08B1: 2300  push.w 174        
08B2: 00AE  .word 174
08B3: 4E21  sysCall 33        ; olol_checkRectForMousePointer(174, 27, 211, 36) [the id 33]
08B4: 4C04  addSP 4           
08B5: 4200  pushRetOrPos 0    
08B6: 4401  pushb 1           
08B7: 5102  eval 2            ; the operation 2
08B8: 5101  eval 1            ; the operation 1
08B9: 4431  pushb 49          
08BA: 2300  push.w 217        
08BB: 00D9  .word 217
08BC: 4424  pushb 36          
08BD: 2300  push.w 168        
08BE: 00A8  .word 168
08BF: 4E21  sysCall 33        ; olol_checkRectForMousePointer(168, 36, 217, 49) [the id 33]
08C0: 4C04  addSP 4           
08C1: 4200  pushRetOrPos 0    
08C2: 4401  pushb 1           
08C3: 5102  eval 2            ; the operation 2
08C4: 5101  eval 1            ; the operation 1
08C5: 2F00  ifNotJmp.w L08D1  ; the jump to L08D1 if the value is false
08C6: 88D1  .word 35025
08C7: 4400  pushb 0           
08C8: 4478  pushb 120         
08C9: 2300  push.w 199        
08CA: 00C7  .word 199
08CB: 4473  pushb 115         
08CC: 4472  pushb 114         
08CD: 4410  pushb 16          
08CE: 4201  pushRetOrPos 1    
08CF: 8279  jmp L0279         ; the jump
08D0: 4C06  addSP 6           
L08D1:
08D1: 4412  pushb 18          
08D2: 2300  push.w 232        
08D3: 00E8  .word 232
08D4: 4405  pushb 5           
08D5: 2300  push.w 215        
08D6: 00D7  .word 215
08D7: 4E21  sysCall 33        ; olol_checkRectForMousePointer(215, 5, 232, 18) [the id 33]
08D8: 4C04  addSP 4           
08D9: 4200  pushRetOrPos 0    
08DA: 4401  pushb 1           
08DB: 5102  eval 2            ; the operation 2
08DC: 443C  pushb 60          
08DD: 2300  push.w 240        
08DE: 00F0  .word 240
08DF: 4412  pushb 18          
08E0: 2300  push.w 206        
08E1: 00CE  .word 206
08E2: 4E21  sysCall 33        ; olol_checkRectForMousePointer(206, 18, 240, 60) [the id 33]
08E3: 4C04  addSP 4           
08E4: 4200  pushRetOrPos 0    
08E5: 4401  pushb 1           
08E6: 5102  eval 2            ; the operation 2
08E7: 5101  eval 1            ; the operation 1
08E8: 4435  pushb 53          
08E9: 2300  push.w 246        
08EA: 00F6  .word 246
08EB: 4415  pushb 21          
08EC: 2300  push.w 240        
08ED: 00F0  .word 240
08EE: 4E21  sysCall 33        ; olol_checkRectForMousePointer(240, 21, 246, 53) [the id 33]
08EF: 4C04  addSP 4           
08F0: 4200  pushRetOrPos 0    
08F1: 4401  pushb 1           
08F2: 5102  eval 2            ; the operation 2
08F3: 5101  eval 1            ; the operation 1
08F4: 4430  pushb 48          
08F5: 2300  push.w 254        
08F6: 00FE  .word 254
08F7: 441A  pushb 26          
08F8: 2300  push.w 247        
08F9: 00F7  .word 247
08FA: 4E21  sysCall 33        ; olol_checkRectForMousePointer(247, 26, 254, 48) [the id 33]
08FB: 4C04  addSP 4           
08FC: 4200  pushRetOrPos 0    
08FD: 4401  pushb 1           
08FE: 5102  eval 2            ; the operation 2
08FF: 5101  eval 1            ; the operation 1
0900: 2F00  ifNotJmp.w L0938  ; the jump to L0938 if the value is false
0901: 8938  .word 35128
0902: 2300  push.w 198        
0903: 00C6  .word 198
0904: 4E08  sysCall 8         ; olol_testGameFlag(198) [the id 8]
0905: 4C01  addSP 1           
0906: 4200  pushRetOrPos 0    
0907: 4400  pushb 0           
0908: 5102  eval 2            ; the operation 2
0909: 2F00  ifNotJmp.w L092E  ; the jump to L092E if the value is false
090A: 892E  .word 35118
090B: 4401  pushb 1           
090C: 2300  push.w 198        
090D: 00C6  .word 198
090E: 4E07  sysCall 7         ; olol_setGameFlag(198, 1) [the id 7]
090F: 4C02  addSP 2           
0910: 4400  pushb 0           
0911: 2300  push.w 160        
0912: 00A0  .word 160
0913: 44FF  pushb -1          
0914: 44FF  pushb -1          
0915: 446E  pushb 110         
0916: 4411  pushb 17          
0917: 4201  pushRetOrPos 1    
0918: 8279  jmp L0279         ; the jump
0919: 4C06  addSP 6           
091A: 4400  pushb 0           
091B: 4428  pushb 40          
091C: 44FF  pushb -1          
091D: 44FF  pushb -1          
091E: 446F  pushb 111         
091F: 440A  pushb 10          
0920: 4201  pushRetOrPos 1    
0921: 8279  jmp L0279         ; the jump
0922: 4C06  addSP 6           
0923: 4400  pushb 0           
0924: 2300  push.w 160        
0925: 00A0  .word 160
0926: 44FF  pushb -1          
0927: 44FF  pushb -1          
0928: 4470  pushb 112         
0929: 4411  pushb 17          
092A: 4201  pushRetOrPos 1    
092B: 8279  jmp L0279         ; the jump
092C: 4C06  addSP 6           
092D: 8938  jmp L0938         ; the jump
L092E:
092E: 4400  pushb 0           
092F: 2300  push.w 160        
0930: 00A0  .word 160
0931: 44FF  pushb -1          
0932: 44FF  pushb -1          
0933: 4471  pushb 113         
0934: 4411  pushb 17          
0935: 4201  pushRetOrPos 1    
0936: 8279  jmp L0279         ; the jump
0937: 4C06  addSP 6           
L0938:
0938: 4400  pushb 0           
0939: 4401  pushb 1           
093A: 4E62  sysCall 98        ; olol_drawExitButton(1, 0) [the id 98]
093B: 4C02  addSP 2           
093C: 4C01  addSP 1           
093D: 4801  popRetOrPos 1     
093E: 0041  .word 65            ; the mask of the trigger of the function 426
=== the function 426: the descriptor 0x0041 at the word 2366, the code at 2367
L093F:
093F: 4400  pushb 0           
0940: 4400  pushb 0           
0941: 440A  pushb 10          
0942: 4E30  sysCall 48        ; olol_setGlobalVar(10, 0, 0) [the id 48]
0943: 4C03  addSP 3           
0944: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
0945: 4200  pushRetOrPos 0    
0946: 4403  pushb 3           
0947: 5103  eval 3            ; the operation 3
0948: 2F00  ifNotJmp.w L095B  ; the jump to L095B if the value is false
0949: 895B  .word 35163
094A: 2300  push.w 427        
094B: 01AB  .word 427
094C: 4400  pushb 0           
094D: 4400  pushb 0           
094E: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 427) [the id 48]
094F: 4C03  addSP 3           
0950: 4413  pushb 19          
0951: 2300  push.w 16447      
0952: 403F  .word 16447
0953: 4402  pushb 2           
0954: 4401  pushb 1           
0955: 440F  pushb 15          
0956: 510D  eval 13           ; the operation 13
0957: 510F  eval 15           ; the operation 15
0958: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
0959: 4C03  addSP 3           
095A: 4801  popRetOrPos 1     
L095B:
095B: 4E6A  sysCall 106       ; olol_stopPortraitSpeechAnim() [the id 106]
095C: 4404  pushb 4           
095D: 4E08  sysCall 8         ; olol_testGameFlag(4) [the id 8]
095E: 4C01  addSP 1           
095F: 4200  pushRetOrPos 0    
0960: 4400  pushb 0           
0961: 5102  eval 2            ; the operation 2
0962: 4427  pushb 39          
0963: 4E08  sysCall 8         ; olol_testGameFlag(39) [the id 8]
0964: 4C01  addSP 1           
0965: 4200  pushRetOrPos 0    
0966: 4401  pushb 1           
0967: 5102  eval 2            ; the operation 2
0968: 5101  eval 1            ; the operation 1
0969: 44FF  pushb -1          
096A: 4E7B  sysCall 123       ; olol_checkMonsterTypeHostility(-1) [the id 123]
096B: 4C01  addSP 1           
096C: 4200  pushRetOrPos 0    
096D: 5101  eval 1            ; the operation 1
096E: 2F00  ifNotJmp.w L097C  ; the jump to L097C if the value is false
096F: 897C  .word 35196
0970: 2300  push.w 427        
0971: 01AB  .word 427
0972: 4400  pushb 0           
0973: 4400  pushb 0           
0974: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 427) [the id 48]
0975: 4C03  addSP 3           
0976: 4450  pushb 80          
0977: 4400  pushb 0           
0978: 4400  pushb 0           
0979: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 80) [the id 94]
097A: 4C03  addSP 3           
097B: 4801  popRetOrPos 1     
L097C:
097C: 4500  pushReg 0         ; the register 0
097D: 4440  pushb 64          
097E: 5102  eval 2            ; the operation 2
097F: 2F00  ifNotJmp.w L0987  ; the jump to L0987 if the value is false
0980: 8987  .word 35207
0981: 2300  push.w 426        
0982: 01AA  .word 426
0983: 4400  pushb 0           
0984: 4400  pushb 0           
0985: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 426) [the id 48]
0986: 4C03  addSP 3           
L0987:
0987: 4412  pushb 18          
0988: 4400  pushb 0           
0989: 4E4E  sysCall 78        ; olol_loadTimScript(0, 18 "b'DRGERIM'") [the id 78]
098A: 4C02  addSP 2           
098B: 4468  pushb 104         
098C: 4E57  sysCall 87        ; olol_playSoundEffect(104) [the id 87]
098D: 4C01  addSP 1           
098E: 4401  pushb 1           
098F: 4400  pushb 0           
0990: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0991: 4C02  addSP 2           
0992: 4400  pushb 0           
0993: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0994: 4C01  addSP 1           
0995: 4E39  sysCall 57        ; olol_fadeClearSceneWindow() [the id 57]
0996: 2300  push.w 251        
0997: 00FB  .word 251
0998: 4E64  sysCall 100       ; olol_playMusicTrack(251) [the id 100]
0999: 4C01  addSP 1           
099A: 4402  pushb 2           
099B: 4413  pushb 19          
099C: 4E29  sysCall 41        ; olol_loadBitmap(19 "b'GERIM.CPS'", 2) [the id 41]
099D: 4C02  addSP 2           
099E: 4400  pushb 0           
099F: 4402  pushb 2           
09A0: 4478  pushb 120         
09A1: 2300  push.w 176        
09A2: 00B0  .word 176
09A3: 4400  pushb 0           
09A4: 4470  pushb 112         
09A5: 4400  pushb 0           
09A6: 4400  pushb 0           
09A7: 4E37  sysCall 55        ; olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0) [the id 55]
09A8: 4C08  addSP 8           
09A9: 4401  pushb 1           
09AA: 4400  pushb 0           
09AB: 4E62  sysCall 98        ; olol_drawExitButton(0, 1) [the id 98]
09AC: 4C02  addSP 2           
09AD: 4401  pushb 1           
09AE: 4E51  sysCall 81        ; olol_initSceneWindowDialogue(1) [the id 81]
09AF: 4C01  addSP 1           
09B0: 440B  pushb 11          
09B1: 4E08  sysCall 8         ; olol_testGameFlag(11) [the id 8]
09B2: 4C01  addSP 1           
09B3: 4200  pushRetOrPos 0    
09B4: 4401  pushb 1           
09B5: 5102  eval 2            ; the operation 2
09B6: 2F00  ifNotJmp.w L09FE  ; the jump to L09FE if the value is false
09B7: 89FE  .word 35326
09B8: 440F  pushb 15          
09B9: 4E08  sysCall 8         ; olol_testGameFlag(15) [the id 8]
09BA: 4C01  addSP 1           
09BB: 4200  pushRetOrPos 0    
09BC: 4400  pushb 0           
09BD: 5102  eval 2            ; the operation 2
09BE: 4419  pushb 25          
09BF: 4E08  sysCall 8         ; olol_testGameFlag(25) [the id 8]
09C0: 4C01  addSP 1           
09C1: 4200  pushRetOrPos 0    
09C2: 4401  pushb 1           
09C3: 5102  eval 2            ; the operation 2
09C4: 5100  eval 0            ; the operation 0
09C5: 2300  push.w 201        
09C6: 00C9  .word 201
09C7: 4E08  sysCall 8         ; olol_testGameFlag(201) [the id 8]
09C8: 4C01  addSP 1           
09C9: 4200  pushRetOrPos 0    
09CA: 4401  pushb 1           
09CB: 5102  eval 2            ; the operation 2
09CC: 5100  eval 0            ; the operation 0
09CD: 2F00  ifNotJmp.w L09DB  ; the jump to L09DB if the value is false
09CE: 89DB  .word 35291
09CF: 4414  pushb 20          
09D0: 4400  pushb 0           
09D1: 4E4E  sysCall 78        ; olol_loadTimScript(0, 20 "b'GERIM1'") [the id 78]
09D2: 4C02  addSP 2           
09D3: 4401  pushb 1           
09D4: 4400  pushb 0           
09D5: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
09D6: 4C02  addSP 2           
09D7: 4400  pushb 0           
09D8: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
09D9: 4C01  addSP 1           
09DA: 89FD  jmp L09FD         ; the jump
L09DB:
09DB: 4408  pushb 8           
09DC: 4401  pushb 1           
09DD: 510F  eval 15           ; the operation 15
09DE: 4404  pushb 4           
09DF: 510F  eval 15           ; the operation 15
09E0: 4420  pushb 32          
09E1: 510F  eval 15           ; the operation 15
09E2: 4400  pushb 0           
09E3: 4423  pushb 35          
09E4: 2300  push.w 184        
09E5: 00B8  .word 184
09E6: 4401  pushb 1           
09E7: 4414  pushb 20          
09E8: 4E19  sysCall 25        ; olol_initAnimStruct(20 "b'GERIM1'", 1, 184, 35, 0, ?) [the id 25]
09E9: 4C06  addSP 6           
09EA: 4408  pushb 8           
09EB: 4420  pushb 32          
09EC: 510F  eval 15           ; the operation 15
09ED: 4404  pushb 4           
09EE: 510F  eval 15           ; the operation 15
09EF: 4404  pushb 4           
09F0: 4417  pushb 23          
09F1: 4470  pushb 112         
09F2: 4404  pushb 4           
09F3: 4410  pushb 16          
09F4: 4E19  sysCall 25        ; olol_initAnimStruct(16 "b'GERIM4'", 4, 112, 23, 4, ?) [the id 25]
09F5: 4C06  addSP 6           
09F6: 4400  pushb 0           
09F7: 4401  pushb 1           
09F8: 4402  pushb 2           
09F9: 4404  pushb 4           
09FA: 4E1A  sysCall 26        ; olol_playAnimationPart(4, 2, 1, 0) [the id 26]
09FB: 4C04  addSP 4           
09FC: 4E28  sysCall 40        ; olol_fadePalette() [the id 40]
L09FD:
09FD: 8A13  jmp L0A13         ; the jump
L09FE:
09FE: 4415  pushb 21          
09FF: 4400  pushb 0           
0A00: 4E4E  sysCall 78        ; olol_loadTimScript(0, 21 "b'GERIM2'") [the id 78]
0A01: 4C02  addSP 2           
0A02: 4401  pushb 1           
0A03: 4400  pushb 0           
0A04: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0A05: 4C02  addSP 2           
0A06: 4400  pushb 0           
0A07: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0A08: 4C01  addSP 1           
0A09: 4400  pushb 0           
0A0A: 2300  push.w 128        
0A0B: 0080  .word 128
0A0C: 2300  push.w 128        
0A0D: 0080  .word 128
0A0E: 2300  push.w 558        
0A0F: 022E  .word 558
0A10: 4400  pushb 0           
0A11: 4E44  sysCall 68        ; olol_moveMonster(0, 558, 128, 128, 0) [the id 68]
0A12: 4C05  addSP 5           
L0A13:
0A13: 4400  pushb 0           
0A14: 44FF  pushb -1          
0A15: 4401  pushb 1           
0A16: 2300  push.w 350        
0A17: 015E  .word 350
0A18: 4401  pushb 1           
0A19: 4400  pushb 0           
0A1A: 4407  pushb 7           
0A1B: 4404  pushb 4           
0A1C: 4400  pushb 0           
0A1D: 4404  pushb 4           
0A1E: 4E23  sysCall 35        ; olol_setupBackgroundAnimationPart(4, 0, 4, 7, 0, 1, 350, 1, -1, 0) [the id 35]
0A1F: 4C0A  addSP 10          
0A20: 4400  pushb 0           
0A21: 44FF  pushb -1          
0A22: 4401  pushb 1           
0A23: 4400  pushb 0           
0A24: 4400  pushb 0           
0A25: 4400  pushb 0           
0A26: 4403  pushb 3           
0A27: 4401  pushb 1           
0A28: 4401  pushb 1           
0A29: 4404  pushb 4           
0A2A: 4E23  sysCall 35        ; olol_setupBackgroundAnimationPart(4, 1, 1, 3, 0, 0, 0, 1, -1, 0) [the id 35]
0A2B: 4C0A  addSP 10          
0A2C: 4400  pushb 0           
0A2D: 4404  pushb 4           
0A2E: 4E24  sysCall 36        ; olol_startBackgroundAnimation(4, 0) [the id 36]
0A2F: 4C02  addSP 2           
0A30: 4416  pushb 22          
0A31: 4401  pushb 1           
0A32: 4E4E  sysCall 78        ; olol_loadTimScript(1, 22 "b'GERIM3'") [the id 78]
0A33: 4C02  addSP 2           
0A34: 440F  pushb 15          
0A35: 4E08  sysCall 8         ; olol_testGameFlag(15) [the id 8]
0A36: 4C01  addSP 1           
0A37: 4200  pushRetOrPos 0    
0A38: 4419  pushb 25          
0A39: 4E08  sysCall 8         ; olol_testGameFlag(25) [the id 8]
0A3A: 4C01  addSP 1           
0A3B: 4200  pushRetOrPos 0    
0A3C: 4400  pushb 0           
0A3D: 5102  eval 2            ; the operation 2
0A3E: 5100  eval 0            ; the operation 0
0A3F: 2300  push.w 201        
0A40: 00C9  .word 201
0A41: 4E08  sysCall 8         ; olol_testGameFlag(201) [the id 8]
0A42: 4C01  addSP 1           
0A43: 4200  pushRetOrPos 0    
0A44: 4400  pushb 0           
0A45: 5102  eval 2            ; the operation 2
0A46: 5100  eval 0            ; the operation 0
0A47: 2F00  ifNotJmp.w L0A74  ; the jump to L0A74 if the value is false
0A48: 8A74  .word 35444
0A49: 2300  push.w 133        
0A4A: 0085  .word 133
0A4B: 4E7A  sysCall 122       ; olol_playDialogueTalkText(133) [the id 122]
0A4C: 4C01  addSP 1           
0A4D: 44FF  pushb -1          
0A4E: 44FF  pushb -1          
0A4F: 445B  pushb 91          
0A50: 4401  pushb 1           
0A51: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 91, -1, -1) [the id 69]
0A52: 4C04  addSP 4           
0A53: 4201  pushRetOrPos 1    
0A54: 8101  jmp L0101         ; the jump
0A55: 2300  push.w 130        
0A56: 0082  .word 130
0A57: 4401  pushb 1           
0A58: 4400  pushb 0           
0A59: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 1, 130) [the id 94]
0A5A: 4C03  addSP 3           
0A5B: 44FF  pushb -1          
0A5C: 44FF  pushb -1          
0A5D: 445B  pushb 91          
0A5E: 4401  pushb 1           
0A5F: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 91, -1, -1) [the id 69]
0A60: 4C04  addSP 4           
0A61: 4201  pushRetOrPos 1    
0A62: 8110  jmp L0110         ; the jump
0A63: 2300  push.w 134        
0A64: 0086  .word 134
0A65: 4E7A  sysCall 122       ; olol_playDialogueTalkText(134) [the id 122]
0A66: 4C01  addSP 1           
0A67: 44FF  pushb -1          
0A68: 44FF  pushb -1          
0A69: 445B  pushb 91          
0A6A: 4401  pushb 1           
0A6B: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 91, -1, -1) [the id 69]
0A6C: 4C04  addSP 4           
0A6D: 4201  pushRetOrPos 1    
0A6E: 8101  jmp L0101         ; the jump
0A6F: 4401  pushb 1           
0A70: 2300  push.w 201        
0A71: 00C9  .word 201
0A72: 4E07  sysCall 7         ; olol_setGameFlag(201, 1) [the id 7]
0A73: 4C02  addSP 2           
L0A74:
0A74: 4400  pushb 0           
0A75: 4400  pushb 0           
0A76: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0A77: 4C02  addSP 2           
0A78: 4801  popRetOrPos 1     
0A79: 0040  .word 64            ; the mask of the trigger of the function 425
=== the function 425: the descriptor 0x0040 at the word 2681, the code at 2682
L0A7A:
0A7A: 4401  pushb 1           
0A7B: 4400  pushb 0           
0A7C: 4E62  sysCall 98        ; olol_drawExitButton(0, 1) [the id 98]
0A7D: 4C02  addSP 2           
0A7E: 447A  pushb 122         
0A7F: 2300  push.w 291        
0A80: 0123  .word 291
0A81: 4468  pushb 104         
0A82: 2300  push.w 250        
0A83: 00FA  .word 250
0A84: 4E21  sysCall 33        ; olol_checkRectForMousePointer(250, 104, 291, 122) [the id 33]
0A85: 4C04  addSP 4           
0A86: 4200  pushRetOrPos 0    
0A87: 4401  pushb 1           
0A88: 5102  eval 2            ; the operation 2
0A89: 2F00  ifNotJmp.w L0AC0  ; the jump to L0AC0 if the value is false
0A8A: 8AC0  .word 35520
0A8B: 440B  pushb 11          
0A8C: 4E08  sysCall 8         ; olol_testGameFlag(11) [the id 8]
0A8D: 4C01  addSP 1           
0A8E: 4200  pushRetOrPos 0    
0A8F: 4401  pushb 1           
0A90: 5102  eval 2            ; the operation 2
0A91: 2F00  ifNotJmp.w L0A98  ; the jump to L0A98 if the value is false
0A92: 8A98  .word 35480
0A93: 2300  push.w 137        
0A94: 0089  .word 137
0A95: 4E7A  sysCall 122       ; olol_playDialogueTalkText(137) [the id 122]
0A96: 4C01  addSP 1           
0A97: 8A9F  jmp L0A9F         ; the jump
L0A98:
0A98: 4412  pushb 18          
0A99: 4E7A  sysCall 122       ; olol_playDialogueTalkText(18 LORE01c-5) [the id 122]
0A9A: 4C01  addSP 1           
0A9B: 4401  pushb 1           
0A9C: 440B  pushb 11          
0A9D: 4E07  sysCall 7         ; olol_setGameFlag(11, 1) [the id 7]
0A9E: 4C02  addSP 2           
L0A9F:
0A9F: 44FF  pushb -1          
0AA0: 44FF  pushb -1          
0AA1: 445A  pushb 90          
0AA2: 4401  pushb 1           
0AA3: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
0AA4: 4C04  addSP 4           
0AA5: 2300  push.w 427        
0AA6: 01AB  .word 427
0AA7: 4400  pushb 0           
0AA8: 4400  pushb 0           
0AA9: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 427) [the id 48]
0AAA: 4C03  addSP 3           
0AAB: 4201  pushRetOrPos 1    
0AAC: 8101  jmp L0101         ; the jump
0AAD: 2300  push.w 250        
0AAE: 00FA  .word 250
0AAF: 4E63  sysCall 99        ; olol_loadSoundFile(250) [the id 99]
0AB0: 4C01  addSP 1           
0AB1: 4401  pushb 1           
0AB2: 4E52  sysCall 82        ; olol_restoreAfterSceneWindowDialogue(1) [the id 82]
0AB3: 4C01  addSP 1           
0AB4: 4404  pushb 4           
0AB5: 4E1B  sysCall 27        ; olol_freeAnimStruct(4) [the id 27]
0AB6: 4C01  addSP 1           
0AB7: 4401  pushb 1           
0AB8: 4E1B  sysCall 27        ; olol_freeAnimStruct(1) [the id 27]
0AB9: 4C01  addSP 1           
0ABA: 4401  pushb 1           
0ABB: 4E50  sysCall 80        ; olol_releaseTimScript(1) [the id 80]
0ABC: 4C01  addSP 1           
0ABD: 4201  pushRetOrPos 1    
0ABE: 82BA  jmp L02BA         ; the jump
0ABF: 4801  popRetOrPos 1     
L0AC0:
0AC0: 4E53  sysCall 83        ; olol_getItemInHand() [the id 83]
0AC1: 4200  pushRetOrPos 0    
0AC2: 4907  popReg 7          
0AC3: 4507  pushReg 7         ; the register 7
0AC4: 4400  pushb 0           
0AC5: 5106  eval 6            ; the operation 6
0AC6: 2F00  ifNotJmp.w L0AD2  ; the jump to L0AD2 if the value is false
0AC7: 8AD2  .word 35538
0AC8: 4400  pushb 0           
0AC9: 4400  pushb 0           
0ACA: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0ACB: 4C02  addSP 2           
0ACC: 4454  pushb 84          
0ACD: 4401  pushb 1           
0ACE: 4201  pushRetOrPos 1    
0ACF: 80E2  jmp L00E2         ; the jump
0AD0: 4C02  addSP 2           
0AD1: 4801  popRetOrPos 1     
L0AD2:
0AD2: 4432  pushb 50          
0AD3: 2300  push.w 212        
0AD4: 00D4  .word 212
0AD5: 4422  pushb 34          
0AD6: 2300  push.w 184        
0AD7: 00B8  .word 184
0AD8: 4E21  sysCall 33        ; olol_checkRectForMousePointer(184, 34, 212, 50) [the id 33]
0AD9: 4C04  addSP 4           
0ADA: 4200  pushRetOrPos 0    
0ADB: 4401  pushb 1           
0ADC: 5102  eval 2            ; the operation 2
0ADD: 443C  pushb 60          
0ADE: 2300  push.w 219        
0ADF: 00DB  .word 219
0AE0: 4432  pushb 50          
0AE1: 2300  push.w 179        
0AE2: 00B3  .word 179
0AE3: 4E21  sysCall 33        ; olol_checkRectForMousePointer(179, 50, 219, 60) [the id 33]
0AE4: 4C04  addSP 4           
0AE5: 4200  pushRetOrPos 0    
0AE6: 4401  pushb 1           
0AE7: 5102  eval 2            ; the operation 2
0AE8: 5101  eval 1            ; the operation 1
0AE9: 4448  pushb 72          
0AEA: 2300  push.w 224        
0AEB: 00E0  .word 224
0AEC: 443C  pushb 60          
0AED: 2300  push.w 175        
0AEE: 00AF  .word 175
0AEF: 4E21  sysCall 33        ; olol_checkRectForMousePointer(175, 60, 224, 72) [the id 33]
0AF0: 4C04  addSP 4           
0AF1: 4200  pushRetOrPos 0    
0AF2: 4401  pushb 1           
0AF3: 5102  eval 2            ; the operation 2
0AF4: 5101  eval 1            ; the operation 1
0AF5: 2F00  ifNotJmp.w L0B01  ; the jump to L0B01 if the value is false
0AF6: 8B01  .word 35585
0AF7: 4400  pushb 0           
0AF8: 4400  pushb 0           
0AF9: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0AFA: 4C02  addSP 2           
0AFB: 4411  pushb 17          
0AFC: 4401  pushb 1           
0AFD: 4201  pushRetOrPos 1    
0AFE: 80E2  jmp L00E2         ; the jump
0AFF: 4C02  addSP 2           
0B00: 4801  popRetOrPos 1     
L0B01:
0B01: 445F  pushb 95          
0B02: 2300  push.w 257        
0B03: 0101  .word 257
0B04: 4458  pushb 88          
0B05: 2300  push.w 265        
0B06: 0109  .word 265
0B07: 4E21  sysCall 33        ; olol_checkRectForMousePointer(265, 88, 257, 95) [the id 33]
0B08: 4C04  addSP 4           
0B09: 4200  pushRetOrPos 0    
0B0A: 4401  pushb 1           
0B0B: 5102  eval 2            ; the operation 2
0B0C: 4477  pushb 119         
0B0D: 2300  push.w 281        
0B0E: 0119  .word 281
0B0F: 445F  pushb 95          
0B10: 2300  push.w 257        
0B11: 0101  .word 257
0B12: 4E21  sysCall 33        ; olol_checkRectForMousePointer(257, 95, 281, 119) [the id 33]
0B13: 4C04  addSP 4           
0B14: 4200  pushRetOrPos 0    
0B15: 4401  pushb 1           
0B16: 5102  eval 2            ; the operation 2
0B17: 5101  eval 1            ; the operation 1
0B18: 2F00  ifNotJmp.w L0B24  ; the jump to L0B24 if the value is false
0B19: 8B24  .word 35620
0B1A: 4400  pushb 0           
0B1B: 4400  pushb 0           
0B1C: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0B1D: 4C02  addSP 2           
0B1E: 4456  pushb 86          
0B1F: 4401  pushb 1           
0B20: 4201  pushRetOrPos 1    
0B21: 80E2  jmp L00E2         ; the jump
0B22: 4C02  addSP 2           
0B23: 4801  popRetOrPos 1     
L0B24:
0B24: 4478  pushb 120         
0B25: 2300  push.w 261        
0B26: 0105  .word 261
0B27: 442E  pushb 46          
0B28: 2300  push.w 152        
0B29: 0098  .word 152
0B2A: 4E21  sysCall 33        ; olol_checkRectForMousePointer(152, 46, 261, 120) [the id 33]
0B2B: 4C04  addSP 4           
0B2C: 4200  pushRetOrPos 0    
0B2D: 4401  pushb 1           
0B2E: 5102  eval 2            ; the operation 2
0B2F: 2F00  ifNotJmp.w L0B3B  ; the jump to L0B3B if the value is false
0B30: 8B3B  .word 35643
0B31: 4400  pushb 0           
0B32: 4400  pushb 0           
0B33: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0B34: 4C02  addSP 2           
0B35: 4410  pushb 16          
0B36: 4401  pushb 1           
0B37: 4201  pushRetOrPos 1    
0B38: 80E2  jmp L00E2         ; the jump
0B39: 4C02  addSP 2           
0B3A: 4801  popRetOrPos 1     
L0B3B:
0B3B: 4400  pushb 0           
0B3C: 4400  pushb 0           
0B3D: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0B3E: 4C02  addSP 2           
0B3F: 4801  popRetOrPos 1     
0B40: 0041  .word 65            ; the mask of the trigger of the function 400
=== the function 400: the descriptor 0x0041 at the word 2880, the code at 2881
L0B41:
0B41: 4D01  subSP 1           
0B42: 4400  pushb 0           
0B43: 4400  pushb 0           
0B44: 440A  pushb 10          
0B45: 4E30  sysCall 48        ; olol_setGlobalVar(10, 0, 0) [the id 48]
0B46: 4C03  addSP 3           
0B47: 44FF  pushb -1          
0B48: 4E7B  sysCall 123       ; olol_checkMonsterTypeHostility(-1) [the id 123]
0B49: 4C01  addSP 1           
0B4A: 4200  pushRetOrPos 0    
0B4B: 2F00  ifNotJmp.w L0B5A  ; the jump to L0B5A if the value is false
0B4C: 8B5A  .word 35674
0B4D: 2300  push.w 399        
0B4E: 018F  .word 399
0B4F: 4400  pushb 0           
0B50: 4400  pushb 0           
0B51: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 399) [the id 48]
0B52: 4C03  addSP 3           
0B53: 4450  pushb 80          
0B54: 4400  pushb 0           
0B55: 4400  pushb 0           
0B56: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 80) [the id 94]
0B57: 4C03  addSP 3           
0B58: 4C01  addSP 1           
0B59: 4801  popRetOrPos 1     
L0B5A:
0B5A: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
0B5B: 4200  pushRetOrPos 0    
0B5C: 4401  pushb 1           
0B5D: 5103  eval 3            ; the operation 3
0B5E: 2F00  ifNotJmp.w L0B72  ; the jump to L0B72 if the value is false
0B5F: 8B72  .word 35698
0B60: 2300  push.w 399        
0B61: 018F  .word 399
0B62: 4401  pushb 1           
0B63: 4400  pushb 0           
0B64: 4E30  sysCall 48        ; olol_setGlobalVar(0, 1, 399) [the id 48]
0B65: 4C03  addSP 3           
0B66: 4413  pushb 19          
0B67: 2300  push.w 16447      
0B68: 403F  .word 16447
0B69: 4402  pushb 2           
0B6A: 4401  pushb 1           
0B6B: 440F  pushb 15          
0B6C: 510D  eval 13           ; the operation 13
0B6D: 510F  eval 15           ; the operation 15
0B6E: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
0B6F: 4C03  addSP 3           
0B70: 4C01  addSP 1           
0B71: 4801  popRetOrPos 1     
L0B72:
0B72: 4500  pushReg 0         ; the register 0
0B73: 4440  pushb 64          
0B74: 5102  eval 2            ; the operation 2
0B75: 2F00  ifNotJmp.w L0B7D  ; the jump to L0B7D if the value is false
0B76: 8B7D  .word 35709
0B77: 2300  push.w 400        
0B78: 0190  .word 400
0B79: 4400  pushb 0           
0B7A: 4400  pushb 0           
0B7B: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 400) [the id 48]
0B7C: 4C03  addSP 3           
L0B7D:
0B7D: 4417  pushb 23          
0B7E: 4400  pushb 0           
0B7F: 4E4E  sysCall 78        ; olol_loadTimScript(0, 23 "b'DRVICTOR'") [the id 78]
0B80: 4C02  addSP 2           
0B81: 4429  pushb 41          
0B82: 4E08  sysCall 8         ; olol_testGameFlag(41) [the id 8]
0B83: 4C01  addSP 1           
0B84: 4200  pushRetOrPos 0    
0B85: 2F00  ifNotJmp.w L0B8B  ; the jump to L0B8B if the value is false
0B86: 8B8B  .word 35723
0B87: 2300  push.w 327        
0B88: 0147  .word 327
0B89: 4A01  popBPNeg 1        ; the frame
0B8A: 8B8E  jmp L0B8E         ; the jump
L0B8B:
0B8B: 2300  push.w 255        
0B8C: 00FF  .word 255
0B8D: 4A01  popBPNeg 1        ; the frame
L0B8E:
0B8E: 4601  pushBPNeg 1       ; the frame
0B8F: 4E63  sysCall 99        ; olol_loadSoundFile(?) [the id 99]
0B90: 4C01  addSP 1           
0B91: 4401  pushb 1           
0B92: 4400  pushb 0           
0B93: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0B94: 4C02  addSP 2           
0B95: 4601  pushBPNeg 1       ; the frame
0B96: 4E64  sysCall 100       ; olol_playMusicTrack(?) [the id 100]
0B97: 4C01  addSP 1           
0B98: 4400  pushb 0           
0B99: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0B9A: 4C01  addSP 1           
0B9B: 4E39  sysCall 57        ; olol_fadeClearSceneWindow() [the id 57]
0B9C: 4400  pushb 0           
0B9D: 4E02  sysCall 2         ; olol_drawScene(0) [the id 2]
0B9E: 4C01  addSP 1           
0B9F: 4402  pushb 2           
0BA0: 4418  pushb 24          
0BA1: 4E29  sysCall 41        ; olol_loadBitmap(24 "b'VICTOR.CPS'", 2) [the id 41]
0BA2: 4C02  addSP 2           
0BA3: 4400  pushb 0           
0BA4: 4402  pushb 2           
0BA5: 4478  pushb 120         
0BA6: 2300  push.w 176        
0BA7: 00B0  .word 176
0BA8: 4400  pushb 0           
0BA9: 4470  pushb 112         
0BAA: 4400  pushb 0           
0BAB: 4400  pushb 0           
0BAC: 4E37  sysCall 55        ; olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0) [the id 55]
0BAD: 4C08  addSP 8           
0BAE: 4406  pushb 6           
0BAF: 4402  pushb 2           
0BB0: 4478  pushb 120         
0BB1: 2300  push.w 320        
0BB2: 0140  .word 320
0BB3: 4400  pushb 0           
0BB4: 4400  pushb 0           
0BB5: 4400  pushb 0           
0BB6: 4400  pushb 0           
0BB7: 4E37  sysCall 55        ; olol_copyRegion(0, 0, 0, 0, 320, 120, 2, 6) [the id 55]
0BB8: 4C08  addSP 8           
0BB9: 4201  pushRetOrPos 1    
0BBA: 800D  jmp L000D         ; the jump
0BBB: 4401  pushb 1           
0BBC: 4400  pushb 0           
0BBD: 4E62  sysCall 98        ; olol_drawExitButton(0, 1) [the id 98]
0BBE: 4C02  addSP 2           
0BBF: 4E3A  sysCall 58        ; olol_fadeSequencePalette() [the id 58]
0BC0: 4401  pushb 1           
0BC1: 4E51  sysCall 81        ; olol_initSceneWindowDialogue(1) [the id 81]
0BC2: 4C01  addSP 1           
0BC3: 440C  pushb 12          
0BC4: 4E08  sysCall 8         ; olol_testGameFlag(12) [the id 8]
0BC5: 4C01  addSP 1           
0BC6: 4200  pushRetOrPos 0    
0BC7: 4400  pushb 0           
0BC8: 5102  eval 2            ; the operation 2
0BC9: 2F00  ifNotJmp.w L0BDB  ; the jump to L0BDB if the value is false
0BCA: 8BDB  .word 35803
0BCB: 4401  pushb 1           
0BCC: 440C  pushb 12          
0BCD: 4E07  sysCall 7         ; olol_setGameFlag(12, 1) [the id 7]
0BCE: 4C02  addSP 2           
0BCF: 4419  pushb 25          
0BD0: 4400  pushb 0           
0BD1: 4E4E  sysCall 78        ; olol_loadTimScript(0, 25 "b'VICTOR1'") [the id 78]
0BD2: 4C02  addSP 2           
0BD3: 4401  pushb 1           
0BD4: 4400  pushb 0           
0BD5: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0BD6: 4C02  addSP 2           
0BD7: 4400  pushb 0           
0BD8: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0BD9: 4C01  addSP 1           
0BDA: 8BE6  jmp L0BE6         ; the jump
L0BDB:
0BDB: 441A  pushb 26          
0BDC: 4400  pushb 0           
0BDD: 4E4E  sysCall 78        ; olol_loadTimScript(0, 26 "b'VICTOR2'") [the id 78]
0BDE: 4C02  addSP 2           
0BDF: 4401  pushb 1           
0BE0: 4400  pushb 0           
0BE1: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0BE2: 4C02  addSP 2           
0BE3: 4400  pushb 0           
0BE4: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0BE5: 4C01  addSP 1           
L0BE6:
0BE6: 4400  pushb 0           
0BE7: 44FF  pushb -1          
0BE8: 4400  pushb 0           
0BE9: 4400  pushb 0           
0BEA: 4401  pushb 1           
0BEB: 4400  pushb 0           
0BEC: 440A  pushb 10          
0BED: 4405  pushb 5           
0BEE: 4400  pushb 0           
0BEF: 4400  pushb 0           
0BF0: 4E23  sysCall 35        ; olol_setupBackgroundAnimationPart(0, 0, 5, 10, 0, 1, 0, 0, -1, 0) [the id 35]
0BF1: 4C0A  addSP 10          
0BF2: 4400  pushb 0           
0BF3: 44FF  pushb -1          
0BF4: 4400  pushb 0           
0BF5: 4464  pushb 100         
0BF6: 4400  pushb 0           
0BF7: 4400  pushb 0           
0BF8: 4405  pushb 5           
0BF9: 440A  pushb 10          
0BFA: 4401  pushb 1           
0BFB: 4400  pushb 0           
0BFC: 4E23  sysCall 35        ; olol_setupBackgroundAnimationPart(0, 1, 10, 5, 0, 0, 100, 0, -1, 0) [the id 35]
0BFD: 4C0A  addSP 10          
0BFE: 441B  pushb 27          
0BFF: 4401  pushb 1           
0C00: 4E4E  sysCall 78        ; olol_loadTimScript(1, 27 "b'VICTOR3'") [the id 78]
0C01: 4C02  addSP 2           
0C02: 440F  pushb 15          
0C03: 4E08  sysCall 8         ; olol_testGameFlag(15) [the id 8]
0C04: 4C01  addSP 1           
0C05: 4200  pushRetOrPos 0    
0C06: 4419  pushb 25          
0C07: 4E08  sysCall 8         ; olol_testGameFlag(25) [the id 8]
0C08: 4C01  addSP 1           
0C09: 4200  pushRetOrPos 0    
0C0A: 4400  pushb 0           
0C0B: 5102  eval 2            ; the operation 2
0C0C: 5100  eval 0            ; the operation 0
0C0D: 2300  push.w 201        
0C0E: 00C9  .word 201
0C0F: 4E08  sysCall 8         ; olol_testGameFlag(201) [the id 8]
0C10: 4C01  addSP 1           
0C11: 4200  pushRetOrPos 0    
0C12: 4400  pushb 0           
0C13: 5102  eval 2            ; the operation 2
0C14: 5100  eval 0            ; the operation 0
0C15: 2300  push.w 203        
0C16: 00CB  .word 203
0C17: 4E08  sysCall 8         ; olol_testGameFlag(203) [the id 8]
0C18: 4C01  addSP 1           
0C19: 4200  pushRetOrPos 0    
0C1A: 4400  pushb 0           
0C1B: 5102  eval 2            ; the operation 2
0C1C: 5100  eval 0            ; the operation 0
0C1D: 2F00  ifNotJmp.w L0C3E  ; the jump to L0C3E if the value is false
0C1E: 8C3E  .word 35902
0C1F: 2300  push.w 130        
0C20: 0082  .word 130
0C21: 4401  pushb 1           
0C22: 4400  pushb 0           
0C23: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 1, 130) [the id 94]
0C24: 4C03  addSP 3           
0C25: 44FF  pushb -1          
0C26: 44FF  pushb -1          
0C27: 445B  pushb 91          
0C28: 4401  pushb 1           
0C29: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 91, -1, -1) [the id 69]
0C2A: 4C04  addSP 4           
0C2B: 4201  pushRetOrPos 1    
0C2C: 8110  jmp L0110         ; the jump
0C2D: 2300  push.w 131        
0C2E: 0083  .word 131
0C2F: 4E7A  sysCall 122       ; olol_playDialogueTalkText(131) [the id 122]
0C30: 4C01  addSP 1           
0C31: 44FF  pushb -1          
0C32: 44FF  pushb -1          
0C33: 445B  pushb 91          
0C34: 4401  pushb 1           
0C35: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 91, -1, -1) [the id 69]
0C36: 4C04  addSP 4           
0C37: 4201  pushRetOrPos 1    
0C38: 8101  jmp L0101         ; the jump
0C39: 4401  pushb 1           
0C3A: 2300  push.w 203        
0C3B: 00CB  .word 203
0C3C: 4E07  sysCall 7         ; olol_setGameFlag(203, 1) [the id 7]
0C3D: 4C02  addSP 2           
L0C3E:
0C3E: 4400  pushb 0           
0C3F: 4400  pushb 0           
0C40: 4E24  sysCall 36        ; olol_startBackgroundAnimation(0, 0) [the id 36]
0C41: 4C02  addSP 2           
0C42: 4400  pushb 0           
0C43: 4400  pushb 0           
0C44: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0C45: 4C02  addSP 2           
0C46: 4C01  addSP 1           
0C47: 4801  popRetOrPos 1     
0C48: 0040  .word 64            ; the mask of the trigger of the function 401
=== the function 401: the descriptor 0x0040 at the word 3144, the code at 3145
L0C49:
0C49: 4D02  subSP 2           
0C4A: 4400  pushb 0           
0C4B: 4A01  popBPNeg 1        ; the frame
0C4C: 4401  pushb 1           
0C4D: 4400  pushb 0           
0C4E: 4E62  sysCall 98        ; olol_drawExitButton(0, 1) [the id 98]
0C4F: 4C02  addSP 2           
0C50: 4400  pushb 0           
0C51: 4E2A  sysCall 42        ; olol_stopBackgroundAnimation(0) [the id 42]
0C52: 4C01  addSP 1           
0C53: 4405  pushb 5           
0C54: 4401  pushb 1           
0C55: 4405  pushb 5           
0C56: 4400  pushb 0           
0C57: 4E1A  sysCall 26        ; olol_playAnimationPart(0, 5, 1, 5) [the id 26]
0C58: 4C04  addSP 4           
0C59: 447A  pushb 122         
0C5A: 2300  push.w 291        
0C5B: 0123  .word 291
0C5C: 4468  pushb 104         
0C5D: 2300  push.w 250        
0C5E: 00FA  .word 250
0C5F: 4E21  sysCall 33        ; olol_checkRectForMousePointer(250, 104, 291, 122) [the id 33]
0C60: 4C04  addSP 4           
0C61: 4200  pushRetOrPos 0    
0C62: 4401  pushb 1           
0C63: 5102  eval 2            ; the operation 2
0C64: 2F00  ifNotJmp.w L0C8E  ; the jump to L0C8E if the value is false
0C65: 8C8E  .word 35982
0C66: 442B  pushb 43          
0C67: 4E7A  sysCall 122       ; olol_playDialogueTalkText(43 LORE05a-6) [the id 122]
0C68: 4C01  addSP 1           
0C69: 44FF  pushb -1          
0C6A: 44FF  pushb -1          
0C6B: 445A  pushb 90          
0C6C: 4401  pushb 1           
0C6D: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
0C6E: 4C04  addSP 4           
0C6F: 4201  pushRetOrPos 1    
0C70: 8101  jmp L0101         ; the jump
0C71: 4401  pushb 1           
0C72: 4E50  sysCall 80        ; olol_releaseTimScript(1) [the id 80]
0C73: 4C01  addSP 1           
0C74: 4405  pushb 5           
0C75: 4405  pushb 5           
0C76: 4401  pushb 1           
0C77: 4400  pushb 0           
0C78: 4E1A  sysCall 26        ; olol_playAnimationPart(0, 1, 5, 5) [the id 26]
0C79: 4C04  addSP 4           
0C7A: 2300  push.w 250        
0C7B: 00FA  .word 250
0C7C: 4E63  sysCall 99        ; olol_loadSoundFile(250) [the id 99]
0C7D: 4C01  addSP 1           
0C7E: 4400  pushb 0           
0C7F: 4E1B  sysCall 27        ; olol_freeAnimStruct(0) [the id 27]
0C80: 4C01  addSP 1           
0C81: 2300  push.w 399        
0C82: 018F  .word 399
0C83: 4401  pushb 1           
0C84: 4400  pushb 0           
0C85: 4E30  sysCall 48        ; olol_setGlobalVar(0, 1, 399) [the id 48]
0C86: 4C03  addSP 3           
0C87: 4401  pushb 1           
0C88: 4E52  sysCall 82        ; olol_restoreAfterSceneWindowDialogue(1) [the id 82]
0C89: 4C01  addSP 1           
0C8A: 4201  pushRetOrPos 1    
0C8B: 82BA  jmp L02BA         ; the jump
0C8C: 4C02  addSP 2           
0C8D: 4801  popRetOrPos 1     
L0C8E:
0C8E: 4E53  sysCall 83        ; olol_getItemInHand() [the id 83]
0C8F: 4200  pushRetOrPos 0    
0C90: 4907  popReg 7          
0C91: 4507  pushReg 7         ; the register 7
0C92: 4400  pushb 0           
0C93: 5106  eval 6            ; the operation 6
0C94: 2F00  ifNotJmp.w L0D8C  ; the jump to L0D8C if the value is false
0C95: 8D8C  .word 36236
0C96: 4404  pushb 4           
0C97: 4507  pushReg 7         ; the register 7
0C98: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
0C99: 4C02  addSP 2           
0C9A: 4200  pushRetOrPos 0    
0C9B: 445D  pushb 93          
0C9C: 5102  eval 2            ; the operation 2
0C9D: 4404  pushb 4           
0C9E: 4507  pushReg 7         ; the register 7
0C9F: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
0CA0: 4C02  addSP 2           
0CA1: 4200  pushRetOrPos 0    
0CA2: 442C  pushb 44          
0CA3: 5102  eval 2            ; the operation 2
0CA4: 5101  eval 1            ; the operation 1
0CA5: 4404  pushb 4           
0CA6: 4507  pushReg 7         ; the register 7
0CA7: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
0CA8: 4C02  addSP 2           
0CA9: 4200  pushRetOrPos 0    
0CAA: 445A  pushb 90          
0CAB: 5102  eval 2            ; the operation 2
0CAC: 5101  eval 1            ; the operation 1
0CAD: 4404  pushb 4           
0CAE: 4507  pushReg 7         ; the register 7
0CAF: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
0CB0: 4C02  addSP 2           
0CB1: 4200  pushRetOrPos 0    
0CB2: 4451  pushb 81          
0CB3: 5102  eval 2            ; the operation 2
0CB4: 5101  eval 1            ; the operation 1
0CB5: 2F00  ifNotJmp.w L0CEB  ; the jump to L0CEB if the value is false
0CB6: 8CEB  .word 36075
0CB7: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
0CB8: 440E  pushb 14          
0CB9: 4507  pushReg 7         ; the register 7
0CBA: 4E12  sysCall 18        ; olol_getItemPara(?, 14) [the id 18]
0CBB: 4C02  addSP 2           
0CBC: 4200  pushRetOrPos 0    
0CBD: 4EBD  sysCall -67       ; olol_getItemPrice(?) [the id 189]
0CBE: 4C01  addSP 1           
0CBF: 4200  pushRetOrPos 0    
0CC0: 4A02  popBPNeg 2        ; the frame
0CC1: 4602  pushBPNeg 2       ; the frame
0CC2: 4428  pushb 40          
0CC3: 4E7A  sysCall 122       ; olol_playDialogueTalkText(40 LORE05a-3) [the id 122]
0CC4: 4C02  addSP 2           
0CC5: 4456  pushb 86          
0CC6: 4602  pushBPNeg 2       ; the frame
0CC7: 4EBC  sysCall -68       ; olol_queueSpeech(?, 86) [the id 188]
0CC8: 4C02  addSP 2           
0CC9: 44FF  pushb -1          
0CCA: 445D  pushb 93          
0CCB: 445C  pushb 92          
0CCC: 4402  pushb 2           
0CCD: 4E45  sysCall 69        ; olol_setupDialogueButtons(2, 92, 93, -1) [the id 69]
0CCE: 4C04  addSP 4           
0CCF: 4201  pushRetOrPos 1    
0CD0: 8101  jmp L0101         ; the jump
0CD1: 4507  pushReg 7         ; the register 7
0CD2: 4401  pushb 1           
0CD3: 5102  eval 2            ; the operation 2
0CD4: 2F00  ifNotJmp.w L0CDB  ; the jump to L0CDB if the value is false
0CD5: 8CDB  .word 36059
0CD6: 4602  pushBPNeg 2       ; the frame
0CD7: 4401  pushb 1           
0CD8: 4201  pushRetOrPos 1    
0CD9: 806E  jmp L006E         ; the jump
0CDA: 4C02  addSP 2           
L0CDB:
0CDB: 4405  pushb 5           
0CDC: 4405  pushb 5           
0CDD: 4401  pushb 1           
0CDE: 4400  pushb 0           
0CDF: 4E1A  sysCall 26        ; olol_playAnimationPart(0, 1, 5, 5) [the id 26]
0CE0: 4C04  addSP 4           
0CE1: 4400  pushb 0           
0CE2: 4400  pushb 0           
0CE3: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0CE4: 4C02  addSP 2           
0CE5: 4400  pushb 0           
0CE6: 4400  pushb 0           
0CE7: 4E24  sysCall 36        ; olol_startBackgroundAnimation(0, 0) [the id 36]
0CE8: 4C02  addSP 2           
0CE9: 4C02  addSP 2           
0CEA: 4801  popRetOrPos 1     
L0CEB:
0CEB: 4410  pushb 16          
0CEC: 4507  pushReg 7         ; the register 7
0CED: 4E12  sysCall 18        ; olol_getItemPara(?, 16) [the id 18]
0CEE: 4C02  addSP 2           
0CEF: 4200  pushRetOrPos 0    
0CF0: 4402  pushb 2           
0CF1: 510E  eval 14           ; the operation 14
0CF2: 4410  pushb 16          
0CF3: 4507  pushReg 7         ; the register 7
0CF4: 4E12  sysCall 18        ; olol_getItemPara(?, 16) [the id 18]
0CF5: 4C02  addSP 2           
0CF6: 4200  pushRetOrPos 0    
0CF7: 4408  pushb 8           
0CF8: 510E  eval 14           ; the operation 14
0CF9: 5100  eval 0            ; the operation 0
0CFA: 440E  pushb 14          
0CFB: 4507  pushReg 7         ; the register 7
0CFC: 4E12  sysCall 18        ; olol_getItemPara(?, 14) [the id 18]
0CFD: 4C02  addSP 2           
0CFE: 4200  pushRetOrPos 0    
0CFF: 5100  eval 0            ; the operation 0
0D00: 2F00  ifNotJmp.w L0D38  ; the jump to L0D38 if the value is false
0D01: 8D38  .word 36152
0D02: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
0D03: 440E  pushb 14          
0D04: 4507  pushReg 7         ; the register 7
0D05: 4E12  sysCall 18        ; olol_getItemPara(?, 14) [the id 18]
0D06: 4C02  addSP 2           
0D07: 4200  pushRetOrPos 0    
0D08: 4401  pushb 1           
0D09: 510C  eval 12           ; the operation 12
0D0A: 4EBD  sysCall -67       ; olol_getItemPrice(?) [the id 189]
0D0B: 4C01  addSP 1           
0D0C: 4200  pushRetOrPos 0    
0D0D: 4A02  popBPNeg 2        ; the frame
0D0E: 4602  pushBPNeg 2       ; the frame
0D0F: 4429  pushb 41          
0D10: 4E7A  sysCall 122       ; olol_playDialogueTalkText(41 LORE05a-4) [the id 122]
0D11: 4C02  addSP 2           
0D12: 4456  pushb 86          
0D13: 4602  pushBPNeg 2       ; the frame
0D14: 4EBC  sysCall -68       ; olol_queueSpeech(?, 86) [the id 188]
0D15: 4C02  addSP 2           
0D16: 44FF  pushb -1          
0D17: 445D  pushb 93          
0D18: 445C  pushb 92          
0D19: 4402  pushb 2           
0D1A: 4E45  sysCall 69        ; olol_setupDialogueButtons(2, 92, 93, -1) [the id 69]
0D1B: 4C04  addSP 4           
0D1C: 4201  pushRetOrPos 1    
0D1D: 8101  jmp L0101         ; the jump
0D1E: 4507  pushReg 7         ; the register 7
0D1F: 4401  pushb 1           
0D20: 5102  eval 2            ; the operation 2
0D21: 2F00  ifNotJmp.w L0D28  ; the jump to L0D28 if the value is false
0D22: 8D28  .word 36136
0D23: 4602  pushBPNeg 2       ; the frame
0D24: 4400  pushb 0           
0D25: 4201  pushRetOrPos 1    
0D26: 806E  jmp L006E         ; the jump
0D27: 4C02  addSP 2           
L0D28:
0D28: 4405  pushb 5           
0D29: 4405  pushb 5           
0D2A: 4401  pushb 1           
0D2B: 4400  pushb 0           
0D2C: 4E1A  sysCall 26        ; olol_playAnimationPart(0, 1, 5, 5) [the id 26]
0D2D: 4C04  addSP 4           
0D2E: 4400  pushb 0           
0D2F: 4400  pushb 0           
0D30: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0D31: 4C02  addSP 2           
0D32: 4400  pushb 0           
0D33: 4400  pushb 0           
0D34: 4E24  sysCall 36        ; olol_startBackgroundAnimation(0, 0) [the id 36]
0D35: 4C02  addSP 2           
0D36: 4C02  addSP 2           
0D37: 4801  popRetOrPos 1     
L0D38:
0D38: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
0D39: 440E  pushb 14          
0D3A: 4507  pushReg 7         ; the register 7
0D3B: 4E12  sysCall 18        ; olol_getItemPara(?, 14) [the id 18]
0D3C: 4C02  addSP 2           
0D3D: 4200  pushRetOrPos 0    
0D3E: 4410  pushb 16          
0D3F: 4507  pushReg 7         ; the register 7
0D40: 4E12  sysCall 18        ; olol_getItemPara(?, 16) [the id 18]
0D41: 4C02  addSP 2           
0D42: 4200  pushRetOrPos 0    
0D43: 4404  pushb 4           
0D44: 510E  eval 14           ; the operation 14
0D45: 5000  negate 0          
0D46: 5100  eval 0            ; the operation 0
0D47: 2F00  ifNotJmp.w L0D6F  ; the jump to L0D6F if the value is false
0D48: 8D6F  .word 36207
0D49: 440E  pushb 14          
0D4A: 4507  pushReg 7         ; the register 7
0D4B: 4E12  sysCall 18        ; olol_getItemPara(?, 14) [the id 18]
0D4C: 4C02  addSP 2           
0D4D: 4200  pushRetOrPos 0    
0D4E: 4401  pushb 1           
0D4F: 510C  eval 12           ; the operation 12
0D50: 4EBD  sysCall -67       ; olol_getItemPrice(?) [the id 189]
0D51: 4C01  addSP 1           
0D52: 4200  pushRetOrPos 0    
0D53: 4A02  popBPNeg 2        ; the frame
0D54: 4602  pushBPNeg 2       ; the frame
0D55: 442A  pushb 42          
0D56: 4E7A  sysCall 122       ; olol_playDialogueTalkText(42 LORE05a-5) [the id 122]
0D57: 4C02  addSP 2           
0D58: 4456  pushb 86          
0D59: 4602  pushBPNeg 2       ; the frame
0D5A: 4EBC  sysCall -68       ; olol_queueSpeech(?, 86) [the id 188]
0D5B: 4C02  addSP 2           
0D5C: 44FF  pushb -1          
0D5D: 445D  pushb 93          
0D5E: 445C  pushb 92          
0D5F: 4402  pushb 2           
0D60: 4E45  sysCall 69        ; olol_setupDialogueButtons(2, 92, 93, -1) [the id 69]
0D61: 4C04  addSP 4           
0D62: 4201  pushRetOrPos 1    
0D63: 8101  jmp L0101         ; the jump
0D64: 4507  pushReg 7         ; the register 7
0D65: 4401  pushb 1           
0D66: 5102  eval 2            ; the operation 2
0D67: 2F00  ifNotJmp.w L0D6E  ; the jump to L0D6E if the value is false
0D68: 8D6E  .word 36206
0D69: 4602  pushBPNeg 2       ; the frame
0D6A: 4400  pushb 0           
0D6B: 4201  pushRetOrPos 1    
0D6C: 806E  jmp L006E         ; the jump
0D6D: 4C02  addSP 2           
L0D6E:
0D6E: 8D7C  jmp L0D7C         ; the jump
L0D6F:
0D6F: 4400  pushb 0           
0D70: 2300  push.w 146        
0D71: 0092  .word 146
0D72: 4E7A  sysCall 122       ; olol_playDialogueTalkText(146) [the id 122]
0D73: 4C02  addSP 2           
0D74: 44FF  pushb -1          
0D75: 44FF  pushb -1          
0D76: 445A  pushb 90          
0D77: 4401  pushb 1           
0D78: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
0D79: 4C04  addSP 4           
0D7A: 4201  pushRetOrPos 1    
0D7B: 8101  jmp L0101         ; the jump
L0D7C:
0D7C: 4405  pushb 5           
0D7D: 4405  pushb 5           
0D7E: 4401  pushb 1           
0D7F: 4400  pushb 0           
0D80: 4E1A  sysCall 26        ; olol_playAnimationPart(0, 1, 5, 5) [the id 26]
0D81: 4C04  addSP 4           
0D82: 4400  pushb 0           
0D83: 4400  pushb 0           
0D84: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0D85: 4C02  addSP 2           
0D86: 4400  pushb 0           
0D87: 4400  pushb 0           
0D88: 4E24  sysCall 36        ; olol_startBackgroundAnimation(0, 0) [the id 36]
0D89: 4C02  addSP 2           
0D8A: 4C02  addSP 2           
0D8B: 4801  popRetOrPos 1     
L0D8C:
0D8C: 4432  pushb 50          
0D8D: 2300  push.w 192        
0D8E: 00C0  .word 192
0D8F: 4421  pushb 33          
0D90: 2300  push.w 158        
0D91: 009E  .word 158
0D92: 4E21  sysCall 33        ; olol_checkRectForMousePointer(158, 33, 192, 50) [the id 33]
0D93: 4C04  addSP 4           
0D94: 4200  pushRetOrPos 0    
0D95: 4401  pushb 1           
0D96: 5102  eval 2            ; the operation 2
0D97: 4446  pushb 70          
0D98: 2300  push.w 181        
0D99: 00B5  .word 181
0D9A: 4426  pushb 38          
0D9B: 2300  push.w 143        
0D9C: 008F  .word 143
0D9D: 4E21  sysCall 33        ; olol_checkRectForMousePointer(143, 38, 181, 70) [the id 33]
0D9E: 4C04  addSP 4           
0D9F: 4200  pushRetOrPos 0    
0DA0: 4401  pushb 1           
0DA1: 5102  eval 2            ; the operation 2
0DA2: 5101  eval 1            ; the operation 1
0DA3: 445B  pushb 91          
0DA4: 2300  push.w 165        
0DA5: 00A5  .word 165
0DA6: 442A  pushb 42          
0DA7: 2300  push.w 134        
0DA8: 0086  .word 134
0DA9: 4E21  sysCall 33        ; olol_checkRectForMousePointer(134, 42, 165, 91) [the id 33]
0DAA: 4C04  addSP 4           
0DAB: 4200  pushRetOrPos 0    
0DAC: 4401  pushb 1           
0DAD: 5102  eval 2            ; the operation 2
0DAE: 5101  eval 1            ; the operation 1
0DAF: 4454  pushb 84          
0DB0: 2300  push.w 133        
0DB1: 0085  .word 133
0DB2: 4433  pushb 51          
0DB3: 2300  push.w 128        
0DB4: 0080  .word 128
0DB5: 4E21  sysCall 33        ; olol_checkRectForMousePointer(128, 51, 133, 84) [the id 33]
0DB6: 4C04  addSP 4           
0DB7: 4200  pushRetOrPos 0    
0DB8: 4401  pushb 1           
0DB9: 5102  eval 2            ; the operation 2
0DBA: 5101  eval 1            ; the operation 1
0DBB: 2F00  ifNotJmp.w L0DC8  ; the jump to L0DC8 if the value is false
0DBC: 8DC8  .word 36296
0DBD: 4400  pushb 0           
0DBE: 4400  pushb 0           
0DBF: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0DC0: 4C02  addSP 2           
0DC1: 4425  pushb 37          
0DC2: 4401  pushb 1           
0DC3: 4201  pushRetOrPos 1    
0DC4: 80E2  jmp L00E2         ; the jump
0DC5: 4C02  addSP 2           
0DC6: 4401  pushb 1           
0DC7: 4A01  popBPNeg 1        ; the frame
L0DC8:
0DC8: 441E  pushb 30          
0DC9: 2300  push.w 229        
0DCA: 00E5  .word 229
0DCB: 4414  pushb 20          
0DCC: 2300  push.w 217        
0DCD: 00D9  .word 217
0DCE: 4E21  sysCall 33        ; olol_checkRectForMousePointer(217, 20, 229, 30) [the id 33]
0DCF: 4C04  addSP 4           
0DD0: 4200  pushRetOrPos 0    
0DD1: 4401  pushb 1           
0DD2: 5102  eval 2            ; the operation 2
0DD3: 4440  pushb 64          
0DD4: 2300  push.w 213        
0DD5: 00D5  .word 213
0DD6: 4424  pushb 36          
0DD7: 2300  push.w 182        
0DD8: 00B6  .word 182
0DD9: 4E21  sysCall 33        ; olol_checkRectForMousePointer(182, 36, 213, 64) [the id 33]
0DDA: 4C04  addSP 4           
0DDB: 4200  pushRetOrPos 0    
0DDC: 4401  pushb 1           
0DDD: 5102  eval 2            ; the operation 2
0DDE: 5101  eval 1            ; the operation 1
0DDF: 4454  pushb 84          
0DE0: 2300  push.w 176        
0DE1: 00B0  .word 176
0DE2: 4447  pushb 71          
0DE3: 2300  push.w 166        
0DE4: 00A6  .word 166
0DE5: 4E21  sysCall 33        ; olol_checkRectForMousePointer(166, 71, 176, 84) [the id 33]
0DE6: 4C04  addSP 4           
0DE7: 4200  pushRetOrPos 0    
0DE8: 4401  pushb 1           
0DE9: 5102  eval 2            ; the operation 2
0DEA: 5101  eval 1            ; the operation 1
0DEB: 2F00  ifNotJmp.w L0DF8  ; the jump to L0DF8 if the value is false
0DEC: 8DF8  .word 36344
0DED: 4400  pushb 0           
0DEE: 4400  pushb 0           
0DEF: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0DF0: 4C02  addSP 2           
0DF1: 4459  pushb 89          
0DF2: 4401  pushb 1           
0DF3: 4201  pushRetOrPos 1    
0DF4: 80E2  jmp L00E2         ; the jump
0DF5: 4C02  addSP 2           
0DF6: 4401  pushb 1           
0DF7: 4A01  popBPNeg 1        ; the frame
L0DF8:
0DF8: 4440  pushb 64          
0DF9: 2300  push.w 260        
0DFA: 0104  .word 260
0DFB: 4405  pushb 5           
0DFC: 2300  push.w 247        
0DFD: 00F7  .word 247
0DFE: 4E21  sysCall 33        ; olol_checkRectForMousePointer(247, 5, 260, 64) [the id 33]
0DFF: 4C04  addSP 4           
0E00: 4200  pushRetOrPos 0    
0E01: 4401  pushb 1           
0E02: 5102  eval 2            ; the operation 2
0E03: 2F00  ifNotJmp.w L0E12  ; the jump to L0E12 if the value is false
0E04: 8E12  .word 36370
0E05: 4456  pushb 86          
0E06: 4412  pushb 18          
0E07: 447D  pushb 125         
0E08: 4451  pushb 81          
0E09: 4427  pushb 39          
0E0A: 44FF  pushb -1          
0E0B: 4201  pushRetOrPos 1    
0E0C: 8337  jmp L0337         ; the jump
0E0D: 4C06  addSP 6           
0E0E: 4201  pushRetOrPos 1    
0E0F: 800D  jmp L000D         ; the jump
0E10: 4401  pushb 1           
0E11: 4A01  popBPNeg 1        ; the frame
L0E12:
0E12: 4433  pushb 51          
0E13: 2300  push.w 274        
0E14: 0112  .word 274
0E15: 4405  pushb 5           
0E16: 2300  push.w 260        
0E17: 0104  .word 260
0E18: 4E21  sysCall 33        ; olol_checkRectForMousePointer(260, 5, 274, 51) [the id 33]
0E19: 4C04  addSP 4           
0E1A: 4200  pushRetOrPos 0    
0E1B: 4401  pushb 1           
0E1C: 5102  eval 2            ; the operation 2
0E1D: 2F00  ifNotJmp.w L0E2C  ; the jump to L0E2C if the value is false
0E1E: 8E2C  .word 36396
0E1F: 4456  pushb 86          
0E20: 4413  pushb 19          
0E21: 4428  pushb 40          
0E22: 445A  pushb 90          
0E23: 4422  pushb 34          
0E24: 44FF  pushb -1          
0E25: 4201  pushRetOrPos 1    
0E26: 8337  jmp L0337         ; the jump
0E27: 4C06  addSP 6           
0E28: 4201  pushRetOrPos 1    
0E29: 800D  jmp L000D         ; the jump
0E2A: 4401  pushb 1           
0E2B: 4A01  popBPNeg 1        ; the frame
L0E2C:
0E2C: 4433  pushb 51          
0E2D: 2300  push.w 284        
0E2E: 011C  .word 284
0E2F: 4405  pushb 5           
0E30: 2300  push.w 274        
0E31: 0112  .word 274
0E32: 4E21  sysCall 33        ; olol_checkRectForMousePointer(274, 5, 284, 51) [the id 33]
0E33: 4C04  addSP 4           
0E34: 4200  pushRetOrPos 0    
0E35: 4401  pushb 1           
0E36: 5102  eval 2            ; the operation 2
0E37: 2F00  ifNotJmp.w L0E46  ; the jump to L0E46 if the value is false
0E38: 8E46  .word 36422
0E39: 4456  pushb 86          
0E3A: 4414  pushb 20          
0E3B: 443C  pushb 60          
0E3C: 445D  pushb 93          
0E3D: 4424  pushb 36          
0E3E: 44FF  pushb -1          
0E3F: 4201  pushRetOrPos 1    
0E40: 8337  jmp L0337         ; the jump
0E41: 4C06  addSP 6           
0E42: 4201  pushRetOrPos 1    
0E43: 800D  jmp L000D         ; the jump
0E44: 4401  pushb 1           
0E45: 4A01  popBPNeg 1        ; the frame
L0E46:
0E46: 4447  pushb 71          
0E47: 2300  push.w 281        
0E48: 0119  .word 281
0E49: 4440  pushb 64          
0E4A: 2300  push.w 258        
0E4B: 0102  .word 258
0E4C: 4E21  sysCall 33        ; olol_checkRectForMousePointer(258, 64, 281, 71) [the id 33]
0E4D: 4C04  addSP 4           
0E4E: 4200  pushRetOrPos 0    
0E4F: 4401  pushb 1           
0E50: 5102  eval 2            ; the operation 2
0E51: 2F00  ifNotJmp.w L0E60  ; the jump to L0E60 if the value is false
0E52: 8E60  .word 36448
0E53: 4456  pushb 86          
0E54: 4415  pushb 21          
0E55: 440A  pushb 10          
0E56: 442C  pushb 44          
0E57: 4423  pushb 35          
0E58: 44FF  pushb -1          
0E59: 4201  pushRetOrPos 1    
0E5A: 8337  jmp L0337         ; the jump
0E5B: 4C06  addSP 6           
0E5C: 4201  pushRetOrPos 1    
0E5D: 800D  jmp L000D         ; the jump
0E5E: 4401  pushb 1           
0E5F: 4A01  popBPNeg 1        ; the frame
L0E60:
0E60: 4476  pushb 118         
0E61: 2300  push.w 253        
0E62: 00FD  .word 253
0E63: 443F  pushb 63          
0E64: 2300  push.w 191        
0E65: 00BF  .word 191
0E66: 4E21  sysCall 33        ; olol_checkRectForMousePointer(191, 63, 253, 118) [the id 33]
0E67: 4C04  addSP 4           
0E68: 4200  pushRetOrPos 0    
0E69: 4401  pushb 1           
0E6A: 5102  eval 2            ; the operation 2
0E6B: 2F00  ifNotJmp.w L0E78  ; the jump to L0E78 if the value is false
0E6C: 8E78  .word 36472
0E6D: 4400  pushb 0           
0E6E: 4400  pushb 0           
0E6F: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0E70: 4C02  addSP 2           
0E71: 4455  pushb 85          
0E72: 4401  pushb 1           
0E73: 4201  pushRetOrPos 1    
0E74: 80E2  jmp L00E2         ; the jump
0E75: 4C02  addSP 2           
0E76: 4401  pushb 1           
0E77: 4A01  popBPNeg 1        ; the frame
L0E78:
0E78: 4601  pushBPNeg 1       ; the frame
0E79: 5000  negate 0          
0E7A: 2F00  ifNotJmp.w L0E85  ; the jump to L0E85 if the value is false
0E7B: 8E85  .word 36485
0E7C: 4400  pushb 0           
0E7D: 4400  pushb 0           
0E7E: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0E7F: 4C02  addSP 2           
0E80: 4426  pushb 38          
0E81: 4401  pushb 1           
0E82: 4201  pushRetOrPos 1    
0E83: 80E2  jmp L00E2         ; the jump
0E84: 4C02  addSP 2           
L0E85:
0E85: 4405  pushb 5           
0E86: 4405  pushb 5           
0E87: 4401  pushb 1           
0E88: 4400  pushb 0           
0E89: 4E1A  sysCall 26        ; olol_playAnimationPart(0, 1, 5, 5) [the id 26]
0E8A: 4C04  addSP 4           
0E8B: 4400  pushb 0           
0E8C: 4400  pushb 0           
0E8D: 4E24  sysCall 36        ; olol_startBackgroundAnimation(0, 0) [the id 36]
0E8E: 4C02  addSP 2           
0E8F: 4400  pushb 0           
0E90: 4400  pushb 0           
0E91: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0E92: 4C02  addSP 2           
0E93: 4C02  addSP 2           
0E94: 4801  popRetOrPos 1     
0E95: 0041  .word 65            ; the mask of the trigger of the function 464
=== the function 464: the descriptor 0x0041 at the word 3733, the code at 3734
L0E96:
0E96: 4400  pushb 0           
0E97: 4400  pushb 0           
0E98: 440A  pushb 10          
0E99: 4E30  sysCall 48        ; olol_setGlobalVar(10, 0, 0) [the id 48]
0E9A: 4C03  addSP 3           
0E9B: 4429  pushb 41          
0E9C: 4E08  sysCall 8         ; olol_testGameFlag(41) [the id 8]
0E9D: 4C01  addSP 1           
0E9E: 4200  pushRetOrPos 0    
0E9F: 4401  pushb 1           
0EA0: 5102  eval 2            ; the operation 2
0EA1: 44FF  pushb -1          
0EA2: 4E7B  sysCall 123       ; olol_checkMonsterTypeHostility(-1) [the id 123]
0EA3: 4C01  addSP 1           
0EA4: 4200  pushRetOrPos 0    
0EA5: 5101  eval 1            ; the operation 1
0EA6: 2F00  ifNotJmp.w L0EB4  ; the jump to L0EB4 if the value is false
0EA7: 8EB4  .word 36532
0EA8: 2300  push.w 463        
0EA9: 01CF  .word 463
0EAA: 4400  pushb 0           
0EAB: 4400  pushb 0           
0EAC: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 463) [the id 48]
0EAD: 4C03  addSP 3           
0EAE: 4450  pushb 80          
0EAF: 4400  pushb 0           
0EB0: 4400  pushb 0           
0EB1: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 80) [the id 94]
0EB2: 4C03  addSP 3           
0EB3: 4801  popRetOrPos 1     
L0EB4:
0EB4: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
0EB5: 4200  pushRetOrPos 0    
0EB6: 4401  pushb 1           
0EB7: 5103  eval 3            ; the operation 3
0EB8: 2F00  ifNotJmp.w L0ECB  ; the jump to L0ECB if the value is false
0EB9: 8ECB  .word 36555
0EBA: 2300  push.w 463        
0EBB: 01CF  .word 463
0EBC: 4401  pushb 1           
0EBD: 4400  pushb 0           
0EBE: 4E30  sysCall 48        ; olol_setGlobalVar(0, 1, 463) [the id 48]
0EBF: 4C03  addSP 3           
0EC0: 4413  pushb 19          
0EC1: 2300  push.w 16447      
0EC2: 403F  .word 16447
0EC3: 4402  pushb 2           
0EC4: 4401  pushb 1           
0EC5: 440F  pushb 15          
0EC6: 510D  eval 13           ; the operation 13
0EC7: 510F  eval 15           ; the operation 15
0EC8: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
0EC9: 4C03  addSP 3           
0ECA: 4801  popRetOrPos 1     
L0ECB:
0ECB: 4500  pushReg 0         ; the register 0
0ECC: 4440  pushb 64          
0ECD: 5102  eval 2            ; the operation 2
0ECE: 2F00  ifNotJmp.w L0ED6  ; the jump to L0ED6 if the value is false
0ECF: 8ED6  .word 36566
0ED0: 2300  push.w 464        
0ED1: 01D0  .word 464
0ED2: 4400  pushb 0           
0ED3: 4400  pushb 0           
0ED4: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 464) [the id 48]
0ED5: 4C03  addSP 3           
L0ED6:
0ED6: 4E8A  sysCall -118      ; olol_savePage5() [the id 138]
0ED7: 441C  pushb 28          
0ED8: 4400  pushb 0           
0ED9: 4E4E  sysCall 78        ; olol_loadTimScript(0, 28 "b'DRNATHAN'") [the id 78]
0EDA: 4C02  addSP 2           
0EDB: 4468  pushb 104         
0EDC: 4E57  sysCall 87        ; olol_playSoundEffect(104) [the id 87]
0EDD: 4C01  addSP 1           
0EDE: 4401  pushb 1           
0EDF: 4400  pushb 0           
0EE0: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0EE1: 4C02  addSP 2           
0EE2: 4400  pushb 0           
0EE3: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0EE4: 4C01  addSP 1           
0EE5: 4E39  sysCall 57        ; olol_fadeClearSceneWindow() [the id 57]
0EE6: 2300  push.w 253        
0EE7: 00FD  .word 253
0EE8: 4E64  sysCall 100       ; olol_playMusicTrack(253) [the id 100]
0EE9: 4C01  addSP 1           
0EEA: 4402  pushb 2           
0EEB: 441D  pushb 29          
0EEC: 4E29  sysCall 41        ; olol_loadBitmap(29 "b'Nathnial.CPS'", 2) [the id 41]
0EED: 4C02  addSP 2           
0EEE: 4400  pushb 0           
0EEF: 4402  pushb 2           
0EF0: 4478  pushb 120         
0EF1: 2300  push.w 176        
0EF2: 00B0  .word 176
0EF3: 4400  pushb 0           
0EF4: 4470  pushb 112         
0EF5: 4400  pushb 0           
0EF6: 4400  pushb 0           
0EF7: 4E37  sysCall 55        ; olol_copyRegion(0, 0, 112, 0, 176, 120, 2, 0) [the id 55]
0EF8: 4C08  addSP 8           
0EF9: 4401  pushb 1           
0EFA: 4400  pushb 0           
0EFB: 4E62  sysCall 98        ; olol_drawExitButton(0, 1) [the id 98]
0EFC: 4C02  addSP 2           
0EFD: 4201  pushRetOrPos 1    
0EFE: 811E  jmp L011E         ; the jump
0EFF: 4E3A  sysCall 58        ; olol_fadeSequencePalette() [the id 58]
0F00: 4401  pushb 1           
0F01: 4E51  sysCall 81        ; olol_initSceneWindowDialogue(1) [the id 81]
0F02: 4C01  addSP 1           
0F03: 440D  pushb 13          
0F04: 4E08  sysCall 8         ; olol_testGameFlag(13) [the id 8]
0F05: 4C01  addSP 1           
0F06: 4200  pushRetOrPos 0    
0F07: 4400  pushb 0           
0F08: 5102  eval 2            ; the operation 2
0F09: 2F00  ifNotJmp.w L0F1B  ; the jump to L0F1B if the value is false
0F0A: 8F1B  .word 36635
0F0B: 4401  pushb 1           
0F0C: 440D  pushb 13          
0F0D: 4E07  sysCall 7         ; olol_setGameFlag(13, 1) [the id 7]
0F0E: 4C02  addSP 2           
0F0F: 441E  pushb 30          
0F10: 4400  pushb 0           
0F11: 4E4E  sysCall 78        ; olol_loadTimScript(0, 30 "b'NATE1'") [the id 78]
0F12: 4C02  addSP 2           
0F13: 4401  pushb 1           
0F14: 4400  pushb 0           
0F15: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0F16: 4C02  addSP 2           
0F17: 4400  pushb 0           
0F18: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0F19: 4C01  addSP 1           
0F1A: 8F26  jmp L0F26         ; the jump
L0F1B:
0F1B: 441F  pushb 31          
0F1C: 4400  pushb 0           
0F1D: 4E4E  sysCall 78        ; olol_loadTimScript(0, 31 "b'NATE2'") [the id 78]
0F1E: 4C02  addSP 2           
0F1F: 4401  pushb 1           
0F20: 4400  pushb 0           
0F21: 4E4F  sysCall 79        ; olol_runTimScript(0, 1) [the id 79]
0F22: 4C02  addSP 2           
0F23: 4400  pushb 0           
0F24: 4E50  sysCall 80        ; olol_releaseTimScript(0) [the id 80]
0F25: 4C01  addSP 1           
L0F26:
0F26: 4400  pushb 0           
0F27: 44FF  pushb -1          
0F28: 4400  pushb 0           
0F29: 2300  push.w 175        
0F2A: 00AF  .word 175
0F2B: 4401  pushb 1           
0F2C: 4400  pushb 0           
0F2D: 4405  pushb 5           
0F2E: 4401  pushb 1           
0F2F: 4400  pushb 0           
0F30: 4400  pushb 0           
0F31: 4E23  sysCall 35        ; olol_setupBackgroundAnimationPart(0, 0, 1, 5, 0, 1, 175, 0, -1, 0) [the id 35]
0F32: 4C0A  addSP 10          
0F33: 4400  pushb 0           
0F34: 44FF  pushb -1          
0F35: 4401  pushb 1           
0F36: 4464  pushb 100         
0F37: 4400  pushb 0           
0F38: 4400  pushb 0           
0F39: 4410  pushb 16          
0F3A: 4406  pushb 6           
0F3B: 4401  pushb 1           
0F3C: 4400  pushb 0           
0F3D: 4E23  sysCall 35        ; olol_setupBackgroundAnimationPart(0, 1, 6, 16, 0, 0, 100, 1, -1, 0) [the id 35]
0F3E: 4C0A  addSP 10          
0F3F: 4420  pushb 32          
0F40: 4401  pushb 1           
0F41: 4E4E  sysCall 78        ; olol_loadTimScript(1, 32 "b'NATE3'") [the id 78]
0F42: 4C02  addSP 2           
0F43: 440F  pushb 15          
0F44: 4E08  sysCall 8         ; olol_testGameFlag(15) [the id 8]
0F45: 4C01  addSP 1           
0F46: 4200  pushRetOrPos 0    
0F47: 4419  pushb 25          
0F48: 4E08  sysCall 8         ; olol_testGameFlag(25) [the id 8]
0F49: 4C01  addSP 1           
0F4A: 4200  pushRetOrPos 0    
0F4B: 4400  pushb 0           
0F4C: 5102  eval 2            ; the operation 2
0F4D: 5100  eval 0            ; the operation 0
0F4E: 2300  push.w 201        
0F4F: 00C9  .word 201
0F50: 4E08  sysCall 8         ; olol_testGameFlag(201) [the id 8]
0F51: 4C01  addSP 1           
0F52: 4200  pushRetOrPos 0    
0F53: 4400  pushb 0           
0F54: 5102  eval 2            ; the operation 2
0F55: 5100  eval 0            ; the operation 0
0F56: 2300  push.w 202        
0F57: 00CA  .word 202
0F58: 4E08  sysCall 8         ; olol_testGameFlag(202) [the id 8]
0F59: 4C01  addSP 1           
0F5A: 4200  pushRetOrPos 0    
0F5B: 4400  pushb 0           
0F5C: 5102  eval 2            ; the operation 2
0F5D: 5100  eval 0            ; the operation 0
0F5E: 2F00  ifNotJmp.w L0F7F  ; the jump to L0F7F if the value is false
0F5F: 8F7F  .word 36735
0F60: 2300  push.w 130        
0F61: 0082  .word 130
0F62: 4401  pushb 1           
0F63: 4400  pushb 0           
0F64: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 1, 130) [the id 94]
0F65: 4C03  addSP 3           
0F66: 44FF  pushb -1          
0F67: 44FF  pushb -1          
0F68: 445B  pushb 91          
0F69: 4401  pushb 1           
0F6A: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 91, -1, -1) [the id 69]
0F6B: 4C04  addSP 4           
0F6C: 4201  pushRetOrPos 1    
0F6D: 8110  jmp L0110         ; the jump
0F6E: 2300  push.w 132        
0F6F: 0084  .word 132
0F70: 4E7A  sysCall 122       ; olol_playDialogueTalkText(132) [the id 122]
0F71: 4C01  addSP 1           
0F72: 44FF  pushb -1          
0F73: 44FF  pushb -1          
0F74: 445B  pushb 91          
0F75: 4401  pushb 1           
0F76: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 91, -1, -1) [the id 69]
0F77: 4C04  addSP 4           
0F78: 4201  pushRetOrPos 1    
0F79: 8101  jmp L0101         ; the jump
0F7A: 4401  pushb 1           
0F7B: 2300  push.w 202        
0F7C: 00CA  .word 202
0F7D: 4E07  sysCall 7         ; olol_setGameFlag(202, 1) [the id 7]
0F7E: 4C02  addSP 2           
L0F7F:
0F7F: 4400  pushb 0           
0F80: 4400  pushb 0           
0F81: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0F82: 4C02  addSP 2           
0F83: 4801  popRetOrPos 1     
0F84: 0040  .word 64            ; the mask of the trigger of the function 465
=== the function 465: the descriptor 0x0040 at the word 3972, the code at 3973
L0F85:
0F85: 4401  pushb 1           
0F86: 4400  pushb 0           
0F87: 4E62  sysCall 98        ; olol_drawExitButton(0, 1) [the id 98]
0F88: 4C02  addSP 2           
0F89: 447A  pushb 122         
0F8A: 2300  push.w 291        
0F8B: 0123  .word 291
0F8C: 4468  pushb 104         
0F8D: 2300  push.w 250        
0F8E: 00FA  .word 250
0F8F: 4E21  sysCall 33        ; olol_checkRectForMousePointer(250, 104, 291, 122) [the id 33]
0F90: 4C04  addSP 4           
0F91: 4200  pushRetOrPos 0    
0F92: 4401  pushb 1           
0F93: 5102  eval 2            ; the operation 2
0F94: 2F00  ifNotJmp.w L0FB5  ; the jump to L0FB5 if the value is false
0F95: 8FB5  .word 36789
0F96: 441F  pushb 31          
0F97: 4E7A  sysCall 122       ; olol_playDialogueTalkText(31 LORE03a-3) [the id 122]
0F98: 4C01  addSP 1           
0F99: 44FF  pushb -1          
0F9A: 44FF  pushb -1          
0F9B: 445A  pushb 90          
0F9C: 4401  pushb 1           
0F9D: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
0F9E: 4C04  addSP 4           
0F9F: 4201  pushRetOrPos 1    
0FA0: 8101  jmp L0101         ; the jump
0FA1: 2300  push.w 250        
0FA2: 00FA  .word 250
0FA3: 4E63  sysCall 99        ; olol_loadSoundFile(250) [the id 99]
0FA4: 4C01  addSP 1           
0FA5: 4401  pushb 1           
0FA6: 4E50  sysCall 80        ; olol_releaseTimScript(1) [the id 80]
0FA7: 4C01  addSP 1           
0FA8: 2300  push.w 463        
0FA9: 01CF  .word 463
0FAA: 4401  pushb 1           
0FAB: 4400  pushb 0           
0FAC: 4E30  sysCall 48        ; olol_setGlobalVar(0, 1, 463) [the id 48]
0FAD: 4C03  addSP 3           
0FAE: 4E8B  sysCall -117      ; olol_restorePage5() [the id 139]
0FAF: 4401  pushb 1           
0FB0: 4E52  sysCall 82        ; olol_restoreAfterSceneWindowDialogue(1) [the id 82]
0FB1: 4C01  addSP 1           
0FB2: 4201  pushRetOrPos 1    
0FB3: 82BA  jmp L02BA         ; the jump
0FB4: 4801  popRetOrPos 1     
L0FB5:
0FB5: 4E53  sysCall 83        ; olol_getItemInHand() [the id 83]
0FB6: 4200  pushRetOrPos 0    
0FB7: 4907  popReg 7          
0FB8: 4507  pushReg 7         ; the register 7
0FB9: 4400  pushb 0           
0FBA: 5106  eval 6            ; the operation 6
0FBB: 2F00  ifNotJmp.w L0FD7  ; the jump to L0FD7 if the value is false
0FBC: 8FD7  .word 36823
0FBD: 4E22  sysCall 34        ; olol_clearDialogueField() [the id 34]
0FBE: 4400  pushb 0           
0FBF: 4400  pushb 0           
0FC0: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
0FC1: 4C02  addSP 2           
0FC2: 440A  pushb 10          
0FC3: 4507  pushReg 7         ; the register 7
0FC4: 4E12  sysCall 18        ; olol_getItemPara(?, 10) [the id 18]
0FC5: 4C02  addSP 2           
0FC6: 4200  pushRetOrPos 0    
0FC7: 4404  pushb 4           
0FC8: 5102  eval 2            ; the operation 2
0FC9: 2F00  ifNotJmp.w L0FD1  ; the jump to L0FD1 if the value is false
0FCA: 8FD1  .word 36817
0FCB: 441E  pushb 30          
0FCC: 4401  pushb 1           
0FCD: 4201  pushRetOrPos 1    
0FCE: 80E2  jmp L00E2         ; the jump
0FCF: 4C02  addSP 2           
0FD0: 8FD6  jmp L0FD6         ; the jump
L0FD1:
0FD1: 441D  pushb 29          
0FD2: 4401  pushb 1           
0FD3: 4201  pushRetOrPos 1    
0FD4: 80E2  jmp L00E2         ; the jump
0FD5: 4C02  addSP 2           
L0FD6:
0FD6: 4801  popRetOrPos 1     
L0FD7:
0FD7: 4457  pushb 87          
0FD8: 2300  push.w 129        
0FD9: 0081  .word 129
0FDA: 4449  pushb 73          
0FDB: 4475  pushb 117         
0FDC: 4E21  sysCall 33        ; olol_checkRectForMousePointer(117, 73, 129, 87) [the id 33]
0FDD: 4C04  addSP 4           
0FDE: 4200  pushRetOrPos 0    
0FDF: 4401  pushb 1           
0FE0: 5102  eval 2            ; the operation 2
0FE1: 4473  pushb 115         
0FE2: 2300  push.w 137        
0FE3: 0089  .word 137
0FE4: 4454  pushb 84          
0FE5: 446F  pushb 111         
0FE6: 4E21  sysCall 33        ; olol_checkRectForMousePointer(111, 84, 137, 115) [the id 33]
0FE7: 4C04  addSP 4           
0FE8: 4200  pushRetOrPos 0    
0FE9: 4401  pushb 1           
0FEA: 5102  eval 2            ; the operation 2
0FEB: 5101  eval 1            ; the operation 1
0FEC: 4471  pushb 113         
0FED: 2300  push.w 146        
0FEE: 0092  .word 146
0FEF: 4458  pushb 88          
0FF0: 2300  push.w 137        
0FF1: 0089  .word 137
0FF2: 4E21  sysCall 33        ; olol_checkRectForMousePointer(137, 88, 146, 113) [the id 33]
0FF3: 4C04  addSP 4           
0FF4: 4200  pushRetOrPos 0    
0FF5: 4401  pushb 1           
0FF6: 5102  eval 2            ; the operation 2
0FF7: 5101  eval 1            ; the operation 1
0FF8: 2F00  ifNotJmp.w L1020  ; the jump to L1020 if the value is false
0FF9: 9020  .word 36896
0FFA: 4402  pushb 2           
0FFB: 4E2D  sysCall 45        ; olol_getGlobalScriptVar(2) [the id 45]
0FFC: 4C01  addSP 1           
0FFD: 4200  pushRetOrPos 0    
0FFE: 4404  pushb 4           
0FFF: 5103  eval 3            ; the operation 3
1000: 2F00  ifNotJmp.w L101D  ; the jump to L101D if the value is false
1001: 901D  .word 36893
1002: 444E  pushb 78          
1003: 44FF  pushb -1          
1004: 4414  pushb 20          
1005: 2300  push.w 216        
1006: 00D8  .word 216
1007: 441A  pushb 26          
1008: 44FF  pushb -1          
1009: 4201  pushRetOrPos 1    
100A: 8337  jmp L0337         ; the jump
100B: 4C06  addSP 6           
100C: 4200  pushRetOrPos 0    
100D: 4400  pushb 0           
100E: 5103  eval 3            ; the operation 3
100F: 2F00  ifNotJmp.w L101C  ; the jump to L101C if the value is false
1010: 901C  .word 36892
1011: 4402  pushb 2           
1012: 4E2D  sysCall 45        ; olol_getGlobalScriptVar(2) [the id 45]
1013: 4C01  addSP 1           
1014: 4200  pushRetOrPos 0    
1015: 4401  pushb 1           
1016: 5108  eval 8            ; the operation 8
1017: 4402  pushb 2           
1018: 4E2E  sysCall 46        ; olol_setGlobalScriptVar(2, ?) [the id 46]
1019: 4C02  addSP 2           
101A: 4201  pushRetOrPos 1    
101B: 811E  jmp L011E         ; the jump
L101C:
101C: 9020  jmp L1020         ; the jump
L101D:
101D: 4201  pushRetOrPos 1    
101E: 839D  jmp L039D         ; the jump
101F: 4801  popRetOrPos 1     
L1020:
1020: 4459  pushb 89          
1021: 2300  push.w 236        
1022: 00EC  .word 236
1023: 4452  pushb 82          
1024: 2300  push.w 220        
1025: 00DC  .word 220
1026: 4E21  sysCall 33        ; olol_checkRectForMousePointer(220, 82, 236, 89) [the id 33]
1027: 4C04  addSP 4           
1028: 4200  pushRetOrPos 0    
1029: 4401  pushb 1           
102A: 5102  eval 2            ; the operation 2
102B: 4476  pushb 118         
102C: 2300  push.w 238        
102D: 00EE  .word 238
102E: 4459  pushb 89          
102F: 2300  push.w 210        
1030: 00D2  .word 210
1031: 4E21  sysCall 33        ; olol_checkRectForMousePointer(210, 89, 238, 118) [the id 33]
1032: 4C04  addSP 4           
1033: 4200  pushRetOrPos 0    
1034: 4401  pushb 1           
1035: 5102  eval 2            ; the operation 2
1036: 5101  eval 1            ; the operation 1
1037: 4463  pushb 99          
1038: 2300  push.w 245        
1039: 00F5  .word 245
103A: 4459  pushb 89          
103B: 2300  push.w 238        
103C: 00EE  .word 238
103D: 4E21  sysCall 33        ; olol_checkRectForMousePointer(238, 89, 245, 99) [the id 33]
103E: 4C04  addSP 4           
103F: 4200  pushRetOrPos 0    
1040: 4401  pushb 1           
1041: 5102  eval 2            ; the operation 2
1042: 5101  eval 1            ; the operation 1
1043: 2F00  ifNotJmp.w L106B  ; the jump to L106B if the value is false
1044: 906B  .word 36971
1045: 4401  pushb 1           
1046: 4E2D  sysCall 45        ; olol_getGlobalScriptVar(1) [the id 45]
1047: 4C01  addSP 1           
1048: 4200  pushRetOrPos 0    
1049: 4405  pushb 5           
104A: 5103  eval 3            ; the operation 3
104B: 2F00  ifNotJmp.w L1068  ; the jump to L1068 if the value is false
104C: 9068  .word 36968
104D: 444E  pushb 78          
104E: 44FF  pushb -1          
104F: 440A  pushb 10          
1050: 2300  push.w 218        
1051: 00DA  .word 218
1052: 4419  pushb 25          
1053: 44FF  pushb -1          
1054: 4201  pushRetOrPos 1    
1055: 8337  jmp L0337         ; the jump
1056: 4C06  addSP 6           
1057: 4200  pushRetOrPos 0    
1058: 4400  pushb 0           
1059: 5103  eval 3            ; the operation 3
105A: 2F00  ifNotJmp.w L1067  ; the jump to L1067 if the value is false
105B: 9067  .word 36967
105C: 4401  pushb 1           
105D: 4E2D  sysCall 45        ; olol_getGlobalScriptVar(1) [the id 45]
105E: 4C01  addSP 1           
105F: 4200  pushRetOrPos 0    
1060: 4401  pushb 1           
1061: 5108  eval 8            ; the operation 8
1062: 4401  pushb 1           
1063: 4E2E  sysCall 46        ; olol_setGlobalScriptVar(1, ?) [the id 46]
1064: 4C02  addSP 2           
1065: 4201  pushRetOrPos 1    
1066: 811E  jmp L011E         ; the jump
L1067:
1067: 906B  jmp L106B         ; the jump
L1068:
1068: 4201  pushRetOrPos 1    
1069: 839D  jmp L039D         ; the jump
106A: 4801  popRetOrPos 1     
L106B:
106B: 445B  pushb 91          
106C: 2300  push.w 207        
106D: 00CF  .word 207
106E: 4440  pushb 64          
106F: 2300  push.w 154        
1070: 009A  .word 154
1071: 4E21  sysCall 33        ; olol_checkRectForMousePointer(154, 64, 207, 91) [the id 33]
1072: 4C04  addSP 4           
1073: 4200  pushRetOrPos 0    
1074: 4401  pushb 1           
1075: 5102  eval 2            ; the operation 2
1076: 4441  pushb 65          
1077: 2300  push.w 192        
1078: 00C0  .word 192
1079: 4429  pushb 41          
107A: 2300  push.w 166        
107B: 00A6  .word 166
107C: 4E21  sysCall 33        ; olol_checkRectForMousePointer(166, 41, 192, 65) [the id 33]
107D: 4C04  addSP 4           
107E: 4200  pushRetOrPos 0    
107F: 4401  pushb 1           
1080: 5102  eval 2            ; the operation 2
1081: 5101  eval 1            ; the operation 1
1082: 4477  pushb 119         
1083: 2300  push.w 197        
1084: 00C5  .word 197
1085: 445A  pushb 90          
1086: 2300  push.w 162        
1087: 00A2  .word 162
1088: 4E21  sysCall 33        ; olol_checkRectForMousePointer(162, 90, 197, 119) [the id 33]
1089: 4C04  addSP 4           
108A: 4200  pushRetOrPos 0    
108B: 4401  pushb 1           
108C: 5102  eval 2            ; the operation 2
108D: 5101  eval 1            ; the operation 1
108E: 445B  pushb 91          
108F: 2300  push.w 154        
1090: 009A  .word 154
1091: 444F  pushb 79          
1092: 2300  push.w 146        
1093: 0092  .word 146
1094: 4E21  sysCall 33        ; olol_checkRectForMousePointer(146, 79, 154, 91) [the id 33]
1095: 4C04  addSP 4           
1096: 4200  pushRetOrPos 0    
1097: 4401  pushb 1           
1098: 5102  eval 2            ; the operation 2
1099: 5101  eval 1            ; the operation 1
109A: 2F00  ifNotJmp.w L10A6  ; the jump to L10A6 if the value is false
109B: 90A6  .word 37030
109C: 4400  pushb 0           
109D: 4400  pushb 0           
109E: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
109F: 4C02  addSP 2           
10A0: 441B  pushb 27          
10A1: 4401  pushb 1           
10A2: 4201  pushRetOrPos 1    
10A3: 80E2  jmp L00E2         ; the jump
10A4: 4C02  addSP 2           
10A5: 4801  popRetOrPos 1     
L10A6:
10A6: 4475  pushb 117         
10A7: 2300  push.w 287        
10A8: 011F  .word 287
10A9: 4449  pushb 73          
10AA: 2300  push.w 248        
10AB: 00F8  .word 248
10AC: 4E21  sysCall 33        ; olol_checkRectForMousePointer(248, 73, 287, 117) [the id 33]
10AD: 4C04  addSP 4           
10AE: 4200  pushRetOrPos 0    
10AF: 4401  pushb 1           
10B0: 5102  eval 2            ; the operation 2
10B1: 2F00  ifNotJmp.w L10EB  ; the jump to L10EB if the value is false
10B2: 90EB  .word 37099
10B3: 4400  pushb 0           
10B4: 4E2D  sysCall 45        ; olol_getGlobalScriptVar(0) [the id 45]
10B5: 4C01  addSP 1           
10B6: 4200  pushRetOrPos 0    
10B7: 4405  pushb 5           
10B8: 5103  eval 3            ; the operation 3
10B9: 2F00  ifNotJmp.w L10DB  ; the jump to L10DB if the value is false
10BA: 90DB  .word 37083
10BB: 444E  pushb 78          
10BC: 44FF  pushb -1          
10BD: 4405  pushb 5           
10BE: 2300  push.w 217        
10BF: 00D9  .word 217
10C0: 4418  pushb 24          
10C1: 44FF  pushb -1          
10C2: 4201  pushRetOrPos 1    
10C3: 8337  jmp L0337         ; the jump
10C4: 4C06  addSP 6           
10C5: 4200  pushRetOrPos 0    
10C6: 4400  pushb 0           
10C7: 5103  eval 3            ; the operation 3
10C8: 2F00  ifNotJmp.w L10DA  ; the jump to L10DA if the value is false
10C9: 90DA  .word 37082
10CA: 4400  pushb 0           
10CB: 4E2D  sysCall 45        ; olol_getGlobalScriptVar(0) [the id 45]
10CC: 4C01  addSP 1           
10CD: 4200  pushRetOrPos 0    
10CE: 4401  pushb 1           
10CF: 5108  eval 8            ; the operation 8
10D0: 4400  pushb 0           
10D1: 4E2E  sysCall 46        ; olol_setGlobalScriptVar(0, ?) [the id 46]
10D2: 4C02  addSP 2           
10D3: 4201  pushRetOrPos 1    
10D4: 811E  jmp L011E         ; the jump
10D5: 4400  pushb 0           
10D6: 4400  pushb 0           
10D7: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
10D8: 4C02  addSP 2           
10D9: 4801  popRetOrPos 1     
L10DA:
10DA: 90EB  jmp L10EB         ; the jump
L10DB:
10DB: 446D  pushb 109         
10DC: 2300  push.w 283        
10DD: 011B  .word 283
10DE: 4461  pushb 97          
10DF: 2300  push.w 257        
10E0: 0101  .word 257
10E1: 4E21  sysCall 33        ; olol_checkRectForMousePointer(257, 97, 283, 109) [the id 33]
10E2: 4C04  addSP 4           
10E3: 4200  pushRetOrPos 0    
10E4: 4401  pushb 1           
10E5: 5102  eval 2            ; the operation 2
10E6: 2F00  ifNotJmp.w L10EB  ; the jump to L10EB if the value is false
10E7: 90EB  .word 37099
10E8: 4201  pushRetOrPos 1    
10E9: 839D  jmp L039D         ; the jump
10EA: 4801  popRetOrPos 1     
L10EB:
10EB: 4465  pushb 101         
10EC: 2300  push.w 280        
10ED: 0118  .word 280
10EE: 442C  pushb 44          
10EF: 2300  push.w 240        
10F0: 00F0  .word 240
10F1: 4E21  sysCall 33        ; olol_checkRectForMousePointer(240, 44, 280, 101) [the id 33]
10F2: 4C04  addSP 4           
10F3: 4200  pushRetOrPos 0    
10F4: 4401  pushb 1           
10F5: 5102  eval 2            ; the operation 2
10F6: 4418  pushb 24          
10F7: 2300  push.w 140        
10F8: 008C  .word 140
10F9: 440E  pushb 14          
10FA: 4470  pushb 112         
10FB: 4E21  sysCall 33        ; olol_checkRectForMousePointer(112, 14, 140, 24) [the id 33]
10FC: 4C04  addSP 4           
10FD: 4200  pushRetOrPos 0    
10FE: 4401  pushb 1           
10FF: 5102  eval 2            ; the operation 2
1100: 5101  eval 1            ; the operation 1
1101: 4456  pushb 86          
1102: 2300  push.w 158        
1103: 009E  .word 158
1104: 4418  pushb 24          
1105: 4470  pushb 112         
1106: 4E21  sysCall 33        ; olol_checkRectForMousePointer(112, 24, 158, 86) [the id 33]
1107: 4C04  addSP 4           
1108: 4200  pushRetOrPos 0    
1109: 4401  pushb 1           
110A: 5102  eval 2            ; the operation 2
110B: 5101  eval 1            ; the operation 1
110C: 2F00  ifNotJmp.w L1118  ; the jump to L1118 if the value is false
110D: 9118  .word 37144
110E: 4400  pushb 0           
110F: 4400  pushb 0           
1110: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
1111: 4C02  addSP 2           
1112: 441C  pushb 28          
1113: 4401  pushb 1           
1114: 4201  pushRetOrPos 1    
1115: 80E2  jmp L00E2         ; the jump
1116: 4C02  addSP 2           
1117: 4801  popRetOrPos 1     
L1118:
1118: 4400  pushb 0           
1119: 4400  pushb 0           
111A: 4E62  sysCall 98        ; olol_drawExitButton(0, 0) [the id 98]
111B: 4C02  addSP 2           
111C: 4801  popRetOrPos 1     
111D: 0040  .word 64            ; the mask of the trigger of the function 429
=== the function 429: the descriptor 0x0040 at the word 4381, the code at 4382
L111E:
111E: 4427  pushb 39          
111F: 4E08  sysCall 8         ; olol_testGameFlag(39) [the id 8]
1120: 4C01  addSP 1           
1121: 4200  pushRetOrPos 0    
1122: 4400  pushb 0           
1123: 5102  eval 2            ; the operation 2
1124: 2F00  ifNotJmp.w L1143  ; the jump to L1143 if the value is false
1125: 9143  .word 37187
1126: 446C  pushb 108         
1127: 4E08  sysCall 8         ; olol_testGameFlag(108) [the id 8]
1128: 4C01  addSP 1           
1129: 4200  pushRetOrPos 0    
112A: 4400  pushb 0           
112B: 5102  eval 2            ; the operation 2
112C: 2F00  ifNotJmp.w L1136  ; the jump to L1136 if the value is false
112D: 9136  .word 37174
112E: 446D  pushb 109         
112F: 442D  pushb 45          
1130: 442C  pushb 44          
1131: 44FF  pushb -1          
1132: 4201  pushRetOrPos 1    
1133: 82E8  jmp L02E8         ; the jump
1134: 4C04  addSP 4           
1135: 9142  jmp L1142         ; the jump
L1136:
1136: 4401  pushb 1           
1137: 4E46  sysCall 70        ; olol_giveTakeMoney(1) [the id 70]
1138: 4C01  addSP 1           
1139: 442E  pushb 46          
113A: 4400  pushb 0           
113B: 4400  pushb 0           
113C: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 46) [the id 94]
113D: 4C03  addSP 3           
113E: 4400  pushb 0           
113F: 446C  pushb 108         
1140: 4E07  sysCall 7         ; olol_setGameFlag(108, 0) [the id 7]
1141: 4C02  addSP 2           
L1142:
1142: 9145  jmp L1145         ; the jump
L1143:
1143: 4201  pushRetOrPos 1    
1144: 82CC  jmp L02CC         ; the jump
L1145:
1145: 4801  popRetOrPos 1     
1146: 0040  .word 64            ; the mask of the trigger of the function 201
=== the function 201: the descriptor 0x0040 at the word 4422, the code at 4423
L1147:
1147: 445A  pushb 90          
1148: 4432  pushb 50          
1149: 4431  pushb 49          
114A: 4402  pushb 2           
114B: 4201  pushRetOrPos 1    
114C: 82E8  jmp L02E8         ; the jump
114D: 4C04  addSP 4           
114E: 4801  popRetOrPos 1     
114F: 0040  .word 64            ; the mask of the trigger of the function 264
=== the function 264: the descriptor 0x0040 at the word 4431, the code at 4432
L1150:
1150: 445B  pushb 91          
1151: 4434  pushb 52          
1152: 4433  pushb 51          
1153: 4401  pushb 1           
1154: 4201  pushRetOrPos 1    
1155: 82E8  jmp L02E8         ; the jump
1156: 4C04  addSP 4           
1157: 4801  popRetOrPos 1     
1158: 0040  .word 64            ; the mask of the trigger of the function 237
=== the function 237: the descriptor 0x0040 at the word 4440, the code at 4441
L1159:
1159: 445C  pushb 92          
115A: 4432  pushb 50          
115B: 4431  pushb 49          
115C: 4402  pushb 2           
115D: 4201  pushRetOrPos 1    
115E: 82E8  jmp L02E8         ; the jump
115F: 4C04  addSP 4           
1160: 4801  popRetOrPos 1     
1161: 0040  .word 64            ; the mask of the trigger of the function 334
=== the function 334: the descriptor 0x0040 at the word 4449, the code at 4450
L1162:
1162: 445D  pushb 93          
1163: 4434  pushb 52          
1164: 4433  pushb 51          
1165: 4403  pushb 3           
1166: 4201  pushRetOrPos 1    
1167: 82E8  jmp L02E8         ; the jump
1168: 4C04  addSP 4           
1169: 4801  popRetOrPos 1     
116A: 0040  .word 64            ; the mask of the trigger of the function 327
=== the function 327: the descriptor 0x0040 at the word 4458, the code at 4459
L116B:
116B: 445E  pushb 94          
116C: 4432  pushb 50          
116D: 4431  pushb 49          
116E: 4402  pushb 2           
116F: 4201  pushRetOrPos 1    
1170: 82E8  jmp L02E8         ; the jump
1171: 4C04  addSP 4           
1172: 4801  popRetOrPos 1     
1173: 0040  .word 64            ; the mask of the trigger of the function 390
=== the function 390: the descriptor 0x0040 at the word 4467, the code at 4468
L1174:
1174: 445F  pushb 95          
1175: 4434  pushb 52          
1176: 4433  pushb 51          
1177: 4401  pushb 1           
1178: 4201  pushRetOrPos 1    
1179: 82E8  jmp L02E8         ; the jump
117A: 4C04  addSP 4           
117B: 4801  popRetOrPos 1     
117C: 0040  .word 64            ; the mask of the trigger of the function 424
=== the function 424: the descriptor 0x0040 at the word 4476, the code at 4477
L117D:
117D: 4460  pushb 96          
117E: 4432  pushb 50          
117F: 4431  pushb 49          
1180: 4400  pushb 0           
1181: 4201  pushRetOrPos 1    
1182: 82E8  jmp L02E8         ; the jump
1183: 4C04  addSP 4           
1184: 4801  popRetOrPos 1     
1185: 0040  .word 64            ; the mask of the trigger of the function 555
=== the function 555: the descriptor 0x0040 at the word 4485, the code at 4486
L1186:
1186: 4461  pushb 97          
1187: 4434  pushb 52          
1188: 4433  pushb 51          
1189: 4401  pushb 1           
118A: 4201  pushRetOrPos 1    
118B: 82E8  jmp L02E8         ; the jump
118C: 4C04  addSP 4           
118D: 4801  popRetOrPos 1     
118E: 0040  .word 64            ; the mask of the trigger of the function 527
=== the function 527: the descriptor 0x0040 at the word 4494, the code at 4495
L118F:
118F: 4462  pushb 98          
1190: 4432  pushb 50          
1191: 4431  pushb 49          
1192: 4403  pushb 3           
1193: 4201  pushRetOrPos 1    
1194: 82E8  jmp L02E8         ; the jump
1195: 4C04  addSP 4           
1196: 4801  popRetOrPos 1     
1197: 0040  .word 64            ; the mask of the trigger of the function 238
=== the function 238: the descriptor 0x0040 at the word 4503, the code at 4504
L1198:
1198: 4463  pushb 99          
1199: 443C  pushb 60          
119A: 443B  pushb 59          
119B: 4402  pushb 2           
119C: 4201  pushRetOrPos 1    
119D: 82E8  jmp L02E8         ; the jump
119E: 4C04  addSP 4           
119F: 4801  popRetOrPos 1     
11A0: 0040  .word 64            ; the mask of the trigger of the function 302
=== the function 302: the descriptor 0x0040 at the word 4512, the code at 4513
L11A1:
11A1: 4464  pushb 100         
11A2: 443C  pushb 60          
11A3: 443B  pushb 59          
11A4: 4400  pushb 0           
11A5: 4201  pushRetOrPos 1    
11A6: 82E8  jmp L02E8         ; the jump
11A7: 4C04  addSP 4           
11A8: 4801  popRetOrPos 1     
11A9: 0040  .word 64            ; the mask of the trigger of the function 300
=== the function 300: the descriptor 0x0040 at the word 4521, the code at 4522
L11AA:
11AA: 4465  pushb 101         
11AB: 443A  pushb 58          
11AC: 4439  pushb 57          
11AD: 4402  pushb 2           
11AE: 4201  pushRetOrPos 1    
11AF: 82E8  jmp L02E8         ; the jump
11B0: 4C04  addSP 4           
11B1: 4801  popRetOrPos 1     
11B2: 0040  .word 64            ; the mask of the trigger of the function 459
=== the function 459: the descriptor 0x0040 at the word 4530, the code at 4531
L11B3:
11B3: 4466  pushb 102         
11B4: 4436  pushb 54          
11B5: 4435  pushb 53          
11B6: 4401  pushb 1           
11B7: 4201  pushRetOrPos 1    
11B8: 82E8  jmp L02E8         ; the jump
11B9: 4C04  addSP 4           
11BA: 4801  popRetOrPos 1     
11BB: 0040  .word 64            ; the mask of the trigger of the function 329
=== the function 329: the descriptor 0x0040 at the word 4539, the code at 4540
L11BC:
11BC: 4467  pushb 103         
11BD: 443E  pushb 62          
11BE: 443D  pushb 61          
11BF: 4401  pushb 1           
11C0: 4201  pushRetOrPos 1    
11C1: 82E8  jmp L02E8         ; the jump
11C2: 4C04  addSP 4           
11C3: 4801  popRetOrPos 1     
11C4: 0040  .word 64            ; the mask of the trigger of the function 202
=== the function 202: the descriptor 0x0040 at the word 4548, the code at 4549
L11C5:
11C5: 4468  pushb 104         
11C6: 4440  pushb 64          
11C7: 443F  pushb 63          
11C8: 4402  pushb 2           
11C9: 4201  pushRetOrPos 1    
11CA: 82E8  jmp L02E8         ; the jump
11CB: 4C04  addSP 4           
11CC: 4801  popRetOrPos 1     
11CD: 0040  .word 64            ; the mask of the trigger of the function 431
=== the function 431: the descriptor 0x0040 at the word 4557, the code at 4558
L11CE:
11CE: 4469  pushb 105         
11CF: 4442  pushb 66          
11D0: 4441  pushb 65          
11D1: 4403  pushb 3           
11D2: 4201  pushRetOrPos 1    
11D3: 82E8  jmp L02E8         ; the jump
11D4: 4C04  addSP 4           
11D5: 4801  popRetOrPos 1     
11D6: 0040  .word 64            ; the mask of the trigger of the function 492
=== the function 492: the descriptor 0x0040 at the word 4566, the code at 4567
L11D7:
11D7: 4458  pushb 88          
11D8: 4453  pushb 83          
11D9: 4452  pushb 82          
11DA: 4402  pushb 2           
11DB: 4201  pushRetOrPos 1    
11DC: 82E8  jmp L02E8         ; the jump
11DD: 4C04  addSP 4           
11DE: 4801  popRetOrPos 1     
11DF: 0040  .word 64            ; the mask of the trigger of the function 494
=== the function 494: the descriptor 0x0040 at the word 4575, the code at 4576
L11E0:
11E0: 4459  pushb 89          
11E1: 4453  pushb 83          
11E2: 4452  pushb 82          
11E3: 4402  pushb 2           
11E4: 4201  pushRetOrPos 1    
11E5: 82E8  jmp L02E8         ; the jump
11E6: 4C04  addSP 4           
11E7: 4801  popRetOrPos 1     
11E8: 0040  .word 64            ; the mask of the trigger of the function 395
=== the function 395: the descriptor 0x0040 at the word 4584, the code at 4585
L11E9:
11E9: 4445  pushb 69          
11EA: 4402  pushb 2           
11EB: 4201  pushRetOrPos 1    
11EC: 831B  jmp L031B         ; the jump
11ED: 4C02  addSP 2           
11EE: 4801  popRetOrPos 1     
11EF: 0040  .word 64            ; the mask of the trigger of the function 367
=== the function 367: the descriptor 0x0040 at the word 4591, the code at 4592
L11F0:
11F0: 4444  pushb 68          
11F1: 4402  pushb 2           
11F2: 4201  pushRetOrPos 1    
11F3: 831B  jmp L031B         ; the jump
11F4: 4C02  addSP 2           
11F5: 4801  popRetOrPos 1     
11F6: 0040  .word 64            ; the mask of the trigger of the function 495
=== the function 495: the descriptor 0x0040 at the word 4598, the code at 4599
L11F7:
11F7: 4443  pushb 67          
11F8: 4400  pushb 0           
11F9: 4201  pushRetOrPos 1    
11FA: 831B  jmp L031B         ; the jump
11FB: 4C02  addSP 2           
11FC: 4801  popRetOrPos 1     
11FD: 0040  .word 64            ; the mask of the trigger of the function 397
=== the function 397: the descriptor 0x0040 at the word 4605, the code at 4606
L11FE:
11FE: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
11FF: 4200  pushRetOrPos 0    
1200: 4403  pushb 3           
1201: 5102  eval 2            ; the operation 2
1202: 2F00  ifNotJmp.w L1226  ; the jump to L1226 if the value is false
1203: 9226  .word 37414
1204: 446B  pushb 107         
1205: 4E08  sysCall 8         ; olol_testGameFlag(107) [the id 8]
1206: 4C01  addSP 1           
1207: 4200  pushRetOrPos 0    
1208: 4400  pushb 0           
1209: 5102  eval 2            ; the operation 2
120A: 2F00  ifNotJmp.w L1216  ; the jump to L1216 if the value is false
120B: 9216  .word 37398
120C: 442F  pushb 47          
120D: 4400  pushb 0           
120E: 4400  pushb 0           
120F: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 47) [the id 94]
1210: 4C03  addSP 3           
1211: 4401  pushb 1           
1212: 446B  pushb 107         
1213: 4E07  sysCall 7         ; olol_setGameFlag(107, 1) [the id 7]
1214: 4C02  addSP 2           
1215: 9226  jmp L1226         ; the jump
L1216:
1216: 4400  pushb 0           
1217: 4400  pushb 0           
1218: 2300  push.w 32768      
1219: 8000  .word 32768
121A: 4401  pushb 1           
121B: 4400  pushb 0           
121C: 4E41  sysCall 65        ; olol_inflictDamage(0, 1, 32768, 0, 0) [the id 65]
121D: 4C05  addSP 5           
121E: 440A  pushb 10          
121F: 4E06  sysCall 6         ; olol_delay(10) [the id 6]
1220: 4C01  addSP 1           
1221: 4430  pushb 48          
1222: 4400  pushb 0           
1223: 4400  pushb 0           
1224: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 48) [the id 94]
1225: 4C03  addSP 3           
L1226:
1226: 4801  popRetOrPos 1     
1227: 0040  .word 64            ; the mask of the trigger of the function 394
=== the function 394: the descriptor 0x0040 at the word 4647, the code at 4648
L1228:
1228: 2300  push.w 185        
1229: 00B9  .word 185
122A: 4401  pushb 1           
122B: 2300  push.w 361        
122C: 0169  .word 361
122D: 4201  pushRetOrPos 1    
122E: 823A  jmp L023A         ; the jump
122F: 4C03  addSP 3           
1230: 4801  popRetOrPos 1     
1231: 0040  .word 64            ; the mask of the trigger of the function 393
=== the function 393: the descriptor 0x0040 at the word 4657, the code at 4658
L1232:
1232: 4403  pushb 3           
1233: 2300  push.w 393        
1234: 0189  .word 393
1235: 4E01  sysCall 1         ; olol_getWallType(393, 3) [the id 1]
1236: 4C02  addSP 2           
1237: 4200  pushRetOrPos 0    
1238: 4447  pushb 71          
1239: 5102  eval 2            ; the operation 2
123A: 2F00  ifNotJmp.w L1258  ; the jump to L1258 if the value is false
123B: 9258  .word 37464
123C: 443A  pushb 58          
123D: 4403  pushb 3           
123E: 2300  push.w 393        
123F: 0189  .word 393
1240: 4E00  sysCall 0         ; olol_setWallType(393, 3, 58) [the id 0]
1241: 4C03  addSP 3           
1242: 4401  pushb 1           
1243: 2300  push.w 252        
1244: 00FC  .word 252
1245: 4E07  sysCall 7         ; olol_setGameFlag(252, 1) [the id 7]
1246: 4C02  addSP 2           
1247: 4421  pushb 33          
1248: 4401  pushb 1           
1249: 4E4E  sysCall 78        ; olol_loadTimScript(1, 33 "b'AUTOMAP'") [the id 78]
124A: 4C02  addSP 2           
124B: 4401  pushb 1           
124C: 4401  pushb 1           
124D: 4E4F  sysCall 79        ; olol_runTimScript(1, 1) [the id 79]
124E: 4C02  addSP 2           
124F: 4401  pushb 1           
1250: 4E50  sysCall 80        ; olol_releaseTimScript(1) [the id 80]
1251: 4C01  addSP 1           
1252: 444A  pushb 74          
1253: 4400  pushb 0           
1254: 4400  pushb 0           
1255: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 74) [the id 94]
1256: 4C03  addSP 3           
1257: 9272  jmp L1272         ; the jump
L1258:
1258: 4445  pushb 69          
1259: 2300  push.w 209        
125A: 00D1  .word 209
125B: 443E  pushb 62          
125C: 2300  push.w 189        
125D: 00BD  .word 189
125E: 4E21  sysCall 33        ; olol_checkRectForMousePointer(189, 62, 209, 69) [the id 33]
125F: 4C04  addSP 4           
1260: 4200  pushRetOrPos 0    
1261: 4466  pushb 102         
1262: 2300  push.w 206        
1263: 00CE  .word 206
1264: 4445  pushb 69          
1265: 2300  push.w 193        
1266: 00C1  .word 193
1267: 4E21  sysCall 33        ; olol_checkRectForMousePointer(193, 69, 206, 102) [the id 33]
1268: 4C04  addSP 4           
1269: 4200  pushRetOrPos 0    
126A: 5101  eval 1            ; the operation 1
126B: 2F00  ifNotJmp.w L1272  ; the jump to L1272 if the value is false
126C: 9272  .word 37490
126D: 4451  pushb 81          
126E: 4400  pushb 0           
126F: 4400  pushb 0           
1270: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 81) [the id 94]
1271: 4C03  addSP 3           
L1272:
1272: 4801  popRetOrPos 1     
L1273:
1273: 4D01  subSP 1           
1274: 4406  pushb 6           
1275: 4702  pushBPAdd 2       ; the frame
1276: 5108  eval 8            ; the operation 8
1277: 4E2D  sysCall 45        ; olol_getGlobalScriptVar(?) [the id 45]
1278: 4C01  addSP 1           
1279: 4200  pushRetOrPos 0    
127A: 4A01  popBPNeg 1        ; the frame
127B: 4601  pushBPNeg 1       ; the frame
127C: 5000  negate 0          
127D: 2F00  ifNotJmp.w L1281  ; the jump to L1281 if the value is false
127E: 9281  .word 37505
127F: 4703  pushBPAdd 3       ; the frame
1280: 4A01  popBPNeg 1        ; the frame
L1281:
1281: 4400  pushb 0           
1282: 4400  pushb 0           
1283: 4E8C  sysCall -116      ; olol_initDialogueSequence(0, 0) [the id 140]
1284: 4C02  addSP 2           
1285: 4601  pushBPNeg 1       ; the frame
1286: 4400  pushb 0           
1287: 4408  pushb 8           
1288: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(8, 0, ?) [the id 94]
1289: 4C03  addSP 3           
128A: 44FF  pushb -1          
128B: 44FF  pushb -1          
128C: 445A  pushb 90          
128D: 4401  pushb 1           
128E: 4E45  sysCall 69        ; olol_setupDialogueButtons(1, 90, -1, -1) [the id 69]
128F: 4C04  addSP 4           
1290: 4201  pushRetOrPos 1    
1291: 8110  jmp L0110         ; the jump
1292: 4400  pushb 0           
1293: 4E8D  sysCall -115      ; olol_restoreAfterDialogueSequence(0) [the id 141]
1294: 4C01  addSP 1           
1295: 4601  pushBPNeg 1       ; the frame
1296: 4401  pushb 1           
1297: 5108  eval 8            ; the operation 8
1298: 4A01  popBPNeg 1        ; the frame
1299: 4601  pushBPNeg 1       ; the frame
129A: 4704  pushBPAdd 4       ; the frame
129B: 5106  eval 6            ; the operation 6
129C: 2F00  ifNotJmp.w L12A0  ; the jump to L12A0 if the value is false
129D: 92A0  .word 37536
129E: 4703  pushBPAdd 3       ; the frame
129F: 4A01  popBPNeg 1        ; the frame
L12A0:
12A0: 4601  pushBPNeg 1       ; the frame
12A1: 4406  pushb 6           
12A2: 4702  pushBPAdd 2       ; the frame
12A3: 5108  eval 8            ; the operation 8
12A4: 4E2E  sysCall 46        ; olol_setGlobalScriptVar(?, ?) [the id 46]
12A5: 4C02  addSP 2           
12A6: 4C01  addSP 1           
12A7: 4801  popRetOrPos 1     
12A8: 0040  .word 64            ; the mask of the trigger of the function 328
=== the function 328: the descriptor 0x0040 at the word 4776, the code at 4777
L12A9:
12A9: 4469  pushb 105         
12AA: 4E57  sysCall 87        ; olol_playSoundEffect(105) [the id 87]
12AB: 4C01  addSP 1           
12AC: 2300  push.w 152        
12AD: 0098  .word 152
12AE: 2300  push.w 149        
12AF: 0095  .word 149
12B0: 4400  pushb 0           
12B1: 4402  pushb 2           
12B2: 4201  pushRetOrPos 1    
12B3: 9273  jmp L1273         ; the jump
12B4: 4C04  addSP 4           
12B5: 4801  popRetOrPos 1     
12B6: 0040  .word 64            ; the mask of the trigger of the function 358
=== the function 358: the descriptor 0x0040 at the word 4790, the code at 4791
L12B7:
12B7: 4469  pushb 105         
12B8: 4E57  sysCall 87        ; olol_playSoundEffect(105) [the id 87]
12B9: 4C01  addSP 1           
12BA: 2300  push.w 158        
12BB: 009E  .word 158
12BC: 2300  push.w 153        
12BD: 0099  .word 153
12BE: 4401  pushb 1           
12BF: 4401  pushb 1           
12C0: 4201  pushRetOrPos 1    
12C1: 9273  jmp L1273         ; the jump
12C2: 4C04  addSP 4           
12C3: 4801  popRetOrPos 1     
12C4: 0040  .word 64            ; the mask of the trigger of the function 423
=== the function 423: the descriptor 0x0040 at the word 4804, the code at 4805
L12C5:
12C5: 4469  pushb 105         
12C6: 4E57  sysCall 87        ; olol_playSoundEffect(105) [the id 87]
12C7: 4C01  addSP 1           
12C8: 2300  push.w 162        
12C9: 00A2  .word 162
12CA: 2300  push.w 159        
12CB: 009F  .word 159
12CC: 4402  pushb 2           
12CD: 4400  pushb 0           
12CE: 4201  pushRetOrPos 1    
12CF: 9273  jmp L1273         ; the jump
12D0: 4C04  addSP 4           
12D1: 4801  popRetOrPos 1     
12D2: 0041  .word 65            ; the mask of the trigger of the function 621
=== the function 621: the descriptor 0x0041 at the word 4818, the code at 4819
L12D3:
12D3: 4400  pushb 0           
12D4: 4400  pushb 0           
12D5: 440A  pushb 10          
12D6: 4E30  sysCall 48        ; olol_setGlobalVar(10, 0, 0) [the id 48]
12D7: 4C03  addSP 3           
12D8: 44FF  pushb -1          
12D9: 4E7B  sysCall 123       ; olol_checkMonsterTypeHostility(-1) [the id 123]
12DA: 4C01  addSP 1           
12DB: 4200  pushRetOrPos 0    
12DC: 2F00  ifNotJmp.w L12EA  ; the jump to L12EA if the value is false
12DD: 92EA  .word 37610
12DE: 2300  push.w 589        
12DF: 024D  .word 589
12E0: 4400  pushb 0           
12E1: 4400  pushb 0           
12E2: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 589) [the id 48]
12E3: 4C03  addSP 3           
12E4: 4450  pushb 80          
12E5: 4400  pushb 0           
12E6: 4400  pushb 0           
12E7: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 80) [the id 94]
12E8: 4C03  addSP 3           
12E9: 4801  popRetOrPos 1     
L12EA:
12EA: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
12EB: 4200  pushRetOrPos 0    
12EC: 4402  pushb 2           
12ED: 5102  eval 2            ; the operation 2
12EE: 2F00  ifNotJmp.w L130F  ; the jump to L130F if the value is false
12EF: 930F  .word 37647
12F0: 4420  pushb 32          
12F1: 4408  pushb 8           
12F2: 510F  eval 15           ; the operation 15
12F3: 4400  pushb 0           
12F4: 4417  pushb 23          
12F5: 4470  pushb 112         
12F6: 4441  pushb 65          
12F7: 5108  eval 8            ; the operation 8
12F8: 4400  pushb 0           
12F9: 4422  pushb 34          
12FA: 4E19  sysCall 25        ; olol_initAnimStruct(34 "b'PORTCLLS'", 0, ?, 23, 0, ?) [the id 25]
12FB: 4C06  addSP 6           
12FC: 446D  pushb 109         
12FD: 4E57  sysCall 87        ; olol_playSoundEffect(109) [the id 87]
12FE: 4C01  addSP 1           
12FF: 4405  pushb 5           
1300: 440C  pushb 12          
1301: 4401  pushb 1           
1302: 4400  pushb 0           
1303: 4E1A  sysCall 26        ; olol_playAnimationPart(0, 1, 12, 5) [the id 26]
1304: 4C04  addSP 4           
1305: 4400  pushb 0           
1306: 4E1B  sysCall 27        ; olol_freeAnimStruct(0) [the id 27]
1307: 4C01  addSP 1           
1308: 4E9B  sysCall -101      ; olol_enableSysTimer() [the id 155]
1309: 4402  pushb 2           
130A: 446A  pushb 106         
130B: 4402  pushb 2           
130C: 4E3C  sysCall 60        ; olol_loadNewLevel(2, 106, 2) [the id 60]
130D: 4C03  addSP 3           
130E: 931F  jmp L131F         ; the jump
L130F:
130F: 4413  pushb 19          
1310: 2300  push.w 16447      
1311: 403F  .word 16447
1312: 4402  pushb 2           
1313: 4401  pushb 1           
1314: 440F  pushb 15          
1315: 510D  eval 13           ; the operation 13
1316: 510F  eval 15           ; the operation 15
1317: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
1318: 4C03  addSP 3           
1319: 2300  push.w 589        
131A: 024D  .word 589
131B: 4400  pushb 0           
131C: 4400  pushb 0           
131D: 4E30  sysCall 48        ; olol_setGlobalVar(0, 0, 589) [the id 48]
131E: 4C03  addSP 3           
L131F:
131F: 4801  popRetOrPos 1     
