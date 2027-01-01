{ secrets, ... }:

let
  personal = {
    IdentitiesOnly = true;
    IdentityFile = [ "~/.ssh/personal" ];
    User = "mbwilding";
  };
  work = {
    IdentitiesOnly = true;
    IdentityFile = [ "~/.ssh/work" ];
    User = "git";
  };
in
{
  home.file = {
    ".ssh/personal.pub".text = secrets.personalPublicKey + "\n";
    ".ssh/work.pub".text = secrets.workPublicKey + "\n";
    ".ssh/aur.pub".text = secrets.aurPublicKey + "\n";
  };

  programs = {
    ssh = {
      enable = true;
      enableDefaultConfig = false;

      settings = {
        # Devices

        anon = personal // { };
        nona = personal // { };
        truenas = personal // { };

        surface = personal // {
          TCPKeepAlive = "yes";
          ServerAliveCountMax = 10;
          ServerAliveInterval = 20;
        };

        proxmox = personal // {
          User = "root";
        };

        dockge = personal // {
          User = "root";
        };

        # vps = personal // {
        #   HostName = secrets.vpsIp;
        #   User = "ubuntu";
        # };

        # Git

        "github.com" = personal // {
          User = "git";
        };

        "${secrets.workName}.github.com" = work // {
          HostName = "github.com";
        };

        "gitlab.com" = personal // {
          User = "git";
        };

        "${secrets.workName}.gitlab.com" = work // {
          HostName = "gitlab.com";
        };

        "git.mattwilding.com" = personal // {
          User = "git";
        };

        "ssh.dev.azure.com" = work // {
          PubkeyAcceptedKeyTypes = "+ssh-rsa";
          PasswordAuthentication = "no";
          ChallengeResponseAuthentication = "no";
          WarnWeakCrypto = "no";
        };

        # Custom

        "aur.archlinux.org" = {
          User = "aur";
          IdentitiesOnly = true;
          IdentityFile = [ "~/.ssh/aur" ];
        };

        # Runners
        mac = personal // { };
        win = personal // { };
        lin = personal // { };
      };
    };
  };
}
