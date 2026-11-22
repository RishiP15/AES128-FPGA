
module aes128_decrypt (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         start,
    input  wire [127:0] key_in,
    input  wire [127:0] ciphertext_in,

    output reg          done,
    output reg  [127:0] plaintext_out
);

    localparam IDLE  = 2'd0;
    localparam ROUND = 2'd1;
    localparam FINAL = 2'd2;

    reg [1:0] state;
    reg [3:0] round_idx;
    reg [127:0] data_reg;

    wire [1407:0] round_keys;

    // AES-128 key expansion
    key_expansion key_gen (
        .key_in(key_in),
        .round_keys(round_keys)
    );

    // Select the correct 128-bit round key.
    // The key expansion packs W0 at bits [31:0].
  

function [127:0] get_round_key;
    input [1407:0] keys;
    input [3:0] r;
    begin
        get_round_key = {
            keys[((r*4)+0)*32 +: 32],
            keys[((r*4)+1)*32 +: 32],
            keys[((r*4)+2)*32 +: 32],
            keys[((r*4)+3)*32 +: 32]
        };
    end
endfunction



    wire [127:0] shifted_state;
    wire [127:0] substituted_state;
    wire [127:0] keyed_state;
    wire [127:0] mixed_state;

    // Inverse transformations
    inv_shift_rows inv_shift (
        .state_in(data_reg),
        .state_out(shifted_state)
    );

    inv_sub_bytes inv_sub (
        .state_in(shifted_state),
        .state_out(substituted_state)
    );

    add_round_key add_key (
        .state_in(substituted_state),
        .round_key(get_round_key(round_keys, round_idx)),
        .state_out(keyed_state)
    );

    inv_mix_columns_128 inv_mix (
        .state_in(keyed_state),
        .state_out(mixed_state)
    );

    // FSM controller
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin
            state         <= IDLE;
            round_idx     <= 4'd0;
            data_reg      <= 128'd0;
            plaintext_out <= 128'd0;
            done          <= 1'b0;
        end

        else begin
            case (state)

                IDLE: begin
                    done <= 1'b0;

                    if (start) begin
                        // Initial AddRoundKey with K10
                        data_reg <= ciphertext_in ^
                                    get_round_key(round_keys, 4'd10);

                        round_idx <= 4'd9;
                        state <= ROUND;
                    end
                end

                ROUND: begin
                    // InvShiftRows
                    // InvSubBytes
                    // AddRoundKey
                    // InvMixColumns
                    data_reg <= mixed_state;

                    if (round_idx == 4'd1) begin
                        state <= FINAL;
                    end
                    else begin
                        round_idx <= round_idx - 1'b1;
                    end
                end

                FINAL: begin
                    // Final round: no InvMixColumns
                    plaintext_out <= substituted_state ^
                                     get_round_key(round_keys, 4'd0);

                    done <= 1'b1;
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    done <= 1'b0;
                end

            endcase
        end
    end

endmodule
