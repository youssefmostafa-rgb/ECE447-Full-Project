# Independent integer operations can pass the long FP chain.
.reg f0 0x40000000
.reg f1 0x3f800000
FMUL f2 f0 f0
FADD f3 f2 f1
FMUL f4 f3 f1
FADD f5 f4 f0
ADDI r1 r0 1
ADDI r2 r0 2
ADDI r3 r0 3
ADDI r4 r0 4
ADDI r5 r0 5
ADDI r6 r0 6
ADD r7 r1 r2
ADD r8 r3 r4
ADD r9 r5 r6
ADD r10 r7 r8
ADD r11 r10 r9
ADD r12 r10 r11
HALT
