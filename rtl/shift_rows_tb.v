`timescale 1ns/1ps

module shift_rows_tb;

    reg  [127:0] state_in;
    wire [127:0] state_out;

    shift_rows uut (
        .state_in(state_in),
        .state_out(state_out)
    );

    initial begin

        state_in = 128'h00112233445566778899AABBCCDDEEFF;

        #10;

        $display("Input  = %h", state_in);
        $display("Output = %h", state_out);

        if (state_out == 128'h0055AAFF4499EE3388DD2277CC1166BB)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule