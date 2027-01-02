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
          file-roller
          keymapp
          nur.repos.souheab.claude-desktop
          pavucontrol
          (plex-desktop.override {
            extraEnv = {
              QT_QPA_PLATFORM = "xcb";
              LD_LIBRARY_PATH = "/run/opengl-driver/lib";
            };
          })
          postman
          prismlauncher # Minecraft
          qbittorrent
          spotify
          tigervnc
          unrar
          wev
        ];
      };
    };
}
