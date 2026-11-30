{
  inputs,
  ...
}:

{
  flake.modules.nixos.home-manager = {
    imports = [
      inputs.home-manager.nixosModules.home-manager
    ];

    home-manager = {
      verbose = true;
      useUserPackages = true;
      useGlobalPkgs = true;
      backupFileExtension = "bak";
      sharedModules = [ inputs.self.modules.homeManager.base ];
    };
  };

  flake.modules.homeManager.base =
    { pkgs, ... }:
    let
      extraPkgs = inputs.self.lib.extraPkgs.${pkgs.stdenv.hostPlatform.system};
    in
    {
      _module.args = {
        inherit (inputs.self.lib) secrets;
        pkgsMaster = extraPkgs.master;
        pkgsStable = extraPkgs.stable;
      };

      home.enableNixpkgsReleaseCheck = false;
    };
}
