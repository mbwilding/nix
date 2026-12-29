{ ... }:

{
  flake.modules.homeManager.gh =
    {
      pkgs,
      secrets,
      ...
    }:

    let
      personalUser = "mbwilding";
      workUser = secrets.githubWorkUsername;

      wrapper = pkgs.writeShellScript "gh" ''
        gh=${pkgs.gh}/bin/gh

        use_token() {
          user=${personalUser}
          if printf '%s' "$1" | grep -qiF ${secrets.workName}; then
            user=${workUser}
          fi
          GH_TOKEN=$("$gh" auth token --user "$user" 2>/dev/null) && export GH_TOKEN
        }

        if [ -n "''${GH_TOKEN:-}" ]; then
          exec "$gh" "$@"
        fi

        if [ "''${1:-}" = auth ] && [ "''${2:-}" = git-credential ]; then
          input=$(cat)
          target=$(printf '%s\n' "$input" | sed -n 's/^path=//p')
          [ -n "$target" ] || target=$(git remote get-url origin 2>/dev/null)
          use_token "$target"
          printf '%s\n\n' "$input" | "$gh" "$@"
          exit $?
        fi

        if [ "''${1:-}" != auth ] || [ "''${2:-}" = status ]; then
          use_token "$(git remote get-url origin 2>/dev/null)"
        fi
        exec "$gh" "$@"
      '';

      package = pkgs.symlinkJoin {
        name = "gh-${pkgs.gh.version}";
        inherit (pkgs.gh) version meta;
        paths = [ pkgs.gh ];
        postBuild = ''
          rm $out/bin/gh
          ln -s ${wrapper} $out/bin/gh
        '';
      };
    in
    {
      programs = {
        git.settings.credential."https://github.com".useHttpPath = true;

        gh = {
          enable = true;
          inherit package;
          hosts = {
            "github.com" = {
              user = personalUser;
              users = {
                ${personalUser}.oauth_token = secrets.githubPersonalToken;
                ${workUser}.oauth_token = secrets.githubWorkToken;
              };
            };
          };
          settings = {
            aliases = {
              co = "pr checkout";
              pv = "pr view";
              pc = "pr create";
            };
            # version = 1;
            editor = "nvim";
            git_protocol = "ssh";
            color_labels = "enabled";
            browser = "google-chrome-stable";
            pager = "delta";
            spinner = "enabled";
            prompt = "enabled";
            prefer_editor_prompt = "disabled";
          };
        };
      };
    };
}
