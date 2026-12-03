module tb_data_memory;

    logic        clk;
    logic        mem_write;
    logic        mem_read;
    logic [2:0]  funct3;
    logic [31:0] addr;
    logic [31:0] write_data;
    logic [31:0] read_data;
    
    int test_num = 0;
    int pass_count = 0;

    data_memory dut (
        .clk(clk),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .funct3(funct3),
        .addr(addr),
        .write_data(write_data),
        .read_data(read_data)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task check(string name, logic [31:0] expected);
        test_num++;
        if (read_data == expected) begin
            $display("[PASS %0d] %s", test_num, name);
            pass_count++;
        end else begin
            $display("[FAIL %0d] %s: got 0x%08h, expected 0x%08h", test_num, name, read_data, expected);
        end
    endtask

    initial begin
        mem_write = 0;
        mem_read = 0;
        addr = 0;
        write_data = 0;
        funct3 = 0;
        #10;

        // Test 1: SB byte 0, then LB (sign-extend 0xAB = -85)
        mem_write = 1;
        funct3 = 3'b000;
        addr = 0;
        write_data = 32'h000000AB;
        #10;
        mem_write = 0;
        mem_read = 1;
        #1;
        check("SB+LB byte0 (sign-ext)", 32'hFFFF_FFAB);
        #9;

        // Test 2: SB byte 1, then LBU (zero-extend 0xCD)
        mem_write = 1;
        funct3 = 3'b000;
        addr = 1;
        write_data = 32'h000000CD;
        #10;
        mem_write = 0;
        mem_read = 1;
        funct3 = 3'b100;
        #1;
        check("SB+LBU byte1 (zero-ext)", 32'h0000_00CD);
        #9;

        // Test 3: SH halfword 0, then LH (sign-extend 0xDEAD)
        mem_write = 1;
        funct3 = 3'b001;
        addr = 4;
        write_data = 32'h0000DEAD;
        #10;
        mem_write = 0;
        mem_read = 1;
        #1;
        check("SH+LH halfword0 (sign-ext)", 32'hFFFF_DEAD);
        #9;

        // Test 4: SH halfword 1, then LHU (zero-extend 0xBEEF)
        mem_write = 1;
        funct3 = 3'b001;
        addr = 6;
        write_data = 32'h0000BEEF;
        #10;
        mem_write = 0;
        mem_read = 1;
        funct3 = 3'b101;
        #1;
        check("SH+LHU halfword1 (zero-ext)", 32'h0000_BEEF);
        #9;

        // Test 5: SW full word, then LW
        mem_write = 1;
        funct3 = 3'b010;
        addr = 8;
        write_data = 32'hDEADBEEF;
        #10;
        mem_write = 0;
        mem_read = 1;
        #1;
        check("SW+LW full word", 32'hDEAD_BEEF);
        #9;

        // Test 6: Verify SB doesn't cross byte boundary
        // Write full word, then modify byte 1 only
        mem_write = 1;
        funct3 = 3'b010;
        addr = 12;
        write_data = 32'hAABBCCDD;
        #10;
        mem_write = 0;
        #1;
        
        mem_write = 1;
        funct3 = 3'b000;
        addr = 13;
        write_data = 32'h000000FF;
        #10;
        mem_write = 0;
        mem_read = 1;
        funct3 = 3'b010;
        addr = 12;
        #1;
        check("SB preserves neighbors", 32'hAABB_FFDD);
        #9;

        // Test 7: LB sign-extend 0x80 (negative)
        mem_write = 1;
        funct3 = 3'b000;
        addr = 16;
        write_data = 32'h00000080;
        #10;
        mem_write = 0;
        mem_read = 1;
        #1;
        check("LB sign-ext 0x80", 32'hFFFF_FF80);
        #9;

        // Test 8: LH sign-extend 0x8000 (negative)
        mem_write = 1;
        funct3 = 3'b001;
        addr = 18;
        write_data = 32'h00008000;
        #10;
        mem_write = 0;
        mem_read = 1;
        #1;
        check("LH sign-ext 0x8000", 32'hFFFF_8000);
        #9;

        $display("================================================");
        $display("Tests passed: %0d / %0d", pass_count, test_num);
        if (pass_count == test_num) begin
            $display("SUCCESS: All tests passed!");
        end else begin
            $display("FAILURE: Some tests failed");
        end
        $display("================================================");
        $finish;
    end

endmodule
