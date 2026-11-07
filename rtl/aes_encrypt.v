// AES-128 Encryption Core — Datapath using modular aes_round
//
// Implements the complete AES-128 encryption per FIPS-197:
//   - Initial AddRoundKey (Round 0)
//   - Rounds 1–9: aes_round (last_round = 0, with MixColumns)
//   - Round 10:   aes_round (last_round = 1, MixColumns skipped)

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
    // round key r = {w[4r], w[4r+1], w[4r+2], w[4r+3]}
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
    wire [127:0] state [0:10];

    add_round_key ark_init (
        .state_in(plaintext),
        .round_key(rk[0]),
        .state_out(state[0])
    );

    // ---------------------------------------------------------------
    // Rounds 1–9: aes_round with last_round = 0 (MixColumns included)
    // ---------------------------------------------------------------
    genvar r;
    generate
        for (r = 1; r <= 9; r = r + 1) begin : round
            aes_round rnd (
                .state_in(state[r-1]),
                .round_key(rk[r]),
                .last_round(1'b0),
                .state_out(state[r])
            );
        end
    endgenerate

    // ---------------------------------------------------------------
    // Round 10: aes_round with last_round = 1 (MixColumns skipped)
    // ---------------------------------------------------------------
    aes_round rnd_final (
        .state_in(state[9]),
        .round_key(rk[10]),
        .last_round(1'b1),
        .state_out(state[10])
    );

    assign ciphertext = state[10];

endmodule
