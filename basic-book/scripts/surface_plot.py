# Plots the surfaces u(x, t) computed by Lean in 3D.
# Usage: python surface_plot.py <data.json>   (the SVG image is written to standard output)
#
# The data file is a JSON object with the fields x, t (the grid) and
# ftcs, error (surfaces, where surface[j][i] is the value at x[i], t[j]).
import io
import json
import sys

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

with open(sys.argv[1], encoding="utf-8") as f:
    data = json.load(f)

X, T = np.meshgrid(data["x"], data["t"])

fig = plt.figure(figsize=(11, 4.8))
panels = [("ftcs", "FTCS solution u(x, t)"), ("error", "Error |FTCS - exact|")]
for k, (field, title) in enumerate(panels):
    ax = fig.add_subplot(1, 2, k + 1, projection="3d")
    ax.plot_surface(X, T, np.array(data[field]), cmap="viridis", edgecolor="k", linewidth=0.2)
    ax.set_title(title)
    ax.set_xlabel("x")
    ax.set_ylabel("t")
    ax.view_init(elev=25, azim=-60)
    if field == "error":
        ax.ticklabel_format(axis="z", style="sci", scilimits=(0, 0))

fig.tight_layout()
svg = io.StringIO()
fig.savefig(svg, format="svg")
sys.stdout.buffer.write(svg.getvalue().encode("utf-8"))
