// UART Transmitter (TX) - standard 8N1 framing (8 data bits, no parity, 1 stop bit)
// Mirrors uart_rx.v's structure and timing parameters.
//
// Default CLKS_PER_BIT = 868 (100,000,000 / 115200), matching uart_rx.v.
//
// Usage: present a byte on data_in, pulse tx_start high for exactly one
// clock cycle. tx_busy goes high immediately and stays high until the
// full frame (start bit + 8 data bits + stop bit) has been sent, at
// which point tx_busy drops and the module is ready for the next byte.
// Do not pulse tx_start again while tx_busy is high.

module uart_tx #(
    parameter CLKS_PER_BIT = 868
)(
    input        clk,
    input        rst,
    input  [7:0] data_in,
    input        tx_start,
    output reg   tx,
    output reg   tx_busy
);

    localparam S_IDLE      = 3'd0;
    localparam S_START_BIT = 3'd1;
    localparam S_DATA_BITS = 3'd2;
    localparam S_STOP_BIT  = 3'd3;
    localparam S_CLEANUP   = 3'd4;

    reg [2:0]  state;
    reg [15:0] clk_count;
    reg [2:0]  bit_index;
    reg [7:0]  tx_shift_reg;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state        <= S_IDLE;
            clk_count    <= 16'd0;
            bit_index    <= 3'd0;
            tx           <= 1'b1;      // idle line is high
            tx_busy      <= 1'b0;
            tx_shift_reg <= 8'd0;
        end else begin
            case (state)

                S_IDLE: begin
                    tx <= 1'b1;
                    if (tx_start) begin
                        tx_shift_reg <= data_in;
                        tx_busy      <= 1'b1;
                        clk_count    <= 16'd0;
                        state        <= S_START_BIT;
                    end else begin
                        tx_busy <= 1'b0;
                    end
                end

                S_START_BIT: begin
                    tx <= 1'b0;         // start bit
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 16'd1;
                    end else begin
                        clk_count <= 16'd0;
                        bit_index <= 3'd0;
                        state     <= S_DATA_BITS;
                    end
                end

                S_DATA_BITS: begin
                    tx <= tx_shift_reg[bit_index];   // LSB first
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 16'd1;
                    end else begin
                        clk_count <= 16'd0;
                        if (bit_index < 3'd7) begin
                            bit_index <= bit_index + 3'd1;
                        end else begin
                            state <= S_STOP_BIT;
                        end
                    end
                end

                S_STOP_BIT: begin
                    tx <= 1'b1;         // stop bit
                    if (clk_count < CLKS_PER_BIT - 1) begin
                        clk_count <= clk_count + 16'd1;
                    end else begin
                        clk_count <= 16'd0;
                        state     <= S_CLEANUP;
                    end
                end

                S_CLEANUP: begin
                    tx_busy <= 1'b0;
                    state   <= S_IDLE;
                end

                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
