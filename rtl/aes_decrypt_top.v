// AES-128 decryption top-level module: control FSM + datapath
// Mirrors aes_top.v's structure, but runs FIPS-197's InvCipher:
//   Round 0: AddRoundKey with round_key[10] (applied to the ciphertext)
//   Rounds using round_key[9] down to round_key[1]: full aes_inv_round
//   Final round, using round_key[0]: aes_inv_round with final_round=1
//     (skips InvMixColumns)
//
// One round is processed per clock cycle, same timing structure as
// aes_top.v. Assert 'start' for one cycle while idle to begin;
// 'done' goes high once the recovered plaintext is ready.

module aes_decrypt_top(
    input         clk,
    input         rst,
    input         start,
    input  [127:0] ciphertext,
    input  [127:0] key,
    output [127:0] plaintext,
    output        done
);

    // ---- FSM states ----
    localparam S_IDLE  = 2'd0;
    localparam S_ROUND = 2'd1;
    localparam S_DONE  = 2'd2;

    reg [1:0]   state;
    reg [127:0] state_reg;
    reg [3:0]   round_count;   // counts DOWN: 9,8,...,1,0

    // ---- Key Expansion: same 11 round keys as encryption ----
    wire [1407:0] round_keys_flat;
    key_expansion u_key_exp (
        .key(key),
        .round_keys_flat(round_keys_flat)
    );

    // ---- Round 0 of decryption: AddRoundKey with round_key[10] ----
    wire [127:0] round_key10 = round_keys_flat[10*128 +: 128];
    wire [127:0] initial_ark_out;
    add_round_key u_ark10 (
        .state_in(ciphertext),
        .round_key(round_key10),
        .state_out(initial_ark_out)
    );

    // ---- Main inverse-round datapath, reused for each round ----
    wire [127:0] current_round_key = round_keys_flat[round_count*128 +: 128];
    wire         final_round       = (round_count == 4'd0);
    wire [127:0] round_out;
    aes_inv_round u_inv_round (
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
                        state_reg   <= initial_ark_out;  // decryption round 0 result
                        round_count <= 4'd9;              // first inverse round uses RK9
                        state       <= S_ROUND;
                    end
                end

                S_ROUND: begin
                    state_reg <= round_out;
                    if (round_count == 4'd0)
                        state <= S_DONE;                 // just used RK0, final round done
                    else
                        round_count <= round_count - 4'd1;
                end

                S_DONE: begin
                    // hold steady until reset
                end

                default: state <= S_IDLE;
            endcase
        end
    end

    assign plaintext = state_reg;
    assign done       = (state == S_DONE);

endmodule
