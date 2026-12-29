`timescale 1ns/1ps
// ECE447  |  B03  |  Bubble-sort inner pass
// Compare scalar and policies A, B and C on identical inputs.
// Expected state comes from the sequential ISA interpreter.
module test;
  reg clk=0,reset=1,init_en=0;
  reg [9:0] index;
  reg [8:0] debug_index;
  reg [31:0] data;
  reg [31:0] image[0:815],expected[0:303];
  reg [31:0] expected_pc[0:76];
  integer i,k,cycle;
  // Preload quickly, then use a 10 ns clock for the measured cycles.
  always begin
    if(reset || init_en) #0.01; else #5;
    clk=~clk;
  end
  wire [31:0] stateS;
  wire [3:0] validS;
  wire [127:0] pcS;
  wire haltS,faultS;
  integer countS,cyclesS;
  scalar #(.SHORT_FP(0)) cpuS (
      clk,reset,init_en,index,data,debug_index,stateS,
      validS,pcS,haltS,faultS);
  wire [31:0] stateA;
  wire [3:0] validA;
  wire [127:0] pcA;
  wire haltA,faultA;
  integer countA,cyclesA;
  superscalar #(.SHORT_FP(0),.POLICY(1)) cpuA (
      clk,reset,init_en,index,data,debug_index,stateA,
      validA,pcA,haltA,faultA);
  wire [31:0] stateB;
  wire [3:0] validB;
  wire [127:0] pcB;
  wire haltB,faultB;
  integer countB,cyclesB;
  superscalar #(.SHORT_FP(0),.POLICY(2)) cpuB (
      clk,reset,init_en,index,data,debug_index,stateB,
      validB,pcB,haltB,faultB);
  wire [31:0] stateC;
  wire [3:0] validC;
  wire [127:0] pcC;
  wire haltC,faultC;
  integer countC,cyclesC;
  superscalar #(.SHORT_FP(0),.POLICY(3)) cpuC (
      clk,reset,init_en,index,data,debug_index,stateC,
      validC,pcC,haltC,faultC);

  // Keep complete dynamic IDs for loops.
  wire [31:0] issue0=cpuC.issued[0], issue1=cpuC.issued[1];
  wire [31:0] done0=cpuC.completed[0], done1=cpuC.completed[1];
  wire [31:0] retire0=cpuC.retired[0], retire1=cpuC.retired[1];
  wire [6:0] tag0=cpuC.tag_d[0], tag1=cpuC.tag_d[1];
  wire flush=cpuC.redirect;
  initial begin
    $display("ECE447   |   B03   |   Bubble-sort inner pass");
    for(i=0;i<816;i=i+1) image[i]=(i<512)?32'h43ffff00:0;
    for(i=0;i<304;i=i+1) expected[i]=0;
    image[0]=32'h5031ff00;
    image[1]=32'h2c80ff00;
    image[2]=32'h1c30ff04;
    image[3]=32'h2c90ff00;
    image[4]=32'h47f20905;
    image[5]=32'h5031ff00;
    image[6]=32'h33f0c900;
    image[7]=32'h1c30ff04;
    image[8]=32'h33f0c800;
    image[9]=32'h1c517f01;
    image[10]=32'h1c61bf01;
    image[11]=32'h1c71ff04;
    image[12]=32'h4bf184f3;
    image[13]=32'h43ffff00;
    image[512]=32'h00000003;
    image[513]=32'h00000001;
    image[514]=32'h00000003;
    image[515]=32'hfffffffe;
    image[516]=32'h00000006;
    image[517]=32'h00000007;
    image[519]=32'h00000005;
    image[520]=32'h5afef00d;
    image[772]=32'h00000007;
    expected[0]=32'h00000001;
    expected[1]=32'h00000003;
    expected[2]=32'hfffffffe;
    expected[3]=32'h00000003;
    expected[4]=32'h00000006;
    expected[6]=32'h00000005;
    expected[7]=32'h00000007;
    expected[8]=32'h5afef00d;
    expected[259]=32'h0000001c;
    expected[260]=32'h00000007;
    expected[261]=32'h00000004;
    expected[262]=32'h00000007;
    expected[263]=32'h0000001c;
    expected[264]=32'h00000007;
    expected[265]=32'h00000005;
    expected_pc[0]=0;
    expected_pc[1]=1;
    expected_pc[2]=2;
    expected_pc[3]=3;
    expected_pc[4]=4;
    expected_pc[5]=5;
    expected_pc[6]=6;
    expected_pc[7]=7;
    expected_pc[8]=8;
    expected_pc[9]=9;
    expected_pc[10]=10;
    expected_pc[11]=11;
    expected_pc[12]=12;
    expected_pc[13]=0;
    expected_pc[14]=1;
    expected_pc[15]=2;
    expected_pc[16]=3;
    expected_pc[17]=4;
    expected_pc[18]=10;
    expected_pc[19]=11;
    expected_pc[20]=12;
    expected_pc[21]=0;
    expected_pc[22]=1;
    expected_pc[23]=2;
    expected_pc[24]=3;
    expected_pc[25]=4;
    expected_pc[26]=5;
    expected_pc[27]=6;
    expected_pc[28]=7;
    expected_pc[29]=8;
    expected_pc[30]=9;
    expected_pc[31]=10;
    expected_pc[32]=11;
    expected_pc[33]=12;
    expected_pc[34]=0;
    expected_pc[35]=1;
    expected_pc[36]=2;
    expected_pc[37]=3;
    expected_pc[38]=4;
    expected_pc[39]=10;
    expected_pc[40]=11;
    expected_pc[41]=12;
    expected_pc[42]=0;
    expected_pc[43]=1;
    expected_pc[44]=2;
    expected_pc[45]=3;
    expected_pc[46]=4;
    expected_pc[47]=10;
    expected_pc[48]=11;
    expected_pc[49]=12;
    expected_pc[50]=0;
    expected_pc[51]=1;
    expected_pc[52]=2;
    expected_pc[53]=3;
    expected_pc[54]=4;
    expected_pc[55]=5;
    expected_pc[56]=6;
    expected_pc[57]=7;
    expected_pc[58]=8;
    expected_pc[59]=9;
    expected_pc[60]=10;
    expected_pc[61]=11;
    expected_pc[62]=12;
    expected_pc[63]=0;
    expected_pc[64]=1;
    expected_pc[65]=2;
    expected_pc[66]=3;
    expected_pc[67]=4;
    expected_pc[68]=5;
    expected_pc[69]=6;
    expected_pc[70]=7;
    expected_pc[71]=8;
    expected_pc[72]=9;
    expected_pc[73]=10;
    expected_pc[74]=11;
    expected_pc[75]=12;
    expected_pc[76]=13;
    countS=0; cyclesS=0;
    countA=0; cyclesA=0;
    countB=0; cyclesB=0;
    countC=0; cyclesC=0;

    repeat(2) @(negedge clk);
    reset=0; init_en=1;
    for(i=0;i<816;i=i+1) begin
      index=i; data=image[i]; @(negedge clk);
    end
    init_en=0; cycle=0;
    $dumpfile("dump.vcd");
    $dumpvars(0,clk,issue0,issue1,done0,done1,retire0,retire1,tag0,tag1,flush);
    $display("Policy C   |  final eight cycles, instruction IDs  (0 = idle)");
    $display("Cycle      Issue     Complete    Commit    Flush");
    while (!(haltS && haltA && haltB && haltC)) begin
      @(negedge clk); cycle=cycle+1;
      if(cycle>2000 || faultS || faultA || faultB || faultC) $fatal(1,"Fault or timeout");
      if(!cyclesC && cycle>97)
        $display(" %3d       %2d %2d       %2d %2d      %2d %2d       %b",
                 cycle,issue0,issue1,done0,done1,retire0,retire1,flush);
      if(haltS && !cyclesS) cyclesS=cycle;
      for(k=0;k<4;k=k+1) if(validS[k]) begin
        if(pcS[k*32+:32]!==expected_pc[countS]) $fatal(1,"S retirement mismatch");
        countS=countS+1;
      end
      if(haltA && !cyclesA) cyclesA=cycle;
      for(k=0;k<4;k=k+1) if(validA[k]) begin
        if(pcA[k*32+:32]!==expected_pc[countA]) $fatal(1,"A retirement mismatch");
        countA=countA+1;
      end
      if(haltB && !cyclesB) cyclesB=cycle;
      for(k=0;k<4;k=k+1) if(validB[k]) begin
        if(pcB[k*32+:32]!==expected_pc[countB]) $fatal(1,"B retirement mismatch");
        countB=countB+1;
      end
      if(haltC && !cyclesC) cyclesC=cycle;
      for(k=0;k<4;k=k+1) if(validC[k]) begin
        if(pcC[k*32+:32]!==expected_pc[countC]) $fatal(1,"C retirement mismatch");
        countC=countC+1;
      end

    end
    for(i=0;i<304;i=i+1) begin
      debug_index=i; #0.01;
      if(stateS!==expected[i] || stateA!==expected[i] ||
         stateB!==expected[i] || stateC!==expected[i])
        $fatal(1,"State mismatch at word %0d",i);
    end
    $display(" ");
    if(cyclesS!=106 || countS!=77) $fatal(1,"S count mismatch");
    $display("Scalar    PASS   %2d cycles   %2d commits",cyclesS,countS);
    if(cyclesA!=109 || countA!=77) $fatal(1,"A count mismatch");
    $display("Mode A    PASS   %2d cycles   %2d commits",cyclesA,countA);
    if(cyclesB!=109 || countB!=77) $fatal(1,"B count mismatch");
    $display("Mode B    PASS   %2d cycles   %2d commits",cyclesB,countB);
    if(cyclesC!=105 || countC!=77) $fatal(1,"C count mismatch");
    $display("Mode C    PASS   %2d cycles   %2d commits",cyclesC,countC);
    $display("B03 PASS   All PCs, 48 registers and 256 memory words match.");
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
module superscalar #(parameter POLICY=1, WIN=8, WIDTH=2, REN=1, SHORT_FP=0) (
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

localparam RENAME=(POLICY==3 && REN!=0);
localparam DEPTH=16, PHYS=96;
reg [31:0] inst[0:15], pc[0:15], seq_id[0:15];
reg [31:0] result[0:15], address[0:15], target[0:15];
reg [6:0] src_a[0:15],src_b[0:15],pdst[0:15],old_tag[0:15];
reg [2:0] fu[0:15];
reg [3:0] left[0:15];
reg launched[0:15],done[0:15],jumped[0:15],bad[0:15];
reg [6:0] rat[0:47], committed_map[0:47];
reg [31:0] physical[0:95];
reg [PHYS-1:0] free_tags,ready;
reg [31:0] next_id,fetch_ir[0:3],fetch_addr[0:3];
reg stop_fetch;
reg [3:0] head,tail;
reg [4:0] count;
reg [2:0] buffered;
integer i,j,k,u,w,idx,older,unit_no,issued_n,finished_n;
reg [5:0] op,d,a,b,prev_d;
reg [31:0] x,y,ir;
reg [6:0] alloc_tag;
reg blocked,interlock,serial_stop,allowed,resource_block;
reg [5:0] occupied;

task squash;
 integer t;
 begin
   head=0; tail=0; count=0; buffered=0; stop_fetch=0;
   free_tags={PHYS{1'b1}}; ready={PHYS{1'b1}};
   for(t=0;t<48;t=t+1) begin
     rat[t]=committed_map[t]; free_tags[committed_map[t]]=0;
   end
 end
endtask

task dispatch_one;
 input [31:0] word,word_pc;
 integer t;
 reg [5:0] rd,ra,rb;
 begin
   rd=word[25:20]; ra=word[19:14]; rb=word[13:8];
   inst[tail]=word; pc[tail]=word_pc; seq_id[tail]=next_id; next_id=next_id+1;
   launched[tail]=0; done[tail]=0; left[tail]=0;
   jumped[tail]=0; bad[tail]=(word[31:26]>MOV);
   src_a[tail]=(ra==NONE)?127:rat[ra];
   src_b[tail]=(rb==NONE)?127:rat[rb];
   pdst[tail]=127; old_tag[tail]=127;
   if(rd!=NONE) begin
     old_tag[tail]=rat[rd];
     if(RENAME) begin
       alloc_tag=127;
       for(t=PHYS-1;t>=0;t=t-1) if(free_tags[t]) alloc_tag=t[6:0];
       if(alloc_tag==127) fault=1;
       else begin
         free_tags[alloc_tag]=0; ready[alloc_tag]=0;
         pdst[tail]=alloc_tag; rat[rd]=alloc_tag;
       end
     end else pdst[tail]={1'b0,rd};
   end
   tail=tail+1; count=count+1;
 end
endtask

always @(posedge clk) begin
 clear_events;
 if(reset) begin
   head=0;tail=0;count=0;buffered=0;next_id=1;fetch_pc=0;
   stop_fetch=0;halted=0;fault=0;
   ready={PHYS{1'b1}};free_tags={PHYS{1'b1}};
   for(i=0;i<48;i=i+1) begin
     rf[i]=0;physical[i]=0;rat[i]=i[6:0];committed_map[i]=i[6:0];free_tags[i]=0;
   end
 end else if(init_en) begin
   initialize_word;
   if(init_index>=768 && init_index<816) physical[{1'b0,init_index[5:0]}]=init_data;
 end else if(!halted && !fault) begin
   serial_stop=0;
   for(k=0;k<WIDTH;k=k+1) begin
     if(count!=0 && done[head] && !redirect && !halted && !fault && !serial_stop) begin
       ir=inst[head]; d=ir[25:20]; op=ir[31:26];
       if(bad[head]) fault=1;
       else begin
         retired[k]=seq_id[head];retire_pc[k]=pc[head];
         retire_dest[k]=d;retire_addr[k]=address[head];retire_value[k]=result[head];
         if(d!=NONE) begin
           rf[d]=result[head];
           if(RENAME) begin
             committed_map[d]=pdst[head];
             free_tags[old_tag[head]]=1;
           end
         end
         if(op==STORE) begin
           dmem[address[head][9:2]]=result[head]; serial_stop=1;
         end
         if(op==HALT) halted=1;
         if(jumped[head]) begin
           redirect=1;fetch_pc=target[head];squash;
         end else begin head=head+1;count=count-1;end
       end
     end
   end
   if(!redirect && !halted && !fault) begin
     occupied=0;finished_n=0;allowed=1;
     for(i=0;i<DEPTH;i=i+1) begin
       idx=({28'd0,head}+i)&15;
       if(i<count && !done[idx]) begin
         if(launched[idx] && left[idx]!=0) left[idx]=left[idx]-1;
         if(launched[idx] && left[idx]!=0) occupied[fu[idx]]=1;
         if(allowed && launched[idx] && left[idx]==0 && finished_n<WIDTH) begin
           done[idx]=1;
           completed[finished_n]=seq_id[idx]; finished_n=finished_n+1;
           if(RENAME && pdst[idx]!=127) begin
             physical[pdst[idx]]=result[idx]; ready[pdst[idx]]=1;
           end
         end else if(POLICY==1) allowed=0;
       end
     end
     busy=occupied;issued_n=0;blocked=0;
     for(i=0;i<DEPTH;i=i+1) begin
       idx=({28'd0,head}+i)&15;
       if(i<count && (POLICY!=3 || i<WIN) && !launched[idx] && issued_n<WIDTH && !blocked) begin
         ir=inst[idx];op=ir[31:26];d=ir[25:20];a=ir[19:14];b=ir[13:8];
         interlock=0;resource_block=0;x=0;y=0;
         if(RENAME) begin
           if(a!=NONE) begin x=physical[src_a[idx]]; if(!ready[src_a[idx]]) interlock=1; end
           if(b!=NONE) begin y=physical[src_b[idx]]; if(!ready[src_b[idx]]) interlock=1; end
         end else begin
           if(a!=NONE) x=rf[a];
           if(b!=NONE) y=rf[b];
         end
         for(j=0;j<DEPTH;j=j+1) begin
           older=({28'd0,head}+j)&15;
           if(j<i) begin
             prev_d=inst[older][25:20];
             if(prev_d!=NONE && (prev_d==a || prev_d==b)) begin
               raw_seen=1;
               if(!RENAME) begin
                 if(!done[older]) interlock=1;
                 else begin
                   if(prev_d==a) x=result[older];
                   if(prev_d==b) y=result[older];
                 end
               end
             end
             if(d!=NONE && (inst[older][19:14]==d || inst[older][13:8]==d)) begin
               war_seen=1;
               if(!RENAME && !launched[older]) interlock=1;
             end
             if(d!=NONE && prev_d==d) begin
               waw_seen=1;
               if(!RENAME) interlock=1;
             end
             if(op==LOAD && inst[older][31:26]==STORE) interlock=1;
           end
         end
         unit_no={29'd0,unit_type(op)};
         if(unit_no==0) begin
           unit_no=-1;
           for(u=WIDTH-1;u>=0;u=u-1) if(!busy[u]) unit_no=u;
           if(unit_no<0) resource_block=1;
         end else if(busy[unit_no]) resource_block=1;
         if(interlock || resource_block) begin
           if(POLICY!=3) blocked=1;
           if(interlock) stall_data=1;
           else stall_resource=1;
         end else begin
           launched[idx]=1;left[idx]=latency(op);fu[idx]=unit_no[2:0];busy[unit_no]=1;
           result[idx]=alu(op,x,y,ir[7:0]);address[idx]=0;
           if(op==LOAD || op==STORE) begin
             address[idx]=x+{{24{ir[7]}},ir[7:0]};
             if(address[idx]>=1024 || address[idx][1:0]!=0) bad[idx]=1;
             else if(op==LOAD) result[idx]=dmem[address[idx][9:2]];
           end
           jumped[idx]=taken(op,x,y);
           target[idx]=pc[idx]+1+{{24{ir[7]}},ir[7:0]};
           issued[issued_n]=seq_id[idx];issue_pc[issued_n]=pc[idx];
           issue_unit[issued_n]=unit_no[2:0];
           tag_a[issued_n]=src_a[idx]; tag_b[issued_n]=src_b[idx]; tag_d[issued_n]=pdst[idx];
           issued_n=issued_n+1;
         end
       end
     end
     if(issued_n==WIDTH) begin stall_data=0;stall_resource=0;end
     if(count+{2'b0,buffered}<=DEPTH) begin
       for(w=0;w<WIDTH;w=w+1)
         if(w<buffered) dispatch_one(fetch_ir[w],fetch_addr[w]);
       buffered=0;
     end else if(issued_n<WIDTH) stall_resource=1;
     if(buffered==0) begin
       for(w=0;w<WIDTH;w=w+1) begin
         if(!stop_fetch && fetch_pc<512) begin
           fetch_ir[w]=imem[fetch_pc[8:0]]; fetch_addr[w]=fetch_pc;
           if(fetch_ir[w][31:26]==HALT) stop_fetch=1;
           fetch_pc=fetch_pc+1;buffered=buffered+1;
         end
       end
     end
   end
 end
end
endmodule
