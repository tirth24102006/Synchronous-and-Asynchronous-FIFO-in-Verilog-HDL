module rptr_empty (r_address,rptr_gray,mem_empty,wptr_syn,r_en,rrst,rclk);
input rclk,rrst,r_en;
input [3:0] wptr_syn;
output [2:0] r_address;
output [3:0] rptr_gray;
output reg mem_empty;
reg [3:0] rin,rgray;
wire [3:0] rin_next,rgray_next;
wire read_ok;
assign read_ok = r_en & ~mem_empty;
assign rin_next = rin + read_ok;
assign rgray_next = (rin_next>>1) ^ rin_next;
assign r_address = rin[2:0];
assign rptr_gray = rgray;
always @ (posedge rclk) begin
        if(rrst) begin
                rin<=4'b0;
                rgray<=4'b0;
                mem_empty<=1'b1;
        end else begin
                rin <= rin_next;
                rgray <= rgray_next;
                mem_empty <= rgray_next==wptr_syn;
        end
end
endmodule