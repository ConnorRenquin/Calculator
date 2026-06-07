# QML Starter

A small Qt/QML starter project using CMake, Nix, and a simple `Makefile` workflow.

## Prerequisites

You need Nix installed with flakes enabled.

On NixOS, make sure flakes are enabled in your Nix configuration. On other Linux distributions, install Nix from:

https://nixos.org/download/

## Create your app from this starter

From the project root, run:

```sh
./setup.sh
```

The setup script will ask for your app name, package name, description, and homepage. It then updates the starter files, removes the existing `.git` history, deletes the stale build directory, and removes `setup.sh` so the project is ready to become your own.

At the end, you can choose to immediately run the app.

## Run the app

```sh
make run
```

This will:

1. Enter the Nix development shell.
2. Configure the CMake build in `build/`.
3. Build the app.
4. Launch the app.
5. Watch source files and restart when they change.

You should see a basic Qt window appear.

## Run once without watching

```sh
make run-once
```

## Build only

```sh
make build
```

## Clean build files

```sh
make clean
```

## Install with Nix

```sh
make install
```

## Uninstall

```sh
make uninstall
```

## Project layout

```text
.
├── CMakeLists.txt   # CMake/Qt build configuration
├── Main.qml         # Main QML window
├── main.cpp         # Qt application entry point
├── flake.nix        # Nix development shell and package definition
├── Makefile         # Convenience commands
└── setup.sh         # One-time project customization script
```
