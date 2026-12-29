.reg r1 3
BEQ r1 r0 unexpected
ADDI r2 r1 4
J done
unexpected: ADDI r2 r0 -9
done: MOV r3 r2
HALT
