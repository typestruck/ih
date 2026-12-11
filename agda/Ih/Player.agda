module Ih.Player where

open import Ih.Character using (Gender;Role;Character;makeCharacter;none)
open import Ih.Map using (Coordinate)
open import Agda.Builtin.Nat using (Nat)
open import Function using (_$_)
open import Agda.Builtin.String using (String)

record Player : Set where
  constructor fromCharacter
  field
    toCharacter : Character

make : String → Nat → Gender → Role → String → String → Coordinate → Player
make name age gender role mainTrait secondaryTrait position =
  fromCharacter $ makeCharacter name age gender role mainTrait secondaryTrait none position
