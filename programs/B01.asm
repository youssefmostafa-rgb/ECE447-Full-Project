# Sheet Q1. Integer and floating operations use the same 32-bit words.
.reg r1 7
.reg r4 13
.reg r7 0x3f800000
.reg r9 6
.reg r11 0x3fc00000
.reg r14 0x40000000
ADD r4 r4 r7
FADD r5 r14 r11
MULI r2 r4 2
ADDI r0 r2 -3
FADD r10 r5 r7
ADDI r3 r4 -5
ADD r15 r3 r1
FMUL r12 r10 r5
ADD r16 r15 r9
ADD r6 r16 r9
ADDI r8 r14 8
ADDI r20 r8 -1
HALT
