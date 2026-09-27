`timescale 1ns/1ps
module tb_mix_columns;

    reg  [31:0] col_in;
    wire [31:0] col_out;

    integer i;
    integer errors;

    reg [31:0] test_in  [0:3];
    reg [31:0] test_out [0:3];

    mix_columns uut (
        .col_in(col_in),
        .col_out(col_out)
    );

    initial begin
        test_in[0] = 32'hd4bf5d30; test_out[0] = 32'h046681e5;
        test_in[1] = 32'he0b452ae; test_out[1] = 32'he0cb199a;
        test_in[2] = 32'hb84111f1; test_out[2] = 32'h48f8d37a;
        test_in[3] = 32'h1e2798e5; test_out[3] = 32'h2806264c;

        errors = 0;
        for (i = 0; i < 4; i = i + 1) begin
            col_in = test_in[i];
            #1;
            if (col_out !== test_out[i]) begin
                $display("MISMATCH at column %0d: in=%h got=%h expected=%h",
                          i, test_in[i], col_out, test_out[i]);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("PASS: MixColumns matches FIPS-197 Appendix B Round 1");
        else
            $display("FAIL: %0d mismatch(es)", errors);

        $finish;
    end

endmodule

