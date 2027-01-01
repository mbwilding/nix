let
  primaryMonitor = "eDP-1";

  features = [
    "appimage"
    "audio"
    "chatgpt"
    "claude-code"
    "codex"
    "development"
    "flatpak"
    "gaming"
    "gpu-amd"
    "gpu-nvidia"
    "gpu-nvidia-prime"
    "gpu-unlock"
    "gui"
    "keyd-dvorak"
    "keyhoarder"
    "mounts"
    "mpv"
    "obs"
    "podman"
    "printing"
    "qemu"
    "ryzen"
    "secure-boot"
    "swap"
    "system-default"
    "ucodenix"
    "user-mbwilding"
    "vscode"
    "waydroid"
    "waydroid-nvidia"
    "wifi"
    "wine"
    "wireguard-nona"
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
        width = 2560;
        height = 1600;
        refresh = 240;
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
            heroic
          ]
          ++ map (name: lib.attrByPath (lib.splitString "." name) null pkgs) secrets.packages;
      }
    )
  ];
in
{
  hosts.nona = {
    inherit features;
    home.imports = homeModules;

    nixos =
      { pkgs, ... }:
      let
        # kernel = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto-zen4;
        kernel = pkgs.linuxPackages_latest;
      in
      {
        imports = [
          ./_hardware-configuration.nix
          ./_audio.nix
        ];

        boot.kernelPackages = kernel;
        boot.consoleLogLevel = 0;

        boot.extraModprobeConfig = ''
          options mt7925e disable_aspm=Y
        '';

        host = {
          keymap = "dvorak";
          primaryMonitor = primaryMonitor;
        };

        hardware = {
          xone.enable = true;
          xpad-noone.enable = false;
          nvidia-container-toolkit.enable = true;
        };

        services = {
          upower.enable = true;
        };

        hardware.nvidia.prime = {
          amdgpuBusId = "PCI:101:0:0";
          nvidiaBusId = "PCI:100:0:0";
        };

        system.stateVersion = "26.05";
      };
  };
}
