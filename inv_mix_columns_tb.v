`timescale 1ns/1ps

module inv_mix_columns_tb;

    reg  [31:0] col_in;
    wire [31:0] col_out;

    inv_mix_columns uut (
        .col_in(col_in),
        .col_out(col_out)
    );

    initial begin

        $display("========================================");
        $display("       AES InvMixColumns Testbench");
        $display("========================================");

        // Standard AES InvMixColumns test
        col_in = 32'h8E4DA1BC;

        #10;

        $display("Input  : %h", col_in);
        $display("Output : %h", col_out);

        if (col_out == 32'hDB135345)
            $display("TEST PASSED!");
        else
            $display("TEST FAILED! Expected: DB135345");

        #10;

        $finish;
    end

endmodule