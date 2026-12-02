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
