import VersoManual

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean

#doc (Manual) "Introduction" =>

The study of how heat spreads has a long history. In 1701, Isaac Newton described how a hot body cools: the rate of cooling is proportional to the difference between its temperature and that of its surroundings. This law tells us how the temperature of a body changes in time, but not how heat is distributed inside it.

That question was answered by Joseph Fourier. In 1807 he presented to the Institut de France a memoir on the propagation of heat in solid bodies. He proposed that heat flows from hot regions to cold ones at a rate proportional to the temperature gradient, a principle now known as Fourier's law. Combining it with the conservation of energy leads to the heat equation, which in one space dimension describes, for example, the temperature along a thin insulated rod.

To solve the equation, Fourier wrote the initial temperature as a sum of sines and cosines, and claimed that very general functions could be represented in this way. The claim was controversial: Lagrange, one of the examiners, objected to it. Fourier's work nevertheless won a prize from the Institut in 1812, and he published it in 1822 in his book _Théorie analytique de la chaleur_ (The Analytical Theory of Heat).

The questions raised by this work shaped much of the mathematics that followed. In 1829 Dirichlet gave the first rigorous conditions under which a Fourier series converges. The heat equation also turned out to describe far more than heat: it appears in the diffusion of substances, in Einstein's 1905 study of Brownian motion, and in the Black-Scholes model used in finance.

This book studies the one-dimensional heat equation using Lean, a programming language and theorem prover. As a first example, here is a simple function that doubles a natural number:

```lean
def double (n : Nat) : Nat := n + n
```
