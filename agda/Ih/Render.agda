module Ih.Render where

open import Agda.Builtin.Nat
open import Data.Nat
open import Agda.Builtin.String using (String)
open import Agda.Builtin.Unit using (⊤)
open import Data.Bool using (Bool; _∨_)
import Data.Nat.Show as Show
open import Data.List using (_++_; List; [])
open import Function using (_$_)
import Data.List as List

open import Ih.Data.Float using (Float; _nf; _ff; _+f_)
import Ih.Data.Float as Float
open import Ih.Character using (Character)
open import Ih.Player using (Player)
import Ih.Player as Player
open import Ih.Map using (Coordinate; Fixture; makeFixture; _,_,_; Material; rock)
import Ih.Map as Map
open import Ih.Command using (Game; _>>=_)
open import Ih.Command as Command
open import Ih.World using (World; Visible; corners; ScreenCoordinate; _,,_)
open import Ih.Data.Color using (gray; green)

open Character
open Player.Player
open Coordinate
open Fixture

chunks : Nat
chunks = 50

tile : Nat
tile = 1

toScreenCoordinate : Coordinate → ScreenCoordinate
toScreenCoordinate (x , y , _) =  x nf ,,  y nf

-- we make a rectangle around the existing rectangle
generateChunks : Visible → List Fixture
generateChunks (corners topLeft bottomLeft topRight bottomRight) = List.map (makeFixture rock) grid
  where
    step : Nat → Nat → Nat → Nat → List Coordinate
    step startx starty county n = let cxn = startx + n in List.applyUpTo (λ m → cxn , starty + m , 0) county

    makeRectangle : Nat → Nat → Nat → Nat → List Coordinate
    makeRectangle startx starty countx county = List.concat $ List.applyUpTo (step startx starty county) countx

    grid =
        makeRectangle (topLeft .x ∸ chunks) (topLeft .y) chunks (1 ⊔ (bottomLeft .y ∸ topLeft .y)) ++
        makeRectangle (topLeft .x ∸ chunks) (topLeft .y ∸ chunks) (chunks + topRight .x ∸ topLeft .x + chunks) chunks ++
        makeRectangle (topRight .x) (topRight .y) chunks (1 ⊔ (bottomRight .y ∸ topRight .y)) ++
        makeRectangle (bottomLeft .x ∸ chunks) (bottomLeft .y) (chunks + bottomRight .x ∸ bottomLeft .x + chunks) chunks

expandVisible : Visible → Visible
expandVisible (corners topLeft bottomLeft topRight bottomRight) =
    corners (topLeft .x ∸ chunks , topLeft .y ∸ chunks , 0)
            (bottomLeft .x ∸ chunks , bottomLeft .y + chunks , 0)
            (topRight .x + chunks , topRight .y ∸ chunks , 0)
            (bottomRight .x + chunks , bottomRight .y + chunks , 0)

drawFixture : Fixture → Game ⊤
drawFixture record { position = record { x = fx; y = fy } } = Command.drawRectangle fx fy tile tile gray

drawPlayer : Player → Game ⊤
drawPlayer record { character = record { position = record { x = px; y = py } } } = Command.drawRectangle px py tile tile green

toCameraTarget : Player → ScreenCoordinate
toCameraTarget record { character = record { position = record { x = px; y = py } } } = offsetted px ,,  offsetted py
  where
    offsetted : Nat → Float -- to center on the screen
    offsetted n = n nf +f 0.5 ff

shouldGenerateChunks : Player → Visible → Game Bool
shouldGenerateChunks player (corners tl bl tr br) with toScreenCoordinate (player .character .position) | toScreenCoordinate tl | toScreenCoordinate bl | toScreenCoordinate tr | toScreenCoordinate br
shouldGenerateChunks _ _  | pposition | topLeft | bottomLeft | topRight | bottomRight = do
    top <- Command.approachingLine? pposition topLeft topRight threshold
    left <- Command.approachingLine? pposition topLeft bottomLeft threshold
    bottom <- Command.approachingLine? pposition bottomLeft bottomRight threshold
    right <- Command.approachingLine? pposition bottomRight topRight threshold
    pure $ top ∨ left ∨ bottom ∨ right
  where
    threshold = 20