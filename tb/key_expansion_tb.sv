// SystemVerilog testbench for key_expansion.v
// Uses the FIPS-197 Appendix A.1 key schedule example for AES-128.
// Key: 2b7e151628aed2a6abf7158809cf4f3c
//
// Spot-checks round 0, round 1, and round 10 - enough to catch errors
// in the initial load, the transformed-word path, and the plain XOR
// path, without transcribing all 11 round keys by hand:
//   round_key[0]  = 2b7e151628aed2a6abf7158809cf4f3c   (the original key)
//   round_key[1]  = a0fafe1788542cb123a339392a6c7605
//   round_key[10] = d014f9a8c9ee2589e13f0cc8b6630ca6
`timescale 1ns/1ps

module key_expansion_tb;
    logic [127:0] key;
    logic [1407:0] round_keys_flat;

    int error_count = 0;

    key_expansion uut (.key(key), .round_keys_flat(round_keys_flat));

    task automatic check(input int idx, input [127:0] expected);
        logic [127:0] actual;
        actual = round_keys_flat[idx*128 +: 128];
        if (actual === expected)
            $display("PASS: round_key[%0d] = %h", idx, actual);
        else begin
            $display("FAIL: round_key[%0d] = %h (expected %h)", idx, actual, expected);
            error_count++;
        end
    endtask

    initial begin
        $dumpfile("sim/key_expansion_tb.vcd");
        $dumpvars(0, key_expansion_tb);

        key = 128'h2b7e151628aed2a6abf7158809cf4f3c;
        #10;

        check(0,  128'h2b7e151628aed2a6abf7158809cf4f3c);
        check(1,  128'ha0fafe1788542cb123a339392a6c7605);
        check(10, 128'hd014f9a8c9ee2589e13f0cc8b6630ca6);

        #10;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);

        $finish;
    end
endmodule
