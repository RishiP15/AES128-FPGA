`timescale 1ns/1ps
module sbox_tb;

reg  [7:0] in_byte;
wire [7:0] out_byte;

sbox uut (
    .in_byte(in_byte),
    .out_byte(out_byte)
);

initial begin

    $dumpfile("sbox.vcd");
    $dumpvars(0, sbox_tb);

    in_byte = 8'h00; #10;
    $display("Input = %h, Output = %h", in_byte, out_byte);

    in_byte = 8'h53; #10;
    $display("Input = %h, Output = %h", in_byte, out_byte);

    in_byte = 8'h2B; #10;
    $display("Input = %h, Output = %h", in_byte, out_byte);

    in_byte = 8'hFF; #10;
    $display("Input = %h, Output = %h", in_byte, out_byte);

    $finish;
end

endmodule
