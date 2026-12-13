-- for interoping with haskell

module Ih.Data.Tuple where

open import Level using (Level; _⊔_)

{-# FOREIGN GHC
    newtype Tuple a b c d = T (c , d)
#-}

private
    variable
        l m : Level
        A : Set l
        B : Set m

postulate
    Tuple : Set l → Set m → Set (l ⊔ m)
    fst : Tuple A B → A
    snd : Tuple A B → B
    _×_ : A → B → Tuple A B

{-# COMPILE GHC Tuple = type Tuple #-}
{-# COMPILE GHC fst = (\a b c d (T e) → fst e) #-}
{-# COMPILE GHC snd = (\a b c d (T e) → snd e) #-}
{-# COMPILE GHC _×_ = (\a b c d e f → T (e, f)) #-}
