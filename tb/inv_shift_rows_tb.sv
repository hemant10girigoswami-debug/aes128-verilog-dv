// SystemVerilog testbench for inv_shift_rows.v
// Round-trip check: inv_shift_rows(shift_rows(x)) should equal x.
`timescale 1ns/1ps

module inv_shift_rows_tb;
    logic [127:0] state_in, forward_out, inv_out;
    int error_count = 0;

    shift_rows     u_fwd (.state_in(state_in), .state_out(forward_out));
    inv_shift_rows u_inv (.state_in(forward_out), .state_out(inv_out));

    initial begin
        $dumpfile("sim/inv_shift_rows_tb.vcd");
        $dumpvars(0, inv_shift_rows_tb);
        state_in = 128'h000102030405060708090A0B0C0D0E0F;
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
