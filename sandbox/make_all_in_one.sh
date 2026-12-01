#!/usr/bin/env bash
# Menggabungkan semua file desain + testbench menjadi SATU file (untuk editor web satu-file).
# Jalankan dari mana saja:  bash sandbox/make_all_in_one.sh
set -euo pipefail
cd "$(dirname "$0")/.."
OUT=sandbox/fp_all_in_one.v
{
  echo "// ==== FILE GABUNGAN (dibuat otomatis oleh sandbox/make_all_in_one.sh) ===="
  echo "// Berisi: dff_hc74, counter2bit, decoder_tens, decoder_ones, fp_top  (DESAIN, bisa disintesis)"
  echo "//         tb_fp_top                                                  (TESTBENCH, hanya simulasi)"
  echo "// Pilih  fp_top  sebagai top untuk SINTESIS, dan  tb_fp_top  sebagai top untuk SIMULASI."
  for f in rtl/dff_hc74.v rtl/counter2bit.v rtl/decoder_tens.v rtl/decoder_ones.v rtl/fp_top.v tb/tb_fp_top.v; do
    echo; echo "// ---------------- $f ----------------"
    cat "$f"
  done
} > "$OUT"
echo "Dibuat: $OUT"
