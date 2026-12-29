`timescale 1ns/1ps
// Five-stage scalar baseline. A single edge process updates stages from oldest
// to youngest, so a stage consumes the previous contents of its predecessor.
module scalar #(parameter SHORT_FP=0) (
`include "ports.vh"
);
`include "isa.vh"
`include "state.vh"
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
   // WB. Writes are visible to the same cycle's register read.
   if(mw_v) begin
     retired[0]=mw_id; retire_pc[0]=mw_pc; retire_dest[0]=mw_ir[25:20];
     retire_value[0]=mw_val; retire_addr[0]=mw_addr;
     if(mw_ir[25:20]!=NONE) rf[mw_ir[25:20]]=mw_val;
     if(mw_ir[31:26]==HALT) halted=1;
   end
   // MEM and MEM-to-EX bypass.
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
       // Load data is produced in MEM.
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
   // A load-use interlock holds IF/ID for one cycle and injects a bubble.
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
