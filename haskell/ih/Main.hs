{-# LANGUAGE RankNTypes, GADTs, LambdaCase #-}
module Main (main) where

import Data.TASequence.FastCatQueue ((><), TAViewL(..))
import qualified Data.TASequence.FastCatQueue as TQueue
import qualified Data.Text.IO as TIO
import qualified Raylib.Util as Util
import qualified Raylib.Core as Core
import qualified Raylib.Core.Shapes as Shapes
import qualified Raylib.Types.Core as TCore
import Raylib.Types.Core.Camera (Camera2D(..))
import Linear.V2 (V2(..))

import MAlonzo.Code.Ih.Data.Tuple (Tuple(..))
import MAlonzo.Code.Ih.Data.Color (Color(..))
import MAlonzo.Code.Ih.Free.Fast (Free(..), Kleisli(..), Queue)
import MAlonzo.Code.Ih.Command (Command(..))
import qualified MAlonzo.Code.Ih as Ih
import MAlonzo.Code.Ih.World (Camera(..))
import MAlonzo.Code.Ih.Map (Coordinate(..))
import qualified GHC.Float as Float

--haskell code interprets a free monad from agda, doing whatever io is required
-- this saves the hassle of pretending agda is a general purpose language, while still using its full feature set (unlike agda2hs)
-- and also allows to switch backends easily if so desired
-- tho some bits are a real pain, like having to map data types between the two languages

main :: IO ()
main = Util.withWindow 1920 1080 "ih" 60 $ \_ -> do
    monitor <- Core.getCurrentMonitor
    width <- Core.getMonitorWidth monitor
    height <- Core.getMonitorHeight monitor
    Core.setWindowSize width height
    Core.toggleFullscreen
    let T (initialWorld, loop) = Ih.d_game_72 (fromIntegral width) (fromIntegral height)
    Util.whileWindowOpen_ (\world -> Util.drawing $ interpret commands $ loop world) initialWorld
  where
    commands :: forall o. Command o -> IO o
    commands = \case
        Log v -> TIO.putStrLn v
        IsKeyDown key -> Core.isKeyDown key
        IsApproachingLine l m n t -> pure $ Shapes.checkCollisionPointLine (toV2 l) (toV2 m) (toV2 n) (fromInteger t)
        FillScreen c -> Core.clearBackground $ toColor c
        Start2d c -> Core.beginMode2D $ toCamera c
        End2d -> Core.endMode2D
        DrawRectangle xy w h c -> Shapes.drawRectangleV (toV2 xy) (V2 (Float.double2Float w) (Float.double2Float h)) (toColor c)

    toV2 (Coordinate x y _) = V2 (Float.double2Float x) (Float.double2Float y)
    toColor (Color r g b a) = TCore.Color (fromInteger r) (fromInteger g) (fromInteger b) (fromInteger a)
    toCamera (Camera o t r z) = Camera2D (toV2 o) (toV2 t) (fromInteger r) (fromInteger z)

-- see agda/Ih/Free/Fast.agda
interpret :: Monad m => (forall x. f x → m x) → Free f a → m a
interpret _ (Pure a) = pure a
interpret meaning (Impure c queue) = do
    x <- meaning c
    case TQueue.tviewl queue of
        TAEmptyL → pure x
        Kleisli f :< rest → interpret meaning $ step (f x) rest
  where
    step :: Free f y → Queue f y z → Free f z
    step (Pure y) q = case TQueue.tviewl q of
        TAEmptyL → Pure y
        Kleisli f :< qs → step (f y) qs
    step (Impure sc q) qs = Impure sc (q >< qs)