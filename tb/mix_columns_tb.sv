// SystemVerilog testbench for mix_columns.v
`timescale 1ns/1ps

module mix_columns_tb;
    logic [127:0] state_in;
    logic [127:0] state_out;

    int error_count = 0;

    mix_columns uut (.state_in(state_in), .state_out(state_out));

    initial begin
        $dumpfile("sim/mix_columns_tb.vcd");
        $dumpvars(0, mix_columns_tb);

        // Zero everything, then set column 0 to the classic FIPS-197 example
        state_in = 128'h0;
        state_in[0*8 +: 8] = 8'hdb;
        state_in[1*8 +: 8] = 8'h13;
        state_in[2*8 +: 8] = 8'h53;
        state_in[3*8 +: 8] = 8'h45;
        #10;

        if (state_out[0*8 +: 8] === 8'h8e &&
            state_out[1*8 +: 8] === 8'h4d &&
            state_out[2*8 +: 8] === 8'ha1 &&
            state_out[3*8 +: 8] === 8'hbc)
            $display("PASS: column db,13,53,45 -> %h,%h,%h,%h",
                       state_out[0*8+:8], state_out[1*8+:8], state_out[2*8+:8], state_out[3*8+:8]);
        else begin
            $display("FAIL: column db,13,53,45 -> %h,%h,%h,%h (expected 8e,4d,a1,bc)",
                       state_out[0*8+:8], state_out[1*8+:8], state_out[2*8+:8], state_out[3*8+:8]);
            error_count++;
        end

        if (state_out[127:32] === 96'h0)
            $display("PASS: remaining columns stayed zero as expected");
        else begin
            $display("FAIL: remaining columns not zero -> %h", state_out[127:32]);
            error_count++;
        end

        #10;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);

        $finish;
    end
endmodule
