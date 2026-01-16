`timescale 1ns / 1ps

module uart_rx_tb();

    // 1. Signals to connect to the Unit Under Test (UUT)
    reg clk = 0;
    reg rx_serial = 1;      // UART idle state is High
    wire [7:0] data;
    wire done;

    // 2. Instantiate the UART Receiver
    uart_rx uut (
        .clk(clk),
        .rx_serial(rx_serial),
        .data(data),
        .done(done)
    );

    // 3. Generate 125MHz Clock (8ns period)
    always #4 clk = ~clk;

    // 4. The Test Procedure
    // Standard Baud 115200 at 125MHz = ~8680ns per bit
    parameter BIT_PERIOD = 8680;

    initial begin
        // Initialize
        rx_serial = 1;
        #100;

        // Simulate sending character 'A' (8'b01000001)
        // UART sends LSB first: 1, 0, 0, 0, 0, 1, 0
        
        // Start Bit (0)
        rx_serial = 0;
        #(BIT_PERIOD);

        // Data Bits
        rx_serial = 1; #(BIT_PERIOD); // Bit 0
        rx_serial = 0; #(BIT_PERIOD); // Bit 1
        rx_serial = 0; #(BIT_PERIOD); // Bit 2
        rx_serial = 0; #(BIT_PERIOD); // Bit 3
        rx_serial = 0; #(BIT_PERIOD); // Bit 4
        rx_serial = 0; #(BIT_PERIOD); // Bit 5
        rx_serial = 1; #(BIT_PERIOD); // Bit 6
        rx_serial = 0; #(BIT_PERIOD); // Bit 7

        // Stop Bit (1)
        rx_serial = 1;
        #(BIT_PERIOD);

        #1000;
        $finish; // End simulation
    end

endmodule