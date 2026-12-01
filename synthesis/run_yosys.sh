#!/usr/bin/env bash
# Menjalankan sintesis Yosys + membuat diagram (butuh: yosys dan graphviz 'dot').
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p synthesis/output
yosys -q -l synthesis/output/yosys.log -s synthesis/synth.ys
rm -f synthesis/output/*.dot     # file perantara diagram
echo "Selesai. Hasil di synthesis/output/:"
ls -1 synthesis/output
