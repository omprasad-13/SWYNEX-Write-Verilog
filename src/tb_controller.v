`timescale 1ns/1ps
module tb_controller;
    reg clk = 0, rst, en, a, b, valid;
    wire y, invalid;
    reg [4:0] vec [0:15];
    reg exp;
    integer i, pass = 0, fail = 0;

    controller dut (.clk(clk), .rst(rst), .en(en), .a(a), .b(b), .valid(valid), .y(y), .invalid(invalid));
    always #5 clk = ~clk;

    task apply(input r, input e, input ia, input ib, input v);
        begin
            @(negedge clk);
            rst = r; en = e; a = ia; b = ib; valid = v;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        $dumpfile("sim/waves.vcd");
        $dumpvars(0, tb_controller);
        $readmemb("sim/vectors.mem", vec);
        rst = 0; en = 0; a = 0; b = 0; valid = 1;

        $display("=== Part 1: full truth table from practice-data.csv (valid=1) ===");
        for (i = 0; i < 16; i = i + 1) begin
            {rst, en, a, b, exp} = vec[i];
            apply(rst, en, a, b, 1'b1);
            if (y === exp && invalid === 1'b0) begin
                pass = pass + 1;
                $display("T%02d rst=%b en=%b a=%b b=%b | expected=%b observed=%b | PASS", i+1, rst, en, a, b, exp, y);
            end else begin
                fail = fail + 1;
                $display("T%02d rst=%b en=%b a=%b b=%b | expected=%b observed=%b | FAIL", i+1, rst, en, a, b, exp, y);
            end
        end

        $display("=== Part 2: validation cases ===");
        apply(0,1,1,1,1);
        $display("V01 normal (rst=0 en=1 a=1 b=1 valid=1)   expected y=1 inv=0 | observed y=%b inv=%b | %s", y, invalid, (y===1 && invalid===0) ? "PASS":"FAIL");
        apply(0,1,1,1,0);
        $display("V02 missing input (valid=0, en=a=b=1)     expected y=0 inv=1 | observed y=%b inv=%b | %s", y, invalid, (y===0 && invalid===1) ? "PASS":"FAIL");
        apply(0,1,1,1,1);
        apply(1,1,1,1,1);
        $display("V03 reset while en=a=b=1 (y was 1)        expected y=0 inv=0 | observed y=%b inv=%b | %s", y, invalid, (y===0 && invalid===0) ? "PASS":"FAIL");

        // V04: output must change only at the clock edge (registered behaviour)
        apply(0,0,0,0,1);
        @(negedge clk); rst = 0; en = 1; a = 1; b = 1; valid = 1;
        #1;
        $display("V04a inputs changed before clock edge     expected y=0 (old) | observed y=%b | %s", y, (y===0) ? "PASS":"FAIL");
        @(posedge clk); #1;
        $display("V04b after rising clock edge              expected y=1       | observed y=%b | %s", y, (y===1) ? "PASS":"FAIL");

        $display("=== Summary: truth-table PASS=%0d FAIL=%0d ===", pass, fail);
        $finish;
    end
endmodule
