module Ih.Render where

open import Agda.Builtin.Nat
open import Data.Nat
open import Agda.Builtin.String using (String)
open import Agda.Builtin.Unit using (⊤)
open import IO.Primitive.Core using ( _>>_)
open import Data.Bool using (Bool; _∨_)
open import IO.Primitive.Core using (IO; pure; _>>=_; _>>_)
open import Agda.Builtin.Float using (Float)
import Data.Nat.Show as Show
import Agda.Builtin.Float as Float
open import Data.List using (_++_; List; [])
open import Function using (_$_)
import Data.List as List
open import Ih.Character using (Character)
open import Ih.Player using (Player; fromCharacter)
import Ih.Player as Player
open import Ih.Map using (Coordinate; Fixture; makeFixture; _,_,_; Material; rock)
import Ih.Map as Map
open import Raylib.Graphics using (Camera2d)
open import Raylib.Graphics as Graphics

open Character
open Player.Player
open Coordinate
open Fixture

data Visible : Set where
  corners : (topLeft : Coordinate) -> (bottomLeft : Coordinate) -> (topRight : Coordinate) -> (bottomRight : Coordinate) -> Visible

record World : Set where
  constructor makeWorld
  field
    fixtures : List Fixture
    player : Player
    camera : Camera2d
    visible : Visible

size : Nat
size = 10000000

chunks : Nat
chunks = 50

tile : Nat
tile = 1

-- we make a rectangle around the existing rectangle
generateChunks : Visible -> List Fixture
generateChunks (corners topLeft bottomLeft topRight bottomRight) = List.map (makeFixture rock) grid
  where
    step : Nat → Nat -> Nat -> Nat -> List Coordinate
    step startx starty county n = let cxn = startx + n in List.applyUpTo (λ m → cxn , (starty + m) , 0) county

    makeRectangle : Nat -> Nat -> Nat -> Nat -> List Coordinate
    makeRectangle startx starty countx county = List.concat $ List.applyUpTo (step startx starty county) countx

    grid =
        makeRectangle (topLeft .x ∸ chunks) (topLeft .y) chunks (1 ⊔ (bottomLeft .y ∸ topLeft .y)) ++
        makeRectangle (topLeft .x ∸ chunks) (topLeft .y ∸ chunks) (chunks + topRight .x ∸ topLeft .x + chunks ) chunks ++
        makeRectangle (topRight .x) (topRight .y) chunks (1 ⊔ (bottomRight .y ∸ topRight .y)) ++
        makeRectangle (bottomLeft .x ∸ chunks) (bottomLeft .y) (chunks + bottomRight .x ∸ bottomLeft .x + chunks) chunks

expandVisible : Visible -> Visible
expandVisible (corners topLeft bottomLeft topRight bottomRight) =
    corners ((topLeft .x ∸ chunks) , (topLeft .y ∸ chunks) , 0)
            ((bottomLeft .x ∸ chunks) , (bottomLeft .y + chunks) , 0)
            ((topRight .x + chunks) , (topRight .y ∸ chunks) , 0)
            ((bottomRight .x + chunks) , (bottomRight .y + chunks) , 0)

drawFixture : Fixture → IO ⊤
drawFixture fixture = Graphics.drawRectangle fx fy tile tile gray
  where
    fx = fixture .position .x
    fy = fixture .position .y

drawPlayer : Player → IO ⊤
drawPlayer (fromCharacter player ) = Graphics.drawRectangle px py tile tile green
  where
    px = player .position .x
    py = player .position .y

toVector2 : Coordinate → Vector2
toVector2 (x , y , _) = Graphics.makeVector2 (Float.primNatToFloat x) (Float.primNatToFloat y)

toCameraTarget : Player → Vector2
toCameraTarget (fromCharacter player) = Graphics.makeVector2 (offsetted $ player .position .x) (offsetted $ player .position .y)
  where
    offsetted : Nat -> Float -- to center on the screen
    offsetted n = Float.primFloatPlus (Float.primNatToFloat n) 0.5


shouldGenerateChunks : Player -> Visible -> IO Bool
shouldGenerateChunks player (corners topLeft bottomLeft topRight bottomRight) =
    pure (Graphics.checkCollisionPointLine pposition (toVector2 topLeft) (toVector2 topRight) threshold ∨
          Graphics.checkCollisionPointLine pposition (toVector2 topLeft) (toVector2 bottomLeft) threshold ∨
          Graphics.checkCollisionPointLine pposition (toVector2 bottomLeft) (toVector2 bottomRight) threshold ∨
          Graphics.checkCollisionPointLine pposition (toVector2 bottomRight) (toVector2 topRight) threshold)
  where
    threshold = 20
    pposition = toVector2 $ player .toCharacter .position