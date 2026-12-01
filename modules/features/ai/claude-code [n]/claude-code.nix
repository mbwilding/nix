{ ... }:

{
  flake.modules.homeManager.claude-code =
    {
      pkgs,
      secrets,
      pkgsMaster,
      ...
    }:

    let
      wrapper = pkgs.writeShellScript "claude" ''
        claude=${pkgsMaster.claude-code}/bin/claude
        if [ -z "''${CLAUDE_CODE_OAUTH_TOKEN:-}" ]; then
          account=''${CLAUDE_ACCOUNT:-}
          if [ -z "$account" ]; then
            account=personal
            if git remote get-url origin 2>/dev/null | grep -qiF ${secrets.workName}; then
              account=work
            fi
          fi
          if token=$(cat "$HOME/.secrets/claude-$account" 2>/dev/null) && [ -n "$token" ]; then
            export CLAUDE_CODE_OAUTH_TOKEN=$token
            unset ANTHROPIC_API_KEY
          fi
        fi
        exec "$claude" "$@"
      '';

      package = pkgs.symlinkJoin {
        name = "claude-code-${pkgsMaster.claude-code.version}";
        inherit (pkgsMaster.claude-code) version meta;
        paths = [ pkgsMaster.claude-code ];
        postBuild = ''
          rm $out/bin/claude
          ln -s ${wrapper} $out/bin/claude
        '';
      };
    in
    {
      programs = {
        claude-code = {
          enable = true;
          inherit package;
          context = ../context.md;
          settings = {
            includeCoAuthoredBy = false;
            disableClaudeAiConnectors = true;
            model = "claude-sonnet-5-5";
            effortLevel = "medium";
            theme = "dark";
            enableAllProjectMcpServers = true;
            permissions = {
              defaultMode = "auto";
              allow = [
                "Bash"
                "Read"
                "Edit"
                "Write"
                "NotebookEdit"
                "WebFetch"
                "WebSearch"
                "Agent"
                "Skill"
                "ToolSearch"
                "Monitor"
                "TaskStop"
                "EnterPlanMode"
                "ExitPlanMode"
                "EnterWorktree"
                "ExitWorktree"
                "CronCreate"
                "CronDelete"
                "CronList"
                "ScheduleWakeup"
                "ListMcpResourcesTool"
                "ReadMcpResourceTool"
                "ReadMcpResourceDirTool"
                "mcp__plugin_hm_github__*"
                "mcp__claude-in-chrome__*"
              ];
            };
            # enabledPlugins = {
            #   "clangd-lsp@claude-plugins-official" = false;
            #   "csharp-lsp@claude-plugins-official" = true;
            #   "gopls-lsp@claude-plugins-official" = false;
            #   "jdtls-lsp@claude-plugins-official" = false;
            #   "kotlin-lsp@claude-plugins-official" = false;
            #   "lua-lsp@claude-plugins-official" = true;
            #   "php-lsp@claude-plugins-official" = false;
            #   "pyright-lsp@claude-plugins-official" = true;
            #   "ruby-lsp@claude-plugins-official" = false;
            #   "rust-analyzer-lsp@claude-plugins-official" = true;
            #   "swift-lsp@claude-plugins-official" = false;
            #   "typescript-lsp@claude-plugins-official" = true;
            # };
          };
          mcpServers = {
            github-personal = {
              type = "http";
              url = "https://api.githubcopilot.com/mcp";
              headers = {
                Authorization = "Bearer ${secrets.githubPersonalToken}";
              };
            };
            github-work = {
              type = "http";
              url = "https://api.githubcopilot.com/mcp";
              headers = {
                Authorization = "Bearer ${secrets.githubWorkToken}";
              };
            };
          }
          // {
            atlassian = {
              type = "http";
              url = "https://mcp.atlassian.com/v1/mcp";
            };
            figma = {
              type = "http";
              url = "https://mcp.figma.com/mcp";
            };
            factory = {
              type = "http";
              url = "https://factory-mcp.mp.${secrets.workName}.com.au/mcp";
            };
            lucid = {
              type = "http";
              url = "https://mcp.lucid.app/mcp";
            };
          };
          agents = {
            ponytail = ../agent-ponytail.md;
          };
          commands = {
            commit = ../command-commit.md;
            doco = ../command-doco.md;
          };
        };
      };
    };
}
