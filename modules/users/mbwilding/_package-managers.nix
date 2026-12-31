{ config, secrets, ... }:

let
  ph = config.programs.onepassword-secrets.placeholder;
in
{
  home.file.".cargo/config.toml".text = ''
    [registries.${secrets.workName}]
    index = "sparse+https://crates.internal.${secrets.workName}.delivery/api/v1/crates/"
    credential-provider = ["cargo:token"]

    [registry]
    default = "${secrets.workName}"
  '';

  programs.onepassword-secrets.templates = {
    nuget = {
      path = ".nuget/NuGet/NuGet.Config";
      content = ''
        <?xml version="1.0" encoding="utf-8"?>
        <configuration>
          <packageSources>
            <add key="nuget.org" value="https://api.nuget.org/v3/index.json" protocolVersion="3" />
            <add key="github" value="https://nuget.pkg.github.com/${secrets.workName}/index.json" />
            <!-- <add key="artifactory" value="https://artifactory.internal.${secrets.workName}.delivery/artifactory/api/nuget/v3/nuget-all/index.json" /> -->
          </packageSources>
          <packageSourceCredentials>
            <github>
              <add key="Username" value="${secrets.githubWorkUsername}" />
              <add key="ClearTextPassword" value="${ph.githubWork}" />
            </github>
            <artifactory>
              <add key="Username" value="${secrets.workId}" />
              <add key="ClearTextPassword" value="${ph.artifactory}" />
            </artifactory>
          </packageSourceCredentials>
        </configuration>
      '';
    };

    bunfig = {
      path = ".config/.bunfig.toml";
      content = ''
        [install.scopes."@${secrets.workName}"]
        url = "https://npm.pkg.github.com"
        token = "${ph.githubWork}"
      '';
    };

    npmrc = {
      path = ".config/.npmrc";
      content = ''
        @${secrets.workName}:registry=https://npm.pkg.github.com
        //npm.pkg.github.com/:_authToken=${ph.githubWork}
      '';
    };

    yarnrc = {
      path = ".yarnrc.yml";
      content = ''
        npmScopes:
          "${secrets.workName}":
            npmRegistryServer: "https://npm.pkg.github.com"
            npmAuthToken: "${ph.githubWork}"
      '';
    };

    cargoCredentials = {
      path = ".cargo/credentials.toml";
      content = ''
        [registries.${secrets.workName}]
        token = "${ph.cratesWork}"
      '';
    };
  };
}
