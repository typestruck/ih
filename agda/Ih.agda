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

open import Ih.Data.Float using (Float; _nf; _ff; _/f_)
import Ih.Data.Float as Float
open import Ih.Character using (female; human)
import Ih.Character as Character
import Ih.Player as Player
open import Ih.Map using (Coordinate; _,_,_)
open import Ih.Map as Map
open import Ih.World using (World; makeWorld; size; corners; _,,_)
import Ih.Render as Render
open import Ih.Command using (Game; _>>=_; _>>_; pure)
open import Ih.Data.Tuple using (Tuple; _×_)
import Ih.Command as Command
open import Ih.Data.Key using (keyD; keyA; keyS; keyW)
open import Ih.Data.Color using (white)

-- alternative use the standard category stuff from the std lib
for : { A : Set } → (A → Game ⊤) → List A → Game ⊤
for f [] = pure tt
for f (item ∷ rest) = f item >> for f rest

act : World → Game World
act world = do
    walkFoward ← Command.keyDown? keyD
    walkBackwards ← Command.keyDown? keyA
    walkUp ← Command.keyDown? keyW
    walkDown ← Command.keyDown? keyS
    let
      newPlayer =
          Player.move player $ λ (px , py , pz) →
              record {
                  x = if walkFoward then px + 1 else (if walkBackwards then px ∸ 1 else px);
                  y = if walkDown then py + 1 else (if walkUp then py ∸ 1 else py);
                  z = pz
               }

    moreChunks? ← Render.shouldGenerateChunks newPlayer visible
    pure
        record world {
            player = newPlayer;
            camera = record camera { target = Render.toCameraTarget newPlayer };
            fixtures = if moreChunks? then fixtures ++ Render.generateChunks visible else fixtures;
            visible = if moreChunks? then Render.expandVisible visible else visible
        }
  where
    open World world

draw : World → Game ⊤
draw record { camera = wcamera; fixtures = wfixtures; player = wplayer } = do
    Command.fillScreen white
    Command.start2d wcamera
    for Render.drawFixture wfixtures
    Render.drawPlayer wplayer
    Command.end2d

loop : World → Game World
loop oldWord = do
    newWorld ← act oldWord
    draw newWorld
    pure newWorld

-- it is easier to have the program just be the game loop than putting it all in command
game : Nat → Nat → Tuple World (World → Game World)
game width height = world × loop
  where
    middle = size / 2
    startingPosition = middle , middle , 0
    grid = corners startingPosition startingPosition startingPosition startingPosition
    fixtured = Render.generateChunks grid

    defaultPlayer = Player.make "Nena" 28 female human "Ultra" "Powerful" startingPosition

    defaultCamera =
        record {
            offset = width nf /f 2.0 ff ,, height nf /f 2.0 ff;
            target = Render.toCameraTarget defaultPlayer;
            rotation = 0;
            zoom = 5 -- one unit in the map means n screen pixels
        }

    world = makeWorld fixtured defaultPlayer defaultCamera $ Render.expandVisible grid


