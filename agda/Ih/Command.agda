module Ih.Command where

{-# FOREIGN GHC {-# LANGUAGE GADTs #-} #-}

open import Level using (Level; suc)
open import Effect.Functor using (RawFunctor)
open import Agda.Builtin.Unit using (⊤; tt)
open import Function.Base using (_$_; _∘_)
open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.String using (String)
{-# FOREIGN GHC import Data.Text (Text) #-}

open import Free.Fast using (Free; _>>=_) public
import Free.Fast as Fast

{-# FOREIGN GHC
    data Command output where
        InitializeWindow :: Command Integer
        Log :: Text → Command ()
#-}

data Command : Set → Set where
    initializeWindowC : Command Nat
    logC : String → Command ⊤

{-# COMPILE GHC Command = data Command (InitializeWindow | Log) #-}

Game : (G : Set) → Set₁
Game G = Free Command G

initializeWindow : Game Nat
initializeWindow = Fast.liftF initializeWindowC

log : String → Game ⊤
log v = Fast.liftF $ logC v
