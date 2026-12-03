module alu (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [3:0]  op,
    output logic [31:0] result,
    output logic        zero
);

    always_comb begin
        case (op)
            4'b0000: result = a + b;                              // ADD / ADDI
            4'b0001: result = a - b;                              // SUB / BEQ comparison
            4'b0010: result = a & b;                              // AND / ANDI
            4'b0011: result = a | b;                              // OR / ORI
            4'b0100: result = a ^ b;                              // XOR / XORI
            4'b0101: result = a << b[4:0];                        // SLL / SLLI
            4'b0110: result = a >> b[4:0];                        // SRL / SRLI
            4'b0111: result = $signed(a) >>> b[4:0];               // SRA / SRAI
            4'b1000: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT / SLTI
            4'b1001: result = (a < b) ? 32'd1 : 32'd0;             // SLTU / SLTIU
            default: result = 32'd0;
        endcase
    end

    // Zero flag: 1 if result is zero
    assign zero = (result == 32'd0);

endmodule
