// SystemVerilog testbench for aes_round.v
// Self-checking via a reference model: instead of hardcoding a "golden"
// hex answer, this testbench wires the same four already-verified
// submodules (sub_bytes, shift_rows, mix_columns, add_round_key)
// together directly, and checks that aes_round.v produces the exact
// same result. This verifies aes_round.v composes the pieces in the
// right order with the right final_round behavior, building on the
// correctness already proven for each submodule individually.
`timescale 1ns/1ps

module aes_round_tb;
    logic [127:0] state_in;
    logic [127:0] round_key;
    logic         final_round;
    logic [127:0] state_out;       // from the module under test

    int error_count = 0;

    // ---- Module under test ----
    aes_round uut (
        .state_in(state_in),
        .round_key(round_key),
        .final_round(final_round),
        .state_out(state_out)
    );

    // ---- Reference model, built from the same verified submodules ----
    logic [127:0] ref_sub, ref_shift, ref_mix, ref_stage, ref_out;

    sub_bytes   ref_sb (.state_in(state_in),    .state_out(ref_sub));
    shift_rows  ref_sr (.state_in(ref_sub),     .state_out(ref_shift));
    mix_columns ref_mc (.state_in(ref_shift),   .state_out(ref_mix));

    assign ref_stage = final_round ? ref_shift : ref_mix;

    add_round_key ref_ark (
        .state_in(ref_stage),
        .round_key(round_key),
        .state_out(ref_out)
    );

    task automatic check(input [127:0] t_state, input [127:0] t_key, input t_final);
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
        $dumpfile("sim/aes_round_tb.vcd");
        $dumpvars(0, aes_round_tb);

        // Normal round (MixColumns included) - FIPS-197 example plaintext/key
        check(128'h3243f6a8885a308d313198a2e0370734,
              128'h2b7e151628aed2a6abf7158809cf4f3c,
              1'b0);

        // Final round (MixColumns skipped)
        check(128'h3243f6a8885a308d313198a2e0370734,
              128'h2b7e151628aed2a6abf7158809cf4f3c,
              1'b1);

        // A second, different input to make sure it's not a coincidence
        check(128'h00112233445566778899aabbccddeeff,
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
