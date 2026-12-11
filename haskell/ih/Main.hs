module Main (main) where

--haskell code just interprets whatever commands agda doing whatever io is required
-- this saves the hassle of pretending agda is a general purpose language, while still using its full feature set (unlike agda2hs)
main :: IO ()
main = putStrLn "oi"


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
