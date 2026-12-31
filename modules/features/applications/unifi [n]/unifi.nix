{ inputs, ... }:

{
  flake.modules.homeManager.unifi =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      unifi = inputs.unifi-cli.packages.${pkgs.stdenv.hostPlatform.system}.default;
      completion =
        shell: dir: file:
        pkgs.runCommand "unifi-${shell}-completion" { } ''
          mkdir -p $out/${dir}
          ${unifi}/bin/unifi completions ${shell} > $out/${dir}/${file}
        '';
    in
    {
      imports = [ inputs.self.modules.homeManager.opnix ];

      programs.onepassword-secrets.templates.unifi = {
        path = ".config/unifi/config.toml";
        content = ''
          host = "https://unifi"
          api_key = "${config.programs.onepassword-secrets.placeholder.unifi}"
          accept_invalid_certs = true
        '';
      };

      home = {
        packages = [
          unifi
        ]
        ++ lib.optional config.programs.fish.enable (
          completion "fish" "share/fish/vendor_completions.d" "unifi.fish"
        )
        ++ lib.optional config.programs.zsh.enable (completion "zsh" "share/zsh/site-functions" "_unifi");
      };
    };
}
