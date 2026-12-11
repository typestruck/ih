module Ih.Character where

open import Ih.Map using (Coordinate)
open import Agda.Builtin.String using (String)
open import Data.List using (List)
open import Agda.Builtin.Nat using (Nat)

data Gender : Set where
  male : Gender
  female : Gender
  nonBinary : Gender

-- the species / race / larp / profession
data Role : Set where
  human : Role
  witch : Role
  other : String → Role

data Hostility : Set where
  none : Hostility
  others : Hostility
  all : Hostility
  selective : List String → Hostility

record Character : Set where
  constructor makeCharacter
  field
    name : String
    age : Nat
    gender : Gender
    role : Role
    mainTrait : String
    secondaryTrait : String
    hostile : Hostility
    position : Coordinate
