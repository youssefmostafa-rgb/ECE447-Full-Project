// Architectural storage and event ports shared by the two cores.
// Initialization bus addresses 0..511 code, 512..767 data, 768..815 registers.
reg [31:0] imem [0:511];
reg [31:0] dmem [0:255];
reg [31:0] rf [0:47];
reg [31:0] issued[0:3], completed[0:3], retired[0:3];
reg [31:0] issue_pc[0:3], retire_pc[0:3], retire_value[0:3], retire_addr[0:3];
reg [5:0] retire_dest[0:3];
reg [6:0] tag_a[0:3],tag_b[0:3],tag_d[0:3];
reg [2:0] issue_unit[0:3];
reg [5:0] busy;
reg raw_seen,war_seen,waw_seen,stall_data,stall_resource,redirect;
reg [31:0] fetch_pc;
integer port;
task clear_events;
 begin
   for(port=0;port<4;port=port+1) begin
     issued[port]=0; completed[port]=0; retired[port]=0;
     issue_pc[port]=0; issue_unit[port]=0;
     tag_a[port]=127; tag_b[port]=127; tag_d[port]=127;
     retire_pc[port]=0; retire_value[port]=0; retire_dest[port]=63; retire_addr[port]=0;
   end
   busy=0; raw_seen=0; war_seen=0; waw_seen=0;
   stall_data=0; stall_resource=0; redirect=0;
 end
endtask
task initialize_word;
 begin
   if(init_index<512) imem[init_index[8:0]]=init_data;
   else if(init_index<768) dmem[init_index[7:0]]=init_data;
   else if(init_index<816) rf[init_index[5:0]]=init_data;
 end
endtask
// Expose the ordered result stream and debug state without simulator tasks.
assign debug_data=(debug_index<256) ? dmem[debug_index[7:0]] :
                  (debug_index<304) ? rf[debug_index[5:0]] : 0;
assign commit_mask={retired[3]!=0,retired[2]!=0,retired[1]!=0,retired[0]!=0};
assign commit_pcs={retire_pc[3],retire_pc[2],retire_pc[1],retire_pc[0]};
