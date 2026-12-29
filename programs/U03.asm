# FP signs, saturation, underflow, cancellation, truncation.
.reg f0 0x3f800000
.reg f1 0xbf800000
.reg f2 0x3f800001
.reg f3 0x7f7fffff
.reg f4 0x00800000
.reg f5 0x3f000000
.reg f6 0x33800000
FADD f7 f0 f1
FADD f8 f1 f2
FADD f9 f0 f6
FADD f10 f3 f3
FMUL f11 f2 f2
FMUL f12 f4 f5
FMUL f13 f1 f2
FMUL f14 f3 f2
FADD f15 f1 f6
HALT
