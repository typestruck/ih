.PHONY: build run

build:
	agda --ghc --ghc-dont-call-ghc --compile-dir=haskell/generated agda/Ih.agda
	stack build

run: build
	stack exec ih-exe

