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
