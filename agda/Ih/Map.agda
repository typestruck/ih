module Ih.Map where

open import Agda.Builtin.Nat using (Nat)
open import Raylib.Graphics using (Vector2)
import Raylib.Graphics as Graphics
import Agda.Builtin.Float as Float

-- the idea for the map is to use the same procedure for all times (day, night, special)
-- and just change lighting and what kind of thing is in there for each
-- this way the level is a continuous thing, not floors

record Coordinate : Set where
  constructor _,_,_
  field
    x y z : Nat

data Material : Set where
  rock : Material

record Fixture : Set where
  constructor makeFixture
  field
    material : Material
    position : Coordinate

