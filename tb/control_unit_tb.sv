module control_unit_tb;
    logic [6:0] op;
    logic [2:0] funct3;
    logic funct7b5;
    logic reg_write, mem_write, mem_to_reg, alu_src, branch, jump;
    logic [1:0] result_src;
    logic [3:0] alu_ctrl;

    control_unit dut (
        .op(op), .funct3(funct3), .funct7b5(funct7b5),
        .reg_write(reg_write), .mem_write(mem_write),
        .mem_to_reg(mem_to_reg), .alu_src(alu_src),
        .branch(branch), .jump(jump),
        .result_src(result_src), .alu_ctrl(alu_ctrl)
    );

    initial begin
        $dumpfile("control_unit.vcd");
        $dumpvars(0, control_unit_tb);

        // R-type ADD
        op = 7'b0110011; funct3 = 3'b000; funct7b5 = 0; #10;
        assert(reg_write == 1 && mem_write == 0 && alu_src == 0 && alu_ctrl == 4'b0000) else $error("R-type ADD failed");

        // R-type SUB
        op = 7'b0110011; funct3 = 3'b000; funct7b5 = 1; #10;
        assert(reg_write == 1 && alu_ctrl == 4'b0001) else $error("R-type SUB failed");

        // R-type AND
        op = 7'b0110011; funct3 = 3'b111; funct7b5 = 0; #10;
        assert(reg_write == 1 && alu_ctrl == 4'b0010) else $error("R-type AND failed");

        // R-type OR
        op = 7'b0110011; funct3 = 3'b110; funct7b5 = 0; #10;
        assert(reg_write == 1 && alu_ctrl == 4'b0011) else $error("R-type OR failed");

        // I-type ADDI
        op = 7'b0010011; funct3 = 3'b000; funct7b5 = 0; #10;
        assert(reg_write == 1 && alu_src == 1 && alu_ctrl == 4'b0000) else $error("ADDI failed");

        // I-type ANDI
        op = 7'b0010011; funct3 = 3'b111; funct7b5 = 0; #10;
        assert(reg_write == 1 && alu_src == 1 && alu_ctrl == 4'b0010) else $error("ANDI failed");

        // LW
        op = 7'b0000011; funct3 = 3'b010; funct7b5 = 0; #10;
        assert(reg_write == 1 && alu_src == 1 && mem_to_reg == 1 && alu_ctrl == 4'b0000) else $error("LW failed");

        // SW
        op = 7'b0100011; funct3 = 3'b010; funct7b5 = 0; #10;
        assert(reg_write == 0 && mem_write == 1 && alu_src == 1 && alu_ctrl == 4'b0000) else $error("SW failed");

        // BEQ
        op = 7'b1100011; funct3 = 3'b000; funct7b5 = 0; #10;
        assert(branch == 1 && reg_write == 0 && mem_write == 0 && alu_ctrl == 4'b0001) else $error("BEQ failed");

        // JAL
        op = 7'b1101111; funct3 = 3'b000; funct7b5 = 0; #10;
        assert(reg_write == 1 && jump == 1 && result_src == 2'b10) else $error("JAL failed");

        $display("All control unit tests passed!");
        $finish;
    end
endmodule