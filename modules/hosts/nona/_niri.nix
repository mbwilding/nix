{ lib, primaryMonitor, ... }:

{
  programs.niri.settings = {
    outputs = {
      ${primaryMonitor} = {
        mode = {
          width = 2560;
          height = 1600;
          refresh = 240.0;
        };
        position = {
          x = 0;
          y = 0;
        };
        scale = 1.0;
      };
      "HDMI-A-1" = {
        mode = {
          width = 3840;
          height = 2160;
          refresh = 120.0;
        };
        position = {
          x = -640;
          y = -2160;
        };
        scale = 1.0;
      };
      "DP-7" = {
        mode = {
          width = 2560;
          height = 1440;
          refresh = 74.97;
        };
        position = {
          x = -1280;
          y = -1440;
        };
        scale = 1.0;
      };
      "DP-6" = {
        mode = {
          width = 2560;
          height = 1440;
          refresh = 74.97;
        };
        position = {
          x = 1280;
          y = -1440;
        };
        scale = 1.0;
      };
    };

    workspaces = {
      "1" = {
        open-on-output = primaryMonitor;
      };
      "2" = {
        open-on-output = primaryMonitor;
      };
      "3" = {
        open-on-output = primaryMonitor;
      };
      "4" = {
        open-on-output = primaryMonitor;
      };
      "5" = {
        open-on-output = primaryMonitor;
      };
    };

    spawn-at-startup = lib.mkAfter [
      {
        command = [
          "niri"
          "msg"
          "action"
          "focus-workspace"
          "1"
        ];
      }
    ];

    binds = lib.mkAfter {
      "Mod+Backslash".action.spawn = [
        "sh"
        "-c"
        "systemctl is-active --quiet keyd && systemctl stop keyd || systemctl start keyd"
      ];
    };
  };
}
