`timescale 1ns/1ps
// Counter naik 2-bit ASINKRON (ripple) dari 2 D flip-flop (74HC74)
// S1 = MSB, S0 = LSB. Urutan: 00 -> 01 -> 10 -> 11 -> 00
//   FF0 : CLK = clock luar,  D0 = S0'   (toggle tiap tepi naik clock)
//   FF1 : CLK = S0' (Q' FF0), D1 = S1'  (toggle saat S0 turun 1->0)
// Tidak ada gate di counter. Hanya 74HC74 (1 IC) dengan kabel Q' -> D dan Q' -> CLK.
module counter2bit (
    input  wire clk,
    input  wire clr_n,
    output wire s1,
    output wire s1n,
    output wire s0,
    output wire s0n
);
    wire d0 = s0n;
    wire d1 = s1n;

    dff_hc74 ff0 (.clk(clk), .clr_n(clr_n), .d(d0), .q(s0), .qn(s0n));
    dff_hc74 ff1 (.clk(s0n), .clr_n(clr_n), .d(d1), .q(s1), .qn(s1n));
endmodule
