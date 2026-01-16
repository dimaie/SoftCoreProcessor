module uart_rx (
    input  wire clk,        // 125 MHz system clock
    input  wire rx_serial,  // The physical RX pin (W19)
    output reg [7:0] data,  // The 8-bit character output
    output reg done         // "Interrupt" pulse when char is ready
);

    // Parameters for 115200 baud @ 125MHz
    localparam CLKS_PER_BIT = 1085;
    
    // State definitions
    localparam IDLE         = 2'b00;
    localparam START_BIT    = 2'b01;
    localparam DATA_BITS    = 2'b10;
    localparam STOP_BIT     = 2'b11;

    reg [1:0]  state     = IDLE;
    reg [10:0] clk_count = 0;
    reg [2:0]  bit_index = 0; // To count 0 to 7 bits

    always @(posedge clk) begin
        case (state)
            IDLE: begin
                done <= 0;
                clk_count <= 0;
                bit_index <= 0;
                if (rx_serial == 0) // Start bit detected (line goes low)
                    state <= START_BIT;
            end

            START_BIT: begin
                // Wait until we are in the middle of the start bit
                if (clk_count == (CLKS_PER_BIT-1)/2) begin
                    clk_count <= 0;
                    state     <= DATA_BITS;
                end else begin
                    clk_count <= clk_count + 1;
                end
            end

            DATA_BITS: begin
                // Wait one full bit duration to sample the middle of the bit
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count          <= 0;
                    data[bit_index]    <= rx_serial; // Sample the wire
                    
                    if (bit_index < 7) begin
                        bit_index <= bit_index + 1;
                    end else begin
                        bit_index <= 0;
                        state     <= STOP_BIT;
                    end
                end
            end

            STOP_BIT: begin
                // Wait for the stop bit duration
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    done      <= 1; // Pulse 'done' signal
                    clk_count <= 0;
                    state     <= IDLE;
                end
            end
        endcase
    end
endmodule