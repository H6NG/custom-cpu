module register_file (
    input logic clk,
    input logic we3, // write enable
    input logic [4:0] ra1, ra2, wa3, // respectively read address 1 and 2, and write address
    input logic [31:0] wd3, // write data 
    output logic [31:0] rd1, rd2 // read data
);

    logic [31:0] rf [31:0]; // 32 reg of 32-bit each

    always_ff @(posedge clk)
        if (we3 && wa3 != 5'd0)
            rf[wa3] <= wd3;

    assign rd1 = (ra1 != 5'd0) ? rf[ra1] : 32'd0;
    assign rd2 = (ra2 != 5'd0) ? rf[ra2] : 32'd0;

endmodule