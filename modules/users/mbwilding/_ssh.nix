{ secrets, ... }:

let
  personal = {
    IdentitiesOnly = true;
    IdentityFile = [ "~/.ssh/personal" ];
    User = "mbwilding";
  };
in
{
  programs = {
    ssh = {
      enable = true;
      enableDefaultConfig = false;

      settings = {
        # Devices

        anon = personal // { };
        lenny = personal // { };
        nona = personal // { };
        truenas = personal // { };

        vps = personal // {
          HostName = secrets.vpsIp;
          User = "ubuntu";
        };

        # Git

        "github.com" = personal // {
          User = "git";
        };

        "gitlab.com" = personal // {
          User = "git";
        };

        "git.mattwilding.com" = personal // {
          User = "git";
        };

        # Custom

        "aur.archlinux.org" = {
          User = "aur";
          IdentitiesOnly = true;
          IdentityFile = [ "~/.ssh/aur" ];
        };
      };
    };
  };
}
