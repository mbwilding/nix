{ inputs, ... }:

{
  flake.modules.homeManager.glab =
    {
      config,
      pkgs,
      secrets,
      ...
    }:

    let
      paths = config.programs.onepassword-secrets.secretPaths;
      wrapper = pkgs.writeShellScript "glab" ''
        glab=${pkgs.glab}/bin/glab
        if [ -z "''${GITLAB_TOKEN:-}" ]; then
          file=${paths.gitlabPersonal}
          if git remote get-url origin 2>/dev/null | grep -qiF ${secrets.workName}; then
            file=${paths.gitlabWork}
          fi
          GITLAB_TOKEN=$(cat "$file" 2>/dev/null) && export GITLAB_TOKEN
        fi
        exec "$glab" "$@"
      '';

      package = pkgs.symlinkJoin {
        name = "glab-${pkgs.glab.version}";
        inherit (pkgs.glab) version meta;
        paths = [ pkgs.glab ];
        postBuild = ''
          rm $out/bin/glab
          ln -s ${wrapper} $out/bin/glab
        '';
      };
    in
    {
      imports = [ inputs.self.modules.homeManager.opnix ];

      home.packages = [ package ];
    };
}
