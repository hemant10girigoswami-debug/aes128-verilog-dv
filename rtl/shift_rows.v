// AES ShiftRows
// State layout: 128-bit state_in is 16 bytes, byte i = state_in[i*8 +: 8]
// Column-major: byte0..3 = column0 (row0..row3), byte4..7 = column1, etc.
//
//   Column:   0    1    2    3
//   Row0:   s0   s4   s8   s12
//   Row1:   s1   s5   s9   s13
//   Row2:   s2   s6   s10  s14
//   Row3:   s3   s7   s11  s15
//
// ShiftRows: row r is cyclically shifted LEFT by r positions.
//   Row0: no shift
//   Row1: shift left 1  -> s5, s9, s13, s1
//   Row2: shift left 2  -> s10, s14, s2, s6
//   Row3: shift left 3  -> s15, s3, s7, s11

module shift_rows(
    input  [127:0] state_in,
    output [127:0] state_out
);
    // Row 0 - unchanged
    assign state_out[0*8   +: 8] = state_in[0*8  +: 8];   // s0  -> s0
    assign state_out[4*8   +: 8] = state_in[4*8  +: 8];   // s4  -> s4
    assign state_out[8*8   +: 8] = state_in[8*8  +: 8];   // s8  -> s8
    assign state_out[12*8  +: 8] = state_in[12*8 +: 8];   // s12 -> s12

    // Row 1 - shift left by 1
    assign state_out[1*8   +: 8] = state_in[5*8  +: 8];   // s5  -> s1
    assign state_out[5*8   +: 8] = state_in[9*8  +: 8];   // s9  -> s5
    assign state_out[9*8   +: 8] = state_in[13*8 +: 8];   // s13 -> s9
    assign state_out[13*8  +: 8] = state_in[1*8  +: 8];   // s1  -> s13

    // Row 2 - shift left by 2
    assign state_out[2*8   +: 8] = state_in[10*8 +: 8];   // s10 -> s2
    assign state_out[6*8   +: 8] = state_in[14*8 +: 8];   // s14 -> s6
    assign state_out[10*8  +: 8] = state_in[2*8  +: 8];   // s2  -> s10
    assign state_out[14*8  +: 8] = state_in[6*8  +: 8];   // s6  -> s14

    // Row 3 - shift left by 3
    assign state_out[3*8   +: 8] = state_in[15*8 +: 8];   // s15 -> s3
    assign state_out[7*8   +: 8] = state_in[3*8  +: 8];   // s3  -> s7
    assign state_out[11*8  +: 8] = state_in[7*8  +: 8];   // s7  -> s11
    assign state_out[15*8  +: 8] = state_in[11*8 +: 8];   // s11 -> s15

endmodule
