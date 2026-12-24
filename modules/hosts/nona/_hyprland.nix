{ lib, primaryMonitor, ... }:

{
  wayland.windowManager.hyprland = {
    settings = {
      monitor = lib.mkAfter [
        # Internal
        {
          output = primaryMonitor;
          mode = "2560x1600@240";
          position = "0x0";
          scale = 1.0;
          transform = 0;
          bitdepth = 10;
          supports_wide_color = 1;
          supports_hdr = 1;
        }
        # Home
        {
          # output = "HDMI-A-1";
          output = "desc:GIGA-BYTE TECHNOLOGY CO. LTD. AORUS FO48U SN20430B0000";
          mode = "3840x2160@120.00";
          position = "-640x-2160";
          scale = 1.0;
          transform = 0;
          vrr = 3;
          bitdepth = 10;
          supports_wide_color = 1;
          supports_hdr = 1;
          # cm = "wide";
        }
        # Work
        {
          output = "DP-7";
          mode = "2560x1440@74.97";
          position = "-1280x-1440";
          scale = 1.0;
          transform = 0;
        }
        {
          output = "DP-6";
          mode = "2560x1440@74.97";
          position = "1280x-1440";
          scale = 1.0;
          transform = 0;
        }
      ];

      workspace_rule = lib.mkAfter [
        {
          workspace = 1;
          monitor = primaryMonitor;
          persistent = true;
          default = true;
        }
        {
          workspace = 2;
          monitor = primaryMonitor;
          persistent = true;
        }
        {
          workspace = 3;
          monitor = primaryMonitor;
          persistent = true;
        }
        {
          workspace = 4;
          monitor = primaryMonitor;
          persistent = true;
        }
        {
          workspace = 5;
          monitor = primaryMonitor;
          persistent = true;
        }
      ];
    };

    extraConfig = lib.mkAfter ''
      hl.on("hyprland.start", function()
        hl.exec_cmd("hyprctl dispatch 'hl.dsp.focus({ workspace = \"1\" })'")
      end)

      hl.bind(mod .. " + backslash", function()
        hl.exec_cmd("systemctl is-active --quiet keyd && systemctl stop keyd || systemctl start keyd")
      end)
    '';
  };

  programs.noctalia.settings.idle = {
    behavior_order = [
      "lock"
      "screen-off"
      "suspend"
    ];
    behavior.suspend = {
      action = "suspend";
      timeout = 1800;
      lock_before_suspend = false;
    };
  };
}
