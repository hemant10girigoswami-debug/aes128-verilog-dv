// Combinational reference AES-128 cipher - NOT part of the final design.
// Chains key_expansion + add_round_key + 10 aes_round instances directly,
// with no clock or FSM at all. Used only to isolate whether a bug lives
// in the math modules (already individually verified) or in aes_top's
// FSM sequencing, by comparing this instant combinational result against
// aes_top's clocked result for the same plaintext/key.

module cipher_ref(
    input  [127:0] plaintext,
    input  [127:0] key,
    output [127:0] ciphertext
);

    wire [1407:0] round_keys_flat;
    key_expansion u_key_exp (.key(key), .round_keys_flat(round_keys_flat));

    wire [127:0] rk [0:10];
    genvar g;
    generate
        for (g = 0; g <= 10; g = g + 1) begin : rk_slice
            assign rk[g] = round_keys_flat[g*128 +: 128];
        end
    endgenerate

    wire [127:0] s [0:10];   // s[0] = after round 0, s[10] = ciphertext

    add_round_key u_r0 (.state_in(plaintext), .round_key(rk[0]), .state_out(s[0]));

    genvar r;
    generate
        for (r = 1; r <= 10; r = r + 1) begin : round_chain
            aes_round u_r (
                .state_in(s[r-1]),
                .round_key(rk[r]),
                .final_round(r == 10),
                .state_out(s[r])
            );
        end
    endgenerate

    assign ciphertext = s[10];

endmodule
