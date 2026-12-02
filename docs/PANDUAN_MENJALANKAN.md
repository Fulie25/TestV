# Panduan Menjalankan

Panduan ini umum untuk berbagai tool. Sebelum mulai, pahami tiga jenis file di repo ini, karena tiap tool memintanya dengan cara berbeda.

## 0. Tiga hal yang harus dipisahkan

| | Verilog (desain) | Testbench | Sintesis RTL |
|---|---|---|---|
| **Apa itu** | Deskripsi rangkaian | Kode penguji, bukan rangkaian | Gambar/netlist rangkaian hasil dari tool sintesis |
| **Lokasi** | `rtl/` | `tb/` | `synthesis/output/` |
| **Dipakai untuk** | Disintesis dan disimulasikan | Hanya disimulasikan | Bahan laporan (gambar RTL, jumlah gate) |
| **Top module** | `fp_top` | `tb_fp_top` | `fp_top` |

Aturan inti:
- **Simulasi** = semua file `rtl/` + `tb/tb_fp_top.v`, **top = `tb_fp_top`**.
- **Sintesis / RTL Viewer** = hanya file `rtl/`, **top = `fp_top`**. Jangan masukkan file `tb/`, karena testbench memakai delay (`#10`) yang tidak bisa disintesis.
- `clk_div.v` tidak dipakai oleh `fp_top`; abaikan kecuali untuk FPGA.

Daftar file desain yang dibutuhkan `fp_top`:
`dff_hc74.v`, `counter2bit.v`, `decoder_tens.v`, `decoder_ones.v`, `fp_top.v`

---

## 1. Icarus Verilog + GTKWave (command line, sudah diuji)

Instalasi: Linux `sudo apt install iverilog gtkwave`, macOS `brew install icarus-verilog gtkwave`,
Windows: installer dari situs Icarus Verilog (sertakan GTKWave).

```bash
bash sim/run_iverilog.sh
```

Atau manual:

```bash
iverilog -g2005 -o sim_fp_top rtl/dff_hc74.v rtl/counter2bit.v rtl/decoder_tens.v rtl/decoder_ones.v rtl/fp_top.v tb/tb_fp_top.v
vvp sim_fp_top
gtkwave tb_fp_top.vcd          # waveform
```

Hasil: baris `OK` untuk A9, 65, F1, 3D lalu `HASIL: SEMUA BENAR`. Di GTKWave, tambahkan sinyal `clk`, `clr_n`, `s1`, `s0`, `seg_tens`, `seg_ones` ke jendela wave.

## 2. Yosys + Graphviz (sintesis RTL, sudah diuji)

Instalasi: `sudo apt install yosys graphviz` (macOS: `brew install yosys graphviz`).

```bash
bash synthesis/run_yosys.sh
```

Menghasilkan di `synthesis/output/`:
- `rtl_fp_top.svg`, `rtl_counter2bit.svg`, `rtl_decoder_tens.svg`, `rtl_decoder_ones.svg`, `rtl_dff_hc74.svg`: gambar tingkat RTL.
- `gate_fp_top.svg`: gambar setelah dipetakan ke gate dasar.
- `fp_top_gate_netlist.v`: netlist gate-level.
- `laporan_gate.txt`: jumlah cell (2 flip-flop, 7 gate termasuk 2 NOT untuk `D = Q'`).

Buka file `.svg` dengan browser.

## 3. Quartus Prime (Lite) (belum diuji di sini; langkah mengikuti alur standar Quartus)

Nama menu bisa sedikit berbeda antar versi.

**Membuat proyek**
1. File → New Project Wizard. Nama proyek dan top-level entity: `fp_top`.
2. Add Files: `rtl/dff_hc74.v`, `rtl/counter2bit.v`, `rtl/decoder_tens.v`, `rtl/decoder_ones.v`, `rtl/fp_top.v` (tanpa file `tb/`).
3. Device: pilih apa saja (tidak berpengaruh untuk RTL).
4. EDA Tool Settings: Simulation = Questa Intel FPGA, Format = Verilog HDL.

**Cek sintaks + RTL Viewer**
1. Processing → Start → Start Analysis & Elaboration. Panel Messages harus tanpa error.
2. Tools → Netlist Viewers → RTL Viewer. Screenshot untuk laporan.

**Simulasi testbench**
- Cara A (langsung di Questa): buka Questa, File → Change Directory ke **root repo**, lalu ketik di Transcript: `do sim/sim_questa.do`
- Cara B (NativeLink dari Quartus): Assignments → Settings → EDA Tool Settings → Simulation, isi Test Benches → New dengan Top level module `tb_fp_top` dan tambahkan `tb/tb_fp_top.v`. Lalu Tools → Run Simulation Tool → RTL Simulation.

Catatan: Questa Intel FPGA Starter Edition bisa meminta file lisensi gratis dari Intel.

## 4. Sandbox Chip Merah Putih by Peruri (platform web)

Situs: `chip.peruri.co.id`. Menurut halamannya, ini platform web gratis untuk belajar dan merancang chip digital dari browser,
dengan Icarus Verilog dan Yosys, yaitu pasangan yang sama dengan bagian 1 dan 2 di atas. Rincian antarmuka (menu, jumlah file yang
didukung, penampil waveform) **tidak bisa diverifikasi** saat panduan ini ditulis, jadi langkah di bawah bersifat umum.

**Cara umum**
1. Buka situsnya dan mulai proyek/desain baru.
2. Kalau editor mendukung beberapa file, buat satu file per modul dan salin isi dari `rtl/`, lalu salin `tb/tb_fp_top.v` sebagai testbench.
3. Kalau editor hanya satu file, **pakai `sandbox/fp_all_in_one.v`**: seluruh desain + testbench sudah digabung. Tempel seluruh isinya.
4. **Simulasi**: pilih/jalankan testbench dengan top `tb_fp_top`. Console harus menampilkan `HASIL: SEMUA BENAR`.
5. **Sintesis**: set top `fp_top`. Kalau seluruh isi file gabungan ikut disintesis, abaikan `tb_fp_top` (testbench tidak untuk sintesis), atau hapus bagian testbench dari file.

Kalau muncul error di editor web, cek dulu apakah pernyataan `` `timescale `` didukung; jika tidak, hapus baris itu dari file di sandbox.

Untuk membuat ulang file gabungan setelah mengubah kode: `bash sandbox/make_all_in_one.sh`.

## 5. Simulator lain

| Tool | Cara singkat |
|---|---|
| **Questa / ModelSim** | `do sim/sim_questa.do` dari root repo (atau `vlog` semua file lalu `vsim work.tb_fp_top`) |
| **EDA Playground** (web) | Tempel desain di panel Design dan `tb_fp_top` di panel Testbench; pilih simulator Icarus Verilog atau lainnya; top = `tb_fp_top` |
| **Vivado xsim** | Add Sources: desain (`rtl/`) sebagai Design Sources dan `tb/` sebagai Simulation Sources; Run Simulation, top = `tb_fp_top` |
| **Verilator** (5.x) | `verilator --binary --timing --top-module tb_fp_top rtl/*.v tb/tb_fp_top.v` lalu jalankan `obj_dir/Vtb_fp_top` (belum diuji di sini) |
| **Gowin EDA** | Hanya sintesis dan RTL (Schematic Viewer); tidak ada simulator bawaan, pakai salah satu simulator di atas |

Pada tool apa pun, pola yang sama berlaku: simulasi → top `tb_fp_top`; sintesis → top `fp_top`.

## 6. Masalah umum

| Gejala | Penyebab / solusi |
|---|---|
| `Unknown module type` | Ada file `rtl/` yang belum ditambahkan |
| `top-level entity not found` | Nama top salah: simulasi `tb_fp_top`, sintesis `fp_top` |
| Sintesis protes pada `#10` atau `$display` | File testbench ikut masuk sintesis; keluarkan dari proyek sintesis |
| Waveform kosong | Di Questa jalankan `add wave -r /*` lalu `run -all`; di GTKWave, tambahkan sinyal manual |
| Peringatan `timescale` | Semua file `rtl/` sudah memakai `` `timescale 1ns/1ps ``; pastikan file gabungan tidak dipotong |
| Hasil `SALAH` pada testbench buatan sendiri | Cek di tepi turun clock (`negedge`), bukan tepat di tepi naik, agar tidak terjadi race dengan flip-flop |
