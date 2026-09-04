// SystemVerilog testbench for aes_top.v
// Full end-to-end check using the official FIPS-197 AES-128 example:
//   plaintext:  3243f6a8885a308d313198a2e0370734
//   key:        2b7e151628aed2a6abf7158809cf4f3c
//   ciphertext: 3925841d02dc09fbdc118597196a0b32
`timescale 1ns/1ps

module aes_top_tb;
    logic         clk;
    logic         rst;
    logic         start;
    logic [127:0] plaintext;
    logic [127:0] key;
    logic [127:0] ciphertext;
    logic         done;

    int error_count = 0;

    aes_top uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .plaintext(plaintext),
        .key(key),
        .ciphertext(ciphertext),
        .done(done)
    );

    // 10ns clock period
    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/aes_top_tb.vcd");
        $dumpvars(0, aes_top_tb);

        clk       = 0;
        rst       = 1;
        start     = 0;
        plaintext = 128'h3243f6a8885a308d313198a2e0370734;
        key       = 128'h2b7e151628aed2a6abf7158809cf4f3c;

        #12;
        rst = 0;
        #10;
        start = 1;
        #10;
        start = 0;

        wait (done == 1);
        #1;

        if (ciphertext === 128'h3925841d02dc09fbdc118597196a0b32) begin
            $display("PASS: ciphertext = %h", ciphertext);
        end else begin
            $display("FAIL: ciphertext = %h (expected 3925841d02dc09fbdc118597196a0b32)", ciphertext);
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

