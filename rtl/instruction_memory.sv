module instruction_memory #(
    parameter string HEX_FILE = "program.hex",
    parameter int WORDS = 2048
) (
    input  logic [31:0] addr,
    output logic [31:0] instruction
);

    logic [31:0] mem [0:WORDS-1];
    string f;

    initial begin
        for (int i = 0; i < WORDS; i++) mem[i] = 32'h00000013; // NOP
        if ($value$plusargs("IMEM=%s", f)) $readmemh(f, mem);
        else                              $readmemh(HEX_FILE, mem);
    end

    assign instruction = mem[addr[$clog2(WORDS)+1:2]];

endmodule
