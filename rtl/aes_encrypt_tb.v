// AES-128 Encryption Testbench
// Verifies the complete encryption datapath against FIPS-197 Appendix B.
//
// Test vector:
//   Key:        000102030405060708090A0B0C0D0E0F
//   Plaintext:  00112233445566778899AABBCCDDEEFF
//   Ciphertext: 69C4E0D86A7B0430D8CDB78070B4C55A

`timescale 1ns/1ps

module aes_encrypt_tb;

    reg  [127:0] plaintext;
    reg  [127:0] key;
    wire [127:0] ciphertext;

    aes_encrypt uut (
        .plaintext(plaintext),
        .key(key),
        .ciphertext(ciphertext)
    );

    // Expected intermediate states from FIPS-197 Appendix B
    reg [127:0] expected_round_output [0:10];

    integer errors;
    integer i;

    initial begin

        // FIPS-197 Appendix B test vector
        key       = 128'h000102030405060708090A0B0C0D0E0F;
        plaintext = 128'h00112233445566778899AABBCCDDEEFF;

        // Expected state after each AddRoundKey (FIPS-197 Appendix B)
        expected_round_output[0]  = 128'h00102030405060708090a0b0c0d0e0f0; // after initial ARK
        expected_round_output[1]  = 128'h89d810e8855ace682d1843d8cb128fe4; // after round 1
        expected_round_output[2]  = 128'h4915598f55e5d7a0daca94fa1f0a63f7; // after round 2
        expected_round_output[3]  = 128'hfa636a2825b339c940668a3157244d17; // after round 3
        expected_round_output[4]  = 128'h247240236966b3fa6ed2753288425b6c; // after round 4
        expected_round_output[5]  = 128'hc81677bc9b7ac93b25027992b0261996; // after round 5
        expected_round_output[6]  = 128'hc62fe109f75eedc3cc79395d84f9cf5d; // after round 6
        expected_round_output[7]  = 128'hd1876c0f79c4300ab45594add66ff41f; // after round 7
        expected_round_output[8]  = 128'hfde3bad205e5d0d73547964ef1fe37f1; // after round 8
        expected_round_output[9]  = 128'hbd6e7c3df2b5779e0b61216e8b10b689; // after round 9
        expected_round_output[10] = 128'h69c4e0d86a7b0430d8cdb78070b4c55a; // final ciphertext

        #100;

        errors = 0;

        $display("==========================================================");
        $display("  AES-128 Encryption – FIPS-197 Appendix B Verification");
        $display("==========================================================");
        $display("");
        $display("Key       = %h", key);
        $display("Plaintext = %h", plaintext);
        $display("");

        // Check intermediate round states by probing internal signals
        $display("--- Round-by-Round State (after AddRoundKey) ---");

        for (i = 0; i <= 10; i = i + 1) begin
            $display("Round %2d: %h  %s", i, uut.state[i],
                (uut.state[i] === expected_round_output[i]) ? "OK" : "MISMATCH");
            if (uut.state[i] !== expected_round_output[i]) errors = errors + 1;
        end

        $display("");
        $display("----------------------------------------------------------");
        $display("Ciphertext = %h", ciphertext);
        $display("Expected   = %h", expected_round_output[10]);
        $display("----------------------------------------------------------");

        if (errors == 0)
            $display(">>> TEST PASSED: AES-128 encryption matches FIPS-197 <<<");
        else
            $display(">>> TEST FAILED: %0d round(s) mismatched <<<", errors);

        $display("==========================================================");

        $finish;
    end

endmodule
