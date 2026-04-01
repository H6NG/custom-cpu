module alu_tb;
    logic [31:0] a, b, result;
    logic [3:0]  alu_ctrl;
    logic        zero;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    initial begin

        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        a = 32'd5;          b = 32'd3;          alu_ctrl = 4'b0000; #10;
        assert(result == 32'd8) else $error("ADD basic failed");

        a = 32'hFFFFFFFF;   b = 32'd1;          alu_ctrl = 4'b0000; #10;
        assert(result == 32'd0) else $error("ADD overflow failed");

        a = 32'd0;          b = 32'd0;          alu_ctrl = 4'b0000; #10;
        assert(result == 32'd0 && zero == 1'b1) else $error("ADD zero failed");

        a = 32'd10;         b = 32'd4;          alu_ctrl = 4'b0001; #10;
        assert(result == 32'd6) else $error("SUB basic failed");

        a = 32'd0;          b = 32'd1;          alu_ctrl = 4'b0001; #10;
        assert(result == 32'hFFFFFFFF) else $error("SUB underflow failed");

        a = 32'd5;          b = 32'd5;          alu_ctrl = 4'b0001; #10;
        assert(result == 32'd0 && zero == 1'b1) else $error("SUB zero flag failed");

        a = 32'hFF00FF00;   b = 32'hFFFFFFFF;   alu_ctrl = 4'b0010; #10;
        assert(result == 32'hFF00FF00) else $error("AND basic failed");

        a = 32'hFFFFFFFF;   b = 32'h00000000;   alu_ctrl = 4'b0010; #10;
        assert(result == 32'h00000000 && zero == 1'b1) else $error("AND zero failed");

        a = 32'hFF000000;   b = 32'h00FF0000;   alu_ctrl = 4'b0011; #10;
        assert(result == 32'hFFFF0000) else $error("OR basic failed");

        a = 32'h00000000;   b = 32'h00000000;   alu_ctrl = 4'b0011; #10;
        assert(result == 32'h00000000 && zero == 1'b1) else $error("OR zero failed");

        a = 32'hFFFFFFFF;   b = 32'hFFFFFFFF;   alu_ctrl = 4'b0100; #10;
        assert(result == 32'h00000000 && zero == 1'b1) else $error("XOR self failed");

        a = 32'hFF00FF00;   b = 32'h00FF00FF;   alu_ctrl = 4'b0100; #10;
        assert(result == 32'hFFFFFFFF) else $error("XOR basic failed");

        a = 32'd1;          b = 32'd4;          alu_ctrl = 4'b0101; #10;
        assert(result == 32'd16) else $error("SLL basic failed");

        a = 32'h00000001;   b = 32'd31;         alu_ctrl = 4'b0101; #10;
        assert(result == 32'h80000000) else $error("SLL max shift failed");

        a = 32'h80000000;   b = 32'd1;          alu_ctrl = 4'b0110; #10;
        assert(result == 32'h40000000) else $error("SRL basic failed");

        a = 32'hFFFFFFFF;   b = 32'd31;         alu_ctrl = 4'b0110; #10;
        assert(result == 32'h00000001) else $error("SRL max shift failed");

        a = 32'h80000000;   b = 32'd1;          alu_ctrl = 4'b0111; #10;
        assert(result == 32'hC0000000) else $error("SRA sign extend failed");

        a = 32'h7FFFFFFF;   b = 32'd1;          alu_ctrl = 4'b0111; #10;
        assert(result == 32'h3FFFFFFF) else $error("SRA positive failed");

        a = 32'd3;          b = 32'd5;          alu_ctrl = 4'b1000; #10;
        assert(result == 32'd1) else $error("SLT basic failed");

        a = 32'd5;          b = 32'd3;          alu_ctrl = 4'b1000; #10;
        assert(result == 32'd0) else $error("SLT greater failed");

        a = 32'hFFFFFFFF;   b = 32'd0;          alu_ctrl = 4'b1000; #10;
        assert(result == 32'd1) else $error("SLT negative failed");

        a = 32'd0;          b = 32'd0;          alu_ctrl = 4'b1000; #10;
        assert(result == 32'd0) else $error("SLT equal failed");

        $display("All ALU tests passed!");
        $finish;
    end
endmodule