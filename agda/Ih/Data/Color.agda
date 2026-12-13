module Ih.Data.Color where

open import Agda.Builtin.Nat using (Nat)

{-# FOREIGN GHC data Color = Color Integer Integer Integer Integer  #-}

data Color : Set where
    color : (r : Nat) → (g : Nat) → (b : Nat) → (a : Nat) → Color

{-# COMPILE GHC Color = data Color (Color) #-}

white : Color
white = color 245 245 245 255

gray : Color
gray = color 130 130 130 255

green : Color
green = color 0 228 48 255