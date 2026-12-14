# Plots finite difference results computed by Lean.
# Usage: python fd_plot.py <data.json>   (the SVG image is written to standard output)
#
# The data file is a JSON array of snapshots, each with the fields
#   label, x, numerical, error (at the grid nodes) and xFine, exact (on a fine grid).
import io
import json
import sys

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

with open(sys.argv[1], encoding="utf-8") as f:
    snapshots = json.load(f)

fig, (ax_u, ax_err) = plt.subplots(1, 2, figsize=(10, 4))
for i, snap in enumerate(snapshots):
    color = f"C{i}"
    ax_u.plot(snap["xFine"], snap["exact"], color=color, label=snap["label"])
    ax_u.plot(snap["x"], snap["numerical"], "o", color=color, markersize=4)
    ax_err.plot(snap["x"], snap["error"], "o-", color=color, markersize=3, label=snap["label"])

ax_u.set_title("Exact solution (lines) and FTCS (dots)")
ax_u.set_xlabel("x")
ax_u.set_ylabel("u(x, t)")
ax_u.legend()
ax_u.grid(True, alpha=0.3)

ax_err.set_title("Error |FTCS - exact|")
ax_err.set_xlabel("x")
ax_err.ticklabel_format(axis="y", style="sci", scilimits=(0, 0))
ax_err.legend()
ax_err.grid(True, alpha=0.3)

fig.tight_layout()
svg = io.StringIO()
fig.savefig(svg, format="svg")
sys.stdout.buffer.write(svg.getvalue().encode("utf-8"))
