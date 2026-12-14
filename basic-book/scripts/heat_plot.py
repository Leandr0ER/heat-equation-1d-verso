import numpy as np
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

alpha = 1.0
times = [0.0, 0.02, 0.05, 0.1]

x = np.linspace(0, 1, 200)

fig, ax = plt.subplots(figsize=(7, 4))
for t in times:
    u = np.exp(-alpha * np.pi**2 * t) * np.sin(np.pi * x)
    ax.plot(x, u, label=f"t = {t}")

ax.set_xlabel("x")
ax.set_ylabel("u(x, t)")
ax.set_title(r"Exact solution $u(x,t) = e^{-\alpha\pi^2 t}\sin(\pi x)$, $\alpha = 1$")
ax.legend()
ax.grid(True, alpha=0.3)
fig.tight_layout()
fig.savefig("static/heat_python.svg")
