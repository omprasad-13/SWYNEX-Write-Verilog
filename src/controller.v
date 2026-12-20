// Digital controller (simulated) - SWYNEX VLSI Internship, Task 2 (Write Verilog)
// Synthetic practice design. Synthesizable RTL: no delays, no X-comparisons, no initial blocks.
//
// Baseline from Task 1 (truth table): y = ~reset & enable & input_a & input_b
// Task 2 changes: (1) split into a combinational module + registered top module,
//                 (2) "missing input" is modelled with a real 'valid' port, because real
//                     hardware has no X value (the Task 1 X-check was simulation-only).

// ---------- combinational part ----------
module controller_logic (
    input  wire en,
    input  wire a,
    input  wire b,
    input  wire valid,   // 1 = inputs are present/usable, 0 = missing input
    output wire y_next
);
    assign y_next = valid & en & a & b;
endmodule

// ---------- top module: registered output, synchronous active-high reset ----------
module controller (
    input  wire clk,
    input  wire rst,     // active-high, synchronous, highest priority
    input  wire en,
    input  wire a,
    input  wire b,
    input  wire valid,
    output reg  y,
    output reg  invalid  // 1 when inputs were flagged missing (valid=0)
);
    wire y_next;

    controller_logic u_logic (.en(en), .a(a), .b(b), .valid(valid), .y_next(y_next));

    always @(posedge clk) begin
        if (rst) begin
            y       <= 1'b0;
            invalid <= 1'b0;
        end else begin
            y       <= y_next;
            invalid <= ~valid;
        end
    end
endmodule
