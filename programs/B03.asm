# Lecture 4 slide 21. One inner pass, including equal neighbors.
.reg r4 7
.mem 0 3 1 3 -2 6 7 0 5 0x5afef00d
L2: MOV r3 r7
LOAD r8 r3 0
ADDI r3 r3 4
LOAD r9 r3 0
BLE r8 r9 L3
MOV r3 r7
STORE r9 r3 0
ADDI r3 r3 4
STORE r8 r3 0
ADDI r5 r5 1
L3: ADDI r6 r6 1
ADDI r7 r7 4
BLT r6 r4 L2
HALT
