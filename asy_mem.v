module asy_mem(data_out,data_in,w_address,r_address,w_en,wclk);
input wclk,w_en;
input [7:0] data_in;
input [2:0] w_address,r_address;
output [7:0] data_out;
reg [7:0] mem [0:7];
always @ (posedge wclk) begin
        if(w_en) begin
                mem[w_address]<=data_in;
        end
end
assign data_out = mem[r_address];
endmodule