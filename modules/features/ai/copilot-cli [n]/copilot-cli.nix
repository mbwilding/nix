{ inputs, ... }:

{
  flake.modules.homeManager.copilot-cli =
    { ... }:
    {
      imports = [ inputs.self.modules.homeManager.opnix ];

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
