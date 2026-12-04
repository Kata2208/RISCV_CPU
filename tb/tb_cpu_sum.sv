module tb_cpu_sum;

    logic clk;
    logic reset;
    int test_num = 0;
    int pass_count = 0;

    cpu #(
        .HEX_FILE("tb/hex/sum.hex")
    ) dut (
        .clk(clk),
        .reset(reset)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        reset = 1'b1;
        #12;
        reset = 1'b0;

        repeat (2000) @(posedge clk);
        #1;
        test_num++;
        if (dut.dmem_inst.mem[0] == 32'd55) begin
            $display("[PASS %0d] Sum is 55", test_num);
            pass_count++;
        end else begin
            $display("[FAIL %0d] Sum: got %0d, expected 55",
                     test_num, dut.dmem_inst.mem[0]);
        end

        if (pass_count == test_num) $display("SUCCESS");
        else                        $display("FAILURE");
        $finish;
    end

endmodule
