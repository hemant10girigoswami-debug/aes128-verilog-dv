// AES-128 top-level module: control FSM + datapath
// Sequences: Key Expansion (once, combinational) -> Round 0 (AddRoundKey only)
// -> Rounds 1-9 (full aes_round) -> Round 10 (aes_round, final_round=1)
//
// One round is processed per clock cycle. Assert 'start' for one cycle
// while in the idle state to begin; 'done' goes high once the ciphertext
// is ready and stays high (holding 'ciphertext' steady) until reset.

module aes_top(
    input         clk,
    input         rst,
    input         start,
    input  [127:0] plaintext,
    input  [127:0] key,
    output [127:0] ciphertext,
    output        done
);

    // ---- FSM states ----
    localparam S_IDLE  = 2'd0;   // waiting for 'start'
    localparam S_ROUND = 2'd1;   // running rounds 1..10, one per clock
    localparam S_DONE  = 2'd2;   // ciphertext ready, holding

    reg [1:0]   state;
    reg [127:0] state_reg;     // the working AES state, updated once per cycle
    reg [3:0]   round_count;   // which round (1..10) is being applied

    // ---- Key Expansion: runs once, combinationally, off the 'key' input ----
    wire [1407:0] round_keys_flat;
    key_expansion u_key_exp (
        .key(key),
        .round_keys_flat(round_keys_flat)
    );

    // ---- Round 0: AddRoundKey only, applied directly to the plaintext ----
    wire [127:0] round_key0 = round_keys_flat[0 +: 128];
    wire [127:0] initial_ark_out;
    add_round_key u_ark0 (
        .state_in(plaintext),
        .round_key(round_key0),
        .state_out(initial_ark_out)
    );

    // ---- Main round datapath: one aes_round, reused for rounds 1..10 ----
    wire [127:0] current_round_key = round_keys_flat[round_count*128 +: 128];
    wire         final_round       = (round_count == 4'd10);
    wire [127:0] round_out;
    aes_round u_round (
        .state_in(state_reg),
        .round_key(current_round_key),
        .final_round(final_round),
        .state_out(round_out)
    );

    // ---- Control FSM ----
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state       <= S_IDLE;
            state_reg   <= 128'd0;
            round_count <= 4'd0;
        end else begin
            case (state)
                S_IDLE: begin
                    if (start) begin
                        state_reg   <= initial_ark_out;  // round 0 result
                        round_count <= 4'd1;
                        state       <= S_ROUND;
                    end
                end

                S_ROUND: begin
                    state_reg <= round_out;              // this round's result
                    if (round_count == 4'd10)
                        state <= S_DONE;                 // round 10 just completed
                    else
                        round_count <= round_count + 4'd1;
                end

                S_DONE: begin
                    // hold steady until reset
                end

                default: state <= S_IDLE;
            endcase
        end
    end

    assign ciphertext = state_reg;
    assign done        = (state == S_DONE);

endmodule
