# Perbandingan implementasi ALU 8-bit pada FPGA dan ASIC

Implementasi FPGA dan ASIC menggunakan [core SystemVerilog yang sama](../librelane/src/design_alu.sv) dengan target clock 50 MHz. Hasil di bawah berasal dari build dan laporan analisis perangkat lunak.

| Aspek | FPGA iCE40HX8K CT256 | ASIC sky130A |
| --- | --- | --- |
| Sumber daya | 108 dari 7.680 logic cell | 212 sel hasil sintesis dengan luas total sel 2.379,7824 µm² |
| Timing pada target 50 MHz | Lulus menurut nextpnr. Estimasi Fmax setelah perutean 137,23 MHz | Slack setup terburuk +12,7130 ns dan slack hold terburuk +0,1203 ns. Nol pelanggaran setup dan hold |
| Daya | Estimasi daya tidak tersedia pada artefak build | Estimasi 0,190318 mW pada corner nominal 25 °C dan 1,80 V |
| Area | Utilisasi logic cell sekitar 1,41% | Luas die 7.913,64 µm² dan luas core 5.139,93 µm² |
| Keluaran | Netlist JSON, konfigurasi ASC dan bitstream BIN | Layout GDSII dengan hasil DRC dan LVS lulus |

Sumber FPGA adalah [laporan utilisasi dan timing](../fpga/README.md). Sumber ASIC adalah [laporan LibreLane](../librelane/README.md).

## Jalur kritis dan interpretasi

- **FPGA.** Estimasi jalur kritis dari [icetime](../fpga/build/03_timing_detail.rpt) adalah 7,60 ns. Laporan menunjukkan kontribusi dari sel logika dan jaringan perutean seperti *span mux* serta *local mux*. Fmax dalam tabel memakai hasil akhir [nextpnr](../fpga/build/02_pnr_timing.log). Kedua alat memberi estimasi dengan metode analisis masing-masing.
- **ASIC.** Pada corner `max_ss_100C_1v60`, [laporan OpenSTA](../librelane/55-openroad-stapostpnr/max_ss_100C_1v60/max.rpt) menelusuri jalur dari `_381_/Q` pada `op_reg[0]` melalui sel OR `_202_`, XOR `_203_` dan sel kombinasi berikutnya hingga `_361_/D`. Slack setup jalur tersebut +12,712970 ns.
- **Max slew.** Tiga corner SS mencatat masing-masing 44 pelanggaran batas waktu transisi sinyal meskipun setup dan hold terpenuhi pada target 50 MHz. Lihat [ringkasan STA per corner](../librelane/55-openroad-stapostpnr/summary.rpt).

Logic cell FPGA menggabungkan sumber daya terprogram, termasuk LUT dan register. Sel standar ASIC dihitung berdasarkan instansiasi gerbang dan register dari pustaka teknologi. Angka 108 dan 212 memakai satuan yang berbeda sehingga perbandingan area perlu membaca metrik masing-masing platform.
