// AES InvShiftRows
//
// Standard AES byte ordering (matching shift_rows.v):
// byte 0 = state[127:120]
// byte 1 = state[119:112]
// ...
// byte 15 = state[7:0]
//
//        Column 0   Column 1   Column 2   Column 3
// Row 0     s0         s4         s8        s12
// Row 1     s1         s5         s9        s13
// Row 2     s2         s6         s10       s14
// Row 3     s3         s7         s11       s15
//
// InvShiftRows undoes shift_rows.v exactly:
// Row 0: no shift
// Row 1: right 1  (undoes left-1)
// Row 2: right 2  (a 4-element row shifted by 2 is its own inverse,
//                  so this is identical to shift_rows.v's row 2)
// Row 3: right 3, i.e. left 1  (undoes left-3, which is the same as
//                  a right-1 rotation on a 4-element row)

module inv_shift_rows(
    input  [127:0] state_in,
    output [127:0] state_out
);

    // Row 0 - unchanged

    assign state_out[127:120] = state_in[127:120]; // s0 -> s0
    assign state_out[95:88]   = state_in[95:88];   // s4 -> s4
    assign state_out[63:56]   = state_in[63:56];   // s8 -> s8
    assign state_out[31:24]   = state_in[31:24];   // s12 -> s12


    // Row 1 - shift right by 1 (inverse of shift_rows.v's left-by-1)

    assign state_out[119:112] = state_in[23:16];   // s13 -> s1
    assign state_out[87:80]   = state_in[119:112]; // s1  -> s5
    assign state_out[55:48]   = state_in[87:80];   // s5  -> s9
    assign state_out[23:16]   = state_in[55:48];   // s9  -> s13


    // Row 2 - shift by 2 (self-inverse, same as shift_rows.v's row 2)

    assign state_out[111:104] = state_in[47:40];   // s10 -> s2
    assign state_out[79:72]   = state_in[15:8];    // s14 -> s6
    assign state_out[47:40]   = state_in[111:104]; // s2  -> s10
    assign state_out[15:8]    = state_in[79:72];   // s6  -> s14


    // Row 3 - shift right by 3, i.e. left by 1 (inverse of shift_rows.v's left-by-3)

    assign state_out[103:96] = state_in[71:64];    // s7  -> s3
    assign state_out[71:64]  = state_in[39:32];    // s11 -> s7
    assign state_out[39:32]  = state_in[7:0];       // s15 -> s11
    assign state_out[7:0]    = state_in[103:96];    // s3  -> s15

endmodule
