import VersoManual
import Book.Introduction
import Book.HeatEquation1D
import Book.Simulations
import Book.FiniteDifferences
import Book.Surface3D

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean

set_option pp.rawOnError true

#doc (Manual) "Heat Equation 1D with verso" =>

%%%
authors := ["Leighton Estrada"]
%%%

This is a short book written with Verso's Manual genre.

{include 1 Book.Introduction}

{include 1 Book.HeatEquation1D}

{include 1 Book.Simulations}

{include 1 Book.FiniteDifferences}

{include 1 Book.Surface3D}
