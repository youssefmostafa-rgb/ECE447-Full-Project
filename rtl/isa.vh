localparam [5:0] NOP=0, ADD=1, SUB=2, AND_OP=3, OR_OP=4, SLL=5, SRL=6,
 ADDI=7, MUL=8, FADD=9, FMUL=10, LOAD=11, STORE=12, BEQ=13, BGEZ=14,
 JMP=15, HALT=16, BLE=17, BLT=18, MULI=19, MOV=20, NONE=63;
`include "fp.vh"
function [31:0] alu;
 input [5:0] op;
 input [31:0] x,y;
 input [7:0] imm;
 reg [31:0] k;
 begin
   k={{24{imm[7]}},imm};
   case(op)
    ADD: alu=x+y;
    SUB: alu=x-y;
    AND_OP: alu=x&y;
    OR_OP: alu=x|y;
    SLL: alu=x<<y[4:0];
    SRL: alu=x>>y[4:0];
    ADDI: alu=x+k;
    MUL: alu=x*y;
    MULI: alu=x*k;
    MOV: alu=x;
    FADD,FMUL: alu=fp_calc(x,y,op==FMUL);
    STORE: alu=y;
    default: alu=0;
   endcase
 end
endfunction
function taken;
 input [5:0] op;
 input [31:0] x,y;
 begin
   case(op)
     BEQ: taken=x==y;
     BGEZ: taken=!x[31];
     BLE: taken=$signed(x)<=$signed(y);
     BLT: taken=$signed(x)<$signed(y);
     JMP: taken=1;
     default: taken=0;
   endcase
 end
endfunction
function [3:0] latency;
 input [5:0] op;
 begin
   case(op)
     FMUL: latency=SHORT_FP ? 1 : 5;
     FADD,MUL: latency=SHORT_FP ? 1 : 3;
     LOAD: latency=2;
     default: latency=1;
   endcase
 end
endfunction
// Unit indices 0..3 integer, 4 floating point, 5 memory.
function [2:0] unit_type;
 input [5:0] op;
 begin
   case(op)
     FADD,FMUL: unit_type=4;
     LOAD,STORE: unit_type=5;
     default: unit_type=0;
   endcase
 end
endfunction
