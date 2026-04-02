module control_unit (
    input logic [6:0] op,
    input logic [2:0] funct3,
    input logic funct7b5,
    output logic reg_write,
    output logic mem_write,
    output logic mem_to_reg,
    output logic alu_src,
    output logic branch,
    output logic jump,
    output logic [1:0] result_src,
    output logic [3:0] alu_ctrl
);
    always_comb begin
        reg_write = 0; mem_write = 0; mem_to_reg = 0;
        alu_src = 0; branch = 0; jump = 0;
        result_src = 2'b00; alu_ctrl = 4'b0000;
        case (op)
            7'b0110011: begin // R-type (ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT)
                reg_write = 1;
                case ({funct7b5, funct3})
                    4'b0000: alu_ctrl = 4'b0000; // ADD
                    4'b1000: alu_ctrl = 4'b0001; // SUB
                    4'b0111: alu_ctrl = 4'b0010; // AND
                    4'b0110: alu_ctrl = 4'b0011; // OR
                    4'b0100: alu_ctrl = 4'b0100; // XOR
                    4'b0001: alu_ctrl = 4'b0101; // SLL
                    4'b0101: alu_ctrl = 4'b0110; // SRL
                    4'b1101: alu_ctrl = 4'b0111; // SRA
                    4'b0010: alu_ctrl = 4'b1000; // SLT
                    default: alu_ctrl = 4'b0000;
                endcase
            end
            7'b0010011: begin // I-type (ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI)
                reg_write = 1; alu_src = 1;
                case (funct3)
                    3'b000: alu_ctrl = 4'b0000; // ADDI
                    3'b111: alu_ctrl = 4'b0010; // ANDI
                    3'b110: alu_ctrl = 4'b0011; // ORI
                    3'b100: alu_ctrl = 4'b0100; // XORI
                    3'b001: alu_ctrl = 4'b0101; // SLLI
                    3'b101: alu_ctrl = funct7b5 ? 4'b0111 : 4'b0110; // SRAI : SRLI
                    3'b010: alu_ctrl = 4'b1000; // SLTI
                    default: alu_ctrl = 4'b0000;
                endcase
            end
            7'b0000011: begin // LW
                reg_write = 1; alu_src = 1;
                mem_to_reg = 1; result_src = 2'b01;
                alu_ctrl = 4'b0000;
            end
            7'b0100011: begin // SW
                mem_write = 1; alu_src = 1;
                alu_ctrl = 4'b0000;
            end
            7'b1100011: begin // BEQ
                branch = 1;
                alu_ctrl = 4'b0001;
            end
            7'b1101111: begin // JAL
                reg_write = 1; jump = 1;
                result_src = 2'b10;
            end
            7'b0110111: begin // LUI
                reg_write = 1; alu_src = 1;
                result_src = 2'b11;
            end
            default: begin
                reg_write = 0; mem_write = 0;
            end
        endcase
    end
endmodule