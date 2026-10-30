// AES-128 text encryption/decryption demo
// Takes a real 16-character ASCII message, encrypts it with aes_top,
// shows the (unreadable) ciphertext, then decrypts it with
// aes_decrypt_top and confirms the original readable text comes back.
//
// A 16-character string is exactly 128 bits, so it fits in one AES
// block with no padding needed - perfect for a simple demo.
//
// Note: in SystemVerilog, a string literal assigned to a packed vector
// places the FIRST character in the HIGHEST bits (e.g. "AB" becomes
// 16'h4142, with 'A'=0x41 at bits[15:8]) - this matches this project's
// byte convention exactly (byte 0 = state[127:120]), so no manual
// byte-reordering is needed to load the message.
`timescale 1ns/1ps

module aes_text_demo_tb;
    logic         clk;
    logic         rst;

    // ---- Encryption side ----
    logic         enc_start;
    logic [127:0] plaintext_in;
    logic [127:0] key;
    logic [127:0] ciphertext;
    logic         enc_done;

    aes_top u_enc (
        .clk(clk), .rst(rst), .start(enc_start),
        .plaintext(plaintext_in), .key(key),
        .ciphertext(ciphertext), .done(enc_done)
    );

    // ---- Decryption side ----
    logic         dec_start;
    logic [127:0] plaintext_out;
    logic         dec_done;

    aes_decrypt_top u_dec (
        .clk(clk), .rst(rst), .start(dec_start),
        .ciphertext(ciphertext), .key(key),
        .plaintext(plaintext_out), .done(dec_done)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/aes_text_demo_tb.vcd");
        $dumpvars(0, aes_text_demo_tb);

        clk = 0;
        rst = 1;
        enc_start = 0;
        dec_start = 0;

        // Exactly 16 characters - fits one AES block with no padding
        plaintext_in = "Hemant AES 128 !";
        key           = 128'h2b7e151628aed2a6abf7158809cf4f3c;

        #12;
        rst = 0;

        $display("========================================");
        $display(" Original message (text) : %s", plaintext_in);
        $display(" Original message (hex)  : %h", plaintext_in);
        $display("========================================");

        // Encrypt
        #10; enc_start = 1;
        #10; enc_start = 0;
        wait (enc_done == 1);
        #1;

        $display(" Encrypted (ciphertext, hex)      : %h", ciphertext);
        $display(" Encrypted (ciphertext, as chars) : %s   <- unreadable, as expected", ciphertext);
        $display("========================================");

        // Decrypt
        #10; dec_start = 1;
        #10; dec_start = 0;
        wait (dec_done == 1);
        #1;

        $display(" Decrypted message (hex)  : %h", plaintext_out);
        $display(" Decrypted message (text) : %s", plaintext_out);
        $display("========================================");

        if (plaintext_out === plaintext_in)
            $display(" PASS: recovered text matches the original exactly.");
        else
            $display(" FAIL: recovered text does NOT match the original.");

        #20;
        $finish;
    end
endmodule
