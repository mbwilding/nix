{ secrets, lib, ... }:

let
  work = secrets.workName;
in
{
  programs = {
    git = {
      settings = {
        user = {
          name = "Matthew Wilding";
          email = "mbwilding@gmail.com";
          signingkey = "~/.ssh/personal.pub";
        };
        url = {
          "git@${work}.github.com:${work}/" = {
            insteadOf = "git@github.com:${work}/";
          };
          "git@${work}.github.com:${work}-shared-platform/" = {
            insteadOf = "git@github.com:${work}-shared-platform/";
          };
          "git@${work}.gitlab.com:${work}/" = {
            insteadOf = "git@gitlab.com:${work}/";
          };
        };
      };
      includes = [
        {
          condition = "hasconfig:remote.*.url:https://github.com/${work}/**";
          path = "~/.config/git/config-work-long";
        }
        {
          condition = "hasconfig:remote.*.url:https://github.com/${work}-shared-platform/**";
          path = "~/.config/git/config-work-long";
        }
        {
          condition = "hasconfig:remote.*.url:ssh://git@github.com/${work}/**";
          path = "~/.config/git/config-work-long";
        }
        {
          condition = "hasconfig:remote.*.url:ssh://git@github.com/${work}-shared-platform/**";
          path = "~/.config/git/config-work-long";
        }
        {
          condition = "hasconfig:remote.*.url:git@github.com:${work}/**";
          path = "~/.config/git/config-work-long";
        }
        {
          condition = "hasconfig:remote.*.url:git@github.com:${work}-shared-platform/**";
          path = "~/.config/git/config-work-long";
        }
        {
          condition = "hasconfig:remote.*.url:git@${work}.github.com:*/**";
          path = "~/.config/git/config-work-long";
        }
        {
          condition = "hasconfig:remote.*.url:git@ssh.dev.azure.com:v*/${lib.toUpper work}/**";
          path = "~/.config/git/config-work-long";
        }
        {
          condition = "hasconfig:remote.*.url:git@gitlab.com:${work}/**";
          path = "~/.config/git/config-work-short";
        }
        {
          condition = "hasconfig:remote.*.url:git@${work}.gitlab.com:*/**";
          path = "~/.config/git/config-work-short";
        }
      ];
    };
  };

  home.file = {
    ".config/git/config-work-long".text = ''
      [user]
          name = Matt Wilding
          email = ${secrets.workEmailName}
          signingkey = ~/.ssh/work.pub
    '';

    ".config/git/config-work-short".text = ''
      [user]
          name = Matt Wilding
          email = ${secrets.workEmailId}
          signingkey = ~/.ssh/work.pub
    '';

    ".config/git/allowed_signers".text = ''
      mbwilding@gmail.com ${secrets.personalPublicKey}
      ${secrets.workEmailName} ${secrets.workPublicKey}
      ${secrets.workEmailId} ${secrets.workPublicKey}
    '';
  };
}
