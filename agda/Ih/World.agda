module Ih.World where

open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.List using (List)

open import Ih.Data.Float using (Float; _nf)
open import Ih.Map using (Coordinate; _,_,_; Fixture)
open import Ih.Player using (Player)

size : Nat
size = 10000000

{-# FOREIGN GHC data ScreenCoordinate = ScreenCoordinate Float Float  #-}

-- while our world is nice and nat, the underlining library takes floats
data ScreenCoordinate : Set where
    _,,_ : Float → Float → ScreenCoordinate

{-# COMPILE GHC ScreenCoordinate = data ScreenCoordinate (ScreenCoordinate) #-}

infix 2 _,,_

{-# FOREIGN GHC data Camera = Camera ScreenCoordinate ScreenCoordinate Integer Integer #-}

-- here to avoid cyclic imports
record Camera : Set where
    constructor makeCamera2d
    field
        offset : ScreenCoordinate
        target : ScreenCoordinate
        rotation : Nat
        zoom : Nat

{-# COMPILE GHC Camera = data Camera (Camera) #-}

data Visible : Set where
    corners : (topLeft : Coordinate) → (bottomLeft : Coordinate) → (topRight : Coordinate) → (bottomRight : Coordinate) → Visible

record World : Set where
  constructor makeWorld
  field
      fixtures : List Fixture
      player : Player
      camera : Camera
      visible : Visible
