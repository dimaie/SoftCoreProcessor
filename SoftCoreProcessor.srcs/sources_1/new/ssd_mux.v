module ssd_mux #(
    parameter SEL_BIT = 18 
)(
    input  wire clk,
    input  wire [7:0] val,
    output reg [6:0] seg, 
    output reg       sel  
);
    reg [20:0] counter = 0;
    always @(posedge clk) counter <= counter + 1;

    wire [6:0] seg_low;  // Patterns for Right digit (val[3:0])
    wire [6:0] seg_high; // Patterns for Left digit (val[7:4])

    hex_to_7seg dec_right (.hex(val[3:0]), .seg(seg_low));
    hex_to_7seg dec_left  (.hex(val[7:4]), .seg(seg_high));

    always @(*) begin
        if (counter[SEL_BIT] == 1'b1) begin
            sel = 1'b1;       // Power the LEFT Digit (based on your test)
            seg = seg_high;   // Show val[7:4]
        end else begin
            sel = 1'b0;       // Power the RIGHT Digit
            seg = seg_low;    // Show val[3:0]
        end
    end
endmodule