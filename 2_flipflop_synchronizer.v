module flipflop_synchronizer (data_out,data_in,rst,clk);
input rst,clk;
input [3:0] data_in;
output reg [3:0] data_out;
reg [3:0] data_out1;
always @ (posedge clk) begin
        if(rst) begin
                data_out<=4'b0;
                data_out1<=4'b0;
        end else begin
                data_out1<=data_in;
                data_out<=data_out1;
        end
end
endmodule