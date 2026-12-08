; Lands of Lore: the script ONETIME.INF (the pack STARTUP.PAK), the type EMC2
; the strings (TEXT): 0 names
; the code (DATA): 4701 words
; the functions (ORDR): 1 (0 free)
; the disassembler: tools/script_disasm.py

0000: 0000  .word 0             ; the mask of the trigger of the function 0
=== the function 0: the descriptor 0x0000 at the word 0, the code at 1
L0001:
0001: 4D01  subSP 1           
0002: 2300  push.w 3000       
0003: 0BB8  .word 3000
0004: 2300  push.w 285        
0005: 011D  .word 285
0006: 4E0D  sysCall 13        ; olol_allocItemPropertiesBuffer(285) [the id 13]
0007: 4C02  addSP 2           
0008: 4400  pushb 0           
0009: 4400  pushb 0           
000A: 4400  pushb 0           
000B: 4400  pushb 0           
000C: 4400  pushb 0           
000D: 2300  push.w 255        
000E: 00FF  .word 255
000F: 4400  pushb 0           
0010: 4400  pushb 0           
0011: 2300  push.w 16517      
0012: 4085  .word 16517
0013: 4400  pushb 0           
0014: 4E0E  sysCall 14        ; olol_setItemProperty(0, 16517 "Illegal Item", 0, 0, 255, 0, 0, 0, 0, 0) [the id 14]
0015: 4C0A  addSP 10          
0016: 4400  pushb 0           
0017: 2300  push.w 4096       
0018: 1000  .word 4096
0019: 4400  pushb 0           
001A: 4401  pushb 1           
001B: 4408  pushb 8           
001C: 4419  pushb 25          
001D: 4400  pushb 0           
001E: 4406  pushb 6           
001F: 2300  push.w 16630      
0020: 40F6  .word 16630
0021: 4401  pushb 1           
0022: 4E0E  sysCall 14        ; olol_setItemProperty(1, 16630 "Poison dart", 6, 0, 25, 8, 1, 0, 4096, 0) [the id 14]
0023: 4C0A  addSP 10          
0024: 4400  pushb 0           
0025: 2300  push.w 4096       
0026: 1000  .word 4096
0027: 4400  pushb 0           
0028: 4401  pushb 1           
0029: 440A  pushb 10          
002A: 4402  pushb 2           
002B: 4400  pushb 0           
002C: 4406  pushb 6           
002D: 2300  push.w 16518      
002E: 4086  .word 16518
002F: 4402  pushb 2           
0030: 4E0E  sysCall 14        ; olol_setItemProperty(2, 16518 "Arrow", 6, 0, 2, 10, 1, 0, 4096, 0) [the id 14]
0031: 4C0A  addSP 10          
0032: 4400  pushb 0           
0033: 2300  push.w 4096       
0034: 1000  .word 4096
0035: 4400  pushb 0           
0036: 4404  pushb 4           
0037: 440F  pushb 15          
0038: 4402  pushb 2           
0039: 4400  pushb 0           
003A: 440C  pushb 12          
003B: 2300  push.w 16518      
003C: 4086  .word 16518
003D: 4403  pushb 3           
003E: 4E0E  sysCall 14        ; olol_setItemProperty(3, 16518 "Arrow", 12, 0, 2, 15, 4, 0, 4096, 0) [the id 14]
003F: 4C0A  addSP 10          
0040: 4400  pushb 0           
0041: 2300  push.w 4096       
0042: 1000  .word 4096
0043: 4400  pushb 0           
0044: 4401  pushb 1           
0045: 440F  pushb 15          
0046: 4402  pushb 2           
0047: 4400  pushb 0           
0048: 4409  pushb 9           
0049: 2300  push.w 16519      
004A: 4087  .word 16519
004B: 4404  pushb 4           
004C: 4E0E  sysCall 14        ; olol_setItemProperty(4, 16519 "Quarrel", 9, 0, 2, 15, 1, 0, 4096, 0) [the id 14]
004D: 4C0A  addSP 10          
004E: 4400  pushb 0           
004F: 2300  push.w 4096       
0050: 1000  .word 4096
0051: 4400  pushb 0           
0052: 4401  pushb 1           
0053: 440A  pushb 10          
0054: 4402  pushb 2           
0055: 4400  pushb 0           
0056: 4408  pushb 8           
0057: 2300  push.w 16963      
0058: 4243  .word 16963
0059: 4405  pushb 5           
005A: 4E0E  sysCall 14        ; olol_setItemProperty(5, 16963 "Shurikan", 8, 0, 2, 10, 1, 0, 4096, 0) [the id 14]
005B: 4C0A  addSP 10          
005C: 4400  pushb 0           
005D: 2300  push.w 4096       
005E: 1000  .word 4096
005F: 4400  pushb 0           
0060: 4401  pushb 1           
0061: 440A  pushb 10          
0062: 4402  pushb 2           
0063: 4400  pushb 0           
0064: 4408  pushb 8           
0065: 2300  push.w 16963      
0066: 4243  .word 16963
0067: 4406  pushb 6           
0068: 4E0E  sysCall 14        ; olol_setItemProperty(6, 16963 "Shurikan", 8, 0, 2, 10, 1, 0, 4096, 0) [the id 14]
0069: 4C0A  addSP 10          
006A: 4400  pushb 0           
006B: 2300  push.w 4096       
006C: 1000  .word 4096
006D: 4400  pushb 0           
006E: 4401  pushb 1           
006F: 440A  pushb 10          
0070: 4402  pushb 2           
0071: 4400  pushb 0           
0072: 440A  pushb 10          
0073: 2300  push.w 16966      
0074: 4246  .word 16966
0075: 4407  pushb 7           
0076: 4E0E  sysCall 14        ; olol_setItemProperty(7, 16966 "Muck", 10, 0, 2, 10, 1, 0, 4096, 0) [the id 14]
0077: 4C0A  addSP 10          
0078: 4400  pushb 0           
0079: 2300  push.w 4096       
007A: 1000  .word 4096
007B: 4400  pushb 0           
007C: 4401  pushb 1           
007D: 4416  pushb 22          
007E: 4402  pushb 2           
007F: 4400  pushb 0           
0080: 440B  pushb 11          
0081: 2300  push.w 16967      
0082: 4247  .word 16967
0083: 4408  pushb 8           
0084: 4E0E  sysCall 14        ; olol_setItemProperty(8, 16967 "Spit", 11, 0, 2, 22, 1, 0, 4096, 0) [the id 14]
0085: 4C0A  addSP 10          
0086: 4400  pushb 0           
0087: 2300  push.w 4096       
0088: 1000  .word 4096
0089: 2300  push.w 16384      
008A: 4000  .word 16384
008B: 510F  eval 15           ; the operation 15
008C: 4400  pushb 0           
008D: 4404  pushb 4           
008E: 4423  pushb 35          
008F: 4405  pushb 5           
0090: 4400  pushb 0           
0091: 4400  pushb 0           
0092: 2300  push.w 16744      
0093: 4168  .word 16744
0094: 4409  pushb 9           
0095: 4E0E  sysCall 14        ; olol_setItemProperty(9, 16744 "temp item", 0, 0, 5, 35, 4, 0, ?, 0) [the id 14]
0096: 4C0A  addSP 10          
0097: 4400  pushb 0           
0098: 2300  push.w 4096       
0099: 1000  .word 4096
009A: 2300  push.w 16384      
009B: 4000  .word 16384
009C: 510F  eval 15           ; the operation 15
009D: 4400  pushb 0           
009E: 4403  pushb 3           
009F: 4419  pushb 25          
00A0: 441B  pushb 27          
00A1: 4400  pushb 0           
00A2: 4401  pushb 1           
00A3: 2300  push.w 16828      
00A4: 41BC  .word 16828
00A5: 440A  pushb 10          
00A6: 4E0E  sysCall 14        ; olol_setItemProperty(10, 16828 "Ice Bolt", 1, 0, 27, 25, 3, 0, ?, 0) [the id 14]
00A7: 4C0A  addSP 10          
00A8: 4400  pushb 0           
00A9: 2300  push.w 4096       
00AA: 1000  .word 4096
00AB: 4400  pushb 0           
00AC: 4401  pushb 1           
00AD: 440F  pushb 15          
00AE: 4402  pushb 2           
00AF: 4400  pushb 0           
00B0: 4402  pushb 2           
00B1: 2300  push.w 16829      
00B2: 41BD  .word 16829
00B3: 440B  pushb 11          
00B4: 4E0E  sysCall 14        ; olol_setItemProperty(11, 16829 "Spike", 2, 0, 2, 15, 1, 0, 4096, 0) [the id 14]
00B5: 4C0A  addSP 10          
00B6: 4400  pushb 0           
00B7: 2300  push.w 4096       
00B8: 1000  .word 4096
00B9: 4400  pushb 0           
00BA: 4401  pushb 1           
00BB: 4407  pushb 7           
00BC: 510D  eval 13           ; the operation 13
00BD: 4419  pushb 25          
00BE: 4417  pushb 23          
00BF: 4400  pushb 0           
00C0: 4405  pushb 5           
00C1: 2300  push.w 16942      
00C2: 422E  .word 16942
00C3: 440C  pushb 12          
00C4: 4E0E  sysCall 14        ; olol_setItemProperty(12, 16942 "Pain", 5, 0, 23, 25, ?, 0, 4096, 0) [the id 14]
00C5: 4C0A  addSP 10          
00C6: 4400  pushb 0           
00C7: 2300  push.w 4096       
00C8: 1000  .word 4096
00C9: 2300  push.w 16384      
00CA: 4000  .word 16384
00CB: 510F  eval 15           ; the operation 15
00CC: 4400  pushb 0           
00CD: 4401  pushb 1           
00CE: 4407  pushb 7           
00CF: 510D  eval 13           ; the operation 13
00D0: 4400  pushb 0           
00D1: 441A  pushb 26          
00D2: 4400  pushb 0           
00D3: 4404  pushb 4           
00D4: 2300  push.w 16945      
00D5: 4231  .word 16945
00D6: 440D  pushb 13          
00D7: 4E0E  sysCall 14        ; olol_setItemProperty(13, 16945 "Dispell", 4, 0, 26, 0, ?, 0, ?, 0) [the id 14]
00D8: 4C0A  addSP 10          
00D9: 4400  pushb 0           
00DA: 2300  push.w 4096       
00DB: 1000  .word 4096
00DC: 4400  pushb 0           
00DD: 4401  pushb 1           
00DE: 4407  pushb 7           
00DF: 510D  eval 13           ; the operation 13
00E0: 440A  pushb 10          
00E1: 4419  pushb 25          
00E2: 4400  pushb 0           
00E3: 4403  pushb 3           
00E4: 2300  push.w 16946      
00E5: 4232  .word 16946
00E6: 440E  pushb 14          
00E7: 4E0E  sysCall 14        ; olol_setItemProperty(14, 16946 "Poison", 3, 0, 25, 10, ?, 0, 4096, 0) [the id 14]
00E8: 4C0A  addSP 10          
00E9: 4400  pushb 0           
00EA: 2300  push.w 4096       
00EB: 1000  .word 4096
00EC: 2300  push.w 16384      
00ED: 4000  .word 16384
00EE: 510F  eval 15           ; the operation 15
00EF: 4400  pushb 0           
00F0: 4401  pushb 1           
00F1: 4407  pushb 7           
00F2: 510D  eval 13           ; the operation 13
00F3: 440F  pushb 15          
00F4: 4402  pushb 2           
00F5: 4400  pushb 0           
00F6: 4404  pushb 4           
00F7: 2300  push.w 16945      
00F8: 4231  .word 16945
00F9: 440F  pushb 15          
00FA: 4E0E  sysCall 14        ; olol_setItemProperty(15, 16945 "Dispell", 4, 0, 2, 15, ?, 0, ?, 0) [the id 14]
00FB: 4C0A  addSP 10          
00FC: 4400  pushb 0           
00FD: 4404  pushb 4           
00FE: 4400  pushb 0           
00FF: 4400  pushb 0           
0100: 4400  pushb 0           
0101: 2300  push.w 255        
0102: 00FF  .word 255
0103: 4400  pushb 0           
0104: 4479  pushb 121         
0105: 2300  push.w 16948      
0106: 4234  .word 16948
0107: 4414  pushb 20          
0108: 4E0E  sysCall 14        ; olol_setItemProperty(20, 16948 "Cobra figurine", 121, 0, 255, 0, 0, 0, 4, 0) [the id 14]
0109: 4C0A  addSP 10          
010A: 4400  pushb 0           
010B: 4404  pushb 4           
010C: 4400  pushb 0           
010D: 4400  pushb 0           
010E: 4400  pushb 0           
010F: 2300  push.w 255        
0110: 00FF  .word 255
0111: 4400  pushb 0           
0112: 447B  pushb 123         
0113: 2300  push.w 16950      
0114: 4236  .word 16950
0115: 4415  pushb 21          
0116: 4E0E  sysCall 14        ; olol_setItemProperty(21, 16950 "Dragon figurine", 123, 0, 255, 0, 0, 0, 4, 0) [the id 14]
0117: 4C0A  addSP 10          
0118: 4400  pushb 0           
0119: 4404  pushb 4           
011A: 4400  pushb 0           
011B: 4400  pushb 0           
011C: 4400  pushb 0           
011D: 2300  push.w 255        
011E: 00FF  .word 255
011F: 4400  pushb 0           
0120: 447A  pushb 122         
0121: 2300  push.w 16949      
0122: 4235  .word 16949
0123: 4416  pushb 22          
0124: 4E0E  sysCall 14        ; olol_setItemProperty(22, 16949 "Humanoid figurine", 122, 0, 255, 0, 0, 0, 4, 0) [the id 14]
0125: 4C0A  addSP 10          
0126: 4400  pushb 0           
0127: 4404  pushb 4           
0128: 4400  pushb 0           
0129: 4400  pushb 0           
012A: 4400  pushb 0           
012B: 2300  push.w 255        
012C: 00FF  .word 255
012D: 4400  pushb 0           
012E: 447C  pushb 124         
012F: 2300  push.w 16951      
0130: 4237  .word 16951
0131: 4417  pushb 23          
0132: 4E0E  sysCall 14        ; olol_setItemProperty(23, 16951 "Unicorn figurine", 124, 0, 255, 0, 0, 0, 4, 0) [the id 14]
0133: 4C0A  addSP 10          
0134: 2300  push.w 300        
0135: 012C  .word 300
0136: 4408  pushb 8           
0137: 2300  push.w 1024       
0138: 0400  .word 1024
0139: 510F  eval 15           ; the operation 15
013A: 4400  pushb 0           
013B: 4428  pushb 40          
013C: 4404  pushb 4           
013D: 440B  pushb 11          
013E: 4405  pushb 5           
013F: 4417  pushb 23          
0140: 2300  push.w 16520      
0141: 4088  .word 16520
0142: 4418  pushb 24          
0143: 4E0E  sysCall 14        ; olol_setItemProperty(24, 16520 "Arbalest", 23, 5, 11, 4, 40, 0, ?, 300) [the id 14]
0144: 4C0A  addSP 10          
0145: 441E  pushb 30          
0146: 4408  pushb 8           
0147: 2300  push.w 1024       
0148: 0400  .word 1024
0149: 510F  eval 15           ; the operation 15
014A: 4400  pushb 0           
014B: 4400  pushb 0           
014C: 4404  pushb 4           
014D: 440B  pushb 11          
014E: 4405  pushb 5           
014F: 4417  pushb 23          
0150: 2300  push.w 16521      
0151: 4089  .word 16521
0152: 4419  pushb 25          
0153: 4E0E  sysCall 14        ; olol_setItemProperty(25, 16521 "Arbalest "Equalizer"", 23, 5, 11, 4, 0, 0, ?, 30) [the id 14]
0154: 4C0A  addSP 10          
0155: 2300  push.w 500        
0156: 01F4  .word 500
0157: 4408  pushb 8           
0158: 2300  push.w 1024       
0159: 0400  .word 1024
015A: 510F  eval 15           ; the operation 15
015B: 4400  pushb 0           
015C: 4438  pushb 56          
015D: 4404  pushb 4           
015E: 440B  pushb 11          
015F: 4405  pushb 5           
0160: 4417  pushb 23          
0161: 2300  push.w 16525      
0162: 408D  .word 16525
0163: 441A  pushb 26          
0164: 4E0E  sysCall 14        ; olol_setItemProperty(26, 16525 "Arbalest "Redemption"", 23, 5, 11, 4, 56, 0, ?, 500) [the id 14]
0165: 4C0A  addSP 10          
0166: 2300  push.w 560        
0167: 0230  .word 560
0168: 4408  pushb 8           
0169: 2300  push.w 1024       
016A: 0400  .word 1024
016B: 510F  eval 15           ; the operation 15
016C: 4400  pushb 0           
016D: 443C  pushb 60          
016E: 4404  pushb 4           
016F: 440B  pushb 11          
0170: 4405  pushb 5           
0171: 4417  pushb 23          
0172: 2300  push.w 16526      
0173: 408E  .word 16526
0174: 441B  pushb 27          
0175: 4E0E  sysCall 14        ; olol_setItemProperty(27, 16526 "Arbalest "Eternity"", 23, 5, 11, 4, 60, 0, ?, 560) [the id 14]
0176: 4C0A  addSP 10          
0177: 441E  pushb 30          
0178: 4408  pushb 8           
0179: 4402  pushb 2           
017A: 510F  eval 15           ; the operation 15
017B: 4400  pushb 0           
017C: 4400  pushb 0           
017D: 4407  pushb 7           
017E: 4400  pushb 0           
017F: 4405  pushb 5           
0180: 4409  pushb 9           
0181: 2300  push.w 16528      
0182: 4090  .word 16528
0183: 441C  pushb 28          
0184: 4E0E  sysCall 14        ; olol_setItemProperty(28, 16528 "Pick", 9, 5, 0, 7, 0, 0, ?, 30) [the id 14]
0185: 4C0A  addSP 10          
0186: 4432  pushb 50          
0187: 4408  pushb 8           
0188: 4402  pushb 2           
0189: 510F  eval 15           ; the operation 15
018A: 4400  pushb 0           
018B: 4400  pushb 0           
018C: 440A  pushb 10          
018D: 4400  pushb 0           
018E: 4405  pushb 5           
018F: 4401  pushb 1           
0190: 2300  push.w 16529      
0191: 4091  .word 16529
0192: 441D  pushb 29          
0193: 4E0E  sysCall 14        ; olol_setItemProperty(29, 16529 "Axe", 1, 5, 0, 10, 0, 0, ?, 50) [the id 14]
0194: 4C0A  addSP 10          
0195: 2300  push.w 300        
0196: 012C  .word 300
0197: 4408  pushb 8           
0198: 4402  pushb 2           
0199: 510F  eval 15           ; the operation 15
019A: 4400  pushb 0           
019B: 4400  pushb 0           
019C: 440A  pushb 10          
019D: 4400  pushb 0           
019E: 4405  pushb 5           
019F: 4401  pushb 1           
01A0: 2300  push.w 16530      
01A1: 4092  .word 16530
01A2: 441E  pushb 30          
01A3: 4E0E  sysCall 14        ; olol_setItemProperty(30, 16530 "Axe "Dominance"", 1, 5, 0, 10, 0, 0, ?, 300) [the id 14]
01A4: 4C0A  addSP 10          
01A5: 444B  pushb 75          
01A6: 4408  pushb 8           
01A7: 4402  pushb 2           
01A8: 510F  eval 15           ; the operation 15
01A9: 4400  pushb 0           
01AA: 4400  pushb 0           
01AB: 440B  pushb 11          
01AC: 4400  pushb 0           
01AD: 4405  pushb 5           
01AE: 4401  pushb 1           
01AF: 2300  push.w 16531      
01B0: 4093  .word 16531
01B1: 441F  pushb 31          
01B2: 4E0E  sysCall 14        ; olol_setItemProperty(31, 16531 "Axe "Slitter"", 1, 5, 0, 11, 0, 0, ?, 75) [the id 14]
01B3: 4C0A  addSP 10          
01B4: 444B  pushb 75          
01B5: 4408  pushb 8           
01B6: 4402  pushb 2           
01B7: 510F  eval 15           ; the operation 15
01B8: 4400  pushb 0           
01B9: 4400  pushb 0           
01BA: 440B  pushb 11          
01BB: 4400  pushb 0           
01BC: 4405  pushb 5           
01BD: 4401  pushb 1           
01BE: 2300  push.w 16532      
01BF: 4094  .word 16532
01C0: 4420  pushb 32          
01C1: 4E0E  sysCall 14        ; olol_setItemProperty(32, 16532 "Axe "Splitter"", 1, 5, 0, 11, 0, 0, ?, 75) [the id 14]
01C2: 4C0A  addSP 10          
01C3: 4450  pushb 80          
01C4: 4408  pushb 8           
01C5: 4402  pushb 2           
01C6: 510F  eval 15           ; the operation 15
01C7: 4400  pushb 0           
01C8: 4400  pushb 0           
01C9: 4410  pushb 16          
01CA: 4400  pushb 0           
01CB: 4405  pushb 5           
01CC: 4401  pushb 1           
01CD: 2300  push.w 16535      
01CE: 4097  .word 16535
01CF: 4421  pushb 33          
01D0: 4E0E  sysCall 14        ; olol_setItemProperty(33, 16535 "Axe "Vixen"", 1, 5, 0, 16, 0, 0, ?, 80) [the id 14]
01D1: 4C0A  addSP 10          
01D2: 445A  pushb 90          
01D3: 4408  pushb 8           
01D4: 4402  pushb 2           
01D5: 510F  eval 15           ; the operation 15
01D6: 4400  pushb 0           
01D7: 4400  pushb 0           
01D8: 440F  pushb 15          
01D9: 4400  pushb 0           
01DA: 4405  pushb 5           
01DB: 4401  pushb 1           
01DC: 2300  push.w 16536      
01DD: 4098  .word 16536
01DE: 4422  pushb 34          
01DF: 4E0E  sysCall 14        ; olol_setItemProperty(34, 16536 "Axe "Butcher"", 1, 5, 0, 15, 0, 0, ?, 90) [the id 14]
01E0: 4C0A  addSP 10          
01E1: 4464  pushb 100         
01E2: 4408  pushb 8           
01E3: 2300  push.w 1024       
01E4: 0400  .word 1024
01E5: 510F  eval 15           ; the operation 15
01E6: 4400  pushb 0           
01E7: 440A  pushb 10          
01E8: 4402  pushb 2           
01E9: 440B  pushb 11          
01EA: 4405  pushb 5           
01EB: 4419  pushb 25          
01EC: 2300  push.w 16537      
01ED: 4099  .word 16537
01EE: 4423  pushb 35          
01EF: 4E0E  sysCall 14        ; olol_setItemProperty(35, 16537 "Bow", 25, 5, 11, 2, 10, 0, ?, 100) [the id 14]
01F0: 4C0A  addSP 10          
01F1: 2300  push.w 200        
01F2: 00C8  .word 200
01F3: 4408  pushb 8           
01F4: 2300  push.w 1024       
01F5: 0400  .word 1024
01F6: 510F  eval 15           ; the operation 15
01F7: 4400  pushb 0           
01F8: 440A  pushb 10          
01F9: 4402  pushb 2           
01FA: 440B  pushb 11          
01FB: 4405  pushb 5           
01FC: 4419  pushb 25          
01FD: 2300  push.w 16538      
01FE: 409A  .word 16538
01FF: 4424  pushb 36          
0200: 4E0E  sysCall 14        ; olol_setItemProperty(36, 16538 "Bow "Gemini"", 25, 5, 11, 2, 10, 0, ?, 200) [the id 14]
0201: 4C0A  addSP 10          
0202: 4478  pushb 120         
0203: 4408  pushb 8           
0204: 2300  push.w 1024       
0205: 0400  .word 1024
0206: 510F  eval 15           ; the operation 15
0207: 4400  pushb 0           
0208: 440B  pushb 11          
0209: 4402  pushb 2           
020A: 440B  pushb 11          
020B: 4405  pushb 5           
020C: 4419  pushb 25          
020D: 2300  push.w 16539      
020E: 409B  .word 16539
020F: 4425  pushb 37          
0210: 4E0E  sysCall 14        ; olol_setItemProperty(37, 16539 "Bow "Scout"", 25, 5, 11, 2, 11, 0, ?, 120) [the id 14]
0211: 4C0A  addSP 10          
0212: 2300  push.w 160        
0213: 00A0  .word 160
0214: 4408  pushb 8           
0215: 2300  push.w 1024       
0216: 0400  .word 1024
0217: 510F  eval 15           ; the operation 15
0218: 4400  pushb 0           
0219: 440F  pushb 15          
021A: 4402  pushb 2           
021B: 440B  pushb 11          
021C: 4405  pushb 5           
021D: 4419  pushb 25          
021E: 2300  push.w 16543      
021F: 409F  .word 16543
0220: 4426  pushb 38          
0221: 4E0E  sysCall 14        ; olol_setItemProperty(38, 16543 "Bow "Tempest"", 25, 5, 11, 2, 15, 0, ?, 160) [the id 14]
0222: 4C0A  addSP 10          
0223: 2300  push.w 250        
0224: 00FA  .word 250
0225: 4408  pushb 8           
0226: 2300  push.w 1024       
0227: 0400  .word 1024
0228: 510F  eval 15           ; the operation 15
0229: 4400  pushb 0           
022A: 440F  pushb 15          
022B: 4404  pushb 4           
022C: 440B  pushb 11          
022D: 4405  pushb 5           
022E: 4417  pushb 23          
022F: 2300  push.w 16544      
0230: 40A0  .word 16544
0231: 4427  pushb 39          
0232: 4E0E  sysCall 14        ; olol_setItemProperty(39, 16544 "Crossbow", 23, 5, 11, 4, 15, 0, ?, 250) [the id 14]
0233: 4C0A  addSP 10          
0234: 2300  push.w 500        
0235: 01F4  .word 500
0236: 4408  pushb 8           
0237: 2300  push.w 1024       
0238: 0400  .word 1024
0239: 510F  eval 15           ; the operation 15
023A: 4400  pushb 0           
023B: 440F  pushb 15          
023C: 4403  pushb 3           
023D: 440B  pushb 11          
023E: 4405  pushb 5           
023F: 4417  pushb 23          
0240: 2300  push.w 16545      
0241: 40A1  .word 16545
0242: 4428  pushb 40          
0243: 4E0E  sysCall 14        ; olol_setItemProperty(40, 16545 "Crossbow "Valkyrie"", 23, 5, 11, 3, 15, 0, ?, 500) [the id 14]
0244: 4C0A  addSP 10          
0245: 2300  push.w 300        
0246: 012C  .word 300
0247: 4408  pushb 8           
0248: 2300  push.w 1024       
0249: 0400  .word 1024
024A: 510F  eval 15           ; the operation 15
024B: 4400  pushb 0           
024C: 4411  pushb 17          
024D: 4404  pushb 4           
024E: 440B  pushb 11          
024F: 4405  pushb 5           
0250: 4417  pushb 23          
0251: 2300  push.w 16546      
0252: 40A2  .word 16546
0253: 4429  pushb 41          
0254: 4E0E  sysCall 14        ; olol_setItemProperty(41, 16546 "Crossbow "Swift"", 23, 5, 11, 4, 17, 0, ?, 300) [the id 14]
0255: 4C0A  addSP 10          
0256: 2300  push.w 500        
0257: 01F4  .word 500
0258: 4408  pushb 8           
0259: 2300  push.w 1024       
025A: 0400  .word 1024
025B: 510F  eval 15           ; the operation 15
025C: 4400  pushb 0           
025D: 4417  pushb 23          
025E: 4404  pushb 4           
025F: 440B  pushb 11          
0260: 4405  pushb 5           
0261: 4417  pushb 23          
0262: 2300  push.w 16550      
0263: 40A6  .word 16550
0264: 442A  pushb 42          
0265: 4E0E  sysCall 14        ; olol_setItemProperty(42, 16550 "Crossbow "Elayna"", 23, 5, 11, 4, 23, 0, ?, 500) [the id 14]
0266: 4C0A  addSP 10          
0267: 4405  pushb 5           
0268: 4408  pushb 8           
0269: 4402  pushb 2           
026A: 510F  eval 15           ; the operation 15
026B: 2300  push.w 2048       
026C: 0800  .word 2048
026D: 510F  eval 15           ; the operation 15
026E: 2300  push.w 4096       
026F: 1000  .word 4096
0270: 510F  eval 15           ; the operation 15
0271: 4400  pushb 0           
0272: 4401  pushb 1           
0273: 4404  pushb 4           
0274: 4400  pushb 0           
0275: 4405  pushb 5           
0276: 4407  pushb 7           
0277: 2300  push.w 16551      
0278: 40A7  .word 16551
0279: 442B  pushb 43          
027A: 4E0E  sysCall 14        ; olol_setItemProperty(43, 16551 "Weathered dagger", 7, 5, 0, 4, 1, 0, ?, 5) [the id 14]
027B: 4C0A  addSP 10          
027C: 440A  pushb 10          
027D: 4408  pushb 8           
027E: 4402  pushb 2           
027F: 510F  eval 15           ; the operation 15
0280: 2300  push.w 2048       
0281: 0800  .word 2048
0282: 510F  eval 15           ; the operation 15
0283: 2300  push.w 4096       
0284: 1000  .word 4096
0285: 510F  eval 15           ; the operation 15
0286: 4400  pushb 0           
0287: 4401  pushb 1           
0288: 440A  pushb 10          
0289: 4400  pushb 0           
028A: 4405  pushb 5           
028B: 4407  pushb 7           
028C: 2300  push.w 16552      
028D: 40A8  .word 16552
028E: 442C  pushb 44          
028F: 4E0E  sysCall 14        ; olol_setItemProperty(44, 16552 "Dagger", 7, 5, 0, 10, 1, 0, ?, 10) [the id 14]
0290: 4C0A  addSP 10          
0291: 4432  pushb 50          
0292: 4408  pushb 8           
0293: 4402  pushb 2           
0294: 510F  eval 15           ; the operation 15
0295: 2300  push.w 2048       
0296: 0800  .word 2048
0297: 510F  eval 15           ; the operation 15
0298: 2300  push.w 4096       
0299: 1000  .word 4096
029A: 510F  eval 15           ; the operation 15
029B: 4419  pushb 25          
029C: 4401  pushb 1           
029D: 4405  pushb 5           
029E: 4400  pushb 0           
029F: 4405  pushb 5           
02A0: 4407  pushb 7           
02A1: 2300  push.w 16553      
02A2: 40A9  .word 16553
02A3: 442D  pushb 45          
02A4: 4E0E  sysCall 14        ; olol_setItemProperty(45, 16553 "Dagger "Riposte"", 7, 5, 0, 5, 1, 25, ?, 50) [the id 14]
02A5: 4C0A  addSP 10          
02A6: 440F  pushb 15          
02A7: 4408  pushb 8           
02A8: 4402  pushb 2           
02A9: 510F  eval 15           ; the operation 15
02AA: 2300  push.w 2048       
02AB: 0800  .word 2048
02AC: 510F  eval 15           ; the operation 15
02AD: 2300  push.w 4096       
02AE: 1000  .word 4096
02AF: 510F  eval 15           ; the operation 15
02B0: 4400  pushb 0           
02B1: 4401  pushb 1           
02B2: 4406  pushb 6           
02B3: 4400  pushb 0           
02B4: 4405  pushb 5           
02B5: 4407  pushb 7           
02B6: 2300  push.w 16554      
02B7: 40AA  .word 16554
02B8: 442E  pushb 46          
02B9: 4E0E  sysCall 14        ; olol_setItemProperty(46, 16554 "Dagger "Stiletto"", 7, 5, 0, 6, 1, 0, ?, 15) [the id 14]
02BA: 4C0A  addSP 10          
02BB: 4414  pushb 20          
02BC: 4408  pushb 8           
02BD: 4402  pushb 2           
02BE: 510F  eval 15           ; the operation 15
02BF: 2300  push.w 2048       
02C0: 0800  .word 2048
02C1: 510F  eval 15           ; the operation 15
02C2: 2300  push.w 4096       
02C3: 1000  .word 4096
02C4: 510F  eval 15           ; the operation 15
02C5: 4400  pushb 0           
02C6: 4401  pushb 1           
02C7: 4407  pushb 7           
02C8: 4400  pushb 0           
02C9: 4405  pushb 5           
02CA: 4407  pushb 7           
02CB: 2300  push.w 16555      
02CC: 40AB  .word 16555
02CD: 442F  pushb 47          
02CE: 4E0E  sysCall 14        ; olol_setItemProperty(47, 16555 "Dagger "Back Biter"", 7, 5, 0, 7, 1, 0, ?, 20) [the id 14]
02CF: 4C0A  addSP 10          
02D0: 4419  pushb 25          
02D1: 4408  pushb 8           
02D2: 4402  pushb 2           
02D3: 510F  eval 15           ; the operation 15
02D4: 2300  push.w 2048       
02D5: 0800  .word 2048
02D6: 510F  eval 15           ; the operation 15
02D7: 2300  push.w 4096       
02D8: 1000  .word 4096
02D9: 510F  eval 15           ; the operation 15
02DA: 4400  pushb 0           
02DB: 4401  pushb 1           
02DC: 4408  pushb 8           
02DD: 4400  pushb 0           
02DE: 4405  pushb 5           
02DF: 4407  pushb 7           
02E0: 2300  push.w 16556      
02E1: 40AC  .word 16556
02E2: 4430  pushb 48          
02E3: 4E0E  sysCall 14        ; olol_setItemProperty(48, 16556 "Dagger "Fang"", 7, 5, 0, 8, 1, 0, ?, 25) [the id 14]
02E4: 4C0A  addSP 10          
02E5: 4423  pushb 35          
02E6: 4408  pushb 8           
02E7: 4402  pushb 2           
02E8: 510F  eval 15           ; the operation 15
02E9: 2300  push.w 2048       
02EA: 0800  .word 2048
02EB: 510F  eval 15           ; the operation 15
02EC: 2300  push.w 4096       
02ED: 1000  .word 4096
02EE: 510F  eval 15           ; the operation 15
02EF: 4400  pushb 0           
02F0: 4401  pushb 1           
02F1: 4409  pushb 9           
02F2: 4400  pushb 0           
02F3: 4405  pushb 5           
02F4: 4407  pushb 7           
02F5: 2300  push.w 16557      
02F6: 40AD  .word 16557
02F7: 4431  pushb 49          
02F8: 4E0E  sysCall 14        ; olol_setItemProperty(49, 16557 "Dagger "Razor"", 7, 5, 0, 9, 1, 0, ?, 35) [the id 14]
02F9: 4C0A  addSP 10          
02FA: 4432  pushb 50          
02FB: 4408  pushb 8           
02FC: 4402  pushb 2           
02FD: 510F  eval 15           ; the operation 15
02FE: 2300  push.w 2048       
02FF: 0800  .word 2048
0300: 510F  eval 15           ; the operation 15
0301: 2300  push.w 4096       
0302: 1000  .word 4096
0303: 510F  eval 15           ; the operation 15
0304: 4400  pushb 0           
0305: 4401  pushb 1           
0306: 440C  pushb 12          
0307: 4400  pushb 0           
0308: 4405  pushb 5           
0309: 4407  pushb 7           
030A: 2300  push.w 16558      
030B: 40AE  .word 16558
030C: 4432  pushb 50          
030D: 4E0E  sysCall 14        ; olol_setItemProperty(50, 16558 "Dagger "Assassin"", 7, 5, 0, 12, 1, 0, ?, 50) [the id 14]
030E: 4C0A  addSP 10          
030F: 2300  push.w 3000       
0310: 0BB8  .word 3000
0311: 4408  pushb 8           
0312: 4402  pushb 2           
0313: 510F  eval 15           ; the operation 15
0314: 2300  push.w 2048       
0315: 0800  .word 2048
0316: 510F  eval 15           ; the operation 15
0317: 2300  push.w 4096       
0318: 1000  .word 4096
0319: 510F  eval 15           ; the operation 15
031A: 4404  pushb 4           
031B: 510F  eval 15           ; the operation 15
031C: 4400  pushb 0           
031D: 4401  pushb 1           
031E: 442D  pushb 45          
031F: 4400  pushb 0           
0320: 4405  pushb 5           
0321: 4435  pushb 53          
0322: 2300  push.w 16559      
0323: 40AF  .word 16559
0324: 4433  pushb 51          
0325: 4E0E  sysCall 14        ; olol_setItemProperty(51, 16559 "Jewelled Dagger", 53, 5, 0, 45, 1, 0, ?, 3000) [the id 14]
0326: 4C0A  addSP 10          
0327: 2300  push.w 175        
0328: 00AF  .word 175
0329: 4408  pushb 8           
032A: 4402  pushb 2           
032B: 510F  eval 15           ; the operation 15
032C: 4400  pushb 0           
032D: 4400  pushb 0           
032E: 441E  pushb 30          
032F: 4400  pushb 0           
0330: 4405  pushb 5           
0331: 4408  pushb 8           
0332: 2300  push.w 16560      
0333: 40B0  .word 16560
0334: 4434  pushb 52          
0335: 4E0E  sysCall 14        ; olol_setItemProperty(52, 16560 "Great axe", 8, 5, 0, 30, 0, 0, ?, 175) [the id 14]
0336: 4C0A  addSP 10          
0337: 2300  push.w 350        
0338: 015E  .word 350
0339: 4408  pushb 8           
033A: 4402  pushb 2           
033B: 510F  eval 15           ; the operation 15
033C: 4400  pushb 0           
033D: 4400  pushb 0           
033E: 441E  pushb 30          
033F: 4400  pushb 0           
0340: 4405  pushb 5           
0341: 4408  pushb 8           
0342: 2300  push.w 16561      
0343: 40B1  .word 16561
0344: 4435  pushb 53          
0345: 4E0E  sysCall 14        ; olol_setItemProperty(53, 16561 "Great axe "Master"", 8, 5, 0, 30, 0, 0, ?, 350) [the id 14]
0346: 4C0A  addSP 10          
0347: 4464  pushb 100         
0348: 4408  pushb 8           
0349: 4402  pushb 2           
034A: 510F  eval 15           ; the operation 15
034B: 4400  pushb 0           
034C: 4400  pushb 0           
034D: 441E  pushb 30          
034E: 4400  pushb 0           
034F: 4405  pushb 5           
0350: 4408  pushb 8           
0351: 2300  push.w 16562      
0352: 40B2  .word 16562
0353: 4436  pushb 54          
0354: 4E0E  sysCall 14        ; olol_setItemProperty(54, 16562 "Great axe "Meister"", 8, 5, 0, 30, 0, 0, ?, 100) [the id 14]
0355: 4C0A  addSP 10          
0356: 2300  push.w 225        
0357: 00E1  .word 225
0358: 4408  pushb 8           
0359: 4402  pushb 2           
035A: 510F  eval 15           ; the operation 15
035B: 4400  pushb 0           
035C: 4400  pushb 0           
035D: 4424  pushb 36          
035E: 4400  pushb 0           
035F: 4405  pushb 5           
0360: 4408  pushb 8           
0361: 2300  push.w 16564      
0362: 40B4  .word 16564
0363: 4437  pushb 55          
0364: 4E0E  sysCall 14        ; olol_setItemProperty(55, 16564 "Great axe "Reaper"", 8, 5, 0, 36, 0, 0, ?, 225) [the id 14]
0365: 4C0A  addSP 10          
0366: 2300  push.w 275        
0367: 0113  .word 275
0368: 4408  pushb 8           
0369: 4402  pushb 2           
036A: 510F  eval 15           ; the operation 15
036B: 4400  pushb 0           
036C: 4400  pushb 0           
036D: 4427  pushb 39          
036E: 4400  pushb 0           
036F: 4405  pushb 5           
0370: 4408  pushb 8           
0371: 2300  push.w 16565      
0372: 40B5  .word 16565
0373: 4438  pushb 56          
0374: 4E0E  sysCall 14        ; olol_setItemProperty(56, 16565 "Great axe "Death"", 8, 5, 0, 39, 0, 0, ?, 275) [the id 14]
0375: 4C0A  addSP 10          
0376: 2300  push.w 325        
0377: 0145  .word 325
0378: 4408  pushb 8           
0379: 4402  pushb 2           
037A: 510F  eval 15           ; the operation 15
037B: 4400  pushb 0           
037C: 4400  pushb 0           
037D: 442A  pushb 42          
037E: 4400  pushb 0           
037F: 4405  pushb 5           
0380: 4408  pushb 8           
0381: 2300  push.w 16566      
0382: 40B6  .word 16566
0383: 4439  pushb 57          
0384: 4E0E  sysCall 14        ; olol_setItemProperty(57, 16566 "Great axe "Brimstone"", 8, 5, 0, 42, 0, 0, ?, 325) [the id 14]
0385: 4C0A  addSP 10          
0386: 2300  push.w 375        
0387: 0177  .word 375
0388: 4408  pushb 8           
0389: 4402  pushb 2           
038A: 510F  eval 15           ; the operation 15
038B: 4400  pushb 0           
038C: 4400  pushb 0           
038D: 442D  pushb 45          
038E: 4400  pushb 0           
038F: 4405  pushb 5           
0390: 4408  pushb 8           
0391: 2300  push.w 16567      
0392: 40B7  .word 16567
0393: 443A  pushb 58          
0394: 4E0E  sysCall 14        ; olol_setItemProperty(58, 16567 "Great axe "Executioner"", 8, 5, 0, 45, 0, 0, ?, 375) [the id 14]
0395: 4C0A  addSP 10          
0396: 4419  pushb 25          
0397: 4408  pushb 8           
0398: 4402  pushb 2           
0399: 510F  eval 15           ; the operation 15
039A: 4400  pushb 0           
039B: 4402  pushb 2           
039C: 440F  pushb 15          
039D: 4400  pushb 0           
039E: 4405  pushb 5           
039F: 4438  pushb 56          
03A0: 2300  push.w 16568      
03A1: 40B8  .word 16568
03A2: 443B  pushb 59          
03A3: 4E0E  sysCall 14        ; olol_setItemProperty(59, 16568 "Sledge", 56, 5, 0, 15, 2, 0, ?, 25) [the id 14]
03A4: 4C0A  addSP 10          
03A5: 4464  pushb 100         
03A6: 4408  pushb 8           
03A7: 4402  pushb 2           
03A8: 510F  eval 15           ; the operation 15
03A9: 4400  pushb 0           
03AA: 4402  pushb 2           
03AB: 4428  pushb 40          
03AC: 4400  pushb 0           
03AD: 4405  pushb 5           
03AE: 4438  pushb 56          
03AF: 2300  push.w 16569      
03B0: 40B9  .word 16569
03B1: 443C  pushb 60          
03B2: 4E0E  sysCall 14        ; olol_setItemProperty(60, 16569 "Great maul", 56, 5, 0, 40, 2, 0, ?, 100) [the id 14]
03B3: 4C0A  addSP 10          
03B4: 447D  pushb 125         
03B5: 4408  pushb 8           
03B6: 4402  pushb 2           
03B7: 510F  eval 15           ; the operation 15
03B8: 4400  pushb 0           
03B9: 4402  pushb 2           
03BA: 442C  pushb 44          
03BB: 4400  pushb 0           
03BC: 4405  pushb 5           
03BD: 4438  pushb 56          
03BE: 2300  push.w 16570      
03BF: 40BA  .word 16570
03C0: 443D  pushb 61          
03C1: 4E0E  sysCall 14        ; olol_setItemProperty(61, 16570 "Great maul "Hammerhead"", 56, 5, 0, 44, 2, 0, ?, 125) [the id 14]
03C2: 4C0A  addSP 10          
03C3: 2300  push.w 150        
03C4: 0096  .word 150
03C5: 4408  pushb 8           
03C6: 4402  pushb 2           
03C7: 510F  eval 15           ; the operation 15
03C8: 4400  pushb 0           
03C9: 4402  pushb 2           
03CA: 4430  pushb 48          
03CB: 4400  pushb 0           
03CC: 4405  pushb 5           
03CD: 4438  pushb 56          
03CE: 2300  push.w 16571      
03CF: 40BB  .word 16571
03D0: 443E  pushb 62          
03D1: 4E0E  sysCall 14        ; olol_setItemProperty(62, 16571 "Great maul "Pillage"", 56, 5, 0, 48, 2, 0, ?, 150) [the id 14]
03D2: 4C0A  addSP 10          
03D3: 2300  push.w 200        
03D4: 00C8  .word 200
03D5: 4408  pushb 8           
03D6: 4402  pushb 2           
03D7: 510F  eval 15           ; the operation 15
03D8: 4400  pushb 0           
03D9: 4402  pushb 2           
03DA: 4434  pushb 52          
03DB: 4400  pushb 0           
03DC: 4405  pushb 5           
03DD: 4438  pushb 56          
03DE: 2300  push.w 16572      
03DF: 40BC  .word 16572
03E0: 443F  pushb 63          
03E1: 4E0E  sysCall 14        ; olol_setItemProperty(63, 16572 "Great maul "Thor's Fist"", 56, 5, 0, 52, 2, 0, ?, 200) [the id 14]
03E2: 4C0A  addSP 10          
03E3: 2300  push.w 300        
03E4: 012C  .word 300
03E5: 4408  pushb 8           
03E6: 4402  pushb 2           
03E7: 510F  eval 15           ; the operation 15
03E8: 4400  pushb 0           
03E9: 4402  pushb 2           
03EA: 4438  pushb 56          
03EB: 4400  pushb 0           
03EC: 4405  pushb 5           
03ED: 4438  pushb 56          
03EE: 2300  push.w 16573      
03EF: 40BD  .word 16573
03F0: 4440  pushb 64          
03F1: 4E0E  sysCall 14        ; olol_setItemProperty(64, 16573 "Great maul "Thunder"", 56, 5, 0, 56, 2, 0, ?, 300) [the id 14]
03F2: 4C0A  addSP 10          
03F3: 2300  push.w 300        
03F4: 012C  .word 300
03F5: 4408  pushb 8           
03F6: 4402  pushb 2           
03F7: 510F  eval 15           ; the operation 15
03F8: 4400  pushb 0           
03F9: 4402  pushb 2           
03FA: 443C  pushb 60          
03FB: 4400  pushb 0           
03FC: 4405  pushb 5           
03FD: 4438  pushb 56          
03FE: 2300  push.w 16574      
03FF: 40BE  .word 16574
0400: 4441  pushb 65          
0401: 4E0E  sysCall 14        ; olol_setItemProperty(65, 16574 "Great maul "Armageddon"", 56, 5, 0, 60, 2, 0, ?, 300) [the id 14]
0402: 4C0A  addSP 10          
0403: 2300  push.w 175        
0404: 00AF  .word 175
0405: 4408  pushb 8           
0406: 2300  push.w 1024       
0407: 0400  .word 1024
0408: 510F  eval 15           ; the operation 15
0409: 4400  pushb 0           
040A: 4414  pushb 20          
040B: 4402  pushb 2           
040C: 440B  pushb 11          
040D: 4405  pushb 5           
040E: 4419  pushb 25          
040F: 2300  push.w 16575      
0410: 40BF  .word 16575
0411: 4442  pushb 66          
0412: 4E0E  sysCall 14        ; olol_setItemProperty(66, 16575 "Great bow", 25, 5, 11, 2, 20, 0, ?, 175) [the id 14]
0413: 4C0A  addSP 10          
0414: 2300  push.w 200        
0415: 00C8  .word 200
0416: 4408  pushb 8           
0417: 2300  push.w 1024       
0418: 0400  .word 1024
0419: 510F  eval 15           ; the operation 15
041A: 4400  pushb 0           
041B: 4416  pushb 22          
041C: 4402  pushb 2           
041D: 440B  pushb 11          
041E: 4405  pushb 5           
041F: 4419  pushb 25          
0420: 2300  push.w 16576      
0421: 40C0  .word 16576
0422: 4443  pushb 67          
0423: 4E0E  sysCall 14        ; olol_setItemProperty(67, 16576 "Great bow "Tracker"", 25, 5, 11, 2, 22, 0, ?, 200) [the id 14]
0424: 4C0A  addSP 10          
0425: 2300  push.w 225        
0426: 00E1  .word 225
0427: 4408  pushb 8           
0428: 2300  push.w 1024       
0429: 0400  .word 1024
042A: 510F  eval 15           ; the operation 15
042B: 4400  pushb 0           
042C: 4418  pushb 24          
042D: 4402  pushb 2           
042E: 440B  pushb 11          
042F: 4405  pushb 5           
0430: 4419  pushb 25          
0431: 2300  push.w 16577      
0432: 40C1  .word 16577
0433: 4444  pushb 68          
0434: 4E0E  sysCall 14        ; olol_setItemProperty(68, 16577 "Peregrin great bow", 25, 5, 11, 2, 24, 0, ?, 225) [the id 14]
0435: 4C0A  addSP 10          
0436: 2300  push.w 300        
0437: 012C  .word 300
0438: 4408  pushb 8           
0439: 2300  push.w 1024       
043A: 0400  .word 1024
043B: 510F  eval 15           ; the operation 15
043C: 4400  pushb 0           
043D: 441E  pushb 30          
043E: 4402  pushb 2           
043F: 440B  pushb 11          
0440: 4405  pushb 5           
0441: 4419  pushb 25          
0442: 2300  push.w 16580      
0443: 40C4  .word 16580
0444: 4445  pushb 69          
0445: 4E0E  sysCall 14        ; olol_setItemProperty(69, 16580 "Great bow "Darkness"", 25, 5, 11, 2, 30, 0, ?, 300) [the id 14]
0446: 4C0A  addSP 10          
0447: 2300  push.w 300        
0448: 012C  .word 300
0449: 4408  pushb 8           
044A: 4402  pushb 2           
044B: 510F  eval 15           ; the operation 15
044C: 4400  pushb 0           
044D: 4401  pushb 1           
044E: 4428  pushb 40          
044F: 4400  pushb 0           
0450: 4405  pushb 5           
0451: 4406  pushb 6           
0452: 2300  push.w 16581      
0453: 40C5  .word 16581
0454: 4446  pushb 70          
0455: 4E0E  sysCall 14        ; olol_setItemProperty(70, 16581 "Great sword", 6, 5, 0, 40, 1, 0, ?, 300) [the id 14]
0456: 4C0A  addSP 10          
0457: 2300  push.w 350        
0458: 015E  .word 350
0459: 4408  pushb 8           
045A: 4402  pushb 2           
045B: 510F  eval 15           ; the operation 15
045C: 4400  pushb 0           
045D: 4401  pushb 1           
045E: 4430  pushb 48          
045F: 4400  pushb 0           
0460: 4405  pushb 5           
0461: 4406  pushb 6           
0462: 2300  push.w 16584      
0463: 40C8  .word 16584
0464: 4447  pushb 71          
0465: 4E0E  sysCall 14        ; olol_setItemProperty(71, 16584 "Great sword "Trouble"", 6, 5, 0, 48, 1, 0, ?, 350) [the id 14]
0466: 4C0A  addSP 10          
0467: 2300  push.w 425        
0468: 01A9  .word 425
0469: 4408  pushb 8           
046A: 4402  pushb 2           
046B: 510F  eval 15           ; the operation 15
046C: 4400  pushb 0           
046D: 4401  pushb 1           
046E: 4434  pushb 52          
046F: 4400  pushb 0           
0470: 4405  pushb 5           
0471: 4406  pushb 6           
0472: 2300  push.w 16585      
0473: 40C9  .word 16585
0474: 4448  pushb 72          
0475: 4E0E  sysCall 14        ; olol_setItemProperty(72, 16585 "Eagle great sword", 6, 5, 0, 52, 1, 0, ?, 425) [the id 14]
0476: 4C0A  addSP 10          
0477: 2300  push.w 475        
0478: 01DB  .word 475
0479: 4408  pushb 8           
047A: 4402  pushb 2           
047B: 510F  eval 15           ; the operation 15
047C: 4400  pushb 0           
047D: 4401  pushb 1           
047E: 4438  pushb 56          
047F: 4400  pushb 0           
0480: 4405  pushb 5           
0481: 4406  pushb 6           
0482: 2300  push.w 16586      
0483: 40CA  .word 16586
0484: 4449  pushb 73          
0485: 4E0E  sysCall 14        ; olol_setItemProperty(73, 16586 "Great sword "Doom"", 6, 5, 0, 56, 1, 0, ?, 475) [the id 14]
0486: 4C0A  addSP 10          
0487: 2300  push.w 550        
0488: 0226  .word 550
0489: 4408  pushb 8           
048A: 4402  pushb 2           
048B: 510F  eval 15           ; the operation 15
048C: 4400  pushb 0           
048D: 4401  pushb 1           
048E: 443C  pushb 60          
048F: 4400  pushb 0           
0490: 4405  pushb 5           
0491: 4406  pushb 6           
0492: 2300  push.w 16587      
0493: 40CB  .word 16587
0494: 444A  pushb 74          
0495: 4E0E  sysCall 14        ; olol_setItemProperty(74, 16587 "Great sword "Justice"", 6, 5, 0, 60, 1, 0, ?, 550) [the id 14]
0496: 4C0A  addSP 10          
0497: 2300  push.w 250        
0498: 00FA  .word 250
0499: 4408  pushb 8           
049A: 4402  pushb 2           
049B: 510F  eval 15           ; the operation 15
049C: 4400  pushb 0           
049D: 4400  pushb 0           
049E: 4428  pushb 40          
049F: 4400  pushb 0           
04A0: 4405  pushb 5           
04A1: 440D  pushb 13          
04A2: 2300  push.w 16588      
04A3: 40CC  .word 16588
04A4: 444B  pushb 75          
04A5: 4E0E  sysCall 14        ; olol_setItemProperty(75, 16588 "Halberd", 13, 5, 0, 40, 0, 0, ?, 250) [the id 14]
04A6: 4C0A  addSP 10          
04A7: 2300  push.w 300        
04A8: 012C  .word 300
04A9: 4408  pushb 8           
04AA: 4402  pushb 2           
04AB: 510F  eval 15           ; the operation 15
04AC: 4400  pushb 0           
04AD: 4400  pushb 0           
04AE: 442C  pushb 44          
04AF: 4400  pushb 0           
04B0: 4405  pushb 5           
04B1: 440D  pushb 13          
04B2: 2300  push.w 16589      
04B3: 40CD  .word 16589
04B4: 444C  pushb 76          
04B5: 4E0E  sysCall 14        ; olol_setItemProperty(76, 16589 "Halberd "Sever"", 13, 5, 0, 44, 0, 0, ?, 300) [the id 14]
04B6: 4C0A  addSP 10          
04B7: 447D  pushb 125         
04B8: 4408  pushb 8           
04B9: 4402  pushb 2           
04BA: 510F  eval 15           ; the operation 15
04BB: 4400  pushb 0           
04BC: 4400  pushb 0           
04BD: 4434  pushb 52          
04BE: 4400  pushb 0           
04BF: 4405  pushb 5           
04C0: 440D  pushb 13          
04C1: 2300  push.w 16591      
04C2: 40CF  .word 16591
04C3: 444D  pushb 77          
04C4: 4E0E  sysCall 14        ; olol_setItemProperty(77, 16591 "Halberd "Widow"", 13, 5, 0, 52, 0, 0, ?, 125) [the id 14]
04C5: 4C0A  addSP 10          
04C6: 2300  push.w 450        
04C7: 01C2  .word 450
04C8: 4408  pushb 8           
04C9: 4402  pushb 2           
04CA: 510F  eval 15           ; the operation 15
04CB: 4400  pushb 0           
04CC: 4400  pushb 0           
04CD: 443C  pushb 60          
04CE: 4400  pushb 0           
04CF: 4405  pushb 5           
04D0: 440D  pushb 13          
04D1: 2300  push.w 16593      
04D2: 40D1  .word 16593
04D3: 444E  pushb 78          
04D4: 4E0E  sysCall 14        ; olol_setItemProperty(78, 16593 "Halberd "Death's Hand"", 13, 5, 0, 60, 0, 0, ?, 450) [the id 14]
04D5: 4C0A  addSP 10          
04D6: 4400  pushb 0           
04D7: 4402  pushb 2           
04D8: 4400  pushb 0           
04D9: 4400  pushb 0           
04DA: 4400  pushb 0           
04DB: 2300  push.w 255        
04DC: 00FF  .word 255
04DD: 4400  pushb 0           
04DE: 4426  pushb 38          
04DF: 2300  push.w 16594      
04E0: 40D2  .word 16594
04E1: 444F  pushb 79          
04E2: 4E0E  sysCall 14        ; olol_setItemProperty(79, 16594 "Horseshoe", 38, 0, 255, 0, 0, 0, 2, 0) [the id 14]
04E3: 4C0A  addSP 10          
04E4: 4405  pushb 5           
04E5: 4402  pushb 2           
04E6: 4400  pushb 0           
04E7: 4400  pushb 0           
04E8: 4400  pushb 0           
04E9: 2300  push.w 255        
04EA: 00FF  .word 255
04EB: 4400  pushb 0           
04EC: 4426  pushb 38          
04ED: 2300  push.w 16595      
04EE: 40D3  .word 16595
04EF: 4450  pushb 80          
04F0: 4E0E  sysCall 14        ; olol_setItemProperty(80, 16595 "Bronze horseshoe", 38, 0, 255, 0, 0, 0, 2, 5) [the id 14]
04F1: 4C0A  addSP 10          
04F2: 4408  pushb 8           
04F3: 4402  pushb 2           
04F4: 4400  pushb 0           
04F5: 4400  pushb 0           
04F6: 4400  pushb 0           
04F7: 2300  push.w 255        
04F8: 00FF  .word 255
04F9: 4400  pushb 0           
04FA: 4426  pushb 38          
04FB: 2300  push.w 16597      
04FC: 40D5  .word 16597
04FD: 4410  pushb 16          
04FE: 4E0E  sysCall 14        ; olol_setItemProperty(16, 16597 "Dwarvish horseshoe", 38, 0, 255, 0, 0, 0, 2, 8) [the id 14]
04FF: 4C0A  addSP 10          
0500: 447D  pushb 125         
0501: 4408  pushb 8           
0502: 4402  pushb 2           
0503: 510F  eval 15           ; the operation 15
0504: 4400  pushb 0           
0505: 4401  pushb 1           
0506: 4414  pushb 20          
0507: 4400  pushb 0           
0508: 4405  pushb 5           
0509: 4405  pushb 5           
050A: 2300  push.w 16598      
050B: 40D6  .word 16598
050C: 4451  pushb 81          
050D: 4E0E  sysCall 14        ; olol_setItemProperty(81, 16598 "Long sword", 5, 5, 0, 20, 1, 0, ?, 125) [the id 14]
050E: 4C0A  addSP 10          
050F: 2300  push.w 250        
0510: 00FA  .word 250
0511: 4408  pushb 8           
0512: 4402  pushb 2           
0513: 510F  eval 15           ; the operation 15
0514: 4400  pushb 0           
0515: 4401  pushb 1           
0516: 4414  pushb 20          
0517: 4400  pushb 0           
0518: 4405  pushb 5           
0519: 442D  pushb 45          
051A: 2300  push.w 16599      
051B: 40D7  .word 16599
051C: 4452  pushb 82          
051D: 4E0E  sysCall 14        ; olol_setItemProperty(82, 16599 "Long sword "Entropy"", 45, 5, 0, 20, 1, 0, ?, 250) [the id 14]
051E: 4C0A  addSP 10          
051F: 2300  push.w 150        
0520: 0096  .word 150
0521: 4408  pushb 8           
0522: 4402  pushb 2           
0523: 510F  eval 15           ; the operation 15
0524: 4405  pushb 5           
0525: 4401  pushb 1           
0526: 4414  pushb 20          
0527: 4400  pushb 0           
0528: 4405  pushb 5           
0529: 442C  pushb 44          
052A: 2300  push.w 16600      
052B: 40D8  .word 16600
052C: 4453  pushb 83          
052D: 4E0E  sysCall 14        ; olol_setItemProperty(83, 16600 "Long sword "Protector"", 44, 5, 0, 20, 1, 5, ?, 150) [the id 14]
052E: 4C0A  addSP 10          
052F: 2300  push.w 175        
0530: 00AF  .word 175
0531: 4408  pushb 8           
0532: 4402  pushb 2           
0533: 510F  eval 15           ; the operation 15
0534: 4400  pushb 0           
0535: 4401  pushb 1           
0536: 4416  pushb 22          
0537: 4400  pushb 0           
0538: 4405  pushb 5           
0539: 442F  pushb 47          
053A: 2300  push.w 16601      
053B: 40D9  .word 16601
053C: 4454  pushb 84          
053D: 4E0E  sysCall 14        ; olol_setItemProperty(84, 16601 "Long sword "Flayer"", 47, 5, 0, 22, 1, 0, ?, 175) [the id 14]
053E: 4C0A  addSP 10          
053F: 2300  push.w 175        
0540: 00AF  .word 175
0541: 4408  pushb 8           
0542: 4402  pushb 2           
0543: 510F  eval 15           ; the operation 15
0544: 4400  pushb 0           
0545: 4401  pushb 1           
0546: 441B  pushb 27          
0547: 4400  pushb 0           
0548: 4405  pushb 5           
0549: 442E  pushb 46          
054A: 2300  push.w 16602      
054B: 40DA  .word 16602
054C: 4455  pushb 85          
054D: 4E0E  sysCall 14        ; olol_setItemProperty(85, 16602 "Long sword "Gnarl"", 46, 5, 0, 27, 1, 0, ?, 175) [the id 14]
054E: 4C0A  addSP 10          
054F: 2300  push.w 175        
0550: 00AF  .word 175
0551: 4408  pushb 8           
0552: 4402  pushb 2           
0553: 510F  eval 15           ; the operation 15
0554: 4400  pushb 0           
0555: 4401  pushb 1           
0556: 441B  pushb 27          
0557: 4400  pushb 0           
0558: 4405  pushb 5           
0559: 442C  pushb 44          
055A: 2300  push.w 16603      
055B: 40DB  .word 16603
055C: 4456  pushb 86          
055D: 4E0E  sysCall 14        ; olol_setItemProperty(86, 16603 "Long sword "Gnash"", 44, 5, 0, 27, 1, 0, ?, 175) [the id 14]
055E: 4C0A  addSP 10          
055F: 2300  push.w 300        
0560: 012C  .word 300
0561: 4408  pushb 8           
0562: 4402  pushb 2           
0563: 510F  eval 15           ; the operation 15
0564: 4400  pushb 0           
0565: 4401  pushb 1           
0566: 4418  pushb 24          
0567: 4400  pushb 0           
0568: 4405  pushb 5           
0569: 442D  pushb 45          
056A: 2300  push.w 16604      
056B: 40DC  .word 16604
056C: 4457  pushb 87          
056D: 4E0E  sysCall 14        ; olol_setItemProperty(87, 16604 "Long sword "Snarl"", 45, 5, 0, 24, 1, 0, ?, 300) [the id 14]
056E: 4C0A  addSP 10          
056F: 2300  push.w 250        
0570: 00FA  .word 250
0571: 4408  pushb 8           
0572: 4402  pushb 2           
0573: 510F  eval 15           ; the operation 15
0574: 4400  pushb 0           
0575: 4401  pushb 1           
0576: 441A  pushb 26          
0577: 4400  pushb 0           
0578: 4405  pushb 5           
0579: 442E  pushb 46          
057A: 2300  push.w 16605      
057B: 40DD  .word 16605
057C: 4458  pushb 88          
057D: 4E0E  sysCall 14        ; olol_setItemProperty(88, 16605 "Long sword "Ares' Breath"", 46, 5, 0, 26, 1, 0, ?, 250) [the id 14]
057E: 4C0A  addSP 10          
057F: 2300  push.w 300        
0580: 012C  .word 300
0581: 4408  pushb 8           
0582: 4402  pushb 2           
0583: 510F  eval 15           ; the operation 15
0584: 4400  pushb 0           
0585: 4401  pushb 1           
0586: 441E  pushb 30          
0587: 4400  pushb 0           
0588: 4405  pushb 5           
0589: 442C  pushb 44          
058A: 2300  push.w 16607      
058B: 40DF  .word 16607
058C: 4459  pushb 89          
058D: 4E0E  sysCall 14        ; olol_setItemProperty(89, 16607 "Long sword "Life Taker"", 44, 5, 0, 30, 1, 0, ?, 300) [the id 14]
058E: 4C0A  addSP 10          
058F: 4428  pushb 40          
0590: 4408  pushb 8           
0591: 4402  pushb 2           
0592: 510F  eval 15           ; the operation 15
0593: 4400  pushb 0           
0594: 4402  pushb 2           
0595: 440D  pushb 13          
0596: 4400  pushb 0           
0597: 4405  pushb 5           
0598: 4402  pushb 2           
0599: 2300  push.w 16608      
059A: 40E0  .word 16608
059B: 445A  pushb 90          
059C: 4E0E  sysCall 14        ; olol_setItemProperty(90, 16608 "Mace", 2, 5, 0, 13, 2, 0, ?, 40) [the id 14]
059D: 4C0A  addSP 10          
059E: 4437  pushb 55          
059F: 4408  pushb 8           
05A0: 4402  pushb 2           
05A1: 510F  eval 15           ; the operation 15
05A2: 4401  pushb 1           
05A3: 4402  pushb 2           
05A4: 4410  pushb 16          
05A5: 4400  pushb 0           
05A6: 4405  pushb 5           
05A7: 4402  pushb 2           
05A8: 2300  push.w 16609      
05A9: 40E1  .word 16609
05AA: 445B  pushb 91          
05AB: 4E0E  sysCall 14        ; olol_setItemProperty(91, 16609 "Mace "Bouncer"", 2, 5, 0, 16, 2, 1, ?, 55) [the id 14]
05AC: 4C0A  addSP 10          
05AD: 4432  pushb 50          
05AE: 4408  pushb 8           
05AF: 4402  pushb 2           
05B0: 510F  eval 15           ; the operation 15
05B1: 4400  pushb 0           
05B2: 4402  pushb 2           
05B3: 4411  pushb 17          
05B4: 4400  pushb 0           
05B5: 4405  pushb 5           
05B6: 4402  pushb 2           
05B7: 2300  push.w 16610      
05B8: 40E2  .word 16610
05B9: 445C  pushb 92          
05BA: 4E0E  sysCall 14        ; olol_setItemProperty(92, 16610 "Mace "Puma"", 2, 5, 0, 17, 2, 0, ?, 50) [the id 14]
05BB: 4C0A  addSP 10          
05BC: 443C  pushb 60          
05BD: 4408  pushb 8           
05BE: 4402  pushb 2           
05BF: 510F  eval 15           ; the operation 15
05C0: 4403  pushb 3           
05C1: 4401  pushb 1           
05C2: 4410  pushb 16          
05C3: 4400  pushb 0           
05C4: 4405  pushb 5           
05C5: 4403  pushb 3           
05C6: 2300  push.w 16612      
05C7: 40E4  .word 16612
05C8: 445D  pushb 93          
05C9: 4E0E  sysCall 14        ; olol_setItemProperty(93, 16612 "Rapier", 3, 5, 0, 16, 1, 3, ?, 60) [the id 14]
05CA: 4C0A  addSP 10          
05CB: 2300  push.w 150        
05CC: 0096  .word 150
05CD: 4408  pushb 8           
05CE: 4402  pushb 2           
05CF: 510F  eval 15           ; the operation 15
05D0: 4403  pushb 3           
05D1: 4401  pushb 1           
05D2: 4410  pushb 16          
05D3: 4400  pushb 0           
05D4: 4405  pushb 5           
05D5: 4403  pushb 3           
05D6: 2300  push.w 16613      
05D7: 40E5  .word 16613
05D8: 445E  pushb 94          
05D9: 4E0E  sysCall 14        ; olol_setItemProperty(94, 16613 "Rapier "Coup D' Grace"", 3, 5, 0, 16, 1, 3, ?, 150) [the id 14]
05DA: 4C0A  addSP 10          
05DB: 444B  pushb 75          
05DC: 4408  pushb 8           
05DD: 4402  pushb 2           
05DE: 510F  eval 15           ; the operation 15
05DF: 4403  pushb 3           
05E0: 4401  pushb 1           
05E1: 4412  pushb 18          
05E2: 4400  pushb 0           
05E3: 4405  pushb 5           
05E4: 4403  pushb 3           
05E5: 2300  push.w 16614      
05E6: 40E6  .word 16614
05E7: 445F  pushb 95          
05E8: 4E0E  sysCall 14        ; olol_setItemProperty(95, 16614 "Rapier "Ripper"", 3, 5, 0, 18, 1, 3, ?, 75) [the id 14]
05E9: 4C0A  addSP 10          
05EA: 445A  pushb 90          
05EB: 4408  pushb 8           
05EC: 4402  pushb 2           
05ED: 510F  eval 15           ; the operation 15
05EE: 4403  pushb 3           
05EF: 4401  pushb 1           
05F0: 4414  pushb 20          
05F1: 4400  pushb 0           
05F2: 4405  pushb 5           
05F3: 4403  pushb 3           
05F4: 2300  push.w 16615      
05F5: 40E7  .word 16615
05F6: 4460  pushb 96          
05F7: 4E0E  sysCall 14        ; olol_setItemProperty(96, 16615 "Rapier "Dicer"", 3, 5, 0, 20, 1, 3, ?, 90) [the id 14]
05F8: 4C0A  addSP 10          
05F9: 4469  pushb 105         
05FA: 4408  pushb 8           
05FB: 4402  pushb 2           
05FC: 510F  eval 15           ; the operation 15
05FD: 4403  pushb 3           
05FE: 4401  pushb 1           
05FF: 4417  pushb 23          
0600: 4400  pushb 0           
0601: 4405  pushb 5           
0602: 4403  pushb 3           
0603: 2300  push.w 16616      
0604: 40E8  .word 16616
0605: 4461  pushb 97          
0606: 4E0E  sysCall 14        ; olol_setItemProperty(97, 16616 "Rapier "Talon"", 3, 5, 0, 23, 1, 3, ?, 105) [the id 14]
0607: 4C0A  addSP 10          
0608: 440A  pushb 10          
0609: 4408  pushb 8           
060A: 4400  pushb 0           
060B: 4402  pushb 2           
060C: 4402  pushb 2           
060D: 4402  pushb 2           
060E: 4405  pushb 5           
060F: 4437  pushb 55          
0610: 2300  push.w 16617      
0611: 40E9  .word 16617
0612: 4462  pushb 98          
0613: 4E0E  sysCall 14        ; olol_setItemProperty(98, 16617 "Lump of coal", 55, 5, 2, 2, 2, 0, 8, 10) [the id 14]
0614: 4C0A  addSP 10          
0615: 4400  pushb 0           
0616: 4408  pushb 8           
0617: 4400  pushb 0           
0618: 4402  pushb 2           
0619: 4402  pushb 2           
061A: 4402  pushb 2           
061B: 4405  pushb 5           
061C: 4423  pushb 35          
061D: 2300  push.w 16618      
061E: 40EA  .word 16618
061F: 4463  pushb 99          
0620: 4E0E  sysCall 14        ; olol_setItemProperty(99, 16618 "Rock", 35, 5, 2, 2, 2, 0, 8, 0) [the id 14]
0621: 4C0A  addSP 10          
0622: 4401  pushb 1           
0623: 4408  pushb 8           
0624: 4400  pushb 0           
0625: 4402  pushb 2           
0626: 4403  pushb 3           
0627: 4402  pushb 2           
0628: 4405  pushb 5           
0629: 4423  pushb 35          
062A: 2300  push.w 16619      
062B: 40EB  .word 16619
062C: 4464  pushb 100         
062D: 4E0E  sysCall 14        ; olol_setItemProperty(100, 16619 "Granite rock", 35, 5, 2, 3, 2, 0, 8, 1) [the id 14]
062E: 4C0A  addSP 10          
062F: 4400  pushb 0           
0630: 4408  pushb 8           
0631: 4400  pushb 0           
0632: 4402  pushb 2           
0633: 4403  pushb 3           
0634: 4402  pushb 2           
0635: 4405  pushb 5           
0636: 4423  pushb 35          
0637: 2300  push.w 16621      
0638: 40ED  .word 16621
0639: 4465  pushb 101         
063A: 4E0E  sysCall 14        ; olol_setItemProperty(101, 16621 "Smooth rock", 35, 5, 2, 3, 2, 0, 8, 0) [the id 14]
063B: 4C0A  addSP 10          
063C: 2300  push.w 200        
063D: 00C8  .word 200
063E: 4408  pushb 8           
063F: 4402  pushb 2           
0640: 510F  eval 15           ; the operation 15
0641: 4400  pushb 0           
0642: 4400  pushb 0           
0643: 440C  pushb 12          
0644: 4400  pushb 0           
0645: 4405  pushb 5           
0646: 4404  pushb 4           
0647: 2300  push.w 16622      
0648: 40EE  .word 16622
0649: 4466  pushb 102         
064A: 4E0E  sysCall 14        ; olol_setItemProperty(102, 16622 "Saber", 4, 5, 0, 12, 0, 0, ?, 200) [the id 14]
064B: 4C0A  addSP 10          
064C: 2300  push.w 150        
064D: 0096  .word 150
064E: 4408  pushb 8           
064F: 4402  pushb 2           
0650: 510F  eval 15           ; the operation 15
0651: 440D  pushb 13          
0652: 4400  pushb 0           
0653: 440D  pushb 13          
0654: 4400  pushb 0           
0655: 4405  pushb 5           
0656: 4404  pushb 4           
0657: 2300  push.w 16625      
0658: 40F1  .word 16625
0659: 4467  pushb 103         
065A: 4E0E  sysCall 14        ; olol_setItemProperty(103, 16625 "Sabre "Cutter"", 4, 5, 0, 13, 0, 13, ?, 150) [the id 14]
065B: 4C0A  addSP 10          
065C: 2300  push.w 150        
065D: 0096  .word 150
065E: 4408  pushb 8           
065F: 4402  pushb 2           
0660: 510F  eval 15           ; the operation 15
0661: 4403  pushb 3           
0662: 4400  pushb 0           
0663: 440D  pushb 13          
0664: 4400  pushb 0           
0665: 4405  pushb 5           
0666: 4404  pushb 4           
0667: 2300  push.w 16626      
0668: 40F2  .word 16626
0669: 4468  pushb 104         
066A: 4E0E  sysCall 14        ; olol_setItemProperty(104, 16626 "Sabre "Gutter"", 4, 5, 0, 13, 0, 3, ?, 150) [the id 14]
066B: 4C0A  addSP 10          
066C: 4464  pushb 100         
066D: 4408  pushb 8           
066E: 4402  pushb 2           
066F: 510F  eval 15           ; the operation 15
0670: 4403  pushb 3           
0671: 4400  pushb 0           
0672: 440E  pushb 14          
0673: 4400  pushb 0           
0674: 4405  pushb 5           
0675: 4404  pushb 4           
0676: 2300  push.w 16627      
0677: 40F3  .word 16627
0678: 4469  pushb 105         
0679: 4E0E  sysCall 14        ; olol_setItemProperty(105, 16627 "Saber "Wolf"", 4, 5, 0, 14, 0, 3, ?, 100) [the id 14]
067A: 4C0A  addSP 10          
067B: 447D  pushb 125         
067C: 4408  pushb 8           
067D: 4402  pushb 2           
067E: 510F  eval 15           ; the operation 15
067F: 4403  pushb 3           
0680: 4400  pushb 0           
0681: 4410  pushb 16          
0682: 4400  pushb 0           
0683: 4405  pushb 5           
0684: 4404  pushb 4           
0685: 2300  push.w 16628      
0686: 40F4  .word 16628
0687: 4412  pushb 18          
0688: 4E0E  sysCall 14        ; olol_setItemProperty(18, 16628 "Saber "Cougar"", 4, 5, 0, 16, 0, 3, ?, 125) [the id 14]
0689: 4C0A  addSP 10          
068A: 2300  push.w 150        
068B: 0096  .word 150
068C: 4408  pushb 8           
068D: 4402  pushb 2           
068E: 510F  eval 15           ; the operation 15
068F: 4403  pushb 3           
0690: 4400  pushb 0           
0691: 4411  pushb 17          
0692: 4400  pushb 0           
0693: 4405  pushb 5           
0694: 4404  pushb 4           
0695: 2300  push.w 16629      
0696: 40F5  .word 16629
0697: 446A  pushb 106         
0698: 4E0E  sysCall 14        ; olol_setItemProperty(106, 16629 "Saber "Dragon's Tooth"", 4, 5, 0, 17, 0, 3, ?, 150) [the id 14]
0699: 4C0A  addSP 10          
069A: 4414  pushb 20          
069B: 4408  pushb 8           
069C: 4402  pushb 2           
069D: 510F  eval 15           ; the operation 15
069E: 4400  pushb 0           
069F: 4400  pushb 0           
06A0: 440F  pushb 15          
06A1: 4400  pushb 0           
06A2: 4405  pushb 5           
06A3: 4404  pushb 4           
06A4: 2300  push.w 16631      
06A5: 40F7  .word 16631
06A6: 446B  pushb 107         
06A7: 4E0E  sysCall 14        ; olol_setItemProperty(107, 16631 "Sickle", 4, 5, 0, 15, 0, 0, ?, 20) [the id 14]
06A8: 4C0A  addSP 10          
06A9: 4419  pushb 25          
06AA: 4408  pushb 8           
06AB: 4405  pushb 5           
06AC: 4402  pushb 2           
06AD: 440A  pushb 10          
06AE: 4400  pushb 0           
06AF: 4405  pushb 5           
06B0: 440B  pushb 11          
06B1: 2300  push.w 16633      
06B2: 40F9  .word 16633
06B3: 446C  pushb 108         
06B4: 4E0E  sysCall 14        ; olol_setItemProperty(108, 16633 "Staff", 11, 5, 0, 10, 2, 5, 8, 25) [the id 14]
06B5: 4C0A  addSP 10          
06B6: 4405  pushb 5           
06B7: 4408  pushb 8           
06B8: 4405  pushb 5           
06B9: 4402  pushb 2           
06BA: 440A  pushb 10          
06BB: 4400  pushb 0           
06BC: 4405  pushb 5           
06BD: 440B  pushb 11          
06BE: 2300  push.w 16635      
06BF: 40FB  .word 16635
06C0: 446D  pushb 109         
06C1: 4E0E  sysCall 14        ; olol_setItemProperty(109, 16635 "Staff "Gustavus"", 11, 5, 0, 10, 2, 5, 8, 5) [the id 14]
06C2: 4C0A  addSP 10          
06C3: 4423  pushb 35          
06C4: 4408  pushb 8           
06C5: 4405  pushb 5           
06C6: 4402  pushb 2           
06C7: 440B  pushb 11          
06C8: 4400  pushb 0           
06C9: 4405  pushb 5           
06CA: 440B  pushb 11          
06CB: 2300  push.w 16636      
06CC: 40FC  .word 16636
06CD: 446E  pushb 110         
06CE: 4E0E  sysCall 14        ; olol_setItemProperty(110, 16636 "Staff "Beater"", 11, 5, 0, 11, 2, 5, 8, 35) [the id 14]
06CF: 4C0A  addSP 10          
06D0: 442D  pushb 45          
06D1: 4408  pushb 8           
06D2: 4405  pushb 5           
06D3: 4402  pushb 2           
06D4: 440C  pushb 12          
06D5: 4400  pushb 0           
06D6: 4405  pushb 5           
06D7: 440B  pushb 11          
06D8: 2300  push.w 16637      
06D9: 40FD  .word 16637
06DA: 446F  pushb 111         
06DB: 4E0E  sysCall 14        ; olol_setItemProperty(111, 16637 "Staff "Gainful"", 11, 5, 0, 12, 2, 5, 8, 45) [the id 14]
06DC: 4C0A  addSP 10          
06DD: 4437  pushb 55          
06DE: 4408  pushb 8           
06DF: 4405  pushb 5           
06E0: 4402  pushb 2           
06E1: 440D  pushb 13          
06E2: 4400  pushb 0           
06E3: 4405  pushb 5           
06E4: 440B  pushb 11          
06E5: 2300  push.w 16638      
06E6: 40FE  .word 16638
06E7: 4470  pushb 112         
06E8: 4E0E  sysCall 14        ; olol_setItemProperty(112, 16638 "Staff "Tarsal"", 11, 5, 0, 13, 2, 5, 8, 55) [the id 14]
06E9: 4C0A  addSP 10          
06EA: 4441  pushb 65          
06EB: 4408  pushb 8           
06EC: 4405  pushb 5           
06ED: 4402  pushb 2           
06EE: 440E  pushb 14          
06EF: 4400  pushb 0           
06F0: 4405  pushb 5           
06F1: 440B  pushb 11          
06F2: 2300  push.w 16639      
06F3: 40FF  .word 16639
06F4: 4471  pushb 113         
06F5: 4E0E  sysCall 14        ; olol_setItemProperty(113, 16639 "Bloody staff", 11, 5, 0, 14, 2, 5, 8, 65) [the id 14]
06F6: 4C0A  addSP 10          
06F7: 2300  push.w 150        
06F8: 0096  .word 150
06F9: 4408  pushb 8           
06FA: 4405  pushb 5           
06FB: 4402  pushb 2           
06FC: 440F  pushb 15          
06FD: 4400  pushb 0           
06FE: 4405  pushb 5           
06FF: 440B  pushb 11          
0700: 2300  push.w 16640      
0701: 4100  .word 16640
0702: 4472  pushb 114         
0703: 4E0E  sysCall 14        ; olol_setItemProperty(114, 16640 "Death Stick", 11, 5, 0, 15, 2, 5, 8, 150) [the id 14]
0704: 4C0A  addSP 10          
0705: 440F  pushb 15          
0706: 4408  pushb 8           
0707: 4402  pushb 2           
0708: 510F  eval 15           ; the operation 15
0709: 4400  pushb 0           
070A: 4407  pushb 7           
070B: 4405  pushb 5           
070C: 440B  pushb 11          
070D: 4405  pushb 5           
070E: 440A  pushb 10          
070F: 2300  push.w 16641      
0710: 4101  .word 16641
0711: 4473  pushb 115         
0712: 4E0E  sysCall 14        ; olol_setItemProperty(115, 16641 "Star", 10, 5, 11, 5, 7, 0, ?, 15) [the id 14]
0713: 4C0A  addSP 10          
0714: 4414  pushb 20          
0715: 4408  pushb 8           
0716: 4402  pushb 2           
0717: 510F  eval 15           ; the operation 15
0718: 4400  pushb 0           
0719: 4408  pushb 8           
071A: 4405  pushb 5           
071B: 440B  pushb 11          
071C: 4405  pushb 5           
071D: 440A  pushb 10          
071E: 2300  push.w 16642      
071F: 4102  .word 16642
0720: 4474  pushb 116         
0721: 4E0E  sysCall 14        ; olol_setItemProperty(116, 16642 "Star "Shining"", 10, 5, 11, 5, 8, 0, ?, 20) [the id 14]
0722: 4C0A  addSP 10          
0723: 4419  pushb 25          
0724: 4408  pushb 8           
0725: 4402  pushb 2           
0726: 510F  eval 15           ; the operation 15
0727: 4400  pushb 0           
0728: 4409  pushb 9           
0729: 4405  pushb 5           
072A: 440B  pushb 11          
072B: 4405  pushb 5           
072C: 440A  pushb 10          
072D: 2300  push.w 16643      
072E: 4103  .word 16643
072F: 4475  pushb 117         
0730: 4E0E  sysCall 14        ; olol_setItemProperty(117, 16643 "Star "Shooting"", 10, 5, 11, 5, 9, 0, ?, 25) [the id 14]
0731: 4C0A  addSP 10          
0732: 441E  pushb 30          
0733: 4408  pushb 8           
0734: 4402  pushb 2           
0735: 510F  eval 15           ; the operation 15
0736: 4400  pushb 0           
0737: 440A  pushb 10          
0738: 4405  pushb 5           
0739: 440B  pushb 11          
073A: 4405  pushb 5           
073B: 440A  pushb 10          
073C: 2300  push.w 16644      
073D: 4104  .word 16644
073E: 4476  pushb 118         
073F: 4E0E  sysCall 14        ; olol_setItemProperty(118, 16644 "Star "Fire"", 10, 5, 11, 5, 10, 0, ?, 30) [the id 14]
0740: 4C0A  addSP 10          
0741: 4423  pushb 35          
0742: 4408  pushb 8           
0743: 4402  pushb 2           
0744: 510F  eval 15           ; the operation 15
0745: 4400  pushb 0           
0746: 440B  pushb 11          
0747: 4405  pushb 5           
0748: 440B  pushb 11          
0749: 4405  pushb 5           
074A: 440A  pushb 10          
074B: 2300  push.w 16645      
074C: 4105  .word 16645
074D: 4477  pushb 119         
074E: 4E0E  sysCall 14        ; olol_setItemProperty(119, 16645 "Star "Polaris"", 10, 5, 11, 5, 11, 0, ?, 35) [the id 14]
074F: 4C0A  addSP 10          
0750: 444B  pushb 75          
0751: 4408  pushb 8           
0752: 4402  pushb 2           
0753: 510F  eval 15           ; the operation 15
0754: 4400  pushb 0           
0755: 440C  pushb 12          
0756: 4405  pushb 5           
0757: 440B  pushb 11          
0758: 4405  pushb 5           
0759: 440A  pushb 10          
075A: 2300  push.w 16646      
075B: 4106  .word 16646
075C: 4478  pushb 120         
075D: 4E0E  sysCall 14        ; olol_setItemProperty(120, 16646 "Star "Vega"", 10, 5, 11, 5, 12, 0, ?, 75) [the id 14]
075E: 4C0A  addSP 10          
075F: 4400  pushb 0           
0760: 4408  pushb 8           
0761: 4400  pushb 0           
0762: 4402  pushb 2           
0763: 4402  pushb 2           
0764: 4400  pushb 0           
0765: 4405  pushb 5           
0766: 4424  pushb 36          
0767: 2300  push.w 16648      
0768: 4108  .word 16648
0769: 4479  pushb 121         
076A: 4E0E  sysCall 14        ; olol_setItemProperty(121, 16648 "Stick", 36, 5, 0, 2, 2, 0, 8, 0) [the id 14]
076B: 4C0A  addSP 10          
076C: 4419  pushb 25          
076D: 4408  pushb 8           
076E: 4400  pushb 0           
076F: 4402  pushb 2           
0770: 4405  pushb 5           
0771: 4400  pushb 0           
0772: 4405  pushb 5           
0773: 4424  pushb 36          
0774: 2300  push.w 16649      
0775: 4109  .word 16649
0776: 447A  pushb 122         
0777: 4E0E  sysCall 14        ; olol_setItemProperty(122, 16649 "Treant stick", 36, 5, 0, 5, 2, 0, 8, 25) [the id 14]
0778: 4C0A  addSP 10          
0779: 2300  push.w 1000       
077A: 03E8  .word 1000
077B: 4408  pushb 8           
077C: 4400  pushb 0           
077D: 4402  pushb 2           
077E: 440A  pushb 10          
077F: 4400  pushb 0           
0780: 4405  pushb 5           
0781: 4424  pushb 36          
0782: 2300  push.w 16650      
0783: 410A  .word 16650
0784: 447B  pushb 123         
0785: 4E0E  sysCall 14        ; olol_setItemProperty(123, 16650 "Westwood stick", 36, 5, 0, 10, 2, 0, 8, 1000) [the id 14]
0786: 4C0A  addSP 10          
0787: 2300  push.w 200        
0788: 00C8  .word 200
0789: 4408  pushb 8           
078A: 4402  pushb 2           
078B: 510F  eval 15           ; the operation 15
078C: 4400  pushb 0           
078D: 4400  pushb 0           
078E: 441E  pushb 30          
078F: 4400  pushb 0           
0790: 4405  pushb 5           
0791: 440C  pushb 12          
0792: 2300  push.w 16651      
0793: 410B  .word 16651
0794: 447C  pushb 124         
0795: 4E0E  sysCall 14        ; olol_setItemProperty(124, 16651 "Trident", 12, 5, 0, 30, 0, 0, ?, 200) [the id 14]
0796: 4C0A  addSP 10          
0797: 2300  push.w 300        
0798: 012C  .word 300
0799: 4408  pushb 8           
079A: 4402  pushb 2           
079B: 510F  eval 15           ; the operation 15
079C: 4400  pushb 0           
079D: 4400  pushb 0           
079E: 4424  pushb 36          
079F: 4400  pushb 0           
07A0: 4405  pushb 5           
07A1: 440C  pushb 12          
07A2: 2300  push.w 16653      
07A3: 410D  .word 16653
07A4: 447D  pushb 125         
07A5: 4E0E  sysCall 14        ; olol_setItemProperty(125, 16653 "Trident "Mantis"", 12, 5, 0, 36, 0, 0, ?, 300) [the id 14]
07A6: 4C0A  addSP 10          
07A7: 2300  push.w 450        
07A8: 01C2  .word 450
07A9: 4408  pushb 8           
07AA: 4402  pushb 2           
07AB: 510F  eval 15           ; the operation 15
07AC: 4403  pushb 3           
07AD: 4400  pushb 0           
07AE: 4427  pushb 39          
07AF: 4400  pushb 0           
07B0: 4405  pushb 5           
07B1: 440C  pushb 12          
07B2: 2300  push.w 16654      
07B3: 410E  .word 16654
07B4: 447E  pushb 126         
07B5: 4E0E  sysCall 14        ; olol_setItemProperty(126, 16654 "Trident "Mandible"", 12, 5, 0, 39, 0, 3, ?, 450) [the id 14]
07B6: 4C0A  addSP 10          
07B7: 447D  pushb 125         
07B8: 4408  pushb 8           
07B9: 4402  pushb 2           
07BA: 510F  eval 15           ; the operation 15
07BB: 4400  pushb 0           
07BC: 4400  pushb 0           
07BD: 442A  pushb 42          
07BE: 4400  pushb 0           
07BF: 4405  pushb 5           
07C0: 440C  pushb 12          
07C1: 2300  push.w 16655      
07C2: 410F  .word 16655
07C3: 447F  pushb 127         
07C4: 4E0E  sysCall 14        ; olol_setItemProperty(127, 16655 "Trident "Plague"", 12, 5, 0, 42, 0, 0, ?, 125) [the id 14]
07C5: 4C0A  addSP 10          
07C6: 2300  push.w 500        
07C7: 01F4  .word 500
07C8: 4408  pushb 8           
07C9: 4402  pushb 2           
07CA: 510F  eval 15           ; the operation 15
07CB: 4400  pushb 0           
07CC: 4400  pushb 0           
07CD: 442D  pushb 45          
07CE: 4400  pushb 0           
07CF: 4405  pushb 5           
07D0: 440C  pushb 12          
07D1: 2300  push.w 16656      
07D2: 4110  .word 16656
07D3: 2300  push.w 128        
07D4: 0080  .word 128
07D5: 4E0E  sysCall 14        ; olol_setItemProperty(128, 16656 "Trident "Pestilence"", 12, 5, 0, 45, 0, 0, ?, 500) [the id 14]
07D6: 4C0A  addSP 10          
07D7: 440A  pushb 10          
07D8: 4410  pushb 16          
07D9: 4405  pushb 5           
07DA: 4400  pushb 0           
07DB: 4400  pushb 0           
07DC: 4401  pushb 1           
07DD: 2300  push.w 256        
07DE: 0100  .word 256
07DF: 4420  pushb 32          
07E0: 2300  push.w 16657      
07E1: 4111  .word 16657
07E2: 2300  push.w 129        
07E3: 0081  .word 129
07E4: 4E0E  sysCall 14        ; olol_setItemProperty(129, 16657 "Boots", 32, 256, 1, 0, 0, 5, 16, 10) [the id 14]
07E5: 4C0A  addSP 10          
07E6: 444B  pushb 75          
07E7: 4410  pushb 16          
07E8: 4407  pushb 7           
07E9: 4400  pushb 0           
07EA: 4400  pushb 0           
07EB: 4401  pushb 1           
07EC: 2300  push.w 256        
07ED: 0100  .word 256
07EE: 4420  pushb 32          
07EF: 2300  push.w 16659      
07F0: 4113  .word 16659
07F1: 2300  push.w 130        
07F2: 0082  .word 130
07F3: 4E0E  sysCall 14        ; olol_setItemProperty(130, 16659 "Dwarvish boots", 32, 256, 1, 0, 0, 7, 16, 75) [the id 14]
07F4: 4C0A  addSP 10          
07F5: 440A  pushb 10          
07F6: 4410  pushb 16          
07F7: 4405  pushb 5           
07F8: 4400  pushb 0           
07F9: 4400  pushb 0           
07FA: 4401  pushb 1           
07FB: 440A  pushb 10          
07FC: 4413  pushb 19          
07FD: 2300  push.w 16661      
07FE: 4115  .word 16661
07FF: 2300  push.w 131        
0800: 0083  .word 131
0801: 4E0E  sysCall 14        ; olol_setItemProperty(131, 16661 "Buckler", 19, 10, 1, 0, 0, 5, 16, 10) [the id 14]
0802: 4C0A  addSP 10          
0803: 4464  pushb 100         
0804: 4410  pushb 16          
0805: 4406  pushb 6           
0806: 4400  pushb 0           
0807: 4400  pushb 0           
0808: 4401  pushb 1           
0809: 440A  pushb 10          
080A: 4413  pushb 19          
080B: 2300  push.w 16663      
080C: 4117  .word 16663
080D: 2300  push.w 132        
080E: 0084  .word 132
080F: 4E0E  sysCall 14        ; olol_setItemProperty(132, 16663 "Shield of Stealth", 19, 10, 1, 0, 0, 6, 16, 100) [the id 14]
0810: 4C0A  addSP 10          
0811: 440F  pushb 15          
0812: 4410  pushb 16          
0813: 4407  pushb 7           
0814: 4400  pushb 0           
0815: 4400  pushb 0           
0816: 4401  pushb 1           
0817: 440A  pushb 10          
0818: 4413  pushb 19          
0819: 2300  push.w 16664      
081A: 4118  .word 16664
081B: 2300  push.w 133        
081C: 0085  .word 133
081D: 4E0E  sysCall 14        ; olol_setItemProperty(133, 16664 "Dwarvish buckler", 19, 10, 1, 0, 0, 7, 16, 15) [the id 14]
081E: 4C0A  addSP 10          
081F: 4464  pushb 100         
0820: 4410  pushb 16          
0821: 4402  pushb 2           
0822: 510F  eval 15           ; the operation 15
0823: 441E  pushb 30          
0824: 4400  pushb 0           
0825: 4400  pushb 0           
0826: 4401  pushb 1           
0827: 4420  pushb 32          
0828: 4411  pushb 17          
0829: 2300  push.w 16666      
082A: 411A  .word 16666
082B: 2300  push.w 134        
082C: 0086  .word 134
082D: 4E0E  sysCall 14        ; olol_setItemProperty(134, 16666 "Chain mail", 17, 32, 1, 0, 0, 30, ?, 100) [the id 14]
082E: 4C0A  addSP 10          
082F: 447D  pushb 125         
0830: 4410  pushb 16          
0831: 4402  pushb 2           
0832: 510F  eval 15           ; the operation 15
0833: 4428  pushb 40          
0834: 4400  pushb 0           
0835: 4400  pushb 0           
0836: 4401  pushb 1           
0837: 4420  pushb 32          
0838: 444E  pushb 78          
0839: 2300  push.w 16668      
083A: 411C  .word 16668
083B: 2300  push.w 135        
083C: 0087  .word 135
083D: 4E0E  sysCall 14        ; olol_setItemProperty(135, 16668 "Dwarvish chain mail", 78, 32, 1, 0, 0, 40, ?, 125) [the id 14]
083E: 4C0A  addSP 10          
083F: 4464  pushb 100         
0840: 4410  pushb 16          
0841: 4402  pushb 2           
0842: 510F  eval 15           ; the operation 15
0843: 442D  pushb 45          
0844: 4400  pushb 0           
0845: 4400  pushb 0           
0846: 4401  pushb 1           
0847: 4420  pushb 32          
0848: 444E  pushb 78          
0849: 2300  push.w 16669      
084A: 411D  .word 16669
084B: 2300  push.w 136        
084C: 0088  .word 136
084D: 4E0E  sysCall 14        ; olol_setItemProperty(136, 16669 "Chain mail "Protector"", 78, 32, 1, 0, 0, 45, ?, 100) [the id 14]
084E: 4C0A  addSP 10          
084F: 4405  pushb 5           
0850: 4410  pushb 16          
0851: 4404  pushb 4           
0852: 4400  pushb 0           
0853: 4400  pushb 0           
0854: 4401  pushb 1           
0855: 4420  pushb 32          
0856: 440E  pushb 14          
0857: 2300  push.w 16671      
0858: 411F  .word 16671
0859: 2300  push.w 137        
085A: 0089  .word 137
085B: 4E0E  sysCall 14        ; olol_setItemProperty(137, 16671 "Torn shirt", 14, 32, 1, 0, 0, 4, 16, 5) [the id 14]
085C: 4C0A  addSP 10          
085D: 440A  pushb 10          
085E: 4410  pushb 16          
085F: 4405  pushb 5           
0860: 4400  pushb 0           
0861: 4400  pushb 0           
0862: 4401  pushb 1           
0863: 4420  pushb 32          
0864: 440E  pushb 14          
0865: 2300  push.w 16672      
0866: 4120  .word 16672
0867: 2300  push.w 138        
0868: 008A  .word 138
0869: 4E0E  sysCall 14        ; olol_setItemProperty(138, 16672 "Shirt", 14, 32, 1, 0, 0, 5, 16, 10) [the id 14]
086A: 4C0A  addSP 10          
086B: 4464  pushb 100         
086C: 4410  pushb 16          
086D: 4407  pushb 7           
086E: 4400  pushb 0           
086F: 4400  pushb 0           
0870: 4401  pushb 1           
0871: 4420  pushb 32          
0872: 440E  pushb 14          
0873: 2300  push.w 16673      
0874: 4121  .word 16673
0875: 2300  push.w 139        
0876: 008B  .word 139
0877: 4E0E  sysCall 14        ; olol_setItemProperty(139, 16673 "Whisper Cloak", 14, 32, 1, 0, 0, 7, 16, 100) [the id 14]
0878: 4C0A  addSP 10          
0879: 440A  pushb 10          
087A: 4410  pushb 16          
087B: 4402  pushb 2           
087C: 510F  eval 15           ; the operation 15
087D: 440A  pushb 10          
087E: 4400  pushb 0           
087F: 4400  pushb 0           
0880: 4401  pushb 1           
0881: 4410  pushb 16          
0882: 4416  pushb 22          
0883: 2300  push.w 16674      
0884: 4122  .word 16674
0885: 2300  push.w 140        
0886: 008C  .word 140
0887: 4E0E  sysCall 14        ; olol_setItemProperty(140, 16674 "Great helm", 22, 16, 1, 0, 0, 10, ?, 10) [the id 14]
0888: 4C0A  addSP 10          
0889: 2300  push.w 200        
088A: 00C8  .word 200
088B: 4410  pushb 16          
088C: 4402  pushb 2           
088D: 510F  eval 15           ; the operation 15
088E: 440A  pushb 10          
088F: 4400  pushb 0           
0890: 4400  pushb 0           
0891: 4401  pushb 1           
0892: 4410  pushb 16          
0893: 4416  pushb 22          
0894: 2300  push.w 16675      
0895: 4123  .word 16675
0896: 2300  push.w 141        
0897: 008D  .word 141
0898: 4E0E  sysCall 14        ; olol_setItemProperty(141, 16675 "Mesmer's great helm", 22, 16, 1, 0, 0, 10, ?, 200) [the id 14]
0899: 4C0A  addSP 10          
089A: 4405  pushb 5           
089B: 4410  pushb 16          
089C: 4402  pushb 2           
089D: 510F  eval 15           ; the operation 15
089E: 440A  pushb 10          
089F: 4400  pushb 0           
08A0: 4400  pushb 0           
08A1: 4401  pushb 1           
08A2: 4410  pushb 16          
08A3: 4416  pushb 22          
08A4: 2300  push.w 16676      
08A5: 4124  .word 16676
08A6: 2300  push.w 142        
08A7: 008E  .word 142
08A8: 4E0E  sysCall 14        ; olol_setItemProperty(142, 16676 "Great helm "Nestor"", 22, 16, 1, 0, 0, 10, ?, 5) [the id 14]
08A9: 4C0A  addSP 10          
08AA: 4419  pushb 25          
08AB: 4410  pushb 16          
08AC: 4402  pushb 2           
08AD: 510F  eval 15           ; the operation 15
08AE: 440F  pushb 15          
08AF: 4400  pushb 0           
08B0: 4400  pushb 0           
08B1: 4401  pushb 1           
08B2: 4410  pushb 16          
08B3: 4416  pushb 22          
08B4: 2300  push.w 16677      
08B5: 4125  .word 16677
08B6: 2300  push.w 143        
08B7: 008F  .word 143
08B8: 4E0E  sysCall 14        ; olol_setItemProperty(143, 16677 "Dwarvish great helm", 22, 16, 1, 0, 0, 15, ?, 25) [the id 14]
08B9: 4C0A  addSP 10          
08BA: 4432  pushb 50          
08BB: 4410  pushb 16          
08BC: 4402  pushb 2           
08BD: 510F  eval 15           ; the operation 15
08BE: 4414  pushb 20          
08BF: 4400  pushb 0           
08C0: 4400  pushb 0           
08C1: 4401  pushb 1           
08C2: 4410  pushb 16          
08C3: 4416  pushb 22          
08C4: 2300  push.w 16678      
08C5: 4126  .word 16678
08C6: 2300  push.w 144        
08C7: 0090  .word 144
08C8: 4E0E  sysCall 14        ; olol_setItemProperty(144, 16678 "Aegis great helm", 22, 16, 1, 0, 0, 20, ?, 50) [the id 14]
08C9: 4C0A  addSP 10          
08CA: 440A  pushb 10          
08CB: 4410  pushb 16          
08CC: 4402  pushb 2           
08CD: 510F  eval 15           ; the operation 15
08CE: 4405  pushb 5           
08CF: 4400  pushb 0           
08D0: 4400  pushb 0           
08D1: 4401  pushb 1           
08D2: 4410  pushb 16          
08D3: 4416  pushb 22          
08D4: 2300  push.w 16679      
08D5: 4127  .word 16679
08D6: 2300  push.w 145        
08D7: 0091  .word 145
08D8: 4E0E  sysCall 14        ; olol_setItemProperty(145, 16679 "Helm", 22, 16, 1, 0, 0, 5, ?, 10) [the id 14]
08D9: 4C0A  addSP 10          
08DA: 440F  pushb 15          
08DB: 4410  pushb 16          
08DC: 4402  pushb 2           
08DD: 510F  eval 15           ; the operation 15
08DE: 4408  pushb 8           
08DF: 4400  pushb 0           
08E0: 4400  pushb 0           
08E1: 4401  pushb 1           
08E2: 4410  pushb 16          
08E3: 4416  pushb 22          
08E4: 2300  push.w 16680      
08E5: 4128  .word 16680
08E6: 4411  pushb 17          
08E7: 4E0E  sysCall 14        ; olol_setItemProperty(17, 16680 "Dwarvish helm", 22, 16, 1, 0, 0, 8, ?, 15) [the id 14]
08E8: 4C0A  addSP 10          
08E9: 2300  push.w 150        
08EA: 0096  .word 150
08EB: 4410  pushb 16          
08EC: 4402  pushb 2           
08ED: 510F  eval 15           ; the operation 15
08EE: 4407  pushb 7           
08EF: 4400  pushb 0           
08F0: 4400  pushb 0           
08F1: 4401  pushb 1           
08F2: 4410  pushb 16          
08F3: 4416  pushb 22          
08F4: 2300  push.w 16681      
08F5: 4129  .word 16681
08F6: 2300  push.w 146        
08F7: 0092  .word 146
08F8: 4E0E  sysCall 14        ; olol_setItemProperty(146, 16681 "Helm "Talamar"", 22, 16, 1, 0, 0, 7, ?, 150) [the id 14]
08F9: 4C0A  addSP 10          
08FA: 440A  pushb 10          
08FB: 4410  pushb 16          
08FC: 4402  pushb 2           
08FD: 510F  eval 15           ; the operation 15
08FE: 440C  pushb 12          
08FF: 4400  pushb 0           
0900: 4400  pushb 0           
0901: 4401  pushb 1           
0902: 4410  pushb 16          
0903: 4416  pushb 22          
0904: 2300  push.w 16682      
0905: 412A  .word 16682
0906: 2300  push.w 147        
0907: 0093  .word 147
0908: 4E0E  sysCall 14        ; olol_setItemProperty(147, 16682 "Helm "Prentis"", 22, 16, 1, 0, 0, 12, ?, 10) [the id 14]
0909: 4C0A  addSP 10          
090A: 441E  pushb 30          
090B: 4410  pushb 16          
090C: 4402  pushb 2           
090D: 510F  eval 15           ; the operation 15
090E: 440B  pushb 11          
090F: 4400  pushb 0           
0910: 4400  pushb 0           
0911: 4401  pushb 1           
0912: 4410  pushb 16          
0913: 4416  pushb 22          
0914: 2300  push.w 16683      
0915: 412B  .word 16683
0916: 2300  push.w 148        
0917: 0094  .word 148
0918: 4E0E  sysCall 14        ; olol_setItemProperty(148, 16683 "Aegis helm", 22, 16, 1, 0, 0, 11, ?, 30) [the id 14]
0919: 4C0A  addSP 10          
091A: 4423  pushb 35          
091B: 4410  pushb 16          
091C: 4402  pushb 2           
091D: 510F  eval 15           ; the operation 15
091E: 440C  pushb 12          
091F: 4400  pushb 0           
0920: 4400  pushb 0           
0921: 4401  pushb 1           
0922: 440A  pushb 10          
0923: 4427  pushb 39          
0924: 2300  push.w 16684      
0925: 412C  .word 16684
0926: 2300  push.w 149        
0927: 0095  .word 149
0928: 4E0E  sysCall 14        ; olol_setItemProperty(149, 16684 "Kite shield", 39, 10, 1, 0, 0, 12, ?, 35) [the id 14]
0929: 4C0A  addSP 10          
092A: 2300  push.w 500        
092B: 01F4  .word 500
092C: 4410  pushb 16          
092D: 4402  pushb 2           
092E: 510F  eval 15           ; the operation 15
092F: 440E  pushb 14          
0930: 4400  pushb 0           
0931: 4400  pushb 0           
0932: 4401  pushb 1           
0933: 440A  pushb 10          
0934: 4427  pushb 39          
0935: 2300  push.w 16685      
0936: 412D  .word 16685
0937: 2300  push.w 150        
0938: 0096  .word 150
0939: 4E0E  sysCall 14        ; olol_setItemProperty(150, 16685 "George's kite shield", 39, 10, 1, 0, 0, 14, ?, 500) [the id 14]
093A: 4C0A  addSP 10          
093B: 4432  pushb 50          
093C: 4410  pushb 16          
093D: 4402  pushb 2           
093E: 510F  eval 15           ; the operation 15
093F: 440F  pushb 15          
0940: 4400  pushb 0           
0941: 4400  pushb 0           
0942: 4401  pushb 1           
0943: 440A  pushb 10          
0944: 4414  pushb 20          
0945: 2300  push.w 16686      
0946: 412E  .word 16686
0947: 2300  push.w 151        
0948: 0097  .word 151
0949: 4E0E  sysCall 14        ; olol_setItemProperty(151, 16686 "Dwarvish kite shield", 20, 10, 1, 0, 0, 15, ?, 50) [the id 14]
094A: 4C0A  addSP 10          
094B: 444B  pushb 75          
094C: 4410  pushb 16          
094D: 4402  pushb 2           
094E: 510F  eval 15           ; the operation 15
094F: 4419  pushb 25          
0950: 4400  pushb 0           
0951: 4400  pushb 0           
0952: 4401  pushb 1           
0953: 440A  pushb 10          
0954: 4414  pushb 20          
0955: 2300  push.w 16687      
0956: 412F  .word 16687
0957: 2300  push.w 152        
0958: 0098  .word 152
0959: 4E0E  sysCall 14        ; olol_setItemProperty(152, 16687 "Aegis kite shield", 20, 10, 1, 0, 0, 25, ?, 75) [the id 14]
095A: 4C0A  addSP 10          
095B: 4414  pushb 20          
095C: 4410  pushb 16          
095D: 440A  pushb 10          
095E: 4400  pushb 0           
095F: 4400  pushb 0           
0960: 4401  pushb 1           
0961: 4420  pushb 32          
0962: 440F  pushb 15          
0963: 2300  push.w 16688      
0964: 4130  .word 16688
0965: 2300  push.w 153        
0966: 0099  .word 153
0967: 4E0E  sysCall 14        ; olol_setItemProperty(153, 16688 "Leather jerkin", 15, 32, 1, 0, 0, 10, 16, 20) [the id 14]
0968: 4C0A  addSP 10          
0969: 447D  pushb 125         
096A: 4410  pushb 16          
096B: 440D  pushb 13          
096C: 4400  pushb 0           
096D: 4400  pushb 0           
096E: 4401  pushb 1           
096F: 4420  pushb 32          
0970: 446E  pushb 110         
0971: 2300  push.w 16689      
0972: 4131  .word 16689
0973: 2300  push.w 154        
0974: 009A  .word 154
0975: 4E0E  sysCall 14        ; olol_setItemProperty(154, 16689 "Hale leather jerkin", 110, 32, 1, 0, 0, 13, 16, 125) [the id 14]
0976: 4C0A  addSP 10          
0977: 4419  pushb 25          
0978: 4410  pushb 16          
0979: 440F  pushb 15          
097A: 4400  pushb 0           
097B: 4400  pushb 0           
097C: 4401  pushb 1           
097D: 4420  pushb 32          
097E: 440F  pushb 15          
097F: 2300  push.w 16690      
0980: 4132  .word 16690
0981: 2300  push.w 155        
0982: 009B  .word 155
0983: 4E0E  sysCall 14        ; olol_setItemProperty(155, 16690 "Kane leather jerkin", 15, 32, 1, 0, 0, 15, 16, 25) [the id 14]
0984: 4C0A  addSP 10          
0985: 2300  push.w 200        
0986: 00C8  .word 200
0987: 4410  pushb 16          
0988: 4402  pushb 2           
0989: 510F  eval 15           ; the operation 15
098A: 4428  pushb 40          
098B: 4400  pushb 0           
098C: 4400  pushb 0           
098D: 4401  pushb 1           
098E: 4420  pushb 32          
098F: 4412  pushb 18          
0990: 2300  push.w 16693      
0991: 4135  .word 16693
0992: 2300  push.w 156        
0993: 009C  .word 156
0994: 4E0E  sysCall 14        ; olol_setItemProperty(156, 16693 "Plate mail", 18, 32, 1, 0, 0, 40, ?, 200) [the id 14]
0995: 4C0A  addSP 10          
0996: 2300  push.w 400        
0997: 0190  .word 400
0998: 4410  pushb 16          
0999: 4402  pushb 2           
099A: 510F  eval 15           ; the operation 15
099B: 4428  pushb 40          
099C: 4400  pushb 0           
099D: 4400  pushb 0           
099E: 4401  pushb 1           
099F: 4420  pushb 32          
09A0: 444F  pushb 79          
09A1: 2300  push.w 16694      
09A2: 4136  .word 16694
09A3: 2300  push.w 157        
09A4: 009D  .word 157
09A5: 4E0E  sysCall 14        ; olol_setItemProperty(157, 16694 "Galenian plate mail", 79, 32, 1, 0, 0, 40, ?, 400) [the id 14]
09A6: 4C0A  addSP 10          
09A7: 2300  push.w 300        
09A8: 012C  .word 300
09A9: 4410  pushb 16          
09AA: 4402  pushb 2           
09AB: 510F  eval 15           ; the operation 15
09AC: 4432  pushb 50          
09AD: 4400  pushb 0           
09AE: 4400  pushb 0           
09AF: 4401  pushb 1           
09B0: 4420  pushb 32          
09B1: 444F  pushb 79          
09B2: 2300  push.w 16695      
09B3: 4137  .word 16695
09B4: 2300  push.w 158        
09B5: 009E  .word 158
09B6: 4E0E  sysCall 14        ; olol_setItemProperty(158, 16695 "Dwarvish plate mail", 79, 32, 1, 0, 0, 50, ?, 300) [the id 14]
09B7: 4C0A  addSP 10          
09B8: 2300  push.w 300        
09B9: 012C  .word 300
09BA: 4410  pushb 16          
09BB: 4402  pushb 2           
09BC: 510F  eval 15           ; the operation 15
09BD: 4432  pushb 50          
09BE: 4400  pushb 0           
09BF: 4400  pushb 0           
09C0: 4401  pushb 1           
09C1: 4420  pushb 32          
09C2: 444F  pushb 79          
09C3: 2300  push.w 16696      
09C4: 4138  .word 16696
09C5: 2300  push.w 159        
09C6: 009F  .word 159
09C7: 4E0E  sysCall 14        ; olol_setItemProperty(159, 16696 "Bastion plate mail", 79, 32, 1, 0, 0, 50, ?, 300) [the id 14]
09C8: 4C0A  addSP 10          
09C9: 2300  push.w 400        
09CA: 0190  .word 400
09CB: 4410  pushb 16          
09CC: 4402  pushb 2           
09CD: 510F  eval 15           ; the operation 15
09CE: 443C  pushb 60          
09CF: 4400  pushb 0           
09D0: 4400  pushb 0           
09D1: 4401  pushb 1           
09D2: 4420  pushb 32          
09D3: 444F  pushb 79          
09D4: 2300  push.w 16697      
09D5: 4139  .word 16697
09D6: 2300  push.w 160        
09D7: 00A0  .word 160
09D8: 4E0E  sysCall 14        ; olol_setItemProperty(160, 16697 "Aegis plate mail", 79, 32, 1, 0, 0, 60, ?, 400) [the id 14]
09D9: 4C0A  addSP 10          
09DA: 4464  pushb 100         
09DB: 4410  pushb 16          
09DC: 4400  pushb 0           
09DD: 4400  pushb 0           
09DE: 4400  pushb 0           
09DF: 4401  pushb 1           
09E0: 2300  push.w 256        
09E1: 0100  .word 256
09E2: 4421  pushb 33          
09E3: 2300  push.w 16698      
09E4: 413A  .word 16698
09E5: 2300  push.w 161        
09E6: 00A1  .word 161
09E7: 4E0E  sysCall 14        ; olol_setItemProperty(161, 16698 "Silent sandals", 33, 256, 1, 0, 0, 0, 16, 100) [the id 14]
09E8: 4C0A  addSP 10          
09E9: 4405  pushb 5           
09EA: 4410  pushb 16          
09EB: 4401  pushb 1           
09EC: 4400  pushb 0           
09ED: 4400  pushb 0           
09EE: 4401  pushb 1           
09EF: 2300  push.w 256        
09F0: 0100  .word 256
09F1: 4421  pushb 33          
09F2: 2300  push.w 16699      
09F3: 413B  .word 16699
09F4: 2300  push.w 162        
09F5: 00A2  .word 162
09F6: 4E0E  sysCall 14        ; olol_setItemProperty(162, 16699 "Sandals", 33, 256, 1, 0, 0, 1, 16, 5) [the id 14]
09F7: 4C0A  addSP 10          
09F8: 4432  pushb 50          
09F9: 4410  pushb 16          
09FA: 4402  pushb 2           
09FB: 510F  eval 15           ; the operation 15
09FC: 4414  pushb 20          
09FD: 4400  pushb 0           
09FE: 4400  pushb 0           
09FF: 4401  pushb 1           
0A00: 4420  pushb 32          
0A01: 4410  pushb 16          
0A02: 2300  push.w 16701      
0A03: 413D  .word 16701
0A04: 2300  push.w 163        
0A05: 00A3  .word 163
0A06: 4E0E  sysCall 14        ; olol_setItemProperty(163, 16701 "Scale mail", 16, 32, 1, 0, 0, 20, ?, 50) [the id 14]
0A07: 4C0A  addSP 10          
0A08: 443C  pushb 60          
0A09: 4410  pushb 16          
0A0A: 4402  pushb 2           
0A0B: 510F  eval 15           ; the operation 15
0A0C: 4417  pushb 23          
0A0D: 4400  pushb 0           
0A0E: 4400  pushb 0           
0A0F: 4401  pushb 1           
0A10: 4420  pushb 32          
0A11: 444D  pushb 77          
0A12: 2300  push.w 16702      
0A13: 413E  .word 16702
0A14: 2300  push.w 164        
0A15: 00A4  .word 164
0A16: 4E0E  sysCall 14        ; olol_setItemProperty(164, 16702 "Glint mail", 77, 32, 1, 0, 0, 23, ?, 60) [the id 14]
0A17: 4C0A  addSP 10          
0A18: 444B  pushb 75          
0A19: 4410  pushb 16          
0A1A: 4402  pushb 2           
0A1B: 510F  eval 15           ; the operation 15
0A1C: 441C  pushb 28          
0A1D: 4400  pushb 0           
0A1E: 4400  pushb 0           
0A1F: 4401  pushb 1           
0A20: 4420  pushb 32          
0A21: 444D  pushb 77          
0A22: 2300  push.w 16703      
0A23: 413F  .word 16703
0A24: 2300  push.w 165        
0A25: 00A5  .word 165
0A26: 4E0E  sysCall 14        ; olol_setItemProperty(165, 16703 "Dwarvish scale mail", 77, 32, 1, 0, 0, 28, ?, 75) [the id 14]
0A27: 4C0A  addSP 10          
0A28: 4400  pushb 0           
0A29: 4404  pushb 4           
0A2A: 2300  push.w 256        
0A2B: 0100  .word 256
0A2C: 510F  eval 15           ; the operation 15
0A2D: 4400  pushb 0           
0A2E: 4400  pushb 0           
0A2F: 4401  pushb 1           
0A30: 2300  push.w 255        
0A31: 00FF  .word 255
0A32: 4400  pushb 0           
0A33: 443B  pushb 59          
0A34: 2300  push.w 16710      
0A35: 4146  .word 16710
0A36: 2300  push.w 166        
0A37: 00A6  .word 166
0A38: 4E0E  sysCall 14        ; olol_setItemProperty(166, 16710 "Roland's key", 59, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0A39: 4C0A  addSP 10          
0A3A: 4400  pushb 0           
0A3B: 4404  pushb 4           
0A3C: 2300  push.w 256        
0A3D: 0100  .word 256
0A3E: 510F  eval 15           ; the operation 15
0A3F: 4400  pushb 0           
0A40: 4400  pushb 0           
0A41: 4401  pushb 1           
0A42: 2300  push.w 255        
0A43: 00FF  .word 255
0A44: 4400  pushb 0           
0A45: 443A  pushb 58          
0A46: 2300  push.w 16711      
0A47: 4147  .word 16711
0A48: 2300  push.w 167        
0A49: 00A7  .word 167
0A4A: 4E0E  sysCall 14        ; olol_setItemProperty(167, 16711 "Thug's key", 58, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0A4B: 4C0A  addSP 10          
0A4C: 4400  pushb 0           
0A4D: 4404  pushb 4           
0A4E: 2300  push.w 256        
0A4F: 0100  .word 256
0A50: 510F  eval 15           ; the operation 15
0A51: 4400  pushb 0           
0A52: 4400  pushb 0           
0A53: 4401  pushb 1           
0A54: 2300  push.w 255        
0A55: 00FF  .word 255
0A56: 4400  pushb 0           
0A57: 443C  pushb 60          
0A58: 2300  push.w 16712      
0A59: 4148  .word 16712
0A5A: 2300  push.w 168        
0A5B: 00A8  .word 168
0A5C: 4E0E  sysCall 14        ; olol_setItemProperty(168, 16712 "Bronze key", 60, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0A5D: 4C0A  addSP 10          
0A5E: 4400  pushb 0           
0A5F: 4404  pushb 4           
0A60: 2300  push.w 256        
0A61: 0100  .word 256
0A62: 510F  eval 15           ; the operation 15
0A63: 4400  pushb 0           
0A64: 4400  pushb 0           
0A65: 4401  pushb 1           
0A66: 2300  push.w 255        
0A67: 00FF  .word 255
0A68: 4400  pushb 0           
0A69: 443E  pushb 62          
0A6A: 2300  push.w 16713      
0A6B: 4149  .word 16713
0A6C: 2300  push.w 169        
0A6D: 00A9  .word 169
0A6E: 4E0E  sysCall 14        ; olol_setItemProperty(169, 16713 "Worn key", 62, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0A6F: 4C0A  addSP 10          
0A70: 4400  pushb 0           
0A71: 4404  pushb 4           
0A72: 2300  push.w 256        
0A73: 0100  .word 256
0A74: 510F  eval 15           ; the operation 15
0A75: 4400  pushb 0           
0A76: 4400  pushb 0           
0A77: 4401  pushb 1           
0A78: 2300  push.w 255        
0A79: 00FF  .word 255
0A7A: 4400  pushb 0           
0A7B: 443D  pushb 61          
0A7C: 2300  push.w 16714      
0A7D: 414A  .word 16714
0A7E: 2300  push.w 170        
0A7F: 00AA  .word 170
0A80: 4E0E  sysCall 14        ; olol_setItemProperty(170, 16714 "Red key", 61, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0A81: 4C0A  addSP 10          
0A82: 4400  pushb 0           
0A83: 4404  pushb 4           
0A84: 2300  push.w 256        
0A85: 0100  .word 256
0A86: 510F  eval 15           ; the operation 15
0A87: 4400  pushb 0           
0A88: 4400  pushb 0           
0A89: 4401  pushb 1           
0A8A: 2300  push.w 255        
0A8B: 00FF  .word 255
0A8C: 4400  pushb 0           
0A8D: 443F  pushb 63          
0A8E: 2300  push.w 16715      
0A8F: 414B  .word 16715
0A90: 2300  push.w 171        
0A91: 00AB  .word 171
0A92: 4E0E  sysCall 14        ; olol_setItemProperty(171, 16715 "Iron key", 63, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0A93: 4C0A  addSP 10          
0A94: 4400  pushb 0           
0A95: 4404  pushb 4           
0A96: 2300  push.w 256        
0A97: 0100  .word 256
0A98: 510F  eval 15           ; the operation 15
0A99: 4400  pushb 0           
0A9A: 4400  pushb 0           
0A9B: 4401  pushb 1           
0A9C: 2300  push.w 255        
0A9D: 00FF  .word 255
0A9E: 4400  pushb 0           
0A9F: 4455  pushb 85          
0AA0: 2300  push.w 16716      
0AA1: 414C  .word 16716
0AA2: 2300  push.w 172        
0AA3: 00AC  .word 172
0AA4: 4E0E  sysCall 14        ; olol_setItemProperty(172, 16716 "Minotaur Horn", 85, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0AA5: 4C0A  addSP 10          
0AA6: 4400  pushb 0           
0AA7: 4404  pushb 4           
0AA8: 2300  push.w 256        
0AA9: 0100  .word 256
0AAA: 510F  eval 15           ; the operation 15
0AAB: 4400  pushb 0           
0AAC: 4400  pushb 0           
0AAD: 4401  pushb 1           
0AAE: 2300  push.w 255        
0AAF: 00FF  .word 255
0AB0: 4400  pushb 0           
0AB1: 443E  pushb 62          
0AB2: 2300  push.w 16717      
0AB3: 414D  .word 16717
0AB4: 2300  push.w 173        
0AB5: 00AD  .word 173
0AB6: 4E0E  sysCall 14        ; olol_setItemProperty(173, 16717 "Silver key", 62, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0AB7: 4C0A  addSP 10          
0AB8: 4400  pushb 0           
0AB9: 4404  pushb 4           
0ABA: 2300  push.w 256        
0ABB: 0100  .word 256
0ABC: 510F  eval 15           ; the operation 15
0ABD: 4400  pushb 0           
0ABE: 4400  pushb 0           
0ABF: 4401  pushb 1           
0AC0: 2300  push.w 255        
0AC1: 00FF  .word 255
0AC2: 4400  pushb 0           
0AC3: 443E  pushb 62          
0AC4: 2300  push.w 16718      
0AC5: 414E  .word 16718
0AC6: 2300  push.w 174        
0AC7: 00AE  .word 174
0AC8: 4E0E  sysCall 14        ; olol_setItemProperty(174, 16718 "Mine key 2", 62, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0AC9: 4C0A  addSP 10          
0ACA: 4400  pushb 0           
0ACB: 4404  pushb 4           
0ACC: 2300  push.w 256        
0ACD: 0100  .word 256
0ACE: 510F  eval 15           ; the operation 15
0ACF: 4400  pushb 0           
0AD0: 4400  pushb 0           
0AD1: 4401  pushb 1           
0AD2: 2300  push.w 255        
0AD3: 00FF  .word 255
0AD4: 4400  pushb 0           
0AD5: 443E  pushb 62          
0AD6: 2300  push.w 16719      
0AD7: 414F  .word 16719
0AD8: 2300  push.w 175        
0AD9: 00AF  .word 175
0ADA: 4E0E  sysCall 14        ; olol_setItemProperty(175, 16719 "Mine key 3", 62, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0ADB: 4C0A  addSP 10          
0ADC: 4400  pushb 0           
0ADD: 4404  pushb 4           
0ADE: 2300  push.w 256        
0ADF: 0100  .word 256
0AE0: 510F  eval 15           ; the operation 15
0AE1: 4400  pushb 0           
0AE2: 4400  pushb 0           
0AE3: 4401  pushb 1           
0AE4: 2300  push.w 255        
0AE5: 00FF  .word 255
0AE6: 4400  pushb 0           
0AE7: 443E  pushb 62          
0AE8: 2300  push.w 16720      
0AE9: 4150  .word 16720
0AEA: 2300  push.w 176        
0AEB: 00B0  .word 176
0AEC: 4E0E  sysCall 14        ; olol_setItemProperty(176, 16720 "Mine key 4", 62, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0AED: 4C0A  addSP 10          
0AEE: 4400  pushb 0           
0AEF: 4404  pushb 4           
0AF0: 2300  push.w 256        
0AF1: 0100  .word 256
0AF2: 510F  eval 15           ; the operation 15
0AF3: 4400  pushb 0           
0AF4: 4400  pushb 0           
0AF5: 4401  pushb 1           
0AF6: 2300  push.w 255        
0AF7: 00FF  .word 255
0AF8: 4400  pushb 0           
0AF9: 443E  pushb 62          
0AFA: 2300  push.w 16721      
0AFB: 4151  .word 16721
0AFC: 2300  push.w 177        
0AFD: 00B1  .word 177
0AFE: 4E0E  sysCall 14        ; olol_setItemProperty(177, 16721 "Mine key 5", 62, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0AFF: 4C0A  addSP 10          
0B00: 4400  pushb 0           
0B01: 4404  pushb 4           
0B02: 2300  push.w 256        
0B03: 0100  .word 256
0B04: 510F  eval 15           ; the operation 15
0B05: 4400  pushb 0           
0B06: 4400  pushb 0           
0B07: 4401  pushb 1           
0B08: 2300  push.w 255        
0B09: 00FF  .word 255
0B0A: 4400  pushb 0           
0B0B: 4473  pushb 115         
0B0C: 2300  push.w 16791      
0B0D: 4197  .word 16791
0B0E: 2300  push.w 178        
0B0F: 00B2  .word 178
0B10: 4E0E  sysCall 14        ; olol_setItemProperty(178, 16791 "Ebony Key", 115, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0B11: 4C0A  addSP 10          
0B12: 4400  pushb 0           
0B13: 4404  pushb 4           
0B14: 2300  push.w 256        
0B15: 0100  .word 256
0B16: 510F  eval 15           ; the operation 15
0B17: 4400  pushb 0           
0B18: 4400  pushb 0           
0B19: 4401  pushb 1           
0B1A: 2300  push.w 255        
0B1B: 00FF  .word 255
0B1C: 4400  pushb 0           
0B1D: 4465  pushb 101         
0B1E: 2300  push.w 16792      
0B1F: 4198  .word 16792
0B20: 2300  push.w 179        
0B21: 00B3  .word 179
0B22: 4E0E  sysCall 14        ; olol_setItemProperty(179, 16792 "Gold Key", 101, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0B23: 4C0A  addSP 10          
0B24: 4400  pushb 0           
0B25: 4404  pushb 4           
0B26: 2300  push.w 256        
0B27: 0100  .word 256
0B28: 510F  eval 15           ; the operation 15
0B29: 4400  pushb 0           
0B2A: 4400  pushb 0           
0B2B: 4401  pushb 1           
0B2C: 2300  push.w 255        
0B2D: 00FF  .word 255
0B2E: 4400  pushb 0           
0B2F: 4463  pushb 99          
0B30: 2300  push.w 16793      
0B31: 4199  .word 16793
0B32: 2300  push.w 180        
0B33: 00B4  .word 180
0B34: 4E0E  sysCall 14        ; olol_setItemProperty(180, 16793 "Xeob Key", 99, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0B35: 4C0A  addSP 10          
0B36: 4400  pushb 0           
0B37: 4404  pushb 4           
0B38: 2300  push.w 256        
0B39: 0100  .word 256
0B3A: 510F  eval 15           ; the operation 15
0B3B: 4400  pushb 0           
0B3C: 4400  pushb 0           
0B3D: 4401  pushb 1           
0B3E: 2300  push.w 255        
0B3F: 00FF  .word 255
0B40: 4400  pushb 0           
0B41: 4464  pushb 100         
0B42: 2300  push.w 16794      
0B43: 419A  .word 16794
0B44: 2300  push.w 181        
0B45: 00B5  .word 181
0B46: 4E0E  sysCall 14        ; olol_setItemProperty(181, 16794 "Knowle Key", 100, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0B47: 4C0A  addSP 10          
0B48: 4400  pushb 0           
0B49: 4404  pushb 4           
0B4A: 2300  push.w 256        
0B4B: 0100  .word 256
0B4C: 510F  eval 15           ; the operation 15
0B4D: 4400  pushb 0           
0B4E: 4400  pushb 0           
0B4F: 4401  pushb 1           
0B50: 2300  push.w 255        
0B51: 00FF  .word 255
0B52: 4400  pushb 0           
0B53: 4475  pushb 117         
0B54: 2300  push.w 16795      
0B55: 419B  .word 16795
0B56: 2300  push.w 182        
0B57: 00B6  .word 182
0B58: 4E0E  sysCall 14        ; olol_setItemProperty(182, 16795 "Silver Key", 117, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0B59: 4C0A  addSP 10          
0B5A: 4400  pushb 0           
0B5B: 4404  pushb 4           
0B5C: 2300  push.w 256        
0B5D: 0100  .word 256
0B5E: 510F  eval 15           ; the operation 15
0B5F: 4400  pushb 0           
0B60: 4400  pushb 0           
0B61: 4401  pushb 1           
0B62: 2300  push.w 255        
0B63: 00FF  .word 255
0B64: 4400  pushb 0           
0B65: 444B  pushb 75          
0B66: 2300  push.w 16796      
0B67: 419C  .word 16796
0B68: 2300  push.w 183        
0B69: 00B7  .word 183
0B6A: 4E0E  sysCall 14        ; olol_setItemProperty(183, 16796 "Copper Key", 75, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0B6B: 4C0A  addSP 10          
0B6C: 4400  pushb 0           
0B6D: 4404  pushb 4           
0B6E: 2300  push.w 256        
0B6F: 0100  .word 256
0B70: 510F  eval 15           ; the operation 15
0B71: 4400  pushb 0           
0B72: 4400  pushb 0           
0B73: 4401  pushb 1           
0B74: 2300  push.w 255        
0B75: 00FF  .word 255
0B76: 4400  pushb 0           
0B77: 444A  pushb 74          
0B78: 2300  push.w 16797      
0B79: 419D  .word 16797
0B7A: 2300  push.w 184        
0B7B: 00B8  .word 184
0B7C: 4E0E  sysCall 14        ; olol_setItemProperty(184, 16797 "Ivory Key", 74, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0B7D: 4C0A  addSP 10          
0B7E: 4400  pushb 0           
0B7F: 4404  pushb 4           
0B80: 2300  push.w 256        
0B81: 0100  .word 256
0B82: 510F  eval 15           ; the operation 15
0B83: 4400  pushb 0           
0B84: 4400  pushb 0           
0B85: 4401  pushb 1           
0B86: 2300  push.w 255        
0B87: 00FF  .word 255
0B88: 4400  pushb 0           
0B89: 441D  pushb 29          
0B8A: 2300  push.w 16709      
0B8B: 4145  .word 16709
0B8C: 2300  push.w 185        
0B8D: 00B9  .word 185
0B8E: 4E0E  sysCall 14        ; olol_setItemProperty(185, 16709 "Library key", 29, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0B8F: 4C0A  addSP 10          
0B90: 4400  pushb 0           
0B91: 4404  pushb 4           
0B92: 2300  push.w 256        
0B93: 0100  .word 256
0B94: 510F  eval 15           ; the operation 15
0B95: 4400  pushb 0           
0B96: 4400  pushb 0           
0B97: 4401  pushb 1           
0B98: 2300  push.w 255        
0B99: 00FF  .word 255
0B9A: 4400  pushb 0           
0B9B: 4440  pushb 64          
0B9C: 2300  push.w 16713      
0B9D: 4149  .word 16713
0B9E: 2300  push.w 186        
0B9F: 00BA  .word 186
0BA0: 4E0E  sysCall 14        ; olol_setItemProperty(186, 16713 "Worn key", 64, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0BA1: 4C0A  addSP 10          
0BA2: 4400  pushb 0           
0BA3: 4404  pushb 4           
0BA4: 2300  push.w 256        
0BA5: 0100  .word 256
0BA6: 510F  eval 15           ; the operation 15
0BA7: 4400  pushb 0           
0BA8: 4400  pushb 0           
0BA9: 4401  pushb 1           
0BAA: 2300  push.w 255        
0BAB: 00FF  .word 255
0BAC: 4400  pushb 0           
0BAD: 4441  pushb 65          
0BAE: 2300  push.w 16830      
0BAF: 41BE  .word 16830
0BB0: 2300  push.w 187        
0BB1: 00BB  .word 187
0BB2: 4E0E  sysCall 14        ; olol_setItemProperty(187, 16830 "Blue Key", 65, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0BB3: 4C0A  addSP 10          
0BB4: 4400  pushb 0           
0BB5: 4404  pushb 4           
0BB6: 2300  push.w 256        
0BB7: 0100  .word 256
0BB8: 510F  eval 15           ; the operation 15
0BB9: 4400  pushb 0           
0BBA: 4400  pushb 0           
0BBB: 4401  pushb 1           
0BBC: 2300  push.w 255        
0BBD: 00FF  .word 255
0BBE: 4400  pushb 0           
0BBF: 4465  pushb 101         
0BC0: 2300  push.w 16831      
0BC1: 41BF  .word 16831
0BC2: 2300  push.w 188        
0BC3: 00BC  .word 188
0BC4: 4E0E  sysCall 14        ; olol_setItemProperty(188, 16831 "Yellow Key", 101, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0BC5: 4C0A  addSP 10          
0BC6: 4400  pushb 0           
0BC7: 4404  pushb 4           
0BC8: 2300  push.w 256        
0BC9: 0100  .word 256
0BCA: 510F  eval 15           ; the operation 15
0BCB: 4400  pushb 0           
0BCC: 4400  pushb 0           
0BCD: 4401  pushb 1           
0BCE: 2300  push.w 255        
0BCF: 00FF  .word 255
0BD0: 4400  pushb 0           
0BD1: 4466  pushb 102         
0BD2: 2300  push.w 16832      
0BD3: 41C0  .word 16832
0BD4: 2300  push.w 189        
0BD5: 00BD  .word 189
0BD6: 4E0E  sysCall 14        ; olol_setItemProperty(189, 16832 "Small Key", 102, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0BD7: 4C0A  addSP 10          
0BD8: 4400  pushb 0           
0BD9: 4404  pushb 4           
0BDA: 2300  push.w 256        
0BDB: 0100  .word 256
0BDC: 510F  eval 15           ; the operation 15
0BDD: 4400  pushb 0           
0BDE: 4400  pushb 0           
0BDF: 4401  pushb 1           
0BE0: 2300  push.w 255        
0BE1: 00FF  .word 255
0BE2: 4400  pushb 0           
0BE3: 4477  pushb 119         
0BE4: 2300  push.w 16833      
0BE5: 41C1  .word 16833
0BE6: 2300  push.w 190        
0BE7: 00BE  .word 190
0BE8: 4E0E  sysCall 14        ; olol_setItemProperty(190, 16833 "Speckled Key", 119, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0BE9: 4C0A  addSP 10          
0BEA: 4400  pushb 0           
0BEB: 4404  pushb 4           
0BEC: 2300  push.w 256        
0BED: 0100  .word 256
0BEE: 510F  eval 15           ; the operation 15
0BEF: 4400  pushb 0           
0BF0: 4400  pushb 0           
0BF1: 4401  pushb 1           
0BF2: 2300  push.w 255        
0BF3: 00FF  .word 255
0BF4: 4400  pushb 0           
0BF5: 4478  pushb 120         
0BF6: 2300  push.w 16834      
0BF7: 41C2  .word 16834
0BF8: 2300  push.w 191        
0BF9: 00BF  .word 191
0BFA: 4E0E  sysCall 14        ; olol_setItemProperty(191, 16834 "Jade Key", 120, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0BFB: 4C0A  addSP 10          
0BFC: 4400  pushb 0           
0BFD: 4404  pushb 4           
0BFE: 2300  push.w 256        
0BFF: 0100  .word 256
0C00: 510F  eval 15           ; the operation 15
0C01: 4400  pushb 0           
0C02: 4400  pushb 0           
0C03: 4401  pushb 1           
0C04: 2300  push.w 255        
0C05: 00FF  .word 255
0C06: 4400  pushb 0           
0C07: 4456  pushb 86          
0C08: 2300  push.w 16824      
0C09: 41B8  .word 16824
0C0A: 2300  push.w 192        
0C0B: 00C0  .word 192
0C0C: 4E0E  sysCall 14        ; olol_setItemProperty(192, 16824 "Mystic Key", 86, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0C0D: 4C0A  addSP 10          
0C0E: 4400  pushb 0           
0C0F: 4404  pushb 4           
0C10: 2300  push.w 256        
0C11: 0100  .word 256
0C12: 510F  eval 15           ; the operation 15
0C13: 4400  pushb 0           
0C14: 4400  pushb 0           
0C15: 4401  pushb 1           
0C16: 2300  push.w 255        
0C17: 00FF  .word 255
0C18: 4400  pushb 0           
0C19: 4457  pushb 87          
0C1A: 2300  push.w 16824      
0C1B: 41B8  .word 16824
0C1C: 2300  push.w 193        
0C1D: 00C1  .word 193
0C1E: 4E0E  sysCall 14        ; olol_setItemProperty(193, 16824 "Mystic Key", 87, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0C1F: 4C0A  addSP 10          
0C20: 4400  pushb 0           
0C21: 4404  pushb 4           
0C22: 2300  push.w 256        
0C23: 0100  .word 256
0C24: 510F  eval 15           ; the operation 15
0C25: 4400  pushb 0           
0C26: 4400  pushb 0           
0C27: 4401  pushb 1           
0C28: 2300  push.w 255        
0C29: 00FF  .word 255
0C2A: 4400  pushb 0           
0C2B: 4458  pushb 88          
0C2C: 2300  push.w 16824      
0C2D: 41B8  .word 16824
0C2E: 2300  push.w 194        
0C2F: 00C2  .word 194
0C30: 4E0E  sysCall 14        ; olol_setItemProperty(194, 16824 "Mystic Key", 88, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0C31: 4C0A  addSP 10          
0C32: 4400  pushb 0           
0C33: 4404  pushb 4           
0C34: 2300  push.w 256        
0C35: 0100  .word 256
0C36: 510F  eval 15           ; the operation 15
0C37: 4400  pushb 0           
0C38: 4400  pushb 0           
0C39: 4401  pushb 1           
0C3A: 2300  push.w 255        
0C3B: 00FF  .word 255
0C3C: 4400  pushb 0           
0C3D: 4459  pushb 89          
0C3E: 2300  push.w 16824      
0C3F: 41B8  .word 16824
0C40: 2300  push.w 195        
0C41: 00C3  .word 195
0C42: 4E0E  sysCall 14        ; olol_setItemProperty(195, 16824 "Mystic Key", 89, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0C43: 4C0A  addSP 10          
0C44: 4400  pushb 0           
0C45: 4404  pushb 4           
0C46: 2300  push.w 256        
0C47: 0100  .word 256
0C48: 510F  eval 15           ; the operation 15
0C49: 4400  pushb 0           
0C4A: 4400  pushb 0           
0C4B: 4401  pushb 1           
0C4C: 2300  push.w 255        
0C4D: 00FF  .word 255
0C4E: 4400  pushb 0           
0C4F: 445A  pushb 90          
0C50: 2300  push.w 16824      
0C51: 41B8  .word 16824
0C52: 2300  push.w 196        
0C53: 00C4  .word 196
0C54: 4E0E  sysCall 14        ; olol_setItemProperty(196, 16824 "Mystic Key", 90, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0C55: 4C0A  addSP 10          
0C56: 4400  pushb 0           
0C57: 4404  pushb 4           
0C58: 2300  push.w 256        
0C59: 0100  .word 256
0C5A: 510F  eval 15           ; the operation 15
0C5B: 4400  pushb 0           
0C5C: 4400  pushb 0           
0C5D: 4401  pushb 1           
0C5E: 2300  push.w 255        
0C5F: 00FF  .word 255
0C60: 4400  pushb 0           
0C61: 445B  pushb 91          
0C62: 2300  push.w 16824      
0C63: 41B8  .word 16824
0C64: 2300  push.w 197        
0C65: 00C5  .word 197
0C66: 4E0E  sysCall 14        ; olol_setItemProperty(197, 16824 "Mystic Key", 91, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0C67: 4C0A  addSP 10          
0C68: 4400  pushb 0           
0C69: 4404  pushb 4           
0C6A: 2300  push.w 256        
0C6B: 0100  .word 256
0C6C: 510F  eval 15           ; the operation 15
0C6D: 4400  pushb 0           
0C6E: 4400  pushb 0           
0C6F: 4401  pushb 1           
0C70: 2300  push.w 255        
0C71: 00FF  .word 255
0C72: 4400  pushb 0           
0C73: 4429  pushb 41          
0C74: 2300  push.w 16799      
0C75: 419F  .word 16799
0C76: 2300  push.w 198        
0C77: 00C6  .word 198
0C78: 4E0E  sysCall 14        ; olol_setItemProperty(198, 16799 "Dawn's Key", 41, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0C79: 4C0A  addSP 10          
0C7A: 4400  pushb 0           
0C7B: 4404  pushb 4           
0C7C: 2300  push.w 256        
0C7D: 0100  .word 256
0C7E: 510F  eval 15           ; the operation 15
0C7F: 4400  pushb 0           
0C80: 4400  pushb 0           
0C81: 4401  pushb 1           
0C82: 2300  push.w 255        
0C83: 00FF  .word 255
0C84: 4400  pushb 0           
0C85: 4429  pushb 41          
0C86: 2300  push.w 16819      
0C87: 41B3  .word 16819
0C88: 2300  push.w 200        
0C89: 00C8  .word 200
0C8A: 4E0E  sysCall 14        ; olol_setItemProperty(200, 16819 "Paulson's Key", 41, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0C8B: 4C0A  addSP 10          
0C8C: 4400  pushb 0           
0C8D: 4404  pushb 4           
0C8E: 2300  push.w 256        
0C8F: 0100  .word 256
0C90: 510F  eval 15           ; the operation 15
0C91: 4400  pushb 0           
0C92: 4400  pushb 0           
0C93: 4401  pushb 1           
0C94: 2300  push.w 255        
0C95: 00FF  .word 255
0C96: 4400  pushb 0           
0C97: 4429  pushb 41          
0C98: 2300  push.w 16820      
0C99: 41B4  .word 16820
0C9A: 2300  push.w 199        
0C9B: 00C7  .word 199
0C9C: 4E0E  sysCall 14        ; olol_setItemProperty(199, 16820 "Nathanial's Key", 41, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0C9D: 4C0A  addSP 10          
0C9E: 4400  pushb 0           
0C9F: 4404  pushb 4           
0CA0: 2300  push.w 256        
0CA1: 0100  .word 256
0CA2: 510F  eval 15           ; the operation 15
0CA3: 4400  pushb 0           
0CA4: 4400  pushb 0           
0CA5: 4401  pushb 1           
0CA6: 2300  push.w 255        
0CA7: 00FF  .word 255
0CA8: 4400  pushb 0           
0CA9: 4429  pushb 41          
0CAA: 2300  push.w 16818      
0CAB: 41B2  .word 16818
0CAC: 2300  push.w 201        
0CAD: 00C9  .word 201
0CAE: 4E0E  sysCall 14        ; olol_setItemProperty(201, 16818 "Geron's Key", 41, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0CAF: 4C0A  addSP 10          
0CB0: 4400  pushb 0           
0CB1: 4404  pushb 4           
0CB2: 2300  push.w 256        
0CB3: 0100  .word 256
0CB4: 510F  eval 15           ; the operation 15
0CB5: 4400  pushb 0           
0CB6: 4400  pushb 0           
0CB7: 4401  pushb 1           
0CB8: 2300  push.w 255        
0CB9: 00FF  .word 255
0CBA: 4400  pushb 0           
0CBB: 4453  pushb 83          
0CBC: 2300  push.w 16947      
0CBD: 4233  .word 16947
0CBE: 2300  push.w 202        
0CBF: 00CA  .word 202
0CC0: 4E0E  sysCall 14        ; olol_setItemProperty(202, 16947 "Death Key", 83, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0CC1: 4C0A  addSP 10          
0CC2: 4400  pushb 0           
0CC3: 4404  pushb 4           
0CC4: 2300  push.w 256        
0CC5: 0100  .word 256
0CC6: 510F  eval 15           ; the operation 15
0CC7: 4400  pushb 0           
0CC8: 4400  pushb 0           
0CC9: 4401  pushb 1           
0CCA: 2300  push.w 255        
0CCB: 00FF  .word 255
0CCC: 4400  pushb 0           
0CCD: 447D  pushb 125         
0CCE: 2300  push.w 16952      
0CCF: 4238  .word 16952
0CD0: 2300  push.w 203        
0CD1: 00CB  .word 203
0CD2: 4E0E  sysCall 14        ; olol_setItemProperty(203, 16952 "Noir key", 125, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0CD3: 4C0A  addSP 10          
0CD4: 4400  pushb 0           
0CD5: 4404  pushb 4           
0CD6: 2300  push.w 256        
0CD7: 0100  .word 256
0CD8: 510F  eval 15           ; the operation 15
0CD9: 4400  pushb 0           
0CDA: 4400  pushb 0           
0CDB: 4401  pushb 1           
0CDC: 2300  push.w 255        
0CDD: 00FF  .word 255
0CDE: 4400  pushb 0           
0CDF: 447E  pushb 126         
0CE0: 2300  push.w 16953      
0CE1: 4239  .word 16953
0CE2: 2300  push.w 204        
0CE3: 00CC  .word 204
0CE4: 4E0E  sysCall 14        ; olol_setItemProperty(204, 16953 "Dull key", 126, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0CE5: 4C0A  addSP 10          
0CE6: 4400  pushb 0           
0CE7: 4404  pushb 4           
0CE8: 2300  push.w 256        
0CE9: 0100  .word 256
0CEA: 510F  eval 15           ; the operation 15
0CEB: 4400  pushb 0           
0CEC: 4400  pushb 0           
0CED: 4401  pushb 1           
0CEE: 2300  push.w 255        
0CEF: 00FF  .word 255
0CF0: 4400  pushb 0           
0CF1: 447F  pushb 127         
0CF2: 2300  push.w 16954      
0CF3: 423A  .word 16954
0CF4: 2300  push.w 205        
0CF5: 00CD  .word 205
0CF6: 4E0E  sysCall 14        ; olol_setItemProperty(205, 16954 "Oily key", 127, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0CF7: 4C0A  addSP 10          
0CF8: 4400  pushb 0           
0CF9: 4404  pushb 4           
0CFA: 2300  push.w 256        
0CFB: 0100  .word 256
0CFC: 510F  eval 15           ; the operation 15
0CFD: 4400  pushb 0           
0CFE: 4400  pushb 0           
0CFF: 4401  pushb 1           
0D00: 2300  push.w 255        
0D01: 00FF  .word 255
0D02: 4400  pushb 0           
0D03: 443D  pushb 61          
0D04: 2300  push.w 16956      
0D05: 423C  .word 16956
0D06: 2300  push.w 206        
0D07: 00CE  .word 206
0D08: 4E0E  sysCall 14        ; olol_setItemProperty(206, 16956 "Carrion key", 61, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0D09: 4C0A  addSP 10          
0D0A: 4400  pushb 0           
0D0B: 4404  pushb 4           
0D0C: 2300  push.w 256        
0D0D: 0100  .word 256
0D0E: 510F  eval 15           ; the operation 15
0D0F: 4400  pushb 0           
0D10: 4400  pushb 0           
0D11: 4401  pushb 1           
0D12: 2300  push.w 255        
0D13: 00FF  .word 255
0D14: 4400  pushb 0           
0D15: 443D  pushb 61          
0D16: 2300  push.w 16959      
0D17: 423F  .word 16959
0D18: 2300  push.w 207        
0D19: 00CF  .word 207
0D1A: 4E0E  sysCall 14        ; olol_setItemProperty(207, 16959 "Blood key", 61, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0D1B: 4C0A  addSP 10          
0D1C: 4400  pushb 0           
0D1D: 4404  pushb 4           
0D1E: 2300  push.w 256        
0D1F: 0100  .word 256
0D20: 510F  eval 15           ; the operation 15
0D21: 4400  pushb 0           
0D22: 4400  pushb 0           
0D23: 4401  pushb 1           
0D24: 2300  push.w 255        
0D25: 00FF  .word 255
0D26: 4400  pushb 0           
0D27: 4476  pushb 118         
0D28: 2300  push.w 16955      
0D29: 423B  .word 16955
0D2A: 2300  push.w 208        
0D2B: 00D0  .word 208
0D2C: 4E0E  sysCall 14        ; olol_setItemProperty(208, 16955 "Adder key", 118, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0D2D: 4C0A  addSP 10          
0D2E: 4400  pushb 0           
0D2F: 4404  pushb 4           
0D30: 2300  push.w 256        
0D31: 0100  .word 256
0D32: 510F  eval 15           ; the operation 15
0D33: 4400  pushb 0           
0D34: 4400  pushb 0           
0D35: 4401  pushb 1           
0D36: 2300  push.w 255        
0D37: 00FF  .word 255
0D38: 4400  pushb 0           
0D39: 444A  pushb 74          
0D3A: 2300  push.w 16964      
0D3B: 4244  .word 16964
0D3C: 2300  push.w 209        
0D3D: 00D1  .word 209
0D3E: 4E0E  sysCall 14        ; olol_setItemProperty(209, 16964 "Shiney key", 74, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0D3F: 4C0A  addSP 10          
0D40: 4400  pushb 0           
0D41: 4404  pushb 4           
0D42: 2300  push.w 256        
0D43: 0100  .word 256
0D44: 510F  eval 15           ; the operation 15
0D45: 4400  pushb 0           
0D46: 4400  pushb 0           
0D47: 4401  pushb 1           
0D48: 2300  push.w 255        
0D49: 00FF  .word 255
0D4A: 4400  pushb 0           
0D4B: 444B  pushb 75          
0D4C: 2300  push.w 16965      
0D4D: 4245  .word 16965
0D4E: 2300  push.w 210        
0D4F: 00D2  .word 210
0D50: 4E0E  sysCall 14        ; olol_setItemProperty(210, 16965 "Rusty key", 75, 0, 255, 1, 0, 0, ?, 0) [the id 14]
0D51: 4C0A  addSP 10          
0D52: 4400  pushb 0           
0D53: 4404  pushb 4           
0D54: 4400  pushb 0           
0D55: 4400  pushb 0           
0D56: 4400  pushb 0           
0D57: 2300  push.w 255        
0D58: 00FF  .word 255
0D59: 4400  pushb 0           
0D5A: 446A  pushb 106         
0D5B: 2300  push.w 16753      
0D5C: 4171  .word 16753
0D5D: 2300  push.w 211        
0D5E: 00D3  .word 211
0D5F: 4E0E  sysCall 14        ; olol_setItemProperty(211, 16753 "Empty flask", 106, 0, 255, 0, 0, 0, 4, 0) [the id 14]
0D60: 4C0A  addSP 10          
0D61: 4400  pushb 0           
0D62: 4401  pushb 1           
0D63: 4404  pushb 4           
0D64: 510F  eval 15           ; the operation 15
0D65: 4400  pushb 0           
0D66: 4410  pushb 16          
0D67: 4404  pushb 4           
0D68: 4420  pushb 32          
0D69: 4400  pushb 0           
0D6A: 446B  pushb 107         
0D6B: 2300  push.w 16807      
0D6C: 41A7  .word 16807
0D6D: 2300  push.w 212        
0D6E: 00D4  .word 212
0D6F: 4E0E  sysCall 14        ; olol_setItemProperty(212, 16807 "Swamp Vial", 107, 0, 32, 4, 16, 0, ?, 0) [the id 14]
0D70: 4C0A  addSP 10          
0D71: 4400  pushb 0           
0D72: 4401  pushb 1           
0D73: 4404  pushb 4           
0D74: 510F  eval 15           ; the operation 15
0D75: 4400  pushb 0           
0D76: 4410  pushb 16          
0D77: 4404  pushb 4           
0D78: 4420  pushb 32          
0D79: 4400  pushb 0           
0D7A: 446C  pushb 108         
0D7B: 2300  push.w 16808      
0D7C: 41A8  .word 16808
0D7D: 2300  push.w 213        
0D7E: 00D5  .word 213
0D7F: 4E0E  sysCall 14        ; olol_setItemProperty(213, 16808 "Honey", 108, 0, 32, 4, 16, 0, ?, 0) [the id 14]
0D80: 4C0A  addSP 10          
0D81: 4400  pushb 0           
0D82: 4401  pushb 1           
0D83: 4404  pushb 4           
0D84: 510F  eval 15           ; the operation 15
0D85: 4400  pushb 0           
0D86: 4410  pushb 16          
0D87: 4404  pushb 4           
0D88: 4420  pushb 32          
0D89: 4400  pushb 0           
0D8A: 446D  pushb 109         
0D8B: 2300  push.w 16809      
0D8C: 41A9  .word 16809
0D8D: 2300  push.w 214        
0D8E: 00D6  .word 214
0D8F: 4E0E  sysCall 14        ; olol_setItemProperty(214, 16809 "Earth Vial", 109, 0, 32, 4, 16, 0, ?, 0) [the id 14]
0D90: 4C0A  addSP 10          
0D91: 4400  pushb 0           
0D92: 4401  pushb 1           
0D93: 4400  pushb 0           
0D94: 4400  pushb 0           
0D95: 4400  pushb 0           
0D96: 441E  pushb 30          
0D97: 4400  pushb 0           
0D98: 4472  pushb 114         
0D99: 2300  push.w 16821      
0D9A: 41B5  .word 16821
0D9B: 2300  push.w 215        
0D9C: 00D7  .word 215
0D9D: 4E0E  sysCall 14        ; olol_setItemProperty(215, 16821 "Bannon's reserve", 114, 0, 30, 0, 0, 0, 1, 0) [the id 14]
0D9E: 4C0A  addSP 10          
0D9F: 4414  pushb 20          
0DA0: 4401  pushb 1           
0DA1: 4420  pushb 32          
0DA2: 510F  eval 15           ; the operation 15
0DA3: 4400  pushb 0           
0DA4: 4410  pushb 16          
0DA5: 4404  pushb 4           
0DA6: 4404  pushb 4           
0DA7: 4400  pushb 0           
0DA8: 441E  pushb 30          
0DA9: 2300  push.w 16722      
0DAA: 4152  .word 16722
0DAB: 2300  push.w 216        
0DAC: 00D8  .word 216
0DAD: 4E0E  sysCall 14        ; olol_setItemProperty(216, 16722 "Salve", 30, 0, 4, 4, 16, 0, ?, 20) [the id 14]
0DAE: 4C0A  addSP 10          
0DAF: 4405  pushb 5           
0DB0: 4401  pushb 1           
0DB1: 4420  pushb 32          
0DB2: 510F  eval 15           ; the operation 15
0DB3: 4400  pushb 0           
0DB4: 4406  pushb 6           
0DB5: 4401  pushb 1           
0DB6: 4404  pushb 4           
0DB7: 4400  pushb 0           
0DB8: 442B  pushb 43          
0DB9: 2300  push.w 16724      
0DBA: 4154  .word 16724
0DBB: 2300  push.w 217        
0DBC: 00D9  .word 217
0DBD: 4E0E  sysCall 14        ; olol_setItemProperty(217, 16724 "Aloe", 43, 0, 4, 1, 6, 0, ?, 5) [the id 14]
0DBE: 4C0A  addSP 10          
0DBF: 440A  pushb 10          
0DC0: 4401  pushb 1           
0DC1: 4420  pushb 32          
0DC2: 510F  eval 15           ; the operation 15
0DC3: 4400  pushb 0           
0DC4: 4406  pushb 6           
0DC5: 4402  pushb 2           
0DC6: 4404  pushb 4           
0DC7: 4400  pushb 0           
0DC8: 442A  pushb 42          
0DC9: 2300  push.w 16725      
0DCA: 4155  .word 16725
0DCB: 2300  push.w 218        
0DCC: 00DA  .word 218
0DCD: 4E0E  sysCall 14        ; olol_setItemProperty(218, 16725 "Ginseng", 42, 0, 4, 2, 6, 0, ?, 10) [the id 14]
0DCE: 4C0A  addSP 10          
0DCF: 4400  pushb 0           
0DD0: 4401  pushb 1           
0DD1: 4400  pushb 0           
0DD2: 4400  pushb 0           
0DD3: 4400  pushb 0           
0DD4: 441F  pushb 31          
0DD5: 4440  pushb 64          
0DD6: 4468  pushb 104         
0DD7: 2300  push.w 16804      
0DD8: 41A4  .word 16804
0DD9: 2300  push.w 219        
0DDA: 00DB  .word 219
0DDB: 4E0E  sysCall 14        ; olol_setItemProperty(219, 16804 "Jade Necklace", 104, 64, 31, 0, 0, 0, 1, 0) [the id 14]
0DDC: 4C0A  addSP 10          
0DDD: 4400  pushb 0           
0DDE: 4404  pushb 4           
0DDF: 4401  pushb 1           
0DE0: 510F  eval 15           ; the operation 15
0DE1: 4400  pushb 0           
0DE2: 4400  pushb 0           
0DE3: 4400  pushb 0           
0DE4: 441F  pushb 31          
0DE5: 4440  pushb 64          
0DE6: 4469  pushb 105         
0DE7: 2300  push.w 16743      
0DE8: 4167  .word 16743
0DE9: 2300  push.w 220        
0DEA: 00DC  .word 220
0DEB: 4E0E  sysCall 14        ; olol_setItemProperty(220, 16743 "Ruby of Truth", 105, 64, 31, 0, 0, 0, ?, 0) [the id 14]
0DEC: 4C0A  addSP 10          
0DED: 4400  pushb 0           
0DEE: 4404  pushb 4           
0DEF: 4400  pushb 0           
0DF0: 4400  pushb 0           
0DF1: 4400  pushb 0           
0DF2: 2300  push.w 255        
0DF3: 00FF  .word 255
0DF4: 4400  pushb 0           
0DF5: 4467  pushb 103         
0DF6: 2300  push.w 16805      
0DF7: 41A5  .word 16805
0DF8: 2300  push.w 221        
0DF9: 00DD  .word 221
0DFA: 4E0E  sysCall 14        ; olol_setItemProperty(221, 16805 "Diamond", 103, 0, 255, 0, 0, 0, 4, 0) [the id 14]
0DFB: 4C0A  addSP 10          
0DFC: 4400  pushb 0           
0DFD: 4404  pushb 4           
0DFE: 4400  pushb 0           
0DFF: 4400  pushb 0           
0E00: 4400  pushb 0           
0E01: 2300  push.w 255        
0E02: 00FF  .word 255
0E03: 4400  pushb 0           
0E04: 4431  pushb 49          
0E05: 2300  push.w 16736      
0E06: 4160  .word 16736
0E07: 2300  push.w 222        
0E08: 00DE  .word 222
0E09: 4E0E  sysCall 14        ; olol_setItemProperty(222, 16736 "Emerald Eye", 49, 0, 255, 0, 0, 0, 4, 0) [the id 14]
0E0A: 4C0A  addSP 10          
0E0B: 4400  pushb 0           
0E0C: 4404  pushb 4           
0E0D: 4400  pushb 0           
0E0E: 4400  pushb 0           
0E0F: 4400  pushb 0           
0E10: 2300  push.w 255        
0E11: 00FF  .word 255
0E12: 4400  pushb 0           
0E13: 4430  pushb 48          
0E14: 2300  push.w 16737      
0E15: 4161  .word 16737
0E16: 2300  push.w 223        
0E17: 00DF  .word 223
0E18: 4E0E  sysCall 14        ; olol_setItemProperty(223, 16737 "Sapphire Eye", 48, 0, 255, 0, 0, 0, 4, 0) [the id 14]
0E19: 4C0A  addSP 10          
0E1A: 4400  pushb 0           
0E1B: 4404  pushb 4           
0E1C: 4400  pushb 0           
0E1D: 4400  pushb 0           
0E1E: 4400  pushb 0           
0E1F: 2300  push.w 255        
0E20: 00FF  .word 255
0E21: 4400  pushb 0           
0E22: 4451  pushb 81          
0E23: 2300  push.w 16756      
0E24: 4174  .word 16756
0E25: 2300  push.w 224        
0E26: 00E0  .word 224
0E27: 4E0E  sysCall 14        ; olol_setItemProperty(224, 16756 "Gold Jewel", 81, 0, 255, 0, 0, 0, 4, 0) [the id 14]
0E28: 4C0A  addSP 10          
0E29: 4464  pushb 100         
0E2A: 4404  pushb 4           
0E2B: 4400  pushb 0           
0E2C: 4400  pushb 0           
0E2D: 4400  pushb 0           
0E2E: 2300  push.w 255        
0E2F: 00FF  .word 255
0E30: 2300  push.w 1536       
0E31: 0600  .word 1536
0E32: 4474  pushb 116         
0E33: 2300  push.w 16741      
0E34: 4165  .word 16741
0E35: 2300  push.w 225        
0E36: 00E1  .word 225
0E37: 4E0E  sysCall 14        ; olol_setItemProperty(225, 16741 "Bezel ring", 116, 1536, 255, 0, 0, 0, 4, 100) [the id 14]
0E38: 4C0A  addSP 10          
0E39: 4400  pushb 0           
0E3A: 4404  pushb 4           
0E3B: 4405  pushb 5           
0E3C: 4400  pushb 0           
0E3D: 4400  pushb 0           
0E3E: 4401  pushb 1           
0E3F: 2300  push.w 1536       
0E40: 0600  .word 1536
0E41: 4452  pushb 82          
0E42: 2300  push.w 16802      
0E43: 41A2  .word 16802
0E44: 2300  push.w 226        
0E45: 00E2  .word 226
0E46: 4E0E  sysCall 14        ; olol_setItemProperty(226, 16802 "Amber Ring", 82, 1536, 1, 0, 0, 5, 4, 0) [the id 14]
0E47: 4C0A  addSP 10          
0E48: 4432  pushb 50          
0E49: 4404  pushb 4           
0E4A: 4400  pushb 0           
0E4B: 4400  pushb 0           
0E4C: 4400  pushb 0           
0E4D: 2300  push.w 255        
0E4E: 00FF  .word 255
0E4F: 2300  push.w 1536       
0E50: 0600  .word 1536
0E51: 4452  pushb 82          
0E52: 2300  push.w 16827      
0E53: 41BB  .word 16827
0E54: 2300  push.w 227        
0E55: 00E3  .word 227
0E56: 4E0E  sysCall 14        ; olol_setItemProperty(227, 16827 "Talba Ring", 82, 1536, 255, 0, 0, 0, 4, 50) [the id 14]
0E57: 4C0A  addSP 10          
0E58: 2300  push.w 200        
0E59: 00C8  .word 200
0E5A: 4404  pushb 4           
0E5B: 4400  pushb 0           
0E5C: 4400  pushb 0           
0E5D: 4400  pushb 0           
0E5E: 2300  push.w 255        
0E5F: 00FF  .word 255
0E60: 2300  push.w 1536       
0E61: 0600  .word 1536
0E62: 4452  pushb 82          
0E63: 2300  push.w 16742      
0E64: 4166  .word 16742
0E65: 2300  push.w 228        
0E66: 00E4  .word 228
0E67: 4E0E  sysCall 14        ; olol_setItemProperty(228, 16742 "Duble ring", 82, 1536, 255, 0, 0, 0, 4, 200) [the id 14]
0E68: 4C0A  addSP 10          
0E69: 2300  push.w 200        
0E6A: 00C8  .word 200
0E6B: 4404  pushb 4           
0E6C: 4400  pushb 0           
0E6D: 4400  pushb 0           
0E6E: 4400  pushb 0           
0E6F: 2300  push.w 255        
0E70: 00FF  .word 255
0E71: 2300  push.w 1536       
0E72: 0600  .word 1536
0E73: 2300  push.w 129        
0E74: 0081  .word 129
0E75: 2300  push.w 16957      
0E76: 423D  .word 16957
0E77: 2300  push.w 229        
0E78: 00E5  .word 229
0E79: 4E0E  sysCall 14        ; olol_setItemProperty(229, 16957 "Cloud ring", 129, 1536, 255, 0, 0, 0, 4, 200) [the id 14]
0E7A: 4C0A  addSP 10          
0E7B: 2300  push.w 200        
0E7C: 00C8  .word 200
0E7D: 4404  pushb 4           
0E7E: 4400  pushb 0           
0E7F: 4400  pushb 0           
0E80: 4400  pushb 0           
0E81: 2300  push.w 255        
0E82: 00FF  .word 255
0E83: 2300  push.w 1536       
0E84: 0600  .word 1536
0E85: 2300  push.w 129        
0E86: 0081  .word 129
0E87: 2300  push.w 16958      
0E88: 423E  .word 16958
0E89: 2300  push.w 230        
0E8A: 00E6  .word 230
0E8B: 4E0E  sysCall 14        ; olol_setItemProperty(230, 16958 "Zephyr ring", 129, 1536, 255, 0, 0, 0, 4, 200) [the id 14]
0E8C: 4C0A  addSP 10          
0E8D: 2300  push.w 150        
0E8E: 0096  .word 150
0E8F: 4401  pushb 1           
0E90: 4404  pushb 4           
0E91: 510F  eval 15           ; the operation 15
0E92: 4400  pushb 0           
0E93: 4400  pushb 0           
0E94: 4409  pushb 9           
0E95: 4414  pushb 20          
0E96: 4400  pushb 0           
0E97: 4454  pushb 84          
0E98: 2300  push.w 16634      
0E99: 40FA  .word 16634
0E9A: 2300  push.w 231        
0E9B: 00E7  .word 231
0E9C: 4E0E  sysCall 14        ; olol_setItemProperty(231, 16634 "Ebony staff", 84, 0, 20, 9, 0, 0, ?, 150) [the id 14]
0E9D: 4C0A  addSP 10          
0E9E: 2300  push.w 300        
0E9F: 012C  .word 300
0EA0: 4401  pushb 1           
0EA1: 4400  pushb 0           
0EA2: 4400  pushb 0           
0EA3: 4403  pushb 3           
0EA4: 4414  pushb 20          
0EA5: 4400  pushb 0           
0EA6: 441C  pushb 28          
0EA7: 2300  push.w 16838      
0EA8: 41C6  .word 16838
0EA9: 2300  push.w 232        
0EAA: 00E8  .word 232
0EAB: 4E0E  sysCall 14        ; olol_setItemProperty(232, 16838 "Wand of Fireballs", 28, 0, 20, 3, 0, 0, 1, 300) [the id 14]
0EAC: 4C0A  addSP 10          
0EAD: 2300  push.w 1000       
0EAE: 03E8  .word 1000
0EAF: 4401  pushb 1           
0EB0: 4404  pushb 4           
0EB1: 510F  eval 15           ; the operation 15
0EB2: 4400  pushb 0           
0EB3: 4400  pushb 0           
0EB4: 4405  pushb 5           
0EB5: 4414  pushb 20          
0EB6: 4400  pushb 0           
0EB7: 441B  pushb 27          
0EB8: 2300  push.w 16840      
0EB9: 41C8  .word 16840
0EBA: 4413  pushb 19          
0EBB: 4E0E  sysCall 14        ; olol_setItemProperty(19, 16840 "Wand of Death", 27, 0, 20, 5, 0, 0, ?, 1000) [the id 14]
0EBC: 4C0A  addSP 10          
0EBD: 2300  push.w 1000       
0EBE: 03E8  .word 1000
0EBF: 4401  pushb 1           
0EC0: 4400  pushb 0           
0EC1: 4400  pushb 0           
0EC2: 4406  pushb 6           
0EC3: 4414  pushb 20          
0EC4: 4405  pushb 5           
0EC5: 441C  pushb 28          
0EC6: 2300  push.w 16839      
0EC7: 41C7  .word 16839
0EC8: 2300  push.w 233        
0EC9: 00E9  .word 233
0ECA: 4E0E  sysCall 14        ; olol_setItemProperty(233, 16839 "Wand of Lightning", 28, 5, 20, 6, 0, 0, 1, 1000) [the id 14]
0ECB: 4C0A  addSP 10          
0ECC: 2300  push.w 1000       
0ECD: 03E8  .word 1000
0ECE: 4401  pushb 1           
0ECF: 4404  pushb 4           
0ED0: 510F  eval 15           ; the operation 15
0ED1: 4400  pushb 0           
0ED2: 4400  pushb 0           
0ED3: 4402  pushb 2           
0ED4: 440E  pushb 14          
0ED5: 4400  pushb 0           
0ED6: 4422  pushb 34          
0ED7: 2300  push.w 16728      
0ED8: 4158  .word 16728
0ED9: 2300  push.w 234        
0EDA: 00EA  .word 234
0EDB: 4E0E  sysCall 14        ; olol_setItemProperty(234, 16728 "Freeze scroll", 34, 0, 14, 2, 0, 0, ?, 1000) [the id 14]
0EDC: 4C0A  addSP 10          
0EDD: 2300  push.w 1000       
0EDE: 03E8  .word 1000
0EDF: 4401  pushb 1           
0EE0: 4404  pushb 4           
0EE1: 510F  eval 15           ; the operation 15
0EE2: 4400  pushb 0           
0EE3: 4400  pushb 0           
0EE4: 4406  pushb 6           
0EE5: 440E  pushb 14          
0EE6: 4400  pushb 0           
0EE7: 4422  pushb 34          
0EE8: 2300  push.w 16729      
0EE9: 4159  .word 16729
0EEA: 2300  push.w 235        
0EEB: 00EB  .word 235
0EEC: 4E0E  sysCall 14        ; olol_setItemProperty(235, 16729 "Lightning scroll", 34, 0, 14, 6, 0, 0, ?, 1000) [the id 14]
0EED: 4C0A  addSP 10          
0EEE: 2300  push.w 1000       
0EEF: 03E8  .word 1000
0EF0: 4401  pushb 1           
0EF1: 4404  pushb 4           
0EF2: 510F  eval 15           ; the operation 15
0EF3: 4400  pushb 0           
0EF4: 4400  pushb 0           
0EF5: 4403  pushb 3           
0EF6: 440E  pushb 14          
0EF7: 4400  pushb 0           
0EF8: 4422  pushb 34          
0EF9: 2300  push.w 16730      
0EFA: 415A  .word 16730
0EFB: 2300  push.w 236        
0EFC: 00EC  .word 236
0EFD: 4E0E  sysCall 14        ; olol_setItemProperty(236, 16730 "Fireball scroll", 34, 0, 14, 3, 0, 0, ?, 1000) [the id 14]
0EFE: 4C0A  addSP 10          
0EFF: 2300  push.w 1000       
0F00: 03E8  .word 1000
0F01: 4401  pushb 1           
0F02: 4404  pushb 4           
0F03: 510F  eval 15           ; the operation 15
0F04: 4400  pushb 0           
0F05: 4400  pushb 0           
0F06: 4404  pushb 4           
0F07: 440E  pushb 14          
0F08: 4400  pushb 0           
0F09: 4422  pushb 34          
0F0A: 2300  push.w 16731      
0F0B: 415B  .word 16731
0F0C: 2300  push.w 237        
0F0D: 00ED  .word 237
0F0E: 4E0E  sysCall 14        ; olol_setItemProperty(237, 16731 "Hand of Fate scroll", 34, 0, 14, 4, 0, 0, ?, 1000) [the id 14]
0F0F: 4C0A  addSP 10          
0F10: 2300  push.w 1000       
0F11: 03E8  .word 1000
0F12: 4401  pushb 1           
0F13: 4404  pushb 4           
0F14: 510F  eval 15           ; the operation 15
0F15: 4400  pushb 0           
0F16: 4400  pushb 0           
0F17: 4405  pushb 5           
0F18: 440E  pushb 14          
0F19: 4400  pushb 0           
0F1A: 4422  pushb 34          
0F1B: 2300  push.w 16732      
0F1C: 415C  .word 16732
0F1D: 2300  push.w 238        
0F1E: 00EE  .word 238
0F1F: 4E0E  sysCall 14        ; olol_setItemProperty(238, 16732 "Mist of Doom scroll", 34, 0, 14, 5, 0, 0, ?, 1000) [the id 14]
0F20: 4C0A  addSP 10          
0F21: 2300  push.w 1000       
0F22: 03E8  .word 1000
0F23: 4401  pushb 1           
0F24: 4404  pushb 4           
0F25: 510F  eval 15           ; the operation 15
0F26: 4400  pushb 0           
0F27: 4400  pushb 0           
0F28: 4407  pushb 7           
0F29: 440E  pushb 14          
0F2A: 4400  pushb 0           
0F2B: 4422  pushb 34          
0F2C: 2300  push.w 16733      
0F2D: 415D  .word 16733
0F2E: 2300  push.w 239        
0F2F: 00EF  .word 239
0F30: 4E0E  sysCall 14        ; olol_setItemProperty(239, 16733 "Vortex scroll", 34, 0, 14, 7, 0, 0, ?, 1000) [the id 14]
0F31: 4C0A  addSP 10          
0F32: 4400  pushb 0           
0F33: 4401  pushb 1           
0F34: 4400  pushb 0           
0F35: 2300  push.w 16486      
0F36: 4066  .word 16486
0F37: 2300  push.w 65280      
0F38: FF00  .word 65280
0F39: 510E  eval 14           ; the operation 14
0F3A: 4408  pushb 8           
0F3B: 510C  eval 12           ; the operation 12
0F3C: 2300  push.w 16486      
0F3D: 4066  .word 16486
0F3E: 2300  push.w 255        
0F3F: 00FF  .word 255
0F40: 510E  eval 14           ; the operation 14
0F41: 440C  pushb 12          
0F42: 4400  pushb 0           
0F43: 4422  pushb 34          
0F44: 2300  push.w 16747      
0F45: 416B  .word 16747
0F46: 2300  push.w 240        
0F47: 00F0  .word 240
0F48: 4E0E  sysCall 14        ; olol_setItemProperty(240, 16747 "Burnt Scroll", 34, 0, 12, ?, ?, 0, 1, 0) [the id 14]
0F49: 4C0A  addSP 10          
0F4A: 4400  pushb 0           
0F4B: 4401  pushb 1           
0F4C: 4404  pushb 4           
0F4D: 510F  eval 15           ; the operation 15
0F4E: 4400  pushb 0           
0F4F: 4400  pushb 0           
0F50: 4400  pushb 0           
0F51: 4411  pushb 17          
0F52: 4400  pushb 0           
0F53: 4422  pushb 34          
0F54: 2300  push.w 16754      
0F55: 4172  .word 16754
0F56: 2300  push.w 241        
0F57: 00F1  .word 241
0F58: 4E0E  sysCall 14        ; olol_setItemProperty(241, 16754 "Riddle Scroll", 34, 0, 17, 0, 0, 0, ?, 0) [the id 14]
0F59: 4C0A  addSP 10          
0F5A: 4400  pushb 0           
0F5B: 4401  pushb 1           
0F5C: 4400  pushb 0           
0F5D: 2300  push.w 16758      
0F5E: 4176  .word 16758
0F5F: 2300  push.w 65280      
0F60: FF00  .word 65280
0F61: 510E  eval 14           ; the operation 14
0F62: 4408  pushb 8           
0F63: 510C  eval 12           ; the operation 12
0F64: 2300  push.w 16758      
0F65: 4176  .word 16758
0F66: 2300  push.w 255        
0F67: 00FF  .word 255
0F68: 510E  eval 14           ; the operation 14
0F69: 440C  pushb 12          
0F6A: 4400  pushb 0           
0F6B: 4443  pushb 67          
0F6C: 2300  push.w 16751      
0F6D: 416F  .word 16751
0F6E: 2300  push.w 242        
0F6F: 00F2  .word 242
0F70: 4E0E  sysCall 14        ; olol_setItemProperty(242, 16751 "Note", 67, 0, 12, ?, ?, 0, 1, 0) [the id 14]
0F71: 4C0A  addSP 10          
0F72: 4400  pushb 0           
0F73: 2300  push.w 128        
0F74: 0080  .word 128
0F75: 4440  pushb 64          
0F76: 510F  eval 15           ; the operation 15
0F77: 4400  pushb 0           
0F78: 4400  pushb 0           
0F79: 4400  pushb 0           
0F7A: 4409  pushb 9           
0F7B: 4400  pushb 0           
0F7C: 442D  pushb 45          
0F7D: 2300  push.w 16738      
0F7E: 4162  .word 16738
0F7F: 2300  push.w 243        
0F80: 00F3  .word 243
0F81: 4E0E  sysCall 14        ; olol_setItemProperty(243, 16738 "Coin Purse", 45, 0, 9, 0, 0, 0, ?, 0) [the id 14]
0F82: 4C0A  addSP 10          
0F83: 4400  pushb 0           
0F84: 4401  pushb 1           
0F85: 4404  pushb 4           
0F86: 510F  eval 15           ; the operation 15
0F87: 4400  pushb 0           
0F88: 2300  push.w 16760      
0F89: 4178  .word 16760
0F8A: 2300  push.w 65280      
0F8B: FF00  .word 65280
0F8C: 510E  eval 14           ; the operation 14
0F8D: 4408  pushb 8           
0F8E: 510C  eval 12           ; the operation 12
0F8F: 2300  push.w 16760      
0F90: 4178  .word 16760
0F91: 2300  push.w 255        
0F92: 00FF  .word 255
0F93: 510E  eval 14           ; the operation 14
0F94: 440C  pushb 12          
0F95: 4400  pushb 0           
0F96: 4428  pushb 40          
0F97: 2300  push.w 16726      
0F98: 4156  .word 16726
0F99: 2300  push.w 244        
0F9A: 00F4  .word 244
0F9B: 4E0E  sysCall 14        ; olol_setItemProperty(244, 16726 "Writ of Passage", 40, 0, 12, ?, ?, 0, ?, 0) [the id 14]
0F9C: 4C0A  addSP 10          
0F9D: 4432  pushb 50          
0F9E: 4404  pushb 4           
0F9F: 4400  pushb 0           
0FA0: 4400  pushb 0           
0FA1: 4400  pushb 0           
0FA2: 2300  push.w 255        
0FA3: 00FF  .word 255
0FA4: 4400  pushb 0           
0FA5: 4425  pushb 37          
0FA6: 2300  push.w 16735      
0FA7: 415F  .word 16735
0FA8: 2300  push.w 245        
0FA9: 00F5  .word 245
0FAA: 4E0E  sysCall 14        ; olol_setItemProperty(245, 16735 "Lockpicks", 37, 0, 255, 0, 0, 0, 4, 50) [the id 14]
0FAB: 4C0A  addSP 10          
0FAC: 2300  push.w 3000       
0FAD: 0BB8  .word 3000
0FAE: 4401  pushb 1           
0FAF: 4420  pushb 32          
0FB0: 510F  eval 15           ; the operation 15
0FB1: 4404  pushb 4           
0FB2: 510F  eval 15           ; the operation 15
0FB3: 4400  pushb 0           
0FB4: 4401  pushb 1           
0FB5: 2300  push.w 255        
0FB6: 00FF  .word 255
0FB7: 440F  pushb 15          
0FB8: 4400  pushb 0           
0FB9: 4436  pushb 54          
0FBA: 2300  push.w 16739      
0FBB: 4163  .word 16739
0FBC: 2300  push.w 246        
0FBD: 00F6  .word 246
0FBE: 4E0E  sysCall 14        ; olol_setItemProperty(246, 16739 "Silver goblet", 54, 0, 15, 255, 1, 0, ?, 3000) [the id 14]
0FBF: 4C0A  addSP 10          
0FC0: 4400  pushb 0           
0FC1: 4404  pushb 4           
0FC2: 2300  push.w 128        
0FC3: 0080  .word 128
0FC4: 510F  eval 15           ; the operation 15
0FC5: 4400  pushb 0           
0FC6: 4400  pushb 0           
0FC7: 4400  pushb 0           
0FC8: 440D  pushb 13          
0FC9: 4400  pushb 0           
0FCA: 4400  pushb 0           
0FCB: 2300  push.w 16740      
0FCC: 4164  .word 16740
0FCD: 2300  push.w 247        
0FCE: 00F7  .word 247
0FCF: 4E0E  sysCall 14        ; olol_setItemProperty(247, 16740 "Broken glass", 0, 0, 13, 0, 0, 0, ?, 0) [the id 14]
0FD0: 4C0A  addSP 10          
0FD1: 440A  pushb 10          
0FD2: 4401  pushb 1           
0FD3: 4400  pushb 0           
0FD4: 4400  pushb 0           
0FD5: 4400  pushb 0           
0FD6: 4408  pushb 8           
0FD7: 4400  pushb 0           
0FD8: 441F  pushb 31          
0FD9: 2300  push.w 16745      
0FDA: 4169  .word 16745
0FDB: 2300  push.w 248        
0FDC: 00F8  .word 248
0FDD: 4E0E  sysCall 14        ; olol_setItemProperty(248, 16745 "Oil Flask", 31, 0, 8, 0, 0, 0, 1, 10) [the id 14]
0FDE: 4C0A  addSP 10          
0FDF: 4400  pushb 0           
0FE0: 4404  pushb 4           
0FE1: 4440  pushb 64          
0FE2: 510F  eval 15           ; the operation 15
0FE3: 2300  push.w 128        
0FE4: 0080  .word 128
0FE5: 510F  eval 15           ; the operation 15
0FE6: 4400  pushb 0           
0FE7: 4400  pushb 0           
0FE8: 4400  pushb 0           
0FE9: 440A  pushb 10          
0FEA: 4400  pushb 0           
0FEB: 442C  pushb 44          
0FEC: 2300  push.w 16746      
0FED: 416A  .word 16746
0FEE: 2300  push.w 249        
0FEF: 00F9  .word 249
0FF0: 4E0E  sysCall 14        ; olol_setItemProperty(249, 16746 "Lantern", 44, 0, 10, 0, 0, 0, ?, 0) [the id 14]
0FF1: 4C0A  addSP 10          
0FF2: 4400  pushb 0           
0FF3: 4408  pushb 8           
0FF4: 4400  pushb 0           
0FF5: 4402  pushb 2           
0FF6: 4402  pushb 2           
0FF7: 4402  pushb 2           
0FF8: 4405  pushb 5           
0FF9: 4432  pushb 50          
0FFA: 2300  push.w 16706      
0FFB: 4142  .word 16706
0FFC: 2300  push.w 250        
0FFD: 00FA  .word 250
0FFE: 4E0E  sysCall 14        ; olol_setItemProperty(250, 16706 "Humanoid bone", 50, 5, 2, 2, 2, 0, 8, 0) [the id 14]
0FFF: 4C0A  addSP 10          
1000: 4400  pushb 0           
1001: 4408  pushb 8           
1002: 4400  pushb 0           
1003: 4402  pushb 2           
1004: 4402  pushb 2           
1005: 4402  pushb 2           
1006: 4405  pushb 5           
1007: 4433  pushb 51          
1008: 2300  push.w 16707      
1009: 4143  .word 16707
100A: 2300  push.w 251        
100B: 00FB  .word 251
100C: 4E0E  sysCall 14        ; olol_setItemProperty(251, 16707 "Humanoid bone", 51, 5, 2, 2, 2, 0, 8, 0) [the id 14]
100D: 4C0A  addSP 10          
100E: 4400  pushb 0           
100F: 4408  pushb 8           
1010: 4400  pushb 0           
1011: 4402  pushb 2           
1012: 4402  pushb 2           
1013: 4402  pushb 2           
1014: 4405  pushb 5           
1015: 4434  pushb 52          
1016: 2300  push.w 16708      
1017: 4144  .word 16708
1018: 2300  push.w 252        
1019: 00FC  .word 252
101A: 4E0E  sysCall 14        ; olol_setItemProperty(252, 16708 "Humanoid bone", 52, 5, 2, 2, 2, 0, 8, 0) [the id 14]
101B: 4C0A  addSP 10          
101C: 4400  pushb 0           
101D: 4408  pushb 8           
101E: 4404  pushb 4           
101F: 510F  eval 15           ; the operation 15
1020: 4400  pushb 0           
1021: 4402  pushb 2           
1022: 4402  pushb 2           
1023: 4402  pushb 2           
1024: 440F  pushb 15          
1025: 4418  pushb 24          
1026: 2300  push.w 16755      
1027: 4173  .word 16755
1028: 2300  push.w 253        
1029: 00FD  .word 253
102A: 4E0E  sysCall 14        ; olol_setItemProperty(253, 16755 "Gear", 24, 15, 2, 2, 2, 0, ?, 0) [the id 14]
102B: 4C0A  addSP 10          
102C: 4400  pushb 0           
102D: 4408  pushb 8           
102E: 4404  pushb 4           
102F: 510F  eval 15           ; the operation 15
1030: 4405  pushb 5           
1031: 4400  pushb 0           
1032: 4400  pushb 0           
1033: 441C  pushb 28          
1034: 4405  pushb 5           
1035: 4462  pushb 98          
1036: 2300  push.w 16811      
1037: 41AB  .word 16811
1038: 2300  push.w 254        
1039: 00FE  .word 254
103A: 4E0E  sysCall 14        ; olol_setItemProperty(254, 16811 "Dark Gauntlet", 98, 5, 28, 0, 0, 5, ?, 0) [the id 14]
103B: 4C0A  addSP 10          
103C: 4400  pushb 0           
103D: 4404  pushb 4           
103E: 4400  pushb 0           
103F: 4400  pushb 0           
1040: 4400  pushb 0           
1041: 2300  push.w 255        
1042: 00FF  .word 255
1043: 4405  pushb 5           
1044: 4460  pushb 96          
1045: 2300  push.w 16812      
1046: 41AC  .word 16812
1047: 2300  push.w 255        
1048: 00FF  .word 255
1049: 4E0E  sysCall 14        ; olol_setItemProperty(255, 16812 "Statuette", 96, 5, 255, 0, 0, 0, 4, 0) [the id 14]
104A: 4C0A  addSP 10          
104B: 4400  pushb 0           
104C: 4401  pushb 1           
104D: 4400  pushb 0           
104E: 2300  push.w 16758      
104F: 4176  .word 16758
1050: 2300  push.w 65280      
1051: FF00  .word 65280
1052: 510E  eval 14           ; the operation 14
1053: 4408  pushb 8           
1054: 510C  eval 12           ; the operation 12
1055: 2300  push.w 16758      
1056: 4176  .word 16758
1057: 2300  push.w 255        
1058: 00FF  .word 255
1059: 510E  eval 14           ; the operation 14
105A: 440C  pushb 12          
105B: 4400  pushb 0           
105C: 4443  pushb 67          
105D: 2300  push.w 16751      
105E: 416F  .word 16751
105F: 2300  push.w 256        
1060: 0100  .word 256
1061: 4E0E  sysCall 14        ; olol_setItemProperty(256, 16751 "Note", 67, 0, 12, ?, ?, 0, 1, 0) [the id 14]
1062: 4C0A  addSP 10          
1063: 4400  pushb 0           
1064: 4401  pushb 1           
1065: 4400  pushb 0           
1066: 2300  push.w 16500      
1067: 4074  .word 16500
1068: 2300  push.w 65280      
1069: FF00  .word 65280
106A: 510E  eval 14           ; the operation 14
106B: 4408  pushb 8           
106C: 510C  eval 12           ; the operation 12
106D: 2300  push.w 16500      
106E: 4074  .word 16500
106F: 2300  push.w 255        
1070: 00FF  .word 255
1071: 510E  eval 14           ; the operation 14
1072: 440C  pushb 12          
1073: 4400  pushb 0           
1074: 4443  pushb 67          
1075: 2300  push.w 16751      
1076: 416F  .word 16751
1077: 2300  push.w 257        
1078: 0101  .word 257
1079: 4E0E  sysCall 14        ; olol_setItemProperty(257, 16751 "Note", 67, 0, 12, ?, ?, 0, 1, 0) [the id 14]
107A: 4C0A  addSP 10          
107B: 4400  pushb 0           
107C: 4401  pushb 1           
107D: 4400  pushb 0           
107E: 2300  push.w 16510      
107F: 407E  .word 16510
1080: 2300  push.w 65280      
1081: FF00  .word 65280
1082: 510E  eval 14           ; the operation 14
1083: 4408  pushb 8           
1084: 510C  eval 12           ; the operation 12
1085: 2300  push.w 16510      
1086: 407E  .word 16510
1087: 2300  push.w 255        
1088: 00FF  .word 255
1089: 510E  eval 14           ; the operation 14
108A: 440C  pushb 12          
108B: 4400  pushb 0           
108C: 4443  pushb 67          
108D: 2300  push.w 16752      
108E: 4170  .word 16752
108F: 2300  push.w 258        
1090: 0102  .word 258
1091: 4E0E  sysCall 14        ; olol_setItemProperty(258, 16752 "Note", 67, 0, 12, ?, ?, 0, 1, 0) [the id 14]
1092: 4C0A  addSP 10          
1093: 4400  pushb 0           
1094: 4410  pushb 16          
1095: 4404  pushb 4           
1096: 510F  eval 15           ; the operation 15
1097: 4405  pushb 5           
1098: 4400  pushb 0           
1099: 4400  pushb 0           
109A: 4401  pushb 1           
109B: 4410  pushb 16          
109C: 4445  pushb 69          
109D: 2300  push.w 16825      
109E: 41B9  .word 16825
109F: 2300  push.w 259        
10A0: 0103  .word 259
10A1: 4E0E  sysCall 14        ; olol_setItemProperty(259, 16825 "Ceremonial Mask", 69, 16, 1, 0, 0, 5, ?, 0) [the id 14]
10A2: 4C0A  addSP 10          
10A3: 4400  pushb 0           
10A4: 4404  pushb 4           
10A5: 4400  pushb 0           
10A6: 4400  pushb 0           
10A7: 4400  pushb 0           
10A8: 2300  push.w 255        
10A9: 00FF  .word 255
10AA: 4400  pushb 0           
10AB: 4450  pushb 80          
10AC: 2300  push.w 16826      
10AD: 41BA  .word 16826
10AE: 2300  push.w 260        
10AF: 0104  .word 260
10B0: 4E0E  sysCall 14        ; olol_setItemProperty(260, 16826 "Crucible of Faith", 80, 0, 255, 0, 0, 0, 4, 0) [the id 14]
10B1: 4C0A  addSP 10          
10B2: 4400  pushb 0           
10B3: 4401  pushb 1           
10B4: 4400  pushb 0           
10B5: 2300  push.w 16835      
10B6: 41C3  .word 16835
10B7: 2300  push.w 65280      
10B8: FF00  .word 65280
10B9: 510E  eval 14           ; the operation 14
10BA: 4408  pushb 8           
10BB: 510C  eval 12           ; the operation 12
10BC: 2300  push.w 16835      
10BD: 41C3  .word 16835
10BE: 2300  push.w 255        
10BF: 00FF  .word 255
10C0: 510E  eval 14           ; the operation 14
10C1: 4413  pushb 19          
10C2: 4400  pushb 0           
10C3: 4443  pushb 67          
10C4: 2300  push.w 16751      
10C5: 416F  .word 16751
10C6: 2300  push.w 261        
10C7: 0105  .word 261
10C8: 4E0E  sysCall 14        ; olol_setItemProperty(261, 16751 "Note", 67, 0, 19, ?, ?, 0, 1, 0) [the id 14]
10C9: 4C0A  addSP 10          
10CA: 4401  pushb 1           
10CB: 4401  pushb 1           
10CC: 2300  push.w 512        
10CD: 0200  .word 512
10CE: 510F  eval 15           ; the operation 15
10CF: 4420  pushb 32          
10D0: 510F  eval 15           ; the operation 15
10D1: 4400  pushb 0           
10D2: 4400  pushb 0           
10D3: 4400  pushb 0           
10D4: 4412  pushb 18          
10D5: 4400  pushb 0           
10D6: 445C  pushb 92          
10D7: 2300  push.w 16788      
10D8: 4194  .word 16788
10D9: 2300  push.w 262        
10DA: 0106  .word 262
10DB: 4E0E  sysCall 14        ; olol_setItemProperty(262, 16788 "Bezel Cup", 92, 0, 18, 0, 0, 0, ?, 1) [the id 14]
10DC: 4C0A  addSP 10          
10DD: 4400  pushb 0           
10DE: 4401  pushb 1           
10DF: 4404  pushb 4           
10E0: 510F  eval 15           ; the operation 15
10E1: 4400  pushb 0           
10E2: 4400  pushb 0           
10E3: 4400  pushb 0           
10E4: 4415  pushb 21          
10E5: 4400  pushb 0           
10E6: 4447  pushb 71          
10E7: 2300  push.w 16841      
10E8: 41C9  .word 16841
10E9: 2300  push.w 263        
10EA: 0107  .word 263
10EB: 4E0E  sysCall 14        ; olol_setItemProperty(263, 16841 "Vaelan's Cube", 71, 0, 21, 0, 0, 0, ?, 0) [the id 14]
10EC: 4C0A  addSP 10          
10ED: 4400  pushb 0           
10EE: 4401  pushb 1           
10EF: 4404  pushb 4           
10F0: 510F  eval 15           ; the operation 15
10F1: 4400  pushb 0           
10F2: 4400  pushb 0           
10F3: 4400  pushb 0           
10F4: 4415  pushb 21          
10F5: 4400  pushb 0           
10F6: 4446  pushb 70          
10F7: 2300  push.w 16842      
10F8: 41CA  .word 16842
10F9: 2300  push.w 264        
10FA: 0108  .word 264
10FB: 4E0E  sysCall 14        ; olol_setItemProperty(264, 16842 "Vaelan's Cube", 70, 0, 21, 0, 0, 0, ?, 0) [the id 14]
10FC: 4C0A  addSP 10          
10FD: 4400  pushb 0           
10FE: 4401  pushb 1           
10FF: 4404  pushb 4           
1100: 510F  eval 15           ; the operation 15
1101: 4400  pushb 0           
1102: 4400  pushb 0           
1103: 4408  pushb 8           
1104: 441D  pushb 29          
1105: 4405  pushb 5           
1106: 4444  pushb 68          
1107: 2300  push.w 16844      
1108: 41CC  .word 16844
1109: 2300  push.w 266        
110A: 010A  .word 266
110B: 4E0E  sysCall 14        ; olol_setItemProperty(266, 16844 "Green Skull", 68, 5, 29, 8, 0, 0, ?, 0) [the id 14]
110C: 4C0A  addSP 10          
110D: 4432  pushb 50          
110E: 4401  pushb 1           
110F: 4400  pushb 0           
1110: 4400  pushb 0           
1111: 4409  pushb 9           
1112: 4418  pushb 24          
1113: 4400  pushb 0           
1114: 4448  pushb 72          
1115: 2300  push.w 16845      
1116: 41CD  .word 16845
1117: 2300  push.w 267        
1118: 010B  .word 267
1119: 4E0E  sysCall 14        ; olol_setItemProperty(267, 16845 "Swarm", 72, 0, 24, 9, 0, 0, 1, 50) [the id 14]
111A: 4C0A  addSP 10          
111B: 2300  push.w 200        
111C: 00C8  .word 200
111D: 4401  pushb 1           
111E: 4400  pushb 0           
111F: 4400  pushb 0           
1120: 4410  pushb 16          
1121: 4418  pushb 24          
1122: 4400  pushb 0           
1123: 444C  pushb 76          
1124: 2300  push.w 16847      
1125: 41CF  .word 16847
1126: 2300  push.w 269        
1127: 010D  .word 269
1128: 4E0E  sysCall 14        ; olol_setItemProperty(269, 16847 "Guardian", 76, 0, 24, 16, 0, 0, 1, 200) [the id 14]
1129: 4C0A  addSP 10          
112A: 4432  pushb 50          
112B: 4401  pushb 1           
112C: 4400  pushb 0           
112D: 4403  pushb 3           
112E: 4405  pushb 5           
112F: 4418  pushb 24          
1130: 4400  pushb 0           
1131: 2300  push.w 130        
1132: 0082  .word 130
1133: 2300  push.w 16961      
1134: 4241  .word 16961
1135: 2300  push.w 272        
1136: 0110  .word 272
1137: 4E0E  sysCall 14        ; olol_setItemProperty(272, 16961 "Ace of Oblivion", 130, 0, 24, 5, 3, 0, 1, 50) [the id 14]
1138: 4C0A  addSP 10          
1139: 4432  pushb 50          
113A: 4401  pushb 1           
113B: 4400  pushb 0           
113C: 4404  pushb 4           
113D: 4404  pushb 4           
113E: 4418  pushb 24          
113F: 4400  pushb 0           
1140: 2300  push.w 131        
1141: 0083  .word 131
1142: 2300  push.w 16962      
1143: 4242  .word 16962
1144: 2300  push.w 271        
1145: 010F  .word 271
1146: 4E0E  sysCall 14        ; olol_setItemProperty(271, 16962 "Ace of Dominion", 131, 0, 24, 4, 4, 0, 1, 50) [the id 14]
1147: 4C0A  addSP 10          
1148: 4432  pushb 50          
1149: 4401  pushb 1           
114A: 4400  pushb 0           
114B: 4400  pushb 0           
114C: 4400  pushb 0           
114D: 441E  pushb 30          
114E: 4400  pushb 0           
114F: 2300  push.w 132        
1150: 0084  .word 132
1151: 2300  push.w 16960      
1152: 4240  .word 16960
1153: 2300  push.w 270        
1154: 010E  .word 270
1155: 4E0E  sysCall 14        ; olol_setItemProperty(270, 16960 "Ace of Infinity", 132, 0, 30, 0, 0, 0, 1, 50) [the id 14]
1156: 4C0A  addSP 10          
1157: 4400  pushb 0           
1158: 4404  pushb 4           
1159: 4400  pushb 0           
115A: 4400  pushb 0           
115B: 4400  pushb 0           
115C: 2300  push.w 255        
115D: 00FF  .word 255
115E: 4400  pushb 0           
115F: 2300  push.w 134        
1160: 0086  .word 134
1161: 2300  push.w 16978      
1162: 4252  .word 16978
1163: 2300  push.w 273        
1164: 0111  .word 273
1165: 4E0E  sysCall 14        ; olol_setItemProperty(273, 16978 "Bloodstone", 134, 0, 255, 0, 0, 0, 4, 0) [the id 14]
1166: 4C0A  addSP 10          
1167: 4400  pushb 0           
1168: 4408  pushb 8           
1169: 4402  pushb 2           
116A: 510F  eval 15           ; the operation 15
116B: 4404  pushb 4           
116C: 510F  eval 15           ; the operation 15
116D: 4400  pushb 0           
116E: 4401  pushb 1           
116F: 4401  pushb 1           
1170: 4407  pushb 7           
1171: 510D  eval 13           ; the operation 13
1172: 510F  eval 15           ; the operation 15
1173: 4419  pushb 25          
1174: 4400  pushb 0           
1175: 4405  pushb 5           
1176: 441A  pushb 26          
1177: 2300  push.w 16981      
1178: 4255  .word 16981
1179: 2300  push.w 274        
117A: 0112  .word 274
117B: 4E0E  sysCall 14        ; olol_setItemProperty(274, 16981 "Emerald blade", 26, 5, 0, 25, ?, 0, ?, 0) [the id 14]
117C: 4C0A  addSP 10          
117D: 4400  pushb 0           
117E: 4401  pushb 1           
117F: 4400  pushb 0           
1180: 2300  push.w 16982      
1181: 4256  .word 16982
1182: 2300  push.w 65280      
1183: FF00  .word 65280
1184: 510E  eval 14           ; the operation 14
1185: 4408  pushb 8           
1186: 510C  eval 12           ; the operation 12
1187: 2300  push.w 16982      
1188: 4256  .word 16982
1189: 2300  push.w 255        
118A: 00FF  .word 255
118B: 510E  eval 14           ; the operation 14
118C: 440C  pushb 12          
118D: 4400  pushb 0           
118E: 4443  pushb 67          
118F: 2300  push.w 16751      
1190: 416F  .word 16751
1191: 2300  push.w 275        
1192: 0113  .word 275
1193: 4E0E  sysCall 14        ; olol_setItemProperty(275, 16751 "Note", 67, 0, 12, ?, ?, 0, 1, 0) [the id 14]
1194: 4C0A  addSP 10          
1195: 4400  pushb 0           
1196: 4401  pushb 1           
1197: 4404  pushb 4           
1198: 510F  eval 15           ; the operation 15
1199: 4400  pushb 0           
119A: 4400  pushb 0           
119B: 4400  pushb 0           
119C: 441F  pushb 31          
119D: 4400  pushb 0           
119E: 4449  pushb 73          
119F: 2300  push.w 17097      
11A0: 42C9  .word 17097
11A1: 2300  push.w 280        
11A2: 0118  .word 280
11A3: 4E0E  sysCall 14        ; olol_setItemProperty(280, 17097 "The Whole Truth", 73, 0, 31, 0, 0, 0, ?, 0) [the id 14]
11A4: 4C0A  addSP 10          
11A5: 4400  pushb 0           
11A6: 4401  pushb 1           
11A7: 4404  pushb 4           
11A8: 510F  eval 15           ; the operation 15
11A9: 4400  pushb 0           
11AA: 4400  pushb 0           
11AB: 4400  pushb 0           
11AC: 2300  push.w 255        
11AD: 00FF  .word 255
11AE: 2300  push.w 1536       
11AF: 0600  .word 1536
11B0: 4439  pushb 57          
11B1: 2300  push.w 16991      
11B2: 425F  .word 16991
11B3: 2300  push.w 281        
11B4: 0119  .word 281
11B5: 4E0E  sysCall 14        ; olol_setItemProperty(281, 16991 "Shard of truth", 57, 1536, 255, 0, 0, 0, ?, 0) [the id 14]
11B6: 4C0A  addSP 10          
11B7: 440A  pushb 10          
11B8: 4410  pushb 16          
11B9: 4405  pushb 5           
11BA: 4400  pushb 0           
11BB: 4400  pushb 0           
11BC: 4401  pushb 1           
11BD: 2300  push.w 128        
11BE: 0080  .word 128
11BF: 2300  push.w 136        
11C0: 0088  .word 136
11C1: 2300  push.w 16992      
11C2: 4260  .word 16992
11C3: 2300  push.w 277        
11C4: 0115  .word 277
11C5: 4E0E  sysCall 14        ; olol_setItemProperty(277, 16992 "Bracers", 136, 128, 1, 0, 0, 5, 16, 10) [the id 14]
11C6: 4C0A  addSP 10          
11C7: 4414  pushb 20          
11C8: 4410  pushb 16          
11C9: 440A  pushb 10          
11CA: 4400  pushb 0           
11CB: 4400  pushb 0           
11CC: 4401  pushb 1           
11CD: 2300  push.w 128        
11CE: 0080  .word 128
11CF: 2300  push.w 136        
11D0: 0088  .word 136
11D1: 2300  push.w 16993      
11D2: 4261  .word 16993
11D3: 2300  push.w 278        
11D4: 0116  .word 278
11D5: 4E0E  sysCall 14        ; olol_setItemProperty(278, 16993 "Steel Bracers", 136, 128, 1, 0, 0, 10, 16, 20) [the id 14]
11D6: 4C0A  addSP 10          
11D7: 441E  pushb 30          
11D8: 4410  pushb 16          
11D9: 440F  pushb 15          
11DA: 4400  pushb 0           
11DB: 4400  pushb 0           
11DC: 4401  pushb 1           
11DD: 2300  push.w 128        
11DE: 0080  .word 128
11DF: 2300  push.w 137        
11E0: 0089  .word 137
11E1: 2300  push.w 16994      
11E2: 4262  .word 16994
11E3: 2300  push.w 279        
11E4: 0117  .word 279
11E5: 4E0E  sysCall 14        ; olol_setItemProperty(279, 16994 "Bracers of Defense", 137, 128, 1, 0, 0, 15, 16, 30) [the id 14]
11E6: 4C0A  addSP 10          
11E7: 4400  pushb 0           
11E8: 4401  pushb 1           
11E9: 4400  pushb 0           
11EA: 2300  push.w 16986      
11EB: 425A  .word 16986
11EC: 2300  push.w 65280      
11ED: FF00  .word 65280
11EE: 510E  eval 14           ; the operation 14
11EF: 4408  pushb 8           
11F0: 510C  eval 12           ; the operation 12
11F1: 2300  push.w 16986      
11F2: 425A  .word 16986
11F3: 2300  push.w 255        
11F4: 00FF  .word 255
11F5: 510E  eval 14           ; the operation 14
11F6: 440C  pushb 12          
11F7: 4400  pushb 0           
11F8: 4443  pushb 67          
11F9: 2300  push.w 16985      
11FA: 4259  .word 16985
11FB: 2300  push.w 282        
11FC: 011A  .word 282
11FD: 4E0E  sysCall 14        ; olol_setItemProperty(282, 16985 "Note", 67, 0, 12, ?, ?, 0, 1, 0) [the id 14]
11FE: 4C0A  addSP 10          
11FF: 4400  pushb 0           
1200: 4401  pushb 1           
1201: 4400  pushb 0           
1202: 4400  pushb 0           
1203: 4400  pushb 0           
1204: 440C  pushb 12          
1205: 4400  pushb 0           
1206: 4443  pushb 67          
1207: 2300  push.w 16985      
1208: 4259  .word 16985
1209: 2300  push.w 283        
120A: 011B  .word 283
120B: 4E0E  sysCall 14        ; olol_setItemProperty(283, 16985 "Note", 67, 0, 12, 0, 0, 0, 1, 0) [the id 14]
120C: 4C0A  addSP 10          
120D: 4400  pushb 0           
120E: 4401  pushb 1           
120F: 4400  pushb 0           
1210: 4400  pushb 0           
1211: 4400  pushb 0           
1212: 440C  pushb 12          
1213: 4400  pushb 0           
1214: 4443  pushb 67          
1215: 2300  push.w 16985      
1216: 4259  .word 16985
1217: 2300  push.w 284        
1218: 011C  .word 284
1219: 4E0E  sysCall 14        ; olol_setItemProperty(284, 16985 "Note", 67, 0, 12, 0, 0, 0, 1, 0) [the id 14]
121A: 4C0A  addSP 10          
121B: 4400  pushb 0           
121C: 4401  pushb 1           
121D: 4400  pushb 0           
121E: 2300  push.w 16986      
121F: 425A  .word 16986
1220: 2300  push.w 65280      
1221: FF00  .word 65280
1222: 510E  eval 14           ; the operation 14
1223: 4408  pushb 8           
1224: 510C  eval 12           ; the operation 12
1225: 2300  push.w 16986      
1226: 425A  .word 16986
1227: 2300  push.w 255        
1228: 00FF  .word 255
1229: 510E  eval 14           ; the operation 14
122A: 440C  pushb 12          
122B: 4400  pushb 0           
122C: 4443  pushb 67          
122D: 2300  push.w 16985      
122E: 4259  .word 16985
122F: 2300  push.w 276        
1230: 0114  .word 276
1231: 4E0E  sysCall 14        ; olol_setItemProperty(276, 16985 "Note", 67, 0, 12, ?, ?, 0, 1, 0) [the id 14]
1232: 4C0A  addSP 10          
1233: 441E  pushb 30          
1234: 4410  pushb 16          
1235: 440F  pushb 15          
1236: 4400  pushb 0           
1237: 4400  pushb 0           
1238: 4401  pushb 1           
1239: 2300  push.w 128        
123A: 0080  .word 128
123B: 2300  push.w 137        
123C: 0089  .word 137
123D: 2300  push.w 16994      
123E: 4262  .word 16994
123F: 2300  push.w 265        
1240: 0109  .word 265
1241: 4E0E  sysCall 14        ; olol_setItemProperty(265, 16994 "Bracers of Defense", 137, 128, 1, 0, 0, 15, 16, 30) [the id 14]
1242: 4C0A  addSP 10          
1243: 4400  pushb 0           
1244: 4401  pushb 1           
1245: 4400  pushb 0           
1246: 2300  push.w 17102      
1247: 42CE  .word 17102
1248: 2300  push.w 65280      
1249: FF00  .word 65280
124A: 510E  eval 14           ; the operation 14
124B: 4408  pushb 8           
124C: 510C  eval 12           ; the operation 12
124D: 2300  push.w 17102      
124E: 42CE  .word 17102
124F: 2300  push.w 255        
1250: 00FF  .word 255
1251: 510E  eval 14           ; the operation 14
1252: 440C  pushb 12          
1253: 4400  pushb 0           
1254: 4443  pushb 67          
1255: 2300  push.w 16985      
1256: 4259  .word 16985
1257: 2300  push.w 268        
1258: 010C  .word 268
1259: 4E0E  sysCall 14        ; olol_setItemProperty(268, 16985 "Note", 67, 0, 12, ?, ?, 0, 1, 0) [the id 14]
125A: 4C0A  addSP 10          
125B: 4C01  addSP 1           
125C: 4801  popRetOrPos 1     
