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

    task check_register(string name, logic [31:0] value, logic [31:0] expected);
        test_num++;
        if (value == expected) begin
            $display("[PASS %0d] %s", test_num, name);
            pass_count++;
        end else begin
            $display("[FAIL %0d] %s: got 0x%08h, expected 0x%08h",
                     test_num, name, value, expected);
        end
    endtask

    initial begin
        reset = 1'b1;
        #1;
        dut.imem_inst.mem[0] = 32'h123450b7; // LUI x1, 0x12345
        dut.imem_inst.mem[1] = 32'h00001117; // AUIPC x2, 0x1
        dut.imem_inst.mem[2] = 32'h00000013; // NOP
        #8;
        reset = 1'b0;

        #21;
        check_register("LUI writes x1", dut.regfile_inst.regs[1], 32'h1234_5000);
        check_register("AUIPC writes x2 using PC 4", dut.regfile_inst.regs[2], 32'h0000_1004);

        if (pass_count == test_num) $display("SUCCESS");
        else                       $display("FAILURE");
        $finish;
    end

endmodule
