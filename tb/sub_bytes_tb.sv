// SystemVerilog testbench for sub_bytes.v
// Reuses the four sbox mappings already confirmed correct in sbox_tb.sv
// (00->63, 01->7c, ff->16, 53->ed), repeated across all 16 bytes.
`timescale 1ns/1ps

module sub_bytes_tb;
    logic [127:0] state_in;
    logic [127:0] state_out;

    int error_count = 0;

    sub_bytes uut (.state_in(state_in), .state_out(state_out));

    initial begin
        $dumpfile("sim/sub_bytes_tb.vcd");
        $dumpvars(0, sub_bytes_tb);

        // Repeat the known pattern 00,01,ff,53 four times across the state
        state_in = {4{8'h00, 8'h01, 8'hff, 8'h53}};
        #10;

        if (state_out === {4{8'h63, 8'h7c, 8'h16, 8'hed}})
            $display("PASS: SubBytes output = %h", state_out);
        else begin
            $display("FAIL: SubBytes output = %h", state_out);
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
