module ascii_to_hex (
    input  wire [7:0] ascii_in,
    output reg  [3:0] hex_out,
    output reg        valid
);
    always @(*) begin
        valid = 1'b1;
        if (ascii_in >= 8'h30 && ascii_in <= 8'h39)      hex_out = ascii_in[3:0];        // '0'-'9'
        else if (ascii_in >= 8'h41 && ascii_in <= 8'h46) hex_out = ascii_in[3:0] + 4'd9; // 'A'-'F'
        else if (ascii_in >= 8'h61 && ascii_in <= 8'h66) hex_out = ascii_in[3:0] + 4'd9; // 'a'-'f'
        else begin
            hex_out = 4'h0;
            valid = 1'b0;
        end
    end
endmodule