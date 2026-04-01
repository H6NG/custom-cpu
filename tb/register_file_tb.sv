module register_file_tb;
    logic clk, we3;
    logic [4:0] ra1, ra2, wa3;
    logic [31:0] wd3, rd1, rd2;

    register_file dut (
        .clk(clk), 
        .we3(we3), 
        .ra1(ra1), 
        .ra2(ra2), 
        .wa3(wa3), 
        .wd3(wd3), 
        .rd1(rd1), 
        .rd2(rd2)
    );

    initial begin
        $dumpfile("register_file.vcd");
        $dumpvars(0, register_file_tb);
        clk = 0;
    end

    always #5 clk = ~clk;

    initial begin
        we3 = 0; ra1 = 0; ra2 = 0; wa3 = 0; wd3 = 0;
        @(posedge clk); #1;

        // Write to x1, read it back
        we3 = 1; wa3 = 5'd1; wd3 = 32'hDEADBEEF;
        @(posedge clk); #1;
        we3 = 0; ra1 = 5'd1;
        @(posedge clk); #1;
        assert(rd1 == 32'hDEADBEEF) else $error("Write/read x1 failed");

        // Write to x0, confirm it stays 0
        we3 = 1; wa3 = 5'd0; wd3 = 32'hFFFFFFFF;
        @(posedge clk); #1;
        we3 = 0; ra1 = 5'd0;
        @(posedge clk); #1;
        assert(rd1 == 32'd0) else $error("x0 hardwired zero failed");

        // Write two registers, read both simultaneously
        we3 = 1; wa3 = 5'd2; wd3 = 32'hAAAAAAAA;
        @(posedge clk); #1;
        we3 = 1; wa3 = 5'd3; wd3 = 32'h55555555;
        @(posedge clk); #1;
        we3 = 0; ra1 = 5'd2; ra2 = 5'd3;
        @(posedge clk); #1;
        assert(rd1 == 32'hAAAAAAAA) else $error("Dual read x2 failed");
        assert(rd2 == 32'h55555555) else $error("Dual read x3 failed");

        // Write max register x31
        we3 = 1; wa3 = 5'd31; wd3 = 32'h12345678;
        @(posedge clk); #1;
        we3 = 0; ra1 = 5'd31;
        @(posedge clk); #1;
        assert(rd1 == 32'h12345678) else $error("x31 write/read failed");

        // Overwrite existing register
        we3 = 1; wa3 = 5'd1; wd3 = 32'h00000001;
        @(posedge clk); #1;
        we3 = 0; ra1 = 5'd1;
        @(posedge clk); #1;
        assert(rd1 == 32'h00000001) else $error("Overwrite x1 failed");

        $display("All register file tests passed!");
        $finish;
    end
endmodule