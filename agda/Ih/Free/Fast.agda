module Ih.Free.Fast where

{-# FOREIGN GHC {-# LANGUAGE GADTs #-} #-}

{-# FOREIGN GHC
    import Data.TASequence.FastCatQueue (FastTCQueue, (|>), tempty)
    import qualified Data.TASequence.FastCatQueue as TQueue
#-}

-- what we are doing here is basically reflection without remorse but the types are a little bit different (from freer monads)
{-# FOREIGN GHC
    newtype Kleisli f a b = Kleisli (a → Free f b)

    -- we need the type above for the queue type and this one to not have to partially apply in either haskell (not allowed with synomyms) or agda (not allowed with a COMPILE pragma)
    type Queue f a b = FastTCQueue (Kleisli f) a b

    data Free f a where
        Pure :: a → Free f a
        Impure :: f x → Queue f x a → Free f a

    empty :: Queue f a a
    empty = tempty

    snoc :: Queue f a b → (b → Free f c) → Queue f a c
    snoc q f = q |> Kleisli f
#-}

postulate
    Queue : (Set → Set) → Set → Set → Set₁

{-# COMPILE GHC Queue = type Queue #-}

data Free (F : Set → Set) (A : Set) : Set₁ where
    pure : A → Free F A
    impure : {X : Set} → F X → Queue F X A → Free F A

{-# COMPILE GHC Free = data Free (Pure | Impure) #-}

private
    variable
        F : Set → Set
        A B C : Set

postulate
    empty : Queue F A A
    snoc : Queue F A B → (B → Free F C) → Queue F A C

{-# COMPILE GHC empty = \_ _ → empty #-}
{-# COMPILE GHC snoc  = \_ _ _ _ → snoc #-}

_>>=_ : Free F A → (A → Free F B) → Free F B
pure a >>= f = f a
impure x q >>= f = impure x (snoc q f)

_>>_ : Free F A → Free F B → Free F B
f >> ff = f >>= (λ a → ff)

liftF : F A → Free F A
liftF c = impure c empty

