{ inputs, ... }:

{
  flake.modules.homeManager.gui = {
    imports = with inputs.self.modules.homeManager; [
      chrome
      jetbrains
      kitty
      obs
      onlyoffice
      packages-gui
      reaper
      teams
      thunar
      wine
      yabridge
    ];
  };

  flake.modules.homeManager.packages-gui =
    { pkgs, ... }:
    {
      home = {
        packages = with pkgs; [
          # Packages
          _1password-gui
          blender
          bolt-launcher
          cameractrls-gtk4
          discord
          imhex
          imv
          kdePackages.ark
          keymapp
          (callPackage ./_claude-desktop.nix { })
          pavucontrol
          postman
          prismlauncher # Minecraft
          qbittorrent
          spotify
          tigervnc
          wev
        ];
      };
    };
}
