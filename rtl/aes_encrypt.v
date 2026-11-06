// AES-128 Encryption Core — Fully Unrolled Combinational Datapath
//
// Implements the complete AES-128 encryption per FIPS-197:
//   - Initial AddRoundKey
//   - Rounds 1–9: SubBytes → ShiftRows → MixColumns → AddRoundKey
//   - Round 10:   SubBytes → ShiftRows → AddRoundKey (no MixColumns)
//
// All 10 rounds are instantiated in hardware (no clock needed).
// This is a purely combinational design suitable for simulation
// verification and single-cycle FPGA implementation.

module aes_encrypt (
    input  wire [127:0] plaintext,
    input  wire [127:0] key,
    output wire [127:0] ciphertext
);

    // ---------------------------------------------------------------
    // Key Expansion: generate all 44 words (11 round keys)
    // ---------------------------------------------------------------
    wire [1407:0] round_keys;

    key_expansion ke (
        .key_in(key),
        .round_keys(round_keys)
    );

    // ---------------------------------------------------------------
    // Round key extraction
    //
    // round_keys packing: round_keys[gi*32 +: 32] = w[gi]
    //   → w[0] is at round_keys[31:0]   (LSB end)
    //   → w[43] is at round_keys[1407:1376]
    //
    // AES state convention: state[127:96] = column 0 (MSW)
    // So round key r = {w[4r], w[4r+1], w[4r+2], w[4r+3]}
    //   with w[4r] in bits [127:96]
    // ---------------------------------------------------------------
    wire [127:0] rk [0:10];

    genvar ri;
    generate
        for (ri = 0; ri <= 10; ri = ri + 1) begin : extract_round_key
            assign rk[ri] = {round_keys[(4*ri+0)*32 +: 32],
                             round_keys[(4*ri+1)*32 +: 32],
                             round_keys[(4*ri+2)*32 +: 32],
                             round_keys[(4*ri+3)*32 +: 32]};
        end
    endgenerate

    // ---------------------------------------------------------------
    // Initial AddRoundKey (round 0)
    // ---------------------------------------------------------------
    wire [127:0] state_0;

    add_round_key ark_init (
        .state_in(plaintext),
        .round_key(rk[0]),
        .state_out(state_0)
    );

    // ---------------------------------------------------------------
    // Rounds 1–9: SubBytes → ShiftRows → MixColumns → AddRoundKey
    // ---------------------------------------------------------------
    wire [127:0] after_sub   [1:9];
    wire [127:0] after_shift [1:9];
    wire [127:0] after_mix   [1:9];
    wire [127:0] state       [0:9];

    assign state[0] = state_0;

    genvar r;
    generate
        for (r = 1; r <= 9; r = r + 1) begin : round

            sub_bytes sb (
                .state_in(state[r-1]),
                .state_out(after_sub[r])
            );

            shift_rows sr (
                .state_in(after_sub[r]),
                .state_out(after_shift[r])
            );

            mix_columns_128 mc (
                .state_in(after_shift[r]),
                .state_out(after_mix[r])
            );

            add_round_key ark (
                .state_in(after_mix[r]),
                .round_key(rk[r]),
                .state_out(state[r])
            );

        end
    endgenerate

    // ---------------------------------------------------------------
    // Round 10: SubBytes → ShiftRows → AddRoundKey (no MixColumns)
    // ---------------------------------------------------------------
    wire [127:0] after_sub_10;
    wire [127:0] after_shift_10;

    sub_bytes sb_final (
        .state_in(state[9]),
        .state_out(after_sub_10)
    );

    shift_rows sr_final (
        .state_in(after_sub_10),
        .state_out(after_shift_10)
    );

    add_round_key ark_final (
        .state_in(after_shift_10),
        .round_key(rk[10]),
        .state_out(ciphertext)
    );

endmodule
