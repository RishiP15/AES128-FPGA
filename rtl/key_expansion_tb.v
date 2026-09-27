`timescale 1ns/1ps
module tb_key_expansion;

    reg  [127:0] key_in;
    wire [1407:0] round_keys;

    reg [31:0] expected_w [0:43];
    integer i;
    integer errors;

    key_expansion uut (
        .key_in(key_in),
        .round_keys(round_keys)
    );

    initial begin
        // FIPS-197 Appendix A.1 test key
        key_in = 128'h2b7e151628aed2a6abf7158809cf4f3c;

        expected_w[0]  = 32'h2b7e1516; expected_w[1]  = 32'h28aed2a6;
        expected_w[2]  = 32'habf71588; expected_w[3]  = 32'h09cf4f3c;
        expected_w[4]  = 32'ha0fafe17; expected_w[5]  = 32'h88542cb1;
        expected_w[6]  = 32'h23a33939; expected_w[7]  = 32'h2a6c7605;
        expected_w[8]  = 32'hf2c295f2; expected_w[9]  = 32'h7a96b943;
        expected_w[10] = 32'h5935807a; expected_w[11] = 32'h7359f67f;
        expected_w[12] = 32'h3d80477d; expected_w[13] = 32'h4716fe3e;
        expected_w[14] = 32'h1e237e44; expected_w[15] = 32'h6d7a883b;
        expected_w[16] = 32'hef44a541; expected_w[17] = 32'ha8525b7f;
        expected_w[18] = 32'hb671253b; expected_w[19] = 32'hdb0bad00;
        expected_w[20] = 32'hd4d1c6f8; expected_w[21] = 32'h7c839d87;
        expected_w[22] = 32'hcaf2b8bc; expected_w[23] = 32'h11f915bc;
        expected_w[24] = 32'h6d88a37a; expected_w[25] = 32'h110b3efd;
        expected_w[26] = 32'hdbf98641; expected_w[27] = 32'hca0093fd;
        expected_w[28] = 32'h4e54f70e; expected_w[29] = 32'h5f5fc9f3;
        expected_w[30] = 32'h84a64fb2; expected_w[31] = 32'h4ea6dc4f;
        expected_w[32] = 32'head27321; expected_w[33] = 32'hb58dbad2;
        expected_w[34] = 32'h312bf560; expected_w[35] = 32'h7f8d292f;
        expected_w[36] = 32'hac7766f3; expected_w[37] = 32'h19fadc21;
        expected_w[38] = 32'h28d12941; expected_w[39] = 32'h575c006e;
        expected_w[40] = 32'hd014f9a8; expected_w[41] = 32'hc9ee2589;
        expected_w[42] = 32'he13f0cc8; expected_w[43] = 32'hb6630ca6;

        #10; 

        errors = 0;
        for (i = 0; i < 44; i = i + 1) begin
            if (round_keys[i*32 +: 32] !== expected_w[i]) begin
                $display("MISMATCH at w[%0d]: got %h, expected %h",
                          i, round_keys[i*32 +: 32], expected_w[i]);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("PASS: all 44 words match FIPS-197 Appendix A.1");
        else
            $display("FAIL: %0d word(s) mismatched", errors);

        $finish;
    end

endmodule
