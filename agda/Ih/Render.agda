module Ih.Render where

open import Data.Nat.Base
open import Data.Nat
open import Agda.Builtin.String using (String)
open import Agda.Builtin.Unit using (⊤)
open import Data.Bool using (Bool; _∨_)
import Data.Nat.Show as Show
open import Data.List using (_++_; List; [])
open import Function using (_$_)
import Data.List as List

open import Ih.Data.Float using (Float; FloatMath; _fn)
import Ih.Data.Float as Float
open import Ih.Character using (Character)
open import Ih.Player using (Player)
import Ih.Player as Player
open import Ih.Map using (Coordinate; Fixture; makeFixture; _,_,_; Material; rock)
import Ih.Map as Map
open import Ih.Command using (Game; _>>=_)
open import Ih.Command as Command
open import Ih.World using (World; Visible; corners)
open import Ih.Data.Color using (gray; green)

open Character
open Player.Player
open Coordinate
open Fixture

open FloatMath {{...}}

chunks : ℕ
chunks = 50

tile : Float
tile = 1.0

-- we make a rectangle around the existing rectangle
generateChunks : Visible → List Fixture
generateChunks (corners topLeft bottomLeft topRight bottomRight) = List.map (makeFixture rock) grid
  where
    step : Float → Float → ℕ → ℕ → List Coordinate
    step startx starty county n = let cxn = startx +f n in List.applyUpTo (λ m → cxn , starty +f m , 0.0) county

    makeRectangle : Float → Float → ℕ → ℕ → List Coordinate
    makeRectangle startx starty countx county = List.concat $ List.applyUpTo (step startx starty county) countx

    grid =
        makeRectangle (topLeft .x -f chunks) (topLeft .y) chunks (1 ⊔ (bottomLeft .y -f topLeft .y) fn) ++
        makeRectangle (topLeft .x -f chunks) (topLeft .y -f chunks) ((chunks +f topRight .x -f topLeft .x +f chunks) fn) chunks ++
        makeRectangle (topRight .x) (topRight .y) chunks (1 ⊔ (bottomRight .y -f topRight .y) fn ) ++
        makeRectangle (bottomLeft .x -f chunks) (bottomLeft .y) ((chunks +f bottomRight .x -f bottomLeft .x +f chunks) fn) chunks

expandVisible : Visible → Visible
expandVisible (corners topLeft bottomLeft topRight bottomRight) =
    corners (topLeft .x -f chunks , topLeft .y -f chunks , 0.0)
            (bottomLeft .x -f chunks , bottomLeft .y +f chunks , 0.0)
            (topRight .x +f chunks , topRight .y -f chunks , 0.0)
            (bottomRight .x +f chunks , bottomRight .y +f chunks , 0.0)

drawFixture : Fixture → Game ⊤
drawFixture record { position = fposition} = Command.drawRectangle fposition tile tile gray

drawPlayer : Player → Game ⊤
drawPlayer record { character = record { position = pposition } } = Command.drawRectangle pposition tile tile green

toCameraTarget : Player → Coordinate
toCameraTarget record { character = record { position = record { x = px; y = py } } } =  px +f 0.5 , py +f 0.5 , 0.0 -- to center on the screen

shouldGenerateChunks : Player → Visible → Game Bool
shouldGenerateChunks record { character = record { position = pposition }} (corners topLeft bottomLeft topRight bottomRight) = do
    top <- Command.approachingLine? pposition topLeft topRight threshold
    left <- Command.approachingLine? pposition topLeft bottomLeft threshold
    bottom <- Command.approachingLine? pposition bottomLeft bottomRight threshold
    right <- Command.approachingLine? pposition bottomRight topRight threshold
    pure $ top ∨ left ∨ bottom ∨ right
  where
    threshold = 20