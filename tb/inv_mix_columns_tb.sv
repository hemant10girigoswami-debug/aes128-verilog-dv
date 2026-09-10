// SystemVerilog testbench for inv_mix_columns.v
// Round-trip check: inv_mix_columns(mix_columns(x)) should equal x,
// checked with all 4 columns populated (never trust a single-column test
// alone - that blind spot is exactly what caused the original bug hunt).
`timescale 1ns/1ps

module inv_mix_columns_tb;
    logic [127:0] state_in, forward_out, inv_out;
    int error_count = 0;

    mix_columns     u_fwd (.state_in(state_in), .state_out(forward_out));
    inv_mix_columns u_inv (.state_in(forward_out), .state_out(inv_out));

    initial begin
        $dumpfile("sim/inv_mix_columns_tb.vcd");
        $dumpvars(0, inv_mix_columns_tb);

        // Known column (db,13,53,45) placed in all 4 column positions,
        // using the standard MSB-first byte ordering
        state_in = {4{8'hdb, 8'h13, 8'h53, 8'h45}};
        #10;

        if (inv_out === state_in)
            $display("PASS: round-trip recovered %h", inv_out);
        else begin
            $display("FAIL: round-trip gave %h (expected %h)", inv_out, state_in);
            error_count++;
        end

        #10;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);

        $finish;
    end
endmodule
