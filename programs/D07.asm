.reg f0 0xc0200000
.reg f1 0x3fc00000
FADD f2 f0 f1
FMUL f3 f0 f1
FADD f4 f3 f2
FADD f5 f2 f2
FMUL f6 f4 f5
HALT
