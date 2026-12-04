module data_memory (
    input  logic        clk,
    input  logic        mem_write,
    input  logic        mem_read,
    input  logic [2:0]  funct3,
    input  logic [31:0] addr,
    input  logic [31:0] write_data,
    output logic [31:0] read_data
);

    logic [31:0] mem [0:63];
    logic [31:0] word;
    logic [7:0]  byte_val;
    logic [15:0] halfword_val;
    string f;

    initial begin
        for (int i = 0; i < 64; i++) mem[i] = 32'd0;
        if ($value$plusargs("DMEM=%s", f)) $readmemh(f, mem);
    end

    // Synchronous write with byte granularity
    always_ff @(posedge clk) begin
        if (mem_write) begin
            case ({funct3[1:0], addr[1:0]})
                4'b0000: mem[addr[7:2]][7:0]   <= write_data[7:0];   // SB byte 0
                4'b0001: mem[addr[7:2]][15:8]  <= write_data[7:0];   // SB byte 1
                4'b0010: mem[addr[7:2]][23:16] <= write_data[7:0];   // SB byte 2
                4'b0011: mem[addr[7:2]][31:24] <= write_data[7:0];   // SB byte 3
                4'b0100: mem[addr[7:2]][15:0]  <= write_data[15:0];  // SH halfword 0
                4'b0110: mem[addr[7:2]][31:16] <= write_data[15:0];  // SH halfword 1
                4'b1000: mem[addr[7:2]]        <= write_data;        // SW full word
                default: ;
            endcase
        end
    end

    // Combinational read
    always_comb begin
        word = mem[addr[7:2]];

        case (addr[1:0])
            2'b00: begin byte_val = word[7:0];   halfword_val = word[15:0];  end
            2'b01: begin byte_val = word[15:8];  halfword_val = word[15:0];  end
            2'b10: begin byte_val = word[23:16]; halfword_val = word[31:16]; end
            2'b11: begin byte_val = word[31:24]; halfword_val = word[31:16]; end
        endcase

        if (!mem_read) begin
            read_data = 32'd0;
        end else begin
            case (funct3)
                3'b000: read_data = {{24{byte_val[7]}}, byte_val};           // LB sign-extend
                3'b001: read_data = {{16{halfword_val[15]}}, halfword_val};  // LH sign-extend
                3'b010: read_data = word;                                     // LW
                3'b100: read_data = {{24{1'b0}}, byte_val};                  // LBU zero-extend
                3'b101: read_data = {{16{1'b0}}, halfword_val};              // LHU zero-extend
                default: read_data = 32'd0;
            endcase
        end
    end

endmodule