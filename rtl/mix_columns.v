// AES MixColumns
// Each column of the state is multiplied by this fixed matrix in GF(2^8):
//   | 02 03 01 01 |
//   | 01 02 03 01 |
//   | 01 01 02 03 |
//   | 03 01 01 02 |
//
// GF(2^8) rules used here:
//   - "Addition" is XOR
//   - Multiply by 1 = no-op
//   - Multiply by 2 = xtime(x): shift left by 1, then XOR with 8'h1b
//                     ONLY IF the original top bit (bit 7) was 1
//   - Multiply by 3 = xtime(x) XOR x   (since 3 = 2 XOR 1 in GF terms: 3*x = 2*x + 1*x)

module mix_columns(
    input  [127:0] state_in,
    output [127:0] state_out
);

    // xtime function: multiply-by-2 in GF(2^8)
    function [7:0] xtime;
        input [7:0] b;
        begin
            xtime = (b[7] == 1'b1) ? ((b << 1) ^ 8'h1b) : (b << 1);
        end
    endfunction

    // Multiply-by-3 built from xtime: 3*x = (2*x) XOR x
    function [7:0] mul3;
        input [7:0] b;
        begin
            mul3 = xtime(b) ^ b;
        end
    endfunction

    // Mix a single column (4 bytes in, 4 bytes out)
    // a0,a1,a2,a3 = input column bytes (row0..row3)
    // Returns the transformed column per the fixed matrix above
    task automatic mix_single_column;
        input  [7:0] a0, a1, a2, a3;
        output [7:0] b0, b1, b2, b3;
        begin
            b0 = xtime(a0) ^ mul3(a1) ^ a2        ^ a3;
            b1 = a0        ^ xtime(a1) ^ mul3(a2) ^ a3;
            b2 = a0        ^ a1        ^ xtime(a2) ^ mul3(a3);
            b3 = mul3(a0)  ^ a1        ^ a2        ^ xtime(a3);
        end
    endtask

    // State layout (same convention as sub_bytes/shift_rows):
    // byte i = state_in[i*8 +: 8]
    // Column 0 = bytes 0,1,2,3 | Column 1 = bytes 4,5,6,7
    // Column 2 = bytes 8,9,10,11 | Column 3 = bytes 12,13,14,15

    wire [7:0] c0_0, c0_1, c0_2, c0_3;
    wire [7:0] c1_0, c1_1, c1_2, c1_3;
    wire [7:0] c2_0, c2_1, c2_2, c2_3;
    wire [7:0] c3_0, c3_1, c3_2, c3_3;

    reg [7:0] o0_0, o0_1, o0_2, o0_3;
    reg [7:0] o1_0, o1_1, o1_2, o1_3;
    reg [7:0] o2_0, o2_1, o2_2, o2_3;
    reg [7:0] o3_0, o3_1, o3_2, o3_3;

    assign c0_0 = state_in[0*8  +: 8]; assign c0_1 = state_in[1*8  +: 8];
    assign c0_2 = state_in[2*8  +: 8]; assign c0_3 = state_in[3*8  +: 8];

    assign c1_0 = state_in[4*8  +: 8]; assign c1_1 = state_in[5*8  +: 8];
    assign c1_2 = state_in[6*8  +: 8]; assign c1_3 = state_in[7*8  +: 8];

    assign c2_0 = state_in[8*8  +: 8]; assign c2_1 = state_in[9*8  +: 8];
    assign c2_2 = state_in[10*8 +: 8]; assign c2_3 = state_in[11*8 +: 8];

    assign c3_0 = state_in[12*8 +: 8]; assign c3_1 = state_in[13*8 +: 8];
    assign c3_2 = state_in[14*8 +: 8]; assign c3_3 = state_in[15*8 +: 8];

    always @(*) begin
        mix_single_column(c0_0, c0_1, c0_2, c0_3, o0_0, o0_1, o0_2, o0_3);
        mix_single_column(c1_0, c1_1, c1_2, c1_3, o1_0, o1_1, o1_2, o1_3);
        mix_single_column(c2_0, c2_1, c2_2, c2_3, o2_0, o2_1, o2_2, o2_3);
        mix_single_column(c3_0, c3_1, c3_2, c3_3, o3_0, o3_1, o3_2, o3_3);
    end

    assign state_out[0*8  +: 8] = o0_0; assign state_out[1*8  +: 8] = o0_1;
    assign state_out[2*8  +: 8] = o0_2; assign state_out[3*8  +: 8] = o0_3;

    assign state_out[4*8  +: 8] = o1_0; assign state_out[5*8  +: 8] = o1_1;
    assign state_out[6*8  +: 8] = o1_2; assign state_out[7*8  +: 8] = o1_3;

    assign state_out[8*8  +: 8] = o2_0; assign state_out[9*8  +: 8] = o2_1;
    assign state_out[10*8 +: 8] = o2_2; assign state_out[11*8 +: 8] = o2_3;

    assign state_out[12*8 +: 8] = o3_0; assign state_out[13*8 +: 8] = o3_1;
    assign state_out[14*8 +: 8] = o3_2; assign state_out[15*8 +: 8] = o3_3;

endmodule
