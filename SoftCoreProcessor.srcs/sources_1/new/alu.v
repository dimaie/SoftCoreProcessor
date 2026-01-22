module alu (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire [2:0]  opcode,
    output reg  [15:0] result,
    output wire [3:0]  flags_out // [Zero, Negative, Carry, 0]
);
    wire [16:0] add_res = a + b;
    wire [16:0] sub_res = a - b;

    always @(*) begin
        case(opcode)
            3'b000: result = a + b;
            3'b001: result = a - b;
            3'b010: result = a & b;
            3'b011: result = a | b;
            3'b100: result = a ^ b;
            default: result = 16'h0000;
        endcase
    end

    wire carry = (opcode == 3'b000) ? add_res[16] : (opcode == 3'b001 ? sub_res[16] : 1'b0);
    wire zero  = (result == 16'h0000);
    wire neg   = result[15];

    assign flags_out = {zero, neg, carry, 1'b0}; 
endmodule