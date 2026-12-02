# Penjelasan Desain

## 1. Cara kerja

Dua flip-flop D (`S1` = MSB, `S0` = LSB) membentuk counter naik 2-bit **asinkron (ripple)**. Tiap state memilih satu pasang karakter:

| State (S1 S0) | Digit kiri (puluhan) | Digit kanan (satuan) | Tampil |
|---|---|---|---|
| 00 | A | 9 | A9 |
| 01 | 6 | 5 | 65 |
| 10 | F | 1 | F1 |
| 11 | 3 | d | 3d |

"d" memakai huruf kecil karena "D" kapital identik dengan angka 0. Angka 6 memakai segmen a menyala.

**Counter asinkron** (flip-flop D, tepi naik clock). Kedua flip-flop berfungsi sebagai toggle (`D = Q'`),
tetapi hanya FF0 yang menerima clock luar. FF1 di-clock oleh `S0'` (output Q' FF0), jadi FF1 berubah
hanya saat S0 turun dari 1 ke 0.

| Flip-flop | CLK | D |
|---|---|---|
| FF0 (S0) | clock luar (NE555) | `D0 = S0'` |
| FF1 (S1) | `S0'` (Q' FF0) | `D1 = S1'` |

Tabel eksitasi:

| S1 S0 | S1⁺ S0⁺ | D1 | D0 | FF1 di-clock? |
|---|---|---|---|---|
| 00 | 01 | 1 | 1 | tidak (S0 naik) |
| 01 | 10 | 0 | 0 | ya (S0 turun) |
| 10 | 11 | 1 | 1 | tidak |
| 11 | 00 | 0 | 1 | ya |

State diagram: [`docs/state_diagram.png`](state_diagram.png).

**State perantara.** Karena Q1 berubah setelah Q0 (delay propagasi sekitar 20 ns), transisi 01→10 sempat melewati 00
dan transisi 11→00 sempat melewati 10. Pada clock sekitar 1 Hz hal ini tidak terlihat di display.
Pada clock jauh lebih cepat, tampilan bisa berkedip. Itu kelemahan counter asinkron dibanding sinkron.

## 2. Decoder (bukan BCD)

Truth table logic high (1 = segmen menyala, untuk common cathode). Urutan segmen `a b c d e f g`.

**Digit kiri**

| S1 S0 | Char | a | b | c | d | e | f | g |
|---|---|---|---|---|---|---|---|---|
| 00 | A | 1 | 1 | 1 | 0 | 1 | 1 | 1 |
| 01 | 6 | 1 | 0 | 1 | 1 | 1 | 1 | 1 |
| 10 | F | 1 | 0 | 0 | 0 | 1 | 1 | 1 |
| 11 | 3 | 1 | 1 | 1 | 1 | 0 | 0 | 1 |

**Digit kanan**

| S1 S0 | Char | a | b | c | d | e | f | g |
|---|---|---|---|---|---|---|---|---|
| 00 | 9 | 1 | 1 | 1 | 1 | 0 | 1 | 1 |
| 01 | 5 | 1 | 0 | 1 | 1 | 0 | 1 | 1 |
| 10 | 1 | 0 | 1 | 1 | 0 | 0 | 0 | 0 |
| 11 | d | 0 | 1 | 1 | 1 | 1 | 0 | 1 |

## 3. Persamaan Boolean

Hasil penyederhanaan K-Map (logic high), lalu dikomplemenkan untuk **common anode** (segmen menyala saat output LOW).
Bentuk komplemen disederhanakan dengan hukum De Morgan, sehingga tidak perlu gate inverter tambahan.

**Digit kiri** (`decoder_tens.v`)

| Seg | Logic high (K-Map) | Common anode (dipakai di Verilog) |
|---|---|---|
| a | 1 | 0 |
| b | S1'·S0' + S1·S0 | S1 ⊕ S0 |
| c | S1' + S0 | S1·S0' |
| d | S0 | S0' |
| e | S1' + S0' | S1·S0 |
| f | S1' + S0' | S1·S0 |
| g | 1 | 0 |

**Digit kanan** (`decoder_ones.v`)

| Seg | Logic high (K-Map) | Common anode (dipakai di Verilog) |
|---|---|---|
| a | S1' | S1 |
| b | S1 + S0' | S1'·S0 |
| c | 1 | 0 |
| d | S1' + S0 | S1·S0' |
| e | S1·S0 | S1' + S0' = (S1·S0)' |
| f | S1' | S1 |
| g | S1' + S0 | S1·S0' |

Keluaran `seg[6:0] = {a,b,c,d,e,f,g}` bersifat **aktif LOW**: `0` = segmen menyala.

## 4. Hubungan dengan hardware solder

| Bagian Verilog | Komponen |
|---|---|
| `dff_hc74` × 2 (`counter2bit`) | 74HC74 (dual D flip-flop); PRE ke +5 V, CLR = `clr_n` |
| Kabel counter | pin 6 (1Q̄) → pin 2 (1D) dan pin 11 (2CLK); pin 8 (2Q̄) → pin 12 (2D); pin 3 (1CLK) ← output NE555 |
| XOR di `decoder_tens` (segmen b) | 74LS86 (counter tidak memakai gate) |
| AND di decoder | 74LS08 |
| NAND (`e` digit kanan) | 74LS00 |
| clock pada `fp_top` | NE555 (komponen analog, jadi menjadi input `clk`) |
| `decoder_*` → `seg` | Display 7-segment common anode lewat resistor |

Di rangkaian solder, tiap segmen memakai gate sendiri supaya arus satu output gate tidak melebihi batas IC.
Pada sintesis, gate dengan fungsi sama digabung, sehingga jumlah gate decoder di diagram lebih sedikit
daripada di PCB. Dua NOT di diagram sintesis (`D = Q'`) tidak dibuat sebagai gate di PCB, karena flip-flop
sudah punya output Q̄. Keduanya setara secara logika.

## 5. Clock dan reset

- Hardware: clock dari NE555 (frekuensi diatur potensiometer, sekitar 0,3 – 6 Hz).
- `clr_n` aktif LOW, asinkron. Tanpa reset, state awal saat dinyalakan acak, lalu counter berjalan normal.
- `clk_div.v` hanya untuk versi FPGA: `f_out = f_in / (2 × DIV)`. Contoh: 50 MHz dengan `DIV = 25_000_000` menghasilkan 1 Hz.
