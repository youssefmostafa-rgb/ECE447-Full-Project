`timescale 1ns/1ps
// ECE447  |  DIRECTED  |  portable regression
// Each core is reset and reloaded for every program.
// All instruction retirement fields, register and memory words,
// and twelve performance counters are checked before PASS.
module test;
 reg [31:0] image[0:4095];
 scalar_runner #(0,8,1,1,0) m0();
 wide_runner #(1,8,2,1,0) m1();
 wide_runner #(2,8,2,1,0) m2();
 wide_runner #(3,8,2,1,0) m3();
 wide_runner #(3,4,2,1,0) m4();
 wide_runner #(3,16,2,1,0) m5();
 task clear_image;
   integer j;
   begin
     for(j=0;j<4096;j=j+1)image[j]=(j<512)?32'h43ffff00:0;
   end
 endtask
 // Words are stored with the lowest array index in the low 32 bits.
 task put(input integer base,n,input [2047:0] data);
   integer j;
   begin for(j=0;j<n;j=j+1)image[base+j]=data[32*j+:32]; end
 endtask
 initial begin
    $display("ECE447  |  DIRECTED  |  full regression");
    $display("Checks: PC, destination, value, address, 304 final words and 12 counters");
    $display("Case         S      A      B      C    commits    configurations");
    // D01
    clear_image;
    put(0,4,2048'h43ffff00043042001c203f091c103f07);
    put(1072,48,2048'h10000000090000000700000000);
    put(1120,16,2048'h3f00000003000000000000001000000003000000020000000000000009000000020000000100000000000000070000000100000000);
    m0.execute(4,192'h000800040000000000000000000400000000000000000000); // S
    m1.execute(4,192'h000600040000000000000000000200020000000000000000); // A
    m2.execute(4,192'h000600040000000000000000000200020000000000000000); // B
    m3.execute(4,192'h000600040000000000000000000200020000000000000000); // C
    $display("D01 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D02
    clear_image;
    put(0,4,2048'h43ffff0033f00200042041001c103f07);
    put(816,64,2048'he);
    put(1072,48,2048'he0000000700000000);
    put(1120,16,2048'h3f00000003000000000000000e0000003f00000002000000000000000e000000020000000100000000000000070000000100000000);
    m0.execute(4,192'h000800040000000000000000000300000000000000000001); // S
    m1.execute(4,192'h000800040002000000000000000300000000000000000001); // A
    m2.execute(4,192'h000800040002000000000000000300000000000000000001); // B
    m3.execute(4,192'h000800040001000000000000000200010000000000000001); // C
    $display("D02 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D03
    clear_image;
    put(0,4,2048'h43ffff0033f00604046145002c503f00);
    put(512,64,2048'h19);
    put(816,64,2048'h3200000019);
    put(1072,48,2048'h32000000190000000000000000000000000000000000000000);
    put(1120,16,2048'h3f0000000300000004000000320000003f000000020000000000000032000000060000000100000000000000190000000500000000);
    m0.execute(4,192'h000900040001000000000000000200000000000000000002); // S
    m1.execute(4,192'h000900040003000000000000000200000000000000000003); // A
    m2.execute(4,192'h000900040003000000000000000200000000000000000003); // B
    m3.execute(4,192'h000900040003000000000000000200000000000000000003); // C
    $display("D03 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D04
    clear_image;
    put(0,4,2048'h43ffff001c103f630461010020404200);
    put(768,48,2048'h60000000700000000);
    put(1072,48,2048'h31000000000000002a00000000000000060000006300000000);
    put(1120,16,2048'h3f000000030000000000000063000000010000000200000000000000310000000600000001000000000000002a0000000400000000);
    m0.execute(4,192'h000a00040000000200000000000600000000000000000000); // S
    m1.execute(4,192'h000900040003000000000000000500010000000000000000); // A
    m2.execute(4,192'h000900040003000000000000000500010000000000000000); // B
    m3.execute(4,192'h000900040003000000000000000400020000000000000000); // C
    $display("D04 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D05
    clear_image;
    put(0,4,2048'h43ffff00043082001c203f0b20204100);
    put(768,48,2048'h700000000);
    put(1072,48,2048'h160000000b0000000700000000);
    put(1120,16,2048'h3f0000000300000000000000160000000300000002000000000000000b000000020000000100000000000000310000000200000000);
    m0.execute(4,192'h000a00040000000200000000000600000000000000000000); // S
    m1.execute(4,192'h000a00040005000000000000000500010000000000000000); // A
    m2.execute(4,192'h000a00040005000000000000000500010000000000000000); // B
    m3.execute(4,192'h000800040000000100000000000300030000000000000000); // C
    $display("D05 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D06
    clear_image;
    put(0,5,2048'h43ffff0033f0020c33f001082c203f042c103f00);
    put(512,64,2048'h600000005);
    put(816,64,2048'h6000000050000000600000005);
    put(1072,48,2048'h60000000500000000);
    put(1120,20,2048'h3f000000040000000c000000060000003f0000000300000008000000050000003f000000020000000400000006000000020000000100000000000000050000000100000000);
    m0.execute(5,192'h000900050000000000000000000100000000000000000004); // S
    m1.execute(5,192'h000b00050000000500000000000100000000000000000006); // A
    m2.execute(5,192'h000b00050000000500000000000100000000000000000006); // B
    m3.execute(5,192'h000b00050002000200000000000100000000000000000006); // C
    $display("D06 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D07
    clear_image;
    put(0,6,2048'h43ffff002a6925002658a2002648e2002a38210026282100);
    put(768,48,2048'h3fc00000c02000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000);
    put(1072,48,2048'h41180000c0000000c0980000c0700000bf8000003fc00000c02000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000);
    put(1120,24,2048'h3f000000050000000041180000000000260000000400000000c0000000000000250000000300000000c0980000000000240000000200000000c0700000000000230000000100000000bf8000000000002200000000);
    m0.execute(6,192'h001800060000000e00000000000100000000000000130000); // S
    m1.execute(6,192'h001700060008000600000000000100000000000000130000); // A
    m2.execute(6,192'h001700060008000600000000000100000000000000130000); // B
    m3.execute(6,192'h00170006000d000100000000000100000000000000130000); // C
    $display("D07 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D08
    clear_image;
    put(0,5,2048'h43ffff001c207f0143ffff0033f0010037f04102);
    put(768,48,2048'h4d00000000);
    put(1072,48,2048'h4e0000004d00000000);
    put(1120,12,2048'h3f00000004000000000000004e000000020000000300000000000000000000003f00000000);
    m0.execute(3,192'h000900030000000000020001000300000000000000000000); // S
    m1.execute(3,192'h000a00030000000000030001000300010000000000000001); // A
    m2.execute(3,192'h000a00030000000000030001000300010000000000000001); // B
    m3.execute(3,192'h000a00030000000000030001000300010000000000000001); // C
    $display("D08 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D09
    clear_image;
    put(0,6,2048'h43ffff005030bf001c203ff73fffff011c207f0437f04002);
    put(768,48,2048'h300000000);
    put(1072,48,2048'h7000000070000000300000000);
    put(1120,20,2048'h3f000000050000000000000007000000030000000400000000000000000000003f000000020000000000000007000000020000000100000000000000000000003f00000000);
    m0.execute(5,192'h000b00050000000000020001000500000000000000000000); // S
    m1.execute(5,192'h000b00050002000000030001000400020000000000000000); // A
    m2.execute(5,192'h000b00050002000000030001000400020000000000000000); // B
    m3.execute(5,192'h000b00050000000000030001000400040000000000000000); // C
    $display("D09 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D10
    clear_image;
    put(0,5,2048'h43ffff00043081002c203f1033f001101c103f25);
    put(816,64,2048'h2500000000000000000000000000000000);
    put(1072,48,2048'h4a000000250000002500000000);
    put(1120,20,2048'h3f00000004000000000000004a00000003000000030000001000000025000000020000000200000010000000250000003f0000000100000000000000250000000100000000);
    m0.execute(5,192'h000a00050001000000000000000300000000000000000002); // S
    m1.execute(5,192'h000a00050005000000000000000200010000000000000003); // A
    m2.execute(5,192'h000a00050005000000000000000200010000000000000003); // B
    m3.execute(5,192'h000a00050005000000000000000300000000000000000003); // C
    $display("D10 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D11
    clear_image;
    put(0,6,2048'h43ffff00044083001c303f0e2648e1001c203f112a386200);
    put(768,48,2048'h4040000040000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000);
    put(1072,48,2048'h4100000040c000004040000040000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001f0000000e000000110000000000000000);
    put(1120,24,2048'h3f00000005000000000000001f0000000400000004000000000000000e000000030000000300000000410000000000002400000002000000000000001100000002000000010000000040c000000000002300000000);
    m0.execute(6,192'h001000060000000600000000000400000000000000080000); // S
    m1.execute(6,192'h000d00060006000000000000000300010000000000080000); // A
    m2.execute(6,192'h000d00060004000000000000000300010000000000080000); // B
    m3.execute(6,192'h000d00060003000000000000000300010000000000080000); // C
    $display("D11 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D12
    clear_image;
    put(0,7,2048'h43ffff0033f004004bf001fb1c107fff044083001c20bf012030c300);
    put(768,48,2048'h1000000000000000c00000000);
    put(816,64,2048'hd);
    put(1072,48,2048'hd000000010000000c0000000000000000);
    put(1120,64,2048'h1000000030000000000000000000000000000003f000000040000000000000009000000010000000300000000000000040000000400000002000000000000000300000002000000010000000000000001000000030000000000000000000000000000003f00000004000000000000000a000000010000000300000000000000030000000400000002000000000000000200000002000000010000000000000001000000030000000000000000000000000000003f00000004000000000000000b0000000100000003000000000000000200000004000000020000000000000001000000020000000100000000000000010000000300000000);
    put(1184,64,2048'h700000002000000010000000000000001000000030000000000000000000000000000003f000000040000000000000006000000010000000300000000000000070000000400000002000000000000000600000002000000010000000000000001000000030000000000000000000000000000003f000000040000000000000007000000010000000300000000000000060000000400000002000000000000000500000002000000010000000000000001000000030000000000000000000000000000003f00000004000000000000000800000001000000030000000000000005000000040000000200000000000000040000000200000001);
    put(1248,64,2048'hb0000000400000002000000000000000a00000002000000010000000000000001000000030000000000000000000000000000003f0000000400000000000000030000000100000003000000000000000a0000000400000002000000000000000900000002000000010000000000000001000000030000000000000000000000000000003f000000040000000000000004000000010000000300000000000000090000000400000002000000000000000800000002000000010000000000000001000000030000000000000000000000000000003f000000040000000000000005000000010000000300000000000000080000000400000002);
    put(1312,56,2048'h3f00000006000000000000000d0000003f0000000500000000000000000000003f0000000400000000000000000000000100000003000000000000000d0000000400000002000000000000000c00000002000000010000000000000001000000030000000000000000000000000000003f0000000400000000000000010000000100000003000000000000000c0000000400000002000000000000000b00000002000000010000000000000001000000030000000000000000000000000000003f0000000400000000000000020000000100000003);
    m0.execute(62,192'h0070003e000000180016000b005500000000000000000001); // S
    m1.execute(62,192'h006d003e001800000021000b00480018000000000000000c); // A
    m2.execute(62,192'h006d003e001800000021000b00480018000000000000000c); // B
    m3.execute(62,192'h006d003e001800000021000b00300030000000000000000c); // C
    $display("D12 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // D13
    clear_image;
    put(0,17,2048'h43ffff0004c28b0004b2890004a1c800049146000480c400047042001c603f061c503f051c403f041c303f031c203f021c103f01265920002a48e1002638a1002a282000);
    put(768,48,2048'h3f800000400000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000);
    put(1072,48,2048'h40e0000040a0000040a00000408000003f80000040000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001f000000150000000a0000000b000000070000000300000006000000050000000400000003000000020000000100000000);
    put(1120,64,2048'h1f0000000c0000000f00000000000000150000000b0000000e000000000000000a0000000a0000000d000000000000000b000000090000000c0000000000000007000000080000000b0000000000000003000000070000000a0000000000000006000000060000000900000000000000050000000500000008000000000000000400000004000000070000000000000003000000030000000600000000000000020000000200000005000000000000000100000001000000040000000040e0000000000025000000030000000040a0000000000024000000020000000040a00000000000230000000100000000408000000000002200000000);
    put(1184,4,2048'h3f00000010);
    m0.execute(17,192'h002100110000000c00000000000d00000000000000100000); // S
    m1.execute(17,192'h001b00110013000000000000000a00030000000000100000); // A
    m2.execute(17,192'h001a0011000f000000000000000800050000000000100000); // B
    m3.execute(17,192'h001a0011000c000000000000000900040000000000100000); // C
    m4.execute(17,192'h001b0011000e000000000000000900040000000000100000); // Cwin4
    m5.execute(17,192'h001a00110006000000000000000800050000000000100000); // Cwin16
    $display("D13 PASS  %5d  %5d  %5d  %5d     %4d          6",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    $display("          C window 4 / 16    %0d / %0d cycles", m4.cycles,m5.cycles);
    $display("DIRECTED PASS   54 configurations   |   all checks matched");
    $finish;
 end
endmodule
module scalar_runner #(parameter P=0, WIN=8, WIDTH=2, REN=1, SHORT=0);
 reg clk=0, reset=1, init_en=0;
 reg [9:0] init_index;
 reg [31:0] init_data;
 reg [8:0] debug_index;
 wire [31:0] debug_data;
 wire halted,fault;
 wire [3:0] commit_mask;
 wire [127:0] commit_pcs;

 scalar #(.SHORT_FP(SHORT)) dut(.*);
 wire [5:0] unit_busy=dut.busy;
 wire raw_hazard=dut.raw_seen, war_hazard=dut.war_seen, waw_hazard=dut.waw_seen;
 wire flush=dut.redirect, data_wait=dut.stall_data, resource_wait=dut.stall_resource;
 integer cycles,commits,data_stalls,resource_stalls,branch_stalls,mispredicts,recovery;
 integer util[0:5];
 integer i,lane,position,fd,expected_count,tracefd,issued_count,nwords;

 task tick;
   begin #5 clk=1; #5 clk=0; end
 endtask
 task execute(input integer count, input [191:0] expected);
   reg [191:0] measured;
   begin
   reset=1; init_en=0; expected_count=count;
   cycles=0;commits=0;data_stalls=0;resource_stalls=0;branch_stalls=0;mispredicts=0;recovery=0;
   for(i=0;i<6;i=i+1)util[i]=0;
   repeat(2) tick;
   reset=0;init_en=1;
   for(i=0;i<816;i=i+1) begin
     init_index=i; init_data=test.image[i]; tick;
   end
   init_en=0;

   while(!halted) begin
     tick; cycles=cycles+1;

     if(fault!==0 || cycles>30000) $fatal(1,"Fault or timeout cycle %0d",cycles);
     issued_count=0;
     for(lane=0;lane<4;lane=lane+1) begin
       if(dut.issued[lane]!=0) issued_count=issued_count+1;
     end
     for(lane=0;lane<4;lane=lane+1) begin
       if(dut.retired[lane]!=0) begin
         position=1120+4*commits;
         if(commits>=expected_count || dut.retire_pc[lane]!==test.image[position] ||
           dut.retire_dest[lane]!==test.image[position+1] ||
           dut.retire_value[lane]!==test.image[position+2] || dut.retire_addr[lane]!==test.image[position+3])
           $fatal(1,"Retirement %0d mismatch cycle %0d pc=%0d dest=%0d value=%h addr=%h expected %0d %0d %h %h",commits,cycles,dut.retire_pc[lane],dut.retire_dest[lane],dut.retire_value[lane],dut.retire_addr[lane],test.image[position],test.image[position+1],test.image[position+2],test.image[position+3]);
         commits=commits+1;
       end
     end
     if(flush) mispredicts=mispredicts+1;
     // Scalar redirects in EX and loses the next two issue opportunities.
     // Wider cores lose the redirect cycle and two refill cycles.
     if(flush && P!=0) recovery=3;
     if(recovery>0) begin
       if(issued_count!=0) $fatal(1,"Issued during refill");
       branch_stalls=branch_stalls+1; recovery=recovery-1;
     end
     else if(data_wait) data_stalls=data_stalls+1;
     else if(resource_wait) resource_stalls=resource_stalls+1;
     if(flush && P==0) recovery=2;
     for(i=0;i<6;i=i+1) if(unit_busy[i]) util[i]=util[i]+1;
   end
   if(commits!=expected_count) $fatal(1,"Missing retirements");
   for(i=0;i<304;i=i+1) begin
     debug_index=i; #1;
     if(debug_data!==test.image[816+i]) $fatal(1,"State mismatch at %0d actual %h expected %h",i,debug_data,test.image[816+i]);
   end

   measured={cycles[15:0],commits[15:0],data_stalls[15:0],resource_stalls[15:0],
             branch_stalls[15:0],mispredicts[15:0],util[0][15:0],util[1][15:0],
             util[2][15:0],util[3][15:0],util[4][15:0],util[5][15:0]};
   if(measured!==expected) $fatal(1,"Counter mismatch %h expected %h",measured,expected);
   end
 endtask
endmodule

module wide_runner #(parameter P=0, WIN=8, WIDTH=2, REN=1, SHORT=0);
 reg clk=0, reset=1, init_en=0;
 reg [9:0] init_index;
 reg [31:0] init_data;
 reg [8:0] debug_index;
 wire [31:0] debug_data;
 wire halted,fault;
 wire [3:0] commit_mask;
 wire [127:0] commit_pcs;

 superscalar #(.POLICY(P),.WIN(WIN),.WIDTH(WIDTH),.REN(REN),.SHORT_FP(SHORT)) dut(.*);
// Check ownership independent of the issue logic. Every allocated tag
// belongs to exactly one committed mapping or one unretired destination.
integer h,slot;
reg [95:0] owned;
task check_ownership;
 begin
   if(dut.count>16 || ((dut.head+dut.count)&15)!=dut.tail)
     $fatal(1,"ROB accounting error");
   if(P==3 && REN) begin
     owned=0;
     for(h=0;h<48;h=h+1) begin
       if(owned[dut.committed_map[h]]!==0) $fatal(1,"Duplicate committed tag");
       owned[dut.committed_map[h]]=1;
     end
     for(h=0;h<dut.count;h=h+1) begin
       slot=(dut.head+h)&15;
       if(dut.pdst[slot]!=127) begin
         if(owned[dut.pdst[slot]]!==0) $fatal(1,"Duplicate speculative tag");
         owned[dut.pdst[slot]]=1;
       end
     end
     if(owned!== ~dut.free_tags) $fatal(1,"Physical register leak");
     for(h=0;h<48;h=h+1) begin
       if(owned[dut.rat[h]]!==1) $fatal(1,"RAT references free tag");
       if(dut.redirect && dut.rat[h]!==dut.committed_map[h]) $fatal(1,"Flush map mismatch");
     end
   end
 end
endtask

 wire [5:0] unit_busy=dut.busy;
 wire raw_hazard=dut.raw_seen, war_hazard=dut.war_seen, waw_hazard=dut.waw_seen;
 wire flush=dut.redirect, data_wait=dut.stall_data, resource_wait=dut.stall_resource;
 integer cycles,commits,data_stalls,resource_stalls,branch_stalls,mispredicts,recovery;
 integer util[0:5];
 integer i,lane,position,fd,expected_count,tracefd,issued_count,nwords;

 task tick;
   begin #5 clk=1; #5 clk=0; end
 endtask
 task execute(input integer count, input [191:0] expected);
   reg [191:0] measured;
   begin
   reset=1; init_en=0; expected_count=count;
   cycles=0;commits=0;data_stalls=0;resource_stalls=0;branch_stalls=0;mispredicts=0;recovery=0;
   for(i=0;i<6;i=i+1)util[i]=0;
   repeat(2) tick;
   reset=0;init_en=1;
   for(i=0;i<816;i=i+1) begin
     init_index=i; init_data=test.image[i]; tick;
   end
   init_en=0;

   while(!halted) begin
     tick; cycles=cycles+1;
     check_ownership;
     if(fault!==0 || cycles>30000) $fatal(1,"Fault or timeout cycle %0d",cycles);
     issued_count=0;
     for(lane=0;lane<4;lane=lane+1) begin
       if(dut.issued[lane]!=0) issued_count=issued_count+1;
     end
     for(lane=0;lane<4;lane=lane+1) begin
       if(dut.retired[lane]!=0) begin
         position=1120+4*commits;
         if(commits>=expected_count || dut.retire_pc[lane]!==test.image[position] ||
           dut.retire_dest[lane]!==test.image[position+1] ||
           dut.retire_value[lane]!==test.image[position+2] || dut.retire_addr[lane]!==test.image[position+3])
           $fatal(1,"Retirement %0d mismatch cycle %0d pc=%0d dest=%0d value=%h addr=%h expected %0d %0d %h %h",commits,cycles,dut.retire_pc[lane],dut.retire_dest[lane],dut.retire_value[lane],dut.retire_addr[lane],test.image[position],test.image[position+1],test.image[position+2],test.image[position+3]);
         commits=commits+1;
       end
     end
     if(flush) mispredicts=mispredicts+1;
     // Scalar redirects in EX and loses the next two issue opportunities.
     // Wider cores lose the redirect cycle and two refill cycles.
     if(flush && P!=0) recovery=3;
     if(recovery>0) begin
       if(issued_count!=0) $fatal(1,"Issued during refill");
       branch_stalls=branch_stalls+1; recovery=recovery-1;
     end
     else if(data_wait) data_stalls=data_stalls+1;
     else if(resource_wait) resource_stalls=resource_stalls+1;
     if(flush && P==0) recovery=2;
     for(i=0;i<6;i=i+1) if(unit_busy[i]) util[i]=util[i]+1;
   end
   if(commits!=expected_count) $fatal(1,"Missing retirements");
   for(i=0;i<304;i=i+1) begin
     debug_index=i; #1;
     if(debug_data!==test.image[816+i]) $fatal(1,"State mismatch at %0d actual %h expected %h",i,debug_data,test.image[816+i]);
   end

   measured={cycles[15:0],commits[15:0],data_stalls[15:0],resource_stalls[15:0],
             branch_stalls[15:0],mispredicts[15:0],util[0][15:0],util[1][15:0],
             util[2][15:0],util[3][15:0],util[4][15:0],util[5][15:0]};
   if(measured!==expected) $fatal(1,"Counter mismatch %h expected %h",measured,expected);
   end
 endtask
endmodule
