`ifndef CPU // I didn't know you can do that in sv. it's pretty similar to C++
    `define CPU cpu_single_cycle
`endif

module cpu_tb;
    logic clk, rst, is_it_writing;
    logic [31:0] instr, mem_rdata, pc, mem_addr, mem_wdata;
    int cycles = 0; 
    localparam int EXPECTED = 55; 
    localparam int INSTRUCTIONS = 45; 
    localparam int DONE_ADDR = 252; 
    localparam int MAX_CYCLES = 1000; 

    `CPU dut (.*); //(.*) matches every port_in to port_out with the same names
    instruction_mem u_imem (.addr(pc), .instr(instr));
    data_mem u_dmem (.clk(clk), .we(is_it_writing), .addr(mem_addr),
                     .wd(mem_wdata), .rd(mem_rdata));

    initial clk = 0;
    always #5 clk = ~clk;

    // Print what the CPU does each cycle
        always @(negedge clk)
        if (!rst) begin
            cycles = cycles + 1;
            $display("cycle=%0d pc=%0d instr=%h alu=%0d", cycles, pc, instr, mem_addr);

            if (is_it_writing && mem_addr == DONE_ADDR) begin
                if (u_dmem.ram[0] === EXPECTED)
                    $display("PASS: answer = %0d", u_dmem.ram[0]);
                else
                    $display("FAIL: answer = %0d, expected %0d", u_dmem.ram[0], EXPECTED);
                $display("cycles = %0d, CPI = %.2f", cycles, real'(cycles) / INSTRUCTIONS);
                $finish; // CPI is cycle(s) per instructions
            end
            else if (cycles >= MAX_CYCLES) begin
                $display("FAIL: did not finish in %0d cycles", MAX_CYCLES);
                $finish;
            end
        end

    initial begin
        rst = 1;
        repeat (2) @(posedge clk);
        #1 rst = 0;
    end
endmodule