module Ih.Command where

open import Level using (Level; suc)
open import Effect.Functor using (RawFunctor)
open import Agda.Builtin.Unit using (⊤; tt)
open import Function.Base using (_$_)

open import Free.Church using (Free; free)
import Free.Church as Church

private
    variable
        l : Level
        A B : Set l

data Command {l : Level} (Next : Set l) : Set l where
    initializeWindowC : Next -> Command Next

private
    functor : RawFunctor {l} Command
    functor = record { _<$>_ = map }
      where
        map : (A → B) → Command A → Command B
        map f (initializeWindowC next) = initializeWindowC (f next)

    -- i doubt we will need it for other types but this should be generic
    makeFree : {l : Level} -> {A : Set l} -> Command A -> Free Command A
    makeFree f = free (\g h -> h (g <$> f))
      where
        open RawFunctor functor

Game : {l : Level} -> (R : Set l) -> Set (suc l)
Game R = Free Command R

initializeWindow : Game ⊤
initializeWindow = makeFree $ initializeWindowC tt