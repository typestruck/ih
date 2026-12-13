module Ih.Data.Float where

open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.Float renaming (Float to AgdaFloat)
{-# FOREIGN GHC import GHC.Float as GFloat #-}

-- agda's float is haskell double
postulate
    Float : Set
    _nf : Nat → Float
    _ff : AgdaFloat → Float
    _+f_ : Float → Float → Float
    _/f_ : Float → Float → Float

infixl 24 _nf
infixl 24 _ff

{-# COMPILE GHC Float = type Float #-}
{-# COMPILE GHC _nf = fromIntegral #-}
{-# COMPILE GHC _ff = GFloat.double2Float #-}
{-# COMPILE GHC _+f_ = (+) #-}
{-# COMPILE GHC _/f_ = (/) #-}