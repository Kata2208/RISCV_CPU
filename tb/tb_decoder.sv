module tb_decoder;

    logic [31:0] instruction;
    logic [4:0] rs1_addr;
    logic [4:0] rs2_addr;
    logic [4:0] rd_addr;
    logic [3:0] alu_op;
    logic alu_src;
    logic alu_a_src;
    logic [2:0] funct3;
    logic [1:0] result_src;
    logic reg_write;
    logic mem_write;
    logic branch;

    int test_num = 0;
    int pass_count = 0;

    decoder dut (
        .instruction(instruction),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .alu_op(alu_op),
        .alu_src(alu_src),
        .alu_a_src(alu_a_src),
        .funct3(funct3),
        .result_src(result_src),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .branch(branch)
    );

    task check_decode(
        string name,
        logic [31:0] test_instruction,
        logic [3:0] expected_op,
        logic expected_alu_src,
        logic expected_alu_a_src,
        logic [1:0] expected_result_src,
        logic expected_reg_write
    );
        instruction = test_instruction;
        #1;
        test_num++;
        if (alu_op == expected_op &&
            alu_src == expected_alu_src &&
            alu_a_src == expected_alu_a_src &&
            result_src == expected_result_src &&
            reg_write == expected_reg_write) begin
            $display("[PASS %0d] %s", test_num, name);
            pass_count++;
        end else begin
            $display("[FAIL %0d] %s: op=%b alu_src=%b alu_a_src=%b result_src=%b reg_write=%b",
                     test_num, name, alu_op, alu_src, alu_a_src, result_src, reg_write);
        end
    endtask

    task check_branch(string name, logic [2:0] expected_funct3);
        instruction = {
            1'b0, 6'b000000, 5'd2, 5'd1, expected_funct3,
            4'b0000, 1'b0, 7'b1100011
        };
        #1;
        test_num++;
        if (branch == 1'b1 &&
            reg_write == 1'b0 &&
            mem_write == 1'b0 &&
            funct3 == expected_funct3) begin
            $display("[PASS %0d] %s", test_num, name);
            pass_count++;
        end else begin
            $display("[FAIL %0d] %s: branch=%b reg_write=%b mem_write=%b funct3=%b",
                     test_num, name, branch, reg_write, mem_write, funct3);
        end
    endtask

    initial begin
        check_decode("ADD", {7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011},
                     4'b0000, 1'b0, 1'b0, 2'b00, 1'b1);
        check_decode("SUB", {7'b0100000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011},
                     4'b0001, 1'b0, 1'b0, 2'b00, 1'b1);
        check_decode("SRA", {7'b0100000, 5'd2, 5'd1, 3'b101, 5'd3, 7'b0110011},
                     4'b0111, 1'b0, 1'b0, 2'b00, 1'b1);
        check_decode("SLT", {7'b0000000, 5'd2, 5'd1, 3'b010, 5'd3, 7'b0110011},
                     4'b1000, 1'b0, 1'b0, 2'b00, 1'b1);
        check_decode("SLTU", {7'b0000000, 5'd2, 5'd1, 3'b011, 5'd3, 7'b0110011},
                     4'b1001, 1'b0, 1'b0, 2'b00, 1'b1);

        check_decode("ADDI", {12'd5, 5'd1, 3'b000, 5'd3, 7'b0010011},
                     4'b0000, 1'b1, 1'b0, 2'b00, 1'b1);
        check_decode("ANDI", {7'b0000000, 5'd2, 5'd1, 3'b111, 5'd3, 7'b0010011},
                     4'b0010, 1'b1, 1'b0, 2'b00, 1'b1);
        check_decode("ORI", {7'b0000000, 5'd2, 5'd1, 3'b110, 5'd3, 7'b0010011},
                     4'b0011, 1'b1, 1'b0, 2'b00, 1'b1);
        check_decode("XORI", {7'b0000000, 5'd2, 5'd1, 3'b100, 5'd3, 7'b0010011},
                     4'b0100, 1'b1, 1'b0, 2'b00, 1'b1);
        check_decode("SLTI", {7'b0000000, 5'd2, 5'd1, 3'b010, 5'd3, 7'b0010011},
                     4'b1000, 1'b1, 1'b0, 2'b00, 1'b1);
        check_decode("SLTIU", {7'b0000000, 5'd2, 5'd1, 3'b011, 5'd3, 7'b0010011},
                     4'b1001, 1'b1, 1'b0, 2'b00, 1'b1);
        check_decode("SLLI", {7'b0000000, 5'd2, 5'd1, 3'b001, 5'd3, 7'b0010011},
                     4'b0101, 1'b1, 1'b0, 2'b00, 1'b1);
        check_decode("SRLI", {7'b0000000, 5'd2, 5'd1, 3'b101, 5'd3, 7'b0010011},
                     4'b0110, 1'b1, 1'b0, 2'b00, 1'b1);
        check_decode("SRAI", {7'b0100000, 5'd2, 5'd1, 3'b101, 5'd3, 7'b0010011},
                     4'b0111, 1'b1, 1'b0, 2'b00, 1'b1);

        check_decode("LUI", {20'h12345, 5'd1, 7'b0110111},
                     4'b0000, 1'b0, 1'b0, 2'b11, 1'b1);
        check_decode("AUIPC", {20'h00001, 5'd2, 7'b0010111},
                     4'b0000, 1'b1, 1'b1, 2'b00, 1'b1);

        check_branch("BEQ", 3'b000);
        check_branch("BNE", 3'b001);
        check_branch("BLT", 3'b100);
        check_branch("BGE", 3'b101);
        check_branch("BLTU", 3'b110);
        check_branch("BGEU", 3'b111);

        if (pass_count == test_num) $display("SUCCESS");
        else                       $display("FAILURE");
        $finish;
    end

endmodule
