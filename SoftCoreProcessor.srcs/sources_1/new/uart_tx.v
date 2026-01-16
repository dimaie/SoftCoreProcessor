module uart_tx (
    input wire clk,
    input wire tx_start,
    input [7:0] data,
    output wire tx_serial,
    output reg tx_busy = 0   // Initialize to not busy
);

    localparam CLKS_PER_BIT = 1085;
    
    localparam IDLE         = 2'b00;
    localparam START_BIT    = 2'b01;
    localparam DATA_BITS    = 2'b10;
    localparam STOP_BIT     = 2'b11;

    reg [1:0]  state     = IDLE;
    reg [10:0] clk_count = 0;
    reg [2:0]  bit_index = 0;
    reg        tx_out    = 1; // 1-bit register, default High
    reg [7:0]  data_buffer = 0; // To keep data stable during send

    assign tx_serial = tx_out;

    always @(posedge clk) begin
        case (state)
            IDLE: begin
                tx_out    <= 1; // Keep line High
                tx_busy   <= 0;
                clk_count <= 0;
                bit_index <= 0;
                if (tx_start) begin
                    data_buffer <= data; // Buffer the input
                    tx_busy     <= 1;
                    state       <= START_BIT;
                end
            end

            START_BIT: begin
                tx_out <= 0; // START BIT IS ALWAYS 0
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    state     <= DATA_BITS;
                end
            end

            DATA_BITS: begin
                tx_out <= data_buffer[bit_index]; // Put bit on wire immediately
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    if (bit_index < 7) begin
                        bit_index <= bit_index + 1;
                    end else begin
                        state <= STOP_BIT;
                    end
                end
            end

            STOP_BIT: begin
                tx_out <= 1; // STOP BIT IS ALWAYS 1
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    state <= IDLE; // Done!
                end
            end
        endcase
    end
endmodule