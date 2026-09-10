// AES InvMixColumns
//
// Standard AES byte ordering (matching mix_columns.v):
// byte 0 = state[127:120]
// byte 1 = state[119:112]
// ...
// byte 15 = state[7:0]
//
// Columns:
// Column 0 = s0,s1,s2,s3   = state[127:120],[119:112],[111:104],[103:96]
// Column 1 = s4,s5,s6,s7   = state[95:88],[87:80],[79:72],[71:64]
// Column 2 = s8,s9,s10,s11 = state[63:56],[55:48],[47:40],[39:32]
// Column 3 = s12,s13,s14,s15 = state[31:24],[23:16],[15:8],[7:0]
//
// Each column is multiplied by the inverse matrix:
//   | 0e 0b 0d 09 |
//   | 09 0e 0b 0d |
//   | 0d 09 0e 0b |
//   | 0b 0d 09 0e |
// Built from chained xtime calls since these coefficients are bigger
// than MixColumns' (02,03,01,01):
//   mul9(x)  = 8x ^ x            (9  = 8+1)
//   mul11(x) = 8x ^ 2x ^ x       (11 = 8+2+1, 0x0b)
//   mul13(x) = 8x ^ 4x ^ x       (13 = 8+4+1, 0x0d)
//   mul14(x) = 8x ^ 4x ^ 2x      (14 = 8+4+2, 0x0e)

module inv_mix_columns(
    input  [127:0] state_in,
    output [127:0] state_out
);

    function [7:0] xtime;
        input [7:0] b;
        begin
            xtime = (b[7] == 1'b1) ? ((b << 1) ^ 8'h1b) : (b << 1);
        end
    endfunction

    function [7:0] mul9;
        input [7:0] b;
        reg [7:0] m2, m4, m8;
        begin
            m2 = xtime(b);
            m4 = xtime(m2);
            m8 = xtime(m4);
            mul9 = m8 ^ b;
        end
    endfunction

    function [7:0] mul11;
        input [7:0] b;
        reg [7:0] m2, m4, m8;
        begin
            m2 = xtime(b);
            m4 = xtime(m2);
            m8 = xtime(m4);
            mul11 = m8 ^ m2 ^ b;
        end
    endfunction

    function [7:0] mul13;
        input [7:0] b;
        reg [7:0] m2, m4, m8;
        begin
            m2 = xtime(b);
            m4 = xtime(m2);
            m8 = xtime(m4);
            mul13 = m8 ^ m4 ^ b;
        end
    endfunction

    function [7:0] mul14;
        input [7:0] b;
        reg [7:0] m2, m4, m8;
        begin
            m2 = xtime(b);
            m4 = xtime(m2);
            m8 = xtime(m4);
            mul14 = m8 ^ m4 ^ m2;
        end
    endfunction

    task mix_single_column;
        input  [7:0] b0, b1, b2, b3;
        output [7:0] r0, r1, r2, r3;
        begin
            r0 = mul14(b0) ^ mul11(b1) ^ mul13(b2) ^ mul9(b3);
            r1 = mul9(b0)  ^ mul14(b1) ^ mul11(b2) ^ mul13(b3);
            r2 = mul13(b0) ^ mul9(b1)  ^ mul14(b2) ^ mul11(b3);
            r3 = mul11(b0) ^ mul13(b1) ^ mul9(b2)  ^ mul14(b3);
        end
    endtask

    reg [7:0] r0, r1, r2, r3;
    reg [7:0] r4, r5, r6, r7;
    reg [7:0] r8, r9, r10, r11;
    reg [7:0] r12, r13, r14, r15;

    always @(*) begin
        // Column 0
        mix_single_column(
            state_in[127:120], state_in[119:112], state_in[111:104], state_in[103:96],
            r0, r1, r2, r3
        );

        // Column 1
        mix_single_column(
            state_in[95:88], state_in[87:80], state_in[79:72], state_in[71:64],
            r4, r5, r6, r7
        );

        // Column 2
        mix_single_column(
            state_in[63:56], state_in[55:48], state_in[47:40], state_in[39:32],
            r8, r9, r10, r11
        );

        // Column 3
        mix_single_column(
            state_in[31:24], state_in[23:16], state_in[15:8], state_in[7:0],
            r12, r13, r14, r15
        );
    end

    // Put the results back using standard AES byte ordering
    assign state_out[127:120] = r0;
    assign state_out[119:112] = r1;
    assign state_out[111:104] = r2;
    assign state_out[103:96]  = r3;

    assign state_out[95:88]   = r4;
    assign state_out[87:80]   = r5;
    assign state_out[79:72]   = r6;
    assign state_out[71:64]   = r7;

    assign state_out[63:56]   = r8;
    assign state_out[55:48]   = r9;
    assign state_out[47:40]   = r10;
    assign state_out[39:32]   = r11;

    assign state_out[31:24]   = r12;
    assign state_out[23:16]   = r13;
    assign state_out[15:8]    = r14;
    assign state_out[7:0]     = r15;

endmodule
