`timescale 1ns / 1ps
module tb_asy_fifo;
reg wclk,rclk,wrst,rrst,w_en,r_en;
reg [7:0] data_in;
wire mem_full,mem_empty;
wire [7:0] data_out;
asy_top_fifo a1 (data_out,mem_full,mem_empty,data_in,w_en,r_en,wrst,rrst,wclk,rclk);
initial begin
        wclk=1'b0;
        rclk=1'b0;
        wrst=1'b0;
        rrst=1'b0;
        w_en=1'b0;
        r_en=1'b0;
        data_in=8'b00000000;
end
always #5 wclk=~wclk;
always #10 rclk=~rclk;
initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0,tb_asy_fifo);
        $monitor("at time : %0t | wclk=%b | rclk=%b | wrst=%b | rrst=%b | w_en=%b | r_en=%b | data_in=%0d | mem_full=%b | mem_empty=%b | data_out=%0d",$time,wclk,rclk,wrst,rrst,w_en,r_en,data_in,mem_full,mem_empty,data_out);
                wrst=1'b1;rrst=1'b1;#40;
                wrst=1'b0;rrst=1'b0; r_en=1'b1;#10;
                r_en = 1'b0;w_en=1'b1;data_in=8'b00000001;#10;
                data_in=8'b00000010;#10;
                data_in=8'b00000011;#10;
                data_in=8'b00000100;#10;
                data_in=8'b00000101;#10;
                data_in=8'b00000110;#10;
                data_in=8'b00000111;#10;
                data_in=8'b00001000;#10;
                data_in=8'b00001001;#10;
                r_en=1'b1;w_en=1'b0;#20;
                r_en=1'b0;w_en=1'b1;data_in=8'b00001010;#30;
                w_en=1'b0;r_en=1'b1;#150;
                w_en=1'b1;data_in=8'b00001011;#20;
                r_en=1'b0;data_in=8'b00001100;#10;
                data_in=8'b00001101;#10;
                data_in=8'b00001110;#10;
                data_in=8'b00001111;#10;
                data_in=8'b00010000;#10;
                data_in=8'b00010001;#10;
                data_in=8'b00010010;#10;
                r_en=1'b1;data_in=8'b00010011;#30;
                w_en=1'b0;#120;
                r_en=1'b0;w_en=1'b1;data_in=8'b00010100;#40;
                data_in=8'b00010101;#20;
                wrst=1'b1;rrst=1'b1;#20;
        $finish;
end
endmodule