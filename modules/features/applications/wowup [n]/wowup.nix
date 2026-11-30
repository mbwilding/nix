{ ... }:

{
  flake.modules.homeManager.wowup =
    {
      pkgs,
      ...
    }:
    {
      home.packages = [ pkgs.wowup-cf ];
    };
}
