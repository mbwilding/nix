{ ... }:

{
  flake.modules.homeManager.clonehero =
    {
      pkgs,
      ...
    }:
    {
      home.packages = [ pkgs.clonehero ];
    };
}
