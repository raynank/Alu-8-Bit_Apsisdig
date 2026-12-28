# Implementasi ASIC ALU 8-bit

Run RUN_2026-12-15_03-44-09 menggunakan LibreLane 3.0.17, PDK sky130A dan pustaka sky130_fd_sc_hd. [Konfigurasi](config.json) menggunakan [RTL implementasi](src/design_alu.sv) dengan periode 20 ns dan target utilisasi awal 45%. RTL ini mendefinisikan modul yang sama dengan [RTL simulasi](../src/design.sv). Pilih satu file saat kompilasi.

| Tahap | Hasil |
|---|---|
| [Sintesis Yosys](06-yosys-synthesis/reports/stat.rpt) | 212 sel dengan luas 2.379,7824 µm² |
| [Implementasi fisik](final/metrics.csv) | 347 standard cell dan 591 fill cell, total 938 instance |
| [Timing akhir](55-openroad-stapostpnr/summary.rpt) | Slack setup terburuk +12,7130 ns dan hold +0,1203 ns. Nol pelanggaran setup dan hold. Masing-masing dari tiga corner SS mencatat 44 pelanggaran max slew. |
| [Daya nominal TT, 25 derajat C, 1,80 V](55-openroad-stapostpnr/nom_tt_025C_1v80/power.rpt) | Estimasi total 0,190318 mW |
| [Verifikasi fisik](76-misc-reportmanufacturability/manufacturability.rpt) | DRC, LVS dan antena lulus |

[Laporan sembilan corner](55-openroad-stapostpnr/) mencakup daya, clock, pemeriksaan batas listrik serta jalur setup dan hold. [Log flow](flow.log) mencatat urutan proses. [Konfigurasi lengkap](resolved.json) menyimpan parameter run.

## Layout akhir

Dimensi die 83,76 x 94,48 µm. [GDSII](final/gds/design_alu.gds) dan [DEF](final/def/design_alu.def) tersedia bersama [hasil akhir lainnya](final/).

![Layout ALU](final/render/design_alu.png)
