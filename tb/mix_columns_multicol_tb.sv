// Corrected targeted testbench for mix_columns.v - checks all 4 columns
// using explicit indexed byte assignment (matching this project's
// byte convention: state[i*8 +: 8] = byte i, i counted from the LSB
// side), instead of concatenation-replication which puts bytes in the
// opposite order and was a bug in the earlier version of this test.
`timescale 1ns/1ps

module mix_columns_multicol_tb;
    logic [127:0] state_in;
    logic [127:0] state_out;

    int error_count = 0;

    mix_columns uut (.state_in(state_in), .state_out(state_out));

    initial begin
        $dumpfile("sim/mix_columns_multicol_tb.vcd");
        $dumpvars(0, mix_columns_multicol_tb);

        // Same known-good column (db,13,53,45 -> 8e,4d,a1,bc), placed
        // correctly into all 4 column positions via explicit indexing
        state_in = 128'h0;
        for (int c = 0; c < 4; c++) begin
            state_in[(4*c + 0)*8 +: 8] = 8'hdb;
            state_in[(4*c + 1)*8 +: 8] = 8'h13;
            state_in[(4*c + 2)*8 +: 8] = 8'h53;
            state_in[(4*c + 3)*8 +: 8] = 8'h45;
        end
        #10;

        $display("Full state_in  = %h", state_in);
        $display("Full state_out = %h", state_out);

        for (int c = 0; c < 4; c++) begin
            logic [31:0] col_result;
            col_result = state_out[(4*c)*8 +: 32];
            if (col_result === 32'hbca14d8e)
                $display("PASS: column %0d = %h", c, col_result);
            else begin
                $display("FAIL: column %0d = %h (expected bca14d8e)", c, col_result);
                error_count++;
            end
        end

        #10;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);

        $finish;
    end
endmodule
