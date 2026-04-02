module data_mem (
    input  logic        clk, we,
    input  logic [31:0] addr, wd,
    output logic [31:0] rd
);
    logic [31:0] ram [255:0];

    always_ff @(posedge clk)
        if (we) ram[addr[7:2]] <= wd;

    assign rd = ram[addr[7:2]];

endmodule