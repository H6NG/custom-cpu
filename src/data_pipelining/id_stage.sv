module id_stage(
    input logic clk, 
    input logic rst, 
    input logic flush, 
    input logic [31:0] id_instr, 
    input logic [31:0] id_pc, 

    // jump to write back 
    input logic wb_reg_write, 
    input logic [4:0] wb_read, 
    input logic [31:0] wb_data, 

    // saved for execute state, data 
    output logic [31:0] ex_pc, ex_read1, ex_read2, ex_imm,
    output logic [4:0] ex_reg1, ex_reg2, ex_read, 

    // saved for execute state, crtl 
    output logic ex_reg_write, ex_mem_write, ex_alu_src, 
    output logic ex_branch, ex_jump, 
    output logic [1:0] ex_result_src, 
    output logic [3:0] ex_alu_crtl
); 

control_unit u_ctrl (
    .op(id_instr[6:0]), .funct3(id_instr[14:12]), .funct7b5(id_instr[30]),
    .reg_write(reg_write), .mem_write(mem_write),
    .mem_to_reg(), // unused: result_src already selects memory
    .alu_src(alu_src), .branch(branch), .jump(jump),
    .result_src(result_src), .alu_ctrl(alu_ctrl)
);

always_ff @(posedge clk) begin
    if(rst) ex_pc <= 32'd0; 
    else begin 
        ex_pc = id_pc + 4; 
    end
end

endmodule