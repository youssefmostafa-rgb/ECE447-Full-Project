`timescale 1ns/1ps
// ECE447  |  UNIT  |  portable regression
// Each core is reset and reloaded for every program.
// All instruction retirement fields, register and memory words,
// and twelve performance counters are checked before PASS.
module test;
 reg [31:0] image[0:4095];
 scalar_runner #(0,8,1,1,0) m0();
 wide_runner #(1,8,2,1,0) m1();
 wide_runner #(2,8,2,1,0) m2();
 wide_runner #(3,8,2,1,0) m3();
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
    $display("ECE447  |  UNIT  |  full regression");
    $display("Checks: PC, destination, value, address, 304 final words and 12 counters");
    $display("Case         S      A      B      C    commits    configurations");
    // U01
    clear_image;
    put(0,11,2048'h43ffff001c003f091c803f0f3bf0bf013bf07f0103ffff001870420014604200105042000c40420008304200);
    put(768,48,2048'h5ffffffdd00000000);
    put(1072,48,2048'h7fffffefffffba0ffffffdd00000005ffffffd800000005ffffffdd00000009);
    put(1120,40,2048'h3f0000000a0000000000000009000000000000000900000000000000000000003f0000000700000000000000000000003f0000000600000000000000000000003f000000050000000007fffffe000000070000000400000000fffffba0000000060000000300000000ffffffdd00000005000000020000000000000005000000040000000100000000ffffffd80000000300000000);
    m0.execute(10,192'h0010000a0000000000020001000a00000000000000000000); // S
    m1.execute(10,192'h000d000a0000000000030001000600060000000000000000); // A
    m2.execute(10,192'h000d000a0000000000030001000600060000000000000000); // B
    m3.execute(10,192'h000d000a0000000000030001000600060000000000000000); // C
    $display("U01 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // U02
    clear_image;
    put(0,21,2048'h43ffff0033f01500055513000544d200053491000524500005140f000503ce0004f38d0004e34c0004d30b0004c2ca0004b2890004a24800049207000481c60004718500046105000450c4000440c10004304200);
    put(768,48,2048'h10000000800000000);
    put(816,64,2048'he3bd);
    put(1072,48,2048'he3bd00008cc0000056fd000035c30000213a0000148900000cb1000007d8000004d9000002ff000001da00000125000000b500000070000000450000002b0000001a0000001100000009000000010000000800000000);
    put(1120,64,2048'h35c3000000120000000f000000000000213a000000110000000e0000000000001489000000100000000d0000000000000cb10000000f0000000c00000000000007d80000000e0000000b00000000000004d90000000d0000000a00000000000002ff0000000c0000000900000000000001da0000000b0000000800000000000001250000000a0000000700000000000000b500000009000000060000000000000070000000080000000500000000000000450000000700000004000000000000002b0000000600000003000000000000001a00000005000000020000000000000011000000040000000100000000000000090000000300000000);
    put(1184,20,2048'h3f00000014000000000000e3bd0000003f00000013000000000000e3bd00000015000000120000000000008cc0000000140000001100000000000056fd0000001300000010);
    m0.execute(21,192'h001900150000000000000000001400000000000000000001); // S
    m1.execute(21,192'h001900150013000000000000001400000000000000000001); // A
    m2.execute(21,192'h001900150013000000000000001400000000000000000001); // B
    m3.execute(21,192'h001900150012000000000000001300010000000000000001); // C
    $display("U02 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    // U03
    clear_image;
    put(0,10,2048'h43ffff0026f866002ae8e2002ad862002ac925002ab8a20026a8e300269826002688620026782100);
    put(768,48,2048'h338000003f000000008000007f7fffff3f800001bf8000003f8000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000);
    put(1072,48,2048'hbf7fffff7f7fffffbf800001000000003f8000027f7fffff3f8000003400000000000000338000003f000000008000007f7fffff3f800001bf8000003f8000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000);
    put(1120,40,2048'h3f0000000900000000bf7fffff0000002f00000008000000007f7fffff0000002e0000000700000000bf8000010000002d0000000600000000000000000000002c00000005000000003f8000020000002b00000004000000007f7fffff0000002a00000003000000003f80000000000029000000020000000034000000000000280000000100000000000000000000002700000000);
    m0.execute(10,192'h0028000a0000001a00000000000100000000000000230000); // S
    m1.execute(10,192'h0027000a0000002000000000000100000000000000230000); // A
    m2.execute(10,192'h0027000a0000002000000000000100000000000000230000); // B
    m3.execute(10,192'h0027000a0000002000000000000100000000000000230000); // C
    $display("U03 PASS  %5d  %5d  %5d  %5d     %4d          4",m0.cycles,m1.cycles,m2.cycles,m3.cycles,m0.commits);
    $display("UNIT PASS   12 configurations   |   all checks matched");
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
