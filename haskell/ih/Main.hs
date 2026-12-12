{-# LANGUAGE RankNTypes, GADTs #-}
module Main (main) where

import Data.TASequence.FastCatQueue ((><), TAViewL(..))
import qualified Data.TASequence.FastCatQueue as TQueue
import qualified Data.Text.IO as TIO

import MAlonzo.Code.Free.Fast (Free(..), Kleisli(..), Queue)
import MAlonzo.Code.Ih.Command (Command(..))
import MAlonzo.Code.Ih (game)

--haskell code just interprets whatever commands agda doing whatever io is required
-- this saves the hassle of pretending agda is a general purpose language, while still using its full feature set (unlike agda2hs)
-- and also allows to switch backends easily if so desired

main :: IO ()
main = interpret commands game
  where
    commands :: forall o. Command o -> IO o
    commands (InitializeWindow) = pure 34
    commands (Log v) = TIO.putStrLn v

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