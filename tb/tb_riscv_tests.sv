module tb_riscv_tests;

    logic clk;
    logic reset;
    string name;

    cpu dut (
        .clk(clk),
        .reset(reset)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        if (!$value$plusargs("NAME=%s", name)) name = "unknown";
        reset = 1'b1;
        #12;
        reset = 1'b0;

        repeat (20000) begin
            @(posedge clk);
            if (dut.mem_write && dut.alu_result == 32'h10000FF0) begin
                if (dut.rs2_data == 32'd1) $display("[PASS] %s", name);
                else $display("[FAIL] %s test %0d", name, dut.rs2_data);
                $finish;
            end
            if (dut.mem_write && dut.alu_result == 32'h10000FF4) begin
                $display("[FAIL] %s test %0d", name, dut.rs2_data);
                $finish;
            end
        end

        $display("[FAIL] %s timeout", name);
        $finish;
    end

endmodule
