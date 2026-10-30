// SystemVerilog testbench for aes_dec_top.v
// Two checks:
//  1. Direct check: decrypt the KNOWN FIPS-197 ciphertext and confirm
//     the original plaintext comes back exactly.
//  2. Full round-trip: run aes_top (encrypt) then feed its ciphertext
//     into aes_dec_top (decrypt), confirming the original plaintext is
//     recovered - this is the valid full-cipher round-trip test (unlike
//     the single-round version that was removed from aes_inv_round_tb.sv).
`timescale 1ns/1ps

module aes_dec_top_tb;
    logic         clk;
    logic         rst;

    // ---- Direct decryption check ----
    logic         dec_start;
    logic [127:0] dec_ciphertext_in;
    logic [127:0] dec_key;
    logic [127:0] dec_plaintext_out;
    logic         dec_done;

    aes_dec_top dec_uut (
        .clk(clk), .rst(rst), .start(dec_start),
        .ciphertext(dec_ciphertext_in), .key(dec_key),
        .plaintext(dec_plaintext_out), .done(dec_done)
    );

    // ---- Full round-trip: aes_top -> aes_dec_top ----
    logic         rt_start;
    logic [127:0] rt_plaintext_in;
    logic [127:0] rt_key;
    logic [127:0] rt_ciphertext;
    logic         rt_enc_done;

    aes_top rt_enc (
        .clk(clk), .rst(rst), .start(rt_start),
        .plaintext(rt_plaintext_in), .key(rt_key),
        .ciphertext(rt_ciphertext), .done(rt_enc_done)
    );

    logic         rt_dec_start;
    logic [127:0] rt_dec_plaintext_out;
    logic         rt_dec_done;

    aes_dec_top rt_dec (
        .clk(clk), .rst(rst), .start(rt_dec_start),
        .ciphertext(rt_ciphertext), .key(rt_key),
        .plaintext(rt_dec_plaintext_out), .done(rt_dec_done)
    );

    int error_count = 0;

    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/aes_dec_top_tb.vcd");
        $dumpvars(0, aes_dec_top_tb);

        clk = 0;
        rst = 1;
        dec_start = 0;
        rt_start  = 0;
        rt_dec_start = 0;

        dec_ciphertext_in = 128'h3925841d02dc09fbdc118597196a0b32;
        dec_key           = 128'h2b7e151628aed2a6abf7158809cf4f3c;

        rt_plaintext_in = 128'h00112233445566778899aabbccddeeff;
        rt_key          = 128'h000102030405060708090a0b0c0d0e0f;

        #12;
        rst = 0;

        // ---- Test 1: direct decryption of the known FIPS-197 ciphertext ----
        #10; dec_start = 1;
        #10; dec_start = 0;
        wait (dec_done == 1);
        #1;

        if (dec_plaintext_out === 128'h3243f6a8885a308d313198a2e0370734)
            $display("PASS: direct decryption plaintext = %h", dec_plaintext_out);
        else begin
            $display("FAIL: direct decryption plaintext = %h (expected 3243f6a8885a308d313198a2e0370734)", dec_plaintext_out);
            error_count++;
        end

        // ---- Test 2: full round-trip, encrypt then decrypt ----
        rst = 1;
        #10;
        rst = 0;
        #10;
        rt_start = 1;
        #10;
        rt_start = 0;
        wait (rt_enc_done == 1);
        #10;

        rt_dec_start = 1;
        #10;
        rt_dec_start = 0;
        wait (rt_dec_done == 1);
        #1;

        if (rt_dec_plaintext_out === rt_plaintext_in)
            $display("PASS: round-trip recovered %h", rt_dec_plaintext_out);
        else begin
            $display("FAIL: round-trip gave %h (expected %h)", rt_dec_plaintext_out, rt_plaintext_in);
            error_count++;
        end

        #20;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);

        $finish;
    end
endmodule
