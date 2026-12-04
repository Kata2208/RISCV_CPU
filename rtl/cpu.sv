module cpu #(
    parameter string HEX_FILE = "program.hex"
) (
    input logic clk,
    input logic reset
);

    // Program Counter signals
    logic [31:0] pc_out;
    logic [31:0] pc_plus_4;
    logic [31:0] pc_target;
    logic [31:0] next_pc;
    logic        pc_src;
    logic        branch_taken;
    logic        eq;
    logic        lt;
    logic        ltu;

    // Instruction Memory signal
    logic [31:0] instruction;

    // Decoder outputs
    logic [3:0]  alu_op;
    logic        alu_src;
    logic        alu_a_src;
    logic        mem_read;
    logic        mem_write;
    logic [2:0]  funct3;
    logic [1:0]  result_src;
    logic        reg_write;
    logic        branch;
    logic        jump;
    logic        jalr;
    logic [4:0]  rs1_addr;
    logic [4:0]  rs2_addr;
    logic [4:0]  rd_addr;

    // Immediate Generator output
    logic [31:0] imm_out;

    // Register File signals
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;
    logic [31:0] rd_data;

    // ALU signals
    logic [31:0] alu_a;
    logic [31:0] alu_b;
    logic [31:0] alu_result;
    logic        zero;

    // Data Memory output
    logic [31:0] ram_read_data;

    // ====================
    // Control & Datapath Logic
    // ====================

    // Branch comparator
    assign eq  = (rs1_data == rs2_data);
    assign lt  = ($signed(rs1_data) < $signed(rs2_data));
    assign ltu = (rs1_data < rs2_data);

    always_comb begin
        case (instruction[14:12])
            3'b000:  branch_taken = branch & eq;  // BEQ
            3'b001:  branch_taken = branch & !eq; // BNE
            3'b100:  branch_taken = branch & lt;   // BLT
            3'b101:  branch_taken = branch & !lt;  // BGE
            3'b110:  branch_taken = branch & ltu;  // BLTU
            3'b111:  branch_taken = branch & !ltu; // BGEU
            default: branch_taken = 1'b0;
        endcase
    end

    // PC-berekeningen
    assign pc_plus_4 = pc_out + 32'd4;
    assign pc_target = pc_out + imm_out;
    assign pc_src    = jump | (branch & branch_taken);

    // Next-PC multiplexer
    always_comb begin
        if (jalr)        next_pc = alu_result & 32'hFFFF_FFFE; // JALR: (rs1 + imm) & ~1
        else if (pc_src) next_pc = pc_target;                  // JAL of genomen branch
        else             next_pc = pc_plus_4;                  // Volgende instructie
    end

    // ALU input multiplexers
    assign alu_a = alu_a_src ? pc_out : rs1_data;
    assign alu_b = alu_src ? imm_out : rs2_data;

    // Write-back multiplexer voor rd_data
    always_comb begin
        case (result_src)
            2'b00:   rd_data = alu_result;
            2'b01:   rd_data = ram_read_data;
            2'b10:   rd_data = pc_plus_4;
            2'b11:   rd_data = imm_out;
            default: rd_data = alu_result;
        endcase
    end

    // ====================
    // Module Instantiations
    // ====================

    pc pc_inst (
        .clk(clk),
        .reset(reset),
        .next_pc(next_pc),
        .pc_out(pc_out)
    );

    instruction_memory #(
        .HEX_FILE(HEX_FILE)
    ) imem_inst (
        .addr(pc_out),
        .instruction(instruction)
    );

    decoder decoder_inst (
        .instruction(instruction),
        .rs1_addr   (rs1_addr),
        .rs2_addr   (rs2_addr),
        .rd_addr    (rd_addr),
        .alu_op     (alu_op),
        .alu_src    (alu_src),
        .alu_a_src  (alu_a_src),
        .mem_read   (mem_read),
        .mem_write  (mem_write),
        .funct3     (funct3),
        .result_src (result_src),
        .reg_write  (reg_write),
        .branch     (branch),
        .jump       (jump),
        .jalr       (jalr)
    );

    imm_gen imm_gen_inst (
        .instruction(instruction),
        .imm_out    (imm_out)
    );

    regfile regfile_inst (
        .clk(clk),
        .we(reg_write),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .rs1_data(rs1_data),
        .rs2_data(rs2_data)
    );

    alu alu_inst (
        .a(alu_a),
        .b(alu_b),
        .op(alu_op),
        .result(alu_result),
        .zero(zero)
    );

    data_memory dmem_inst (
        .clk(clk),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .funct3(funct3),
        .addr(alu_result),
        .write_data(rs2_data),
        .read_data(ram_read_data)
    );

endmodule