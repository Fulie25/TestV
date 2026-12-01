#!/usr/bin/env bash
# Menjalankan simulasi testbench dengan Icarus Verilog.
# Pemakaian (dari mana saja):  bash sim/run_iverilog.sh
# Hasil: sim/output/hasil_fp_top.txt, hasil_clk_div.txt, dan file waveform .vcd
set -euo pipefail
cd "$(dirname "$0")/.."          # pindah ke root repo
mkdir -p sim/output

echo "== Simulasi fp_top (counter + decoder) =="
iverilog -g2005 -Wall -o sim/output/sim_fp_top \
    rtl/dff_hc74.v rtl/counter2bit.v rtl/decoder_tens.v rtl/decoder_ones.v rtl/fp_top.v \
    tb/tb_fp_top.v
( cd sim/output && vvp sim_fp_top | tee hasil_fp_top.txt )

echo
echo "== Simulasi clk_div =="
iverilog -g2005 -Wall -o sim/output/sim_clk_div rtl/clk_div.v tb/tb_clk_div.v
( cd sim/output && vvp sim_clk_div | tee hasil_clk_div.txt )

echo
if grep -q "HASIL: SEMUA BENAR" sim/output/hasil_fp_top.txt && grep -q "HASIL: clk_div BENAR" sim/output/hasil_clk_div.txt; then
    echo ">>> LULUS: semua testbench benar"
else
    echo ">>> GAGAL: ada testbench yang salah, lihat sim/output/*.txt"
    exit 1
fi
echo "Waveform: sim/output/tb_fp_top.vcd (buka dengan GTKWave)"
