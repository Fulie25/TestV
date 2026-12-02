# Decoder 7-Segment Berbasis Counter 2-Bit Flip-Flop (A9, 65, F1, 3D)

Final Project Praktikum Rangkaian Digital Gasal 2026/2027 (Skenario III).
Counter 2-bit dari D flip-flop menggerakkan dua decoder 7-segment (bukan BCD) sehingga dua display
menampilkan urutan berulang: **A9 → 65 → F1 → 3D → A9 …** (display common anode, aktif LOW).

Repo ini berisi kode **Verilog**, **testbench**, dan hasil **sintesis RTL**, dipisah dalam folder yang berbeda.

## Struktur folder (apa isinya dan untuk apa)

| Folder | Isi | Jenis |
|---|---|---|
| [`rtl/`](rtl) | Kode Verilog desain: `dff_hc74.v`, `counter2bit.v`, `decoder_tens.v`, `decoder_ones.v`, `fp_top.v`, `clk_div.v` | **Verilog** (bisa disintesis) |
| [`tb/`](tb) | `tb_fp_top.v`, `tb_clk_div.v` | **Testbench** (hanya untuk simulasi, tidak disintesis) |
| [`synthesis/`](synthesis) | Skrip sintesis (`synth.ys`, `run_yosys.sh`) dan hasilnya di `synthesis/output/`: diagram RTL (`rtl_*.svg`), diagram gate (`gate_fp_top.svg`), netlist (`fp_top_gate_netlist.v`), laporan jumlah gate (`laporan_gate.txt`) | **Sintesis RTL** |
| [`sim/`](sim) | Skrip menjalankan simulasi (`run_iverilog.sh`, `sim_questa.do`) dan contoh hasil di `sim/hasil_contoh/` | Pendukung simulasi |
| [`sandbox/`](sandbox) | `fp_all_in_one.v`: semua desain + testbench dalam satu file, untuk editor web satu-file | Pendukung |
| [`laporan/`](laporan) | Bahan minimum laporan: state diagram, K-Map, tabel, skema, gambar RTL, hasil simulasi | Untuk laporan |
| [`docs/`](docs) | [`DESAIN.md`](docs/DESAIN.md) (penjelasan rangkaian dan persamaan), [`PANDUAN_MENJALANKAN.md`](docs/PANDUAN_MENJALANKAN.md) (cara menjalankan di berbagai tool) | Dokumentasi |

Aturan praktis: file di **`rtl/`** adalah rangkaian, file di **`tb/`** adalah alat uji rangkaian, dan isi **`synthesis/output/`** adalah gambar rangkaian hasil sintesis dari kode di `rtl/`.

## Modul

| Modul | Fungsi |
|---|---|
| `dff_hc74` | 1 D flip-flop (meniru satu flip-flop 74HC74), clear asinkron aktif LOW |
| `counter2bit` | Counter naik 2-bit **asinkron (ripple)**: 00 → 01 → 10 → 11 → 00 (`D0 = S0'`, `D1 = S1'`, clock FF1 = `S0'`) |
| `decoder_tens` | Decoder digit kiri: A, 6, F, 3 |
| `decoder_ones` | Decoder digit kanan: 9, 5, 1, d |
| `fp_top` | **Top module**: counter + dua decoder |
| `clk_div` | Pembagi clock untuk FPGA (di hardware solder, clock berasal dari NE555) |

## Mulai cepat

Butuh [Icarus Verilog](https://steveicarus.github.io/iverilog/) untuk simulasi, dan Yosys + Graphviz untuk sintesis.

```bash
bash sim/run_iverilog.sh          # simulasi testbench  -> "LULUS: semua testbench benar"
bash synthesis/run_yosys.sh       # sintesis RTL        -> diagram di synthesis/output/
# atau pakai Makefile:  make sim | make synth | make all
```

Hasil simulasi yang diharapkan (lengkap di [`sim/hasil_contoh/`](sim/hasil_contoh)):

```
OK  state=00  tampil=A9 ...
OK  state=01  tampil=65 ...
OK  state=10  tampil=F1 ...
OK  state=11  tampil=3D ...
HASIL: SEMUA BENAR (A9 -> 65 -> F1 -> 3D -> A9)
```

Hasil sintesis (Yosys): **2 flip-flop + 7 gate** (1 XOR, 3 AND/ANDNOT, 1 NAND, 2 NOT; kedua NOT adalah `D = Q'` yang di PCB cukup memakai output Q̄). Gate yang fungsinya sama digabung
oleh sintesis, sedangkan rangkaian solder memakai satu gate per segmen agar arus tiap output aman
(lihat [`docs/DESAIN.md`](docs/DESAIN.md)).

## Cara menjalankan di tool lain

Quartus (simulasi Questa + RTL Viewer), Sandbox Chip Merah Putih (Peruri), Questa/ModelSim, dan simulator lain:
lihat **[`docs/PANDUAN_MENJALANKAN.md`](docs/PANDUAN_MENJALANKAN.md)**.

Ringkasnya:
- **Simulasi**: top = `tb_fp_top`, file = semua di `rtl/` + `tb/tb_fp_top.v`.
- **Sintesis / RTL Viewer**: top = `fp_top`, file = hanya yang di `rtl/` (tanpa `tb/`, `clk_div.v` boleh dikecualikan).
