.PHONY: build run run-once install uninstall clean

build:
	nix develop --command cmake -S . -B build -U Qt6*_DIR -U QT_*_DIR -U CMAKE_PREFIX_PATH
	nix develop --command cmake --build build

run: build
	nix develop --command watchexec --restart --watch . --ignore build --exts cpp,h,qml,json,txt,nix -- sh -c 'cmake -S . -B build -U Qt6*_DIR -U QT_*_DIR -U CMAKE_PREFIX_PATH && cmake --build build && build/bin/Calculator'

run-once: build
	nix develop --command build/bin/Calculator

install:
	nix profile install .

uninstall:
	nix profile remove Calculator

clean:
	rm -rf build
