module syn_FIFO # (parameter depth = 8,parameter width = 8)(data_out,mem_full,mem_empty,read_en,write_en,data,rst,clk);
localparam ptr_width = $clog2(depth);
input rst,clk,read_en,write_en;
input [width-1:0] data;
output mem_full,mem_empty;
output reg [width-1:0] data_out;
reg [ptr_width:0] read_ptr,write_ptr;
reg [width-1:0] mem [0:depth-1];
assign mem_full = (write_ptr[ptr_width-1:0]==read_ptr[ptr_width-1:0]) && (write_ptr[ptr_width]!=read_ptr[ptr_width]);
assign mem_empty = write_ptr==read_ptr;
always @ (posedge clk) begin
        if(rst) begin
                read_ptr <= 0;
                write_ptr <= 0;
                data_out <= 0;
        end else begin
                if(!mem_full && !mem_empty) begin
                        if(write_en && read_en) begin
                                mem[write_ptr[ptr_width-1:0]]<=data;
                                data_out <= mem[read_ptr[ptr_width-1:0]];
                                write_ptr <= write_ptr + 1'b1;
                                read_ptr <= read_ptr + 1'b1;
                        end else if (write_en && !read_en) begin
                                mem[write_ptr[ptr_width-1:0]]<=data;
                                write_ptr <= write_ptr + 1'b1;
                        end else if (!write_en && read_en) begin
                                data_out <= mem[read_ptr[ptr_width-1:0]];
                                read_ptr <= read_ptr + 1'b1;
                        end
                end else if (mem_full && !mem_empty) begin
                        if(read_en) begin
                                data_out <= mem[read_ptr[ptr_width-1:0]];
                                read_ptr <= read_ptr + 1'b1;
                        end
                end else if (!mem_full && mem_empty) begin
                        if(write_en) begin
                                mem[write_ptr[ptr_width-1:0]]<=data;
                                write_ptr <= write_ptr + 1'b1;
                        end
                end
        end
end
endmodule