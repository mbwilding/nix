{ inputs, ... }:

{
  flake.modules.homeManager.codex =
    {
      secrets,
      ...
    }:
    {
      imports = [ inputs.self.modules.homeManager.opnix ];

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
              bearer_token_env_var = "GH_MCP_PERSONAL_TOKEN";
            };
            github-work = {
              url = "https://api.githubcopilot.com/mcp";
              bearer_token_env_var = "GH_MCP_WORK_TOKEN";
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
