{ ... }:

{
  flake.modules.homeManager.desktop-theme =
    { pkgs, ... }:
    let
      colloid-gtk = pkgs.colloid-gtk-theme.override {
        colorVariants = [ "dark" ];
        tweaks = [ "black" ];
      };
    in
    {
      home = {
        pointerCursor = {
          enable = true;
          name = "Colloid-dark-cursors";
          package = pkgs.colloid-cursors;
          gtk.enable = true;
          x11.enable = true;
        };
      };

      gtk = {
        enable = true;
        gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
        gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
        theme = {
          name = "Colloid-Dark";
          package = colloid-gtk;
        };
        gtk4.theme = {
          name = "Colloid-Dark";
          package = colloid-gtk;
        };
        iconTheme = {
          name = "Colloid-Dark";
          package = pkgs.colloid-icon-theme;
        };
      };

      qt = {
        enable = true;
        style = {
          name = "adwaita-dark";
          package = pkgs.adwaita-qt;
        };
        platformTheme.name = "gtk3";
      };

      dconf.settings."org/gnome/desktop/interface" = {
        color-scheme = "prefer-dark";
        icon-theme = "Colloid-Dark";
      };
    };
}
