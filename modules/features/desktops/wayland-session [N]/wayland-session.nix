{ inputs, ... }:

{
  flake.modules.nixos.wayland-session =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      sessions = pkgs.symlinkJoin {
        name = "wayland-sessions";
        paths = config.host.waylandSession.sessionPackages;
      };
      greeterCommand = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --sessions ${sessions}/share/wayland-sessions";
    in
    {
      imports = [
        inputs.self.modules.nixos.gui
        inputs.self.modules.nixos.keymap
      ];

      options.host = {
        primaryMonitor = lib.mkOption {
          type = lib.types.str;
          default = "";
          description = "Primary monitor output name for this host (e.g. HDMI-A-1, eDP-1).";
        };

        waylandSession.sessionPackages = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
          description = "Compositor packages whose share/wayland-sessions tuigreet will list.";
        };

      };

      config = {
        host.gui.enable = true;

        environment.sessionVariables.WAYLANDDRV_PRIMARY_MONITOR = config.host.primaryMonitor;

        services = {
          greetd = {
            enable = true;
            settings.default_session = {
              command = greeterCommand;
              user = "greeter";
            };
          };

          udisks2.enable = true;
          xserver.enable = false;
          pulseaudio.enable = false;

          pipewire = {
            enable = true;
            alsa.enable = true;
            alsa.support32Bit = true;
            pulse.enable = true;
          };
        };

        security = {
          rtkit.enable = true;
          polkit.enable = true;
        };

        systemd.services.greetd.serviceConfig = {
          Type = "idle";
          StandardInput = "tty";
          StandardOutput = "tty";
          StandardError = "journal";
          TTYReset = true;
          TTYVHangup = true;
          TTYVTDisallocate = true;
        };
      };
    };
}
