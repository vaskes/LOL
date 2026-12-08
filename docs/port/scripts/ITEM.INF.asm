; Lands of Lore: the script ITEM.INF (the pack STARTUP.PAK), the type EMC2
; the strings (TEXT): 6 names
; the code (DATA): 2498 words
; the functions (ORDR): 31 (2 free)
; the disassembler: tools/script_disasm.py

=== the main code of the script: the words 0..47
L0000:
0000: 4D01  subSP 1           
0001: 4500  pushReg 0         ; the register 0
0002: 2300  push.w 32768      
0003: 8000  .word 32768
0004: 5102  eval 2            ; the operation 2
0005: 2F00  ifNotJmp.w L002A  ; the jump to L002A if the value is false
0006: 802A  .word 32810
0007: 4401  pushb 1           
0008: 4503  pushReg 3         ; the register 3
0009: 4501  pushReg 1         ; the register 1
000A: 4E40  sysCall 64        ; olol_battleHitSkillTest(?, ?, 1) [the id 64]
000B: 4C03  addSP 3           
000C: 4200  pushRetOrPos 0    
000D: 4400  pushb 0           
000E: 5103  eval 3            ; the operation 3
000F: 2F00  ifNotJmp.w L0026  ; the jump to L0026 if the value is false
0010: 8026  .word 32806
0011: 4400  pushb 0           
0012: 4402  pushb 2           
0013: 4401  pushb 1           
0014: 4E03  sysCall 3         ; olol_rollDice(1, 2) [the id 3]
0015: 4C03  addSP 3           
0016: 4200  pushRetOrPos 0    
0017: 4A01  popBPNeg 1        ; the frame
0018: 4601  pushBPNeg 1       ; the frame
0019: 4501  pushReg 1         ; the register 1
001A: 4E3E  sysCall 62        ; olol_dummy0() [the id 62]
001B: 4C01  addSP 1           
001C: 4200  pushRetOrPos 0    
001D: 5108  eval 8            ; the operation 8
001E: 4A01  popBPNeg 1        ; the frame
001F: 4402  pushb 2           
0020: 4401  pushb 1           
0021: 4501  pushReg 1         ; the register 1
0022: 4601  pushBPNeg 1       ; the frame
0023: 4503  pushReg 3         ; the register 3
0024: 4E41  sysCall 65        ; olol_inflictDamage(?, ?, ?, 1, 2) [the id 65]
0025: 4C05  addSP 5           
L0026:
0026: 4401  pushb 1           
0027: 4800  popRetOrPos 0     
0028: 4C01  addSP 1           
0029: 4801  popRetOrPos 1     
L002A:
002A: 4400  pushb 0           
002B: 4800  popRetOrPos 0     
002C: 4C01  addSP 1           
002D: 4801  popRetOrPos 1     
002E: 4C01  addSP 1           
002F: 4801  popRetOrPos 1     
0030: 8580  .word 34176         ; the mask of the trigger of the function 0
=== the function 0: the descriptor 0x8580 at the word 48, the code at 49
L0031:
0031: 4D07  subSP 7           
0032: 4404  pushb 4           
0033: 4502  pushReg 2         ; the register 2
0034: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
0035: 4C02  addSP 2           
0036: 4200  pushRetOrPos 0    
0037: 4A07  popBPNeg 7        ; the frame
0038: 4400  pushb 0           
0039: 4201  pushRetOrPos 1    
003A: 8000  jmp L0000         ; the call of the main code of the script
003B: 4C01  addSP 1           
003C: 4200  pushRetOrPos 0    
003D: 2F00  ifNotJmp.w L0041  ; the jump to L0041 if the value is false
003E: 8041  .word 32833
003F: 4C07  addSP 7           
0040: 4801  popRetOrPos 1     
L0041:
0041: 4500  pushReg 0         ; the register 0
0042: 2300  push.w 128        
0043: 0080  .word 128
0044: 5102  eval 2            ; the operation 2
0045: 4500  pushReg 0         ; the register 0
0046: 2300  push.w 256        
0047: 0100  .word 256
0048: 5102  eval 2            ; the operation 2
0049: 5101  eval 1            ; the operation 1
004A: 2F00  ifNotJmp.w L00E9  ; the jump to L00E9 if the value is false
004B: 80E9  .word 33001
004C: 440C  pushb 12          
004D: 4502  pushReg 2         ; the register 2
004E: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
004F: 4C02  addSP 2           
0050: 4200  pushRetOrPos 0    
0051: 4A01  popBPNeg 1        ; the frame
0052: 4601  pushBPNeg 1       ; the frame
0053: 440D  pushb 13          
0054: 4501  pushReg 1         ; the register 1
0055: 4E13  sysCall 19        ; olol_getCharacterStat(?, 13, ?) [the id 19]
0056: 4C03  addSP 3           
0057: 4200  pushRetOrPos 0    
0058: 4A03  popBPNeg 3        ; the frame
0059: 4601  pushBPNeg 1       ; the frame
005A: 4409  pushb 9           
005B: 4501  pushReg 1         ; the register 1
005C: 4E13  sysCall 19        ; olol_getCharacterStat(?, 9, ?) [the id 19]
005D: 4C03  addSP 3           
005E: 4200  pushRetOrPos 0    
005F: 4A04  popBPNeg 4        ; the frame
0060: 4400  pushb 0           
0061: 4A05  popBPNeg 5        ; the frame
0062: 4607  pushBPNeg 7       ; the frame
0063: 4435  pushb 53          
0064: 5102  eval 2            ; the operation 2
0065: 2F00  ifNotJmp.w L0069  ; the jump to L0069 if the value is false
0066: 8069  .word 32873
0067: 4401  pushb 1           
0068: 4A05  popBPNeg 5        ; the frame
L0069:
0069: 4607  pushBPNeg 7       ; the frame
006A: 4436  pushb 54          
006B: 5102  eval 2            ; the operation 2
006C: 2F00  ifNotJmp.w L0070  ; the jump to L0070 if the value is false
006D: 8070  .word 32880
006E: 44FF  pushb -1          
006F: 4A05  popBPNeg 5        ; the frame
L0070:
0070: 4400  pushb 0           
0071: 4A06  popBPNeg 6        ; the frame
0072: 4607  pushBPNeg 7       ; the frame
0073: 447F  pushb 127         
0074: 5102  eval 2            ; the operation 2
0075: 2F00  ifNotJmp.w L0079  ; the jump to L0079 if the value is false
0076: 8079  .word 32889
0077: 44FF  pushb -1          
0078: 4A06  popBPNeg 6        ; the frame
L0079:
0079: 4607  pushBPNeg 7       ; the frame
007A: 4458  pushb 88          
007B: 5102  eval 2            ; the operation 2
007C: 2F00  ifNotJmp.w L0080  ; the jump to L0080 if the value is false
007D: 8080  .word 32896
007E: 4401  pushb 1           
007F: 4A06  popBPNeg 6        ; the frame
L0080:
0080: 4500  pushReg 0         ; the register 0
0081: 2300  push.w 128        
0082: 0080  .word 128
0083: 5102  eval 2            ; the operation 2
0084: 2F00  ifNotJmp.w L00B1  ; the jump to L00B1 if the value is false
0085: 80B1  .word 32945
0086: 4603  pushBPNeg 3       ; the frame
0087: 440B  pushb 11          
0088: 4502  pushReg 2         ; the register 2
0089: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
008A: 4C02  addSP 2           
008B: 4200  pushRetOrPos 0    
008C: 5108  eval 8            ; the operation 8
008D: 4A03  popBPNeg 3        ; the frame
008E: 4604  pushBPNeg 4       ; the frame
008F: 440D  pushb 13          
0090: 4502  pushReg 2         ; the register 2
0091: 4E12  sysCall 18        ; olol_getItemPara(?, 13) [the id 18]
0092: 4C02  addSP 2           
0093: 4200  pushRetOrPos 0    
0094: 5108  eval 8            ; the operation 8
0095: 4A04  popBPNeg 4        ; the frame
0096: 4401  pushb 1           
0097: 440E  pushb 14          
0098: 4501  pushReg 1         ; the register 1
0099: 4E13  sysCall 19        ; olol_getCharacterStat(?, 14, 1) [the id 19]
009A: 4C03  addSP 3           
009B: 4200  pushRetOrPos 0    
009C: 4605  pushBPNeg 5       ; the frame
009D: 5108  eval 8            ; the operation 8
009E: 4401  pushb 1           
009F: 440E  pushb 14          
00A0: 4501  pushReg 1         ; the register 1
00A1: 4E14  sysCall 20        ; olol_setCharacterStat(?, 14, 1, ?) [the id 20]
00A2: 4C04  addSP 4           
00A3: 4400  pushb 0           
00A4: 440E  pushb 14          
00A5: 4501  pushReg 1         ; the register 1
00A6: 4E13  sysCall 19        ; olol_getCharacterStat(?, 14, 0) [the id 19]
00A7: 4C03  addSP 3           
00A8: 4200  pushRetOrPos 0    
00A9: 4606  pushBPNeg 6       ; the frame
00AA: 5108  eval 8            ; the operation 8
00AB: 4400  pushb 0           
00AC: 440E  pushb 14          
00AD: 4501  pushReg 1         ; the register 1
00AE: 4E14  sysCall 20        ; olol_setCharacterStat(?, 14, 0, ?) [the id 20]
00AF: 4C04  addSP 4           
00B0: 80DB  jmp L00DB         ; the jump
L00B1:
00B1: 4603  pushBPNeg 3       ; the frame
00B2: 440B  pushb 11          
00B3: 4502  pushReg 2         ; the register 2
00B4: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
00B5: 4C02  addSP 2           
00B6: 4200  pushRetOrPos 0    
00B7: 5109  eval 9            ; the operation 9
00B8: 4A03  popBPNeg 3        ; the frame
00B9: 4604  pushBPNeg 4       ; the frame
00BA: 440D  pushb 13          
00BB: 4502  pushReg 2         ; the register 2
00BC: 4E12  sysCall 18        ; olol_getItemPara(?, 13) [the id 18]
00BD: 4C02  addSP 2           
00BE: 4200  pushRetOrPos 0    
00BF: 5109  eval 9            ; the operation 9
00C0: 4A04  popBPNeg 4        ; the frame
00C1: 4401  pushb 1           
00C2: 440E  pushb 14          
00C3: 4501  pushReg 1         ; the register 1
00C4: 4E13  sysCall 19        ; olol_getCharacterStat(?, 14, 1) [the id 19]
00C5: 4C03  addSP 3           
00C6: 4200  pushRetOrPos 0    
00C7: 4605  pushBPNeg 5       ; the frame
00C8: 5109  eval 9            ; the operation 9
00C9: 4401  pushb 1           
00CA: 440E  pushb 14          
00CB: 4501  pushReg 1         ; the register 1
00CC: 4E14  sysCall 20        ; olol_setCharacterStat(?, 14, 1, ?) [the id 20]
00CD: 4C04  addSP 4           
00CE: 4400  pushb 0           
00CF: 440E  pushb 14          
00D0: 4501  pushReg 1         ; the register 1
00D1: 4E13  sysCall 19        ; olol_getCharacterStat(?, 14, 0) [the id 19]
00D2: 4C03  addSP 3           
00D3: 4200  pushRetOrPos 0    
00D4: 4606  pushBPNeg 6       ; the frame
00D5: 5109  eval 9            ; the operation 9
00D6: 4400  pushb 0           
00D7: 440E  pushb 14          
00D8: 4501  pushReg 1         ; the register 1
00D9: 4E14  sysCall 20        ; olol_setCharacterStat(?, 14, 0, ?) [the id 20]
00DA: 4C04  addSP 4           
L00DB:
00DB: 4604  pushBPNeg 4       ; the frame
00DC: 4400  pushb 0           
00DD: 4409  pushb 9           
00DE: 4501  pushReg 1         ; the register 1
00DF: 4E14  sysCall 20        ; olol_setCharacterStat(?, 9, 0, ?) [the id 20]
00E0: 4C04  addSP 4           
00E1: 4603  pushBPNeg 3       ; the frame
00E2: 4601  pushBPNeg 1       ; the frame
00E3: 440D  pushb 13          
00E4: 4501  pushReg 1         ; the register 1
00E5: 4E14  sysCall 20        ; olol_setCharacterStat(?, 13, ?, ?) [the id 20]
00E6: 4C04  addSP 4           
00E7: 4C07  addSP 7           
00E8: 4801  popRetOrPos 1     
L00E9:
00E9: 4500  pushReg 0         ; the register 0
00EA: 2300  push.w 256        
00EB: 0100  .word 256
00EC: 5102  eval 2            ; the operation 2
00ED: 2F00  ifNotJmp.w L00F1  ; the jump to L00F1 if the value is false
00EE: 80F1  .word 33009
00EF: 4C07  addSP 7           
00F0: 4801  popRetOrPos 1     
L00F1:
00F1: 4502  pushReg 2         ; the register 2
00F2: 5000  negate 0          
00F3: 2F00  ifNotJmp.w L00FA  ; the jump to L00FA if the value is false
00F4: 80FA  .word 33018
00F5: 2300  push.w 151        
00F6: 0097  .word 151
00F7: 4E57  sysCall 87        ; olol_playSoundEffect(151) [the id 87]
00F8: 4C01  addSP 1           
00F9: 80FD  jmp L00FD         ; the jump
L00FA:
00FA: 4607  pushBPNeg 7       ; the frame
00FB: 4E4A  sysCall 74        ; olol_playAttackSound(?) [the id 74]
00FC: 4C01  addSP 1           
L00FD:
00FD: 4400  pushb 0           
00FE: 4503  pushReg 3         ; the register 3
00FF: 4501  pushReg 1         ; the register 1
0100: 4E40  sysCall 64        ; olol_battleHitSkillTest(?, ?, 0) [the id 64]
0101: 4C03  addSP 3           
0102: 4200  pushRetOrPos 0    
0103: 4A02  popBPNeg 2        ; the frame
0104: 4602  pushBPNeg 2       ; the frame
0105: 4400  pushb 0           
0106: 5103  eval 3            ; the operation 3
0107: 2F00  ifNotJmp.w L01D8  ; the jump to L01D8 if the value is false
0108: 81D8  .word 33240
0109: 4602  pushBPNeg 2       ; the frame
010A: 4503  pushReg 3         ; the register 3
010B: 4501  pushReg 1         ; the register 1
010C: 4E6C  sysCall 108       ; olol_calcInflictableDamage(?, ?, ?) [the id 108]
010D: 4C03  addSP 3           
010E: 4200  pushRetOrPos 0    
010F: 4A01  popBPNeg 1        ; the frame
0110: 4601  pushBPNeg 1       ; the frame
0111: 4E6D  sysCall 109       ; olol_getInflictedDamage(?) [the id 109]
0112: 4C01  addSP 1           
0113: 4200  pushRetOrPos 0    
0114: 4A01  popBPNeg 1        ; the frame
0115: 4607  pushBPNeg 7       ; the frame
0116: 4440  pushb 64          
0117: 5102  eval 2            ; the operation 2
0118: 2F00  ifNotJmp.w L0133  ; the jump to L0133 if the value is false
0119: 8133  .word 33075
011A: 4400  pushb 0           
011B: 440A  pushb 10          
011C: 4401  pushb 1           
011D: 4E03  sysCall 3         ; olol_rollDice(1, 10) [the id 3]
011E: 4C03  addSP 3           
011F: 4200  pushRetOrPos 0    
0120: 4401  pushb 1           
0121: 5102  eval 2            ; the operation 2
0122: 2F00  ifNotJmp.w L0133  ; the jump to L0133 if the value is false
0123: 8133  .word 33075
0124: 2300  push.w 147        
0125: 0093  .word 147
0126: 4E57  sysCall 87        ; olol_playSoundEffect(147) [the id 87]
0127: 4C01  addSP 1           
0128: 4402  pushb 2           
0129: 4402  pushb 2           
012A: 440F  pushb 15          
012B: 4EB5  sysCall -75       ; olol_shakeScene(15, 2, 2) [the id 181]
012C: 4C03  addSP 3           
012D: 4601  pushBPNeg 1       ; the frame
012E: 4403  pushb 3           
012F: 510A  eval 10           ; the operation 10
0130: 4A01  popBPNeg 1        ; the frame
0131: 4C07  addSP 7           
0132: 4801  popRetOrPos 1     
L0133:
0133: 4405  pushb 5           
0134: 4502  pushReg 2         ; the register 2
0135: 4E12  sysCall 18        ; olol_getItemPara(?, 5) [the id 18]
0136: 4C02  addSP 2           
0137: 4200  pushRetOrPos 0    
0138: 2300  push.w 8192       
0139: 2000  .word 8192
013A: 510E  eval 14           ; the operation 14
013B: 2F00  ifNotJmp.w L0140  ; the jump to L0140 if the value is false
013C: 8140  .word 33088
013D: 4601  pushBPNeg 1       ; the frame
013E: 5001  negate 1          
013F: 4A01  popBPNeg 1        ; the frame
L0140:
0140: 4400  pushb 0           
0141: 4401  pushb 1           
0142: 4501  pushReg 1         ; the register 1
0143: 4E13  sysCall 19        ; olol_getCharacterStat(?, 1, 0) [the id 19]
0144: 4C03  addSP 3           
0145: 4200  pushRetOrPos 0    
0146: 4403  pushb 3           
0147: 5102  eval 2            ; the operation 2
0148: 2F00  ifNotJmp.w L015F  ; the jump to L015F if the value is false
0149: 815F  .word 33119
014A: 4607  pushBPNeg 7       ; the frame
014B: 441F  pushb 31          
014C: 5102  eval 2            ; the operation 2
014D: 4607  pushBPNeg 7       ; the frame
014E: 4420  pushb 32          
014F: 5102  eval 2            ; the operation 2
0150: 5101  eval 1            ; the operation 1
0151: 4607  pushBPNeg 7       ; the frame
0152: 4467  pushb 103         
0153: 5102  eval 2            ; the operation 2
0154: 5101  eval 1            ; the operation 1
0155: 4607  pushBPNeg 7       ; the frame
0156: 4468  pushb 104         
0157: 5102  eval 2            ; the operation 2
0158: 5101  eval 1            ; the operation 1
0159: 2F00  ifNotJmp.w L015F  ; the jump to L015F if the value is false
015A: 815F  .word 33119
015B: 4601  pushBPNeg 1       ; the frame
015C: 4404  pushb 4           
015D: 5108  eval 8            ; the operation 8
015E: 4A01  popBPNeg 1        ; the frame
L015F:
015F: 4607  pushBPNeg 7       ; the frame
0160: 447B  pushb 123         
0161: 5102  eval 2            ; the operation 2
0162: 2F00  ifNotJmp.w L0172  ; the jump to L0172 if the value is false
0163: 8172  .word 33138
0164: 4400  pushb 0           
0165: 4404  pushb 4           
0166: 4401  pushb 1           
0167: 4E03  sysCall 3         ; olol_rollDice(1, 4) [the id 3]
0168: 4C03  addSP 3           
0169: 4200  pushRetOrPos 0    
016A: 4401  pushb 1           
016B: 5102  eval 2            ; the operation 2
016C: 2F00  ifNotJmp.w L0172  ; the jump to L0172 if the value is false
016D: 8172  .word 33138
016E: 2300  push.w 1000       
016F: 03E8  .word 1000
0170: 4A01  popBPNeg 1        ; the frame
0171: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
L0172:
0172: 4607  pushBPNeg 7       ; the frame
0173: 4472  pushb 114         
0174: 5102  eval 2            ; the operation 2
0175: 2F00  ifNotJmp.w L0185  ; the jump to L0185 if the value is false
0176: 8185  .word 33157
0177: 4400  pushb 0           
0178: 4414  pushb 20          
0179: 4401  pushb 1           
017A: 4E03  sysCall 3         ; olol_rollDice(1, 20) [the id 3]
017B: 4C03  addSP 3           
017C: 4200  pushRetOrPos 0    
017D: 4401  pushb 1           
017E: 5102  eval 2            ; the operation 2
017F: 2F00  ifNotJmp.w L0185  ; the jump to L0185 if the value is false
0180: 8185  .word 33157
0181: 4601  pushBPNeg 1       ; the frame
0182: 4403  pushb 3           
0183: 510A  eval 10           ; the operation 10
0184: 4A01  popBPNeg 1        ; the frame
L0185:
0185: 4607  pushBPNeg 7       ; the frame
0186: 2300  push.w 274        
0187: 0112  .word 274
0188: 5102  eval 2            ; the operation 2
0189: 4407  pushb 7           
018A: 4503  pushReg 3         ; the register 3
018B: 4E5C  sysCall 92        ; olol_getMonsterStat(?, 7) [the id 92]
018C: 4C02  addSP 2           
018D: 4200  pushRetOrPos 0    
018E: 2300  push.w 4096       
018F: 1000  .word 4096
0190: 510E  eval 14           ; the operation 14
0191: 4400  pushb 0           
0192: 5103  eval 3            ; the operation 3
0193: 5100  eval 0            ; the operation 0
0194: 2F00  ifNotJmp.w L019A  ; the jump to L019A if the value is false
0195: 819A  .word 33178
0196: 4601  pushBPNeg 1       ; the frame
0197: 4403  pushb 3           
0198: 510A  eval 10           ; the operation 10
0199: 4A01  popBPNeg 1        ; the frame
L019A:
019A: 4607  pushBPNeg 7       ; the frame
019B: 445E  pushb 94          
019C: 5102  eval 2            ; the operation 2
019D: 2F00  ifNotJmp.w L01B1  ; the jump to L01B1 if the value is false
019E: 81B1  .word 33201
019F: 4401  pushb 1           
01A0: 4503  pushReg 3         ; the register 3
01A1: 4E5C  sysCall 92        ; olol_getMonsterStat(?, 1) [the id 92]
01A2: 4C02  addSP 2           
01A3: 4200  pushRetOrPos 0    
01A4: 4405  pushb 5           
01A5: 4503  pushReg 3         ; the register 3
01A6: 4E5C  sysCall 92        ; olol_getMonsterStat(?, 5) [the id 92]
01A7: 4C02  addSP 2           
01A8: 4200  pushRetOrPos 0    
01A9: 4402  pushb 2           
01AA: 510C  eval 12           ; the operation 12
01AB: 5104  eval 4            ; the operation 4
01AC: 2F00  ifNotJmp.w L01B1  ; the jump to L01B1 if the value is false
01AD: 81B1  .word 33201
01AE: 2300  push.w 1000       
01AF: 03E8  .word 1000
01B0: 4A01  popBPNeg 1        ; the frame
L01B1:
01B1: 4607  pushBPNeg 7       ; the frame
01B2: 4452  pushb 82          
01B3: 5102  eval 2            ; the operation 2
01B4: 2F00  ifNotJmp.w L01CD  ; the jump to L01CD if the value is false
01B5: 81CD  .word 33229
01B6: 4400  pushb 0           
01B7: 4407  pushb 7           
01B8: 4401  pushb 1           
01B9: 4E03  sysCall 3         ; olol_rollDice(1, 7) [the id 3]
01BA: 4C03  addSP 3           
01BB: 4200  pushRetOrPos 0    
01BC: 4401  pushb 1           
01BD: 5102  eval 2            ; the operation 2
01BE: 2F00  ifNotJmp.w L01CD  ; the jump to L01CD if the value is false
01BF: 81CD  .word 33229
01C0: 440C  pushb 12          
01C1: 4502  pushReg 2         ; the register 2
01C2: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
01C3: 4C02  addSP 2           
01C4: 4200  pushRetOrPos 0    
01C5: 4400  pushb 0           
01C6: 4501  pushReg 1         ; the register 1
01C7: 4601  pushBPNeg 1       ; the frame
01C8: 4501  pushReg 1         ; the register 1
01C9: 4E41  sysCall 65        ; olol_inflictDamage(?, ?, ?, 0, ?) [the id 65]
01CA: 4C05  addSP 5           
01CB: 4C07  addSP 7           
01CC: 4801  popRetOrPos 1     
L01CD:
01CD: 440C  pushb 12          
01CE: 4502  pushReg 2         ; the register 2
01CF: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
01D0: 4C02  addSP 2           
01D1: 4200  pushRetOrPos 0    
01D2: 4400  pushb 0           
01D3: 4501  pushReg 1         ; the register 1
01D4: 4601  pushBPNeg 1       ; the frame
01D5: 4503  pushReg 3         ; the register 3
01D6: 4E41  sysCall 65        ; olol_inflictDamage(?, ?, ?, 0, ?) [the id 65]
01D7: 4C05  addSP 5           
L01D8:
01D8: 4C07  addSP 7           
01D9: 4801  popRetOrPos 1     
01DA: 8180  .word 33152         ; the mask of the trigger of the function 1
=== the function 1: the descriptor 0x8180 at the word 474, the code at 475
L01DB:
01DB: 4D03  subSP 3           
01DC: 4400  pushb 0           
01DD: 4201  pushRetOrPos 1    
01DE: 8000  jmp L0000         ; the call of the main code of the script
01DF: 4C01  addSP 1           
01E0: 4200  pushRetOrPos 0    
01E1: 2F00  ifNotJmp.w L01E5  ; the jump to L01E5 if the value is false
01E2: 81E5  .word 33253
01E3: 4C03  addSP 3           
01E4: 4801  popRetOrPos 1     
L01E5:
01E5: 440C  pushb 12          
01E6: 4502  pushReg 2         ; the register 2
01E7: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
01E8: 4C02  addSP 2           
01E9: 4200  pushRetOrPos 0    
01EA: 4A02  popBPNeg 2        ; the frame
01EB: 4602  pushBPNeg 2       ; the frame
01EC: 440D  pushb 13          
01ED: 4501  pushReg 1         ; the register 1
01EE: 4E13  sysCall 19        ; olol_getCharacterStat(?, 13, ?) [the id 19]
01EF: 4C03  addSP 3           
01F0: 4200  pushRetOrPos 0    
01F1: 4A03  popBPNeg 3        ; the frame
01F2: 4602  pushBPNeg 2       ; the frame
01F3: 4409  pushb 9           
01F4: 4501  pushReg 1         ; the register 1
01F5: 4E13  sysCall 19        ; olol_getCharacterStat(?, 9, ?) [the id 19]
01F6: 4C03  addSP 3           
01F7: 4200  pushRetOrPos 0    
01F8: 4A01  popBPNeg 1        ; the frame
01F9: 4500  pushReg 0         ; the register 0
01FA: 2300  push.w 128        
01FB: 0080  .word 128
01FC: 5102  eval 2            ; the operation 2
01FD: 2F00  ifNotJmp.w L0210  ; the jump to L0210 if the value is false
01FE: 8210  .word 33296
01FF: 4603  pushBPNeg 3       ; the frame
0200: 440B  pushb 11          
0201: 4502  pushReg 2         ; the register 2
0202: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
0203: 4C02  addSP 2           
0204: 4200  pushRetOrPos 0    
0205: 5108  eval 8            ; the operation 8
0206: 4A03  popBPNeg 3        ; the frame
0207: 4601  pushBPNeg 1       ; the frame
0208: 440D  pushb 13          
0209: 4502  pushReg 2         ; the register 2
020A: 4E12  sysCall 18        ; olol_getItemPara(?, 13) [the id 18]
020B: 4C02  addSP 2           
020C: 4200  pushRetOrPos 0    
020D: 5108  eval 8            ; the operation 8
020E: 4A01  popBPNeg 1        ; the frame
020F: 8220  jmp L0220         ; the jump
L0210:
0210: 4603  pushBPNeg 3       ; the frame
0211: 440B  pushb 11          
0212: 4502  pushReg 2         ; the register 2
0213: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
0214: 4C02  addSP 2           
0215: 4200  pushRetOrPos 0    
0216: 5109  eval 9            ; the operation 9
0217: 4A03  popBPNeg 3        ; the frame
0218: 4601  pushBPNeg 1       ; the frame
0219: 440D  pushb 13          
021A: 4502  pushReg 2         ; the register 2
021B: 4E12  sysCall 18        ; olol_getItemPara(?, 13) [the id 18]
021C: 4C02  addSP 2           
021D: 4200  pushRetOrPos 0    
021E: 5109  eval 9            ; the operation 9
021F: 4A01  popBPNeg 1        ; the frame
L0220:
0220: 4601  pushBPNeg 1       ; the frame
0221: 4400  pushb 0           
0222: 4409  pushb 9           
0223: 4501  pushReg 1         ; the register 1
0224: 4E14  sysCall 20        ; olol_setCharacterStat(?, 9, 0, ?) [the id 20]
0225: 4C04  addSP 4           
0226: 4603  pushBPNeg 3       ; the frame
0227: 4602  pushBPNeg 2       ; the frame
0228: 440D  pushb 13          
0229: 4501  pushReg 1         ; the register 1
022A: 4E14  sysCall 20        ; olol_setCharacterStat(?, 13, ?, ?) [the id 20]
022B: 4C04  addSP 4           
022C: 4C03  addSP 3           
022D: 4801  popRetOrPos 1     
022E: 0400  .word 1024          ; the mask of the trigger of the function 3
=== the function 3: the descriptor 0x0400 at the word 558, the code at 559
L022F:
022F: 4D02  subSP 2           
0230: 4400  pushb 0           
0231: 4503  pushReg 3         ; the register 3
0232: 4501  pushReg 1         ; the register 1
0233: 4E40  sysCall 64        ; olol_battleHitSkillTest(?, ?, 0) [the id 64]
0234: 4C03  addSP 3           
0235: 4200  pushRetOrPos 0    
0236: 4A02  popBPNeg 2        ; the frame
0237: 4602  pushBPNeg 2       ; the frame
0238: 4400  pushb 0           
0239: 5103  eval 3            ; the operation 3
023A: 2F00  ifNotJmp.w L0250  ; the jump to L0250 if the value is false
023B: 8250  .word 33360
023C: 4602  pushBPNeg 2       ; the frame
023D: 4503  pushReg 3         ; the register 3
023E: 4501  pushReg 1         ; the register 1
023F: 4E6C  sysCall 108       ; olol_calcInflictableDamage(?, ?, ?) [the id 108]
0240: 4C03  addSP 3           
0241: 4200  pushRetOrPos 0    
0242: 4A01  popBPNeg 1        ; the frame
0243: 4601  pushBPNeg 1       ; the frame
0244: 4E6D  sysCall 109       ; olol_getInflictedDamage(?) [the id 109]
0245: 4C01  addSP 1           
0246: 4200  pushRetOrPos 0    
0247: 4A01  popBPNeg 1        ; the frame
0248: 4402  pushb 2           
0249: 4400  pushb 0           
024A: 4501  pushReg 1         ; the register 1
024B: 4601  pushBPNeg 1       ; the frame
024C: 4503  pushReg 3         ; the register 3
024D: 4E41  sysCall 65        ; olol_inflictDamage(?, ?, ?, 0, 2) [the id 65]
024E: 4C05  addSP 5           
024F: 8254  jmp L0254         ; the jump
L0250:
0250: 2300  push.w 151        
0251: 0097  .word 151
0252: 4E57  sysCall 87        ; olol_playSoundEffect(151) [the id 87]
0253: 4C01  addSP 1           
L0254:
0254: 4C02  addSP 2           
0255: 4801  popRetOrPos 1     
0256: 8000  .word 32768         ; the mask of the trigger of the function 2
=== the function 2: the descriptor 0x8000 at the word 598, the code at 599
L0257:
0257: 4D02  subSP 2           
0258: 440C  pushb 12          
0259: 4502  pushReg 2         ; the register 2
025A: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
025B: 4C02  addSP 2           
025C: 4200  pushRetOrPos 0    
025D: 4401  pushb 1           
025E: 5106  eval 6            ; the operation 6
025F: 2F00  ifNotJmp.w L0264  ; the jump to L0264 if the value is false
0260: 8264  .word 33380
0261: 4402  pushb 2           
0262: 4A02  popBPNeg 2        ; the frame
0263: 826B  jmp L026B         ; the jump
L0264:
0264: 4401  pushb 1           
0265: 4503  pushReg 3         ; the register 3
0266: 4501  pushReg 1         ; the register 1
0267: 4E40  sysCall 64        ; olol_battleHitSkillTest(?, ?, 1) [the id 64]
0268: 4C03  addSP 3           
0269: 4200  pushRetOrPos 0    
026A: 4A02  popBPNeg 2        ; the frame
L026B:
026B: 4602  pushBPNeg 2       ; the frame
026C: 4400  pushb 0           
026D: 5103  eval 3            ; the operation 3
026E: 2F00  ifNotJmp.w L02C0  ; the jump to L02C0 if the value is false
026F: 82C0  .word 33472
0270: 440F  pushb 15          
0271: 4502  pushReg 2         ; the register 2
0272: 4E12  sysCall 18        ; olol_getItemPara(?, 15) [the id 18]
0273: 4C02  addSP 2           
0274: 4200  pushRetOrPos 0    
0275: 4A01  popBPNeg 1        ; the frame
0276: 4601  pushBPNeg 1       ; the frame
0277: 5000  negate 0          
0278: 2F00  ifNotJmp.w L0280  ; the jump to L0280 if the value is false
0279: 8280  .word 33408
027A: 440B  pushb 11          
027B: 4502  pushReg 2         ; the register 2
027C: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
027D: 4C02  addSP 2           
027E: 4200  pushRetOrPos 0    
027F: 4A01  popBPNeg 1        ; the frame
L0280:
0280: 4602  pushBPNeg 2       ; the frame
0281: 440C  pushb 12          
0282: 4502  pushReg 2         ; the register 2
0283: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
0284: 4C02  addSP 2           
0285: 4200  pushRetOrPos 0    
0286: 4601  pushBPNeg 1       ; the frame
0287: 4503  pushReg 3         ; the register 3
0288: 4501  pushReg 1         ; the register 1
0289: 4E71  sysCall 113       ; olol_calcInflictableDamagePerItem(?, ?, ?, ?, ?) [the id 113]
028A: 4C05  addSP 5           
028B: 4200  pushRetOrPos 0    
028C: 4A01  popBPNeg 1        ; the frame
028D: 4601  pushBPNeg 1       ; the frame
028E: 4E6D  sysCall 109       ; olol_getInflictedDamage(?) [the id 109]
028F: 4C01  addSP 1           
0290: 4200  pushRetOrPos 0    
0291: 4A01  popBPNeg 1        ; the frame
0292: 4503  pushReg 3         ; the register 3
0293: 2300  push.w 32768      
0294: 8000  .word 32768
0295: 510E  eval 14           ; the operation 14
0296: 4400  pushb 0           
0297: 5102  eval 2            ; the operation 2
0298: 2F00  ifNotJmp.w L029D  ; the jump to L029D if the value is false
0299: 829D  .word 33437
029A: 4407  pushb 7           
029B: 4EB0  sysCall -80       ; olol_paletteFlash(7) [the id 176]
029C: 4C01  addSP 1           
L029D:
029D: 440C  pushb 12          
029E: 4502  pushReg 2         ; the register 2
029F: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
02A0: 4C02  addSP 2           
02A1: 4200  pushRetOrPos 0    
02A2: 4401  pushb 1           
02A3: 4501  pushReg 1         ; the register 1
02A4: 4601  pushBPNeg 1       ; the frame
02A5: 4503  pushReg 3         ; the register 3
02A6: 4E41  sysCall 65        ; olol_inflictDamage(?, ?, ?, 1, ?) [the id 65]
02A7: 4C05  addSP 5           
02A8: 4404  pushb 4           
02A9: 4502  pushReg 2         ; the register 2
02AA: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
02AB: 4C02  addSP 2           
02AC: 4200  pushRetOrPos 0    
02AD: 4406  pushb 6           
02AE: 5102  eval 2            ; the operation 2
02AF: 2F00  ifNotJmp.w L02C0  ; the jump to L02C0 if the value is false
02B0: 82C0  .word 33472
02B1: 4401  pushb 1           
02B2: 4414  pushb 20          
02B3: 4401  pushb 1           
02B4: 4403  pushb 3           
02B5: 510D  eval 13           ; the operation 13
02B6: 4401  pushb 1           
02B7: 4407  pushb 7           
02B8: 510D  eval 13           ; the operation 13
02B9: 510F  eval 15           ; the operation 15
02BA: 4401  pushb 1           
02BB: 4407  pushb 7           
02BC: 510D  eval 13           ; the operation 13
02BD: 4503  pushReg 3         ; the register 3
02BE: 4E9E  sysCall -98       ; olol_paralyzePoisonCharacter(?, ?, ?, 20, 1) [the id 158]
02BF: 4C05  addSP 5           
L02C0:
02C0: 4C02  addSP 2           
02C1: 4801  popRetOrPos 1     
02C2: 0400  .word 1024          ; the mask of the trigger of the function 6
=== the function 6: the descriptor 0x0400 at the word 706, the code at 707
L02C3:
02C3: 4801  popRetOrPos 1     
02C4: 0400  .word 1024          ; the mask of the trigger of the function 4
=== the function 4: the descriptor 0x0400 at the word 708, the code at 709
L02C5:
02C5: 4D02  subSP 2           
02C6: 4404  pushb 4           
02C7: 4502  pushReg 2         ; the register 2
02C8: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
02C9: 4C02  addSP 2           
02CA: 4200  pushRetOrPos 0    
02CB: 4A02  popBPNeg 2        ; the frame
02CC: 4400  pushb 0           
02CD: 4405  pushb 5           
02CE: 4501  pushReg 1         ; the register 1
02CF: 4E13  sysCall 19        ; olol_getCharacterStat(?, 5, 0) [the id 19]
02D0: 4C03  addSP 3           
02D1: 4200  pushRetOrPos 0    
02D2: 4400  pushb 0           
02D3: 4406  pushb 6           
02D4: 4501  pushReg 1         ; the register 1
02D5: 4E13  sysCall 19        ; olol_getCharacterStat(?, 6, 0) [the id 19]
02D6: 4C03  addSP 3           
02D7: 4200  pushRetOrPos 0    
02D8: 5104  eval 4            ; the operation 4
02D9: 4400  pushb 0           
02DA: 4400  pushb 0           
02DB: 4501  pushReg 1         ; the register 1
02DC: 4E13  sysCall 19        ; olol_getCharacterStat(?, 0, 0) [the id 19]
02DD: 4C03  addSP 3           
02DE: 4200  pushRetOrPos 0    
02DF: 4401  pushb 1           
02E0: 4407  pushb 7           
02E1: 510D  eval 13           ; the operation 13
02E2: 510E  eval 14           ; the operation 14
02E3: 4400  pushb 0           
02E4: 5103  eval 3            ; the operation 3
02E5: 4602  pushBPNeg 2       ; the frame
02E6: 2300  push.w 218        
02E7: 00DA  .word 218
02E8: 5102  eval 2            ; the operation 2
02E9: 5100  eval 0            ; the operation 0
02EA: 5101  eval 1            ; the operation 1
02EB: 2F00  ifNotJmp.w L032F  ; the jump to L032F if the value is false
02EC: 832F  .word 33583
02ED: 4602  pushBPNeg 2       ; the frame
02EE: 2300  push.w 216        
02EF: 00D8  .word 216
02F0: 5102  eval 2            ; the operation 2
02F1: 2F00  ifNotJmp.w L02F6  ; the jump to L02F6 if the value is false
02F2: 82F6  .word 33526
02F3: 446A  pushb 106         
02F4: 4E57  sysCall 87        ; olol_playSoundEffect(106) [the id 87]
02F5: 4C01  addSP 1           
L02F6:
02F6: 4400  pushb 0           
02F7: 440C  pushb 12          
02F8: 4502  pushReg 2         ; the register 2
02F9: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
02FA: 4C02  addSP 2           
02FB: 4200  pushRetOrPos 0    
02FC: 440B  pushb 11          
02FD: 4502  pushReg 2         ; the register 2
02FE: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
02FF: 4C02  addSP 2           
0300: 4200  pushRetOrPos 0    
0301: 4E03  sysCall 3         ; olol_rollDice(?, ?) [the id 3]
0302: 4C03  addSP 3           
0303: 4200  pushRetOrPos 0    
0304: 4A01  popBPNeg 1        ; the frame
0305: 4602  pushBPNeg 2       ; the frame
0306: 2300  push.w 218        
0307: 00DA  .word 218
0308: 5102  eval 2            ; the operation 2
0309: 2F00  ifNotJmp.w L0327  ; the jump to L0327 if the value is false
030A: 8327  .word 33575
030B: 4400  pushb 0           
030C: 4400  pushb 0           
030D: 4501  pushReg 1         ; the register 1
030E: 4E13  sysCall 19        ; olol_getCharacterStat(?, 0, 0) [the id 19]
030F: 4C03  addSP 3           
0310: 4200  pushRetOrPos 0    
0311: 4401  pushb 1           
0312: 4407  pushb 7           
0313: 510D  eval 13           ; the operation 13
0314: 510E  eval 14           ; the operation 14
0315: 4400  pushb 0           
0316: 5103  eval 3            ; the operation 3
0317: 2F00  ifNotJmp.w L0327  ; the jump to L0327 if the value is false
0318: 8327  .word 33575
0319: 446A  pushb 106         
031A: 4E57  sysCall 87        ; olol_playSoundEffect(106) [the id 87]
031B: 4C01  addSP 1           
031C: 4404  pushb 4           
031D: 4404  pushb 4           
031E: 4501  pushReg 1         ; the register 1
031F: 4E73  sysCall 115       ; olol_removeCharacterEffects(?, 4 Lora, 4 Lora) [the id 115]
0320: 4C03  addSP 3           
0321: 44FF  pushb -1          
0322: 2300  push.w 16470      
0323: 4056  .word 16470
0324: 4400  pushb 0           
0325: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
0326: 4C03  addSP 3           
L0327:
0327: 4400  pushb 0           
0328: 4401  pushb 1           
0329: 4601  pushBPNeg 1       ; the frame
032A: 4501  pushReg 1         ; the register 1
032B: 4E61  sysCall 97        ; olol_healCharacter(?, ?, 1, 0) [the id 97]
032C: 4C04  addSP 4           
032D: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
032E: 8335  jmp L0335         ; the jump
L032F:
032F: 44FF  pushb -1          
0330: 2300  push.w 16984      
0331: 4258  .word 16984
0332: 4402  pushb 2           
0333: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
0334: 4C03  addSP 3           
L0335:
0335: 4C02  addSP 2           
0336: 4801  popRetOrPos 1     
0337: 8000  .word 32768         ; the mask of the trigger of the function 5
=== the function 5: the descriptor 0x8000 at the word 823, the code at 824
L0338:
0338: 4D01  subSP 1           
0339: 440F  pushb 15          
033A: 4502  pushReg 2         ; the register 2
033B: 4E12  sysCall 18        ; olol_getItemPara(?, 15) [the id 18]
033C: 4C02  addSP 2           
033D: 4200  pushRetOrPos 0    
033E: 4A01  popBPNeg 1        ; the frame
033F: 4601  pushBPNeg 1       ; the frame
0340: 5000  negate 0          
0341: 2F00  ifNotJmp.w L0349  ; the jump to L0349 if the value is false
0342: 8349  .word 33609
0343: 440B  pushb 11          
0344: 4502  pushReg 2         ; the register 2
0345: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
0346: 4C02  addSP 2           
0347: 4200  pushRetOrPos 0    
0348: 4A01  popBPNeg 1        ; the frame
L0349:
0349: 4402  pushb 2           
034A: 440C  pushb 12          
034B: 4502  pushReg 2         ; the register 2
034C: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
034D: 4C02  addSP 2           
034E: 4200  pushRetOrPos 0    
034F: 4601  pushBPNeg 1       ; the frame
0350: 4503  pushReg 3         ; the register 3
0351: 44FF  pushb -1          
0352: 4E71  sysCall 113       ; olol_calcInflictableDamagePerItem(-1, ?, ?, ?, 2) [the id 113]
0353: 4C05  addSP 5           
0354: 4200  pushRetOrPos 0    
0355: 4A01  popBPNeg 1        ; the frame
0356: 4601  pushBPNeg 1       ; the frame
0357: 4E6D  sysCall 109       ; olol_getInflictedDamage(?) [the id 109]
0358: 4C01  addSP 1           
0359: 4200  pushRetOrPos 0    
035A: 4A01  popBPNeg 1        ; the frame
035B: 4503  pushReg 3         ; the register 3
035C: 2300  push.w 32768      
035D: 8000  .word 32768
035E: 510E  eval 14           ; the operation 14
035F: 4400  pushb 0           
0360: 5102  eval 2            ; the operation 2
0361: 2F00  ifNotJmp.w L0366  ; the jump to L0366 if the value is false
0362: 8366  .word 33638
0363: 4401  pushb 1           
0364: 4EB0  sysCall -80       ; olol_paletteFlash(1) [the id 176]
0365: 4C01  addSP 1           
L0366:
0366: 4404  pushb 4           
0367: 4401  pushb 1           
0368: 4407  pushb 7           
0369: 510D  eval 13           ; the operation 13
036A: 510F  eval 15           ; the operation 15
036B: 4402  pushb 2           
036C: 4501  pushReg 1         ; the register 1
036D: 4601  pushBPNeg 1       ; the frame
036E: 4503  pushReg 3         ; the register 3
036F: 4E41  sysCall 65        ; olol_inflictDamage(?, ?, ?, 2, ?) [the id 65]
0370: 4C05  addSP 5           
0371: 4C01  addSP 1           
0372: 4801  popRetOrPos 1     
0373: 0400  .word 1024          ; the mask of the trigger of the function 8
=== the function 8: the descriptor 0x0400 at the word 883, the code at 884
L0374:
0374: 4D01  subSP 1           
0375: 2300  push.w 251        
0376: 00FB  .word 251
0377: 4E08  sysCall 8         ; olol_testGameFlag(251) [the id 8]
0378: 4C01  addSP 1           
0379: 4200  pushRetOrPos 0    
037A: 4400  pushb 0           
037B: 5103  eval 3            ; the operation 3
037C: 2F00  ifNotJmp.w L03A8  ; the jump to L03A8 if the value is false
037D: 83A8  .word 33704
037E: 4400  pushb 0           
037F: 4409  pushb 9           
0380: 4E2F  sysCall 47        ; olol_getGlobalVar(9, 0) [the id 47]
0381: 4C02  addSP 2           
0382: 4200  pushRetOrPos 0    
0383: 4464  pushb 100         
0384: 5108  eval 8            ; the operation 8
0385: 2300  push.w 200        
0386: 00C8  .word 200
0387: 5106  eval 6            ; the operation 6
0388: 2F00  ifNotJmp.w L0391  ; the jump to L0391 if the value is false
0389: 8391  .word 33681
038A: 44FF  pushb -1          
038B: 2300  push.w 16481      
038C: 4061  .word 16481
038D: 4400  pushb 0           
038E: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
038F: 4C03  addSP 3           
0390: 83A7  jmp L03A7         ; the jump
L0391:
0391: 44FF  pushb -1          
0392: 2300  push.w 16482      
0393: 4062  .word 16482
0394: 4400  pushb 0           
0395: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
0396: 4C03  addSP 3           
0397: 4400  pushb 0           
0398: 4409  pushb 9           
0399: 4E2F  sysCall 47        ; olol_getGlobalVar(9, 0) [the id 47]
039A: 4C02  addSP 2           
039B: 4200  pushRetOrPos 0    
039C: 4464  pushb 100         
039D: 5108  eval 8            ; the operation 8
039E: 4400  pushb 0           
039F: 4409  pushb 9           
03A0: 4E30  sysCall 48        ; olol_setGlobalVar(9, 0, ?) [the id 48]
03A1: 4C03  addSP 3           
03A2: 2300  push.w 181        
03A3: 00B5  .word 181
03A4: 4E57  sysCall 87        ; olol_playSoundEffect(181) [the id 87]
03A5: 4C01  addSP 1           
03A6: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
L03A7:
03A7: 83AE  jmp L03AE         ; the jump
L03A8:
03A8: 44FF  pushb -1          
03A9: 2300  push.w 16483      
03AA: 4063  .word 16483
03AB: 4402  pushb 2           
03AC: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
03AD: 4C03  addSP 3           
L03AE:
03AE: 4C01  addSP 1           
03AF: 4801  popRetOrPos 1     
03B0: 0400  .word 1024          ; the mask of the trigger of the function 9
=== the function 9: the descriptor 0x0400 at the word 944, the code at 945
L03B1:
03B1: 4D03  subSP 3           
03B2: 440F  pushb 15          
03B3: 4502  pushReg 2         ; the register 2
03B4: 4E12  sysCall 18        ; olol_getItemPara(?, 15) [the id 18]
03B5: 4C02  addSP 2           
03B6: 4200  pushRetOrPos 0    
03B7: 4A01  popBPNeg 1        ; the frame
03B8: 4405  pushb 5           
03B9: 4502  pushReg 2         ; the register 2
03BA: 4E12  sysCall 18        ; olol_getItemPara(?, 5) [the id 18]
03BB: 4C02  addSP 2           
03BC: 4200  pushRetOrPos 0    
03BD: 4A02  popBPNeg 2        ; the frame
03BE: 4601  pushBPNeg 1       ; the frame
03BF: 4401  pushb 1           
03C0: 5102  eval 2            ; the operation 2
03C1: 2F00  ifNotJmp.w L03C7  ; the jump to L03C7 if the value is false
03C2: 83C7  .word 33735
03C3: 2300  push.w 16453      
03C4: 4045  .word 16453
03C5: 4A03  popBPNeg 3        ; the frame
03C6: 83CA  jmp L03CA         ; the jump
L03C7:
03C7: 2300  push.w 16454      
03C8: 4046  .word 16454
03C9: 4A03  popBPNeg 3        ; the frame
L03CA:
03CA: 4602  pushBPNeg 2       ; the frame
03CB: 4401  pushb 1           
03CC: 440D  pushb 13          
03CD: 510D  eval 13           ; the operation 13
03CE: 510E  eval 14           ; the operation 14
03CF: 2F00  ifNotJmp.w L03DD  ; the jump to L03DD if the value is false
03D0: 83DD  .word 33757
03D1: 2300  push.w 16757      
03D2: 4175  .word 16757
03D3: 4400  pushb 0           
03D4: 4400  pushb 0           
03D5: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 16757) [the id 94]
03D6: 4C03  addSP 3           
03D7: 4601  pushBPNeg 1       ; the frame
03D8: 2300  push.w 32767      
03D9: 7FFF  .word 32767
03DA: 510E  eval 14           ; the operation 14
03DB: 4A01  popBPNeg 1        ; the frame
03DC: 83EA  jmp L03EA         ; the jump
L03DD:
03DD: 4401  pushb 1           
03DE: 4401  pushb 1           
03DF: 4603  pushBPNeg 3       ; the frame
03E0: 4EBB  sysCall -69       ; olol_characterSays(?, 1, 1) [the id 187]
03E1: 4C03  addSP 3           
03E2: 4601  pushBPNeg 1       ; the frame
03E3: 44FF  pushb -1          
03E4: 4603  pushBPNeg 3       ; the frame
03E5: 4400  pushb 0           
03E6: 4404  pushb 4           
03E7: 510F  eval 15           ; the operation 15
03E8: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
03E9: 4C04  addSP 4           
L03EA:
03EA: 4601  pushBPNeg 1       ; the frame
03EB: 4E46  sysCall 70        ; olol_giveTakeMoney(?) [the id 70]
03EC: 4C01  addSP 1           
03ED: 4502  pushReg 2         ; the register 2
03EE: 4E70  sysCall 112       ; olol_deleteLevelItem(?) [the id 112]
03EF: 4C01  addSP 1           
03F0: 4C03  addSP 3           
03F1: 4801  popRetOrPos 1     
03F2: 0400  .word 1024          ; the mask of the trigger of the function 10
=== the function 10: the descriptor 0x0400 at the word 1010, the code at 1011
L03F3:
03F3: 4401  pushb 1           
03F4: 2300  push.w 251        
03F5: 00FB  .word 251
03F6: 4E07  sysCall 7         ; olol_setGameFlag(251, 1) [the id 7]
03F7: 4C02  addSP 2           
03F8: 4464  pushb 100         
03F9: 4400  pushb 0           
03FA: 4409  pushb 9           
03FB: 4E30  sysCall 48        ; olol_setGlobalVar(9, 0, 100) [the id 48]
03FC: 4C03  addSP 3           
03FD: 4E3B  sysCall 59        ; olol_redrawPlayfield() [the id 59]
03FE: 2300  push.w 16484      
03FF: 4064  .word 16484
0400: 4400  pushb 0           
0401: 4400  pushb 0           
0402: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 16484) [the id 94]
0403: 4C03  addSP 3           
0404: 4502  pushReg 2         ; the register 2
0405: 4E70  sysCall 112       ; olol_deleteLevelItem(?) [the id 112]
0406: 4C01  addSP 1           
0407: 4801  popRetOrPos 1     
0408: 0400  .word 1024          ; the mask of the trigger of the function 11
=== the function 11: the descriptor 0x0400 at the word 1032, the code at 1033
L0409:
0409: 4D02  subSP 2           
040A: 440B  pushb 11          
040B: 4502  pushReg 2         ; the register 2
040C: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
040D: 4C02  addSP 2           
040E: 4200  pushRetOrPos 0    
040F: 4A02  popBPNeg 2        ; the frame
0410: 4400  pushb 0           
0411: 440C  pushb 12          
0412: 4502  pushReg 2         ; the register 2
0413: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
0414: 4C02  addSP 2           
0415: 4200  pushRetOrPos 0    
0416: 4602  pushBPNeg 2       ; the frame
0417: 4E0F  sysCall 15        ; olol_makeItem(?, ?, 0) [the id 15]
0418: 4C03  addSP 3           
0419: 4200  pushRetOrPos 0    
041A: 4A01  popBPNeg 1        ; the frame
041B: 4601  pushBPNeg 1       ; the frame
041C: 44FF  pushb -1          
041D: 5103  eval 3            ; the operation 3
041E: 2F00  ifNotJmp.w L0483  ; the jump to L0483 if the value is false
041F: 8483  .word 33923
0420: 4602  pushBPNeg 2       ; the frame
0421: 4404  pushb 4           
0422: 5102  eval 2            ; the operation 2
0423: 2F00  ifNotJmp.w L0429  ; the jump to L0429 if the value is false
0424: 8429  .word 33833
0425: 4443  pushb 67          
0426: 4E57  sysCall 87        ; olol_playSoundEffect(67) [the id 87]
0427: 4C01  addSP 1           
0428: 8435  jmp L0435         ; the jump
L0429:
0429: 4602  pushBPNeg 2       ; the frame
042A: 4402  pushb 2           
042B: 5102  eval 2            ; the operation 2
042C: 2F00  ifNotJmp.w L0432  ; the jump to L0432 if the value is false
042D: 8432  .word 33842
042E: 4442  pushb 66          
042F: 4E57  sysCall 87        ; olol_playSoundEffect(66) [the id 87]
0430: 4C01  addSP 1           
0431: 8435  jmp L0435         ; the jump
L0432:
0432: 4441  pushb 65          
0433: 4E57  sysCall 87        ; olol_playSoundEffect(65) [the id 87]
0434: 4C01  addSP 1           
L0435:
0435: 4404  pushb 4           
0436: 4502  pushReg 2         ; the register 2
0437: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
0438: 4C02  addSP 2           
0439: 4200  pushRetOrPos 0    
043A: 4424  pushb 36          
043B: 5102  eval 2            ; the operation 2
043C: 2F00  ifNotJmp.w L0471  ; the jump to L0471 if the value is false
043D: 8471  .word 33905
043E: 4501  pushReg 1         ; the register 1
043F: 44FF  pushb -1          
0440: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
0441: 4200  pushRetOrPos 0    
0442: 440A  pushb 10          
0443: 2300  push.w 224        
0444: 00E0  .word 224
0445: 4420  pushb 32          
0446: 4400  pushb 0           
0447: 4400  pushb 0           
0448: 4E2F  sysCall 47        ; olol_getGlobalVar(0, 0) [the id 47]
0449: 4C02  addSP 2           
044A: 4200  pushRetOrPos 0    
044B: 4601  pushBPNeg 1       ; the frame
044C: 4401  pushb 1           
044D: 4E72  sysCall 114       ; olol_distanceAttack(1, ?, ?, 32, 224, 10, ?, -1, ?) [the id 114]
044E: 4C09  addSP 9           
044F: 4400  pushb 0           
0450: 440C  pushb 12          
0451: 4502  pushReg 2         ; the register 2
0452: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
0453: 4C02  addSP 2           
0454: 4200  pushRetOrPos 0    
0455: 4602  pushBPNeg 2       ; the frame
0456: 4E0F  sysCall 15        ; olol_makeItem(?, ?, 0) [the id 15]
0457: 4C03  addSP 3           
0458: 4200  pushRetOrPos 0    
0459: 4A01  popBPNeg 1        ; the frame
045A: 4601  pushBPNeg 1       ; the frame
045B: 44FF  pushb -1          
045C: 5103  eval 3            ; the operation 3
045D: 2F00  ifNotJmp.w L0470  ; the jump to L0470 if the value is false
045E: 8470  .word 33904
045F: 4501  pushReg 1         ; the register 1
0460: 44FF  pushb -1          
0461: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
0462: 4200  pushRetOrPos 0    
0463: 440A  pushb 10          
0464: 4420  pushb 32          
0465: 2300  push.w 224        
0466: 00E0  .word 224
0467: 4400  pushb 0           
0468: 4400  pushb 0           
0469: 4E2F  sysCall 47        ; olol_getGlobalVar(0, 0) [the id 47]
046A: 4C02  addSP 2           
046B: 4200  pushRetOrPos 0    
046C: 4601  pushBPNeg 1       ; the frame
046D: 4401  pushb 1           
046E: 4E72  sysCall 114       ; olol_distanceAttack(1, ?, ?, 224, 32, 10, ?, -1, ?) [the id 114]
046F: 4C09  addSP 9           
L0470:
0470: 8483  jmp L0483         ; the jump
L0471:
0471: 4501  pushReg 1         ; the register 1
0472: 44FF  pushb -1          
0473: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
0474: 4200  pushRetOrPos 0    
0475: 440A  pushb 10          
0476: 2300  push.w 128        
0477: 0080  .word 128
0478: 2300  push.w 128        
0479: 0080  .word 128
047A: 4400  pushb 0           
047B: 4400  pushb 0           
047C: 4E2F  sysCall 47        ; olol_getGlobalVar(0, 0) [the id 47]
047D: 4C02  addSP 2           
047E: 4200  pushRetOrPos 0    
047F: 4601  pushBPNeg 1       ; the frame
0480: 4401  pushb 1           
0481: 4E72  sysCall 114       ; olol_distanceAttack(1, ?, ?, 128, 128, 10, ?, -1, ?) [the id 114]
0482: 4C09  addSP 9           
L0483:
0483: 4C02  addSP 2           
0484: 4801  popRetOrPos 1     
0485: 0400  .word 1024          ; the mask of the trigger of the function 12
=== the function 12: the descriptor 0x0400 at the word 1157, the code at 1158
L0486:
0486: 4D02  subSP 2           
0487: 4400  pushb 0           
0488: 4400  pushb 0           
0489: 4408  pushb 8           
048A: 4E30  sysCall 48        ; olol_setGlobalVar(8, 0, 0) [the id 48]
048B: 4C03  addSP 3           
048C: 4402  pushb 2           
048D: 4400  pushb 0           
048E: 4E29  sysCall 41        ; olol_loadBitmap(0 "b'SCROLL.CPS'", 2) [the id 41]
048F: 4C02  addSP 2           
0490: 4E39  sysCall 57        ; olol_fadeClearSceneWindow() [the id 57]
0491: 4400  pushb 0           
0492: 4402  pushb 2           
0493: 4478  pushb 120         
0494: 4400  pushb 0           
0495: 5109  eval 9            ; the operation 9
0496: 2300  push.w 288        
0497: 0120  .word 288
0498: 4470  pushb 112         
0499: 5109  eval 9            ; the operation 9
049A: 4400  pushb 0           
049B: 4470  pushb 112         
049C: 4400  pushb 0           
049D: 4400  pushb 0           
049E: 4E37  sysCall 55        ; olol_copyRegion(0, 0, 112, 0, ?, ?, 2, 0) [the id 55]
049F: 4C08  addSP 8           
04A0: 4400  pushb 0           
04A1: 4411  pushb 17          
04A2: 4502  pushReg 2         ; the register 2
04A3: 4E12  sysCall 18        ; olol_getItemPara(?, 17) [the id 18]
04A4: 4C02  addSP 2           
04A5: 4200  pushRetOrPos 0    
04A6: 4402  pushb 2           
04A7: 440F  pushb 15          
04A8: 4E82  sysCall -126      ; olol_printWindowText(15, 2, ?) [the id 130]
04A9: 4C04  addSP 4           
04AA: 4411  pushb 17          
04AB: 4502  pushReg 2         ; the register 2
04AC: 4E12  sysCall 18        ; olol_getItemPara(?, 17) [the id 18]
04AD: 4C02  addSP 2           
04AE: 4200  pushRetOrPos 0    
04AF: 4A01  popBPNeg 1        ; the frame
04B0: 4400  pushb 0           
04B1: 440F  pushb 15          
04B2: 4501  pushReg 1         ; the register 1
04B3: 4E13  sysCall 19        ; olol_getCharacterStat(?, 15, 0) [the id 19]
04B4: 4C03  addSP 3           
04B5: 4200  pushRetOrPos 0    
04B6: 4A02  popBPNeg 2        ; the frame
04B7: 4601  pushBPNeg 1       ; the frame
04B8: 2300  push.w 16500      
04B9: 4074  .word 16500
04BA: 5102  eval 2            ; the operation 2
04BB: 2F00  ifNotJmp.w L04C3  ; the jump to L04C3 if the value is false
04BC: 84C3  .word 33987
04BD: 4401  pushb 1           
04BE: 4403  pushb 3           
04BF: 4601  pushBPNeg 1       ; the frame
04C0: 4EBB  sysCall -69       ; olol_characterSays(?, 3 Baccata, 1) [the id 187]
04C1: 4C03  addSP 3           
04C2: 84E6  jmp L04E6         ; the jump
L04C3:
04C3: 4601  pushBPNeg 1       ; the frame
04C4: 2300  push.w 16758      
04C5: 4176  .word 16758
04C6: 5102  eval 2            ; the operation 2
04C7: 4602  pushBPNeg 2       ; the frame
04C8: 4406  pushb 6           
04C9: 5103  eval 3            ; the operation 3
04CA: 5100  eval 0            ; the operation 0
04CB: 4601  pushBPNeg 1       ; the frame
04CC: 2300  push.w 16486      
04CD: 4066  .word 16486
04CE: 5102  eval 2            ; the operation 2
04CF: 5101  eval 1            ; the operation 1
04D0: 4601  pushBPNeg 1       ; the frame
04D1: 2300  push.w 16982      
04D2: 4256  .word 16982
04D3: 5102  eval 2            ; the operation 2
04D4: 4602  pushBPNeg 2       ; the frame
04D5: 4404  pushb 4           
04D6: 5102  eval 2            ; the operation 2
04D7: 5100  eval 0            ; the operation 0
04D8: 5101  eval 1            ; the operation 1
04D9: 2F00  ifNotJmp.w L04E1  ; the jump to L04E1 if the value is false
04DA: 84E1  .word 34017
04DB: 4401  pushb 1           
04DC: 4400  pushb 0           
04DD: 4601  pushBPNeg 1       ; the frame
04DE: 4EBB  sysCall -69       ; olol_characterSays(?, 0, 1) [the id 187]
04DF: 4C03  addSP 3           
04E0: 84E6  jmp L04E6         ; the jump
L04E1:
04E1: 4401  pushb 1           
04E2: 4602  pushBPNeg 2       ; the frame
04E3: 4601  pushBPNeg 1       ; the frame
04E4: 4EBB  sysCall -69       ; olol_characterSays(?, ?, 1) [the id 187]
04E5: 4C03  addSP 3           
L04E6:
04E6: 4E3A  sysCall 58        ; olol_fadeSequencePalette() [the id 58]
L04E7:
04E7: 4400  pushb 0           
04E8: 4E81  sysCall -127      ; olol_triggerEventOnMouseButtonClick(0) [the id 129]
04E9: 4C01  addSP 1           
04EA: 4200  pushRetOrPos 0    
04EB: 5000  negate 0          
04EC: 2F00  ifNotJmp.w L04F0  ; the jump to L04F0 if the value is false
04ED: 84F0  .word 34032
04EE: 4E5F  sysCall 95        ; olol_update() [the id 95]
04EF: 84E7  jmp L04E7         ; the jump
L04F0:
04F0: 44FF  pushb -1          
04F1: 44FF  pushb -1          
04F2: 44FF  pushb -1          
04F3: 4EBB  sysCall -69       ; olol_characterSays(-1, -1 Michael, -1 Michael) [the id 187]
04F4: 4C03  addSP 3           
04F5: 4E39  sysCall 57        ; olol_fadeClearSceneWindow() [the id 57]
04F6: 4400  pushb 0           
04F7: 4400  pushb 0           
04F8: 4408  pushb 8           
04F9: 4E30  sysCall 48        ; olol_setGlobalVar(8, 0, 0) [the id 48]
04FA: 4C03  addSP 3           
04FB: 4E3B  sysCall 59        ; olol_redrawPlayfield() [the id 59]
04FC: 4C02  addSP 2           
04FD: 4801  popRetOrPos 1     
04FE: 0400  .word 1024          ; the mask of the trigger of the function 13
=== the function 13: the descriptor 0x0400 at the word 1278, the code at 1279
L04FF:
04FF: 2300  push.w 16487      
0500: 4067  .word 16487
0501: 4400  pushb 0           
0502: 4400  pushb 0           
0503: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(0, 0, 16487) [the id 94]
0504: 4C03  addSP 3           
0505: 4502  pushReg 2         ; the register 2
0506: 4E70  sysCall 112       ; olol_deleteLevelItem(?) [the id 112]
0507: 4C01  addSP 1           
0508: 4801  popRetOrPos 1     
0509: 0400  .word 1024          ; the mask of the trigger of the function 14
=== the function 14: the descriptor 0x0400 at the word 1289, the code at 1290
L050A:
050A: 4E25  sysCall 37        ; o1_hideMouse() [the id 37]
050B: 4501  pushReg 1         ; the register 1
050C: 440B  pushb 11          
050D: 4502  pushReg 2         ; the register 2
050E: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
050F: 4C02  addSP 2           
0510: 4200  pushRetOrPos 0    
0511: 4E78  sysCall 120       ; olol_addSpellToScroll(?, ?) [the id 120]
0512: 4C02  addSP 2           
0513: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
0514: 4E26  sysCall 38        ; o1_showMouse() [the id 38]
0515: 4801  popRetOrPos 1     
0516: 0400  .word 1024          ; the mask of the trigger of the function 15
=== the function 15: the descriptor 0x0400 at the word 1302, the code at 1303
L0517:
0517: 4D01  subSP 1           
0518: 4400  pushb 0           
0519: 4407  pushb 7           
051A: 4501  pushReg 1         ; the register 1
051B: 4E13  sysCall 19        ; olol_getCharacterStat(?, 7, 0) [the id 19]
051C: 4C03  addSP 3           
051D: 4200  pushRetOrPos 0    
051E: 4A01  popBPNeg 1        ; the frame
051F: 4601  pushBPNeg 1       ; the frame
0520: 4400  pushb 0           
0521: 5106  eval 6            ; the operation 6
0522: 2F00  ifNotJmp.w L0536  ; the jump to L0536 if the value is false
0523: 8536  .word 34102
0524: 4601  pushBPNeg 1       ; the frame
0525: 4401  pushb 1           
0526: 5109  eval 9            ; the operation 9
0527: 4400  pushb 0           
0528: 4407  pushb 7           
0529: 4501  pushReg 1         ; the register 1
052A: 4E14  sysCall 20        ; olol_setCharacterStat(?, 7, 0, ?) [the id 20]
052B: 4C04  addSP 4           
052C: 4401  pushb 1           
052D: 4401  pushb 1           
052E: 440B  pushb 11          
052F: 4502  pushReg 2         ; the register 2
0530: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
0531: 4C02  addSP 2           
0532: 4200  pushRetOrPos 0    
0533: 4501  pushReg 1         ; the register 1
0534: 4E61  sysCall 97        ; olol_healCharacter(?, ?, 1, 1) [the id 97]
0535: 4C04  addSP 4           
L0536:
0536: 4C01  addSP 1           
0537: 4801  popRetOrPos 1     
0538: 0400  .word 1024          ; the mask of the trigger of the function 17
=== the function 17: the descriptor 0x0400 at the word 1336, the code at 1337
L0539:
0539: 4400  pushb 0           
053A: 4400  pushb 0           
053B: 4408  pushb 8           
053C: 4E30  sysCall 48        ; olol_setGlobalVar(8, 0, 0) [the id 48]
053D: 4C03  addSP 3           
053E: 4402  pushb 2           
053F: 4400  pushb 0           
0540: 4E29  sysCall 41        ; olol_loadBitmap(0 "b'SCROLL.CPS'", 2) [the id 41]
0541: 4C02  addSP 2           
0542: 4E39  sysCall 57        ; olol_fadeClearSceneWindow() [the id 57]
0543: 4400  pushb 0           
0544: 4402  pushb 2           
0545: 4478  pushb 120         
0546: 4400  pushb 0           
0547: 5109  eval 9            ; the operation 9
0548: 2300  push.w 288        
0549: 0120  .word 288
054A: 4470  pushb 112         
054B: 5109  eval 9            ; the operation 9
054C: 4400  pushb 0           
054D: 4470  pushb 112         
054E: 4400  pushb 0           
054F: 4400  pushb 0           
0550: 4E37  sysCall 55        ; olol_copyRegion(0, 0, 112, 0, ?, ?, 2, 0) [the id 55]
0551: 4C08  addSP 8           
0552: 2300  push.w 16501      
0553: 4075  .word 16501
0554: 4402  pushb 2           
0555: 440F  pushb 15          
0556: 4E82  sysCall -126      ; olol_printWindowText(15, 2, 16501) [the id 130]
0557: 4C03  addSP 3           
0558: 2300  push.w 313        
0559: 0139  .word 313
055A: 4E08  sysCall 8         ; olol_testGameFlag(313) [the id 8]
055B: 4C01  addSP 1           
055C: 4200  pushRetOrPos 0    
055D: 2F00  ifNotJmp.w L0566  ; the jump to L0566 if the value is false
055E: 8566  .word 34150
055F: 2300  push.w 16502      
0560: 4076  .word 16502
0561: 4400  pushb 0           
0562: 440F  pushb 15          
0563: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16502) [the id 130]
0564: 4C03  addSP 3           
0565: 856C  jmp L056C         ; the jump
L0566:
0566: 2300  push.w 16509      
0567: 407D  .word 16509
0568: 4400  pushb 0           
0569: 440F  pushb 15          
056A: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16509) [the id 130]
056B: 4C03  addSP 3           
L056C:
056C: 2300  push.w 16503      
056D: 4077  .word 16503
056E: 4400  pushb 0           
056F: 440F  pushb 15          
0570: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16503) [the id 130]
0571: 4C03  addSP 3           
0572: 2300  push.w 314        
0573: 013A  .word 314
0574: 4E08  sysCall 8         ; olol_testGameFlag(314) [the id 8]
0575: 4C01  addSP 1           
0576: 4200  pushRetOrPos 0    
0577: 2F00  ifNotJmp.w L0580  ; the jump to L0580 if the value is false
0578: 8580  .word 34176
0579: 2300  push.w 16504      
057A: 4078  .word 16504
057B: 4400  pushb 0           
057C: 440F  pushb 15          
057D: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16504) [the id 130]
057E: 4C03  addSP 3           
057F: 8586  jmp L0586         ; the jump
L0580:
0580: 2300  push.w 16509      
0581: 407D  .word 16509
0582: 4400  pushb 0           
0583: 440F  pushb 15          
0584: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16509) [the id 130]
0585: 4C03  addSP 3           
L0586:
0586: 2300  push.w 16505      
0587: 4079  .word 16505
0588: 4400  pushb 0           
0589: 440F  pushb 15          
058A: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16505) [the id 130]
058B: 4C03  addSP 3           
058C: 2300  push.w 315        
058D: 013B  .word 315
058E: 4E08  sysCall 8         ; olol_testGameFlag(315) [the id 8]
058F: 4C01  addSP 1           
0590: 4200  pushRetOrPos 0    
0591: 2F00  ifNotJmp.w L059A  ; the jump to L059A if the value is false
0592: 859A  .word 34202
0593: 2300  push.w 16506      
0594: 407A  .word 16506
0595: 4400  pushb 0           
0596: 440F  pushb 15          
0597: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16506) [the id 130]
0598: 4C03  addSP 3           
0599: 85A0  jmp L05A0         ; the jump
L059A:
059A: 2300  push.w 16509      
059B: 407D  .word 16509
059C: 4400  pushb 0           
059D: 440F  pushb 15          
059E: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16509) [the id 130]
059F: 4C03  addSP 3           
L05A0:
05A0: 2300  push.w 16507      
05A1: 407B  .word 16507
05A2: 4400  pushb 0           
05A3: 440F  pushb 15          
05A4: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16507) [the id 130]
05A5: 4C03  addSP 3           
05A6: 2300  push.w 316        
05A7: 013C  .word 316
05A8: 4E08  sysCall 8         ; olol_testGameFlag(316) [the id 8]
05A9: 4C01  addSP 1           
05AA: 4200  pushRetOrPos 0    
05AB: 2F00  ifNotJmp.w L05B4  ; the jump to L05B4 if the value is false
05AC: 85B4  .word 34228
05AD: 2300  push.w 16508      
05AE: 407C  .word 16508
05AF: 4400  pushb 0           
05B0: 440F  pushb 15          
05B1: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16508) [the id 130]
05B2: 4C03  addSP 3           
05B3: 85BA  jmp L05BA         ; the jump
L05B4:
05B4: 2300  push.w 16509      
05B5: 407D  .word 16509
05B6: 4400  pushb 0           
05B7: 440F  pushb 15          
05B8: 4E82  sysCall -126      ; olol_printWindowText(15, 0, 16509) [the id 130]
05B9: 4C03  addSP 3           
L05BA:
05BA: 4E3A  sysCall 58        ; olol_fadeSequencePalette() [the id 58]
05BB: 4400  pushb 0           
05BC: 4400  pushb 0           
05BD: 2300  push.w 16501      
05BE: 4075  .word 16501
05BF: 4EBB  sysCall -69       ; olol_characterSays(16501, 0, 0) [the id 187]
05C0: 4C03  addSP 3           
L05C1:
05C1: 4400  pushb 0           
05C2: 4E81  sysCall -127      ; olol_triggerEventOnMouseButtonClick(0) [the id 129]
05C3: 4C01  addSP 1           
05C4: 4200  pushRetOrPos 0    
05C5: 5000  negate 0          
05C6: 2F00  ifNotJmp.w L05C9  ; the jump to L05C9 if the value is false
05C7: 85C9  .word 34249
05C8: 85C1  jmp L05C1         ; the jump
L05C9:
05C9: 44FF  pushb -1          
05CA: 44FF  pushb -1          
05CB: 44FF  pushb -1          
05CC: 4EBB  sysCall -69       ; olol_characterSays(-1, -1 Michael, -1 Michael) [the id 187]
05CD: 4C03  addSP 3           
05CE: 4E39  sysCall 57        ; olol_fadeClearSceneWindow() [the id 57]
05CF: 4400  pushb 0           
05D0: 4400  pushb 0           
05D1: 4408  pushb 8           
05D2: 4E30  sysCall 48        ; olol_setGlobalVar(8, 0, 0) [the id 48]
05D3: 4C03  addSP 3           
05D4: 4E3B  sysCall 59        ; olol_redrawPlayfield() [the id 59]
05D5: 4801  popRetOrPos 1     
05D6: 0400  .word 1024          ; the mask of the trigger of the function 18
=== the function 18: the descriptor 0x0400 at the word 1494, the code at 1495
L05D7:
05D7: 4D01  subSP 1           
05D8: 446A  pushb 106         
05D9: 4E57  sysCall 87        ; olol_playSoundEffect(106) [the id 87]
05DA: 4C01  addSP 1           
05DB: 4414  pushb 20          
05DC: 4E06  sysCall 6         ; olol_delay(20) [the id 6]
05DD: 4C01  addSP 1           
05DE: 440F  pushb 15          
05DF: 4502  pushReg 2         ; the register 2
05E0: 4E12  sysCall 18        ; olol_getItemPara(?, 15) [the id 18]
05E1: 4C02  addSP 2           
05E2: 4200  pushRetOrPos 0    
05E3: 4A01  popBPNeg 1        ; the frame
05E4: 4E25  sysCall 37        ; o1_hideMouse() [the id 37]
05E5: 4601  pushBPNeg 1       ; the frame
05E6: 4401  pushb 1           
05E7: 5109  eval 9            ; the operation 9
05E8: 4A01  popBPNeg 1        ; the frame
05E9: 4501  pushReg 1         ; the register 1
05EA: 4601  pushBPNeg 1       ; the frame
05EB: 4EAA  sysCall -86       ; olol_drinkBezelCup(?, ?) [the id 170]
05EC: 4C02  addSP 2           
05ED: 4400  pushb 0           
05EE: 4406  pushb 6           
05EF: 4501  pushReg 1         ; the register 1
05F0: 4E13  sysCall 19        ; olol_getCharacterStat(?, 6, 0) [the id 19]
05F1: 4C03  addSP 3           
05F2: 4200  pushRetOrPos 0    
05F3: 4400  pushb 0           
05F4: 4405  pushb 5           
05F5: 4501  pushReg 1         ; the register 1
05F6: 4E14  sysCall 20        ; olol_setCharacterStat(?, 5, 0, ?) [the id 20]
05F7: 4C04  addSP 4           
05F8: 4601  pushBPNeg 1       ; the frame
05F9: 4400  pushb 0           
05FA: 5102  eval 2            ; the operation 2
05FB: 2F00  ifNotJmp.w L05FF  ; the jump to L05FF if the value is false
05FC: 85FF  .word 34303
05FD: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
05FE: 8607  jmp L0607         ; the jump
L05FF:
05FF: 4601  pushBPNeg 1       ; the frame
0600: 440F  pushb 15          
0601: 4502  pushReg 2         ; the register 2
0602: 4EAB  sysCall -85       ; olol_changeItemTypeOrFlag(?, 15, ?) [the id 171]
0603: 4C03  addSP 3           
0604: 4502  pushReg 2         ; the register 2
0605: 4EA9  sysCall -87       ; olol_setHandItem(?) [the id 169]
0606: 4C01  addSP 1           
L0607:
0607: 4E26  sysCall 38        ; o1_showMouse() [the id 38]
0608: 4C01  addSP 1           
0609: 4801  popRetOrPos 1     
060A: 0400  .word 1024          ; the mask of the trigger of the function 19
=== the function 19: the descriptor 0x0400 at the word 1546, the code at 1547
L060B:
060B: 4D01  subSP 1           
060C: 4400  pushb 0           
060D: 4400  pushb 0           
060E: 4408  pushb 8           
060F: 4E30  sysCall 48        ; olol_setGlobalVar(8, 0, 0) [the id 48]
0610: 4C03  addSP 3           
0611: 4402  pushb 2           
0612: 4400  pushb 0           
0613: 4E29  sysCall 41        ; olol_loadBitmap(0 "b'SCROLL.CPS'", 2) [the id 41]
0614: 4C02  addSP 2           
0615: 4E39  sysCall 57        ; olol_fadeClearSceneWindow() [the id 57]
0616: 4400  pushb 0           
0617: 4402  pushb 2           
0618: 4478  pushb 120         
0619: 4400  pushb 0           
061A: 5109  eval 9            ; the operation 9
061B: 2300  push.w 288        
061C: 0120  .word 288
061D: 4470  pushb 112         
061E: 5109  eval 9            ; the operation 9
061F: 4400  pushb 0           
0620: 4470  pushb 112         
0621: 4400  pushb 0           
0622: 4400  pushb 0           
0623: 4E37  sysCall 55        ; olol_copyRegion(0, 0, 112, 0, ?, ?, 2, 0) [the id 55]
0624: 4C08  addSP 8           
0625: 4411  pushb 17          
0626: 4502  pushReg 2         ; the register 2
0627: 4E12  sysCall 18        ; olol_getItemPara(?, 17) [the id 18]
0628: 4C02  addSP 2           
0629: 4200  pushRetOrPos 0    
062A: 4402  pushb 2           
062B: 440F  pushb 15          
062C: 4E82  sysCall -126      ; olol_printWindowText(15, 2, ?) [the id 130]
062D: 4C03  addSP 3           
062E: 4401  pushb 1           
062F: 4400  pushb 0           
0630: 4411  pushb 17          
0631: 4502  pushReg 2         ; the register 2
0632: 4E12  sysCall 18        ; olol_getItemPara(?, 17) [the id 18]
0633: 4C02  addSP 2           
0634: 4200  pushRetOrPos 0    
0635: 4EBB  sysCall -69       ; olol_characterSays(?, 0, 1) [the id 187]
0636: 4C03  addSP 3           
0637: 4E3A  sysCall 58        ; olol_fadeSequencePalette() [the id 58]
L0638:
0638: 4400  pushb 0           
0639: 4E81  sysCall -127      ; olol_triggerEventOnMouseButtonClick(0) [the id 129]
063A: 4C01  addSP 1           
063B: 4200  pushRetOrPos 0    
063C: 5000  negate 0          
063D: 2F00  ifNotJmp.w L0641  ; the jump to L0641 if the value is false
063E: 8641  .word 34369
063F: 4E5F  sysCall 95        ; olol_update() [the id 95]
0640: 8638  jmp L0638         ; the jump
L0641:
0641: 44FF  pushb -1          
0642: 44FF  pushb -1          
0643: 44FF  pushb -1          
0644: 4EBB  sysCall -69       ; olol_characterSays(-1, -1 Michael, -1 Michael) [the id 187]
0645: 4C03  addSP 3           
0646: 4E39  sysCall 57        ; olol_fadeClearSceneWindow() [the id 57]
0647: 4400  pushb 0           
0648: 4400  pushb 0           
0649: 4408  pushb 8           
064A: 4E30  sysCall 48        ; olol_setGlobalVar(8, 0, 0) [the id 48]
064B: 4C03  addSP 3           
064C: 4E3B  sysCall 59        ; olol_redrawPlayfield() [the id 59]
064D: 2300  push.w 591        
064E: 024F  .word 591
064F: 4E08  sysCall 8         ; olol_testGameFlag(591) [the id 8]
0650: 4C01  addSP 1           
0651: 4200  pushRetOrPos 0    
0652: 4400  pushb 0           
0653: 5102  eval 2            ; the operation 2
0654: 2F00  ifNotJmp.w L0662  ; the jump to L0662 if the value is false
0655: 8662  .word 34402
0656: 4401  pushb 1           
0657: 2300  push.w 591        
0658: 024F  .word 591
0659: 4E07  sysCall 7         ; olol_setGameFlag(591, 1) [the id 7]
065A: 4C02  addSP 2           
065B: 4400  pushb 0           
065C: 2300  push.w 16836      
065D: 41C4  .word 16836
065E: 4400  pushb 0           
065F: 4403  pushb 3           
0660: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(3 Baccata, 0, 16836) [the id 94]
0661: 4C04  addSP 4           
L0662:
0662: 4C01  addSP 1           
0663: 4801  popRetOrPos 1     
0664: 0400  .word 1024          ; the mask of the trigger of the function 20
=== the function 20: the descriptor 0x0400 at the word 1636, the code at 1637
L0665:
0665: 4D02  subSP 2           
0666: 440B  pushb 11          
0667: 4502  pushReg 2         ; the register 2
0668: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
0669: 4C02  addSP 2           
066A: 4200  pushRetOrPos 0    
066B: 4A02  popBPNeg 2        ; the frame
066C: 4602  pushBPNeg 2       ; the frame
066D: 44FF  pushb -1          
066E: 5102  eval 2            ; the operation 2
066F: 2F00  ifNotJmp.w L067B  ; the jump to L067B if the value is false
0670: 867B  .word 34427
0671: 4402  pushb 2           
0672: 4401  pushb 1           
0673: 4501  pushReg 1         ; the register 1
0674: 2300  push.w 1000       
0675: 03E8  .word 1000
0676: 4503  pushReg 3         ; the register 3
0677: 4E41  sysCall 65        ; olol_inflictDamage(?, 1000, ?, 1, 2) [the id 65]
0678: 4C05  addSP 5           
0679: 4C02  addSP 2           
067A: 4801  popRetOrPos 1     
L067B:
067B: 440F  pushb 15          
067C: 4502  pushReg 2         ; the register 2
067D: 4E12  sysCall 18        ; olol_getItemPara(?, 15) [the id 18]
067E: 4C02  addSP 2           
067F: 4200  pushRetOrPos 0    
0680: 4A01  popBPNeg 1        ; the frame
0681: 4601  pushBPNeg 1       ; the frame
0682: 4401  pushb 1           
0683: 5109  eval 9            ; the operation 9
0684: 440F  pushb 15          
0685: 4502  pushReg 2         ; the register 2
0686: 4EAB  sysCall -85       ; olol_changeItemTypeOrFlag(?, 15, ?) [the id 171]
0687: 4C03  addSP 3           
0688: 4601  pushBPNeg 1       ; the frame
0689: 4401  pushb 1           
068A: 5109  eval 9            ; the operation 9
068B: 5000  negate 0          
068C: 2F00  ifNotJmp.w L068F  ; the jump to L068F if the value is false
068D: 868F  .word 34447
068E: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
L068F:
068F: 4601  pushBPNeg 1       ; the frame
0690: 4403  pushb 3           
0691: 5106  eval 6            ; the operation 6
0692: 2F00  ifNotJmp.w L0696  ; the jump to L0696 if the value is false
0693: 8696  .word 34454
0694: 4403  pushb 3           
0695: 4A01  popBPNeg 1        ; the frame
L0696:
0696: 4601  pushBPNeg 1       ; the frame
0697: 4602  pushBPNeg 2       ; the frame
0698: 44FF  pushb -1          
0699: 4501  pushReg 1         ; the register 1
069A: 5109  eval 9            ; the operation 9
069B: 4EAD  sysCall -83       ; olol_castSpell(?, ?, ?) [the id 173]
069C: 4C03  addSP 3           
069D: 4C02  addSP 2           
069E: 4801  popRetOrPos 1     
069F: 0400  .word 1024          ; the mask of the trigger of the function 21
=== the function 21: the descriptor 0x0400 at the word 1695, the code at 1696
L06A0:
06A0: 4404  pushb 4           
06A1: 4502  pushReg 2         ; the register 2
06A2: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
06A3: 4C02  addSP 2           
06A4: 4200  pushRetOrPos 0    
06A5: 4907  popReg 7          
06A6: 4507  pushReg 7         ; the register 7
06A7: 2300  push.w 264        
06A8: 0108  .word 264
06A9: 5102  eval 2            ; the operation 2
06AA: 2F00  ifNotJmp.w L06BF  ; the jump to L06BF if the value is false
06AB: 86BF  .word 34495
06AC: 4400  pushb 0           
06AD: 440C  pushb 12          
06AE: 44FF  pushb -1          
06AF: 4501  pushReg 1         ; the register 1
06B0: 5109  eval 9            ; the operation 9
06B1: 4EAD  sysCall -83       ; olol_castSpell(?, 12 Welcome to Gladstone Keep. King Richard awaits you in the throne room. , 0 Spark) [the id 173]
06B2: 4C03  addSP 3           
06B3: 4200  pushRetOrPos 0    
06B4: 2F00  ifNotJmp.w L06BE  ; the jump to L06BE if the value is false
06B5: 86BE  .word 34494
06B6: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
06B7: 4400  pushb 0           
06B8: 4400  pushb 0           
06B9: 2300  push.w 263        
06BA: 0107  .word 263
06BB: 4E49  sysCall 73        ; olol_createHandItem(263, 0, 0) [the id 73]
06BC: 4C03  addSP 3           
06BD: 4801  popRetOrPos 1     
L06BE:
06BE: 86E9  jmp L06E9         ; the jump
L06BF:
06BF: 4400  pushb 0           
06C0: 4407  pushb 7           
06C1: 4501  pushReg 1         ; the register 1
06C2: 4E13  sysCall 19        ; olol_getCharacterStat(?, 7, 0) [the id 19]
06C3: 4C03  addSP 3           
06C4: 4200  pushRetOrPos 0    
06C5: 4907  popReg 7          
06C6: 4507  pushReg 7         ; the register 7
06C7: 4419  pushb 25          
06C8: 5108  eval 8            ; the operation 8
06C9: 4907  popReg 7          
06CA: 4507  pushReg 7         ; the register 7
06CB: 4400  pushb 0           
06CC: 4408  pushb 8           
06CD: 4501  pushReg 1         ; the register 1
06CE: 4E13  sysCall 19        ; olol_getCharacterStat(?, 8, 0) [the id 19]
06CF: 4C03  addSP 3           
06D0: 4200  pushRetOrPos 0    
06D1: 5106  eval 6            ; the operation 6
06D2: 2F00  ifNotJmp.w L06DB  ; the jump to L06DB if the value is false
06D3: 86DB  .word 34523
06D4: 4400  pushb 0           
06D5: 4408  pushb 8           
06D6: 4501  pushReg 1         ; the register 1
06D7: 4E13  sysCall 19        ; olol_getCharacterStat(?, 8, 0) [the id 19]
06D8: 4C03  addSP 3           
06D9: 4200  pushRetOrPos 0    
06DA: 4907  popReg 7          
L06DB:
06DB: 4507  pushReg 7         ; the register 7
06DC: 4400  pushb 0           
06DD: 4407  pushb 7           
06DE: 4501  pushReg 1         ; the register 1
06DF: 4E14  sysCall 20        ; olol_setCharacterStat(?, 7, 0, ?) [the id 20]
06E0: 4C04  addSP 4           
06E1: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
06E2: 4400  pushb 0           
06E3: 4400  pushb 0           
06E4: 2300  push.w 264        
06E5: 0108  .word 264
06E6: 4E49  sysCall 73        ; olol_createHandItem(264, 0, 0) [the id 73]
06E7: 4C03  addSP 3           
06E8: 4801  popRetOrPos 1     
L06E9:
06E9: 4401  pushb 1           
06EA: 4400  pushb 0           
06EB: 440F  pushb 15          
06EC: 4501  pushReg 1         ; the register 1
06ED: 4E13  sysCall 19        ; olol_getCharacterStat(?, 15, 0) [the id 19]
06EE: 4C03  addSP 3           
06EF: 4200  pushRetOrPos 0    
06F0: 2300  push.w 16837      
06F1: 41C5  .word 16837
06F2: 4EBB  sysCall -69       ; olol_characterSays(16837, ?, 1) [the id 187]
06F3: 4C03  addSP 3           
06F4: 4200  pushRetOrPos 0    
06F5: 2F00  ifNotJmp.w L06FF  ; the jump to L06FF if the value is false
06F6: 86FF  .word 34559
06F7: 44FF  pushb -1          
06F8: 2300  push.w 16837      
06F9: 41C5  .word 16837
06FA: 4400  pushb 0           
06FB: 4404  pushb 4           
06FC: 510F  eval 15           ; the operation 15
06FD: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
06FE: 4C03  addSP 3           
L06FF:
06FF: 4801  popRetOrPos 1     
0700: 0400  .word 1024          ; the mask of the trigger of the function 22
=== the function 22: the descriptor 0x0400 at the word 1792, the code at 1793
L0701:
0701: 2300  push.w 193        
0702: 00C1  .word 193
0703: 4E57  sysCall 87        ; olol_playSoundEffect(193) [the id 87]
0704: 4C01  addSP 1           
0705: 4801  popRetOrPos 1     
0706: 8000  .word 32768         ; the mask of the trigger of the function 23
=== the function 23: the descriptor 0x8000 at the word 1798, the code at 1799
L0707:
0707: 4D01  subSP 1           
0708: 440F  pushb 15          
0709: 4502  pushReg 2         ; the register 2
070A: 4E12  sysCall 18        ; olol_getItemPara(?, 15) [the id 18]
070B: 4C02  addSP 2           
070C: 4200  pushRetOrPos 0    
070D: 4A01  popBPNeg 1        ; the frame
070E: 4601  pushBPNeg 1       ; the frame
070F: 5000  negate 0          
0710: 2F00  ifNotJmp.w L0718  ; the jump to L0718 if the value is false
0711: 8718  .word 34584
0712: 440B  pushb 11          
0713: 4502  pushReg 2         ; the register 2
0714: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
0715: 4C02  addSP 2           
0716: 4200  pushRetOrPos 0    
0717: 4A01  popBPNeg 1        ; the frame
L0718:
0718: 4402  pushb 2           
0719: 440C  pushb 12          
071A: 4502  pushReg 2         ; the register 2
071B: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
071C: 4C02  addSP 2           
071D: 4200  pushRetOrPos 0    
071E: 4601  pushBPNeg 1       ; the frame
071F: 4503  pushReg 3         ; the register 3
0720: 44FF  pushb -1          
0721: 4E71  sysCall 113       ; olol_calcInflictableDamagePerItem(-1, ?, ?, ?, 2) [the id 113]
0722: 4C05  addSP 5           
0723: 4200  pushRetOrPos 0    
0724: 4A01  popBPNeg 1        ; the frame
0725: 4601  pushBPNeg 1       ; the frame
0726: 4E6D  sysCall 109       ; olol_getInflictedDamage(?) [the id 109]
0727: 4C01  addSP 1           
0728: 4200  pushRetOrPos 0    
0729: 4A01  popBPNeg 1        ; the frame
072A: 4503  pushReg 3         ; the register 3
072B: 2300  push.w 32768      
072C: 8000  .word 32768
072D: 510E  eval 14           ; the operation 14
072E: 4400  pushb 0           
072F: 5102  eval 2            ; the operation 2
0730: 2F00  ifNotJmp.w L0735  ; the jump to L0735 if the value is false
0731: 8735  .word 34613
0732: 4407  pushb 7           
0733: 4EB0  sysCall -80       ; olol_paletteFlash(7) [the id 176]
0734: 4C01  addSP 1           
L0735:
0735: 4401  pushb 1           
0736: 4407  pushb 7           
0737: 510D  eval 13           ; the operation 13
0738: 4400  pushb 0           
0739: 4501  pushReg 1         ; the register 1
073A: 4601  pushBPNeg 1       ; the frame
073B: 4503  pushReg 3         ; the register 3
073C: 4E41  sysCall 65        ; olol_inflictDamage(?, ?, ?, 0, ?) [the id 65]
073D: 4C05  addSP 5           
073E: 4C01  addSP 1           
073F: 4801  popRetOrPos 1     
0740: 0400  .word 1024          ; the mask of the trigger of the function 24
=== the function 24: the descriptor 0x0400 at the word 1856, the code at 1857
L0741:
0741: 4D02  subSP 2           
0742: 440F  pushb 15          
0743: 4502  pushReg 2         ; the register 2
0744: 4E12  sysCall 18        ; olol_getItemPara(?, 15) [the id 18]
0745: 4C02  addSP 2           
0746: 4200  pushRetOrPos 0    
0747: 4A01  popBPNeg 1        ; the frame
0748: 4601  pushBPNeg 1       ; the frame
0749: 4400  pushb 0           
074A: 5102  eval 2            ; the operation 2
074B: 2F00  ifNotJmp.w L0753  ; the jump to L0753 if the value is false
074C: 8753  .word 34643
074D: 440C  pushb 12          
074E: 4502  pushReg 2         ; the register 2
074F: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
0750: 4C02  addSP 2           
0751: 4200  pushRetOrPos 0    
0752: 4A01  popBPNeg 1        ; the frame
L0753:
0753: 440B  pushb 11          
0754: 4502  pushReg 2         ; the register 2
0755: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
0756: 4C02  addSP 2           
0757: 4200  pushRetOrPos 0    
0758: 4A02  popBPNeg 2        ; the frame
0759: 4601  pushBPNeg 1       ; the frame
075A: 4602  pushBPNeg 2       ; the frame
075B: 44FF  pushb -1          
075C: 4501  pushReg 1         ; the register 1
075D: 5109  eval 9            ; the operation 9
075E: 4EAD  sysCall -83       ; olol_castSpell(?, ?, ?) [the id 173]
075F: 4C03  addSP 3           
0760: 4200  pushRetOrPos 0    
0761: 2F00  ifNotJmp.w L0764  ; the jump to L0764 if the value is false
0762: 8764  .word 34660
0763: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
L0764:
0764: 4C02  addSP 2           
0765: 4801  popRetOrPos 1     
0766: 0400  .word 1024          ; the mask of the trigger of the function 29
=== the function 29: the descriptor 0x0400 at the word 1894, the code at 1895
L0767:
0767: 4D01  subSP 1           
0768: 440B  pushb 11          
0769: 4502  pushReg 2         ; the register 2
076A: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
076B: 4C02  addSP 2           
076C: 4200  pushRetOrPos 0    
076D: 4A01  popBPNeg 1        ; the frame
076E: 4400  pushb 0           
076F: 4601  pushBPNeg 1       ; the frame
0770: 4501  pushReg 1         ; the register 1
0771: 4E54  sysCall 84        ; olol_checkMagic(?, ?, 0) [the id 84]
0772: 4C03  addSP 3           
0773: 4200  pushRetOrPos 0    
0774: 5000  negate 0          
0775: 2F00  ifNotJmp.w L077C  ; the jump to L077C if the value is false
0776: 877C  .word 34684
0777: 4400  pushb 0           
0778: 4601  pushBPNeg 1       ; the frame
0779: 4501  pushReg 1         ; the register 1
077A: 4EAD  sysCall -83       ; olol_castSpell(?, ?, 0 Spark) [the id 173]
077B: 4C03  addSP 3           
L077C:
077C: 4C01  addSP 1           
077D: 4801  popRetOrPos 1     
077E: 8000  .word 32768         ; the mask of the trigger of the function 25
=== the function 25: the descriptor 0x8000 at the word 1918, the code at 1919
L077F:
077F: 4D01  subSP 1           
0780: 440F  pushb 15          
0781: 4502  pushReg 2         ; the register 2
0782: 4E12  sysCall 18        ; olol_getItemPara(?, 15) [the id 18]
0783: 4C02  addSP 2           
0784: 4200  pushRetOrPos 0    
0785: 4A01  popBPNeg 1        ; the frame
0786: 4601  pushBPNeg 1       ; the frame
0787: 5000  negate 0          
0788: 2F00  ifNotJmp.w L0790  ; the jump to L0790 if the value is false
0789: 8790  .word 34704
078A: 440B  pushb 11          
078B: 4502  pushReg 2         ; the register 2
078C: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
078D: 4C02  addSP 2           
078E: 4200  pushRetOrPos 0    
078F: 4A01  popBPNeg 1        ; the frame
L0790:
0790: 4402  pushb 2           
0791: 440C  pushb 12          
0792: 4502  pushReg 2         ; the register 2
0793: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
0794: 4C02  addSP 2           
0795: 4200  pushRetOrPos 0    
0796: 4601  pushBPNeg 1       ; the frame
0797: 4503  pushReg 3         ; the register 3
0798: 44FF  pushb -1          
0799: 4E71  sysCall 113       ; olol_calcInflictableDamagePerItem(-1, ?, ?, ?, 2) [the id 113]
079A: 4C05  addSP 5           
079B: 4200  pushRetOrPos 0    
079C: 4A01  popBPNeg 1        ; the frame
079D: 4601  pushBPNeg 1       ; the frame
079E: 4E6D  sysCall 109       ; olol_getInflictedDamage(?) [the id 109]
079F: 4C01  addSP 1           
07A0: 4200  pushRetOrPos 0    
07A1: 4A01  popBPNeg 1        ; the frame
07A2: 4503  pushReg 3         ; the register 3
07A3: 2300  push.w 32768      
07A4: 8000  .word 32768
07A5: 510E  eval 14           ; the operation 14
07A6: 4400  pushb 0           
07A7: 5102  eval 2            ; the operation 2
07A8: 2F00  ifNotJmp.w L07AD  ; the jump to L07AD if the value is false
07A9: 87AD  .word 34733
07AA: 4402  pushb 2           
07AB: 4EB0  sysCall -80       ; olol_paletteFlash(2) [the id 176]
07AC: 4C01  addSP 1           
L07AD:
07AD: 4401  pushb 1           
07AE: 4407  pushb 7           
07AF: 510D  eval 13           ; the operation 13
07B0: 4400  pushb 0           
07B1: 4501  pushReg 1         ; the register 1
07B2: 4601  pushBPNeg 1       ; the frame
07B3: 4503  pushReg 3         ; the register 3
07B4: 4E41  sysCall 65        ; olol_inflictDamage(?, ?, ?, 0, ?) [the id 65]
07B5: 4C05  addSP 5           
07B6: 4C01  addSP 1           
07B7: 4801  popRetOrPos 1     
07B8: 8000  .word 32768         ; the mask of the trigger of the function 26
=== the function 26: the descriptor 0x8000 at the word 1976, the code at 1977
L07B9:
07B9: 4D01  subSP 1           
07BA: 440F  pushb 15          
07BB: 4502  pushReg 2         ; the register 2
07BC: 4E12  sysCall 18        ; olol_getItemPara(?, 15) [the id 18]
07BD: 4C02  addSP 2           
07BE: 4200  pushRetOrPos 0    
07BF: 4A01  popBPNeg 1        ; the frame
07C0: 4601  pushBPNeg 1       ; the frame
07C1: 5000  negate 0          
07C2: 2F00  ifNotJmp.w L07CA  ; the jump to L07CA if the value is false
07C3: 87CA  .word 34762
07C4: 440B  pushb 11          
07C5: 4502  pushReg 2         ; the register 2
07C6: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
07C7: 4C02  addSP 2           
07C8: 4200  pushRetOrPos 0    
07C9: 4A01  popBPNeg 1        ; the frame
L07CA:
07CA: 4402  pushb 2           
07CB: 440C  pushb 12          
07CC: 4502  pushReg 2         ; the register 2
07CD: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
07CE: 4C02  addSP 2           
07CF: 4200  pushRetOrPos 0    
07D0: 4601  pushBPNeg 1       ; the frame
07D1: 4503  pushReg 3         ; the register 3
07D2: 44FF  pushb -1          
07D3: 4E71  sysCall 113       ; olol_calcInflictableDamagePerItem(-1, ?, ?, ?, 2) [the id 113]
07D4: 4C05  addSP 5           
07D5: 4200  pushRetOrPos 0    
07D6: 4A01  popBPNeg 1        ; the frame
07D7: 4601  pushBPNeg 1       ; the frame
07D8: 4E6D  sysCall 109       ; olol_getInflictedDamage(?) [the id 109]
07D9: 4C01  addSP 1           
07DA: 4200  pushRetOrPos 0    
07DB: 4A01  popBPNeg 1        ; the frame
07DC: 4503  pushReg 3         ; the register 3
07DD: 2300  push.w 32768      
07DE: 8000  .word 32768
07DF: 510E  eval 14           ; the operation 14
07E0: 4400  pushb 0           
07E1: 5102  eval 2            ; the operation 2
07E2: 2F00  ifNotJmp.w L07E7  ; the jump to L07E7 if the value is false
07E3: 87E7  .word 34791
07E4: 4405  pushb 5           
07E5: 4EB0  sysCall -80       ; olol_paletteFlash(5) [the id 176]
07E6: 4C01  addSP 1           
L07E7:
07E7: 4401  pushb 1           
07E8: 4407  pushb 7           
07E9: 510D  eval 13           ; the operation 13
07EA: 4400  pushb 0           
07EB: 4501  pushReg 1         ; the register 1
07EC: 4601  pushBPNeg 1       ; the frame
07ED: 4503  pushReg 3         ; the register 3
07EE: 4E41  sysCall 65        ; olol_inflictDamage(?, ?, ?, 0, ?) [the id 65]
07EF: 4C05  addSP 5           
07F0: 4C01  addSP 1           
07F1: 4801  popRetOrPos 1     
07F2: 8000  .word 32768         ; the mask of the trigger of the function 27
=== the function 27: the descriptor 0x8000 at the word 2034, the code at 2035
L07F3:
07F3: 4D01  subSP 1           
07F4: 440F  pushb 15          
07F5: 4502  pushReg 2         ; the register 2
07F6: 4E12  sysCall 18        ; olol_getItemPara(?, 15) [the id 18]
07F7: 4C02  addSP 2           
07F8: 4200  pushRetOrPos 0    
07F9: 4A01  popBPNeg 1        ; the frame
07FA: 4601  pushBPNeg 1       ; the frame
07FB: 5000  negate 0          
07FC: 2F00  ifNotJmp.w L0804  ; the jump to L0804 if the value is false
07FD: 8804  .word 34820
07FE: 440B  pushb 11          
07FF: 4502  pushReg 2         ; the register 2
0800: 4E12  sysCall 18        ; olol_getItemPara(?, 11) [the id 18]
0801: 4C02  addSP 2           
0802: 4200  pushRetOrPos 0    
0803: 4A01  popBPNeg 1        ; the frame
L0804:
0804: 4402  pushb 2           
0805: 440C  pushb 12          
0806: 4502  pushReg 2         ; the register 2
0807: 4E12  sysCall 18        ; olol_getItemPara(?, 12) [the id 18]
0808: 4C02  addSP 2           
0809: 4200  pushRetOrPos 0    
080A: 4601  pushBPNeg 1       ; the frame
080B: 4503  pushReg 3         ; the register 3
080C: 44FF  pushb -1          
080D: 4E71  sysCall 113       ; olol_calcInflictableDamagePerItem(-1, ?, ?, ?, 2) [the id 113]
080E: 4C05  addSP 5           
080F: 4200  pushRetOrPos 0    
0810: 4A01  popBPNeg 1        ; the frame
0811: 4601  pushBPNeg 1       ; the frame
0812: 4E6D  sysCall 109       ; olol_getInflictedDamage(?) [the id 109]
0813: 4C01  addSP 1           
0814: 4200  pushRetOrPos 0    
0815: 4A01  popBPNeg 1        ; the frame
0816: 4503  pushReg 3         ; the register 3
0817: 2300  push.w 32768      
0818: 8000  .word 32768
0819: 510E  eval 14           ; the operation 14
081A: 4400  pushb 0           
081B: 5102  eval 2            ; the operation 2
081C: 2F00  ifNotJmp.w L0821  ; the jump to L0821 if the value is false
081D: 8821  .word 34849
081E: 4404  pushb 4           
081F: 4EB0  sysCall -80       ; olol_paletteFlash(4) [the id 176]
0820: 4C01  addSP 1           
L0821:
0821: 4401  pushb 1           
0822: 4401  pushb 1           
0823: 4407  pushb 7           
0824: 510D  eval 13           ; the operation 13
0825: 510F  eval 15           ; the operation 15
0826: 4400  pushb 0           
0827: 4501  pushReg 1         ; the register 1
0828: 4601  pushBPNeg 1       ; the frame
0829: 4503  pushReg 3         ; the register 3
082A: 4E41  sysCall 65        ; olol_inflictDamage(?, ?, ?, 0, ?) [the id 65]
082B: 4C05  addSP 5           
082C: 4C01  addSP 1           
082D: 4801  popRetOrPos 1     
082E: 0400  .word 1024          ; the mask of the trigger of the function 28
=== the function 28: the descriptor 0x0400 at the word 2094, the code at 2095
L082F:
082F: 4400  pushb 0           
0830: 4404  pushb 4           
0831: 44FF  pushb -1          
0832: 4501  pushReg 1         ; the register 1
0833: 5109  eval 9            ; the operation 9
0834: 4EAD  sysCall -83       ; olol_castSpell(?, 4 Hand of Fate, 0 Spark) [the id 173]
0835: 4C03  addSP 3           
0836: 4801  popRetOrPos 1     
0837: 0400  .word 1024          ; the mask of the trigger of the function 30
=== the function 30: the descriptor 0x0400 at the word 2103, the code at 2104
L0838:
0838: 4D01  subSP 1           
0839: 4400  pushb 0           
083A: 4408  pushb 8           
083B: 4501  pushReg 1         ; the register 1
083C: 4E13  sysCall 19        ; olol_getCharacterStat(?, 8, 0) [the id 19]
083D: 4C03  addSP 3           
083E: 4200  pushRetOrPos 0    
083F: 4A01  popBPNeg 1        ; the frame
0840: 4601  pushBPNeg 1       ; the frame
0841: 4400  pushb 0           
0842: 4407  pushb 7           
0843: 4501  pushReg 1         ; the register 1
0844: 4E13  sysCall 19        ; olol_getCharacterStat(?, 7, 0) [the id 19]
0845: 4C03  addSP 3           
0846: 4200  pushRetOrPos 0    
0847: 5103  eval 3            ; the operation 3
0848: 2F00  ifNotJmp.w L0855  ; the jump to L0855 if the value is false
0849: 8855  .word 34901
084A: 446A  pushb 106         
084B: 4E57  sysCall 87        ; olol_playSoundEffect(106) [the id 87]
084C: 4C01  addSP 1           
084D: 4601  pushBPNeg 1       ; the frame
084E: 4400  pushb 0           
084F: 4407  pushb 7           
0850: 4501  pushReg 1         ; the register 1
0851: 4E14  sysCall 20        ; olol_setCharacterStat(?, 7, 0, ?) [the id 20]
0852: 4C04  addSP 4           
0853: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
0854: 885B  jmp L085B         ; the jump
L0855:
0855: 44FF  pushb -1          
0856: 2300  push.w 16971      
0857: 424B  .word 16971
0858: 4402  pushb 2           
0859: 4E6F  sysCall 111       ; olol_printMessage() [the id 111]
085A: 4C03  addSP 3           
L085B:
085B: 4C01  addSP 1           
085C: 4801  popRetOrPos 1     
085D: 0580  .word 1408          ; the mask of the trigger of the function 31
=== the function 31: the descriptor 0x0580 at the word 2141, the code at 2142
L085E:
085E: 4D03  subSP 3           
085F: 4404  pushb 4           
0860: 4502  pushReg 2         ; the register 2
0861: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
0862: 4C02  addSP 2           
0863: 4200  pushRetOrPos 0    
0864: 4A01  popBPNeg 1        ; the frame
0865: 4500  pushReg 0         ; the register 0
0866: 2300  push.w 1024       
0867: 0400  .word 1024
0868: 5102  eval 2            ; the operation 2
0869: 2F00  ifNotJmp.w L094A  ; the jump to L094A if the value is false
086A: 894A  .word 35146
086B: 4601  pushBPNeg 1       ; the frame
086C: 2300  push.w 280        
086D: 0118  .word 280
086E: 5102  eval 2            ; the operation 2
086F: 2F00  ifNotJmp.w L0948  ; the jump to L0948 if the value is false
0870: 8948  .word 35144
0871: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
0872: 4200  pushRetOrPos 0    
0873: 4400  pushb 0           
0874: 4400  pushb 0           
0875: 4E2F  sysCall 47        ; olol_getGlobalVar(0, 0) [the id 47]
0876: 4C02  addSP 2           
0877: 4200  pushRetOrPos 0    
0878: 4EA7  sysCall -89       ; olol_calcNewBlockPosition(?, ?) [the id 167]
0879: 4C02  addSP 2           
087A: 4200  pushRetOrPos 0    
087B: 4A03  popBPNeg 3        ; the frame
087C: 44FF  pushb -1          
087D: 4603  pushBPNeg 3       ; the frame
087E: 4E96  sysCall -106      ; olol_findAssignedMonster(?, -1) [the id 150]
087F: 4C02  addSP 2           
0880: 4200  pushRetOrPos 0    
0881: 4907  popReg 7          
0882: 4507  pushReg 7         ; the register 7
0883: 44FF  pushb -1          
0884: 5103  eval 3            ; the operation 3
0885: 2F00  ifNotJmp.w L093F  ; the jump to L093F if the value is false
0886: 893F  .word 35135
0887: 4408  pushb 8           
0888: 4507  pushReg 7         ; the register 7
0889: 4E5C  sysCall 92        ; olol_getMonsterStat(?, 8) [the id 92]
088A: 4C02  addSP 2           
088B: 4200  pushRetOrPos 0    
088C: 4402  pushb 2           
088D: 5102  eval 2            ; the operation 2
088E: 2F00  ifNotJmp.w L0922  ; the jump to L0922 if the value is false
088F: 8922  .word 35106
0890: 4401  pushb 1           
0891: 2300  push.w 578        
0892: 0242  .word 578
0893: 4E07  sysCall 7         ; olol_setGameFlag(578, 1) [the id 7]
0894: 4C02  addSP 2           
0895: 2300  push.w 231        
0896: 00E7  .word 231
0897: 4401  pushb 1           
0898: 4E94  sysCall -108      ; olol_assignCustomSfx(1 "b'LION1'", 231) [the id 148]
0899: 4C02  addSP 2           
089A: 4405  pushb 5           
089B: 4EB0  sysCall -80       ; olol_paletteFlash(5) [the id 176]
089C: 4C01  addSP 1           
089D: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
089E: 4507  pushReg 7         ; the register 7
089F: 4E7F  sysCall 127       ; olol_suspendMonster(?) [the id 127]
08A0: 4C01  addSP 1           
08A1: 4403  pushb 3           
08A2: 4401  pushb 1           
08A3: 4402  pushb 2           
08A4: 4E0B  sysCall 11        ; olol_loadMonsterShapes(2 "b'HAG.SHP'", 1, 3) [the id 11]
08A5: 4C03  addSP 3           
08A6: 2300  push.w 240        
08A7: 00F0  .word 240
08A8: 2300  push.w 217        
08A9: 00D9  .word 217
08AA: 2300  push.w 216        
08AB: 00D8  .word 216
08AC: 4400  pushb 0           
08AD: 4400  pushb 0           
08AE: 4400  pushb 0           
08AF: 4400  pushb 0           
08B0: 4404  pushb 4           
08B1: 440C  pushb 12          
08B2: 2300  push.w 32768      
08B3: 8000  .word 32768
08B4: 510F  eval 15           ; the operation 15
08B5: 4401  pushb 1           
08B6: 4403  pushb 3           
08B7: 44FF  pushb -1          
08B8: 2300  push.w 1000       
08B9: 03E8  .word 1000
08BA: 4401  pushb 1           
08BB: 2300  push.w 128        
08BC: 0080  .word 128
08BD: 2300  push.w 16384      
08BE: 4000  .word 16384
08BF: 510F  eval 15           ; the operation 15
08C0: 4410  pushb 16          
08C1: 510F  eval 15           ; the operation 15
08C2: 4400  pushb 0           
08C3: 510F  eval 15           ; the operation 15
08C4: 2300  push.w 600        
08C5: 0258  .word 600
08C6: 4464  pushb 100         
08C7: 4432  pushb 50          
08C8: 440A  pushb 10          
08C9: 440A  pushb 10          
08CA: 440A  pushb 10          
08CB: 4419  pushb 25          
08CC: 4419  pushb 25          
08CD: 4419  pushb 25          
08CE: 4432  pushb 50          
08CF: 4400  pushb 0           
08D0: 4400  pushb 0           
08D1: 4400  pushb 0           
08D2: 4400  pushb 0           
08D3: 4400  pushb 0           
08D4: 4400  pushb 0           
08D5: 4405  pushb 5           
08D6: 4400  pushb 0           
08D7: 2300  push.w 175        
08D8: 00AF  .word 175
08D9: 2300  push.w 200        
08DA: 00C8  .word 200
08DB: 2300  push.w 200        
08DC: 00C8  .word 200
08DD: 2300  push.w 200        
08DE: 00C8  .word 200
08DF: 4432  pushb 50          
08E0: 4464  pushb 100         
08E1: 4464  pushb 100         
08E2: 4401  pushb 1           
08E3: 4402  pushb 2           
08E4: 4E3F  sysCall 63        ; olol_loadMonsterProperties(2, 1, 100, 100, 50, 200, 200, 200, 175, 0, 5, 0, 0, 0, 0, 0, 0, 50, 25, 25, 25, 10, 10, 10, 50, 100, 600, ?, 1, 1000, -1, 3, 1, ?, 4, 0, 0, 0, 0, 216, 217, 240) [the id 63]
08E5: 4C2A  addSP 42          
08E6: 2300  push.w 217        
08E7: 00D9  .word 217
08E8: 4403  pushb 3           
08E9: 4E94  sysCall -108      ; olol_assignCustomSfx(3 "b'SWING'", 217) [the id 148]
08EA: 4C02  addSP 2           
08EB: 2300  push.w 216        
08EC: 00D8  .word 216
08ED: 4404  pushb 4           
08EE: 4E94  sysCall -108      ; olol_assignCustomSfx(4 "b'ORCLDR1'", 216) [the id 148]
08EF: 4C02  addSP 2           
08F0: 2300  push.w 240        
08F1: 00F0  .word 240
08F2: 4405  pushb 5           
08F3: 4E94  sysCall -108      ; olol_assignCustomSfx(5 "b'BLUDCURL'", 240) [the id 148]
08F4: 4C02  addSP 2           
08F5: 4400  pushb 0           
08F6: 4400  pushb 0           
08F7: 4400  pushb 0           
08F8: 4407  pushb 7           
08F9: 4401  pushb 1           
08FA: 4405  pushb 5           
08FB: 510D  eval 13           ; the operation 13
08FC: 4402  pushb 2           
08FD: 4E1C  sysCall 28        ; olol_getDirection() [the id 28]
08FE: 4200  pushRetOrPos 0    
08FF: 4402  pushb 2           
0900: 5111  eval 17           ; the operation 17
0901: 2300  push.w 128        
0902: 0080  .word 128
0903: 2300  push.w 128        
0904: 0080  .word 128
0905: 4603  pushBPNeg 3       ; the frame
0906: 4E38  sysCall 56        ; olol_initMonster(?, 128, 128, ?, 2, ?, 7) [the id 56]
0907: 4C0A  addSP 10          
0908: 2300  push.w 231        
0909: 00E7  .word 231
090A: 4E57  sysCall 87        ; olol_playSoundEffect(231) [the id 87]
090B: 4C01  addSP 1           
090C: 4EB8  sysCall -72       ; olol_crossFadeScene() [the id 184]
090D: 4400  pushb 0           
090E: 2300  push.w 573        
090F: 023D  .word 573
0910: 4E07  sysCall 7         ; olol_setGameFlag(573, 0) [the id 7]
0911: 4C02  addSP 2           
0912: 4400  pushb 0           
0913: 2300  push.w 574        
0914: 023E  .word 574
0915: 4E07  sysCall 7         ; olol_setGameFlag(574, 0) [the id 7]
0916: 4C02  addSP 2           
0917: 4400  pushb 0           
0918: 2300  push.w 575        
0919: 023F  .word 575
091A: 4E07  sysCall 7         ; olol_setGameFlag(575, 0) [the id 7]
091B: 4C02  addSP 2           
091C: 4401  pushb 1           
091D: 2300  push.w 589        
091E: 024D  .word 589
091F: 4E07  sysCall 7         ; olol_setGameFlag(589, 1) [the id 7]
0920: 4C02  addSP 2           
0921: 893E  jmp L093E         ; the jump
L0922:
0922: 4408  pushb 8           
0923: 4507  pushReg 7         ; the register 7
0924: 4E5C  sysCall 92        ; olol_getMonsterStat(?, 8) [the id 92]
0925: 4C02  addSP 2           
0926: 4200  pushRetOrPos 0    
0927: 4403  pushb 3           
0928: 5102  eval 2            ; the operation 2
0929: 2F00  ifNotJmp.w L0935  ; the jump to L0935 if the value is false
092A: 8935  .word 35125
092B: 4405  pushb 5           
092C: 4EB0  sysCall -80       ; olol_paletteFlash(5) [the id 176]
092D: 4C01  addSP 1           
092E: 2300  push.w 17101      
092F: 42CD  .word 17101
0930: 4400  pushb 0           
0931: 4403  pushb 3           
0932: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(3 Baccata, 0, 17101) [the id 94]
0933: 4C03  addSP 3           
0934: 893E  jmp L093E         ; the jump
L0935:
0935: 4405  pushb 5           
0936: 4EB0  sysCall -80       ; olol_paletteFlash(5) [the id 176]
0937: 4C01  addSP 1           
0938: 2300  push.w 17099      
0939: 42CB  .word 17099
093A: 4400  pushb 0           
093B: 4401  pushb 1           
093C: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(1, 0, 17099) [the id 94]
093D: 4C03  addSP 3           
L093E:
093E: 8948  jmp L0948         ; the jump
L093F:
093F: 4405  pushb 5           
0940: 4EB0  sysCall -80       ; olol_paletteFlash(5) [the id 176]
0941: 4C01  addSP 1           
0942: 2300  push.w 17099      
0943: 42CB  .word 17099
0944: 4400  pushb 0           
0945: 4401  pushb 1           
0946: 4E5E  sysCall 94        ; olol_playCharacterScriptChat(1, 0, 17099) [the id 94]
0947: 4C03  addSP 3           
L0948:
0948: 4C03  addSP 3           
0949: 4801  popRetOrPos 1     
L094A:
094A: 4601  pushBPNeg 1       ; the frame
094B: 2300  push.w 219        
094C: 00DB  .word 219
094D: 5102  eval 2            ; the operation 2
094E: 2F00  ifNotJmp.w L0953  ; the jump to L0953 if the value is false
094F: 8953  .word 35155
0950: 4401  pushb 1           
0951: 4A01  popBPNeg 1        ; the frame
0952: 8955  jmp L0955         ; the jump
L0953:
0953: 4400  pushb 0           
0954: 4A01  popBPNeg 1        ; the frame
L0955:
0955: 4601  pushBPNeg 1       ; the frame
0956: 2300  push.w 220        
0957: 00DC  .word 220
0958: 5102  eval 2            ; the operation 2
0959: 4601  pushBPNeg 1       ; the frame
095A: 2300  push.w 281        
095B: 0119  .word 281
095C: 5102  eval 2            ; the operation 2
095D: 5101  eval 1            ; the operation 1
095E: 2F00  ifNotJmp.w L0963  ; the jump to L0963 if the value is false
095F: 8963  .word 35171
0960: 4405  pushb 5           
0961: 4A02  popBPNeg 2        ; the frame
0962: 8965  jmp L0965         ; the jump
L0963:
0963: 4400  pushb 0           
0964: 4A02  popBPNeg 2        ; the frame
L0965:
0965: 4500  pushReg 0         ; the register 0
0966: 2300  push.w 128        
0967: 0080  .word 128
0968: 5102  eval 2            ; the operation 2
0969: 2F00  ifNotJmp.w L0986  ; the jump to L0986 if the value is false
096A: 8986  .word 35206
096B: 4401  pushb 1           
096C: 440E  pushb 14          
096D: 4501  pushReg 1         ; the register 1
096E: 4E13  sysCall 19        ; olol_getCharacterStat(?, 14, 1) [the id 19]
096F: 4C03  addSP 3           
0970: 4200  pushRetOrPos 0    
0971: 4601  pushBPNeg 1       ; the frame
0972: 5108  eval 8            ; the operation 8
0973: 4401  pushb 1           
0974: 440E  pushb 14          
0975: 4501  pushReg 1         ; the register 1
0976: 4E14  sysCall 20        ; olol_setCharacterStat(?, 14, 1, ?) [the id 20]
0977: 4C04  addSP 4           
0978: 4400  pushb 0           
0979: 4409  pushb 9           
097A: 4501  pushReg 1         ; the register 1
097B: 4E13  sysCall 19        ; olol_getCharacterStat(?, 9, 0) [the id 19]
097C: 4C03  addSP 3           
097D: 4200  pushRetOrPos 0    
097E: 4602  pushBPNeg 2       ; the frame
097F: 5108  eval 8            ; the operation 8
0980: 4400  pushb 0           
0981: 4409  pushb 9           
0982: 4501  pushReg 1         ; the register 1
0983: 4E14  sysCall 20        ; olol_setCharacterStat(?, 9, 0, ?) [the id 20]
0984: 4C04  addSP 4           
0985: 89A0  jmp L09A0         ; the jump
L0986:
0986: 4401  pushb 1           
0987: 440E  pushb 14          
0988: 4501  pushReg 1         ; the register 1
0989: 4E13  sysCall 19        ; olol_getCharacterStat(?, 14, 1) [the id 19]
098A: 4C03  addSP 3           
098B: 4200  pushRetOrPos 0    
098C: 4601  pushBPNeg 1       ; the frame
098D: 5109  eval 9            ; the operation 9
098E: 4401  pushb 1           
098F: 440E  pushb 14          
0990: 4501  pushReg 1         ; the register 1
0991: 4E14  sysCall 20        ; olol_setCharacterStat(?, 14, 1, ?) [the id 20]
0992: 4C04  addSP 4           
0993: 4400  pushb 0           
0994: 4409  pushb 9           
0995: 4501  pushReg 1         ; the register 1
0996: 4E13  sysCall 19        ; olol_getCharacterStat(?, 9, 0) [the id 19]
0997: 4C03  addSP 3           
0998: 4200  pushRetOrPos 0    
0999: 4602  pushBPNeg 2       ; the frame
099A: 5109  eval 9            ; the operation 9
099B: 4400  pushb 0           
099C: 4409  pushb 9           
099D: 4501  pushReg 1         ; the register 1
099E: 4E14  sysCall 20        ; olol_setCharacterStat(?, 9, 0, ?) [the id 20]
099F: 4C04  addSP 4           
L09A0:
09A0: 4C03  addSP 3           
09A1: 4801  popRetOrPos 1     
09A2: 0400  .word 1024          ; the mask of the trigger of the function 32
=== the function 32: the descriptor 0x0400 at the word 2466, the code at 2467
L09A3:
09A3: 446A  pushb 106         
09A4: 4E57  sysCall 87        ; olol_playSoundEffect(106) [the id 87]
09A5: 4C01  addSP 1           
09A6: 4404  pushb 4           
09A7: 4502  pushReg 2         ; the register 2
09A8: 4E12  sysCall 18        ; olol_getItemPara(?, 4) [the id 18]
09A9: 4C02  addSP 2           
09AA: 4200  pushRetOrPos 0    
09AB: 4907  popReg 7          
09AC: 441E  pushb 30          
09AD: 4E06  sysCall 6         ; olol_delay(30) [the id 6]
09AE: 4C01  addSP 1           
09AF: 4E0C  sysCall 12        ; olol_deleteHandItem() [the id 12]
09B0: 4400  pushb 0           
09B1: 4400  pushb 0           
09B2: 2300  push.w 211        
09B3: 00D3  .word 211
09B4: 4E49  sysCall 73        ; olol_createHandItem(211, 0, 0) [the id 73]
09B5: 4C03  addSP 3           
09B6: 4401  pushb 1           
09B7: 4400  pushb 0           
09B8: 440F  pushb 15          
09B9: 4501  pushReg 1         ; the register 1
09BA: 4E13  sysCall 19        ; olol_getCharacterStat(?, 15, 0) [the id 19]
09BB: 4C03  addSP 3           
09BC: 4200  pushRetOrPos 0    
09BD: 2300  push.w 16976      
09BE: 4250  .word 16976
09BF: 4EBB  sysCall -69       ; olol_characterSays(16976, ?, 1) [the id 187]
09C0: 4C03  addSP 3           
09C1: 4801  popRetOrPos 1     
