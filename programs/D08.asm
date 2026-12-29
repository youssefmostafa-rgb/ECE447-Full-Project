.reg r1 77
BEQ r1 r1 target
STORE r1 r0 0
HALT
target: ADDI r2 r1 1
HALT
