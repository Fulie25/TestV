`timescale 1ns/1ps
// Decoder digit kiri (puluhan): A, 6, F, 3 -- common anode (aktif LOW: 0 = segmen menyala)
// seg = {a, b, c, d, e, f, g}
// Persamaan = komplemen dari K-Map logic high (hasil sederhana):
//   a = 0, b = S1 xor S0, c = S1.S0', d = S0', e = S1.S0, f = S1.S0, g = 0
module decoder_tens (
    input  wire s1,
    input  wire s0,
    output wire [6:0] seg
);
    wire a = 1'b0;
    wire b = s1 ^ s0;       // XOR  (74LS86)
    wire c = s1 & ~s0;      // AND  (74LS08), S0' dari Q'
    wire d = ~s0;           // langsung dari Q' (via buffer)
    wire e = s1 & s0;       // AND  (74LS08)
    wire f = s1 & s0;       // AND  (74LS08)
    wire g = 1'b0;
    assign seg = {a, b, c, d, e, f, g};
endmodule
