let
  primaryMonitor = "eDP-1";

  features = [
    "appimage"
    "audio"
    "claude-code"
    "development"
    "flatpak"
    "gaming"
    "gpu-amd"
    "gui"
    "keyd-dvorak"
    "mounts"
    "mpv"
    "obs"
    "podman"
    "printing"
    "proxy"
    "qemu"
    "ryzen"
    "swap"
    "system-default"
    "ucodenix"
    "user-mbwilding"
    "vm-curator"
    "vscode"
    "waydroid"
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
        kernel = pkgs.cachyosKernels.linuxPackages-cachyos-bore-lto-zen4;
        # kernel = pkgs.linuxPackages_latest;
      in
      {
        imports = [
          ./_hardware-configuration.nix
          ./_audio.nix
        ];

        boot.kernelPackages = kernel;
        boot.extraModprobeConfig = ''
          options rtw89_pci disable_aspm_l1=Y disable_aspm_l1ss=Y disable_clkreq=Y
          options rtw89_core disable_ps_mode=Y
        '';
        host = {
          keymap = "dvorak";
          primaryMonitor = primaryMonitor;
        };

        hardware = {
          xone.enable = true;
          xpad-noone.enable = false;
        };

        services = {
          upower.enable = true;
        };

        system.stateVersion = "25.11";
      };
  };
}
