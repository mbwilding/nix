{ inputs, ... }:

{
  flake.modules.homeManager.steam-achievement-manager =
    {
      pkgs,
      ...
    }:
    {
      home.packages = [
        inputs.steam-achievement-manager.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
