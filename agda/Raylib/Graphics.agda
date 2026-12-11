module Raylib.Graphics where

open import IO.Primitive.Core using (IO)
open import Agda.Builtin.Unit using (⊤)
open import Agda.Builtin.String using (String)
open import Agda.Builtin.Bool using (Bool)
open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.Float using (Float)

{-# FOREIGN GHC
  import qualified Raylib.Util as Util
  import qualified Raylib.Types.Core as TCore
  import Raylib.Types.Core(KeyboardKey(..))
  import qualified Raylib.Core.Text as Text
  import qualified Raylib.Core.Shapes as Shapes
  import qualified Raylib.Core as Core
  import Raylib.Types.Core.Camera (Camera2D(..))
  import qualified Data.Text.IO as TIO
  import qualified Raylib.Util.Colors as Colors
  import qualified Data.Text as DText
  import Linear.V2 (V2(..))
  import GHC.Float as GFLoat
#-}

-- it would be nice to have an automatic way to coerce these types

postulate
    Color : Set
    WindowResources : Set
    PlainFloat : Set

    gray : Color
    rayWhite : Color
    green : Color

    log : String -> IO ⊤
    drawing : { B : Set } → IO B → IO B
    drawText : String → Nat → Nat → Nat → Color → IO ⊤
    withWindow : { B : Set } → Nat → Nat → String → Nat → (WindowResources → IO B) → IO B
    whileWindowOpen_ : { A : Set } → (A → IO A) → A → IO ⊤
    toggleFullscreen : IO ⊤
    clearBackground : Color → IO ⊤
    getRenderWidth : IO Nat
    getRenderHeight : IO Nat
    drawRectangle : Nat → Nat → Nat → Nat → Color → IO ⊤
    toPlainFloat : Float -> PlainFloat
    getCurrentMonitor : IO Nat
    getMonitorWidth : Nat -> IO Nat
    getMonitorHeight : Nat -> IO Nat
    setWindowSize : Nat -> Nat -> IO ⊤

{-# COMPILE GHC withWindow =
    (\a b c d e f → Util.withWindow (fromIntegral b) (fromIntegral c) (DText.unpack d) (fromIntegral e) f) #-}
{-# COMPILE GHC whileWindowOpen_ =
    (\a b c → Util.whileWindowOpen_ b c) #-}
{-# COMPILE GHC drawText =
    (\a b c d e → Text.drawText (DText.unpack a) (fromIntegral b) (fromIntegral c) (fromIntegral d) e) #-}
{-# COMPILE GHC drawRectangle =
    (\a b c d e → Shapes.drawRectangle (fromIntegral a) (fromIntegral b) (fromIntegral c) (fromIntegral d) e) #-}
{-# COMPILE GHC drawing =
    (\a b → Util.drawing b) #-}
{-# COMPILE GHC toggleFullscreen = Core.toggleFullscreen #-}
{-# COMPILE GHC clearBackground = Core.clearBackground #-}
{-# COMPILE GHC getRenderWidth =
    (fmap toInteger Core.getRenderWidth) #-}
{-# COMPILE GHC getRenderHeight =
    (fmap toInteger Core.getRenderHeight) #-}
{-# COMPILE GHC toPlainFloat = GFLoat.double2Float #-}
{-# COMPILE GHC getCurrentMonitor =
    (fmap toInteger Core.getCurrentMonitor) #-}
{-# COMPILE GHC getMonitorWidth =
    (\a -> fmap toInteger (Core.getMonitorWidth (fromIntegral a))) #-}
{-# COMPILE GHC getMonitorHeight =
    (\a -> fmap toInteger (Core.getMonitorHeight (fromIntegral a))) #-}
{-# COMPILE GHC setWindowSize =
    (\a b -> Core.setWindowSize (fromIntegral a) (fromIntegral b)) #-}
{-# COMPILE GHC log = TIO.putStrLn #-}

{-# COMPILE GHC gray = Colors.gray #-}
{-# COMPILE GHC green = Colors.green #-}
{-# COMPILE GHC rayWhite = Colors.rayWhite #-}

-- agdas float is actually haskell double
{-# COMPILE GHC PlainFloat = type Float #-}
{-# COMPILE GHC Color = type TCore.Color #-}
{-# COMPILE GHC WindowResources = type Util.WindowResources #-}

private
    data V2 (A : Set) : Set where
        v2 : A → A → V2 A

Vector2 : Set
Vector2 = V2 PlainFloat

makeVector2 : Float -> Float -> Vector2
makeVector2 x y = v2 (toPlainFloat x) (toPlainFloat y)

record Camera2d : Set where
    constructor makeCamera2d
    field
        offset : Vector2
        target : Vector2
        rotation : PlainFloat
        zoom : PlainFloat

{-# COMPILE GHC Camera2d = data Camera2D (Camera2D) #-}
{-# COMPILE GHC V2 = data V2 (V2) #-}

postulate
    beginMode2D : Camera2d → IO ⊤
    endMode2D : IO ⊤
    checkCollisionPointLine : Vector2 -> Vector2 -> Vector2 -> Nat -> Bool

{-# COMPILE GHC beginMode2D = Core.beginMode2D #-}
{-# COMPILE GHC endMode2D = Core.endMode2D #-}
{-# COMPILE GHC
    checkCollisionPointLine = (\a b c d -> Shapes.checkCollisionPointLine a b c (fromIntegral d)) #-}

data KeyboardKey : Set where
  keyNull : KeyboardKey
  keyApostrophe : KeyboardKey
  keyComma : KeyboardKey
  keyMinus : KeyboardKey
  keyPeriod : KeyboardKey
  keySlash : KeyboardKey
  keyZero : KeyboardKey
  keyOne : KeyboardKey
  keyTwo : KeyboardKey
  keyThree : KeyboardKey
  keyFour : KeyboardKey
  keyFive : KeyboardKey
  keySix : KeyboardKey
  keySeven : KeyboardKey
  keyEight : KeyboardKey
  keyNine : KeyboardKey
  keySemicolon : KeyboardKey
  keyEqual : KeyboardKey
  keyA : KeyboardKey
  keyB : KeyboardKey
  keyC : KeyboardKey
  keyD : KeyboardKey
  keyE : KeyboardKey
  keyF : KeyboardKey
  keyG : KeyboardKey
  keyH : KeyboardKey
  keyI : KeyboardKey
  keyJ : KeyboardKey
  keyK : KeyboardKey
  keyL : KeyboardKey
  keyM : KeyboardKey
  keyN : KeyboardKey
  keyO : KeyboardKey
  keyP : KeyboardKey
  keyQ : KeyboardKey
  keyR : KeyboardKey
  keyS : KeyboardKey
  keyT : KeyboardKey
  keyU : KeyboardKey
  keyV : KeyboardKey
  keyW : KeyboardKey
  keyX : KeyboardKey
  keyY : KeyboardKey
  keyZ : KeyboardKey
  keyLeftBracket : KeyboardKey
  keyBackslash : KeyboardKey
  keyRightBracket : KeyboardKey
  keyGrave : KeyboardKey
  keySpace : KeyboardKey
  keyEscape : KeyboardKey
  keyEnter : KeyboardKey
  keyTab : KeyboardKey
  keyBackspace : KeyboardKey
  keyInsert : KeyboardKey
  keyDelete : KeyboardKey
  keyRight : KeyboardKey
  keyLeft : KeyboardKey
  keyDown : KeyboardKey
  keyUp : KeyboardKey
  keyPageUp : KeyboardKey
  keyPageDown : KeyboardKey
  keyHome : KeyboardKey
  keyEnd : KeyboardKey
  keyCapsLock : KeyboardKey
  keyScrollLock : KeyboardKey
  keyNumLock : KeyboardKey
  keyPrintScreen : KeyboardKey
  keyPause : KeyboardKey
  keyF1 : KeyboardKey
  keyF2 : KeyboardKey
  keyF3 : KeyboardKey
  keyF4 : KeyboardKey
  keyF5 : KeyboardKey
  keyF6 : KeyboardKey
  keyF7 : KeyboardKey
  keyF8 : KeyboardKey
  keyF9 : KeyboardKey
  keyF10 : KeyboardKey
  keyF11 : KeyboardKey
  keyF12 : KeyboardKey
  keyLeftShift : KeyboardKey
  keyLeftControl : KeyboardKey
  keyLeftAlt : KeyboardKey
  keyLeftSuper : KeyboardKey
  keyRightShift : KeyboardKey
  keyRightControl : KeyboardKey
  keyRightAlt : KeyboardKey
  keyRightSuper : KeyboardKey
  keyKbMenu : KeyboardKey
  keyKp0 : KeyboardKey
  keyKp1 : KeyboardKey
  keyKp2 : KeyboardKey
  keyKp3 : KeyboardKey
  keyKp4 : KeyboardKey
  keyKp5 : KeyboardKey
  keyKp6 : KeyboardKey
  keyKp7 : KeyboardKey
  keyKp8 : KeyboardKey
  keyKp9 : KeyboardKey
  keyKpDecimal : KeyboardKey
  keyKpDivide : KeyboardKey
  keyKpMultiply : KeyboardKey
  keyKpSubtract : KeyboardKey
  keyKpAdd : KeyboardKey
  keyKpEnter : KeyboardKey
  keyKpEqual : KeyboardKey
  keyBack : KeyboardKey
  keyMenu : KeyboardKey
  keyVolumeUp : KeyboardKey
  keyVolumeDown : KeyboardKey

{-# COMPILE GHC KeyboardKey = data KeyboardKey (KeyNull | KeyApostrophe | KeyComma | KeyMinus | KeyPeriod | KeySlash | KeyZero | KeyOne | KeyTwo | KeyThree | KeyFour | KeyFive | KeySix | KeySeven | KeyEight | KeyNine | KeySemicolon | KeyEqual | KeyA | KeyB | KeyC | KeyD | KeyE | KeyF | KeyG | KeyH | KeyI | KeyJ | KeyK | KeyL | KeyM | KeyN | KeyO | KeyP | KeyQ | KeyR | KeyS | KeyT | KeyU | KeyV | KeyW | KeyX | KeyY | KeyZ | KeyLeftBracket | KeyBackslash | KeyRightBracket | KeyGrave | KeySpace | KeyEscape | KeyEnter | KeyTab | KeyBackspace | KeyInsert | KeyDelete | KeyRight | KeyLeft | KeyDown | KeyUp | KeyPageUp | KeyPageDown | KeyHome | KeyEnd | KeyCapsLock | KeyScrollLock | KeyNumLock | KeyPrintScreen | KeyPause | KeyF1 | KeyF2 | KeyF3 | KeyF4 | KeyF5 | KeyF6 | KeyF7 | KeyF8 | KeyF9 | KeyF10 | KeyF11 | KeyF12 | KeyLeftShift | KeyLeftControl | KeyLeftAlt | KeyLeftSuper | KeyRightShift | KeyRightControl | KeyRightAlt | KeyRightSuper | KeyKbMenu | KeyKp0 | KeyKp1 | KeyKp2 | KeyKp3 | KeyKp4 | KeyKp5 | KeyKp6 | KeyKp7 | KeyKp8 | KeyKp9 | KeyKpDecimal | KeyKpDivide | KeyKpMultiply | KeyKpSubtract | KeyKpAdd | KeyKpEnter | KeyKpEqual | KeyBack | KeyMenu | KeyVolumeUp | KeyVolumeDown)  #-}

postulate
    isKeyDown : KeyboardKey → IO Bool

{-# COMPILE GHC isKeyDown = Core.isKeyDown #-}