module tb_instruction_memory;

    logic [31:0] addr;
    logic [31:0] instruction;
    int test_num = 0;
    int pass_count = 0;

    instruction_memory #(
        .HEX_FILE("tb/hex/test_imem.hex")
    ) dut (
        .addr(addr),
        .instruction(instruction)
    );

    task check(string name, logic [31:0] expected);
        test_num++;
        if (instruction == expected) begin
            $display("[PASS %0d] %s", test_num, name);
            pass_count++;
        end else begin
            $display("[FAIL %0d] %s: got 0x%08h, expected 0x%08h",
                     test_num, name, instruction, expected);
        end
    endtask

    initial begin
        addr = 32'd0;
        #1;
        check("First word", 32'h00000013);

        addr = 32'd12;
        #1;
        check("Last word", 32'h00300193);

        addr = 32'd16;
        #1;
        check("Unused word is NOP", 32'h00000013);

        if (pass_count == test_num) $display("SUCCESS");
        else                       $display("FAILURE");
        $finish;
    end

endmodule
