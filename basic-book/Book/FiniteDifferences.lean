import VersoManual
import Book.Plot
import Book.Simulations

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open Book

set_option verso.code.warnLineLength 0

#doc (Manual) "Finite Difference Simulation" =>

In the previous chapter, every plot evaluated the exact solution.
In this chapter, Lean solves the heat equation numerically with finite differences,
and the result is compared with the exact solution.
Lean does all the computation when the book is built; Python, JavaScript and Vega-Lite only draw the data.

# The FTCS Scheme

Take $`N` intervals in space and a time step $`\Delta t`, with the grid
$`x_i = i\,\Delta x`, $`\Delta x = 1/N`, and $`t^n = n\,\Delta t`.
Replacing $`u_t` by a forward difference and $`u_{xx}` by a centered difference
gives the explicit FTCS (forward time, centered space) scheme:

$$`u_i^{n+1} = u_i^n + r\,\left(u_{i+1}^n - 2u_i^n + u_{i-1}^n\right), \qquad r = \frac{\alpha\,\Delta t}{\Delta x^2}`

starting from $`u_i^0 = \sin(\pi x_i)`, with $`u_0^n = u_N^n = 0` at the boundary.
The scheme is stable only when $`r \le 1/2`.

The following Lean code implements it, reusing `piF` and `heatU` from the chapter on the heat equation:

```lean
/-- The grid of `nx + 1` equally spaced points in `[0, 1]`. -/
def grid (nx : Nat) : Array Float :=
  Array.ofFn (n := nx + 1) fun i => i.val.toFloat / nx.toFloat

/-- One step of the FTCS scheme. The boundary values stay at 0. -/
def ftcsStep (r : Float) (u : Array Float) : Array Float :=
  Array.ofFn (n := u.size) fun i =>
    if i.val == 0 || i.val + 1 == u.size then 0
    else u[i] + r * (u[i.val + 1]! - 2 * u[i] + u[i.val - 1]!)

/-- All the time levels `u⁰, u¹, …, u^steps` of the FTCS scheme. -/
def ftcs (α : Float) (nx : Nat) (dt : Float) (steps : Nat) : Array (Array Float) := Id.run do
  let dx := 1 / nx.toFloat
  let r := α * dt / (dx * dx)
  let mut u := (grid nx).map fun x => Float.sin (piF * x)
  let mut levels := #[u]
  for _ in [0:steps] do
    u := ftcsStep r u
    levels := levels.push u
  return levels

/-- The error `|uᵢ - u(xᵢ, t)|` at each grid node. -/
def fdError (α t : Float) (xs u : Array Float) : Array Float :=
  (xs.zip u).map fun (x, v) => Float.abs (v - heatU α t x)

def maxError (α t : Float) (xs u : Array Float) : Float :=
  (fdError α t xs u).foldl max 0
```

All the examples below use $`\alpha = 1`, $`N = 20` and $`\Delta t = 0.001`,
so that $`\Delta x = 0.05` and $`r = 0.4`.

# Lean and Python

Lean solves the scheme and collects snapshots at a few time levels, as JSON:

```lean
/-- Snapshots of the FTCS solution at the given time levels, as `(level, label)` pairs. -/
def fdSnapshots (α : Float) (nx : Nat) (dt : Float) (snaps : List (Nat × String)) : Lean.Json :=
  let levels := ftcs α nx dt (snaps.foldl (fun m (n, _) => max m n) 0)
  let xs := grid nx
  let fine := grid 100
  Lean.Json.arr <| snaps.toArray.map fun (n, label) =>
    let t := n.toFloat * dt
    json% {
      "label": $(label),
      "x": $(xs),
      "numerical": $(levels[n]!),
      "error": $(fdError α t xs levels[n]!),
      "xFine": $(fine),
      "exact": $(fine.map (heatU α t ·))
    }
```

When the book is built, the `pythonPlot` block evaluates the Lean expression and hands the JSON to the
Python script, which only draws it with Matplotlib and returns an SVG image:

```pythonPlot "scripts/fd_plot.py"
(fdSnapshots 1.0 20 0.001 [(20, "t = 0.02"), (50, "t = 0.05"), (100, "t = 0.1")]).compress
```

The Python script:

```showFile
scripts/fd_plot.py
```

# Lean and JavaScript

Lean computes every time level from $`t = 0` to $`t = 0.1`, together with the exact solution and the maximum error:

```lean
/-- The whole FTCS history, the exact solution and the maximum error at each time level. -/
def fdHistory (α : Float) (nx : Nat) (dt : Float) (steps : Nat) : Lean.Json :=
  let levels := ftcs α nx dt steps
  let xs := grid nx
  let fine := grid 50
  let times := (List.range (steps + 1)).toArray.map fun n => n.toFloat * dt
  json% {
    "dt": $(dt),
    "x": $(xs),
    "xFine": $(fine),
    "numerical": $(levels),
    "exact": $(times.map fun t => fine.map (heatU α t ·)),
    "maxError": $((times.zip levels).map fun (t, u) => maxError α t xs u)
  }
```

The `jsPlot` block stores these data in the page, and a JavaScript file draws them.
Move the slider to step through time: the dots are the FTCS solution computed by Lean,
and the line is the exact solution.

```jsPlot "static/fd_plot.js"
(fdHistory 1.0 20 0.001 100).compress
```

The JavaScript file:

```showFile
static/fd_plot.js
```

# Lean and Vega-Lite

Lean writes a Vega-Lite specification with two charts: the FTCS solution against the exact solution at a few
times, and the maximum error over time.

```lean
def fdVegaLite (α : Float) (nx : Nat) (dt : Float) (steps : Nat) (snaps : List (Nat × String)) : String :=
  let levels := ftcs α nx dt steps
  let xs := grid nx
  let fine := grid 100
  let solution := snaps.toArray.flatMap fun (n, label) =>
    let t := n.toFloat * dt
    fine.map (fun x => json% {"x": $(x), "u": $(heatU α t x), "t": $(label), "kind": "exact"}) ++
    (xs.zip levels[n]!).map (fun (x, u) => json% {"x": $(x), "u": $(u), "t": $(label), "kind": "FTCS"})
  let errors := (List.range (steps + 1)).toArray.map fun n =>
    let t := n.toFloat * dt
    json% {"t": $(t), "error": $(maxError α t xs levels[n]!)}
  let spec := json% {
    "hconcat": [
      {
        "title": "Exact solution (lines) and FTCS (dots)",
        "width": 320, "height": 260,
        "data": {"values": $(solution)},
        "encoding": {
          "x": {"field": "x", "type": "quantitative"},
          "y": {"field": "u", "type": "quantitative", "title": "u(x, t)"},
          "color": {"field": "t", "type": "nominal", "title": "time"},
          "tooltip": [{"field": "kind"}, {"field": "t"}, {"field": "x"}, {"field": "u"}]
        },
        "layer": [
          {"transform": [{"filter": {"field": "kind", "equal": "exact"}}], "mark": "line"},
          {"transform": [{"filter": {"field": "kind", "equal": "FTCS"}}], "mark": {"type": "point", "filled": true}}
        ]
      },
      {
        "title": "Maximum error over time",
        "width": 320, "height": 260,
        "data": {"values": $(errors)},
        "mark": {"type": "line", "tooltip": true},
        "encoding": {
          "x": {"field": "t", "type": "quantitative"},
          "y": {"field": "error", "type": "quantitative", "title": "max |FTCS - exact|", "axis": {"format": ".1e"}}
        }
      }
    ]
  }
  spec.compress
```

The chart is generated from:

```vegaLite
fdVegaLite 1.0 20 0.001 100 [(20, "t = 0.02"), (50, "t = 0.05"), (100, "t = 0.1")]
```
