`timescale 1ns/1ps

module inv_sub_bytes_tb;

    reg  [127:0] state_in;
    wire [127:0] state_out;

    // Instantiate InvSubBytes
    inv_sub_bytes uut (
        .state_in(state_in),
        .state_out(state_out)
    );

    // Generate waveform file
    initial begin
        $dumpfile("inv_sub_bytes.vcd");
        $dumpvars(0, inv_sub_bytes_tb);
    end

    initial begin

        $display("========================================");
        $display("        AES InvSubBytes Testbench");
        $display("========================================");

        // Test input
        state_in = 128'h00112233445566778899AABBCCDDEEFF;

        #10;

        $display("Input  : %h", state_in);
        $display("Output : %h", state_out);

        if (state_out == 128'h52E3946686EDD30297F962FE27C9997D) begin
            $display("TEST PASSED!");
        end
        else begin
            $display("TEST FAILED!");
            $display("Expected: 52E3946686EDD30297F962FE27C9997D");
            $display("Got     : %h", state_out);
        end

        #10;

        $finish;

    end

endmodule