.PHONY: build run

build:
	agda --ghc --ghc-dont-call-ghc --compile-dir=build/haskell src/Main.agda
	stack build

run: build
	stack exec ih

