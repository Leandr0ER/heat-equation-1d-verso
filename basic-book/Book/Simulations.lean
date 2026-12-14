import VersoManual
import Book.Plot
import Book.HeatEquation1D

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open Book

set_option verso.code.warnLineLength 0

#doc (Manual) "Simulation of the Exact Solution" =>

Simulations:

```lean
def triple (n : Nat) : Nat := n + n + n
```

# Plotting with Python

This section plots the exact solution of the heat equation using Python.
The script below uses NumPy and Matplotlib to draw $`u(x,t)` at several times with $`\alpha = 1`.
Run it from the `basic-book` directory with `python scripts/heat_plot.py`; it writes the file `static/heat_python.svg`.

```showFile
scripts/heat_plot.py
```

The resulting plot:

```svgFile
static/heat_python.svg
```

# Plotting with Lean

This section plots the exact solution of the heat equation using Lean.
The following functions draw the solution `heatU`, defined in the previous chapter, as an SVG image:

```lean
/-- Maps a point `(x, u)` of `[0,1] × [0,1]` to SVG coordinates. -/
def toSvg (x u : Float) : String :=
  s!"{50 + 520 * x},{280 - 260 * u}"

def heatCurve (α t : Float) (color : String) : String := Id.run do
  let n := 100
  let mut points := ""
  for i in [0:n+1] do
    let x := i.toFloat / n.toFloat
    points := points ++ toSvg x (heatU α t x) ++ " "
  return s!"<polyline fill='none' stroke='{color}' stroke-width='2' points='{points}'/>"

def axes : String :=
  "<polyline fill='none' stroke='black' points='50,20 50,280 570,280'/>" ++
  "<text x='50' y='296' text-anchor='middle'>0</text>" ++
  "<text x='310' y='296' text-anchor='middle'>0.5</text>" ++
  "<text x='570' y='296' text-anchor='middle'>1</text>" ++
  "<text x='44' y='284' text-anchor='end'>0</text>" ++
  "<text x='44' y='154' text-anchor='end'>0.5</text>" ++
  "<text x='44' y='24' text-anchor='end'>1</text>" ++
  "<text x='310' y='314' text-anchor='middle'>x</text>"

def legendEntry (i : Nat) (label color : String) : String :=
  let y := 30 + 18 * i
  s!"<line x1='450' y1='{y}' x2='475' y2='{y}' stroke='{color}' stroke-width='2'/>" ++
  s!"<text x='482' y='{y + 4}'>{label}</text>"

/-- Plots the solution at each of the given times, as `(time, label, color)` triples. -/
def heatSvg (α : Float) (curves : List (Float × String × String)) : String := Id.run do
  let mut body := axes
  let mut i := 0
  for (t, label, color) in curves do
    body := body ++ heatCurve α t color ++ legendEntry i label color
    i := i + 1
  return "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 600 320' width='600' " ++
    "font-family='sans-serif' font-size='12'>" ++ body ++ "</svg>"
```

The plot is generated when the book is built, by evaluating:

```leanHtml
heatSvg 1.0 [(0.0, "t = 0", "#1f77b4"), (0.02, "t = 0.02", "#ff7f0e"),
             (0.05, "t = 0.05", "#2ca02c"), (0.1, "t = 0.1", "#d62728")]
```

# Plotting with JavaScript

This section plots the exact solution of the heat equation using JavaScript.
The plot is interactive: move the sliders to change $`\alpha` and $`t`.
The dashed gray curve is the initial condition $`u(x,0) = \sin(\pi x)`.

```scriptFile
static/heat_plot.js
```

The script that draws it:

```showFile
static/heat_plot.js
```

# Plotting with Vega-Lite

This section combines the two previous approaches: Lean computes the data when the book is built, and
[Vega-Lite](https://vega.github.io/vega-lite/) draws it in the browser.
Instead of drawing the plot by hand, Lean writes a declarative specification in JSON that describes the data,
the type of mark (lines), and which field goes on each axis. Vega-Lite takes care of axes, scales and legend.

The data are the points of the exact solution, reusing `heatU`:

```lean
def heatData (α : Float) (curves : List (Float × String)) : Array Lean.Json := Id.run do
  let n := 100
  let mut rows := #[]
  for (t, label) in curves do
    for i in [0:n+1] do
      let x := i.toFloat / n.toFloat
      rows := rows.push (json% {"x": $(x), "u": $(heatU α t x), "t": $(label)})
  return rows

def heatVegaLite (α : Float) (curves : List (Float × String)) : String :=
  let spec := json% {
    "width": 500,
    "height": 280,
    "data": {"values": $(heatData α curves)},
    "mark": {"type": "line", "tooltip": true},
    "params": [
      {"name": "zoom", "select": "interval", "bind": "scales"},
      {"name": "curve", "select": {"type": "point", "fields": ["t"]}, "bind": "legend"}
    ],
    "encoding": {
      "x": {"field": "x", "type": "quantitative"},
      "y": {"field": "u", "type": "quantitative", "title": "u(x, t)"},
      "color": {"field": "t", "type": "nominal", "title": "time"},
      "opacity": {"condition": {"param": "curve", "value": 1}, "value": 0.15}
    }
  }
  spec.compress
```

The chart is generated from:

```vegaLite
heatVegaLite 1.0 [(0.0, "t = 0"), (0.02, "t = 0.02"), (0.05, "t = 0.05"), (0.1, "t = 0.1")]
```

The chart is interactive: hover over a curve to see its values, click a time in the legend to highlight its curve,
drag to pan and scroll to zoom.
