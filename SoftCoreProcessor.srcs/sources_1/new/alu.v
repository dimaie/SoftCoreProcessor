module alu (
    input  wire [15:0] a,      // Input A
    input  wire [15:0] b,      // Input B
    input  wire [2:0]  opcode, // 3-bit operation selector
    output reg  [15:0] result, // 16-bit output
    output wire        zero    // 1 if result is 0
);

    // Zero flag: High if all bits of result are 0
    assign zero = (result == 16'h0000);

    always @(*) begin
        case (opcode)
            3'b000: result = a + b;       // ADD
            3'b001: result = a - b;       // SUB
            3'b010: result = a & b;       // AND
            3'b011: result = a | b;       // OR
            3'b100: result = a ^ b;       // XOR
            3'b101: result = a << 1;      // SLL (Shift Left Logical)
            3'b110: result = a >> 1;      // SRL (Shift Right Logical)
            3'b111: result = (a < b) ? 1 : 0; // SLT (Set Less Than)
            default: result = 16'h0000;
        endcase
    end
endmodule