{ ... }:

{
  services.pipewire.wireplumber.extraConfig."99-rename-devices" = {
    "monitor.alsa.rules" = [
      {
        matches = [ { "device.name" = "alsa_card.pci-0000_64_00.1"; } ];
        actions.update-props = {
          "device.description" = "NVIDIA HDMI";
          "device.nick" = "NVIDIA HDMI";
        };
      }
      {
        matches = [ { "device.name" = "alsa_card.pci-0000_65_00.1"; } ];
        actions.update-props = {
          "device.description" = "AMD HDMI/DP";
          "device.nick" = "AMD HDMI/DP";
        };
      }
      {
        matches = [ { "node.name" = "alsa_output.pci-0000_65_00.6.HiFi__Speaker__sink"; } ];
        actions.update-props = {
          "node.description" = "Laptop";
          "node.nick" = "Internal Speakers";
        };
      }
      {
        matches = [ { "node.name" = "alsa_input.pci-0000_65_00.6.HiFi__Mic2__source"; } ];
        actions.update-props = {
          "node.description" = "External Microphone";
          "node.nick" = "External Microphone";
        };
      }
      {
        matches = [ { "node.name" = "alsa_input.pci-0000_65_00.6.HiFi__Mic1__source"; } ];
        actions.update-props = {
          "node.description" = "Laptop";
          "node.nick" = "Internal Microphone";
        };
      }
    ];
  };
}
