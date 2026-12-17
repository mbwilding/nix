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
    "vm-curator"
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
        lib,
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
            package = pkgs.bazecor.overrideAttrs (old: {
              buildCommand =
                lib.replaceStrings
                  [
                    "--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true"
                  ]
                  [ "--ozone-platform=x11" ]
                  old.buildCommand;
            });
          };
        };

        system.stateVersion = "26.05";
      };
  };
}
