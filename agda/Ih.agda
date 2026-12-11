module Ih where

open import Level renaming (zero to lzero)
open import Data.Nat
open import Agda.Builtin.Unit using (⊤; tt)
open import Agda.Builtin.Nat using (Nat)
import Data.Nat.Show as Show
open import Function using (_$_)
open import Data.List using (List; []; _∷_; _++_)
import Data.List as List
open import Data.Bool.Base using (if_then_else_)
open import Agda.Builtin.Float using (Float)
import Agda.Builtin.Float as Float
open import Effect.Monad using (RawMonad)

open import Ih.Character using (female; human)
import Ih.Character as Character
import Ih.Player as Player
open import Ih.Map using (Coordinate; _,_,_)
open import Ih.Map as Map
open import Ih.Render using (World; makeWorld; size; corners)
import Ih.Render as Render
open import Raylib.Graphics using (WindowResources; rayWhite; gray; keyW; keyA; keyS; keyD)
import Raylib.Graphics as Graphics
open import Free.Church  renaming (monad to freeMonad)
open import Ih.Command using (Game)
import Ih.Command as Command

-- i am not sure if we can get away with not needing the f level
open RawMonad {f = lzero} {F = Game} freeMonad

game : Game ⊤
game = do
    Command.initializeWindow
    pure tt


-- thats forM but i am not sure yet how these work
-- for : { A : Set } → (A → IO ⊤) → List A → IO ⊤
-- for f [] = pure tt
-- for f (item ∷ rest) = f item >> for f rest

-- loop : World → IO World
-- loop oldWord = Graphics.drawing $ do
--     newWorld <- act oldWord
--     draw newWorld
--     pure newWorld
--   where
--     draw : World -> IO ⊤
--     draw world = do
--         Graphics.clearBackground rayWhite
--         Graphics.beginMode2D $ world .camera
--         for Render.drawFixture $ world .fixtures
--         Render.drawPlayer $ world .player
--         Graphics.endMode2D

--     act : World -> IO World
--     act world = do
--         let
--           wplayer = world .player
--           cplayer = wplayer .toCharacter
--           wcamera = world .camera
--           px = cplayer .position .x
--           py = cplayer .position .y
--           fixtures = world .fixtures
--           wvisible = world .visible

--         walkFoward <- Graphics.isKeyDown keyD
--         walkBackwards <- Graphics.isKeyDown keyA
--         walkUp <- Graphics.isKeyDown keyW
--         walkDown <- Graphics.isKeyDown keyS

--         let
--           newPlayer = record wplayer {
--               toCharacter = record cplayer {
--                   position = record (cplayer .position) {
--                       x = if walkFoward then px + 1 else (if walkBackwards then px ∸ 1 else px);
--                       y = if walkDown then py + 1 else (if walkUp then py ∸ 1 else py)
--                     }
--                 }
--             }

--         moreChunks? <- Render.shouldGenerateChunks newPlayer wvisible

--         pure record world {
--             player = newPlayer ;
--             camera = record wcamera { target = Render.toCameraTarget newPlayer } ;
--             fixtures = if moreChunks? then fixtures ++ Render.generateChunks wvisible else fixtures ;
--             visible = if moreChunks? then Render.expandVisible wvisible else wvisible
--           }

-- initialize : World → WindowResources → IO ⊤
-- initialize world window = do
--     monitor <- Graphics.getCurrentMonitor
--     width <- Graphics.getMonitorWidth monitor
--     height <- Graphics.getMonitorHeight monitor
--     Graphics.setWindowSize width height
--     Graphics.toggleFullscreen
--     Graphics.whileWindowOpen_ loop record world {
--         camera =
--             record (world .camera) {
--                 offset = Graphics.makeVector2 (half width) (half height)
--               }
--         }
--   where
--     half : Nat → Float
--     half n = Float.primFloatDiv (Float.primNatToFloat n) 2.0


-- main : IO ⊤
-- main = Graphics.withWindow 1920 1080 "ih" 60 $ initialize world
--   where
--     middle = size / 2
--     startingPosition = middle , middle , 0
--     grid = corners startingPosition startingPosition startingPosition startingPosition
--     fixtured = Render.generateChunks grid
--     defaultPlayer = Player.make "Nena" 28 female human "Ultra" "Powerful" startingPosition
--     defaultCamera = record {
--         offset = Graphics.makeVector2 0.0 0.0 ;
--         target = Render.toCameraTarget defaultPlayer;
--         rotation = Graphics.toPlainFloat 0.0;
--         zoom = Graphics.toPlainFloat 5.0 -- one unit in the map means n screen pixels
--       }
--     world = makeWorld fixtured defaultPlayer defaultCamera $ Render.expandVisible grid



