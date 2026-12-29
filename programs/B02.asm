# Sheet Q2. R0 is writable.
.reg r0 4
.reg r1 3
.reg r2 5
.reg r3 6
.reg r10 2
ADDI r5 r1 3
ADDI r7 r5 1
ADD r8 r0 r7
MULI r7 r3 2
ADDI r11 r1 7
ADD r12 r11 r10
ADD r6 r12 r7
ADDI r0 r2 66
HALT
