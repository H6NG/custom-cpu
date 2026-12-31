// this is instruction fetch 
module if_stage(
    input logic pc_src, //pc source
    input logic [31:0] pc_target, 
    input logic [31:0] instr,
    input logic stall, // need to wait?
    input logic clk, 
    input logic rst,
    output logic [31:0] pc,
    output logic [31:0] id_instr, //instruction going to decode
    output logic [31:0] id_pc // basically pc_next for the decode stage
); 

localparam logic [31:0] NOP = 32'h00000013; //addi x0, x0, 0

// program counter 
always_ff @(posedge clk) begin
    if(rst) pc <= 32'd0;
    else if(pc_src) pc <= pc_target; 
    else if(!stall) pc <= pc + 32'd4; //pc_next = pc_curr+4
end

// instruction fetch register 
always_ff @(posedge clk)
    if(rst || pc_src) begin 
        id_instr <= NOP; 
        id_pc <= 32'd0; 
    end
    else if(!stall) begin 
        id_instr <= instr; 
        id_pc <= pc; 
    end
endmodule