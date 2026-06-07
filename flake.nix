{
  description = "Calculator";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
      };
      inherit (pkgs) lib;

      desktopItem = pkgs.makeDesktopItem {
        name = "calculator";
        desktopName = "Calculator";
        genericName = "Qt/QML Application";
        icon = "accessories-calculator-083d99";
        comment = "A simple qml calculator.";
        exec = "Calculator";
        terminal = false;
        categories = [ "Utility" ];
      };

      Calculator = pkgs.stdenv.mkDerivation {
        pname = "calculator";
        version = "0.1.0";

        src = lib.cleanSource ./.;

        nativeBuildInputs = with pkgs; [
          cmake
          ninja
          pkg-config
          qt6.wrapQtAppsHook
        ];

        buildInputs = with pkgs; [
          qt6.qtbase
          qt6.qtdeclarative
          qt6.qttools
          qt6.qtwayland
          kdePackages.qqc2-desktop-style
          kdePackages.qtstyleplugin-kvantum
          kdePackages.kirigami
          kdePackages.sonnet
        ];

        cmakeFlags = [
          "-DCMAKE_BUILD_TYPE=Release"
        ];

        postInstall = ''
          install -Dm644 ${desktopItem}/share/applications/calculator.desktop \
            $out/share/applications/calculator.desktop
        '';

        meta = {
          description = "A simple qml calculator.";
          homepage = "https://github.com/your-name/calculator";
          license = lib.licenses.mit;
          platforms = lib.platforms.linux;
          mainProgram = "Calculator";
        };
      };
    in
    {
      packages.${system} = {
        default = Calculator;
        "calculator" = Calculator;
      };

      apps.${system} = {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/Calculator";
        };
        "calculator" = self.apps.${system}.default;
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          cmake
          ninja
          gcc
          gdb
          pkg-config

          qtcreator
          watchexec

          qt6.qtbase
          qt6.qtdeclarative
          qt6.qttools
          qt6.qtwayland
          qt6.wrapQtAppsHook
          kdePackages.qqc2-desktop-style
          kdePackages.qtstyleplugin-kvantum
          kdePackages.kirigami
          kdePackages.sonnet
        ];

        shellHook = ''
          export QML2_IMPORT_PATH="${pkgs.kdePackages.qqc2-desktop-style}/lib/qt-6/qml:${pkgs.kdePackages.kirigami.passthru.unwrapped}/lib/qt-6/qml:${pkgs.kdePackages.sonnet}/lib/qt-6/qml:$QML2_IMPORT_PATH"
          export QML_IMPORT_PATH="$QML2_IMPORT_PATH"

          echo "Qt development shell loaded"
          echo "Run: make run"
        '';
      };
    };
}
