# Bahan Minimum untuk Laporan

Folder ini berisi hal minimum yang dibutuhkan laporan. Semuanya dihasilkan dari kode di `rtl/`, `tb/`, dan `synthesis/`.
Counter yang dipakai adalah **asinkron (ripple)**, 2 flip-flop D 74HC74.

| Bab laporan | File | Isi |
|---|---|---|
| State diagram | `1_state_diagram.png` | 4 state, urutan A9 → 65 → F1 → 3d |
| K-Map | `2_kmap_logic_high.pdf` | 14 K-Map segmen (logic high, lalu dikomplemen untuk common anode) |
| Truth table, tabel eksitasi, persamaan | `3_tabel_dan_persamaan.md` | Counter, decoder, persamaan, jumlah gate |
| Skema rangkaian | `4_skema_power_clock.pdf` | Power supply LM7805 dan clock NE555 |
| Sintesis RTL | `5a_rtl_fp_top` (.svg/.png), `5b_rtl_counter_asinkron`, `5c_rtl_gate_level` | Diagram RTL top, counter, dan gate dasar |
| Hasil simulasi | `6_hasil_simulasi.txt`, `6_waveform.png` | Log testbench (self-checking) dan waveform |

## Yang belum ada di folder ini (harus dibuat kelompok)

- Skema lengkap seluruh rangkaian (counter + decoder + display) dan layout perf board.
- Foto/video breadboard dan solder, serta video simulasi (syarat upload FP).
- Logbook dan hasil asistensi.
- Simulasi Tinkercad.

## Catatan

- File 5 dan 6 adalah salinan dari `synthesis/output/` dan `sim/output/`. Jalankan `make all` dari root repo untuk membuat ulang, lalu salin.
- Pada `2_kmap_logic_high.pdf` K-Map berupa logic high. Sebutkan di laporan bahwa output dikomplemen karena display common anode.
- Counter asinkron punya state perantara singkat (sekitar 20 ns) pada transisi 01→10 dan 11→00. Tidak terlihat pada clock 1 Hz. Lihat `docs/DESAIN.md`.
