module tb_cpu_loadstore;

    logic clk;
    logic reset;
    int test_num = 0;
    int pass_count = 0;

    cpu #(
        .HEX_FILE("tb/hex/loadstore.hex")
    ) dut (
        .clk(clk),
        .reset(reset)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task check_register(string name, logic [31:0] actual, logic [31:0] expected);
        test_num++;
        if (actual == expected) begin
            $display("[PASS %0d] %s", test_num, name);
            pass_count++;
        end else begin
            $display("[FAIL %0d] %s: got 0x%08h, expected 0x%08h",
                     test_num, name, actual, expected);
        end
    endtask

    initial begin
        reset = 1'b1;
        #12;
        reset = 1'b0;

        repeat (100) @(posedge clk);
        #1;
        check_register("LW result x5", dut.regfile_inst.regs[5], 32'h007F12FF);
        check_register("LB result x6", dut.regfile_inst.regs[6], 32'h00000012);
        check_register("LBU result x7", dut.regfile_inst.regs[7], 32'h000000FF);
        check_register("LH result x8", dut.regfile_inst.regs[8], 32'h000012FF);
        check_register("LHU result x9", dut.regfile_inst.regs[9], 32'h0000007F);
        check_register("LB sign extension x10", dut.regfile_inst.regs[10], 32'hFFFFFFFF);
        check_register("LH result x11", dut.regfile_inst.regs[11], 32'h0000007F);

        if (pass_count == test_num) $display("SUCCESS");
        else                       $display("FAILURE");
        $finish;
    end

endmodule
