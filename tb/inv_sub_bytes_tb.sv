// SystemVerilog testbench for inv_sub_bytes.v
// Round-trip check: inv_sub_bytes(sub_bytes(x)) should equal x.
`timescale 1ns/1ps

module inv_sub_bytes_tb;
    logic [127:0] state_in, forward_out, inv_out;
    int error_count = 0;

    sub_bytes     u_fwd (.state_in(state_in), .state_out(forward_out));
    inv_sub_bytes u_inv (.state_in(forward_out), .state_out(inv_out));

    initial begin
        $dumpfile("sim/inv_sub_bytes_tb.vcd");
        $dumpvars(0, inv_sub_bytes_tb);

        state_in = 128'h3243f6a8885a308d313198a2e0370734;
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
