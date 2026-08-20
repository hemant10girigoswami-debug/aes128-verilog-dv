// Testbench for sbox.v - checks a few known input/output pairs
`timescale 1ns/1ps

module sbox_tb;
    reg  [7:0] in;
    wire [7:0] out;

    sbox uut (.in(in), .out(out));

    initial begin
        $dumpfile("sim/sbox_tb.vcd");
        $dumpvars(0, sbox_tb);

        // Test known values from the S-box table
        in = 8'h00; #10;
        if (out === 8'h63) $display("PASS: 00 -> %h", out);
        else $display("FAIL: 00 -> %h (expected 63)", out);

        in = 8'h01; #10;
        if (out === 8'h7c) $display("PASS: 01 -> %h", out);
        else $display("FAIL: 01 -> %h (expected 7c)", out);

        in = 8'hff; #10;
        if (out === 8'h16) $display("PASS: ff -> %h", out);
        else $display("FAIL: ff -> %h (expected 16)", out);

        in = 8'h53; #10;
        if (out === 8'hed) $display("PASS: 53 -> %h", out);
        else $display("FAIL: 53 -> %h (expected ed)", out);

        #10;
        $finish;
    end
endmodule
