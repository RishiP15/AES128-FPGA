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

        // Test input
        //
        // AES State:
        //
        // 00 11 22 33
        // 44 55 66 77
        // 88 99 AA BB
        // CC DD EE FF
        //
        state_in = 128'h00112233445566778899AABBCCDDEEFF;

        #10;

        $display("Input  : %h", state_in);
        $display("Output : %h", state_out);

        // Expected InvShiftRows result:
        //
        // 00 11 22 33
        // 77 44 55 66
        // AA BB 88 99
        // DD EE FF CC
        //
        // Therefore:
        // 0011223377445566AABB8899DDEEFFCC

        if (state_out == 128'h0011223377445566AABB8899DDEEFFCC) begin
            $display("TEST PASSED!");
        end
        else begin
            $display("TEST FAILED!");
            $display("Expected: 0011223377445566AABB8899DDEEFFCC");
            $display("Got     : %h", state_out);
        end

        #10;

        $finish;

    end

endmodule