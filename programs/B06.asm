# 64 signed words, s = 7. Guard words at indices 0 and 65.
.mem 0 0x11552266 -50 -13 24 -40 -3 34 -30 7 44 -20 17 -47 -10 27 -37 0 37 -27 10 47 -17 20 -44 -7 30 -34 3 40 -24 13 50 -14 23 -41 -4 33 -31 6 43 -21 16 -48 -11 26 -38 -1 36 -28 9 46 -18 19 -45 -8 29 -35 2 39 -25 12 49 -15 22 -42 0x22115533
.reg r1 4
.reg r2 7
.reg r3 260
loop: LOAD r4 r1 0
LOAD r5 r1 4
LOAD r6 r1 8
LOAD r7 r1 12
ADD r4 r4 r2
ADD r5 r5 r2
ADD r6 r6 r2
ADD r7 r7 r2
STORE r4 r1 0
STORE r5 r1 4
STORE r6 r1 8
STORE r7 r1 12
ADDI r1 r1 16
BLT r1 r3 loop
HALT
