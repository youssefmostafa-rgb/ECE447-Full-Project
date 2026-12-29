input wire clk, reset, init_en,
input wire [9:0] init_index, input wire [31:0] init_data,
input wire [8:0] debug_index, output wire [31:0] debug_data,
output wire [3:0] commit_mask, output wire [127:0] commit_pcs,
output reg halted, output reg fault
