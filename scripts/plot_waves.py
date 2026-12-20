#!/usr/bin/env python3
"""Draw evidence/waveform.png from sim/waves.vcd (needs matplotlib)."""
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
names = {"clk","rst","en","a","b","valid","y","invalid"}
ids, data, t = {}, {n: [] for n in names}, 0
for line in open("sim/waves.vcd"):
    p = line.split()
    if not p: continue
    if p[0] == "$var" and p[4] in names and p[4] not in ids.values() and p[3] not in ids:
        ids[p[3]] = p[4]
    elif line[0] == "#": t = int(line[1:])
    elif line[0] in "01xz" and p[0][1:] in ids:
        data[ids[p[0][1:]]].append((t/1000, line[0]))
order = ["clk","rst","en","a","b","valid","y","invalid"]
fig, ax = plt.subplots(len(order), 1, figsize=(14, 8), sharex=True)
tmax = max(x for v in data.values() for x,_ in v)
for a_, n in zip(ax, order):
    xs, ys = [], []
    for x, v in data[n]:
        xs.append(x); ys.append({"0":0,"1":1}.get(v, 0.5))
    a_.step(xs + [tmax], ys + [ys[-1]], where="post", color="tab:red" if n=="invalid" else "tab:blue")
    a_.set_ylabel(n, rotation=0, labelpad=25); a_.set_yticks([]); a_.set_ylim(-0.2,1.2)
ax[-1].set_xlabel("time (ns)  [0.5 level = X/unknown]")
fig.suptitle("Task 2 controller simulation (synthetic data): T01..T16 then V01..V04")
plt.tight_layout(); plt.savefig("evidence/waveform.png", dpi=110)
