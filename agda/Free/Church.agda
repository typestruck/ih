module Free.Church where

open import Level using (Level; suc; _⊔_)
open import Function.Base using (_$_; _∘_)
open import Effect.Functor using (RawFunctor)
open import Effect.Applicative using (RawApplicative)
open import Effect.Monad using (RawMonad)

private
    variable
        m n : Level

-- F cannot be a variable, i need to understand why later
data Free (F : Set m -> Set n) (A : Set m) : Set (suc m ⊔ n) where
    free : ({R : Set m} → (A → R) → (F R → R) → R) → Free F A

private
    variable
        F : Set m -> Set n
        A B : Set m

    unfree : Free F A → ({R : Set m} → (A → R) → (F R → R) → R)
    unfree (free f) = f

functor : RawFunctor (Free F)
functor = record { _<$>_ = map }
  where
    map : (A → B) → Free F A → Free F B
    map f (free g) = free (λ h → g (h ∘ f))

applicative : RawApplicative (Free F)
applicative =
    record {
        rawFunctor = functor;
        pure       = pureF;
        _<*>_      = apl
    }
  where
    pureF : A → Free F A
    pureF a = free (λ h _ → h a)

    apl : Free F (A → B) → Free F A → Free F B
    apl (free f) (free g) = free (λ h i -> f (λ a -> g (h ∘ a) i) i)

monad : RawMonad (Free F)
monad =
    record {
        rawApplicative = applicative;
        _>>=_ = bind
    }
  where
    bind : Free F A → (A → Free F B) → Free F B
    bind (free m) f = free (λ g h -> m (λ a -> unfree (f a) g h) h)


