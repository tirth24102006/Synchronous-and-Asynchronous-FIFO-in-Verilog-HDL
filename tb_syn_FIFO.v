`timescale 1ns / 1ps
module tb_syn_FIFO;
localparam width = 8;
localparam depth = 8;
reg clk,rst,read_en,write_en;
reg [width-1:0] data;
wire mem_full,mem_empty;
wire [width-1:0] data_out;
syn_FIFO #(depth,width) uut (data_out,mem_full,mem_empty,read_en,write_en,data,rst,clk);
initial begin
        clk = 1'b0;
        rst = 1'b0;
        read_en = 1'b0;
        write_en = 1'b0;
        data = 0;
end
always #5 clk = ~clk;
initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0,tb_syn_FIFO);
        $monitor("at time %0t: clk=%b | rst=%b | read_en=%b | write_en=%b | data=%b | data_out=%0d | mem_full=%b | mem_empty=%b | read_ptr=%b | write_ptr=%b ",$time,clk,rst,read_en,write_en,data,data_out,mem_full,mem_empty,uut.read_ptr,uut.write_ptr);
                rst = 1'b1; #10;
                rst = 1'b0; read_en = 1'b1; #10;
                read_en = 1'b0; write_en = 1'b1; data = 1; #10;
                data = 2; #10;
                data = 3; #10;
                read_en = 1'b1; write_en = 1'b0; #10;//1
                read_en = 1'b0; write_en = 1'b1; data = 4; #10;
                data = 5; #10;
                read_en = 1'b1; data = 6; #10;//2
                read_en = 1'b0; data = 7; #10;
                data = 8; #10;
                data = 9; #10;
                data = 10; #10;
                data = 11; #10;
                read_en = 1'b1; write_en = 1'b0; #10;//3
                write_en = 1'b1; data = 12; #10;//4
                read_en = 1'b0; data = 13; #10;
                read_en = 1'b1; data = 14;#10;//5
                read_en = 1'b0; data = 15; #10;
                read_en = 1'b1; write_en = 1'b0;#80;//6 7 8 9 10 12 13 15
                write_en = 1'b1; data = 16; #10; 
                data = 17; #10; //16
                data = 18; #10; //17
                data = 19; #10; //18
                rst = 1'b1; #10;
        $finish;
end
endmodule