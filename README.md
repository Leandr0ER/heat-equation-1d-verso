# Heat Equation 1D with Verso

An interactive book on the one-dimensional heat equation, written in [Lean](https://lean-lang.org)
with [Verso](https://github.com/leanprover/verso)'s Manual genre.

Lean does all the numerical computation when the book is built. Python (Matplotlib), JavaScript and
Vega-Lite are used only to draw the results.

## Contents

1. **Introduction**: history of the heat equation, from Newton and Fourier to its modern uses.
2. **Heat Equation 1D**: the equation and its exact solution.
3. **Simulation of the Exact Solution**: plots of the exact solution over time.
4. **Finite Difference Simulation**: an explicit finite difference scheme (FTCS) computed in Lean,
   compared with the exact solution.
5. **3D Visualization**: the solution and its error as surfaces `u(x, t)`.

## Project structure

```
basic-book/
├── Book.lean          # Book root: title, author and chapter list
├── Book/              # Chapters, plus Plot.lean (pythonPlot / jsPlot code blocks)
├── Main.lean          # Entry point that generates the site
├── scripts/           # Python scripts that draw plots as SVG
└── static/            # JavaScript and Vega-Lite files copied to the site
serve.py               # Local web server without caching
```

## Requirements

- [elan](https://github.com/leanprover/elan) (installs the Lean version in `basic-book/lean-toolchain`)
- Python 3 with `numpy` and `matplotlib`

The Python executable used during the build can be changed with the `PYTHON` environment variable.

## Build

```
cd basic-book
lake run versoMain Main.lean
```

The generated site is written to `basic-book/_out/html-multi/`.

## View locally

From the repository root:

```
python serve.py 8000 --bind 127.0.0.1 -d basic-book/_out/html-multi
```

Then open <http://localhost:8000>.

## Credits

Based on the `basic-book` template from
[leanprover/verso-templates](https://github.com/leanprover/verso-templates).
