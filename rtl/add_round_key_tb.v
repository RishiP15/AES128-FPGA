`timescale 1ns/1ps

module add_round_key_tb;

    reg  [127:0] state_in;
    reg  [127:0] round_key;
    wire [127:0] state_out;

    add_round_key uut (
        .state_in(state_in),
        .round_key(round_key),
        .state_out(state_out)
    );

    initial begin

        state_in  = 128'h00112233445566778899AABBCCDDEEFF;
        round_key = 128'h000102030405060708090A0B0C0D0E0F;

        #10;

        $display("State     = %h", state_in);
        $display("Round Key = %h", round_key);
        $display("Output    = %h", state_out);

        if (state_out == 128'h00102030405060708090A0B0C0D0E0F0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodulecd rtl