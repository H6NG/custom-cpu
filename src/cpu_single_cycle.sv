module cpu_single_cycle(
    input logic rst, 
    input logic clk, 
    input logic [31:0] instr, // 32-bit instruction
    input logic [31:0] mem_rdata, // data read from memory

    output logic [31:0] pc, // program counter (address of the current instruction)
    output logic [31:0] mem_addr, // mem address to write to or to read from 
    output logic is_it_writing, // writing or reading
    output logic [31:0] mem_wdata // data to write to mem
);
    logic [31:0] next_pc, pc_plus4, imm;
    logic [31:0] rd1, rd2, alu_b, alu_result, wb_data;
    logic reg_write, mem_write, alu_src, branch, jump, zero;
    logic [1:0] result_src;
    logic [3:0] alu_ctrl;

    // Program counter
    always_ff @(posedge clk)
        if (rst) pc <= 32'd0;
        else pc <= next_pc;

    assign pc_plus4 = pc + 32'd4; // each address is 4 byte long when you go from pc to pc+1, it's 0 4 8 12 16 ... 
    assign next_pc  = (jump || (branch && zero)) ? pc + imm : pc_plus4; // beq

    // Decode
    control_unit u_ctrl (
        .op(instr[6:0]), .funct3(instr[14:12]), .funct7b5(instr[30]),
        .reg_write(reg_write), .mem_write(mem_write),
        .mem_to_reg(), // unused: result_src already selects memory
        .alu_src(alu_src), .branch(branch), .jump(jump),
        .result_src(result_src), .alu_ctrl(alu_ctrl)
    );

    imm_gen u_imm (.instr(instr), .imm(imm));

    register_file u_rf (
        .clk(clk), .we3(reg_write && !rst),
        .ra1(instr[19:15]), .ra2(instr[24:20]), .wa3(instr[11:7]),
        .wd3(wb_data), .rd1(rd1), .rd2(rd2)
    );

    // Execute
    assign alu_b = alu_src ? imm : rd2;

    alu u_alu (
        .a(rd1), .b(alu_b), .alu_ctrl(alu_ctrl),
        .result(alu_result), .zero(zero)
    );

    // Data memory (outside the CPU)
    assign mem_addr = alu_result;
    assign mem_wdata = rd2;
    assign is_it_writing = mem_write && !rst;

    // Write back
    always_comb
        case (result_src)
            2'b00: wb_data = alu_result; // R-type, I-type
            2'b01: wb_data = mem_rdata; // LW
            2'b10: wb_data = pc_plus4; // JAL
            default: wb_data = imm; // LUI
        endcase
endmodule