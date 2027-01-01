{ inputs, ... }:

let
  user = "mbwilding";
  ref = item: field: "op://Vault/${item}/${field}";
in
{
  flake.modules.nixos.opnix =
    { config, ... }:
    let
      op = config.services.onepassword-secrets;
    in
    {
      imports = [ inputs.opnix.nixosModules.default ];

      services.onepassword-secrets = {
        enable = true;
        users = [ user ];

        secrets = {
          githubPersonal.reference = ref "GitHub Personal" "credential";
          wifiHomePassword.reference = ref "Wifi Home" "wireless network password";
          wifiParentsPassword.reference = ref "Wifi Parents" "wireless network password";
          wireguardPrivateKey.reference = ref "Home" "wireguardPrivateKey";
        };

        templates = {
          nixAccessTokens = {
            path = "nix-access-tokens";
            group = "onepassword-secrets";
            mode = "0640";
            content = "access-tokens = github.com=${op.placeholder.githubPersonal}\n";
          };
          wifiEnv = {
            path = "wifi.env";
            services = [ "NetworkManager-ensure-profiles" ];
            content = ''
              WIFI_HOME_PSK=${op.placeholder.wifiHomePassword}
              WIFI_PARENTS_PSK=${op.placeholder.wifiParentsPassword}
            '';
          };
        };
      };

      nix.extraOptions = "!include ${op.templatePaths.nixAccessTokens}";
    };

  flake.modules.homeManager.opnix =
    { config, lib, ... }:
    let
      op = config.programs.onepassword-secrets;
      envFile = op.templatePaths.shellEnv;
    in
    {
      imports = [ inputs.opnix.homeManagerModules.default ];

      programs = {
        onepassword-secrets = {
          enable = true;

          secrets = lib.mapAttrs (name: secret: { path = ".config/opnix/secrets/${name}"; } // secret) {
            anthropic.reference = ref "Anthropic" "credential";
            awsPersonalId.reference = ref "AWS" "personal id";
            awsPersonalSecret.reference = ref "AWS" "personal secret";
            artifactory.reference = ref "Artifactory" "credential";
            atlassian.reference = ref "Atlassian" "credential";
            cargo.reference = ref "Cargo" "credential";
            claudeWork.reference = ref "Claude" "work";
            cratesWork.reference = ref "Crates Work" "password";
            dbDevlPassword.reference = ref "Databases" "devl password";
            deepseek.reference = ref "DeepSeek" "credential";
            dynamicsCredentials.reference = ref "Dynamics" "credentials";
            elevenlabs.reference = ref "ElevenLabs" "credential";
            githubPersonal.reference = ref "GitHub Personal" "credential";
            githubWork.reference = ref "GitHub Work" "credential";
            gitlabPersonal.reference = ref "GitLab Personal" "credential";
            gitlabWork.reference = ref "GitLab Work" "credential";
            openai.reference = ref "OpenAI" "credential";
            steam.reference = ref "Steam" "credential";
            unifi.reference = ref "Unifi" "credential";
            voipPassword.reference = ref "Voip" "password";
            weather.reference = ref "Weather" "credential";

            sshAur = {
              reference = ref "aur" "private key";
              path = ".ssh/aur";
            };
            sshPersonal = {
              reference = ref "personal" "private key";
              path = ".ssh/personal";
            };
            sshWork = {
              reference = ref "work" "private key";
              path = ".ssh/work";
            };
            kubeConfig = {
              reference = ref "Kubectl" "file";
              path = ".kube/config";
            };
            reaperLicense = {
              reference = ref "Reaper" "reaper-license.rk";
              kind = "file";
              path = ".config/REAPER/reaper-license.rk";
            };
            reaperReginfo = {
              reference = ref "Reaper" "reaper-reginfo2.ini";
              kind = "file";
              path = ".config/REAPER/reaper-reginfo2.ini";
            };
          };

          templates = {
            nixAccessTokens = {
              path = ".config/nix/access-tokens.conf";
              content = "access-tokens = github.com=${op.placeholder.githubPersonal}\n";
            };
            shellEnv = {
              path = ".config/opnix/env";
              content = ''
                ANTHROPIC_API_KEY=${op.placeholder.anthropic}
                ATLASSIAN_API_TOKEN=${op.placeholder.atlassian}
                CARGO_REGISTRY_TOKEN=${op.placeholder.cargo}
                DEEPSEEK_API_KEY=${op.placeholder.deepseek}
                ELEVENLABS_API_KEY=${op.placeholder.elevenlabs}
                GH_MCP_PERSONAL_TOKEN=${op.placeholder.githubPersonal}
                GH_MCP_WORK_TOKEN=${op.placeholder.githubWork}
                OPENAI_API_KEY=${op.placeholder.openai}
                STEAM_API_KEY=${op.placeholder.steam}
                WEATHER_API_TOKEN=${op.placeholder.weather}
              '';
            };
          };
        };

        fish.shellInit = ''
          if test -r ${envFile}
            for line in (cat ${envFile})
              set -l kv (string split -m1 = -- $line)
              set -gx $kv[1] $kv[2]
            end
          end
        '';
        bash.initExtra = ''
          [ -r ${envFile} ] && { set -a; . ${envFile}; set +a; }
        '';
        zsh.initContent = ''
          [ -r ${envFile} ] && { set -a; . ${envFile}; set +a; }
        '';
      };

      nix.extraOptions = lib.mkDefault "!include ${op.templatePaths.nixAccessTokens}";
    };
}
