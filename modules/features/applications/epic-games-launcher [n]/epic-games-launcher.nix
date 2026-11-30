{ inputs, ... }:

{
  flake.modules.homeManager.epic-games-launcher =
    {
      pkgs,
      ...
    }:
    {
      home.packages = [
        inputs.epic-games-launcher.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    };
}
