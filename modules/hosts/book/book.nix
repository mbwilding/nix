{ inputs, ... }:

let
  primaryMonitor = "eDP-1";

  features = [
    "appimage"
    "audio"
    "chatgpt"
    "claude-code"
    "development"
    "flatpak"
    "gui"
    "hyprland"
    "mounts"
    "mpv"
    "podman"
    "printing"
    "swap"
    "system-default"
    "user-mbwilding"
    "vm-curator"
    "waydroid"
    "wifi"
    "wine"
    "wireshark"
  ];

  homeModules = [
    {
      _module.args.primaryMonitor = primaryMonitor;
    }

    ./_hyprland.nix

    (
      { pkgs, ... }:
      {
        home.packages = with pkgs; [ ];
      }
    )
  ];
in
{
  hosts.book = {
    inherit features;
    home.imports = homeModules;

    nixos = {
      imports = [
        ./_hardware-configuration.nix
        ./_audio.nix
        inputs.nixos-hardware.nixosModules.microsoft-surface-pro-intel
      ];

      hardware.microsoft-surface.kernelVersion = "stable";
      host = {
        # keymap = "dvorak";
        inherit primaryMonitor;
      };

      services = {
        upower.enable = true;
      };

      system.stateVersion = "26.05";
    };
  };
}
