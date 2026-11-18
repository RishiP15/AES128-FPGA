`timescale 1ns/1ps
module tb_aes128_encrypt;
    reg          clk = 0, rst_n = 0, start = 0;
    reg  [127:0] key_in = 0, plaintext_in = 0;
    wire         done;
    wire [127:0] ciphertext_out;
    integer errors = 0;
    integer cycles;

    aes128_encrypt dut (.clk(clk), .rst_n(rst_n), .start(start),
                        .key_in(key_in), .plaintext_in(plaintext_in),
                        .done(done), .ciphertext_out(ciphertext_out));

    always #5 clk = ~clk;

    task encrypt;
        input [127:0] key, pt, expected;
        input [255:0] name;
        begin
            @(negedge clk);
            key_in = key; plaintext_in = pt; start = 1;
            @(negedge clk);
            start = 0;
            key_in = 128'hdeadbeefdeadbeefdeadbeefdeadbeef;   // must not matter after start
            cycles = 1;
            while (!done && cycles < 50) begin
                @(negedge clk);
                cycles = cycles + 1;
            end
            if (ciphertext_out === expected)
                $display("PASS %0s: ct=%h  (%0d cycles from start)", name, ciphertext_out, cycles);
            else begin
                $display("FAIL %0s: got %h expected %h", name, ciphertext_out, expected);
                errors = errors + 1;
            end
            @(negedge clk);
        end
    endtask

    initial begin
        $dumpfile("aes128_encrypt.vcd");
        $dumpvars(0, tb_aes128_encrypt);
        repeat (3) @(negedge clk);
        rst_n = 1;
        repeat (2) @(negedge clk);

        // FIPS-197 Appendix B
        encrypt(128'h2b7e151628aed2a6abf7158809cf4f3c,
                128'h3243f6a8885a308d313198a2e0370734,
                128'h3925841d02dc09fbdc118597196a0b32, "App B");

        // FIPS-197 Appendix C.1
        encrypt(128'h000102030405060708090a0b0c0d0e0f,
                128'h00112233445566778899aabbccddeeff,
                128'h69c4e0d86a7b0430d8cdb78070b4c55a, "App C.1");

        // Back-to-back: repeat Appendix B to prove the core restarts cleanly
        encrypt(128'h2b7e151628aed2a6abf7158809cf4f3c,
                128'h3243f6a8885a308d313198a2e0370734,
                128'h3925841d02dc09fbdc118597196a0b32, "App B again");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
