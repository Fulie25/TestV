`timescale 1ns/1ps
// Decoder digit kanan (satuan): 9, 5, 1, d -- common anode (aktif LOW: 0 = segmen menyala)
// seg = {a, b, c, d, e, f, g}
//   a = S1, b = S1'.S0, c = 0, d = S1.S0', e = (S1.S0)', f = S1, g = S1.S0'
module decoder_ones (
    input  wire s1,
    input  wire s0,
    output wire [6:0] seg
);
    wire a = s1;            // langsung dari Q (via buffer)
    wire b = ~s1 & s0;      // AND  (74LS08), S1' dari Q'
    wire c = 1'b0;
    wire d = s1 & ~s0;      // AND  (74LS08)
    wire e = ~(s1 & s0);    // NAND (74LS00)
    wire f = s1;            // langsung dari Q (via buffer)
    wire g = s1 & ~s0;      // AND  (74LS08)
    assign seg = {a, b, c, d, e, f, g};
endmodule
