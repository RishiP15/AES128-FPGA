// AES-128 Single Round Module
// Chains: SubBytes -> ShiftRows -> MixColumns -> AddRoundKey
//
// When last_round == 1'b0 (rounds 1-9):
//   state_in -> SubBytes -> ShiftRows -> MixColumns -> AddRoundKey -> state_out
//
// When last_round == 1'b1 (round 10 / final round):
//   state_in -> SubBytes -> ShiftRows --------------> AddRoundKey -> state_out
//   (MixColumns is bypassed in the final round)

module aes_round (
    input  wire [127:0] state_in,
    input  wire [127:0] round_key,
    input  wire         last_round,
    output wire [127:0] state_out
);

    wire [127:0] state_sub;
    wire [127:0] state_shift;
    wire [127:0] state_mix;
    wire [127:0] state_before_ark;

    // 1. SubBytes: apply S-box to all 16 bytes of state
    sub_bytes sb (
        .state_in(state_in),
        .state_out(state_sub)
    );

    // 2. ShiftRows: cyclically shift rows 1, 2, and 3
    shift_rows sr (
        .state_in(state_sub),
        .state_out(state_shift)
    );

    // 3. MixColumns: matrix multiplication in GF(2^8) across all 4 columns
    mix_columns_128 mc (
        .state_in(state_shift),
        .state_out(state_mix)
    );

    // Skip MixColumns on the final round
    assign state_before_ark = (last_round == 1'b1) ? state_shift : state_mix;

    // 4. AddRoundKey: XOR state with the round key
    add_round_key ark (
        .state_in(state_before_ark),
        .round_key(round_key),
        .state_out(state_out)
    );

endmodule

