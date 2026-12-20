module Ih.Data.Float where

open import Data.Nat.Base using (ℕ)
open import Agda.Builtin.Float using (Float) public

-- agda's float is haskell double
postulate
    _nf : ℕ → Float
    _fn : Float → ℕ
    _/f_ : Float → Float → Float
    _⊔f_ : Float → Float → Float
    addNatFloat : ℕ → Float → Float
    subNatFloat : ℕ → Float → Float
    addFloatNat : Float → ℕ → Float
    subFloatNat : Float → ℕ → Float
    addFloatFloat : Float → Float → Float
    subFloatFloat : Float → Float → Float

infixl 24 _nf
infixl 24 _fn

{-# COMPILE GHC _nf = fromIntegral #-}
{-# COMPILE GHC _fn = truncate #-}
{-# COMPILE GHC addNatFloat = (\c d -> fromIntegral c + d) #-}
{-# COMPILE GHC subNatFloat = (\c d -> fromIntegral c - d) #-}
{-# COMPILE GHC addFloatNat = (\c d -> c + fromIntegral d) #-}
{-# COMPILE GHC subFloatNat = (\c d -> c - fromIntegral d) #-}
{-# COMPILE GHC addFloatFloat = (+) #-}
{-# COMPILE GHC subFloatFloat = (-) #-}
{-# COMPILE GHC _/f_ = (/) #-}
{-# COMPILE GHC _⊔f_ = max #-}

-- i cannot be bothered to type conversions for every single little thing
--  in every single coordinate or whatever op
record FloatMath (A B : Set) : Set where
    field
        _+f_ : A → B → Float
        _-f_ : A → B → Float

    infixl 6 _-f_
    infixl 6 _+f_

instance
    NatFloatMath : FloatMath ℕ Float
    NatFloatMath =
        record {
            _+f_ = addNatFloat;
            _-f_ = subNatFloat
        }

instance
    FloatNatMath : FloatMath Float ℕ
    FloatNatMath =
        record {
            _+f_ = addFloatNat;
            _-f_ = subFloatNat
        }

instance
    FloatFloatMath : FloatMath Float Float
    FloatFloatMath =
        record {
            _+f_ = addFloatFloat;
            _-f_ = subFloatFloat
        }