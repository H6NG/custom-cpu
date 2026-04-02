module instruction_mem (
    input  logic [31:0] addr,
    output logic [31:0] instr
);
    logic [31:0] rom [255:0];

    initial
        $readmemh("program.hex", rom);

    assign instr = rom[addr[7:2]];

endmodule