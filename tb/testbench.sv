`timescale 1ns/1ps

module tb_alu;

    logic clk = 0, reset = 1, start = 0;
    logic [7:0] A = 0, B = 0, result;
    logic [2:0] opcode = 0;
    logic [3:0] flags;
    logic done;

    design_alu dut (.*);
    always #10 clk = ~clk;

    task automatic uji(input logic [2:0] op,
                       input logic [7:0] a, b, hasil,
                       input logic [3:0] flag_acuan);
        @(negedge clk);
        {opcode, A, B} = {op, a, b};
        start = 1;
        @(negedge clk);
        if ({dut.state, done} !== 3'b010) $fatal(1, "Gagal LOAD");
        start = 0;
        @(negedge clk);
        if ({dut.state, done} !== 3'b100) $fatal(1, "Gagal EXECUTE");
        {A, B, opcode} = {~a, ~b, ~op}; // Input luar sudah boleh berubah.
        @(negedge clk);
        if ({dut.state, done} !== 3'b111) $fatal(1, "Gagal DONE");
        if ({result, flags} !== {hasil, flag_acuan})
            $fatal(1, "op=%d hasil/flags=%h/%b acuan=%h/%b",
                   op, result, flags, hasil, flag_acuan);
        @(negedge clk);
        if ({dut.state, done} !== 3'b000) $fatal(1, "Gagal kembali IDLE");
    endtask

    initial begin
        int fd, jumlah, nomor_baris;
        int unsigned a, b, op, hasil, flag_acuan;
        reg [8*256-1:0] baris, token;

        $dumpfile("alu_waveform.vcd");
        $dumpvars(0, tb_alu);
        @(negedge clk);
        if ({dut.state, done, result, flags} !== '0) $fatal(1, "Gagal reset");
        reset = 0;

        fd = $fopen("test_vectors.txt", "r");
        if (fd == 0) $fatal(1, "File test_vectors.txt tidak bisa dibuka");
        jumlah = 0;
        nomor_baris = 0;
        while ($fgets(baris, fd) > 0) begin
            nomor_baris++;
            if ($sscanf(baris, "%s", token) == 1) begin
                if ($sscanf(baris, "%h %h %h %h %h %s",
                            a, b, op, hasil, flag_acuan, token) != 5)
                    $fatal(1, "Baris %0d harus berisi lima kolom heksadesimal", nomor_baris);
                if ((^{a, b, op, hasil, flag_acuan}) === 1'bx ||
                    a > 255 || b > 255 || op > 7 || hasil > 255 || flag_acuan > 15)
                    $fatal(1, "Nilai vektor di luar rentang pada baris %0d", nomor_baris);

                uji(op[2:0], a[7:0], b[7:0], hasil[7:0], flag_acuan[3:0]);
                jumlah++;
                $display("PASS %0d: op=%0d A=%0d B=%0d result=%0d flags=%b",
                         jumlah, op, a, b, result, flags);
            end
        end
        $fclose(fd);
        if (jumlah == 0) $fatal(1, "File tidak berisi vektor uji");
        $display("%0d/%0d PASS", jumlah, jumlah);
        $finish;
    end
endmodule
