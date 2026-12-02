# Tabel dan Persamaan (bahan laporan)

Urutan state: 00 → 01 → 10 → 11 → 00. S1 = MSB, S0 = LSB. Display common anode (segmen menyala saat output LOW).

## 3.1 Counter asinkron (2 flip-flop D, 74HC74)

| Flip-flop | CLK | D |
|---|---|---|
| FF0 (S0) | clock NE555 | D0 = S0' |
| FF1 (S1) | S0' (Q' FF0) | D1 = S1' |

Tabel eksitasi (D = Q⁺ untuk flip-flop D):

| S1 S0 | S1⁺ S0⁺ | D1 | D0 | FF1 di-clock? |
|---|---|---|---|---|
| 00 | 01 | 1 | 1 | tidak (S0 naik) |
| 01 | 10 | 0 | 0 | ya (S0 turun) |
| 10 | 11 | 1 | 1 | tidak |
| 11 | 00 | 0 | 1 | ya |

Kabel 74HC74: pin 6 → pin 2 dan pin 11; pin 8 → pin 12; pin 3 ← NE555; PRE (4, 10) ke +5 V; CLR (1, 13) ke reset/+5 V.

## 3.2 Truth table decoder (logic high, 1 = segmen menyala)

Digit kiri:

| S1 S0 | Char | a | b | c | d | e | f | g |
|---|---|---|---|---|---|---|---|---|
| 00 | A | 1 | 1 | 1 | 0 | 1 | 1 | 1 |
| 01 | 6 | 1 | 0 | 1 | 1 | 1 | 1 | 1 |
| 10 | F | 1 | 0 | 0 | 0 | 1 | 1 | 1 |
| 11 | 3 | 1 | 1 | 1 | 1 | 0 | 0 | 1 |

Digit kanan:

| S1 S0 | Char | a | b | c | d | e | f | g |
|---|---|---|---|---|---|---|---|---|
| 00 | 9 | 1 | 1 | 1 | 1 | 0 | 1 | 1 |
| 01 | 5 | 1 | 0 | 1 | 1 | 0 | 1 | 1 |
| 10 | 1 | 0 | 1 | 1 | 0 | 0 | 0 | 0 |
| 11 | d | 0 | 1 | 1 | 1 | 1 | 0 | 1 |

## 3.3 Persamaan (K-Map logic high, lalu komplemen untuk common anode)

Digit kiri:

| Seg | Logic high (K-Map) | Common anode (dipakai) |
|---|---|---|
| a | 1 | 0 |
| b | S1'S0' + S1S0 | S1 ⊕ S0 |
| c | S1' + S0 | S1·S0' |
| d | S0 | S0' |
| e | S1' + S0' | S1·S0 |
| f | S1' + S0' | S1·S0 |
| g | 1 | 0 |

Digit kanan:

| Seg | Logic high (K-Map) | Common anode (dipakai) |
|---|---|---|
| a | S1' | S1 |
| b | S1 + S0' | S1'·S0 |
| c | 1 | 0 |
| d | S1' + S0 | S1·S0' |
| e | S1·S0 | (S1·S0)' |
| f | S1' | S1 |
| g | S1' + S0 | S1·S0' |

## 3.4 Gate yang dipakai di PCB

| Gate | Jumlah | IC |
|---|---|---|
| XOR | 1 | 74LS86 |
| AND | 6 | 2 × 74LS08 |
| NAND | 1 | 74LS00 |
| D flip-flop | 2 | 1 × 74HC74 |
