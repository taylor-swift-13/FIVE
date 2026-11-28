#!/usr/bin/env python3
"""Plot closed forms of the proved filter bound and PID drift; no C simulation."""
from pathlib import Path
import argparse
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--output", type=Path,
                    default=root / "paper/figures/five-numerical-effects.pdf")
parser.add_argument("--preview", type=Path)
args = parser.parse_args()
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 9,
                     "axes.titlesize": 10, "axes.labelsize": 9,
                     "pdf.fonttype": 42, "ps.fonttype": 42})
fig, axes = plt.subplots(1, 2, figsize=(6.8, 2.7), constrained_layout=True)
blue, red = "#245b88", "#a44334"
n = np.arange(21)
bound = 2.0**-19 * (1.0 - 2.0**(-n))
ax = axes[0]
ax.plot(n, bound * 1e6, color=blue, marker="o", markersize=3, linewidth=1.7)
ax.axhline(2.0**-19 * 1e6, color="#737373", linestyle="--", linewidth=1)
ax.set(title="(a) Bounded filter roundoff", xlabel="Calls n",
       ylabel=r"Proved error bound ($10^{-6}$)", xlim=(0, 20), ylim=(0, 2.15))
ax.set_xticks([0, 5, 10, 15, 20])
ax.text(8.5, 1.70, r"uniform bound: $2^{-19}$", fontsize=8, color=blue)
limit = 1429 * 65536
pairs = np.unique(np.r_[np.linspace(0, 1050000, 500).astype(np.int64),
                        [0, 936509, 936510]])
stored = -np.minimum(pairs * 100, limit)
ax = axes[1]
ax.plot(pairs / 1e6, stored / 2.0**28, color=red, linewidth=1.8)
ax.axhline(-limit / 2.0**28, color="#737373", linestyle="--", linewidth=1)
ax.set(title="(b) Accumulating PID bias", xlabel="Input pairs n (millions)",
       ylabel=r"Stored integral $J_{2n}$ (rad)", xlim=(0, 1.05), ylim=(-0.39, 0.02))
ax.set_xticks([0, .25, .5, .75, 1])
ax.text(.10, -.32, r"$A=k_p=1,\ k_i=100$", fontsize=8, color=red)
for ax in axes:
    ax.grid(axis="y", color="#e5e7eb", linewidth=.6)
    ax.spines[["top", "right"]].set_visible(False)
args.output.parent.mkdir(parents=True, exist_ok=True)
fig.savefig(args.output, bbox_inches="tight")
if args.preview:
    args.preview.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(args.preview, dpi=180, bbox_inches="tight")
plt.close(fig)
