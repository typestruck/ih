module Ih.Player where

open import Agda.Builtin.Nat using (Nat)
open import Function using (_$_)
open import Agda.Builtin.String using (String)

open import Ih.Character using (Gender; Role; Character; makeCharacter; none)
open import Ih.Map using (Coordinate)

record Player : Set where
  constructor fromCharacter
  field
      character : Character

make : String → Nat → Gender → Role → String → String → Coordinate → Player
make name age gender role mainTrait secondaryTrait position =
    fromCharacter $ makeCharacter name age gender role mainTrait secondaryTrait none position

move : Player → (Coordinate → Coordinate) → Player
move player to = record player { character = record character { position = to $ character .position } }
  where
    open Player player
    open Character
