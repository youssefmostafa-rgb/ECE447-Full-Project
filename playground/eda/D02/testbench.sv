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
