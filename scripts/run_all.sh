#!/usr/bin/env bash
# Reproduce: CSV -> vectors -> RTL simulation -> synthesis -> gate-level simulation
set -e
python3 scripts/csv_to_vectors.py
echo "##### RTL simulation #####"
iverilog -g2012 -o sim/rtl.out src/controller.v src/tb_controller.v
vvp sim/rtl.out | tee evidence/rtl_simulation_log.txt
echo "##### Synthesis (Yosys) #####"
yosys -q -l evidence/synthesis_log.txt scripts/synth.ys
echo "##### Post-synthesis (netlist) simulation #####"
iverilog -g2012 -o sim/netlist.out netlist/controller_synth.v src/tb_controller.v
vvp sim/netlist.out | tee evidence/netlist_simulation_log.txt
