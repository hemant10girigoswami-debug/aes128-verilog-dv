// AES inverse round: InvShiftRows -> InvSubBytes -> AddRoundKey -> InvMixColumns
// This is the decryption-side counterpart to aes_round.v. Note the order
// is NOT simply aes_round.v reversed - it follows FIPS-197 Section 5.3's
// InvCipher structure exactly:
//   InvShiftRows, then InvSubBytes, then AddRoundKey, then InvMixColumns
// The 'final_round' control input skips InvMixColumns (used only for the
// very last round of decryption, which uses round_key[0]).

module aes_inv_round(
    input  [127:0] state_in,
    input  [127:0] round_key,
    input          final_round,   // 1 = skip InvMixColumns (last round), 0 = normal round
    output [127:0] state_out
);

    wire [127:0] after_inv_shift;
    wire [127:0] after_inv_sub;
    wire [127:0] after_ark;
    wire [127:0] after_inv_mix;

    inv_shift_rows u_inv_shift_rows (.state_in(state_in),        .state_out(after_inv_shift));
    inv_sub_bytes  u_inv_sub_bytes  (.state_in(after_inv_shift), .state_out(after_inv_sub));
    add_round_key  u_add_round_key  (.state_in(after_inv_sub), .round_key(round_key), .state_out(after_ark));
    inv_mix_columns u_inv_mix_columns (.state_in(after_ark),   .state_out(after_inv_mix));

    // Final round skips InvMixColumns: use AddRoundKey's output directly
    assign state_out = final_round ? after_ark : after_inv_mix;

endmodule
