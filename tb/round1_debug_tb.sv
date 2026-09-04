`timescale 1ns/1ps

module round1_debug_tb;

    logic [127:0] state_in;
    logic [127:0] sub_out;
    logic [127:0] shift_out;
    logic [127:0] mix_out;
    logic [127:0] final_out;

    logic [127:0] round_key;

    // Modules
    sub_bytes u_sub (
        .state_in  (state_in),
        .state_out (sub_out)
    );

    shift_rows u_shift (
        .state_in  (sub_out),
        .state_out (shift_out)
    );

    mix_columns u_mix (
        .state_in  (shift_out),
        .state_out (mix_out)
    );

    add_round_key u_ark (
        .state_in  (mix_out),
        .round_key (round_key),
        .state_out (final_out)
    );

    initial begin

        // State after initial AddRoundKey
        state_in = 128'h193de3bea0f4e22b9ac68d2ae9f84808;

        // AES-128 round 1 key
        round_key = 128'ha0fafe1788542cb123a339392a6c7605;

        #10;

        $display("");
        $display("========== ROUND 1 DEBUG ==========");
        $display("Input       = %032h", state_in);
        $display("SubBytes    = %032h", sub_out);
        $display("ShiftRows   = %032h", shift_out);
        $display("MixColumns  = %032h", mix_out);
        $display("AddRoundKey = %032h", final_out);
        $display("");

        // Expected FIPS-197 intermediate values
        if (sub_out === 128'hd42711aee0bf98f1b8b45de51e415230)
            $display("PASS: SubBytes");
        else
            $display("FAIL: SubBytes");

        if (shift_out === 128'hd4bf5d30e0b452aeb84111f11e2798e5)
            $display("PASS: ShiftRows");
        else
            $display("FAIL: ShiftRows");

        if (mix_out === 128'h046681e5e0cb199a48f8d37a2806264c)
            $display("PASS: MixColumns");
        else
            $display("FAIL: MixColumns");

        if (final_out === 128'ha49c7ff2689f352b6b5bea43026a5049)
            $display("PASS: AddRoundKey");
        else
            $display("FAIL: AddRoundKey");

        $display("===================================");
        $finish;
    end

endmodule
