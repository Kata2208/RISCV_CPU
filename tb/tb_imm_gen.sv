module tb_imm_gen;

    logic [31:0] instruction;
    logic [31:0] imm_out;
    int test_num = 0;
    int pass_count = 0;

    imm_gen dut (
        .instruction(instruction),
        .imm_out(imm_out)
    );

    task check(string name, logic [31:0] expected);
        test_num++;
        if (imm_out == expected) begin
            $display("[PASS %0d] %s", test_num, name);
            pass_count++;
        end else begin
            $display("[FAIL %0d] %s: got 0x%08h, expected 0x%08h",
                     test_num, name, imm_out, expected);
        end
    endtask

    initial begin
        instruction = 32'h00500093; // ADDI x1, x0, 5
        #1;
        check("I-type positive", 32'd5);

        instruction = 32'hfff00093; // ADDI x1, x0, -1
        #1;
        check("I-type negative", 32'hFFFF_FFFF);

        instruction = 32'h0020a223; // SW x2, 4(x1)
        #1;
        check("S-type", 32'd4);

        instruction = 32'h00208463; // BEQ x1, x2, +8
        #1;
        check("B-type", 32'd8);

        instruction = 32'hfe208ce3; // BEQ x1, x2, -8
        #1;
        check("B-type negative", 32'hFFFF_FFF8);

        instruction = 32'h008000ef; // JAL x1, +8
        #1;
        check("J-type", 32'd8);

        instruction = 32'h123450b7; // LUI x1, 0x12345
        #1;
        check("LUI 0x12345", 32'h1234_5000);

        instruction = 32'hfffff0b7; // LUI x1, 0xFFFFF
        #1;
        check("LUI 0xFFFFF", 32'hFFFF_F000);

        instruction = 32'h00001017; // AUIPC x0, 0x1
        #1;
        check("AUIPC 0x1", 32'h0000_1000);

        instruction = 32'h000000b7; // LUI x1, 0
        #1;
        check("U-type zero", 32'd0);

        if (pass_count == test_num) $display("SUCCESS");
        else                       $display("FAILURE");
        $finish;
    end

endmodule
