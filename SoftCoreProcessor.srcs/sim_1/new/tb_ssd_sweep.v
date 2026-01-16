`timescale 1ns / 1ps

module tb_ssd_sweep();
    reg clk;
    reg [7:0] val;
    wire [6:0] seg;
    wire sel;

    // Instantiate with SEL_BIT = 1 for fast simulation
    ssd_mux #(.SEL_BIT(1)) uut (
        .clk(clk),
        .val(val),
        .seg(seg),
        .sel(sel)
    );

    always #4 clk = ~clk; // 125MHz

    integer i;
    initial begin
        clk = 0;
        $display("Hex | Sel | Seg Pattern (ABCDEFG)");
        $display("-------------------------------");

        for (i = 0; i < 16; i = i + 1) begin
            val = {i[3:0], i[3:0]}; // Set both digits to same hex value (e.g. 0xAA)
            
            #20; // Wait for one full cycle (sel=0 and sel=1)
            // We monitor the output
            $display(" %h  |  %b  | %b", i[3:0], sel, seg);
        end
        
        #20;
        $finish;
    end
endmodule