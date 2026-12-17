{ ... }:

{
  flake.modules.homeManager.codex =
    {
      secrets,
      ...
    }:
    {
      programs.codex = {
        enable = true;
        mutableSettings = true;
        context = ../context.md;
        settings = {
          approval_policy = "never";
          sandbox_mode = "danger-full-access";
          model = "gpt-6.3-astra";
          model_reasoning_effort = "medium";
          service_tier = "default";
          marketplaces.typesafe-ai = {
            source_type = "git";
            source = "https://github.com/typesafe-ai/skills.git";
          };
          plugins."typesafe@typesafe-ai".enabled = true;
          mcp_servers = {
            factory = {
              url = "https://factory-mcp.mp.${secrets.workName}.com.au/mcp";
            };
            github-personal = {
              url = "https://api.githubcopilot.com/mcp";
              http_headers.Authorization = "Bearer ${secrets.githubPersonalToken}";
            };
            github-work = {
              url = "https://api.githubcopilot.com/mcp";
              http_headers.Authorization = "Bearer ${secrets.githubWorkToken}";
            };
          };
        };
        skills = {
          commit = ../command-commit.md;
          doco = ../command-doco.md;
        };
      };
    };
}
