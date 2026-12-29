`timescale 1ns/1ps
`ifndef POLICY
 `define POLICY 0
`endif
`ifndef WIN
 `define WIN 8
`endif
`ifndef WIDTH
 `define WIDTH 2
`endif
`ifndef REN
 `define REN 1
`endif
`ifndef SHORT
 `define SHORT 0
`endif
module core_tb;
 localparam P=`POLICY;
 reg clk=0, reset=1, init_en=0;
 reg [9:0] init_index;
 reg [31:0] init_data;
 reg [8:0] debug_index;
 wire [31:0] debug_data;
 wire halted,fault;
 wire [3:0] commit_mask;
 wire [127:0] commit_pcs;
`ifdef SCALAR
 scalar #(.SHORT_FP(`SHORT)) dut(.*);
`else
 superscalar #(.POLICY(P),.WIN(`WIN),.WIDTH(`WIDTH),.REN(`REN),.SHORT_FP(`SHORT)) dut(.*);
 `include "check_rob.svh"
 wire [4:0] rob_count=dut.count;
 wire [3:0] rob_head=dut.head;
`endif
 wire [31:0] issue0=dut.issued[0], issue1=dut.issued[1];
 wire [31:0] complete0=dut.completed[0],complete1=dut.completed[1];
 wire [31:0] retire0=dut.retired[0],retire1=dut.retired[1];
 wire [6:0] dest0=dut.tag_d[0],dest1=dut.tag_d[1];
 wire [5:0] unit_busy=dut.busy;
 wire raw_hazard=dut.raw_seen, war_hazard=dut.war_seen, waw_hazard=dut.waw_seen;
 wire flush=dut.redirect, data_wait=dut.stall_data, resource_wait=dut.stall_resource;
 integer cycles,commits,data_stalls,resource_stalls,branch_stalls,mispredicts,recovery;
 integer util[0:5];
 integer i,lane,position,fd,expected_count,tracefd,issued_count,nwords;
 reg [31:0] image[0:49120];
 reg [1023:0] filename;
 always #5 clk=~clk;
 initial begin
   if(!$value$plusargs("image=%s",filename)) filename="case.hex";
   fd=$fopen(filename,"r");
   if(!fd) $fatal(1,"Missing program image");
   nwords=$fscanf(fd,"%h",expected_count);
   if(nwords!=1 || expected_count<1 || expected_count>12000) $fatal(1,"Bad image header");
   for(i=0;i<1120+4*expected_count;i=i+1)
     if($fscanf(fd,"%h",image[i])!=1) $fatal(1,"Incomplete image at word %0d",i);
   $fclose(fd);
   tracefd=$fopen("cycles.csv","w");
   $fdisplay(tracefd,"cycle,fetch,issue0,issue1,issue2,issue3,pc0,pc1,pc2,pc3,unit0,unit1,unit2,unit3,done0,done1,done2,done3,commit0,commit1,commit2,commit3,busy,raw,war,waw,data_wait,resource_wait,flush,a0,b0,d0,a1,b1,d1,a2,b2,d2,a3,b3,d3");
   cycles=0;commits=0;data_stalls=0;resource_stalls=0;branch_stalls=0;mispredicts=0;recovery=0;
   for(i=0;i<6;i=i+1)util[i]=0;
   repeat(2) @(negedge clk);
   reset=0;init_en=1;
   for(i=0;i<816;i=i+1) begin
     init_index=i; init_data=image[i]; @(negedge clk);
   end
   init_en=0;
`ifdef __ICARUS__
   if($test$plusargs("wave")) begin
     $dumpfile("trace.vcd"); $dumpvars(1,core_tb); $dumpvars(1,dut);
   end
`endif
   while(!halted) begin
     @(negedge clk); cycles=cycles+1;
`ifndef SCALAR
     check_ownership;
`endif
     if(fault!==0 || cycles>30000) $fatal(1,"Fault or timeout cycle %0d",cycles);
     $fwrite(tracefd,"%0d,%0d",cycles,dut.fetch_pc);
     issued_count=0;
     for(lane=0;lane<4;lane=lane+1) begin
       $fwrite(tracefd,",%0d",dut.issued[lane]);
       if(dut.issued[lane]!=0) issued_count=issued_count+1;
     end
     for(lane=0;lane<4;lane=lane+1) $fwrite(tracefd,",%0d",dut.issue_pc[lane]);
     for(lane=0;lane<4;lane=lane+1) $fwrite(tracefd,",%0d",dut.issue_unit[lane]);
     for(lane=0;lane<4;lane=lane+1) $fwrite(tracefd,",%0d",dut.completed[lane]);
     for(lane=0;lane<4;lane=lane+1) begin
       $fwrite(tracefd,",%0d",dut.retired[lane]);
       if(dut.retired[lane]!=0) begin
         position=1120+4*commits;
         if(commits>=expected_count || dut.retire_pc[lane]!==image[position] ||
           dut.retire_dest[lane]!==image[position+1] ||
           dut.retire_value[lane]!==image[position+2] || dut.retire_addr[lane]!==image[position+3])
           $fatal(1,"Retirement %0d mismatch cycle %0d pc=%0d dest=%0d value=%h addr=%h expected %0d %0d %h %h",commits,cycles,dut.retire_pc[lane],dut.retire_dest[lane],dut.retire_value[lane],dut.retire_addr[lane],image[position],image[position+1],image[position+2],image[position+3]);
         commits=commits+1;
       end
     end
     $fwrite(tracefd,",%0d,%0d,%0d,%0d,%0d,%0d,%0d",unit_busy,raw_hazard,war_hazard,waw_hazard,data_wait,resource_wait,flush);
     for(lane=0;lane<4;lane=lane+1)
       $fwrite(tracefd,",%0d,%0d,%0d",dut.tag_a[lane],dut.tag_b[lane],dut.tag_d[lane]);
     $fdisplay(tracefd,"");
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
   $fclose(tracefd);
   if(commits!=expected_count) $fatal(1,"Missing retirements");
   for(i=0;i<304;i=i+1) begin
     debug_index=i; #1;
     if(debug_data!==image[816+i]) $fatal(1,"State mismatch at %0d actual %h expected %h",i,debug_data,image[816+i]);
   end
   $display("PASS %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d",cycles,commits,data_stalls,resource_stalls,branch_stalls,mispredicts,util[0],util[1],util[2],util[3],util[4],util[5]);
   $finish;
 end
endmodule
