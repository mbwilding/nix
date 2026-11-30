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
    { secrets, ... }:
    let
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

        fish.interactiveShellInit = ''
          function __repo_tokens --on-variable PWD
            if string match -qi -- "*${secrets.workName}*" (command git remote get-url origin 2>/dev/null)
              set -gx GITHUB_TOKEN ${secrets.githubWorkToken}
              set -gx GITLAB_TOKEN ${secrets.gitlabWorkToken}
            else
              set -gx GITHUB_TOKEN ${secrets.githubPersonalToken}
              set -gx GITLAB_TOKEN ${secrets.gitlabPersonalToken}
            end
          end
          __repo_tokens
        '';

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
          ANTHROPIC_API_KEY = secrets.anthropicKey;
          ATLASSIAN_API_TOKEN = secrets.atlassianKey;
          CARGO_REGISTRY_TOKEN = secrets.cargoToken;
          DEEPSEEK_API_KEY = secrets.deepSeekKey;
          ELEVENLABS_API_KEY = secrets.elevenLabsKey;
          GITHUB_TOKEN = secrets.githubPersonalToken;
          GITLAB_TOKEN = secrets.gitlabPersonalToken;
          OPENAI_API_KEY = secrets.openAiKey;
          PULUMI_CONFIG_PASSPHRASE = "";
          STEAM_API_KEY = secrets.steamToken;
          WEATHER_API_TOKEN = secrets.weatherKey;
        };

        stateVersion = "25.11";
      };
    };
}
