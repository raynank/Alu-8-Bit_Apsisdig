# ALU 8-bit dengan flag Z, C, N dan V

Tubes Aplikasi Sistem Digital · ACK3DAB3

Ruang lingkup tubes mencakup simulasi fungsional ALU dan analisis hasil implementasi FPGA serta ASIC melalui perangkat lunak.

## Laporan dan presentasi

- [Laporan tubes ALU 8-bit (PDF)](docs/Laporan-ALU-8bit.pdf)
- [Slide presentasi dalam PDF](docs/Presentasi-ALU-8bit-Final.pdf)
- [Video presentasi di YouTube](https://www.youtube.com/watch?v=ZVAVhX4T8Cw)

ALU menerima dua operand 8-bit dan satu opcode 3-bit. Pengendali empat state mengatur penyimpanan masukan dan pembaruan hasil. Saat `done=1`, keluaran memuat hasil 8-bit dan empat flag. Target periode clock 20 ns setara dengan 50 MHz.

| Kebutuhan | Berkas dan bukti |
|---|---|
| Simulasi Raynan di EDA Playground | [Design](src/design.sv) · [Testbench](tb/testbench.sv) · [8 vektor](tb/test_vectors.txt) · [Model Python](tb/goldenmodel.py) |
| Hasil delapan operasi | [Log 8/8 PASS](tb/logs/log_pass.txt) · [Waveform 0–820 ns](tb/waveforms/alu_waveform_8_opcode.vcd) |
| Lint RTL | [Log Verilator](tb/logs/lint_verilator.txt) |
| Rancangan | [Diagram blok](docs/diagram/Diagram_Blok_ALU_8bit.png) · [Diagram FSM](docs/diagram/Diagram_FSM_ALU_8bit.png) · [Sumber Draw.io](docs/diagram/Diagram_ALU_8bit.drawio) |
| Implementasi FPGA | [Sintesis, utilisasi, timing dan bitstream](fpga/README.md) |
| Implementasi ASIC | [Konfigurasi, layout, timing, daya dan verifikasi fisik](librelane/README.md) |
| Perbandingan FPGA dan ASIC | [Ringkasan sumber daya, timing, daya dan area](docs/perbandingan-fpga-asic.md) |

## Pembagian tugas

| Anggota | Tanggung jawab |
|---|---|
| Raynan | Desain RTL, golden model, simulasi delapan opcode dan diagram |
| Zia | Implementasi LibreLane dan analisis hasil ASIC |
| Iki | Laporan, slide, integrasi bukti dan [pernyataan penggunaan AI](docs/penggunaan_ai.md) |

## Menjalankan simulasi 8 opcode

1. Pilih SystemVerilog dan Icarus Verilog di EDA Playground. Tempel isi `src/design.sv` ke **Design** dan `tb/testbench.sv` ke **Testbench**.
2. Tambahkan tab bernama `test_vectors.txt` di sisi Testbench dan salin delapan baris dari `tb/test_vectors.txt`. Urutannya `A B opcode result flags` dalam heksadesimal.
3. Aktifkan **Open EPWave after run** dan klik **Run**. Hasil yang diharapkan ialah delapan baris PASS diikuti `8/8 PASS`. Testbench menghasilkan `alu_waveform.vcd`. Salinan bukti di repositori bernama `alu_waveform_8_opcode.vcd`.
4. Di EPWave, pilih `clk`, `reset`, `start`, `done`, `result`, `flags` serta `dut.state`, `dut.a_reg`, `dut.b_reg`, `dut.op_reg`. Pada **95 ns** terlihat `state=3`, `done=1`, operand 5 dan 3, hasil 8 dan `flags=0000`. Setelah LOAD, testbench mengubah masukan luar untuk menguji register.

Untuk membuat ulang acuan, jalankan `python tb/goldenmodel.py` dari akar repositori. Bandingkan delapan baris hasil di `tb/test_vectors_8_opcode.txt` dengan `tb/test_vectors.txt`. Nama file masukan simulator mengikuti `$fopen` di testbench.

| Opcode | Operasi | A | B | Hasil | ZCNV | Awal DONE |
|---|---|---:|---:|---:|---|---:|
| 000 | ADD | 5 | 3 | 8 | 0000 | 90 ns |
| 001 | SUB | 128 | 1 | 127 | 0101 | 190 ns |
| 010 | AND | 240 | 15 | 0 | 1000 | 290 ns |
| 011 | OR | 12 | 10 | 14 | 0000 | 390 ns |
| 100 | XOR | 12 | 10 | 6 | 0000 | 490 ns |
| 101 | NOT A | 0 | 0 | 255 | 0010 | 590 ns |
| 110 | SHL A | 128 | 0 | 0 | 1100 | 690 ns |
| 111 | SHR A logis | 5 | 0 | 2 | 0100 | 790 ns |

Tabel memakai desimal untuk operand dan hasil. Z menandai hasil nol, C menyimpan carry ADD, kondisi tanpa pinjaman pada SUB atau bit keluar saat shift, N menyalin bit tertinggi hasil, dan V menandai overflow bertanda.

## Antarmuka dan urutan transaksi

| Port | Arah | Lebar | Fungsi |
|---|---|---:|---|
| `clk` | Masuk | 1 | Tepi naik mengaktifkan register |
| `reset` | Masuk | 1 | Reset sinkron aktif tinggi dari semua state |
| `start` | Masuk | 1 | Pulsa permintaan satu siklus saat IDLE |
| `A`, `B` | Masuk | 8 masing-masing | Operand |
| `opcode` | Masuk | 3 | Pilihan operasi |
| `result` | Keluar | 8 | Hasil terdaftar |
| `flags` | Keluar | 4 | Urutan Z, C, N, V |
| `done` | Keluar | 1 | Hasil siap selama satu siklus |

| State | Syarat dan tindakan | State berikutnya |
|---|---|---|
| Semua | `reset=1` mendapat prioritas, register dan keluaran data dihapus | IDLE |
| IDLE | Tunggu permintaan | IDLE jika `start=0`, LOAD jika `start=1` |
| LOAD | Simpan A, B dan opcode. Pertahankan masukan sampai tepi ini | EXECUTE |
| EXECUTE | Simpan hasil dan flag | DONE |
| DONE | `done=1` selama satu periode | IDLE |

## Cakupan verifikasi

Desain memakai satu penjumlah untuk ADD dan SUB. Testbench memeriksa reset awal, urutan LOAD → EXECUTE → DONE → IDLE, hasil dan flag untuk satu contoh setiap opcode. Log mencatat delapan transaksi lulus. VCD Icarus Verilog merekam delapan pulsa `done` yang sesuai dengan tabel. Cakupan reset pada tiap state aktif masih perlu diuji secara terpisah.

Lint Verilator dengan `-Wall` selesai dengan exit code 0 untuk `librelane/src/design_alu.sv`. Pada `src/design.sv`, lint melaporkan `DECLFILENAME` karena nama berkas berbeda dari nama modul `design_alu`. Pengulangan dengan hanya pengecualian `-Wno-DECLFILENAME` selesai dengan exit code 0. [Log pemeriksaan](tb/logs/lint_verilator.txt)
