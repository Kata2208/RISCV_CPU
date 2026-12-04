module tb_cpu;

    logic clk;
    logic reset;

    int test_num = 0;
    int pass_count = 0;

    cpu dut (
        .clk(clk),
        .reset(reset)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task run_branch_test(
        string name,
        logic [2:0] branch_funct3,
        logic [31:0] rs1_value,
        logic [31:0] rs2_value,
        logic expected_taken
    );
        reset = 1'b1;
        @(negedge clk);
        dut.imem_inst.mem[0] = {
            1'b0, 6'b000000, 5'd2, 5'd1, branch_funct3,
            4'b0100, 1'b0, 7'b1100011
        }; // Branch to PC + 8
        dut.imem_inst.mem[1] = 32'h00100193; // ADDI x3, x0, 1
        dut.imem_inst.mem[2] = 32'h00100213; // ADDI x4, x0, 1
        dut.imem_inst.mem[3] = 32'h0000006f; // JAL x0, 0
        dut.regfile_inst.regs[1] = rs1_value;
        dut.regfile_inst.regs[2] = rs2_value;
        dut.regfile_inst.regs[3] = 32'd0;
        dut.regfile_inst.regs[4] = 32'd0;
        @(negedge clk);
        reset = 1'b0;

        repeat (3) @(posedge clk);
        #1;
        test_num++;
        if (dut.regfile_inst.regs[3] == (expected_taken ? 32'd0 : 32'd1) &&
            dut.regfile_inst.regs[4] == 32'd1) begin
            $display("[PASS %0d] %s", test_num, name);
            pass_count++;
        end else begin
            $display("[FAIL %0d] %s: x3=0x%08h x4=0x%08h",
                     test_num, name, dut.regfile_inst.regs[3], dut.regfile_inst.regs[4]);
        end
    endtask

    task run_backward_loop_test;
        reset = 1'b1;
        @(negedge clk);
        dut.imem_inst.mem[0] = 32'h00300293; // ADDI x5, x0, 3
        dut.imem_inst.mem[1] = 32'hfff28293; // ADDI x5, x5, -1
        dut.imem_inst.mem[2] = 32'hfe029ee3; // BNE x5, x0, -4
        dut.imem_inst.mem[3] = 32'h00100313; // ADDI x6, x0, 1
        dut.imem_inst.mem[4] = 32'h0000006f; // JAL x0, 0
        dut.regfile_inst.regs[5] = 32'd0;
        dut.regfile_inst.regs[6] = 32'd0;
        @(negedge clk);
        reset = 1'b0;

        repeat (30) @(posedge clk);
        #1;
        test_num++;
        if (dut.regfile_inst.regs[5] == 32'd0 &&
            dut.regfile_inst.regs[6] == 32'd1) begin
            $display("[PASS %0d] Negative branch offset loop", test_num);
            pass_count++;
        end else begin
            $display("[FAIL %0d] Negative branch offset loop: x5=0x%08h x6=0x%08h",
                     test_num, dut.regfile_inst.regs[5], dut.regfile_inst.regs[6]);
        end
    endtask

    initial begin
        reset = 1'b1;

        run_branch_test("BEQ taken", 3'b000, 32'd1, 32'd1, 1'b1);
        run_branch_test("BEQ not taken", 3'b000, 32'hFFFF_FFFF, 32'd1, 1'b0);
        run_branch_test("BNE taken", 3'b001, 32'hFFFF_FFFF, 32'd1, 1'b1);
        run_branch_test("BNE not taken", 3'b001, 32'd1, 32'd1, 1'b0);
        run_branch_test("BLT taken", 3'b100, 32'hFFFF_FFFF, 32'd1, 1'b1);
        run_branch_test("BLT not taken", 3'b100, 32'd1, 32'hFFFF_FFFF, 1'b0);
        run_branch_test("BGE taken", 3'b101, 32'd1, 32'hFFFF_FFFF, 1'b1);
        run_branch_test("BGE not taken", 3'b101, 32'hFFFF_FFFF, 32'd1, 1'b0);
        run_branch_test("BLTU taken", 3'b110, 32'd1, 32'hFFFF_FFFF, 1'b1);
        run_branch_test("BLTU not taken", 3'b110, 32'hFFFF_FFFF, 32'd1, 1'b0);
        run_branch_test("BGEU taken", 3'b111, 32'hFFFF_FFFF, 32'd1, 1'b1);
        run_branch_test("BGEU not taken", 3'b111, 32'd1, 32'hFFFF_FFFF, 1'b0);

        run_backward_loop_test();

        if (pass_count == test_num) $display("SUCCESS");
        else                       $display("FAILURE");
        $finish;
    end

endmodule
