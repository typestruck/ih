module Ih.World where

open import Data.Nat.Base using (ℕ)
open import Agda.Builtin.List using (List)

open import Ih.Data.Float using (Float)
open import Ih.Map using (Coordinate; _,_,_; Fixture)
open import Ih.Player using (Player)
{-# FOREIGN GHC import MAlonzo.Code.Ih.Map (Coordinate) #-}

size : Float
size = 10000000.0

{-# FOREIGN GHC data Camera = Camera Coordinate Coordinate Integer Integer #-}

-- here to avoid cyclic imports
record Camera : Set where
    constructor makeCamera2d
    field
        offset : Coordinate
        target : Coordinate
        rotation : ℕ
        zoom : ℕ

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
