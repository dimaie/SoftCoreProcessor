module button_toggle (
    input  wire clk,
    input  wire rst,
    input  wire btn_in,    // Raw input from physical button
    output reg  state_out  // Toggling state (0 or 1)
);
    reg btn_sync; 
    reg btn_last;

    always @(posedge clk) begin
        if (rst) begin
            state_out <= 1'b0;
            btn_sync  <= 1'b0;
            btn_last  <= 1'b0;
        end else begin
            // Double-buffer to synchronize and prevent metastability
            btn_sync <= btn_in;
            btn_last <= btn_sync;

            // Trigger toggle only on the "Rising Edge" (0 to 1 transition)
            if (btn_sync && !btn_last) begin
                state_out <= ~state_out;
            end
        end
    end
endmodule