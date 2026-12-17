{ inputs, ... }:

{
  flake.modules.homeManager.chatgpt =
    { pkgs, ... }:
    {
      imports = [ inputs.self.modules.homeManager.codex ];
      home.packages = [ pkgs.chatgpt ];
    };
}
