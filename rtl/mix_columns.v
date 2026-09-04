// AES MixColumns
//
// Standard AES byte ordering:
// byte 0 = state[127:120]
// byte 1 = state[119:112]
// ...
// byte 15 = state[7:0]
//
// Columns:
// Column 0 = s0,s1,s2,s3
// Column 1 = s4,s5,s6,s7
// Column 2 = s8,s9,s10,s11
// Column 3 = s12,s13,s14,s15

module mix_columns(
    input  [127:0] state_in,
    output [127:0] state_out
);

    // Multiply a byte by 2 in GF(2^8)
    function [7:0] xtime;
        input [7:0] b;

        begin
            xtime = (b[7] == 1'b1) ?
                    ((b << 1) ^ 8'h1b) :
                    (b << 1);
        end
    endfunction


    // Multiply by 3
    function [7:0] xtime3;
        input [7:0] b;

        begin
            xtime3 = xtime(b) ^ b;
        end
    endfunction


    // Mix one AES column
    task mix_single_column;

        input  [7:0] b0;
        input  [7:0] b1;
        input  [7:0] b2;
        input  [7:0] b3;

        output [7:0] r0;
        output [7:0] r1;
        output [7:0] r2;
        output [7:0] r3;

        begin

            r0 = xtime(b0)^xtime3(b1)^b2^ b3;

            r1 = b0^xtime(b1)^xtime3(b2)^b3;

            r2 = b0^b1^xtime(b2)^xtime3(b3);

            r3 = xtime3(b0)^b1^b2^xtime(b3);

        end

    endtask


    reg [7:0] r0, r1, r2, r3;
    reg [7:0] r4, r5, r6, r7;
    reg [7:0] r8, r9, r10, r11;
    reg [7:0] r12, r13, r14, r15;


    always @(*) begin

        // Column 0
        mix_single_column(
            state_in[127:120],
            state_in[119:112],
            state_in[111:104],
            state_in[103:96],

            r0, r1, r2, r3
        );


        // Column 1
        mix_single_column(
            state_in[95:88],
            state_in[87:80],
            state_in[79:72],
            state_in[71:64],

            r4, r5, r6, r7
        );


        // Column 2
        mix_single_column(
            state_in[63:56],
            state_in[55:48],
            state_in[47:40],
            state_in[39:32],

            r8, r9, r10, r11
        );


        // Column 3
        mix_single_column(
            state_in[31:24],
            state_in[23:16],
            state_in[15:8],
            state_in[7:0],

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