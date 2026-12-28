# Implementasi FPGA iCE40HX8K CT256

[Wrapper](top_fpga.sv) menghubungkan [core ALU](../librelane/src/design_alu.sv) dengan 35 pin pada [constraint PCF](alu_board.pcf). Target clock 50 MHz setara dengan periode 20 ns.

| Tahap | Hasil |
|---|---|
| [Sintesis Yosys](build/01_synthesis.log) | 84 LUT4, 34 flip-flop dan 8 carry |
| [Utilisasi](build/02_utilization_timing.json) | 108 dari 7.680 logic cell, 0 dari 32 blok RAM, 35 I/O dan 3 global buffer |
| [Timing setelah routing](build/02_pnr_timing.log) | nextpnr memperkirakan Fmax 137,23 MHz dan menyatakan target 50 MHz terpenuhi |
| [Analisis icetime](build/03_timing_detail.rpt) | Estimasi jalur kritis 7,60 ns atau 131,50 MHz |

Keluaran implementasi mencakup [netlist](build/alu_fpga.json), [konfigurasi ASC](build/alu_fpga.asc) dan [bitstream](build/alu_fpga.bin). Pengujian pada board fisik belum terdokumentasi. Penyesuaian ketentuan demo fisik menunggu konfirmasi dosen.
