
`timescale 1ns/1ps

module aes_decrypt_tb;

    reg clk;
    reg rst_n;
    reg start;

    reg [127:0] key_in;
    reg [127:0] ciphertext_in;

    wire done;
    wire [127:0] plaintext_out;

    aes128_decrypt uut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .key_in(key_in),
        .ciphertext_in(ciphertext_in),
        .done(done),
        .plaintext_out(plaintext_out)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst_n = 0;
        start = 0;

        key_in = 128'h000102030405060708090A0B0C0D0E0F;

        ciphertext_in =
            128'h69C4E0D86A7B0430D8CDB78070B4C55A;

        #20;
        rst_n = 1;

        #10;
        start = 1;

        #10;
        start = 0;

        wait(done == 1'b1);

        #1;

        $display("--------------------------------");
        $display("AES-128 DECRYPTION TEST");
        $display("Ciphertext : %032h", ciphertext_in);
        $display("Plaintext  : %032h", plaintext_out);
        $display("--------------------------------");

        if (plaintext_out ==
            128'h00112233445566778899AABBCCDDEEFF)
            $display("DECRYPTION TEST PASSED!");
        else
            $display("DECRYPTION TEST FAILED!");

        $finish;

    end

    initial begin
        #1000;
        $display("ERROR: TIMEOUT - Decryption did not finish");
        $finish;
    end

endmodule
