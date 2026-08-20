// Testbench for shift_rows.v
// Uses a state where each byte equals its own index (00,01,02,...,0F)
// so the shift pattern is easy to trace by eye.
`timescale 1ns/1ps

module shift_rows_tb;
    reg  [127:0] state_in;
    wire [127:0] state_out;

    shift_rows uut (.state_in(state_in), .state_out(state_out));

    initial begin
        $dumpfile("sim/shift_rows_tb.vcd");
        $dumpvars(0, shift_rows_tb);

        // Bytes s0..s15 = 00,01,02,...,0F (s0 = LSB byte, s15 = MSB byte)
        state_in = 128'h0F0E0D0C0B0A09080706050403020100;
        #10;

        // Expected result worked out by hand from the row-shift mapping
        if (state_out === 128'h0B06010C07020D08030E09040F0A0500)
            $display("PASS: ShiftRows output = %h", state_out);
        else
            $display("FAIL: ShiftRows output = %h (expected 0B06010C07020D08030E09040F0A0500)", state_out);

        #10;
        $finish;
    end
endmodule
