// UART Receiver (RX) - standard 8N1 framing (8 data bits, no parity, 1 stop bit)
// Designed for the Basys 3's 100 MHz onboard clock.
//
// Default CLKS_PER_BIT = 868, which is 100_000_000 / 115200, giving a
// baud rate of 115200 - a common, reliable rate for USB-UART links.
// If you want a different baud rate, recompute: CLKS_PER_BIT = CLK_HZ / BAUD.
//
// Frame timing:
//   idle (rx=1) -> start bit (rx=0, one bit period)
//   -> 8 data bits, LSB first, one bit period each
//   -> stop bit (rx=1, one bit period) -> back to idle
//
// data_valid pulses high for exactly one clock cycle once a full byte
// has been received - the receiving logic (e.g. a byte-to-128-bit
// assembler) should watch for that pulse and latch data_out that cycle.

module uart_rx #(
    parameter CLKS_PER_BIT = 868   // 100,000,000 / 115200
)(
    input        clk,
    input        rst,
    input        rx,              // serial input pin
    output reg [7:0] data_out,
    output reg   data_valid
);

    localparam S_IDLE       = 3'd0;
    localparam S_START_BIT  = 3'd1;
    localparam S_DATA_BITS  = 3'd2;
    localparam S_STOP_BIT   = 3'd3;
    localparam S_CLEANUP    = 3'd4;

    reg [2:0]  state;
    reg [15:0] clk_count;       // counts clock cycles within one bit period
    reg [2:0]  bit_index;       // which of the 8 data bits we're on
    reg [7:0]  rx_shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state       <= S_IDLE;
            clk_count   <= 16'd0;
            bit_index   <= 3'd0;
            data_valid  <= 1'b0;
            data_out    <= 8'd0;
            rx_shift_reg <= 8'd0;
        end else begin
            case (state)

                S_IDLE: begin
                    data_valid <= 1'b0;
                    clk_count  <= 16'd0;
                    bit_index  <= 3'd0;
                    if (rx == 1'b0)              // start bit detected (line goes low)
                        state <= S_START_BIT;
                end

                S_START_BIT: begin
                    // Wait to the MIDDLE of the start bit to confirm it's
                    // real (not just a glitch), then start counting data bits
                    if (clk_count == (CLKS_PER_BIT - 1) / 2) begin
                        if (rx == 1'b0) begin
                            clk_count <= 16'd0;
                            state     <= S_DATA_BITS;
                        end else begin
                            state <= S_IDLE;      // was a glitch, not a real start bit
                        end
                    end else begin
                        clk_count <= clk_count + 16'd1;
                    end
                end

                S_DATA_BITS: begin
                    // Sample once per full bit period, in the middle of each bit
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 16'd1;
                    end else begin
                        clk_count <= 16'd0;
                        rx_shift_reg[bit_index] <= rx;   // LSB first
                        if (bit_index < 3'd7) begin
                            bit_index <= bit_index + 3'd1;
                        end else begin
                            bit_index <= 3'd0;
                            state     <= S_STOP_BIT;
                        end
                    end
                end

                S_STOP_BIT: begin
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 16'd1;
                    end else begin
                        data_out   <= rx_shift_reg;
                        data_valid <= 1'b1;
                        clk_count  <= 16'd0;
                        state      <= S_CLEANUP;
                    end
                end

                S_CLEANUP: begin
                    // one-cycle pulse for data_valid, then back to idle
                    state      <= S_IDLE;
                    data_valid <= 1'b0;
                end

                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
