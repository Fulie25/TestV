// ==== FILE GABUNGAN (dibuat otomatis oleh sandbox/make_all_in_one.sh) ====
// Berisi: dff_hc74, counter2bit, decoder_tens, decoder_ones, fp_top  (DESAIN, bisa disintesis)
//         tb_fp_top                                                  (TESTBENCH, hanya simulasi)
// Pilih  fp_top  sebagai top untuk SINTESIS, dan  tb_fp_top  sebagai top untuk SIMULASI.

// ---------------- rtl/dff_hc74.v ----------------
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

// ---------------- rtl/counter2bit.v ----------------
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

// ---------------- rtl/decoder_tens.v ----------------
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

// ---------------- rtl/decoder_ones.v ----------------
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

// ---------------- rtl/fp_top.v ----------------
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

// ---------------- tb/tb_fp_top.v ----------------
`timescale 1ns/1ps
// Testbench self-checking untuk fp_top (versi koreksi)
// Pengecekan dilakukan pada tepi TURUN clock supaya tidak terjadi race dengan tepi naik.
// Memeriksa: (1) urutan state 00->01->10->11->00, (2) pola segmen A9, 65, F1, 3D,
//            (3) clear asinkron (CLR aktif LOW) mengembalikan ke A9,
//            (4) counter bersifat ASINKRON (ripple): clock FF1 = S0', dan S1 hanya berubah saat S0 turun.
module tb_fp_top;
    reg  clk   = 1'b0;
    reg  clr_n = 1'b0;
    wire [6:0] seg_tens, seg_ones;
    wire s1, s0;

    fp_top dut (.clk(clk), .clr_n(clr_n),
                .seg_tens(seg_tens), .seg_ones(seg_ones), .s1(s1), .s0(s0));

    always #10 clk = ~clk;   // periode 20 ns (hardware: NE555 ~1 Hz)

    // Pola AKTIF LOW {a,b,c,d,e,f,g}; 0 = segmen menyala (common anode)
    function [6:0] exp_tens(input [1:0] st);
        case (st)
            2'b00: exp_tens = 7'b0001000; // A
            2'b01: exp_tens = 7'b0100000; // 6
            2'b10: exp_tens = 7'b0111000; // F
            2'b11: exp_tens = 7'b0000110; // 3
        endcase
    endfunction
    function [6:0] exp_ones(input [1:0] st);
        case (st)
            2'b00: exp_ones = 7'b0000100; // 9
            2'b01: exp_ones = 7'b0100100; // 5
            2'b10: exp_ones = 7'b1001111; // 1
            2'b11: exp_ones = 7'b1000010; // d
        endcase
    endfunction
    function [8*2-1:0] nama(input [1:0] st);
        case (st)
            2'b00: nama = "A9";
            2'b01: nama = "65";
            2'b10: nama = "F1";
            2'b11: nama = "3D";
        endcase
    endfunction

    integer errors = 0;
    integer i;
    reg [1:0] prev;

    task cek(input [1:0] st_diharapkan);
        begin
            if ({s1, s0} !== st_diharapkan) begin
                errors = errors + 1;
                $display("[%0t] SALAH urutan: state=%b, seharusnya %b", $time, {s1,s0}, st_diharapkan);
            end
            if (seg_tens !== exp_tens(st_diharapkan) || seg_ones !== exp_ones(st_diharapkan)) begin
                errors = errors + 1;
                $display("[%0t] SALAH pola: state=%b tens=%b ones=%b", $time, {s1,s0}, seg_tens, seg_ones);
            end else
                $display("[%0t] OK  state=%b  tampil=%s  tens=%b  ones=%b",
                         $time, {s1,s0}, nama(st_diharapkan), seg_tens, seg_ones);
        end
    endtask

    // 4) Cek counter asinkron (ripple)
    time t_s0_turun = 0;
    always @(negedge dut.u_cnt.s0) t_s0_turun = $time;
    always @(s1) begin
        if (clr_n && $time != 0 && $time != t_s0_turun) begin
            $display("[%t] SALAH: S1 berubah tanpa S0 turun (bukan counter asinkron)", $time);
            errors = errors + 1;
        end
    end
    initial begin
        #1;
        if (dut.u_cnt.ff1.clk !== dut.u_cnt.s0n) begin
            $display("SALAH: clock FF1 bukan S0' (bukan counter asinkron)");
            errors = errors + 1;
        end
    end

    initial begin
        $timeformat(-9, 0, " ns", 8);
        $dumpfile("tb_fp_top.vcd");
        $dumpvars(0, tb_fp_top);

        // 1) Saat reset: harus A9
        repeat (2) @(negedge clk);
        cek(2'b00);

        // 2) Lepas reset (di tepi turun), lalu cek 9 siklus berurutan
        clr_n = 1'b1;
        prev  = 2'b00;
        for (i = 0; i < 9; i = i + 1) begin
            @(negedge clk);
            cek(prev + 2'b01);
            prev = prev + 2'b01;
        end

        // 3) Clear asinkron: tarik CLR LOW di tengah siklus, state langsung 00
        #3 clr_n = 1'b0;
        #1 cek(2'b00);

        if (errors == 0) $display("HASIL: SEMUA BENAR (A9 -> 65 -> F1 -> 3D -> A9)");
        else             $display("HASIL: ADA %0d KESALAHAN", errors);
        $finish;
    end
endmodule
