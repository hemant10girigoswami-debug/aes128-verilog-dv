// AES single round: SubBytes -> ShiftRows -> MixColumns -> AddRoundKey
// The 'final_round' control input skips MixColumns (used only for round 10),
// matching the AES spec where the last round omits that step.

module aes_round(
    input  [127:0] state_in,
    input  [127:0] round_key,
    input          final_round,   // 1 = skip MixColumns (last round), 0 = normal round
    output [127:0] state_out
);

    wire [127:0] after_sub;
    wire [127:0] after_shift;
    wire [127:0] after_mix;
    wire [127:0] mix_stage_result;

    sub_bytes   u_sub_bytes   (.state_in(state_in),     .state_out(after_sub));
    shift_rows  u_shift_rows  (.state_in(after_sub),    .state_out(after_shift));
    mix_columns u_mix_columns (.state_in(after_shift),  .state_out(after_mix));

    // Final round skips MixColumns: feed ShiftRows' output straight through instead
    assign mix_stage_result = final_round ? after_shift : after_mix;

    add_round_key u_add_round_key (
        .state_in(mix_stage_result),
        .round_key(round_key),
        .state_out(state_out)
    );

endmodule
