{ ... }:

{
  flake.modules.homeManager.lazysql =
    { ... }:
    {
      programs = {
        lazysql = {
          enable = true;
        };
      };
    };
}
