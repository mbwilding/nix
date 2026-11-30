{
  inputs,
  lib,
  ...
}:
let
  user = "mbwilding";
  secrets = import ../_secrets.nix;
  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];

  sharedNixSettings = {
    max-jobs = 1; # "auto"
    # cores = 2;
    nix-path = [ "nixpkgs=${inputs.nixpkgs}" ];
    access-tokens = [ "github.com=${secrets.githubPersonalToken}" ];
    trusted-users = [ user ];
    substituters = [
      "https://cache.lantian.pub/lantian"
      "https://noctalia.cachix.org"
      "https://cache.nixos-cuda.org"
      "https://nix-community.cachix.org"
    ];
    trusted-public-keys = [
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  sharedOverlays = [
    inputs.nur.overlays.default
  ];

  extraPkgs = lib.genAttrs systems (system: {
    master = import inputs.nixpkgs-master {
      inherit system;
      config.allowUnfree = true;
    };
    stable = import inputs.nixpkgs-stable {
      inherit system;
      config.allowUnfree = true;
    };
  });

  subDirs =
    dir:
    lib.mapAttrsToList (name: _: dir + "/${name}") (
      lib.filterAttrs (_: type: type == "directory") (builtins.readDir dir)
    );

  allDirs = dir: lib.concatMap (d: [ d ] ++ allDirs d) (subDirs dir);

  tagMismatches = lib.concatMap (
    dir:
    let
      contents = lib.concatMapStrings builtins.readFile (
        lib.filter (f: lib.hasSuffix ".nix" (toString f)) (lib.filesystem.listFilesRecursive dir)
      );
      expected =
        lib.optionalString (lib.hasInfix "flake.modules.nixos." contents) "N"
        + lib.optionalString (lib.hasInfix "flake.modules.homeManager." contents) "n";
      match = builtins.match ".* \\[([Nn]+)]" (baseNameOf dir);
      actual = if match == null then "" else lib.head match;
    in
    lib.optional (actual != expected) "${baseNameOf dir} (expected [${expected}])"
  ) (lib.concatMap subDirs ((subDirs ../../features) ++ [ ../tools ]));

  permittedInsecurePackages = [ "rider-2026.2.4" ];

  mkHomeManagerFor = system: name: extraModules: {
    ${name} = inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs {
        inherit system;
        overlays = sharedOverlays;
      };
      modules = [
        inputs.self.modules.homeManager.base
        inputs.self.modules.homeManager.${user}
        (
          { pkgs, ... }:
          {
            nix.package = lib.mkDefault pkgs.nix;
            nix.settings = sharedNixSettings;

            nixpkgs.config.allowUnfree = true;
            nixpkgs.config.permittedInsecurePackages = permittedInsecurePackages;
            _module.args.hostKeymap = inputs.self.nixosConfigurations.${name}.config.host.keymap or "qwerty";
          }
        )
      ]
      ++ extraModules;
    };
  };
in
{
  options.flake.lib = lib.mkOption {
    type = lib.types.attrsOf lib.types.unspecified;
    default = { };
  };

  options.flake.homeConfigurations = lib.mkOption {
    type = lib.types.attrsOf lib.types.unspecified;
    default = { };
  };

  config.flake.lib = {
    inherit extraPkgs secrets;

    symlinkDir =
      base: ignore:
      lib.listToAttrs (
        map
          (file: {
            name = lib.removePrefix (toString base + "/") (toString file);
            value = {
              source = file;
            };
          })
          (
            lib.filter (
              f: !lib.any (pattern: lib.hasInfix pattern (toString f)) (if ignore == null then [ ] else ignore)
            ) (lib.filesystem.listFilesRecursive base)
          )
      );

    mkNixOS = system: name: {
      ${name} = inputs.nixpkgs.lib.nixosSystem {
        modules = [
          inputs.self.modules.nixos.${name}
          {
            nix.settings = sharedNixSettings;
            nixpkgs.hostPlatform = lib.mkDefault system;
            nixpkgs.config.permittedInsecurePackages = permittedInsecurePackages;
            nixpkgs.overlays = sharedOverlays ++ [
              inputs.nix-cachyos-kernel.overlays.default
            ];

            _module.args.pkgsMaster = extraPkgs.${system}.master;
            _module.args.pkgsStable = extraPkgs.${system}.stable;
          }
        ];
      };
    };

    mkFeatures =
      features:
      let
        nixos = inputs.self.modules.nixos;
        homeManager = inputs.self.modules.homeManager;
        unknown = lib.filter (name: !(nixos ? ${name} || homeManager ? ${name})) features;
        pick = modules: map (name: modules.${name}) (lib.filter (name: modules ? ${name}) features);
      in
      if unknown != [ ] then
        throw "Unknown features: ${lib.concatStringsSep ", " unknown}"
      else
        lib.warnIf (tagMismatches != [ ])
          "Feature directory tags don't match their modules: ${lib.concatStringsSep ", " tagMismatches}"
          {
            nixos = pick nixos;
            homeManager = pick homeManager;
          };

    mkHomeManager = mkHomeManagerFor;
  };
}
