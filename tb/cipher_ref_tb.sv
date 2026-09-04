// Testbench for cipher_ref.v (combinational reference, no clock).
// Two jobs:
//  1. Confirm the reference model itself reaches the correct ciphertext -
//     if this fails, the bug is in one of the math modules or their wiring.
//  2. Print every intermediate round state (s[0]..s[10]) so they can be
//     compared cycle-by-cycle against aes_top's state_reg while debugging
//     the FSM.
`timescale 1ns/1ps

module cipher_ref_tb;
    logic [127:0] plaintext;
    logic [127:0] key;
    logic [127:0] ciphertext;

    cipher_ref uut (.plaintext(plaintext), .key(key), .ciphertext(ciphertext));

    initial begin
        plaintext = 128'h3243f6a8885a308d313198a2e0370734;
        key       = 128'h2b7e151628aed2a6abf7158809cf4f3c;
        #10;

        // Print every intermediate round result via hierarchical reference
        // into the design, for comparison against aes_top's state_reg
        $display("s[0]  (after round 0)  = %h", uut.s[0]);
        $display("s[1]  (after round 1)  = %h", uut.s[1]);
        $display("s[2]  (after round 2)  = %h", uut.s[2]);
        $display("s[3]  (after round 3)  = %h", uut.s[3]);
        $display("s[4]  (after round 4)  = %h", uut.s[4]);
        $display("s[5]  (after round 5)  = %h", uut.s[5]);
        $display("s[6]  (after round 6)  = %h", uut.s[6]);
        $display("s[7]  (after round 7)  = %h", uut.s[7]);
        $display("s[8]  (after round 8)  = %h", uut.s[8]);
        $display("s[9]  (after round 9)  = %h", uut.s[9]);
        $display("s[10] (after round 10, = ciphertext) = %h", uut.s[10]);

        if (ciphertext === 128'h3925841d02dc09fbdc118597196a0b32)
            $display("PASS: reference model ciphertext = %h", ciphertext);
        else
            $display("FAIL: reference model ciphertext = %h (expected 3925841d02dc09fbdc118597196a0b32)", ciphertext);

        $finish;
    end
endmodule
