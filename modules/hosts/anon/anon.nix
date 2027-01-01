let
  primaryMonitor = "HDMI-A-1";
  features = [
    "appimage"
    "audio"
    "chatgpt"
    "claude-code"
    "development"
    "flatpak"
    "gaming"
    "gpu-nvidia"
    "gpu-unlock"
    "gui"
    "keyhoarder"
    # "llama-cpp"
    "mounts"
    "mpv"
    "obs"
    "podman"
    "printing"
    "qemu"
    "ryzen"
    "solaar"
    "streamcontroller"
    "swap"
    "system-default"
    "ucodenix"
    "user-mbwilding"
    "vscode"
    "waydroid"
    "waydroid-nvidia"
    "wifi"
    "wine"
    "wireshark"

    "mango"
    # "hyprland"
    # "niri"
  ];

  homeModules = [
    {
      _module.args.primaryMonitor = primaryMonitor;
      _module.args.gamescopeDisplay = {
        hdr = true;
        vrr = true;
        width = 3840;
        height = 2160;
        refresh = 144;
      };
    }

    # ./_hyprland.nix
    ./_mango.nix
    # ./_niri.nix

    (
      {
        pkgs,
        lib,
        secrets,
        ...
      }:
      {
        home.packages =
          with pkgs;
          [
            davinci-resolve-studio
          ]
          ++ map (name: lib.attrByPath (lib.splitString "." name) null pkgs) secrets.packages;
      }
    )
  ];
in
{
  hosts.anon = {
    inherit features;
    home.imports = homeModules;

    nixos =
      {
        pkgs,
        ...
      }:
      let
        kernel = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto-zen4;
        # kernel = pkgs.linuxPackages_latest;
      in
      {
        imports = [
          ./_audio.nix
          ./_hardware-configuration.nix
          ./_sunshine.nix
        ];

        boot.kernelPackages = kernel;
        host = {
          inherit primaryMonitor;
          # keymap = "dvorak";
        };

        systemd.services.wifi-disable-default = {
          description = "Disable WiFi radio by default on boot";
          after = [ "NetworkManager.service" ];
          wantedBy = [ "multi-user.target" ];
          serviceConfig = {
            Type = "oneshot";
            ExecStart = "${pkgs.networkmanager}/bin/nmcli radio wifi off";
          };
        };

        hardware = {
          xone.enable = true;
          xpad-noone.enable = false;
          nvidia-container-toolkit.enable = true;
        };

        services = {
          hardware = {
            openrgb.enable = true;
          };
        };

        programs = {
          bazecor = {
            enable = true;
            package = pkgs.bazecor.overrideAttrs (_: rec {
              version = "1.14.0";
              src = pkgs.fetchurl {
                url = "https://github.com/Dygmalab/Bazecor/releases/download/v${version}/Bazecor-${version}-x64.AppImage";
                hash = "sha256-h/exwZFl/v2sxRlF/gmvQAKol+EioUgwsnKWH9kP7Dc=";
              };
            });
          };
        };

        # NOTE: Fixes Windows getting it's time adjusted
        time.hardwareClockInLocalTime = true;

        system.stateVersion = "26.05";
      };
  };
}
