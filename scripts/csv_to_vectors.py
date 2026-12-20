#!/usr/bin/env python3
"""Convert input/practice-data.csv -> sim/vectors.mem (binary: rst en a b expected)."""
import csv
with open("input/practice-data.csv", newline="") as f, open("sim/vectors.mem", "w") as o:
    for r in csv.DictReader(f):
        bits = [r[k].strip() for k in ("reset","enable","input_a","input_b","expected_output")]
        assert all(b in ("0","1") for b in bits), f"invalid value in {r['case_id']}"
        o.write("".join(bits) + f"  // {r['case_id']}\n")
print("wrote sim/vectors.mem")
