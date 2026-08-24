// SystemVerilog testbench for shift_rows.v
`timescale 1ns/1ps

module shift_rows_tb;
    logic [127:0] state_in;
    logic [127:0] state_out;

    int error_count = 0;

    shift_rows uut (.state_in(state_in), .state_out(state_out));

    task automatic check(input [127:0] test_in, input [127:0] expected);
        state_in = test_in;
        #10;
        if (state_out === expected)
            $display("PASS: ShiftRows output = %h", state_out);
        else begin
            $display("FAIL: ShiftRows output = %h (expected %h)", state_out, expected);
            error_count++;
        end
    endtask

    initial begin
        $dumpfile("sim/shift_rows_tb.vcd");
        $dumpvars(0, shift_rows_tb);

        // Bytes s0..s15 = 00,01,...,0F - easy to trace by eye
        check(128'h0F0E0D0C0B0A09080706050403020100,
              128'h0B06010C07020D08030E09040F0A0500);

        #10;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);

        $finish;
    end
endmodule
