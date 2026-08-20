// AES AddRoundKey
// Simplest step in AES: XOR the 128-bit state with the 128-bit round key.
// No S-box, no shifting, no GF(2^8) math - just a straight bitwise XOR.
//
// Same byte layout convention as sbox/shift_rows/mix_columns:
// byte i = state_in[i*8 +: 8], and the same indexing applies to round_key.

module add_round_key(
    input  [127:0] state_in,
    input  [127:0] round_key,
    output [127:0] state_out
);

    assign state_out = state_in ^ round_key;

endmodule

