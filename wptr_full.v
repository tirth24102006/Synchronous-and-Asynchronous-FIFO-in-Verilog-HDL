module wptr_full (w_address,wptr_gray,mem_full,rptr_syn,w_en,wrst,wclk);
input wclk,wrst,w_en;
input [3:0] rptr_syn;
output [2:0] w_address;
output [3:0] wptr_gray;
output reg mem_full;
reg [3:0] win,wgray;
wire [3:0] win_next,wgray_next;
wire write_ok;
assign write_ok = w_en & ~mem_full;
assign win_next = win + write_ok;
assign wgray_next = (win_next>>1) ^ win_next;
assign w_address = win[2:0];
assign wptr_gray = wgray;
always @ (posedge wclk) begin
        if(wrst) begin
                win<=4'b0;
                wgray<=4'b0;
                mem_full<=1'b0;
        end else begin
                win <= win_next;
                wgray <= wgray_next;
                mem_full <= wgray_next=={~rptr_syn[3:2],rptr_syn[1:0]};
        end
end
endmodule