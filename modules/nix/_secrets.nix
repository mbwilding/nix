let
  home = import ./_home.nix;
  removeSuffix =
    suffix: s:
    let
      sLen = builtins.stringLength s;
      suffixLen = builtins.stringLength suffix;
    in
    if sLen >= suffixLen && builtins.substring (sLen - suffixLen) suffixLen s == suffix then
      builtins.substring 0 (sLen - suffixLen) s
    else
      s;
  read = f: removeSuffix "\r" (removeSuffix "\n" (builtins.readFile "${home}/.secrets/${f}"));
  readJSON = f: builtins.fromJSON (read f);
in
{
  # SSH keys
  personalPublicKey = builtins.readFile "${home}/.ssh/personal.pub";
  workPublicKey = builtins.readFile "${home}/.ssh/work.pub";

  # Work identity
  workName = read "work-name";
  workNameAlt = read "work-name-alt";
  workId = read "work-id";
  workEmailName = read "work-email-name";
  workEmailId = read "work-email-id";

  # GitHub
  githubWorkUsername = read "github-work-username";
  githubWorkToken = read "github-work";
  githubPersonalToken = read "github-personal";

  # GitLab
  gitlabWorkToken = read "gitlab-work";
  gitlabPersonalToken = read "gitlab-personal";

  # Cargo
  cargoToken = read "cargo";
  cratesWorkToken = read "crates-work";

  # Artifactory
  artifactory = read "artifactory";

  # API keys
  anthropicKey = read "anthropic";
  atlassianKey = read "atlassian";
  atlassianRovo = read "atlassian-rovo";
  deepSeekKey = read "deepseek";
  elevenLabsKey = read "elevenlabs";
  figmaKey = read "figma";
  lucidKey = read "lucid";
  openAiKey = read "openai";
  unifiKey = read "unifi";
  weatherKey = read "weather";

  # Networks
  wifiHomeSsid = read "wifi-home-ssid";
  wifiHomePassword = read "wifi-home-password";
  wifiParentsSsid = read "wifi-parents-ssid";
  wifiParentsPassword = read "wifi-parents-password";

  # Vault
  password = read "password";

  # Infrastructure
  steamToken = read "steam";
  homeIp = read "home-ip";
  wireguardPrivateKey = read "home-wireguard-private-key";
  wireguardPublicKey = read "home-wireguard-public-key";
  wireguardEndpoint = read "home-wireguard-endpoint";
  vpsIp = read "vps-ip";

  # Work gateway
  workGatewayUdmPublicKey = read "work-gateway-udm-public-key";

  # AWS
  aws = readJSON "aws.json";

  # Voip
  voipUsername = read "voip-username";
  voipPassword = read "voip-password";

  # Dynamics
  dynamicsCredentials = readJSON "dynamics.json";

  # Database
  databases = readJSON "databases.json";

  # Packages
  packages = readJSON "packages.json";
}
