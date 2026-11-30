{ ... }:

{
  flake.modules.homeManager.glab =
    {
      pkgs,
      secrets,
      ...
    }:

    let
      wrapper = pkgs.writeShellScript "glab" ''
        glab=${pkgs.glab}/bin/glab
        if [ -z "''${GITLAB_TOKEN:-}" ]; then
          file=gitlab-personal
          if git remote get-url origin 2>/dev/null | grep -qiF ${secrets.workName}; then
            file=gitlab-work
          fi
          GITLAB_TOKEN=$(cat "$HOME/.secrets/$file" 2>/dev/null) && export GITLAB_TOKEN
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
      home.packages = [ package ];
    };
}
