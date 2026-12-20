module Ih.Command where

-- it would be nice to automate the boilerplate here

{-# FOREIGN GHC {-# LANGUAGE GADTs #-} #-}

open import Agda.Builtin.Unit using (⊤; tt)
open import Function.Base using (_$_; _∘_)
open import Data.Nat.Base using (ℕ)
open import Agda.Builtin.Bool using (Bool)
open import Agda.Builtin.String using (String)
{-# FOREIGN GHC
    import Data.Text (Text)
    import Raylib.Types.Core (KeyboardKey(..))
    import MAlonzo.Code.Ih.Data.Color (Color)
    import MAlonzo.Code.Ih.World (Camera)
    import MAlonzo.Code.Ih.Map (Coordinate)
#-}

open import Ih.Data.Color using (Color)
open import Ih.Data.Key using (Key)
open import Ih.World using (World; Camera)
open import Ih.Map using (Coordinate)
open import Ih.Data.Float using (Float)
open import Ih.Free.Fast using (Free; _>>=_; _>>_; pure) public
import Ih.Free.Fast as Fast

{-# FOREIGN GHC
    data Command output where
        Log :: Text → Command ()
        IsKeyDown :: KeyboardKey → Command Bool
        IsApproachingLine :: Coordinate → Coordinate → Coordinate → Integer → Command Bool
        FillScreen :: Color → Command ()
        Start2d :: Camera → Command ()
        End2d :: Command ()
        DrawRectangle :: Coordinate → Double → Double → Color → Command ()
#-}

data Command : Set → Set  where
    logC : String → Command ⊤
    keyDownC : Key → Command Bool
    approachingLineC : Coordinate → Coordinate → Coordinate → ℕ → Command Bool
    fillScreenC : Color → Command ⊤
    start2dC : Camera → Command ⊤
    end2dC : Command ⊤
    drawRectangleC : Coordinate → Float → Float → Color → Command ⊤

{-# COMPILE GHC Command = data Command (Log | IsKeyDown | IsApproachingLine | FillScreen | Start2d | End2d | DrawRectangle) #-}

Game : (G : Set) → Set₁
Game G = Free Command G

log : String → Game ⊤
log  = Fast.liftF ∘ logC

keyDown? : Key → Game Bool
keyDown? = Fast.liftF ∘ keyDownC

approachingLine? : Coordinate → Coordinate → Coordinate → ℕ → Game Bool
approachingLine? p l m t = Fast.liftF $ approachingLineC p l m t

fillScreen : Color → Game ⊤
fillScreen = Fast.liftF ∘ fillScreenC

start2d : Camera → Game ⊤
start2d = Fast.liftF ∘ start2dC

end2d : Game ⊤
end2d = Fast.liftF end2dC

drawRectangle : Coordinate → Float → Float → Color → Game ⊤
drawRectangle cd w h c = Fast.liftF $ drawRectangleC cd w h c