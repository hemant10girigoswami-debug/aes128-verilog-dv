// AES-128 Key Expansion
// Takes the original 128-bit key and produces 11 round keys, packed into
// one flat 1408-bit output (11 * 128 = 1408 bits) to avoid using an
// unpacked array as a module port (Icarus has trouble reliably wiring
// array-type ports between a module and its instantiation).
//
// round_keys_flat[r*128 +: 128] = round key r, for r = 0..10
// (same bit-slicing convention used elsewhere in this project, e.g.
// state[i*8 +: 8] for individual bytes)
//
// Algorithm (word-based, 4 bytes per word) - FIPS-197 section 5.2:
//   w[0..3]  = the original key, split into 4 words
//   w[i], i = 4..43:
//     temp = w[i-1]
//     if i % 4 == 0:
//         temp = SubWord(RotWord(temp)) XOR Rcon[i/4]
//     w[i] = w[i-4] XOR temp
//   round_key[r] = { w[4r], w[4r+1], w[4r+2], w[4r+3] },  r = 0..10

module key_expansion(
    input  [127:0] key,
    output [1407:0] round_keys_flat
);

    wire [31:0] w [0:43];

    // Initial 4 words = the original key
    assign w[0] = key[127:96];
    assign w[1] = key[95:64];
    assign w[2] = key[63:32];
    assign w[3] = key[31:0];

    // Rcon values for i/4 = 1..10 (only the top byte is non-zero)
    reg [7:0] rcon [1:10];
    initial begin
        rcon[1]  = 8'h01;
        rcon[2]  = 8'h02;
        rcon[3]  = 8'h04;
        rcon[4]  = 8'h08;
        rcon[5]  = 8'h10;
        rcon[6]  = 8'h20;
        rcon[7]  = 8'h40;
        rcon[8]  = 8'h80;
        rcon[9]  = 8'h1b;
        rcon[10] = 8'h36;
    end

    genvar i;
    generate
        for (i = 4; i < 44; i = i + 1) begin : word_gen
            if (i % 4 == 0) begin : transform_word
                // RotWord: rotate the 4 bytes of w[i-1] left by one byte
                wire [31:0] rot_word = {w[i-1][23:0], w[i-1][31:24]};

                // SubWord: run each byte through the S-box
                wire [7:0] sub0, sub1, sub2, sub3;
                sbox s0 (.in(rot_word[31:24]), .out(sub0));
                sbox s1 (.in(rot_word[23:16]), .out(sub1));
                sbox s2 (.in(rot_word[15:8]),  .out(sub2));
                sbox s3 (.in(rot_word[7:0]),   .out(sub3));
                wire [31:0] sub_word = {sub0, sub1, sub2, sub3};

                // XOR with Rcon (only affects the top byte)
                wire [31:0] rcon_word = {rcon[i/4], 24'h000000};

                assign w[i] = w[i-4] ^ sub_word ^ rcon_word;
            end else begin : plain_word
                assign w[i] = w[i-4] ^ w[i-1];
            end
        end
    endgenerate

    // Pack every 4 words into one 128-bit round key, and pack all 11
    // round keys into the flat output
    genvar r;
    generate
        for (r = 0; r <= 10; r = r + 1) begin : round_key_gen
            assign round_keys_flat[r*128 +: 128] = {w[4*r], w[4*r+1], w[4*r+2], w[4*r+3]};
        end
    endgenerate

endmodule
