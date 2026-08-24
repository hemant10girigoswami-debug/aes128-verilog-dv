// SystemVerilog testbench for sbox.v
// Note: the design (sbox.v) stays plain Verilog - only the testbench changes.
`timescale 1ns/1ps

module sbox_tb;
    logic [7:0] in;
    logic [7:0] out;

    int error_count = 0;

    sbox uut (.in(in), .out(out));

    // Reusable check task - avoids repeating if/else for every test case
    task automatic check(input [7:0] test_in, input [7:0] expected);
        in = test_in;
        #10;
        if (out === expected)
            $display("PASS: %h -> %h", test_in, out);
        else begin
            $display("FAIL: %h -> %h (expected %h)", test_in, out, expected);
            error_count++;
        end
    endtask

    initial begin
        $dumpfile("sim/sbox_tb.vcd");
        $dumpvars(0, sbox_tb);

        check(8'h00, 8'h63);
        check(8'h01, 8'h7c);
        check(8'hff, 8'h16);
        check(8'h53, 8'hed);

        #10;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);

        $finish;
    end
endmodule
