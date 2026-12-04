module instruction_memory #(
    parameter string HEX_FILE = "program.hex"
) (
    input  logic [31:0] addr,
    output logic [31:0] instruction
);

    logic [31:0] mem [0:63];

    initial begin
        for (int i = 0; i < 64; i++) mem[i] = 32'h00000013; // NOP
        $readmemh(HEX_FILE, mem);
    end

    assign instruction = mem[addr[7:2]];

endmodule
