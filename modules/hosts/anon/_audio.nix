{ pkgs, ... }:

{
  # Re-apply interface state after waking from sleep
  hardware.alsa.enablePersistence = true;
  powerManagement = {
    powerDownCommands = ''
      ${pkgs.alsa-utils}/bin/alsactl store
    '';
    resumeCommands = ''
      ${pkgs.alsa-utils}/bin/alsactl restore
    '';
  };

  environment.systemPackages = [ pkgs.pipewire.jack ];

  services = {
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

      extraConfig = {
        pipewire."92-low-latency" = {
          context.properties.default.clock = {
            rate = 44100;
            quantum = 128;
            min-quantum = 128;
            max-quantum = 128;
          };
        };
        pipewire-pulse."92-low-latency" = {
          context.modules = [
            {
              name = "libpipewire-module-protocol-pulse";
              args.pulse = {
                default.req = "128/44100";
                min.req = "128/44100";
                max.req = "128/44100";
                min.quantum = "128/44100";
                max.quantum = "128/44100";
              };
            }
          ];
          stream.properties = {
            node.latency = "128/44100";
            resample.quality = 1;
          };
          session.properties = {
            "default.sink" = "alsa_output.usb-RME_Babyface_Pro__71972575__77EB3EDA0B95BC8-00.iec958-stereo";
            "default.volume" = "1.0";
          };
        };
      };

      wireplumber.extraConfig."99-rename-devices" = {
        "monitor.alsa.rules" = [
          {
            matches = [ { "device.name" = "alsa_card.pci-0000_01_00.1"; } ];
            actions.update-props = {
              "device.description" = "HDMI";
              "device.nick" = "Nvidia HDMI";
              "device.disabled" = true;
            };
          }
          {
            matches = [ { "device.name" = "alsa_card.pci-0000_17_00.1"; } ];
            actions.update-props = {
              "device.description" = "In-Built HDMI";
              "device.nick" = "Radeon HDMI";
              "node.disabled" = true;
            };
          }
          {
            matches = [ { "device.name" = "alsa_card.usb-RME_Babyface_Pro__71972575__77EB3EDA0B95BC8-00"; } ];
            actions.update-props = {
              "device.description" = "Babyface";
              "device.nick" = "Babyface";
              "device.profile" = "output:iec958-stereo+input:iec958-stereo"; # Can't use pro-audio as it breaks game audio under Proton/Wine
            };
          }
          {
            matches = [ { "node.name" = "alsa_output.pci-0000_01_00.1.hdmi-stereo"; } ];
            actions.update-props = {
              "node.description" = "Nvidia HDMI";
              "node.nick" = "LG TV";
              "node.disabled" = true;
            };
          }
          {
            matches = [
              { "node.name" = "alsa_output.usb-RME_Babyface_Pro__71972575__77EB3EDA0B95BC8-00.iec958-stereo"; }
            ];
            actions.update-props = {
              "node.description" = "Babyface";
              "node.nick" = "Babyface Out";
            };
          }
          {
            matches = [
              { "node.name" = "alsa_input.usb-RME_Babyface_Pro__71972575__77EB3EDA0B95BC8-00.iec958-stereo"; }
            ];
            actions.update-props = {
              "node.description" = "Babyface";
              "node.nick" = "Babyface In";
            };
          }
        ];
      };
    };

    udev.extraRules = ''
      KERNEL=="rtc0", GROUP="audio"
      KERNEL=="hpet", GROUP="audio"
    '';
  };
}
