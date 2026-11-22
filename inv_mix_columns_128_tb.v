

`timescale 1ns/1ps

module inv_mix_columns_128_tb;

    reg  [127:0] state_in;
    wire [127:0] state_out;

    inv_mix_columns_128 uut (
        .state_in(state_in),
        .state_out(state_out)
    );

    initial begin
        $display("AES 128-bit Inverse MixColumns Testbench");

        state_in = {
            32'h8E4DA1BC,
            32'h8E4DA1BC,
            32'h8E4DA1BC,
            32'h8E4DA1BC
        };

        #10;

        $display("Input : %032h", state_in);
        $display("Output: %032h", state_out);

        if (state_out == {
            32'hDB135345,
            32'hDB135345,
            32'hDB135345,
            32'hDB135345
        })
            $display("TEST PASSED!");
        else
            $display("TEST FAILED!");

        $finish;
    end

endmodule
