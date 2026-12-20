# SWYNEX-Write-Verilog — VLSI Design Internship, Task 2 (Write Verilog)

Simulated digital controller. **All data is synthetic/fictional** (supplied `practice-data.csv`).
Deliverable: **synthesizable Verilog source** (`src/controller.v`) with validation evidence.
Builds on Task 1 (SWYNEX-Specify-logic): same truth table, now written as synthesizable RTL.

## Design
`y = ~reset & enable & input_a & input_b`, registered on the rising clock edge, active-high
synchronous reset with priority. A `valid` input models missing input (`valid=0` -> `y=0`, `invalid=1`).
Details and reasons for changes from Task 1: `docs/design_notes.md`.

## Workflow (original -> output)
1. `input/practice-data.csv` (original, unchanged)
2. `scripts/csv_to_vectors.py` -> `sim/vectors.mem`
3. `src/controller.v` (design) + `src/tb_controller.v` (testbench reading the vectors)
4. RTL simulation -> `evidence/rtl_simulation_log.txt`, `evidence/waveform.png`
5. Yosys synthesis (`scripts/synth.ys`) -> `netlist/controller_synth.v`, `evidence/synthesis_log.txt`
6. Same testbench on the netlist -> `evidence/netlist_simulation_log.txt`
7. Results recorded in `validation/validation.csv`

## How to reproduce
Tools: Python 3, Icarus Verilog 12 (`iverilog`, `vvp`), Yosys 0.33; matplotlib only for the waveform PNG.
```
./scripts/run_all.sh            # CSV -> RTL sim -> synthesis -> netlist sim
python3 scripts/plot_waves.py   # optional: regenerate evidence/waveform.png
```

## Results
- RTL: 16/16 truth-table rows match; normal, missing-input, reset-priority and clock-edge tests PASS.
- Synthesis: 0 problems; 6 generic cells (2 flip-flops with sync reset + 4 gates).
- Gate-level netlist gives results identical to RTL (21/21 checks).
See `validation/validation.csv`.

## Limitations
Generic synthesis only (no timing/area/power analysis); functional simulation only. See `docs/design_notes.md`.
