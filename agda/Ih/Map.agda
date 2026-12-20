module Ih.Map where

open import Data.Nat.Base using (ℕ)
open import Ih.Data.Float using (Float)

{-# FOREIGN GHC data Coordinate = Coordinate Double Double Double #-}

record Coordinate : Set where
    constructor _,_,_
    field
        x y z : Float

{-# COMPILE GHC Coordinate = data Coordinate (Coordinate) #-}

infix 2 _,_,_

data Material : Set where
    rock : Material

record Fixture : Set where
    constructor makeFixture
    field
        material : Material
        position : Coordinate

