module top_uart_echo (
    input  wire clk,
    output  wire sel,
    output [6:0] seg,
    input  wire uart_rx_pin, // This will be Arty IO0 (T14)
    output wire uart_tx_pin  // This will be Arty IO1 (U12)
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
    
    ssd_mux display_unit (
        .clk(clk),
        .val(rx_data), // The 8-bit wire coming from your uart_rx
        .seg(seg),     // Connect these to JB pins in XDC
        .sel(sel)      // Connect this to JB10 in XDC
    );

endmodule