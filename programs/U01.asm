.reg r1 -35
.reg r2 5
SUB r3 r1 r2
AND r4 r1 r2
OR r5 r1 r2
SLL r6 r1 r2
SRL r7 r1 r2
NOP
BGEZ r1 bad
BGEZ r2 end
bad: ADDI r8 r0 15
end: ADDI r0 r0 9
HALT
