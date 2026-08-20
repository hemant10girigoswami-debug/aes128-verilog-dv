// Testbench for mix_columns.v
// Uses two widely-cited MixColumns test vectors (Rijndael/FIPS-197 examples):
//   Column {db,13,53,45} -> {8e,4d,a1,bc}   (placed in state column 0)
//   Column {d4,bf,5d,30} -> {04,66,81,e5}   (placed in state column 1)
// Columns 2 and 3 are left as zero and should remain zero (multiplying
// an all-zero column by any matrix still gives all-zero).
`timescale 1ns/1ps

module mix_columns_tb;
    reg  [127:0] state_in;
    wire [127:0] state_out;

    mix_columns uut (.state_in(state_in), .state_out(state_out));

    initial begin
        $dumpfile("sim/mix_columns_tb.vcd");
        $dumpvars(0, mix_columns_tb);

        // Test 1: all-zero column sanity check
        state_in = 128'h0;
        #10;
        if (state_out === 128'h0)
            $display("PASS: all-zero column -> %h", state_out);
        else
            $display("FAIL: all-zero column -> %h (expected 0)", state_out);

        // Test 2: known vectors in column0 and column1, columns 2/3 zero
        state_in = 128'h0000000000000000305dbfd4455313db;
        #10;
        if (state_out === 128'h0000000000000000e5816604bca14d8e)
            $display("PASS: MixColumns output = %h", state_out);
        else
            $display("FAIL: MixColumns output = %h (expected 0000000000000000e5816604bca14d8e)", state_out);

        #10;
        $finish;
    end
endmodule
