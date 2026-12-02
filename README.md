# Decoder 7-Segment Berbasis Counter 2-Bit Flip-Flop (A9, 65, F1, 3D)

Final Project Praktikum Rangkaian Digital Gasal 2026/2027 (Skenario III).
Counter 2-bit **asinkron (ripple)** dari D flip-flop menggerakkan dua decoder 7-segment (bukan BCD),
sehingga dua display (common anode, aktif LOW) menampilkan urutan berulang **A9 → 65 → F1 → 3D → A9 …**

README ini adalah **panduan dari nol memakai Quartus Prime Lite**, dengan urutan kerja:

```
 LANGKAH 1            LANGKAH 2              LANGKAH 3
 Verilog      ───►    RTL / Sintesis  ───►   Testbench (simulasi)
 (menulis desain)     (gambar rangkaian)     (membuktikan benar)
 folder rtl/          RTL Viewer             folder tb/
```

> **Catatan kejujuran.** Simulasi dan sintesis di repo ini sudah diuji dengan Icarus Verilog dan Yosys.
> Langkah-langkah **Quartus** di bawah mengikuti alur standar Quartus Prime Lite, tetapi **belum diuji langsung**
> (Quartus tidak tersedia di tempat panduan ini dibuat). Nama menu bisa sedikit berbeda antar versi. Kalau ada yang
> berbeda, ikuti pesan di layar dan bandingkan dengan hasil yang diharapkan di tiap langkah.

## Daftar isi

0. [Persiapan](#0-persiapan)
1. [Langkah 1: Verilog (menulis desain)](#1-langkah-1-verilog-menulis-desain)
2. [Langkah 2: RTL dan sintesis](#2-langkah-2-rtl-dan-sintesis)
3. [Langkah 3: Testbench dan simulasi](#3-langkah-3-testbench-dan-simulasi)
4. [Kalau tidak memakai Quartus](#4-kalau-tidak-memakai-quartus)
5. [Isi repo dan bahan laporan](#5-isi-repo-dan-bahan-laporan)
6. [Masalah yang sering muncul](#6-masalah-yang-sering-muncul)

---

## 0. Persiapan

### 0.1 Ambil isi repo

```bash
git clone https://github.com/Fulie25/TestV.git
cd TestV
git checkout verilog-fp        # branch berisi desain terbaru
```

Atau unduh ZIP dari GitHub (pilih branch `verilog-fp`) lalu ekstrak. Di bawah ini, **root repo** berarti folder
yang berisi `rtl/`, `tb/`, dan `README.md` ini.

### 0.2 Pasang Quartus Prime Lite

1. Buka situs unduhan software Intel/Altera FPGA (cari "Quartus Prime Lite Edition download"), masuk dengan akun gratis.
2. Unduh paket **Quartus Prime Lite**. Saat memilih komponen, centang:
   - **Quartus Prime (includes Nios II EDS)** atau yang setara,
   - **Questa - Intel FPGA Edition (includes Starter Edition)**: ini simulator untuk Langkah 3,
   - **Device support**: cukup satu keluarga kecil (misalnya MAX 10 atau Cyclone IV). Device hanya dipilih karena Quartus
     mewajibkannya, tidak berpengaruh pada Verilog dan RTL kita.
3. Pasang dengan pengaturan bawaan. Di Windows pastikan ruang disk cukup (beberapa GB).

### 0.3 Lisensi Questa (gratis, wajib untuk simulasi)

Questa Intel FPGA **Starter Edition** gratis, tetapi membutuhkan file lisensi gratis. Menurut dokumentasi Intel,
kompilasi tidak butuh lisensi, tetapi elaborasi dan simulasi butuh. Tanpa lisensi, Langkah 1 dan 2 tetap bisa
dikerjakan, hanya Langkah 3 yang terhenti.

1. Buka **Intel FPGA Self-Service Licensing Center (SSLC)** dan masuk dengan akun yang sama.
2. Pilih tab **Sign up for Evaluation or Free License**, lalu pilih **Questa Intel FPGA Starter Edition (SW-QUESTA)**.
3. Daftarkan komputer (SSLC meminta *NIC ID*, yaitu alamat MAC kartu jaringan; Windows: perintah `ipconfig /all`, Linux: `ip link`).
4. Unduh file `license.dat` yang dikirim, simpan di folder tetap (misalnya `C:\intelFPGA\license\license.dat`).
5. Beri tahu Quartus: **Tools → License Setup**, isi **License file** dengan path itu. Alternatif: buat variabel
   lingkungan `LM_LICENSE_FILE` berisi path file tersebut, lalu restart Quartus.

Sumber: [Intel: Simulator Versions and Licensing](https://www.intel.com/content/www/us/en/docs/programmable/730191/25-1/simulator-versions-and-licensing.html),
[Intel FPGA Software Installation and Licensing](https://www.intel.com/content/www/us/en/docs/programmable/683472/24-2/and-software-license.html).

---

## 1. Langkah 1: Verilog (menulis desain)

Semua kode desain ada di folder [`rtl/`](rtl). Folder ini **hanya berisi rangkaian**, tidak ada testbench.

### 1.1 Gambaran modul

```
fp_top                      ← modul paling atas (top)
 ├─ counter2bit  (u_cnt)    ← counter 2-bit asinkron
 │   ├─ dff_hc74 (ff0)      ← flip-flop D, bit S0 (LSB)
 │   └─ dff_hc74 (ff1)      ← flip-flop D, bit S1 (MSB)
 ├─ decoder_tens (u_tens)   ← digit kiri : A, 6, F, 3
 └─ decoder_ones (u_ones)   ← digit kanan: 9, 5, 1, d
```

| State (S1 S0) | Digit kiri | Digit kanan | Tampil |
|---|---|---|---|
| 00 | A | 9 | A9 |
| 01 | 6 | 5 | 65 |
| 10 | F | 1 | F1 |
| 11 | 3 | d | 3d |

### 1.2 Urutan menulis (dari modul terkecil ke terbesar)

Verilog dibaca seperti rangkaian: modul kecil dibuat dulu, lalu dirangkai oleh modul yang lebih besar.
Kata kunci yang dipakai di repo ini: `module ... endmodule` (satu blok rangkaian), `input`/`output` (kaki),
`wire` (kabel), `assign` (gate/ persamaan logika), `always @(...)` (elemen memori seperti flip-flop).

**(a) `dff_hc74.v` : 1 flip-flop D**

```verilog
module dff_hc74 (input wire clk, input wire clr_n, input wire d,
                 output reg q, output wire qn);
    always @(posedge clk or negedge clr_n) begin
        if (!clr_n) q <= 1'b0;     // CLR aktif LOW: q langsung 0
        else        q <= d;        // tepi naik clock: q mengambil nilai d
    end
    assign qn = ~q;                // output Q' (kaki Q-bar di 74HC74)
endmodule
```

**(b) `counter2bit.v` : counter asinkron (ripple)**

```verilog
wire d0 = s0n;                     // FF0: D0 = S0'  (toggle tiap clock)
wire d1 = s1n;                     // FF1: D1 = S1'  (toggle)
dff_hc74 ff0 (.clk(clk),  .clr_n(clr_n), .d(d0), .q(s0), .qn(s0n));
dff_hc74 ff1 (.clk(s0n),  .clr_n(clr_n), .d(d1), .q(s1), .qn(s1n));
```

Inilah yang membuat counter **asinkron**: clock FF0 berasal dari luar (NE555), sedangkan clock FF1 berasal dari
**output Q' FF0** (`s0n`), bukan dari clock yang sama. FF1 hanya berubah saat S0 turun dari 1 ke 0.
Urutannya 00 → 01 → 10 → 11 → 00. Tidak ada gate di counter.

**(c) `decoder_tens.v` dan `decoder_ones.v` : decoder bukan BCD**

Output `seg[6:0] = {a,b,c,d,e,f,g}` bersifat aktif LOW (`0` = segmen menyala, display common anode).
Persamaannya hasil K-Map logic high yang dikomplemenkan:

| Seg | Digit kiri | Digit kanan |
|---|---|---|
| a | 0 | S1 |
| b | S1 ⊕ S0 | S1'·S0 |
| c | S1·S0' | 0 |
| d | S0' | S1·S0' |
| e | S1·S0 | (S1·S0)' |
| f | S1·S0 | S1 |
| g | 0 | S1·S0' |

Contoh potongan `decoder_tens.v`: `wire b = s1 ^ s0;` lalu `assign seg = {a, b, c, d, e, f, g};`.

**(d) `fp_top.v` : merangkai semuanya.** Satu counter, dua decoder, semuanya memakai `s1` dan `s0` yang sama.

Penjelasan lengkap (tabel kebenaran, tabel eksitasi, kaitan dengan komponen solder) ada di [`docs/DESAIN.md`](docs/DESAIN.md).

### 1.3 Buat proyek di Quartus

1. Jalankan Quartus. **File → New Project Wizard → Next**.
2. **Directory, Name, Top-Level Entity**:
   - Working directory: buat folder baru `quartus` di dalam root repo (misalnya `TestV/quartus`).
     Folder hasil kerja Quartus (`db/`, `output_files/`, dst.) sudah diabaikan oleh `.gitignore`.
   - Name of the project: `fp_top`
   - Top-level entity: `fp_top` (harus sama persis dengan nama modul top)
3. **Project Type**: Empty project.
4. **Add Files**: tambahkan kelima file ini dari folder `rtl/` (**jangan** menambahkan file dari `tb/`):

   `rtl/dff_hc74.v`, `rtl/counter2bit.v`, `rtl/decoder_tens.v`, `rtl/decoder_ones.v`, `rtl/fp_top.v`

   (tombol `...` lalu pilih file; path akan berbentuk `../rtl/...`).
5. **Family, Device & Board Settings**: pilih keluarga dan device apa saja yang tersedia (lihat 0.2).
6. **EDA Tool Settings**: di baris **Simulation** pilih **Questa Intel FPGA**, Format **Verilog HDL**.
   (Boleh dikosongkan dan diatur nanti di Langkah 3.)
7. **Finish**.

### 1.4 Periksa sintaks (Analysis & Elaboration)

1. **Processing → Start → Start Analysis & Elaboration**.
2. Lihat panel **Messages** di bawah. Hasil yang benar: **0 errors**. Beberapa *warning* ringan boleh muncul.
3. Kalau ada error (teks merah), klik dua kali pesan itu untuk melompat ke baris yang salah.

Sampai di sini Langkah 1 selesai: Verilog sudah dibaca Quartus tanpa error.

---

## 2. Langkah 2: RTL dan sintesis

**RTL** adalah gambar rangkaian yang dibentuk Quartus langsung dari kode Verilog, berisi blok flip-flop, gate, dan kabel.
Ini bahan untuk bab sintesis RTL di laporan.

### 2.1 Buka RTL Viewer

1. Pastikan Analysis & Elaboration (1.4) sudah sukses.
2. **Tools → Netlist Viewers → RTL Viewer**.
3. Muncul gambar `fp_top`. Klik dua kali blok `u_cnt` (counter) untuk membuka isinya.

### 2.2 Apa yang harus terlihat

| Bagian | Yang diharapkan |
|---|---|
| `fp_top` | tiga blok: `u_cnt`, `u_tens`, `u_ones`; input `clk`, `clr_n`; output `seg_tens[6:0]`, `seg_ones[6:0]`, `s1`, `s0` |
| `u_cnt` | dua flip-flop D (`ff0`, `ff1`); **keluaran `qn` FF0 masuk ke `d` FF0 dan ke `clk` FF1**; `qn` FF1 masuk ke `d` FF1; `clr_n` masuk ke kedua flip-flop |
| `u_tens`, `u_ones` | gate sesuai persamaan di 1.2(c); input hanya `s1` dan `s0` |

Gambar pembanding hasil Yosys ada di folder [`laporan/`](laporan): `5a_rtl_fp_top.png`, `5b_rtl_counter_asinkron.png`
(lihat bahwa clock FF1 berasal dari `s0n`), dan `5c_rtl_gate_level.png`.

### 2.3 Sintesis (opsional di Quartus)

1. **Processing → Start → Start Analysis & Synthesis**.
2. **Tools → Netlist Viewers → Technology Map Viewer (Post-Mapping)** untuk melihat hasil setelah dipetakan.

Perlu diketahui: Quartus memetakan logika ke **LUT** milik FPGA, bukan ke gate 74LS, jadi jumlah gate tidak bisa dibaca dari sini.
Untuk **jumlah gate dan gambar tingkat gate** (bahan laporan), pakai Yosys (bagian 4), yang hasilnya sudah ada di
[`synthesis/output/`](synthesis/output): **2 flip-flop + 7 cell** (1 XOR, 3 AND, 1 NAND, 2 NOT). Kedua NOT adalah
`D = Q'`, yang di rangkaian solder cukup memakai kaki Q̄ 74HC74. Kalau Quartus menampilkan peringatan bahwa clock berasal
dari output register, itu wajar untuk counter asinkron.

### 2.4 Simpan untuk laporan

Gunakan tombol zoom di RTL Viewer sampai seluruh rangkaian terlihat, lalu ambil screenshot `fp_top` dan isi `u_cnt`.

---

## 3. Langkah 3: Testbench dan simulasi

**Testbench** adalah kode Verilog yang bukan rangkaian. Ia menyalakan clock, mengatur reset, lalu memeriksa keluaran
rangkaian secara otomatis. Karena itu file ini ada di folder terpisah, [`tb/tb_fp_top.v`](tb/tb_fp_top.v), dan **tidak boleh disintesis**.

### 3.1 Apa yang dilakukan `tb_fp_top.v`

| Bagian | Fungsi |
|---|---|
| `fp_top dut (...)` | memasang rangkaian yang diuji (*device under test*) |
| `always #10 clk = ~clk;` | membuat clock periode 20 ns (di hardware: NE555, sekitar 1 Hz) |
| `exp_tens`, `exp_ones` | tabel pola segmen yang seharusnya untuk A9, 65, F1, 3D |
| `cek(...)` | membandingkan state dan pola segmen dengan yang diharapkan, mencetak `OK` atau `SALAH` |
| pengecekan di tepi turun clock | agar tidak terjadi *race* dengan tepi naik |
| uji reset | saat `clr_n = 0` tampilan harus A9, dan tarikan `clr_n` rendah di tengah siklus mengembalikan ke A9 |
| uji asinkron | clock FF1 harus sama dengan `s0n`, dan `s1` hanya boleh berubah saat `s0` turun |

Hasil akhirnya satu baris: `HASIL: SEMUA BENAR (A9 -> 65 -> F1 -> 3D -> A9)`.

### 3.2 Siapkan simulator di Quartus (NativeLink)

**a. Beri tahu Quartus lokasi Questa**

1. **Tools → Options → General → EDA Tool Options**.
2. Isi **Questa Intel FPGA** dengan folder yang berisi `vsim` (`vsim.exe` di Windows), biasanya di dalam folder
   instalasi, mis. `C:\intelFPGA_lite\<versi>\questa_fse\win64` (Linux: `.../questa_fse/linux_x86_64`).
   Nama folder bisa `questa_fse` atau `questa_fe` tergantung paket.

**b. Pilih simulator**

1. **Assignments → Settings → EDA Tool Settings → Simulation**.
2. **Tool name**: `Questa Intel FPGA`, **Format for output netlist**: `Verilog HDL`.

**c. Tambahkan testbench**

1. Di halaman yang sama, bagian **NativeLink settings**, pilih **Compile test bench**, lalu klik **Test Benches...**.
2. **New...** dan isi:
   - Test bench name: `tb_fp_top`
   - Top level module in test bench: `tb_fp_top`
   - **Simulation period**: pilih *Run simulation until all vector stimuli are used*
     (testbench berhenti sendiri dengan `$finish`)
   - **File name**: tambahkan `../tb/tb_fp_top.v` (tombol **Add**)
3. **OK** di semua jendela sampai kembali ke Quartus.

### 3.3 Jalankan simulasi

1. Pastikan Analysis & Elaboration sudah sukses (1.4).
2. **Tools → Run Simulation Tool → RTL Simulation**.
3. Jendela Questa terbuka dan menjalankan simulasi sendiri. Kalau muncul pesan lisensi, kembali ke 0.3.

### 3.4 Baca hasilnya

**Di jendela Transcript** harus muncul baris seperti ini (waktu di depan bisa berbeda; urutan A9 → 65 → F1 → 3D lalu berulang):

```
[40 ns] OK  state=00  tampil=A9  tens=0001000  ones=0000100
[60 ns] OK  state=01  tampil=65  tens=0100000  ones=0100100
[80 ns] OK  state=10  tampil=F1  tens=0111000  ones=1001111
[100 ns] OK  state=11  tampil=3D  tens=0000110  ones=1000010
...
HASIL: SEMUA BENAR (A9 -> 65 -> F1 -> 3D -> A9)
```

Contoh lengkap ada di [`sim/hasil_contoh/hasil_fp_top.txt`](sim/hasil_contoh/hasil_fp_top.txt). Kalau ada baris `SALAH ...`, ada yang
tidak cocok: baca pesannya, lalu periksa modul yang sesuai (urutan state di `counter2bit.v`, pola segmen di `decoder_*.v`).

**Di jendela Wave** (kalau kosong, di jendela Objects klik kanan sinyal → **Add Wave**; atau di Transcript ketik `do sim/sim_questa.do` dari root repo):

| Sinyal | Yang harus terlihat |
|---|---|
| `clk` | gelombang kotak periode 20 ns |
| `s0` | berganti setiap tepi naik `clk` |
| `s1` | berganti setiap dua kali `s0` berganti, yaitu saat `s0` turun |
| `seg_tens`, `seg_ones` | berubah mengikuti `s1 s0` (atur radix ke Binary) |

Klik **Zoom Full** (ikon kaca pembesar) lalu screenshot untuk laporan. Contoh gambar: [`laporan/6_waveform.png`](laporan/6_waveform.png).
Di waveform, `s1` berubah sedikit setelah `s0` turun (ripple). Itulah ciri counter asinkron.

### 3.5 Cara B: langsung di Questa (kalau NativeLink bermasalah)

1. Buka **Questa Intel FPGA** dari Start menu.
2. **File → Change Directory**, pilih **root repo**.
3. Di jendela Transcript ketik: `do sim/sim_questa.do`

Skrip itu mengompilasi semua file `rtl/` dan `tb/tb_fp_top.v`, menjalankan simulasi, dan menampilkan sinyal di Wave.

---

## 4. Kalau tidak memakai Quartus

Tanpa Quartus, semua langkah di atas bisa dijalankan dengan alat gratis (sudah diuji):

```bash
# Linux:  sudo apt install iverilog gtkwave yosys graphviz     macOS: brew install icarus-verilog gtkwave yosys graphviz
bash sim/run_iverilog.sh        # Langkah 3: simulasi -> "LULUS: semua testbench benar"
bash synthesis/run_yosys.sh     # Langkah 2: RTL + gate  -> gambar .svg di synthesis/output/
# atau: make sim | make synth | make all
```

Buka waveform: `gtkwave sim/output/tb_fp_top.vcd`. Panduan untuk alat lain (Questa langsung, EDA Playground, Vivado xsim, Verilator,
Sandbox Chip Merah Putih by Peruri) ada di [`docs/PANDUAN_MENJALANKAN.md`](docs/PANDUAN_MENJALANKAN.md).

Aturan yang sama berlaku di semua alat:
- **Simulasi**: top = `tb_fp_top`, file = semua di `rtl/` + `tb/tb_fp_top.v`.
- **Sintesis / RTL**: top = `fp_top`, file = hanya yang di `rtl/`.

---

## 5. Isi repo dan bahan laporan

| Folder | Isi |
|---|---|
| [`rtl/`](rtl) | **Verilog** desain: `dff_hc74.v`, `counter2bit.v`, `decoder_tens.v`, `decoder_ones.v`, `fp_top.v` |
| [`tb/`](tb) | **Testbench**: `tb_fp_top.v` |
| [`synthesis/`](synthesis) | **Sintesis RTL** dengan Yosys: skrip dan hasil di `synthesis/output/` (diagram RTL, diagram gate, netlist, jumlah gate) |
| [`sim/`](sim) | Skrip simulasi (`run_iverilog.sh`, `sim_questa.do`) dan contoh hasil |
| [`sandbox/`](sandbox) | `fp_all_in_one.v`: desain + testbench dalam satu file untuk editor web satu-file |
| [`laporan/`](laporan) | Bahan minimum laporan: state diagram, K-Map, tabel, skema, gambar RTL, hasil simulasi |
| [`docs/`](docs) | [`DESAIN.md`](docs/DESAIN.md) (penjelasan rangkaian), [`PANDUAN_MENJALANKAN.md`](docs/PANDUAN_MENJALANKAN.md) (alat lain) |

Yang perlu dimasukkan ke laporan dari panduan ini: potongan kode (bab Verilog), screenshot RTL Viewer (bab RTL),
dan log serta waveform simulasi (bab testbench).

---

## 6. Masalah yang sering muncul

| Gejala | Penyebab dan cara mengatasi |
|---|---|
| `Top-level design entity "fp_top" is undefined` | Nama top-level di proyek tidak sama dengan nama modul, atau `fp_top.v` belum ditambahkan. Cek **Assignments → Settings → General → Top-level entity**. |
| `Can't find module counter2bit` (atau modul lain) | File modul itu belum ditambahkan. **Project → Add/Remove Files in Project**, tambahkan kelima file `rtl/`. |
| Error pada file di `tb/` saat Analysis | File `tb/` tidak boleh masuk daftar file proyek. Hapus dari **Add/Remove Files**; testbench hanya didaftarkan lewat NativeLink (3.2c). |
| Simulasi tidak mau mulai / pesan lisensi | Lisensi Questa belum terpasang (0.3), atau path Questa di 3.2a salah (harus folder berisi `vsim`). |
| `Unable to locate ... questa` atau tool tidak ditemukan | Path di **Tools → Options → EDA Tool Options** belum diisi atau menunjuk folder yang salah. |
| Wave kosong | Tambahkan sinyal manual (klik kanan di Objects → Add Wave) lalu `run -all`; atau jalankan `do sim/sim_questa.do`. |
| Transcript tidak mencetak apa pun | Pastikan top simulasi `tb_fp_top` (bukan `fp_top`), dan **Simulation period** diatur sampai `$finish`. |
| `do sim/sim_questa.do` tidak ditemukan | Folder kerja Questa bukan root repo. Ulangi **File → Change Directory** (3.5). |
| Tampilan A9 tidak muncul saat awal | Normal di hardware: tanpa reset, state awal acak saat dinyalakan. Di simulasi, `clr_n = 0` di awal memaksa A9. |
| `S1` berubah sedikit setelah `S0` | Bukan kesalahan. Ini sifat counter asinkron (delay propagasi flip-flop). |
