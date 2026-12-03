module tb_alu;

    logic [31:0] a;
    logic [31:0] b;
    logic [3:0] op;
    logic [31:0] result;
    logic zero;

    int test_num = 0;
    int pass_count = 0;

    alu dut (
        .a(a),
        .b(b),
        .op(op),
        .result(result),
        .zero(zero)
    );

    task check(string name, logic [31:0] expected);
        test_num++;
        if (result == expected) begin
            $display("[PASS %0d] %s", test_num, name);
            pass_count++;
        end else begin
            $display("[FAIL %0d] %s: got 0x%08h, expected 0x%08h",
                     test_num, name, result, expected);
        end
    endtask

    initial begin
        a = 32'd5;
        b = 32'd3;
        op = 4'b0000;
        #1;
        check("ADD", 32'd8);

        op = 4'b0001;
        #1;
        check("SUB", 32'd2);

        op = 4'b0010;
        #1;
        check("AND", 32'd1);

        op = 4'b0011;
        #1;
        check("OR", 32'd7);

        op = 4'b0100;
        #1;
        check("XOR", 32'd6);

        a = 32'h8000_0001;
        b = 32'd0;
        op = 4'b0101;
        #1;
        check("SLL amount 0", 32'h8000_0001);

        b = 32'd31;
        #1;
        check("SLL amount 31", 32'h8000_0000);

        a = 32'h8000_0001;
        b = 32'd0;
        op = 4'b0110;
        #1;
        check("SRL amount 0", 32'h8000_0001);

        b = 32'd31;
        #1;
        check("SRL amount 31", 32'd1);

        a = 32'h8000_0001;
        b = 32'd0;
        op = 4'b0111;
        #1;
        check("SRA negative", 32'h8000_0001);

        b = 32'd31;
        #1;
        check("SRA amount 31", 32'hFFFF_FFFF);

        a = 32'hFFFF_FFFF;
        b = 32'd1;
        op = 4'b1000;
        #1;
        check("SLT negative < positive", 32'd1);

        a = 32'd1;
        b = 32'hFFFF_FFFF;
        #1;
        check("SLT positive < negative", 32'd0);

        a = 32'd7;
        b = 32'd7;
        #1;
        check("SLT equal", 32'd0);

        a = 32'hFFFF_FFFF;
        b = 32'd1;
        op = 4'b1001;
        #1;
        check("SLTU negative encoding < positive", 32'd0);

        a = 32'd1;
        b = 32'hFFFF_FFFF;
        #1;
        check("SLTU positive < negative encoding", 32'd1);

        a = 32'd7;
        b = 32'd7;
        #1;
        check("SLTU equal", 32'd0);

        if (pass_count == test_num) $display("SUCCESS");
        else                       $display("FAILURE");
        $finish;
    end

endmodule
