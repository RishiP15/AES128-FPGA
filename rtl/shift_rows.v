module shift_rows (
    input  wire [127:0] state_in,
    output wire [127:0] state_out
);

    assign state_out = {
        state_in[127:120],  // 00
        state_in[87:80],    // 55
        state_in[47:40],    // AA
        state_in[7:0],      // FF

        state_in[95:88],    // 44
        state_in[55:48],    // 99
        state_in[15:8],     // EE
        state_in[103:96],   // 33

        state_in[63:56],    // 88
        state_in[23:16],    // DD
        state_in[111:104],  // 22
        state_in[71:64],    // 77

        state_in[31:24],    // CC
        state_in[119:112],  // 11
        state_in[79:72],    // 66
        state_in[39:32]     // BB
    };

endmodule