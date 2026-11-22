
`timescale 1ns/1ps

module inv_shift_rows_tb;

    reg  [127:0] state_in;
    wire [127:0] state_out;

    // Instantiate InvShiftRows module
    inv_shift_rows uut (
        .state_in(state_in),
        .state_out(state_out)
    );

    initial begin

        $display("========================================");
        $display("       AES InvShiftRows Testbench");
        $display("========================================");

        // Standard AES test input
        state_in = 128'h00112233445566778899AABBCCDDEEFF;

        #10;

        $display("Input  : %h", state_in);
        $display("Output : %h", state_out);

        // Expected standard AES InvShiftRows result
        if (state_out == 128'h00DDAA774411EEBB885522FFCC996633) begin
            $display("TEST PASSED!");
        end
        else begin
            $display("TEST FAILED!");
            $display("Expected: 00DDAA774411EEBB885522FFCC996633");
            $display("Got     : %h", state_out);
        end

        #10;
        $finish;

    end

endmodule
