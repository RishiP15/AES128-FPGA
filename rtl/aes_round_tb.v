// Testbench for aes_round module (Phase 2 Verification)
// Verifies SubBytes -> ShiftRows -> MixColumns -> AddRoundKey against FIPS-197
//
// Round 1 test values from FIPS-197 Appendix B / C.1:
//   Input state:       00102030405060708090a0b0c0d0e0f0 (after initial ARK)
//   Round 1 key:       d6aa74fdd2af72fadaa678f1d6ab76fe
//   After SubBytes:    63cab7040953d051cd60e0e7ba70e18c
//   After ShiftRows:   6353e08c0960e104cd70b751bacad0e7
//   After MixColumns:  5f72641557f5bc92f7be3b291db9f91a
//   Output state:      89d810e8855ace682d1843d8cb128fe4 (start of round 2)

`timescale 1ns/1ps

module aes_round_tb;

    reg  [127:0] state_in;
    reg  [127:0] round_key;
    reg          last_round;
    wire [127:0] state_out;

    integer errors;

    aes_round uut (
        .state_in(state_in),
        .round_key(round_key),
        .last_round(last_round),
        .state_out(state_out)
    );

    initial begin
        // Generate waveform file for GTKWave
        $dumpfile("aes_round.vcd");
        $dumpvars(0, aes_round_tb);

        errors = 0;

        $display("================================================================");
        $display("   Phase 2: AES-128 Single Round (aes_round) Verification       ");
        $display("================================================================");

        // -------------------------------------------------------------
        // TEST 1: Round 1 (Normal round, last_round = 0)
        // -------------------------------------------------------------
        $display("\n--- [Test 1] Round 1 (Normal Round with MixColumns) ---");

        state_in   = 128'h00102030405060708090a0b0c0d0e0f0;
        round_key  = 128'hd6aa74fdd2af72fadaa678f1d6ab76fe;
        last_round = 1'b0;

        #10;

        $display("Input state (start of Round 1):  %h", state_in);
        $display("After SubBytes:                  %h", uut.state_sub);
        $display("After ShiftRows:                 %h", uut.state_shift);
        $display("After MixColumns:                %h", uut.state_mix);
        $display("Round 1 Key:                     %h", round_key);
        $display("Output state (start of Round 2): %h", state_out);
        $display("Expected output:                 89d810e8855ace682d1843d8cb128fe4");

        if (uut.state_sub !== 128'h63cab7040953d051cd60e0e7ba70e18c) begin
            $display("[FAIL] SubBytes mismatch in Round 1!");
            errors = errors + 1;
        end

        if (uut.state_shift !== 128'h6353e08c0960e104cd70b751bacad0e7) begin
            $display("[FAIL] ShiftRows mismatch in Round 1!");
            errors = errors + 1;
        end

        if (uut.state_mix !== 128'h5f72641557f5bc92f7be3b291db9f91a) begin
            $display("[FAIL] MixColumns mismatch in Round 1!");
            errors = errors + 1;
        end

        if (state_out !== 128'h89d810e8855ace682d1843d8cb128fe4) begin
            $display("[FAIL] Round 1 output mismatch!");
            errors = errors + 1;
        end else begin
            $display("[PASS] Round 1 output matches FIPS-197 Appendix B / C.1!");
        end

        // -------------------------------------------------------------
        // TEST 2: Round 10 (Final round, last_round = 1, MixColumns skipped)
        // -------------------------------------------------------------
        $display("\n--- [Test 2] Round 10 (Final Round without MixColumns) ---");

        state_in   = 128'hbd6e7c3df2b5779e0b61216e8b10b689;
        round_key  = 128'h13111d7fe3944a17f307a78b4d2b30c5;
        last_round = 1'b1;

        #10;

        $display("Input state (start of Round 10): %h", state_in);
        $display("After SubBytes:                  %h", uut.state_sub);
        $display("After ShiftRows:                 %h", uut.state_shift);
        $display("MixColumns:                      SKIPPED (last_round = 1)");
        $display("Round 10 Key:                    %h", round_key);
        $display("Ciphertext output:               %h", state_out);
        $display("Expected ciphertext:             69c4e0d86a7b0430d8cdb78070b4c55a");

        if (uut.state_sub !== 128'h7a9f102789d5f50b2beffd9f3dca4ea7) begin
            $display("[FAIL] SubBytes mismatch in Round 10!");
            errors = errors + 1;
        end

        if (uut.state_shift !== 128'h7ad5fda789ef4e272bca100b3d9ff59f) begin
            $display("[FAIL] ShiftRows mismatch in Round 10!");
            errors = errors + 1;
        end

        if (state_out !== 128'h69c4e0d86a7b0430d8cdb78070b4c55a) begin
            $display("[FAIL] Round 10 output mismatch!");
            errors = errors + 1;
        end else begin
            $display("[PASS] Round 10 output matches expected ciphertext!");
        end

        // -------------------------------------------------------------
        // Summary
        // -------------------------------------------------------------
        $display("\n================================================================");
        if (errors == 0) begin
            $display(">>> ALL PHASE 2 TESTS PASSED SUCCESSFULLY! <<<");
            $display("Byte ordering, XOR order, and round transformations verified.");
            $display("Waveform saved to: aes_round.vcd");
        end else begin
            $display(">>> %0d TEST(S) FAILED! <<<", errors);
        end
        $display("================================================================\n");

        #10;
        $finish;
    end

endmodule
