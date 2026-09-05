// SystemVerilog testbench for inv_sbox.v
// Round-trip check: inv_sbox(sbox(x)) should equal x for any x.
// Reuses the already-verified sbox module rather than needing new
// external "golden" values.
`timescale 1ns/1ps

module inv_sbox_tb;
    logic [7:0] x, forward_out, inv_out;
    int error_count = 0;

    sbox     u_fwd (.in(x), .out(forward_out));
    inv_sbox u_inv (.in(forward_out), .out(inv_out));

    task automatic check(input [7:0] test_x);
        x = test_x;
        #10;
        if (inv_out === test_x)
            $display("PASS: sbox(%h)=%h, inv_sbox(that)=%h", test_x, forward_out, inv_out);
        else begin
            $display("FAIL: sbox(%h)=%h, inv_sbox(that)=%h (expected %h)", test_x, forward_out, inv_out, test_x);
            error_count++;
        end
    endtask

    initial begin
        $dumpfile("sim/inv_sbox_tb.vcd");
        $dumpvars(0, inv_sbox_tb);

        check(8'h00);
        check(8'h01);
        check(8'hff);
        check(8'h53);
        check(8'h7c);
        check(8'ha5);

        #10;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);

        $finish;
    end
endmodule
