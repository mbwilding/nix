{ ... }:

let
  keyhoarder =
    pkgs:
    pkgs.rustPlatform.buildRustPackage rec {
      pname = "keyhoarder";
      version = "0.1.68";

      src = pkgs.fetchFromGitHub {
        owner = "mbwilding";
        repo = "KeyHoarder";
        rev = "ff2c34b254dcb97bd79e6b02b7ee5f06caf3f39c";
        hash = "sha256-dAcv9uNQy1JIl+7Kn+5+kvgfrjYHR0vpzb4xCA65d6E=";
      };
      cargoLock = {
        lockFile = "${src}/Cargo.lock";
        allowBuiltinFetchGit = true;
      };
      cargoBuildFlags = [
        "-p"
        "configurator"
        "-p"
        "xtask"
      ];
      env = {
        GITHUB_RUN_NUMBER = pkgs.lib.versions.patch version;
        CARGO_PROFILE_RELEASE_LTO = "thin";
      };
      doCheck = false;

      buildInputs = [ pkgs.aws-lc ];
      nativeBuildInputs = [
        pkgs.copyDesktopItems
        pkgs.makeWrapper
        pkgs.pkg-config
      ];

      desktopItems = [
        (pkgs.makeDesktopItem {
          name = "KeyHoarder";
          desktopName = "KeyHoarder";
          exec = "keyhoarder";
          icon = "KeyHoarder";
          startupWMClass = "KeyHoarder";
          categories = [
            "Settings"
            "HardwareSettings"
          ];
        })
      ];

      postInstall = ''
        mkdir -p $out/lib/udev/rules.d
        $out/bin/xtask udev-rules > $out/lib/udev/rules.d/70-keyhoarder.rules
        rm $out/bin/xtask

        install -Dm644 apps/configurator/assets/icon.svg $out/share/icons/hicolor/scalable/apps/KeyHoarder.svg
        mv $out/bin/KeyHoarder $out/bin/keyhoarder
        wrapProgram $out/bin/keyhoarder \
          --prefix LD_LIBRARY_PATH : ${
            pkgs.lib.makeLibraryPath (
              with pkgs;
              [
                wayland
                libxkbcommon
                libxcb
                libx11
                libxcursor
                libxi
                vulkan-loader
                libGL
              ]
            )
          }
      '';
      meta.mainProgram = "keyhoarder";
    };
in
{
  flake.modules.nixos.keyhoarder =
    { pkgs, ... }:
    {
      hardware.bluetooth.enable = true;
      services.udev.packages = [ (keyhoarder pkgs) ];
    };

  flake.modules.homeManager.keyhoarder =
    { pkgs, ... }:
    {
      home.packages = [ (keyhoarder pkgs) ];
    };
}
