module top_uart_echo (
    input  wire clk,
    input  wire rst,
    input  wire btn_toggle,
    output wire sel,
    output wire [6:0] seg,
    output wire [3:0] led,    
    input  wire uart_rx_pin,
    output wire uart_tx_pin  
);

    // Signals
    wire [7:0] rx_data;
    wire       rx_done;
    wire [3:0] hex_nibble;
    wire       hex_valid;
    wire [15:0] alu_result;
    wire [3:0]  alu_flags;
    reg  [3:0]  flag_reg;
    
    wire       tx_busy;
    reg        tx_start = 0;
    reg  [7:0] tx_byte  = 0;

    // 1. ASCII to Hex Converter
    ascii_to_hex converter (
        .ascii_in(rx_data),
        .hex_out(hex_nibble),
        .valid(hex_valid)
    );

    // 2. UART Infrastructure
    uart_rx receiver (
        .clk(clk), 
        .rx_serial(uart_rx_pin), 
        .data(rx_data), 
        .done(rx_done)
    );
    
    uart_tx transmitter (
        .clk(clk), 
        .tx_start(tx_start), 
        .data(tx_byte), 
        .tx_serial(uart_tx_pin), 
        .tx_busy(tx_busy)
    );

    // 3. Simple Echo Logic (Replaces the complex sequencer)
    // This will send back exactly what you type as soon as it's received.
    always @(posedge clk) begin
        if (rst) begin
            tx_start <= 0;
            tx_byte  <= 0;
        end else begin
            if (rx_done && !tx_busy) begin
                tx_byte  <= rx_data;
                tx_start <= 1;
            end else begin
                tx_start <= 0;
            end
        end
    end

// 3. FSM to build 16-bit registers (4 nibbles for A, 4 for B, 4 for OP)
    reg [3:0]  state = 0;
    reg [15:0] regA, regB, regOP_reg; // Renamed to avoid conflict

    always @(posedge clk) begin
        if (rst) begin
            state <= 0;
            regA <= 0; regB <= 0; regOP_reg <= 0;
            flag_reg <= 0;
        end else if (rx_done && hex_valid) begin
            case (state)
                // Collect 4 nibbles for Reg A (States 0,1,2,3)
                0,1,2,3: begin 
                    regA <= {regA[11:0], hex_nibble}; 
                    state <= state + 1; 
                end
                // Collect 4 nibbles for Reg B (States 4,5,6,7)
                4,5,6,7: begin 
                    regB <= {regB[11:0], hex_nibble}; 
                    state <= state + 1; 
                end
                // Collect 4 nibbles for Opcode (States 8,9,10,11)
                8,9,10: begin
                    regOP_reg <= {regOP_reg[11:0], hex_nibble};
                    state <= state + 1;
                end
                11: begin 
                    regOP_reg <= {regOP_reg[11:0], hex_nibble}; 
                    state <= 0; // Reset to start
                    flag_reg <= alu_flags; // Update flags once the whole instruction is in
                end
            endcase
        end
    end

    // Update ALU instantiation to use the new 16-bit Opcode register
    alu my_alu (
        .a(regA), 
        .b(regB), 
        .opcode(regOP_reg[2:0]), // We still only need the bottom 3 bits for now
        .result(alu_result), 
        .flags_out(alu_flags)
    );    
    wire display_high;
    assign led = {display_high, flag_reg[2:0]};
    
    button_toggle view_selector (
        .clk(clk), 
        .rst(rst), 
        .btn_in(btn_toggle), 
        .state_out(display_high)
    );
    
    wire [7:0] display_val = display_high ? alu_result[15:8] : alu_result[7:0];
    ssd_mux display_unit (.clk(clk), .val(display_val), .seg(seg), .sel(sel));

endmodule