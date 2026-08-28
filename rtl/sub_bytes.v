// AES SubBytes (full 128-bit state)
// Applies the sbox module independently to each of the 16 bytes.
// Same byte convention as the rest of the project: byte i = state[i*8 +: 8]

module sub_bytes(
    input  [127:0] state_in,
    output [127:0] state_out
);

    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : sbox_inst
            sbox u_sbox (
                .in(state_in[i*8 +: 8]),
                .out(state_out[i*8 +: 8])
            );
        end
    endgenerate

endmodule
