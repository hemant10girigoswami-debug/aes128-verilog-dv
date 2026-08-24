// SystemVerilog testbench for add_round_key.v
// Uses the FIPS-197 Appendix B worked example (AES-128)
`timescale 1ns/1ps

module add_round_key_tb;
    logic [127:0] state_in;
    logic [127:0] round_key;
    logic [127:0] state_out;

    int error_count = 0;

    add_round_key uut (
        .state_in(state_in),
        .round_key(round_key),
        .state_out(state_out)
    );

    initial begin
        $dumpfile("sim/add_round_key_tb.vcd");
        $dumpvars(0, add_round_key_tb);

        state_in  = 128'h3243f6a8885a308d313198a2e0370734;
        round_key = 128'h2b7e151628aed2a6abf7158809cf4f3c;
        #10;

        if (state_out === 128'h193de3bea0f4e22b9ac68d2ae9f84808)
            $display("PASS: AddRoundKey output = %h", state_out);
        else begin
            $display("FAIL: AddRoundKey output = %h (expected 193de3bea0f4e22b9ac68d2ae9f84808)", state_out);
            error_count++;
        end

        // Self-inverse check - XOR-ing the same key again should recover the original state
        state_in = state_out;
        #10;
        if (state_out === 128'h3243f6a8885a308d313198a2e0370734)
            $display("PASS: XOR is self-inverse, recovered original state = %h", state_out);
        else begin
            $display("FAIL: could not recover original state, got %h", state_out);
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
