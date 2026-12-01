`timescale 1ns/1ps
// Pembagi clock (untuk FPGA nanti). Pada hardware solder, clock berasal dari NE555.
// clk_out berubah setiap DIV siklus clk_in  =>  f_out = f_in / (2*DIV)
// Contoh: clk_in = 50 MHz, DIV = 25_000_000  =>  f_out = 1 Hz
module clk_div #(
    parameter integer DIV = 25_000_000
) (
    input  wire clk_in,
    input  wire rst_n,      // reset aktif LOW (asinkron)
    output reg  clk_out
);
    reg [31:0] cnt;

    always @(posedge clk_in or negedge rst_n) begin
        if (!rst_n) begin
            cnt     <= 32'd0;
            clk_out <= 1'b0;
        end else if (cnt == DIV - 1) begin
            cnt     <= 32'd0;
            clk_out <= ~clk_out;
        end else begin
            cnt <= cnt + 32'd1;
        end
    end
endmodule
