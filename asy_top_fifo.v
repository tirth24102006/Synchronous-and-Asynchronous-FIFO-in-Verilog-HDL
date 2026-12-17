module asy_top_fifo(data_out,mem_full,mem_empty,data_in,w_en,r_en,wrst,rrst,wclk,rclk);
input wclk,rclk,wrst,rrst,w_en,r_en;
input [7:0] data_in;
output mem_full,mem_empty;
output [7:0] data_out;
wire [2:0] w_address,r_address;
wire [3:0] wptr_gray,rptr_gray,wptr_syn,rptr_syn;
wire write_ok;
assign write_ok = w_en & ~mem_full;
rptr_empty r1 (r_address,rptr_gray,mem_empty,wptr_syn,r_en,rrst,rclk);
wptr_full w1 (w_address,wptr_gray,mem_full,rptr_syn,w_en,wrst,wclk);
asy_mem a1 (data_out,data_in,w_address,r_address,write_ok,wclk);
flipflop_synchronizer f1 (rptr_syn,rptr_gray,wrst,wclk);
flipflop_synchronizer f2 (wptr_syn,wptr_gray,rrst,rclk);
endmodule