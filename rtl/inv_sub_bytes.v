// AES InvSubBytes (full 128-bit state)
// Applies inv_sbox independently to each of the 16 bytes.
//
// Standard AES byte ordering (matching sub_bytes.v):
// byte 0 = state[127:120]
// byte 1 = state[119:112]
// ...
// byte 15 = state[7:0]

module inv_sub_bytes(
    input  [127:0] state_in,
    output [127:0] state_out
);

    genvar i;

    generate
        for (i = 0; i < 16; i = i + 1) begin : inv_sbox_inst

            inv_sbox u_inv_sbox (
                .in  (state_in[127 - i*8 -: 8]),
                .out (state_out[127 - i*8 -: 8])
            );

        end
    endgenerate

endmodule
