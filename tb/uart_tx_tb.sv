// SystemVerilog testbench for uart_tx.v
// Pulses tx_start with a byte on data_in, then samples the 'tx' line at
// the middle of each bit period to reconstruct and verify the byte.
//
// Fix from the previous version: all stimulus changes (tx_start,
// data_in, rst) now happen on negedge clk, since uart_tx.v reacts on
// posedge clk. Changing stimulus on the opposite edge is standard
// testbench practice - it guarantees the DUT always sees a stable,
// unambiguous value at its own clock edge, with no race condition.
// The earlier version changed signals using absolute #delay values
// that could coincide with a posedge in the same simulation timestep,
// which was why only the very first byte (right after reset) failed.
`timescale 1ns/1ps

module uart_tx_tb;
    localparam CLKS_PER_BIT = 10;   // small value, fast simulation only

    logic       clk, rst;
    logic [7:0] data_in;
    logic       tx_start;
    logic       tx;
    logic       tx_busy;
    int error_count = 0;

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) uut (
        .clk(clk), .rst(rst),
        .data_in(data_in), .tx_start(tx_start),
        .tx(tx), .tx_busy(tx_busy)
    );

    always #5 clk = ~clk;

    task automatic check_byte(input [7:0] expected);
        logic [7:0] sampled;
        int i;
        begin
            @(negedge clk);
            data_in  = expected;
            tx_start = 1'b1;
            @(negedge clk);
            tx_start = 1'b0;

            // move to the middle of the start bit
            repeat (CLKS_PER_BIT/2) @(posedge clk);
            if (tx !== 1'b0) begin
                $display("FAIL: start bit was not low for byte %h", expected);
                error_count++;
            end

            // move to the middle of data bit 0
            repeat (CLKS_PER_BIT) @(posedge clk);

            for (i = 0; i < 8; i++) begin
                sampled[i] = tx;
                if (i < 7)
                    repeat (CLKS_PER_BIT) @(posedge clk);
            end

            // move to the middle of the stop bit
            repeat (CLKS_PER_BIT) @(posedge clk);
            if (tx !== 1'b1) begin
                $display("FAIL: stop bit was not high for byte %h", expected);
                error_count++;
            end

            if (sampled === expected)
                $display("PASS: transmitted and reconstructed %h", sampled);
            else begin
                $display("FAIL: reconstructed %h (expected %h)", sampled, expected);
                error_count++;
            end

            // let the module return fully to idle before the next byte
            repeat (CLKS_PER_BIT) @(posedge clk);
        end
    endtask

    initial begin
        $dumpfile("sim/uart_tx_tb.vcd");
        $dumpvars(0, uart_tx_tb);

        clk      = 0;
        rst      = 1;
        tx_start = 0;
        data_in  = 8'd0;

        repeat (4) @(negedge clk);
        rst = 0;
        repeat (4) @(negedge clk);

        check_byte(8'h41);   // 'A'
        check_byte(8'h00);
        check_byte(8'hFF);
        check_byte(8'h55);

        #50;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);

        $finish;
    end
endmodule

