`timescale 1ns/1ps
// Default WIDTH=2. WIDTH=4 is only for the separate sheet Q2 experiment.
// All state changes are ordered in one edge process. Retirement sees last
// cycle's completions and selection sees this cycle's completion broadcasts.
module superscalar #(parameter POLICY=1, WIN=8, WIDTH=2, REN=1, SHORT_FP=0) (
`include "ports.vh"
);
`include "isa.vh"
`include "state.vh"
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

// Restore the precise map after a taken branch reaches the ROB head.
// All remaining entries are younger. Their results cannot update rf or dmem.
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

// New destinations are allocated after looking up both sources. Ordered
// execution of this task gives the second dispatch slot the first slot's RAT.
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
   // 1. In-order retirement with a single committed store port.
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
     // 2. Non-pipelined units. A finished operation can wait in its ROB
     // entry for completion bandwidth without occupying an execution unit.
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
     // 3. Oldest-ready select. A and B stop on the first blocked request.
     // C scans the first WIN resident ROB entries for independent work.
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
             // Conservative ordering. A speculative store never touches memory.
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
     // 4. Decode / dispatch. A full ROB holds the fetch group unchanged.
     if(count+{2'b0,buffered}<=DEPTH) begin
       for(w=0;w<WIDTH;w=w+1)
         if(w<buffered) dispatch_one(fetch_ir[w],fetch_addr[w]);
       buffered=0;
     end else if(issued_n<WIDTH) stall_resource=1;
     // 5. Static predict-not-taken fetch. A wrong-path HALT is reversible.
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
