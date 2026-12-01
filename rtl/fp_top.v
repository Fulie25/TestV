`timescale 1ns/1ps
// Top module Final Project: Decoder 7-Segment Berbasis Counter 2-Bit Flip-Flop
// Menampilkan berurutan: A9 -> 65 -> F1 -> 3D (bukan BCD), common anode
module fp_top (
    input  wire clk,            // clock dari NE555
    input  wire clr_n,          // reset aktif LOW (opsional, tombol ke CLR 74HC74)
    output wire [6:0] seg_tens, // digit kiri  {a,b,c,d,e,f,g}, 0 = menyala
    output wire [6:0] seg_ones, // digit kanan {a,b,c,d,e,f,g}, 0 = menyala
    output wire s1,
    output wire s0
);
    wire s1n, s0n;

    counter2bit u_cnt (
        .clk(clk), .clr_n(clr_n),
        .s1(s1), .s1n(s1n), .s0(s0), .s0n(s0n)
    );

    decoder_tens u_tens (.s1(s1), .s0(s0), .seg(seg_tens));
    decoder_ones u_ones (.s1(s1), .s0(s0), .seg(seg_ones));
endmodule
