`timescale 1ns/1ps
// ECE447  |  B01  |  Mixed integer and floating-point operations
// Compare scalar and policies A, B and C on identical inputs.
// Expected state comes from the sequential ISA interpreter.
module test;
  reg clk=0,reset=1,init_en=0;
  reg [9:0] index;
  reg [8:0] debug_index;
  reg [31:0] data;
  reg [31:0] image[0:815],expected[0:303];
  reg [31:0] expected_pc[0:12];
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
  scalar #(.SHORT_FP(1)) cpuS (
      clk,reset,init_en,index,data,debug_index,stateS,
      validS,pcS,haltS,faultS);
  wire [31:0] stateA;
  wire [3:0] validA;
  wire [127:0] pcA;
  wire haltA,faultA;
  integer countA,cyclesA;
  superscalar #(.SHORT_FP(1),.POLICY(1)) cpuA (
      clk,reset,init_en,index,data,debug_index,stateA,
      validA,pcA,haltA,faultA);
  wire [31:0] stateB;
  wire [3:0] validB;
  wire [127:0] pcB;
  wire haltB,faultB;
  integer countB,cyclesB;
  superscalar #(.SHORT_FP(1),.POLICY(2)) cpuB (
      clk,reset,init_en,index,data,debug_index,stateB,
      validB,pcB,haltB,faultB);
  wire [31:0] stateC;
  wire [3:0] validC;
  wire [127:0] pcC;
  wire haltC,faultC;
  integer countC,cyclesC;
  superscalar #(.SHORT_FP(1),.POLICY(3)) cpuC (
      clk,reset,init_en,index,data,debug_index,stateC,
      validC,pcC,haltC,faultC);

  // Short display aliases for the four tests, whose largest ID is 13.
  wire [3:0] issue0=cpuC.issued[0][3:0], issue1=cpuC.issued[1][3:0];
  wire [3:0] done0=cpuC.completed[0][3:0], done1=cpuC.completed[1][3:0];
  wire [3:0] retire0=cpuC.retired[0][3:0], retire1=cpuC.retired[1][3:0];
  wire [6:0] tag0=cpuC.tag_d[0], tag1=cpuC.tag_d[1];
  wire flush=cpuC.redirect;
  initial begin
    $display("ECE447   |   B01   |   Mixed integer and floating-point operations");
    for(i=0;i<816;i=i+1) image[i]=(i<512)?32'h43ffff00:0;
    for(i=0;i<304;i=i+1) expected[i]=0;
    image[0]=32'h04410700;
    image[1]=32'h24538b00;
    image[2]=32'h4c213f02;
    image[3]=32'h1c00bffd;
    image[4]=32'h24a14700;
    image[5]=32'h1c313ffb;
    image[6]=32'h04f0c100;
    image[7]=32'h28c28500;
    image[8]=32'h0503c900;
    image[9]=32'h04640900;
    image[10]=32'h1c83bf08;
    image[11]=32'h1d423fff;
    image[12]=32'h43ffff00;
    image[769]=32'h00000007;
    image[772]=32'h0000000d;
    image[775]=32'h3f800000;
    image[777]=32'h00000006;
    image[779]=32'h3fc00000;
    image[782]=32'h40000000;
    expected[256]=32'h7f000017;
    expected[257]=32'h00000007;
    expected[258]=32'h7f00001a;
    expected[259]=32'h3f800008;
    expected[260]=32'h3f80000d;
    expected[261]=32'h40600000;
    expected[262]=32'h3f80001b;
    expected[263]=32'h3f800000;
    expected[264]=32'h40000008;
    expected[265]=32'h00000006;
    expected[266]=32'h40900000;
    expected[267]=32'h3fc00000;
    expected[268]=32'h417c0000;
    expected[270]=32'h40000000;
    expected[271]=32'h3f80000f;
    expected[272]=32'h3f800015;
    expected[276]=32'h40000007;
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
    $display("Policy C   |  instruction IDs  (0 = idle)");
    $display("Cycle      Issue     Complete    Commit    Flush");
    while (!(haltS && haltA && haltB && haltC)) begin
      @(negedge clk); cycle=cycle+1;
      if(cycle>100 || faultS || faultA || faultB || faultC) $fatal(1,"Fault or timeout");
      if(!cyclesC)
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
    if(cyclesS!=17 || countS!=13) $fatal(1,"S count mismatch");
    $display("Scalar    PASS   %2d cycles   %2d commits",cyclesS,countS);
    if(cyclesA!=12 || countA!=13) $fatal(1,"A count mismatch");
    $display("Mode A    PASS   %2d cycles   %2d commits",cyclesA,countA);
    if(cyclesB!=12 || countB!=13) $fatal(1,"B count mismatch");
    $display("Mode B    PASS   %2d cycles   %2d commits",cyclesB,countB);
    if(cyclesC!=12 || countC!=13) $fatal(1,"C count mismatch");
    $display("Mode C    PASS   %2d cycles   %2d commits",cyclesC,countC);
    $display("B01 PASS   All PCs, 48 registers and 256 memory words match.");
    $finish;
  end
endmodule

`timescale 1ns/1ps
