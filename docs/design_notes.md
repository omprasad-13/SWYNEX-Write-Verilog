# Design notes — Task 2 (Write Verilog)

Synthetic practice design. Baseline = Task 1 truth table (`y = ~reset & enable & input_a & input_b`).

## What "synthesizable" means here
Only constructs a synthesis tool can turn into gates/flip-flops are used in `src/controller.v`:
- `assign` for combinational logic, `always @(posedge clk)` for registers
- non-blocking assignments (`<=`) inside the clocked block
- no delays (`#`), no `initial`, no `===` / X comparisons, no `$display`
(Those simulation-only constructs live only in the testbench, `src/tb_controller.v`.)

## Changes from Task 1 (and why)
| Task 1 | Task 2 | Reason |
|---|---|---|
| X-check `=== 1'bx` inside the design | `valid` input port | Real hardware has no X value; the X-check is not synthesizable. A `valid` bit models "missing input" in hardware. |
| One module | `controller_logic` (combinational) + `controller` (registered top) | Separates logic from storage; clearer and reusable. |

## Modules
- `controller_logic`: `y_next = valid & en & a & b`
- `controller`: on rising clock edge — if `rst` then `y<=0, invalid<=0`; else `y<=y_next, invalid<=~valid`

## Assumptions
- One clock, rising edge. Reset: active-high, synchronous, highest priority.
- Inputs are single-bit 0/1 and stable around the clock edge.
- `valid=0` means the inputs are missing/unusable: output forced to 0 and `invalid=1`.
- Port names map to CSV fields: reset->rst, enable->en, input_a->a, input_b->b, expected_output->y.
- No power-on reset: outputs are unknown (X) before the first clock edge in simulation (visible at t=0 in the waveform).

## Synthesis result (Yosys 0.33, generic cells)
6 cells: 2 flip-flops with synchronous reset (`$_SDFF_PP0_`) + 4 simple gates. See `evidence/synthesis_log.txt`
and the generated `netlist/controller_synth.v`.

## Limitations
- Generic synthesis only: no target library, timing constraints, area/power or place-and-route.
- Behavioural + gate-level functional simulation only; no timing-annotated simulation.
- Single-bit inputs; no asynchronous reset; no metastability handling.
- All data is synthetic/fictional.
