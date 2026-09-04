// AES SubBytes (full 128-bit state)
// Applies the sbox module independently to each of the 16 bytes.

module sub_bytes(
    input  [127:0] state_in,
    output [127:0] state_out
);

    genvar i;

    generate
        for (i = 0; i < 16; i = i + 1) begin : sbox_inst

            sbox u_sbox (
                .in  (state_in[127 - i*8 -: 8]),
                .out (state_out[127 - i*8 -: 8])
            );

        end
    endgenerate

endmodule