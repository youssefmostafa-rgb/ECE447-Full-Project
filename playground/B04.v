`timescale 1ns/1ps
// ECE447  |  B04  |  Plain array loop, 64 words
// Compare scalar and policies A, B and C on identical inputs.
// Expected state comes from the sequential ISA interpreter.
module test;
  reg clk=0,reset=1,init_en=0;
  reg [9:0] index;
  reg [8:0] debug_index;
  reg [31:0] data;
  reg [31:0] image[0:815],expected[0:303];
  reg [31:0] expected_pc[0:320];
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
    $display("ECE447   |   B04   |   Plain array loop, 64 words");
    for(i=0;i<816;i=i+1) image[i]=(i<512)?32'h43ffff00:0;
    for(i=0;i<304;i=i+1) expected[i]=0;
    image[0]=32'h2c407f00;
    image[1]=32'h04410200;
    image[2]=32'h33f04400;
    image[3]=32'h1c107f04;
    image[4]=32'h4bf043fb;
    image[5]=32'h43ffff00;
    image[512]=32'h11552266;
    image[513]=32'hffffffce;
    image[514]=32'hfffffff3;
    image[515]=32'h00000018;
    image[516]=32'hffffffd8;
    image[517]=32'hfffffffd;
    image[518]=32'h00000022;
    image[519]=32'hffffffe2;
    image[520]=32'h00000007;
    image[521]=32'h0000002c;
    image[522]=32'hffffffec;
    image[523]=32'h00000011;
    image[524]=32'hffffffd1;
    image[525]=32'hfffffff6;
    image[526]=32'h0000001b;
    image[527]=32'hffffffdb;
    image[529]=32'h00000025;
    image[530]=32'hffffffe5;
    image[531]=32'h0000000a;
    image[532]=32'h0000002f;
    image[533]=32'hffffffef;
    image[534]=32'h00000014;
    image[535]=32'hffffffd4;
    image[536]=32'hfffffff9;
    image[537]=32'h0000001e;
    image[538]=32'hffffffde;
    image[539]=32'h00000003;
    image[540]=32'h00000028;
    image[541]=32'hffffffe8;
    image[542]=32'h0000000d;
    image[543]=32'h00000032;
    image[544]=32'hfffffff2;
    image[545]=32'h00000017;
    image[546]=32'hffffffd7;
    image[547]=32'hfffffffc;
    image[548]=32'h00000021;
    image[549]=32'hffffffe1;
    image[550]=32'h00000006;
    image[551]=32'h0000002b;
    image[552]=32'hffffffeb;
    image[553]=32'h00000010;
    image[554]=32'hffffffd0;
    image[555]=32'hfffffff5;
    image[556]=32'h0000001a;
    image[557]=32'hffffffda;
    image[558]=32'hffffffff;
    image[559]=32'h00000024;
    image[560]=32'hffffffe4;
    image[561]=32'h00000009;
    image[562]=32'h0000002e;
    image[563]=32'hffffffee;
    image[564]=32'h00000013;
    image[565]=32'hffffffd3;
    image[566]=32'hfffffff8;
    image[567]=32'h0000001d;
    image[568]=32'hffffffdd;
    image[569]=32'h00000002;
    image[570]=32'h00000027;
    image[571]=32'hffffffe7;
    image[572]=32'h0000000c;
    image[573]=32'h00000031;
    image[574]=32'hfffffff1;
    image[575]=32'h00000016;
    image[576]=32'hffffffd6;
    image[577]=32'h22115533;
    image[769]=32'h00000004;
    image[770]=32'h00000007;
    image[771]=32'h00000104;
    expected[0]=32'h11552266;
    expected[1]=32'hffffffd5;
    expected[2]=32'hfffffffa;
    expected[3]=32'h0000001f;
    expected[4]=32'hffffffdf;
    expected[5]=32'h00000004;
    expected[6]=32'h00000029;
    expected[7]=32'hffffffe9;
    expected[8]=32'h0000000e;
    expected[9]=32'h00000033;
    expected[10]=32'hfffffff3;
    expected[11]=32'h00000018;
    expected[12]=32'hffffffd8;
    expected[13]=32'hfffffffd;
    expected[14]=32'h00000022;
    expected[15]=32'hffffffe2;
    expected[16]=32'h00000007;
    expected[17]=32'h0000002c;
    expected[18]=32'hffffffec;
    expected[19]=32'h00000011;
    expected[20]=32'h00000036;
    expected[21]=32'hfffffff6;
    expected[22]=32'h0000001b;
    expected[23]=32'hffffffdb;
    expected[25]=32'h00000025;
    expected[26]=32'hffffffe5;
    expected[27]=32'h0000000a;
    expected[28]=32'h0000002f;
    expected[29]=32'hffffffef;
    expected[30]=32'h00000014;
    expected[31]=32'h00000039;
    expected[32]=32'hfffffff9;
    expected[33]=32'h0000001e;
    expected[34]=32'hffffffde;
    expected[35]=32'h00000003;
    expected[36]=32'h00000028;
    expected[37]=32'hffffffe8;
    expected[38]=32'h0000000d;
    expected[39]=32'h00000032;
    expected[40]=32'hfffffff2;
    expected[41]=32'h00000017;
    expected[42]=32'hffffffd7;
    expected[43]=32'hfffffffc;
    expected[44]=32'h00000021;
    expected[45]=32'hffffffe1;
    expected[46]=32'h00000006;
    expected[47]=32'h0000002b;
    expected[48]=32'hffffffeb;
    expected[49]=32'h00000010;
    expected[50]=32'h00000035;
    expected[51]=32'hfffffff5;
    expected[52]=32'h0000001a;
    expected[53]=32'hffffffda;
    expected[54]=32'hffffffff;
    expected[55]=32'h00000024;
    expected[56]=32'hffffffe4;
    expected[57]=32'h00000009;
    expected[58]=32'h0000002e;
    expected[59]=32'hffffffee;
    expected[60]=32'h00000013;
    expected[61]=32'h00000038;
    expected[62]=32'hfffffff8;
    expected[63]=32'h0000001d;
    expected[64]=32'hffffffdd;
    expected[65]=32'h22115533;
    expected[257]=32'h00000104;
    expected[258]=32'h00000007;
    expected[259]=32'h00000104;
    expected[260]=32'hffffffdd;
    expected_pc[0]=0;
    expected_pc[1]=1;
    expected_pc[2]=2;
    expected_pc[3]=3;
    expected_pc[4]=4;
    expected_pc[5]=0;
    expected_pc[6]=1;
    expected_pc[7]=2;
    expected_pc[8]=3;
    expected_pc[9]=4;
    expected_pc[10]=0;
    expected_pc[11]=1;
    expected_pc[12]=2;
    expected_pc[13]=3;
    expected_pc[14]=4;
    expected_pc[15]=0;
    expected_pc[16]=1;
    expected_pc[17]=2;
    expected_pc[18]=3;
    expected_pc[19]=4;
    expected_pc[20]=0;
    expected_pc[21]=1;
    expected_pc[22]=2;
    expected_pc[23]=3;
    expected_pc[24]=4;
    expected_pc[25]=0;
    expected_pc[26]=1;
    expected_pc[27]=2;
    expected_pc[28]=3;
    expected_pc[29]=4;
    expected_pc[30]=0;
    expected_pc[31]=1;
    expected_pc[32]=2;
    expected_pc[33]=3;
    expected_pc[34]=4;
    expected_pc[35]=0;
    expected_pc[36]=1;
    expected_pc[37]=2;
    expected_pc[38]=3;
    expected_pc[39]=4;
    expected_pc[40]=0;
    expected_pc[41]=1;
    expected_pc[42]=2;
    expected_pc[43]=3;
    expected_pc[44]=4;
    expected_pc[45]=0;
    expected_pc[46]=1;
    expected_pc[47]=2;
    expected_pc[48]=3;
    expected_pc[49]=4;
    expected_pc[50]=0;
    expected_pc[51]=1;
    expected_pc[52]=2;
    expected_pc[53]=3;
    expected_pc[54]=4;
    expected_pc[55]=0;
    expected_pc[56]=1;
    expected_pc[57]=2;
    expected_pc[58]=3;
    expected_pc[59]=4;
    expected_pc[60]=0;
    expected_pc[61]=1;
    expected_pc[62]=2;
    expected_pc[63]=3;
    expected_pc[64]=4;
    expected_pc[65]=0;
    expected_pc[66]=1;
    expected_pc[67]=2;
    expected_pc[68]=3;
    expected_pc[69]=4;
    expected_pc[70]=0;
    expected_pc[71]=1;
    expected_pc[72]=2;
    expected_pc[73]=3;
    expected_pc[74]=4;
    expected_pc[75]=0;
    expected_pc[76]=1;
    expected_pc[77]=2;
    expected_pc[78]=3;
    expected_pc[79]=4;
    expected_pc[80]=0;
    expected_pc[81]=1;
    expected_pc[82]=2;
    expected_pc[83]=3;
    expected_pc[84]=4;
    expected_pc[85]=0;
    expected_pc[86]=1;
    expected_pc[87]=2;
    expected_pc[88]=3;
    expected_pc[89]=4;
    expected_pc[90]=0;
    expected_pc[91]=1;
    expected_pc[92]=2;
    expected_pc[93]=3;
    expected_pc[94]=4;
    expected_pc[95]=0;
    expected_pc[96]=1;
    expected_pc[97]=2;
    expected_pc[98]=3;
    expected_pc[99]=4;
    expected_pc[100]=0;
    expected_pc[101]=1;
    expected_pc[102]=2;
    expected_pc[103]=3;
    expected_pc[104]=4;
    expected_pc[105]=0;
    expected_pc[106]=1;
    expected_pc[107]=2;
    expected_pc[108]=3;
    expected_pc[109]=4;
    expected_pc[110]=0;
    expected_pc[111]=1;
    expected_pc[112]=2;
    expected_pc[113]=3;
    expected_pc[114]=4;
    expected_pc[115]=0;
    expected_pc[116]=1;
    expected_pc[117]=2;
    expected_pc[118]=3;
    expected_pc[119]=4;
    expected_pc[120]=0;
    expected_pc[121]=1;
    expected_pc[122]=2;
    expected_pc[123]=3;
    expected_pc[124]=4;
    expected_pc[125]=0;
    expected_pc[126]=1;
    expected_pc[127]=2;
    expected_pc[128]=3;
    expected_pc[129]=4;
    expected_pc[130]=0;
    expected_pc[131]=1;
    expected_pc[132]=2;
    expected_pc[133]=3;
    expected_pc[134]=4;
    expected_pc[135]=0;
    expected_pc[136]=1;
    expected_pc[137]=2;
    expected_pc[138]=3;
    expected_pc[139]=4;
    expected_pc[140]=0;
    expected_pc[141]=1;
    expected_pc[142]=2;
    expected_pc[143]=3;
    expected_pc[144]=4;
    expected_pc[145]=0;
    expected_pc[146]=1;
    expected_pc[147]=2;
    expected_pc[148]=3;
    expected_pc[149]=4;
    expected_pc[150]=0;
    expected_pc[151]=1;
    expected_pc[152]=2;
    expected_pc[153]=3;
    expected_pc[154]=4;
    expected_pc[155]=0;
    expected_pc[156]=1;
    expected_pc[157]=2;
    expected_pc[158]=3;
    expected_pc[159]=4;
    expected_pc[160]=0;
    expected_pc[161]=1;
    expected_pc[162]=2;
    expected_pc[163]=3;
    expected_pc[164]=4;
    expected_pc[165]=0;
    expected_pc[166]=1;
    expected_pc[167]=2;
    expected_pc[168]=3;
    expected_pc[169]=4;
    expected_pc[170]=0;
    expected_pc[171]=1;
    expected_pc[172]=2;
    expected_pc[173]=3;
    expected_pc[174]=4;
    expected_pc[175]=0;
    expected_pc[176]=1;
    expected_pc[177]=2;
    expected_pc[178]=3;
    expected_pc[179]=4;
    expected_pc[180]=0;
    expected_pc[181]=1;
    expected_pc[182]=2;
    expected_pc[183]=3;
    expected_pc[184]=4;
    expected_pc[185]=0;
    expected_pc[186]=1;
    expected_pc[187]=2;
    expected_pc[188]=3;
    expected_pc[189]=4;
    expected_pc[190]=0;
    expected_pc[191]=1;
    expected_pc[192]=2;
    expected_pc[193]=3;
    expected_pc[194]=4;
    expected_pc[195]=0;
    expected_pc[196]=1;
    expected_pc[197]=2;
    expected_pc[198]=3;
    expected_pc[199]=4;
    expected_pc[200]=0;
    expected_pc[201]=1;
    expected_pc[202]=2;
    expected_pc[203]=3;
    expected_pc[204]=4;
    expected_pc[205]=0;
    expected_pc[206]=1;
    expected_pc[207]=2;
    expected_pc[208]=3;
    expected_pc[209]=4;
    expected_pc[210]=0;
    expected_pc[211]=1;
    expected_pc[212]=2;
    expected_pc[213]=3;
    expected_pc[214]=4;
    expected_pc[215]=0;
    expected_pc[216]=1;
    expected_pc[217]=2;
    expected_pc[218]=3;
    expected_pc[219]=4;
    expected_pc[220]=0;
    expected_pc[221]=1;
    expected_pc[222]=2;
    expected_pc[223]=3;
    expected_pc[224]=4;
    expected_pc[225]=0;
    expected_pc[226]=1;
    expected_pc[227]=2;
    expected_pc[228]=3;
    expected_pc[229]=4;
    expected_pc[230]=0;
    expected_pc[231]=1;
    expected_pc[232]=2;
    expected_pc[233]=3;
    expected_pc[234]=4;
    expected_pc[235]=0;
    expected_pc[236]=1;
    expected_pc[237]=2;
    expected_pc[238]=3;
    expected_pc[239]=4;
    expected_pc[240]=0;
    expected_pc[241]=1;
    expected_pc[242]=2;
    expected_pc[243]=3;
    expected_pc[244]=4;
    expected_pc[245]=0;
    expected_pc[246]=1;
    expected_pc[247]=2;
    expected_pc[248]=3;
    expected_pc[249]=4;
    expected_pc[250]=0;
    expected_pc[251]=1;
    expected_pc[252]=2;
    expected_pc[253]=3;
    expected_pc[254]=4;
    expected_pc[255]=0;
    expected_pc[256]=1;
    expected_pc[257]=2;
    expected_pc[258]=3;
    expected_pc[259]=4;
    expected_pc[260]=0;
    expected_pc[261]=1;
    expected_pc[262]=2;
    expected_pc[263]=3;
    expected_pc[264]=4;
    expected_pc[265]=0;
    expected_pc[266]=1;
    expected_pc[267]=2;
    expected_pc[268]=3;
    expected_pc[269]=4;
    expected_pc[270]=0;
    expected_pc[271]=1;
    expected_pc[272]=2;
    expected_pc[273]=3;
    expected_pc[274]=4;
    expected_pc[275]=0;
    expected_pc[276]=1;
    expected_pc[277]=2;
    expected_pc[278]=3;
    expected_pc[279]=4;
    expected_pc[280]=0;
    expected_pc[281]=1;
    expected_pc[282]=2;
    expected_pc[283]=3;
    expected_pc[284]=4;
    expected_pc[285]=0;
    expected_pc[286]=1;
    expected_pc[287]=2;
    expected_pc[288]=3;
    expected_pc[289]=4;
    expected_pc[290]=0;
    expected_pc[291]=1;
    expected_pc[292]=2;
    expected_pc[293]=3;
    expected_pc[294]=4;
    expected_pc[295]=0;
    expected_pc[296]=1;
    expected_pc[297]=2;
    expected_pc[298]=3;
    expected_pc[299]=4;
    expected_pc[300]=0;
    expected_pc[301]=1;
    expected_pc[302]=2;
    expected_pc[303]=3;
    expected_pc[304]=4;
    expected_pc[305]=0;
    expected_pc[306]=1;
    expected_pc[307]=2;
    expected_pc[308]=3;
    expected_pc[309]=4;
    expected_pc[310]=0;
    expected_pc[311]=1;
    expected_pc[312]=2;
    expected_pc[313]=3;
    expected_pc[314]=4;
    expected_pc[315]=0;
    expected_pc[316]=1;
    expected_pc[317]=2;
    expected_pc[318]=3;
    expected_pc[319]=4;
    expected_pc[320]=5;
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
      if(!cyclesC && cycle>569)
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
    if(cyclesS!=515 || countS!=321) $fatal(1,"S count mismatch");
    $display("Scalar    PASS   %2d cycles   %2d commits",cyclesS,countS);
    if(cyclesA!=641 || countA!=321) $fatal(1,"A count mismatch");
    $display("Mode A    PASS   %2d cycles   %2d commits",cyclesA,countA);
    if(cyclesB!=641 || countB!=321) $fatal(1,"B count mismatch");
    $display("Mode B    PASS   %2d cycles   %2d commits",cyclesB,countB);
    if(cyclesC!=577 || countC!=321) $fatal(1,"C count mismatch");
    $display("Mode C    PASS   %2d cycles   %2d commits",cyclesC,countC);
    $display("B04 PASS   All PCs, 48 registers and 256 memory words match.");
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
