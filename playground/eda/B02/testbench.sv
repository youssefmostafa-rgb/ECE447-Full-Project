`timescale 1ns/1ps
// ECE447  |  B02  |  Register renaming and false dependencies
// Compare scalar and policies A, B and C on identical inputs.
// Expected state comes from the sequential ISA interpreter.
module test;
  reg clk=0,reset=1,init_en=0;
  reg [9:0] index;
  reg [8:0] debug_index;
  reg [31:0] data;
  reg [31:0] image[0:815],expected[0:303];
  reg [31:0] expected_pc[0:8];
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
    $display("ECE447   |   B02   |   Register renaming and false dependencies");
    for(i=0;i<816;i=i+1) image[i]=(i<512)?32'h43ffff00:0;
    for(i=0;i<304;i=i+1) expected[i]=0;
    image[0]=32'h1c507f03;
    image[1]=32'h1c717f01;
    image[2]=32'h04800700;
    image[3]=32'h4c70ff02;
    image[4]=32'h1cb07f07;
    image[5]=32'h04c2ca00;
    image[6]=32'h04630700;
    image[7]=32'h1c00bf42;
    image[8]=32'h43ffff00;
    image[768]=32'h00000004;
    image[769]=32'h00000003;
    image[770]=32'h00000005;
    image[771]=32'h00000006;
    image[778]=32'h00000002;
    expected[256]=32'h00000047;
    expected[257]=32'h00000003;
    expected[258]=32'h00000005;
    expected[259]=32'h00000006;
    expected[261]=32'h00000006;
    expected[262]=32'h00000018;
    expected[263]=32'h0000000c;
    expected[264]=32'h0000000b;
    expected[266]=32'h00000002;
    expected[267]=32'h0000000a;
    expected[268]=32'h0000000c;
    expected_pc[0]=0;
    expected_pc[1]=1;
    expected_pc[2]=2;
    expected_pc[3]=3;
    expected_pc[4]=4;
    expected_pc[5]=5;
    expected_pc[6]=6;
    expected_pc[7]=7;
    expected_pc[8]=8;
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
    if(cyclesS!=13 || countS!=9) $fatal(1,"S count mismatch");
    $display("Scalar    PASS   %2d cycles   %2d commits",cyclesS,countS);
    if(cyclesA!=11 || countA!=9) $fatal(1,"A count mismatch");
    $display("Mode A    PASS   %2d cycles   %2d commits",cyclesA,countA);
    if(cyclesB!=11 || countB!=9) $fatal(1,"B count mismatch");
    $display("Mode B    PASS   %2d cycles   %2d commits",cyclesB,countB);
    if(cyclesC!=10 || countC!=9) $fatal(1,"C count mismatch");
    $display("Mode C    PASS   %2d cycles   %2d commits",cyclesC,countC);
    $display("B02 PASS   All PCs, 48 registers and 256 memory words match.");
    $finish;
  end
endmodule

`timescale 1ns/1ps
