{ inputs, ... }:

let
  arch = "x86_64-linux";
  hostName = "lenny";

  features = [
    "audio"
    "gpu-amd"
    "system-default"
    "user-jwilding"
  ];

  featureModules = inputs.self.lib.mkFeatures features;
in
{
  flake.modules.nixos.${hostName} =
    { ... }:
    {
      imports = featureModules.nixos ++ [ ./_hardware-configuration.nix ];

      home-manager.sharedModules = featureModules.homeManager;

      services = {
        desktopManager.plasma6.enable = true;
        displayManager = {
          plasma-login-manager.enable = true;
          defaultSession = "plasma";
        };
      };

      networking.hostName = hostName;

      system.stateVersion = "25.11";
    };

  flake.nixosConfigurations = inputs.self.lib.mkNixOS arch hostName;
}
