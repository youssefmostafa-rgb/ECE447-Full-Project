`timescale 1ns/1ps
// ECE447  |  SHEET  |  portable regression
// Each core is reset and reloaded for every program.
// All instruction retirement fields, register and memory words,
// and twelve performance counters are checked before PASS.
module test;
 reg [31:0] image[0:4095];
 scalar_runner #(0,8,1,1,1) m0();
 wide_runner #(1,8,2,1,1) m1();
 wide_runner #(2,8,2,1,1) m2();
 wide_runner #(3,8,2,1,1) m3();
 wide_runner #(3,4,2,1,1) m4();
 wide_runner #(3,16,2,1,1) m5();
 wide_runner #(3,8,2,0,1) m6();
 wide_runner #(3,8,2,1,1) m7();
 wide_runner #(3,8,4,0,1) m8();
 wide_runner #(3,8,4,1,1) m9();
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
    $display("ECE447  |  SHEET  |  full regression");
    $display("Checks: PC, destination, value, address, 304 final words and 12 counters");
    $display("Case         S      A      B      C    commits    configurations");
    // B01
    clear_image;
    put(0,13,2048'h43ffff001d423fff1c83bf08046409000503c90028c2850004f0c1001c313ffb24a147001c00bffd4c213f0224538b0004410700);
    put(768,48,2048'h4000000000000000000000003fc000000000000000000006000000003f80000000000000000000000000000d00000000000000000000000700000000);
    put(1072,48,2048'h400000070000000000000000000000003f8000153f80000f4000000000000000417c00003fc000004090000000000006400000083f8000003f80001b406000003f80000d3f8000087f00001a000000077f000017);
    put(1120,52,2048'h3f0000000c0000000040000007000000140000000b0000000040000008000000080000000a000000003f80001b0000000600000009000000003f800015000000100000000800000000417c00000000000c00000007000000003f80000f0000000f00000006000000003f800008000000030000000500000000409000000000000a00000004000000007f0000170000000000000003000000007f00001a000000020000000200000000406000000000000500000001000000003f80000d0000000400000000);
    m0.execute(13,192'h0011000d0000000000000000000a00000000000000030000); // S
    m1.execute(13,192'h000c000d0003000000000000000800020000000000030000); // A
    m2.execute(13,192'h000c000d0003000000000000000800020000000000030000); // B
    m3.execute(13,192'h000c000d0002000000000000000800020000000000030000); // C
    m4.execute(13,192'h000c000d0003000000000000000800020000000000030000); // Cwin4
    m5.execute(13,192'h000c000d0002000000000000000800020000000000030000); // Cwin16
    $display("B01 PASS  %5d  %5d  %5d  %5d     %4d          6",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    $display("          C window 4 / 16    %0d / %0d cycles", m4.cycles,m5.cycles);
    // B02
    clear_image;
    put(0,9,2048'h43ffff001c00bf420463070004c2ca001cb07f074c70ff02048007001c717f011c507f03);
    put(768,48,2048'h200000000000000000000000000000000000000000000000000000006000000050000000300000004);
    put(1072,48,2048'hc0000000a00000002000000000000000b0000000c00000018000000060000000000000006000000050000000300000047);
    put(1120,36,2048'h3f000000080000000000000047000000000000000700000000000000180000000600000006000000000000000c0000000c00000005000000000000000a0000000b00000004000000000000000c0000000700000003000000000000000b00000008000000020000000000000007000000070000000100000000000000060000000500000000);
    m0.execute(9,192'h000d00090000000000000000000900000000000000000000); // S
    m1.execute(9,192'h000b00090004000000000000000700020000000000000000); // A
    m2.execute(9,192'h000b00090004000000000000000700020000000000000000); // B
    m3.execute(9,192'h000a00090001000000000000000500040000000000000000); // C
    m4.execute(9,192'h000a00090001000000000000000600030000000000000000); // Cwin4
    m5.execute(9,192'h000a00090001000000000000000500040000000000000000); // Cwin16
    m6.execute(9,192'h000a00090002000000000000000600030000000000000000); // C2x-ren0
    m7.execute(9,192'h000a00090001000000000000000500040000000000000000); // C2x-ren1
    m8.execute(9,192'h000900090003000000000000000500020001000100000000); // C4x-ren0
    m9.execute(9,192'h000800090003000000000000000400030002000000000000); // C4x-ren1
    $display("B02 PASS  %5d  %5d  %5d  %5d     %4d          10",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    $display("          C window 4 / 16    %0d / %0d cycles", m4.cycles,m5.cycles);
    $display("          Rename off / on    2-wide %0d / %0d    4-wide %0d / %0d",m6.cycles,m7.cycles,m8.cycles,m9.cycles);
    $display("SHEET PASS   16 configurations   |   all checks matched");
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
