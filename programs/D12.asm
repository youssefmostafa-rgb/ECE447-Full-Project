.reg r1 12
.reg r3 1
loop: MUL r3 r3 r3
ADDI r2 r2 1
ADD r4 r2 r3
ADDI r1 r1 -1
BLT r0 r1 loop
STORE r4 r0 0
HALT
