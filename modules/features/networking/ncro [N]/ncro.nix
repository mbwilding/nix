{ inputs, ... }:
{
  flake.modules.nixos.ncro =
    { lib, ... }:
    let
      port = 8081;
    in
    {
      imports = [ inputs.ncro.nixosModules.ncro ];

      services.ncro = {
        enable = true;
        inherit port;
        settings = {
          upstreams = [
            {
              priority = 10;
              url = "https://cache.nixos.org";
              public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
            }
            {
              priority = 20;
              url = "https://cache.lantian.pub/lantian";
              public_key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
            }
            {
              priority = 20;
              url = "https://noctalia.cachix.org";
              public_key = "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=";
            }
            {
              priority = 20;
              url = "https://cache.nixos-cuda.org";
              public_key = "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=";
            }
            {
              priority = 20;
              url = "https://nix-community.cachix.org";
              public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
            }
            {
              url = "https://niri.cachix.org";
              priority = 20;
              public_key = "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964=";
            }
            {
              url = "https://hyprland.cachix.org";
              priority = 20;
              public_key = "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=";
            }
            {
              url = "https://ghostty.cachix.org";
              priority = 20;
              public_key = "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns=";
            }
          ];
          fallback_cache.enabled = true;
        };
      };

      nix.settings.substituters = lib.mkForce [ "http://localhost:${toString port}" ];
    };
}
