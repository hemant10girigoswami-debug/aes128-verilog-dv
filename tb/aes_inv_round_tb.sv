// SystemVerilog testbench for aes_inv_round.v
// Self-checking via a reference model built from the same already-
// verified submodules (inv_shift_rows, inv_sub_bytes, add_round_key,
// inv_mix_columns), same technique used for aes_round_tb.sv.
//
// Note: an earlier version of this testbench also tried a "round-trip"
// check - encrypt one round with aes_round using key K, then decrypt
// that result with aes_inv_round using the SAME key K, expecting the
// original state back. That test was invalid and has been removed:
// AES's real inverse cipher (FIPS-197 InvCipher) is NOT built by
// exactly reversing one isolated round with the same key. It unwinds
// the entire round chain using round keys in reverse order across all
// 10 rounds. A true round-trip test only makes sense at the full
// top-level cipher (aes_top -> aes_dec_top), not at a single round in
// isolation.
`timescale 1ns/1ps

module aes_inv_round_tb;
    logic [127:0] state_in;
    logic [127:0] round_key;
    logic         final_round;
    logic [127:0] state_out;

    int error_count = 0;

    // ---- Module under test ----
    aes_inv_round uut (
        .state_in(state_in),
        .round_key(round_key),
        .final_round(final_round),
        .state_out(state_out)
    );

    // ---- Reference model, built from the same verified submodules ----
    logic [127:0] ref_shift, ref_sub, ref_ark, ref_mix, ref_out;

    inv_shift_rows  ref_isr   (.state_in(state_in),  .state_out(ref_shift));
    inv_sub_bytes   ref_isb   (.state_in(ref_shift), .state_out(ref_sub));
    add_round_key   ref_ark_i (.state_in(ref_sub), .round_key(round_key), .state_out(ref_ark));
    inv_mix_columns ref_imc   (.state_in(ref_ark),   .state_out(ref_mix));

    assign ref_out = final_round ? ref_ark : ref_mix;

    task automatic check_self(input [127:0] t_state, input [127:0] t_key, input t_final);
        state_in    = t_state;
        round_key   = t_key;
        final_round = t_final;
        #10;
        if (state_out === ref_out)
            $display("PASS: final_round=%0d state_out = %h", t_final, state_out);
        else begin
            $display("FAIL: final_round=%0d state_out = %h (expected %h)", t_final, state_out, ref_out);
            error_count++;
        end
    endtask

    initial begin
        $dumpfile("sim/aes_inv_round_tb.vcd");
        $dumpvars(0, aes_inv_round_tb);

        check_self(128'h3243f6a8885a308d313198a2e0370734,
                   128'h2b7e151628aed2a6abf7158809cf4f3c,
                   1'b0);
        check_self(128'h3243f6a8885a308d313198a2e0370734,
                   128'h2b7e151628aed2a6abf7158809cf4f3c,
                   1'b1);
        check_self(128'h00112233445566778899aabbccddeeff,
                   128'h000102030405060708090a0b0c0d0e0f,
                   1'b0);

        #10;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);

        $finish;
    end
endmodule
