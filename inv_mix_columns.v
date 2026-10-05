module inv_mix_columns (
    input  wire [31:0] col_in,
    output wire [31:0] col_out
);

    // Extract the four bytes from the 32-bit input column
    wire [7:0] b0 = col_in[31:24];
    wire [7:0] b1 = col_in[23:16];
    wire [7:0] b2 = col_in[15:8];
    wire [7:0] b3 = col_in[7:0];

    // ---------------------------------------------------------
    // xtime: multiply by 2 in GF(2^8)
    // ---------------------------------------------------------
    function [7:0] xtime;
        input [7:0] a;
        begin
            xtime = a[7] ? ((a << 1) ^ 8'h1b) : (a << 1);
        end
    endfunction

    // ---------------------------------------------------------
    // Multiply by 9
    // 9 = 8 + 1
    // ---------------------------------------------------------
    function [7:0] mul9;
        input [7:0] a;
        reg [7:0] a2;
        reg [7:0] a4;
        reg [7:0] a8;
        begin
            a2 = xtime(a);
            a4 = xtime(a2);
            a8 = xtime(a4);

            mul9 = a8 ^ a;
        end
    endfunction

    // ---------------------------------------------------------
    // Multiply by 11
    // 11 = 8 + 2 + 1
    // ---------------------------------------------------------
    function [7:0] mul11;
        input [7:0] a;
        reg [7:0] a2;
        reg [7:0] a4;
        reg [7:0] a8;
        begin
            a2 = xtime(a);
            a4 = xtime(a2);
            a8 = xtime(a4);

            mul11 = a8 ^ a2 ^ a;
        end
    endfunction

    // ---------------------------------------------------------
    // Multiply by 13
    // 13 = 8 + 4 + 1
    // ---------------------------------------------------------
    function [7:0] mul13;
        input [7:0] a;
        reg [7:0] a2;
        reg [7:0] a4;
        reg [7:0] a8;
        begin
            a2 = xtime(a);
            a4 = xtime(a2);
            a8 = xtime(a4);

            mul13 = a8 ^ a4 ^ a;
        end
    endfunction

    // ---------------------------------------------------------
    // Multiply by 14
    // 14 = 8 + 4 + 2
    // ---------------------------------------------------------
    function [7:0] mul14;
        input [7:0] a;
        reg [7:0] a2;
        reg [7:0] a4;
        reg [7:0] a8;
        begin
            a2 = xtime(a);
            a4 = xtime(a2);
            a8 = xtime(a4);

            mul14 = a8 ^ a4 ^ a2;
        end
    endfunction

    // ---------------------------------------------------------
    // AES Inverse MixColumns
    //
    // | 0E 0B 0D 09 |
    // | 09 0E 0B 0D |
    // | 0D 09 0E 0B |
    // | 0B 0D 09 0E |
    // ---------------------------------------------------------

    assign col_out[31:24] =
        mul14(b0) ^ mul11(b1) ^ mul13(b2) ^ mul9(b3);

    assign col_out[23:16] =
        mul9(b0)  ^ mul14(b1) ^ mul11(b2) ^ mul13(b3);

    assign col_out[15:8] =
        mul13(b0) ^ mul9(b1)  ^ mul14(b2) ^ mul11(b3);

    assign col_out[7:0] =
        mul11(b0) ^ mul13(b1) ^ mul9(b2)  ^ mul14(b3);

endmodule