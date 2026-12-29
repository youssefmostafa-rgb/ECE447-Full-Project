`timescale 1ns/1ps
// ECE447  |  M1 scalar forwarding test
// ADDI r1,r0,7   ADD r2,r1,r1
// STORE r2,0(r0) HALT
module test;
 reg clk=0,reset=1,load=0;
 reg [9:0] addr;
 reg [31:0] word;
 wire [31:0] value;
 wire [3:0] mask;
 wire [127:0] pcs;
 wire halt,fault;
 integer cycles=0,commits=0;
 scalar dut(clk,reset,load,addr,word,9'd0,
            value,mask,pcs,halt,fault);
 wire [3:0] issue=dut.issued[0];
 wire [3:0] retire=dut.retired[0];
 wire bypass=dut.raw_seen;
 always #5 clk=~clk;
 initial begin
   $dumpfile("dump.vcd");
   $dumpvars(0,clk,issue,retire,bypass,halt);
   @(negedge clk);
   reset=0; load=1;
   addr=0; word=32'h1c103f07; @(negedge clk);
   addr=1; word=32'h04204100; @(negedge clk);
   addr=2; word=32'h33f00200; @(negedge clk);
   addr=3; word=32'h43ffff00; @(negedge clk);

   load=0;
   $display("ECE447 | D02 | scalar core");
   $display("cycle  issue  retire  bypass");
   while(!halt && cycles<15) begin
     @(negedge clk);
     cycles=cycles+1;
     commits=commits+mask[0];
     $display(" %2d     %d      %d       %b",
              cycles,issue,retire,bypass);
   end
   if(value!==14 || cycles!=8 || commits!=4 ||
      fault!==0 || halt!==1) $fatal(1,"FAIL");
   $display("PASS   8 cycles, 4 commits");
   $display("R1 = %0d   R2 = %0d   M[0] = %0d",
            dut.rf[1],dut.rf[2],value);
   $finish;
 end
endmodule
`timescale 1ns/1ps
module scalar #(parameter SHORT_FP=0) (
input wire clk, reset, init_en,
input wire [9:0] init_index, input wire [31:0] init_data,
input wire [8:0] debug_index, output wire [31:0] debug_data,
output wire [3:0] commit_mask, output wire [127:0] commit_pcs,
output reg halted, output reg fault

);
localparam [5:0] NOP=0, ADD=1, SUB=2, AND_OP=3, OR_OP=4, SLL=5, SRL=6,
 ADDI=7, MUL=8, FADD=9, FMUL=10, LOAD=11, STORE=12, BEQ=13, BGEZ=14,
 JMP=15, HALT=16, BLE=17, BLT=18, MULI=19, MOV=20, NONE=63;
function [31:0] fp_calc;
 input [31:0] x,y;
 input multiply;
 reg [31:0] big,small_op;
 reg [47:0] product;
 reg [55:0] large_m,small_m,magnitude;
 reg sign;
 integer expn,delta,n;
 begin
   big=(x[30:0]>=y[30:0]) ? x : y;
   small_op=(x[30:0]>=y[30:0]) ? y : x;
   expn={24'd0,big[30:23]}; sign=big[31];
   magnitude=0;
   if (multiply) begin
     sign=x[31]^y[31];
     product={1'b1,x[22:0]}*{1'b1,y[22:0]};
     expn={24'd0,x[30:23]}; expn=expn+{24'd0,y[30:23]}-127;
     if (product[47]) begin
       magnitude={2'b0,product,6'b0}; expn=expn+1;
     end else magnitude={1'b0,product,7'b0};
     if (x[30:23]==0 || y[30:23]==0) magnitude=0;
   end else if (expn!=0) begin
     large_m={3'b001,big[22:0],30'b0};
     delta=expn-{24'd0,small_op[30:23]};
     small_m={3'b001,small_op[22:0],30'b0};
     if (small_op[30:23]==0) small_m=0;
     else if (delta>30) small_m=1;
     else small_m=small_m>>delta;
     magnitude=(big[31]==small_op[31]) ? large_m+small_m : large_m-small_m;
     if (magnitude[54]) begin magnitude=magnitude>>1; expn=expn+1; end
     for (n=0;n<24;n=n+1)
       if (!magnitude[53]) begin magnitude=magnitude<<1; expn=expn-1; end
   end
   if (magnitude==0 || expn<=0) fp_calc=0;
   else if (expn>=255) fp_calc={sign,8'hfe,23'h7fffff};
   else fp_calc={sign,expn[7:0],magnitude[52:30]};
 end
endfunction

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

reg [31:0] imem [0:511];
reg [31:0] dmem [0:255];
reg [31:0] rf [0:47];
reg [31:0] issued[0:3], completed[0:3], retired[0:3];
reg [31:0] issue_pc[0:3], retire_pc[0:3], retire_value[0:3], retire_addr[0:3];
reg [5:0] retire_dest[0:3];
reg [6:0] tag_a[0:3],tag_b[0:3],tag_d[0:3];
reg [2:0] issue_unit[0:3];
reg [5:0] busy;
reg raw_seen,war_seen,waw_seen,stall_data,stall_resource,redirect;
reg [31:0] fetch_pc;
integer port;
task clear_events;
 begin
   for(port=0;port<4;port=port+1) begin
     issued[port]=0; completed[port]=0; retired[port]=0;
     issue_pc[port]=0; issue_unit[port]=0;
     tag_a[port]=127; tag_b[port]=127; tag_d[port]=127;
     retire_pc[port]=0; retire_value[port]=0; retire_dest[port]=63; retire_addr[port]=0;
   end
   busy=0; raw_seen=0; war_seen=0; waw_seen=0;
   stall_data=0; stall_resource=0; redirect=0;
 end
endtask
task initialize_word;
 begin
   if(init_index<512) imem[init_index[8:0]]=init_data;
   else if(init_index<768) dmem[init_index[7:0]]=init_data;
   else if(init_index<816) rf[init_index[5:0]]=init_data;
 end
endtask
assign debug_data=(debug_index<256) ? dmem[debug_index[7:0]] :
                  (debug_index<304) ? rf[debug_index[5:0]] : 0;
assign commit_mask={retired[3]!=0,retired[2]!=0,retired[1]!=0,retired[0]!=0};
assign commit_pcs={retire_pc[3],retire_pc[2],retire_pc[1],retire_pc[0]};

reg fd_v,de_v,em_v,mw_v,stop_fetch;
reg [31:0] fd_ir,de_ir,em_ir,mw_ir;
reg [31:0] fd_pc,de_pc,em_pc,mw_pc,fd_id,de_id,em_id,mw_id,next_id;
reg [31:0] em_val,mw_val,em_addr,mw_addr,x,y;
reg [3:0] remaining;
reg load_hold;
integer n;
always @(posedge clk) begin
 clear_events;
 if(reset) begin
   halted=0; fault=0; stop_fetch=0; fetch_pc=0; next_id=1;
   fd_v=0; de_v=0; em_v=0; mw_v=0; remaining=0;
   for(n=0;n<48;n=n+1) rf[n]=0;
 end else if(init_en) initialize_word;
 else if(!halted && !fault) begin
   if(mw_v) begin
     retired[0]=mw_id; retire_pc[0]=mw_pc; retire_dest[0]=mw_ir[25:20];
     retire_value[0]=mw_val; retire_addr[0]=mw_addr;
     if(mw_ir[25:20]!=NONE) rf[mw_ir[25:20]]=mw_val;
     if(mw_ir[31:26]==HALT) halted=1;
   end
   mw_v=em_v; mw_pc=em_pc; mw_ir=em_ir; mw_id=em_id;
   mw_val=em_val; mw_addr=em_addr;
   if(em_v) begin
     completed[0]=em_id;
     if(em_ir[31:26]==LOAD || em_ir[31:26]==STORE) begin
       busy[5]=1;
       if(em_addr[1:0]!=0 || em_addr>=1024) fault=1;
       else if(em_ir[31:26]==LOAD) mw_val=dmem[em_addr[9:2]];
       else dmem[em_addr[9:2]]=em_val;
     end
   end
   em_v=0; load_hold=0;
   if(de_v) begin
     x=de_ir[19:14]==NONE ? 0 : rf[de_ir[19:14]];
     y=de_ir[13:8]==NONE ? 0 : rf[de_ir[13:8]];
     if(mw_v && mw_ir[25:20]!=NONE) begin
       if(mw_ir[25:20]==de_ir[19:14]) begin x=mw_val; raw_seen=1; end
       if(mw_ir[25:20]==de_ir[13:8]) begin y=mw_val; raw_seen=1; end
     end
     if(remaining==0) begin
       issued[0]=de_id; issue_pc[0]=de_pc; issue_unit[0]=unit_type(de_ir[31:26]);
       remaining=latency(de_ir[31:26]);
       if(de_ir[31:26]==LOAD) remaining=1;
     end
     if(unit_type(de_ir[31:26])!=5) busy[unit_type(de_ir[31:26])]=1;
     remaining=remaining-1;
     if(remaining==0) begin
       em_v=1; em_ir=de_ir; em_pc=de_pc; em_id=de_id;
       em_val=alu(de_ir[31:26],x,y,de_ir[7:0]); em_addr=0;
       if(de_ir[31:26]==LOAD || de_ir[31:26]==STORE)
          em_addr=x+{{24{de_ir[7]}},de_ir[7:0]};
       if(de_ir[31:26]==LOAD && fd_v &&
          (de_ir[25:20]==fd_ir[19:14] || de_ir[25:20]==fd_ir[13:8])) begin
         load_hold=1; stall_data=1; raw_seen=1;
       end
       if(taken(de_ir[31:26],x,y)) begin
         fetch_pc=de_pc+1+{{24{de_ir[7]}},de_ir[7:0]};
         fd_v=0; stop_fetch=0; redirect=1;
       end
       if(de_ir[31:26]>MOV) fault=1;
       de_v=0;
     end else stall_resource=1;
   end
   if(!de_v && !load_hold && !redirect && !halted) begin
     de_v=fd_v; de_ir=fd_ir; de_pc=fd_pc; de_id=fd_id;
     fd_v=0;
     if(!stop_fetch) begin
       if(fetch_pc>=512) fault=1;
       else begin
         fd_v=1; fd_ir=imem[fetch_pc[8:0]]; fd_pc=fetch_pc; fd_id=next_id;
         next_id=next_id+1; fetch_pc=fetch_pc+1;
         if(fd_ir[31:26]==HALT) stop_fetch=1;
       end
     end
   end
 end
end
endmodule

`timescale 1ns/1ps
