import VersoManual
import Book.Plot
import Book.FiniteDifferences

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open Book

set_option verso.code.warnLineLength 0

#doc (Manual) "3D Visualization" =>

The plots in the previous chapters show $`u` as a function of $`x` at a few fixed times.
Here the solution is shown as a surface over the $`(x, t)` plane, with the height giving $`u(x,t)`,
so the whole evolution can be seen at once.

# The Surface in Lean

Lean computes the FTCS solution from the previous chapter on the whole $`(x, t)` grid,
together with the exact solution and the error. To keep the plots readable, only every few time levels are kept.

```lean
/-- Values on a grid: `u[j][i]` is the value at `x[i]`, `t[j]`. -/
structure HeatSurface where
  x : Array Float
  t : Array Float
  u : Array (Array Float)

/-- The FTCS solution, keeping every `every`-th time level. -/
def ftcsSurface (α : Float) (nx : Nat) (dt : Float) (steps every : Nat) : HeatSurface :=
  let levels := ftcs α nx dt steps
  let js := (List.range (steps / every + 1)).toArray.map (· * every)
  { x := grid nx, t := js.map (·.toFloat * dt), u := js.map (levels[·]!) }

/-- The exact solution on the same grid as `s`. -/
def exactSurface (α : Float) (s : HeatSurface) : HeatSurface :=
  { s with u := s.t.map fun t => s.x.map (heatU α t ·) }

/-- The error `|FTCS - exact|` on the grid of the FTCS solution `s`. -/
def errorSurface (α : Float) (s : HeatSurface) : HeatSurface :=
  { s with u := (s.t.zip s.u).map fun (t, row) => fdError α t s.x row }

/-- The three surfaces as JSON, for the Python and JavaScript plots. -/
def surfaceJson (α : Float) (nx : Nat) (dt : Float) (steps every : Nat) : Lean.Json :=
  let s := ftcsSurface α nx dt steps every
  json% {
    "x": $(s.x),
    "t": $(s.t),
    "ftcs": $(s.u),
    "exact": $((exactSurface α s).u),
    "error": $((errorSurface α s).u)
  }
```

All the plots use $`\alpha = 1`, $`N = 20`, $`\Delta t = 0.001` and $`t \in [0, 0.1]`, keeping every 5th time level.

# Lean Only

Lean draws the surface as an SVG image on its own. Each grid cell becomes a polygon:
its corners $`(x, t, u)` are rotated and projected onto the screen, the polygons are drawn
from the farthest to the closest (the painter's algorithm), and each one is colored by its value of $`u`.

```lean
/-- The direction the surface is seen from, in radians. -/
structure View where
  azimuth : Float := -0.6
  elevation : Float := 0.45

/--
Projects a point of the unit cube `[0,1]³` to the screen. The third component is the depth:
larger values are closer to the viewer.
-/
def project (v : View) (x y z : Float) : Float × Float × Float :=
  let (X, Y, Z) := (x - 0.5, y - 0.5, z - 0.5)
  let xr := X * Float.cos v.azimuth - Y * Float.sin v.azimuth
  let yr := X * Float.sin v.azimuth + Y * Float.cos v.azimuth
  let up := Z * Float.cos v.elevation + yr * Float.sin v.elevation
  let depth := Z * Float.sin v.elevation - yr * Float.cos v.elevation
  (300 + 260 * xr, 185 - 260 * up, depth)

/-- The viridis color map, for `v` in `[0, 1]`. -/
def viridis (v : Float) : String :=
  let stops : Array (Float × Float × Float) :=
    #[(68, 1, 84), (59, 82, 139), (33, 145, 140), (94, 201, 98), (253, 231, 37)]
  let s := (max 0 (min 1 v)) * 4
  let k := min 3 s.floor.toUInt64.toNat
  let f := s - k.toFloat
  let (r0, g0, b0) := stops[k]!
  let (r1, g1, b1) := stops[k + 1]!
  let c (a b : Float) := (a + f * (b - a)).round.toUInt64.toNat
  s!"rgb({c r0 r1},{c g0 g1},{c b0 b1})"

def surfaceSvg (v : View) (s : HeatSurface) : String := Id.run do
  let tMax := s.t.back!
  let pt (i j : Nat) := project v s.x[i]! (s.t[j]! / tMax) s.u[j]![i]!
  let mut quads : Array (Float × String) := #[]
  for j in [0:s.t.size - 1] do
    for i in [0:s.x.size - 1] do
      let corners := #[pt i j, pt (i + 1) j, pt (i + 1) (j + 1), pt i (j + 1)]
      let depth := corners.foldl (fun d (_, _, z) => d + z) 0 / 4
      let uAvg := (s.u[j]![i]! + s.u[j]![i + 1]! + s.u[j + 1]![i]! + s.u[j + 1]![i + 1]!) / 4
      let points := " ".intercalate (corners.map fun (px, py, _) => s!"{px},{py}").toList
      quads := quads.push (depth,
        s!"<polygon points='{points}' fill='{viridis uAvg}' stroke='#333' stroke-width='0.3'/>")
  -- Painter's algorithm: draw the farthest polygons first.
  let polygons := quads.qsort (fun a b => a.1 < b.1) |>.map (·.2)
  let (ox, oy, _) := project v 0 0 0
  -- The axes go behind the surface, and their labels on top of it, a little past the ends.
  let axes := [((1.15, 0, 0), "x"), ((0, 1.15, 0), "t"), ((0, 0, 1.15), "u")]
  let lines := axes.map fun ((x, y, z), _) =>
    let (ax, ay, _) := project v x y z
    s!"<line x1='{ox}' y1='{oy}' x2='{ax}' y2='{ay}' stroke='black'/>"
  let labels := axes.map fun ((x, y, z), label) =>
    let (lx, ly, _) := project v (x * 1.08) (y * 1.08) (z * 1.08)
    s!"<text x='{lx}' y='{ly}' text-anchor='middle' dominant-baseline='middle' " ++
    s!"stroke='white' stroke-width='3' paint-order='stroke'>{label}</text>"
  return "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 600 420' width='600' " ++
    "font-family='sans-serif' font-size='13'>" ++
    String.join lines ++ String.join polygons.toList ++ String.join labels ++ "</svg>"
```

The surface, generated when the book is built:

```leanHtml
surfaceSvg {} (ftcsSurface 1.0 20 0.001 100 5)
```

# Lean and Python

The `pythonPlot` block hands the surfaces computed by Lean to Matplotlib,
which draws the FTCS solution and the error in 3D:

```pythonPlot "scripts/surface_plot.py"
(surfaceJson 1.0 20 0.001 100 5).compress
```

The Python script:

```showFile
scripts/surface_plot.py
```

# Lean and JavaScript

The same data, drawn by JavaScript with the projection used in the Lean-only section.
Drag the surface to rotate it, and choose which surface to show:

```jsPlot "static/surface_plot.js"
(surfaceJson 1.0 20 0.001 100 5).compress
```

The JavaScript file:

```showFile
static/surface_plot.js
```

# Lean and Vega-Lite

Vega-Lite has no 3D charts. The usual way to show a surface $`u(x, t)` with it is a heat map:
$`x` and $`t` are the axes, and the color gives the value. Lean computes a rectangle for each grid point:

```lean
def surfaceVegaLite (α : Float) (nx : Nat) (dt : Float) (steps every : Nat) : String :=
  let s := ftcsSurface α nx dt steps every
  let err := errorSurface α s
  let (hx, ht) := (1 / nx.toFloat / 2, every.toFloat * dt / 2)
  let cells := Id.run do
    let mut cells := #[]
    for j in [0:s.t.size] do
      for i in [0:s.x.size] do
        let (x, t) := (s.x[i]!, s.t[j]!)
        cells := cells.push (json% {
          "x": $(x), "x0": $(x - hx), "x1": $(x + hx),
          "t": $(t), "t0": $(t - ht), "t1": $(t + ht),
          "u": $(s.u[j]![i]!), "error": $(err.u[j]![i]!)
        })
    return cells
  let heatMap (field title : String) := json% {
    "title": $(title),
    "width": 300, "height": 260,
    "mark": "rect",
    "encoding": {
      "x": {"field": "x0", "type": "quantitative", "title": "x"},
      "x2": {"field": "x1"},
      "y": {"field": "t0", "type": "quantitative", "title": "t"},
      "y2": {"field": "t1"},
      "color": {"field": $(field), "type": "quantitative", "scale": {"scheme": "viridis"}, "title": $(field)},
      "tooltip": [{"field": "x"}, {"field": "t"}, {"field": $(field), "format": ".2e"}]
    }
  }
  let spec := json% {
    "data": {"values": $(cells)},
    "hconcat": [$(heatMap "u" "FTCS solution u(x, t)"), $(heatMap "error" "Error |FTCS - exact|")],
    "resolve": {"scale": {"color": "independent"}}
  }
  spec.compress
```

```vegaLite
surfaceVegaLite 1.0 20 0.001 100 5
```
