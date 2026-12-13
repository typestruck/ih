module Ih.Map where

open import Agda.Builtin.Nat using (Nat)

record Coordinate : Set where
    constructor _,_,_
    field
        x y z : Nat

infix 2 _,_,_

data Material : Set where
    rock : Material

record Fixture : Set where
    constructor makeFixture
    field
        material : Material
        position : Coordinate

