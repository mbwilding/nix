{ inputs, ... }:

let
  user = "mbwilding";
  userId = 1000;
in
{
  flake.modules.nixos."user-${user}" =
    {
      pkgs,
      secrets,
      ...
    }:
    {
      imports = [ inputs.self.modules.nixos.opnix ];

      custom.managedUsers = [ user ];

      users = {
        users.${user} = {
          openssh.authorizedKeys.keys = [ secrets.personalPublicKey ];
          description = user;
          extraGroups = [
            user
            "audio"
            "dialout"
            "networkmanager"
            "pipewire"
            "render"
            "surface-control"
            "video"
            "wheel"
          ];
          isNormalUser = true;
          shell = pkgs.fish;
          uid = userId;
          group = user;
        };
        groups = {
          ${user} = {
            gid = userId;
          };
        };
      };

      home-manager.users.${user}.imports = [ inputs.self.modules.homeManager.${user} ];
    };

  flake.modules.homeManager.${user} =
    { ... }:
    let
      mcpServers = {
        github-personal = {
          type = "http";
          url = "https://api.githubcopilot.com/mcp";
          headers = {
            Authorization = "Bearer \${GH_MCP_PERSONAL_TOKEN}";
          };
        };
        github-work = {
          type = "http";
          url = "https://api.githubcopilot.com/mcp";
          headers = {
            Authorization = "Bearer \${GH_MCP_WORK_TOKEN}";
          };
        };
        atlassian = {
          type = "http";
          url = "https://mcp.atlassian.com/v1/mcp";
        };
        lucid = {
          type = "http";
          url = "https://mcp.lucid.app/mcp";
        };
        figma = {
          type = "http";
          url = "https://mcp.figma.com/mcp";
        };
      };
    in
    {
      imports = [
        inputs.self.modules.homeManager.opnix
        inputs.self.modules.homeManager.cli
        inputs.self.modules.homeManager.copilot-cli
        inputs.self.modules.homeManager.power-platform-toolbox
        ./_aws.nix
        ./_git.nix
        ./_jfrog.nix
        ./_k9s.nix
        ./_lazysql.nix
        ./_package-managers.nix
        ./_ssh.nix
      ];

      news.display = "silent";

      programs = {
        mcp = {
          enable = true;
          servers = mcpServers;
        };

        github-copilot-cli.mcpServers = removeAttrs mcpServers [
          "github-personal"
          "github-work"
        ];
      };

      home = {
        username = user;
        homeDirectory = "/home/${user}";

        shellAliases = {
          azl = "az login --scope https://graph.microsoft.com/.default --allow-no-subscriptions";
        };

        sessionVariables = {
          PULUMI_CONFIG_PASSPHRASE = "";
        };

        stateVersion = "25.11";
      };
    };
}
