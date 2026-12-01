`timescale 1ns/1ps
// Testbench kecil untuk clk_div: DIV = 4  =>  periode clk_out = 8 x periode clk_in
module tb_clk_div;
    reg  clk_in = 1'b0, rst_n = 1'b0;
    wire clk_out;
    clk_div #(.DIV(4)) dut (.clk_in(clk_in), .rst_n(rst_n), .clk_out(clk_out));
    always #5 clk_in = ~clk_in;          // periode 10 ns

    time t_naik1, t_naik2;
    initial begin
        $timeformat(-9, 0, " ns", 8);
        $dumpfile("tb_clk_div.vcd");
        $dumpvars(0, tb_clk_div);
        #22 rst_n = 1'b1;
        @(posedge clk_out) t_naik1 = $time;
        @(posedge clk_out) t_naik2 = $time;
        if (t_naik2 - t_naik1 == 80) $display("HASIL: clk_div BENAR (periode = %0t = 8 x 10 ns)", t_naik2 - t_naik1);
        else                         $display("HASIL: clk_div SALAH (periode = %0t)", t_naik2 - t_naik1);
        $finish;
    end
endmodule
