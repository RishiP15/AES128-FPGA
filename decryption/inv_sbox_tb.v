`timescale 1ns/1ps

module inv_sbox_tb;

reg  [7:0] in;
wire [7:0] out;

inv_sbox uut (
    .in(in),
    .out(out)
);

initial begin

    $monitor("Input = %h | Output = %h", in, out);

    in = 8'h52;
    #10;

    in = 8'h09;
    #10;

    in = 8'h6A;
    #10;

    in = 8'hD5;
    #10;

    in = 8'hFF;
    #10;

    $finish;

end

endmodule