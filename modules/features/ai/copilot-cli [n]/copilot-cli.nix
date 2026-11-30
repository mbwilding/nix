{ ... }:

{
  flake.modules.homeManager.copilot-cli =
    {
      secrets,
      ...
    }:
    {
      programs = {
        github-copilot-cli = {
          enable = true;
          context = ../context.md;
          settings = {
            autoUpdate = false;
            includeCoAuthoredBy = false;
            renderMarkdown = true;
            mouse = true;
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
          };
          agents = {
            ponytail = ../agent-ponytail.md;
          };
          skills = {
            commit = ../command-commit.md;
            doco = ../command-doco.md;
          };
        };
      };
    };
}
