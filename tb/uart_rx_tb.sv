// SystemVerilog testbench for uart_rx.v
// Simulates real UART frames (start bit, 8 data bits LSB-first, stop bit)
// by driving the 'rx' line, and checks the module reconstructs each byte.
// Also checks that a short glitch on the line is NOT mistaken for a byte.
//
// Design notes:
//  - A monitor records every data_valid pulse as it happens. (An earlier
//    version waited for data_valid AFTER sending the whole frame, but the
//    pulse fires during the stop bit - before the frame finishes - so that
//    wait never ended and the simulation hung.)
//  - All stimulus changes happen on negedge clk, since uart_rx.v samples on
//    posedge clk (same race-avoidance rule as uart_tx_tb.sv).
//  - A small CLKS_PER_BIT keeps simulation fast. On real hardware it is 868
//    (100 MHz clock / 115200 baud).
`timescale 1ns/1ps

module uart_rx_tb;
    localparam CLKS_PER_BIT = 10;

    logic       clk, rst, rx;
    logic [7:0] data_out;
    logic       data_valid;
    int         error_count = 0;

    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) uut (
        .clk(clk), .rst(rst), .rx(rx),
        .data_out(data_out), .data_valid(data_valid)
    );

    always #5 clk = ~clk;

    // ---- Monitor: record every received byte as it happens ----
    int         valid_count = 0;
    logic [7:0] captured;
    always @(posedge clk) begin
        if (data_valid) begin
            captured    = data_out;
            valid_count = valid_count + 1;
        end
    end

    // ---- Drive one full UART frame onto the rx line ----
    task automatic send_byte(input [7:0] b);
        int i;
        begin
            @(negedge clk);
            rx = 1'b0;                               // start bit
            repeat (CLKS_PER_BIT) @(negedge clk);
            for (i = 0; i < 8; i++) begin            // data bits, LSB first
                rx = b[i];
                repeat (CLKS_PER_BIT) @(negedge clk);
            end
            rx = 1'b1;                               // stop bit
            repeat (CLKS_PER_BIT) @(negedge clk);
        end
    endtask

    task automatic check_byte(input [7:0] expected);
        int count_before;
        begin
            count_before = valid_count;
            send_byte(expected);
            repeat (5) @(posedge clk);               // allow the last pulse to land
            if (valid_count !== count_before + 1)
                begin
                    $display("FAIL: byte %h gave %0d data_valid pulses (expected 1)",
                             expected, valid_count - count_before);
                    error_count++;
                end
            else if (captured === expected)
                $display("PASS: received %h", captured);
            else begin
                $display("FAIL: received %h (expected %h)", captured, expected);
                error_count++;
            end
        end
    endtask

    // A 2-cycle low blip is far shorter than a start bit - must be ignored
    task automatic check_glitch_ignored;
        int count_before;
        begin
            count_before = valid_count;
            @(negedge clk);
            rx = 1'b0;
            repeat (2) @(negedge clk);
            rx = 1'b1;
            repeat (3 * CLKS_PER_BIT) @(negedge clk);
            if (valid_count === count_before)
                $display("PASS: glitch on rx line was ignored");
            else begin
                $display("FAIL: glitch was wrongly accepted as a byte");
                error_count++;
            end
        end
    endtask

    initial begin
        $dumpfile("sim/uart_rx_tb.vcd");
        $dumpvars(0, uart_rx_tb);

        clk = 0;
        rst = 1;
        rx  = 1'b1;                                  // idle line is high
        repeat (4) @(negedge clk);
        rst = 0;
        repeat (4) @(negedge clk);

        check_byte(8'h41);                           // 'A'
        check_byte(8'h00);
        check_byte(8'hFF);
        check_byte(8'h55);
        check_byte(8'hA5);
        check_glitch_ignored();
        check_byte(8'h3C);                           // still works after a glitch

        #50;
        if (error_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", error_count);
        $finish;
    end

    // Safety net: never let a broken run hang forever
    initial begin
        #200000;
        $display("FAIL: testbench timed out");
        $finish;
    end
endmodule

