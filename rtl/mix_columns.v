// [2 3 1 1; 1 2 3 1; 1 1 2 3; 3 1 1 2]
module mix_columns (
    input  wire [31:0] col_in,
    output wire [31:0] col_out
);

    wire [7:0] b0 = col_in[31:24];
    wire [7:0] b1 = col_in[23:16];
    wire [7:0] b2 = col_in[15:8];
    wire [7:0] b3 = col_in[7:0];

    // xtime: multiply by 2 in GF(2^8). Shift left one bit; if the bit
    // shifted out (original MSB) was 1, XOR with the reduction constant 0x1B.
    function [7:0] xtime;
        input [7:0] a;
        begin
            xtime = a[7] ? ((a << 1) ^ 8'h1b) : (a << 1);
        end
    endfunction

    // multiply by 3: 3 = 2 XOR 1, and multiplication distributes over XOR
    // in GF(2^8), so mul3(a) = xtime(a) ^ a. No separate logic needed.
    function [7:0] mul3;
        input [7:0] a;
        begin
            mul3 = xtime(a) ^ a;
        end
    endfunction

    assign col_out[31:24] = xtime(b0) ^ mul3(b1) ^ b2       ^ b3;
    assign col_out[23:16] = b0        ^ xtime(b1) ^ mul3(b2) ^ b3;
    assign col_out[15:8]  = b0        ^ b1        ^ xtime(b2) ^ mul3(b3);
    assign col_out[7:0]   = mul3(b0)  ^ b1        ^ b2        ^ xtime(b3);

endmodule
