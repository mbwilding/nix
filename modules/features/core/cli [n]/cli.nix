{ inputs, ... }:

{
  flake.modules.homeManager.cli = {
    imports = with inputs.self.modules.homeManager; [
      atuin
      btop
      dapr
      development
      direnv
      dotnet
      fastfetch
      files
      fzf
      gh
      glab
      git
      lazygit
      lazysql
      neovim
      opencode
      packages-cli
      shells
      unifi
      yazi
      zellij
      zoxide
    ];
  };

  flake.modules.homeManager.packages-cli =
    {
      pkgs,
      pkgsStable,
      # pkgsMaster,
      ...
    }:
    {
      home = {
        packages =
          let
            system = pkgs.stdenv.hostPlatform.system;
            dtctl = inputs.dtctl.packages.${system}.default.overrideAttrs (_: {
              vendorHash = "sha256-C59SaI/+TYcy6dh6XeTL2rLLI6PN23mS3MXuuoov1VA=";
            });
            open-ecc = inputs.open-ecc.packages.${system}.default;
          in
          with pkgs;
          [
            # Custom
            dtctl
            open-ecc

            # Packages
            _1password-cli
            archivemount
            asciiquarium
            pkgsStable.azure-cli
            bat
            brightnessctl
            cifs-utils
            cmatrix
            curl
            dapr-cli
            dig
            dmidecode
            exiftool
            eza
            fd
            ffmpeg-headless
            file
            fuse3
            gnugrep
            gnupg
            home-manager
            hostname
            i2c-tools
            imagemagick
            jq
            killall
            kubectl
            kubernetes-helm
            lld
            lm_sensors
            lshw
            lsof
            ncdu
            nix-diff
            nmap
            openssh
            p7zip
            postgresql
            powershell
            powertop
            psmisc
            pulumi-bin
            ripgrep
            sl
            sqlite
            sshfs
            ssm-session-manager-plugin
            tlrc
            trash-cli
            unzip
            vim
            wget
            xdg-user-dirs
            zip
          ];
      };
    };
}
