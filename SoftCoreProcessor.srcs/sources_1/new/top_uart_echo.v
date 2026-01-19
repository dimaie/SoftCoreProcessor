module top_uart_echo (
    input  wire clk,
    input  wire rst,
    input  wire btn_toggle,
    output wire sel,
    output [6:0] seg,
    output wire [2:0] led,
    input  wire uart_rx_pin,
    output wire uart_tx_pin  
);

    wire [7:0] rx_data;
    wire       rx_done;
    wire       tx_busy;

    // Instantiate your Receiver
    uart_rx receiver (
        .clk(clk),
        .rx_serial(uart_rx_pin),
        .data(rx_data),
        .done(rx_done)
    );

    // Instantiate your Transmitter
    uart_tx transmitter (
        .clk(clk),
        .tx_start(rx_done), // Pulse start when a byte is fully received
        .data(rx_data),     // Send back the byte we just got
        .tx_serial(uart_tx_pin),
        .tx_busy(tx_busy)
    );
    
    // State definitions
    localparam STATE_A_HI  = 3'd0;
    localparam STATE_A_LO  = 3'd1;
    localparam STATE_B_HI  = 3'd2;
    localparam STATE_B_LO  = 3'd3;
    localparam STATE_OP    = 3'd4;

    reg [2:0]  state = STATE_A_HI;
    reg [15:0] regA, regB;
    reg [7:0]  regOP;

    always @(posedge clk) begin
        if (rst) begin
            state <= STATE_A_HI;
            regA <= 16'h0; regB <= 16'h0; regOP <= 8'h0;
        end else if (rx_done) begin
            case (state)
                STATE_A_HI: begin regA[15:8] <= rx_data; state <= STATE_A_LO; end
                STATE_A_LO: begin regA[7:0]  <= rx_data; state <= STATE_B_HI; end
                STATE_B_HI: begin regB[15:8] <= rx_data; state <= STATE_B_LO; end
                STATE_B_LO: begin regB[7:0]  <= rx_data; state <= STATE_OP;   end
                STATE_OP:   begin regOP      <= rx_data; state <= STATE_A_HI; end
            endcase
        end
    end
    wire [15:0] alu_result;
    
alu my_alu (
        .a(regA),
        .b(regB),
        .opcode(regOP[2:0]), 
        .result(alu_result),
        .zero()
    );    
    
    wire display_high_byte;

    assign led[0] = (alu_result == 16'h0000); // Zero Flag
    assign led[1] = alu_result[15];           // Negative Flag (Sign bit)
    assign led[2] = display_high_byte; // Visual indicator
    
    button_toggle view_selector (
        .clk(clk),
        .rst(rst),
        .btn_in(btn_toggle), // Physical BTN1
        .state_out(display_high_byte)
    );

    // Use the module's output to drive the display mux
    wire [7:0] display_value = (display_high_byte) ? alu_result[15:8] : alu_result[7:0];
    
    ssd_mux display_unit (
        .clk(clk),
        .val(display_value), // Use the wire that switches based on display_high_byte
        .seg(seg),
        .sel(sel)
    );
endmodule