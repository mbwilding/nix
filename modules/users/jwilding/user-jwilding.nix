{ inputs, ... }:

let
  user = "jwilding";
  userId = 1002;
in
{
  flake.modules.nixos."user-${user}" =
    {
      config,
      pkgs,
      ...
    }:
    {
      custom.managedUsers = [ user ];

      users = {
        users.${user} = {
          description = user;
          extraGroups = [
            user
            "audio"
            "networkmanager"
            "pipewire"
            "render"
            "video"
            "wheel"
          ];
          isNormalUser = true;
          shell = pkgs.fish;
          uid = userId;
          group = user;
        };
        groups.${user} = {
          gid = userId;
        };
      };

      home-manager.users.${user} = {
        imports = [ inputs.self.modules.homeManager.${user} ];
        _module.args.secrets = config._module.args.secrets;
        _module.args.work = false;
        _module.args.pkgsMaster = import inputs.nixpkgs-master {
          system = config.nixpkgs.hostPlatform.system;
          config.allowUnfree = true;
        };
        _module.args.pkgsStable = import inputs.nixpkgs-stable {
          system = config.nixpkgs.hostPlatform.system;
          config.allowUnfree = true;
        };
      };
    };

  flake.modules.homeManager.${user} =
    { ... }:
    {
      imports = [
        inputs.self.modules.homeManager.cli
      ];

      news.display = "silent";

      home = {
        username = user;
        homeDirectory = "/home/${user}";
        stateVersion = "25.11";
      };
    };
}
