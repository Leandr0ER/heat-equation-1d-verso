import VersoManual

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean

#doc (Manual) "Heat Equation 1D" =>

Consider the one-dimensional heat equation:

$$`u_t = \alpha\, u_{xx}, \qquad x\in[0,1],\; t>0`

with boundary conditions

$$`u(0,t) = u(1,t) = 0`

and initial condition

$$`u(x,0) = \sin(\pi x).`

The exact solution is

$$`u(x,t) = e^{-\alpha \pi^2 t}\sin(\pi x).`

# Definitions in Lean

The problem above can be written in Lean using the `Float` type, so that every definition can be evaluated.
The first definitions are the constant $`\pi`, the initial condition and the exact solution:

```lean
def piF : Float := 3.141592653589793

/-- The initial condition `u(x, 0) = sin(πx)`. -/
def heatInitial (x : Float) : Float :=
  Float.sin (piF * x)

/-- The exact solution `u(x, t) = exp(-απ²t) sin(πx)`. -/
def heatU (α t x : Float) : Float :=
  Float.exp (-α * piF * piF * t) * heatInitial x
```

The heat equation says that the _residual_ $`u_t - \alpha\, u_{xx}` is zero.
Here both derivatives are approximated by centered differences with a small step $`h`:

```lean
/-- Approximates `u_t - α u_xx` at `(x, t)`. -/
def heatResidual (α : Float) (u : Float → Float → Float)
    (t x : Float) (h : Float := 1e-4) : Float :=
  let ut := (u (t + h) x - u (t - h) x) / (2 * h)
  let uxx := (u t (x+h) - 2 * u t x + u t (x-h)) / (h*h)
  ut - α * uxx
```

We can now check numerically, at a sample point, that the exact solution satisfies the equation,
the boundary conditions and the initial condition:

```lean (name := heatCheck)
#eval
  let α := 1.0
  let res := heatResidual α (heatU α) 0.1 0.3
  let left := heatU α 0.1 0
  let right := heatU α 0.1 1
  let init := heatU α 0 0.3 - heatInitial 0.3
  [ decide (res.abs < 1e-5), decide (left.abs < 1e-12),
    decide (right.abs < 1e-12), decide (init.abs < 1e-12) ]
```

```leanOutput heatCheck
[true, true, true, true]
```

These checks are numerical evidence at particular points, not a proof.
