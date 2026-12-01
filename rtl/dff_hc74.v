`timescale 1ns/1ps
// D flip-flop meniru 1 flip-flop dari IC 74HC74
// Aktif pada tepi naik clock. CLR aktif LOW (asinkron). PRE diikat ke +5 V pada hardware.
module dff_hc74 (
    input  wire clk,
    input  wire clr_n,   // CLR aktif LOW
    input  wire d,
    output reg  q,
    output wire qn
);
    always @(posedge clk or negedge clr_n) begin
        if (!clr_n)
            q <= 1'b0;
        else
            q <= d;
    end
    assign qn = ~q;
endmodule
