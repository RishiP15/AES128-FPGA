// Handshake: pulse 'start' for one cycle with key_in / plaintext_in valid.
//            'done' goes high for one cycle when ciphertext_out is valid.
// Byte order: 128-bit buses are {byte0, ..., byte15}, byte0 in bits [127:120].
module aes128_encrypt (
    input  wire         clk,
    input  wire         rst_n,          // active-low reset
    input  wire         start,
    input  wire [127:0] key_in,
    input  wire [127:0] plaintext_in,
    output wire         done,
    output reg  [127:0] ciphertext_out
);

    localparam IDLE  = 3'd0,
               LOAD  = 3'd1,
               ROUND = 3'd2,
               FINAL = 3'd3,
               DONE  = 3'd4;

    reg [2:0]   fsm;
    reg [3:0]   round;          // current round number 0..10
    reg [127:0] key_reg;        // key is captured so key_in may change after start
    reg [127:0] pt_reg;
    reg [127:0] state_reg;      // the AES state

    // ---- key schedule (combinational, computed from the captured key) ----
    wire [1407:0] round_keys;
    key_expansion u_ke (.key_in(key_reg), .round_keys(round_keys));

    // Round key r = {w[4r], w[4r+1], w[4r+2], w[4r+3]}  (w[4r] on top!)
    // key_expansion puts w[i] at round_keys[i*32 +: 32].
    wire [127:0] cur_round_key = {
        round_keys[(4*round    )*32 +: 32],
        round_keys[(4*round + 1)*32 +: 32],
        round_keys[(4*round + 2)*32 +: 32],
        round_keys[(4*round + 3)*32 +: 32]
    };

    // ---- one AES round (MixColumns skipped when last_round = 1) ----
    wire         last_round = (fsm == FINAL);
    wire [127:0] round_out;
    aes_round u_round (
        .state_in  (state_reg),
        .round_key (cur_round_key),
        .last_round(last_round),
        .state_out (round_out)
    );

    assign done = (fsm == DONE);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            fsm            <= IDLE;
            round          <= 4'd0;
            key_reg        <= 128'd0;
            pt_reg         <= 128'd0;
            state_reg      <= 128'd0;
            ciphertext_out <= 128'd0;
        end else begin
            case (fsm)
                IDLE: begin
                    round <= 4'd0;
                    if (start) begin
                        key_reg <= key_in;
                        pt_reg  <= plaintext_in;
                        fsm     <= LOAD;
                    end
                end

                // initial AddRoundKey with round key 0 (= the key itself)
                LOAD: begin
                    state_reg <= pt_reg ^ cur_round_key;   // round == 0 here
                    round     <= 4'd1;
                    fsm       <= ROUND;
                end

                // rounds 1..9: SubBytes, ShiftRows, MixColumns, AddRoundKey
                ROUND: begin
                    state_reg <= round_out;
                    round     <= round + 4'd1;
                    if (round == 4'd9) fsm <= FINAL;       // next round is 10
                end

                // round 10: no MixColumns
                FINAL: begin
                    ciphertext_out <= round_out;
                    fsm            <= DONE;
                end

                DONE: begin
                    fsm <= IDLE;
                end

                default: fsm <= IDLE;
            endcase
        end
    end

endmodule
