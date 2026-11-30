{
  config,
  inputs,
  lib,
  ...
}:
let
  hostFeatures = lib.mapAttrs (_: host: inputs.self.lib.mkFeatures host.features) config.hosts;
  homeModules = name: hostFeatures.${name}.homeManager ++ [ config.hosts.${name}.home ];
in
{
  options.hosts = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        options = {
          system = lib.mkOption {
            type = lib.types.str;
            default = "x86_64-linux";
          };
          features = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
          };
          nixos = lib.mkOption {
            type = lib.types.deferredModule;
            default = { };
          };
          home = lib.mkOption {
            type = lib.types.deferredModule;
            default = { };
          };
        };
      }
    );
    default = { };
  };

  config.flake = {
    modules.nixos = lib.mapAttrs (name: host: {
      imports = [ host.nixos ] ++ hostFeatures.${name}.nixos;
      networking.hostName = name;
      home-manager.sharedModules = homeModules name;
    }) config.hosts;

    nixosConfigurations = lib.concatMapAttrs (
      name: host: inputs.self.lib.mkNixOS host.system name
    ) config.hosts;

    homeConfigurations = lib.concatMapAttrs (
      name: host: inputs.self.lib.mkHomeManager host.system name (homeModules name)
    ) config.hosts;
  };
}
