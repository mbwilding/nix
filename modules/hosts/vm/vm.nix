{
  hosts.vm = {
    features = [
      "appimage"
      "claude-code"
      "development"
      "podman"
      "proxy"
      "system-default"
      "ucodenix"
      "user-mbwilding"
    ];

    nixos = {
      imports = [ ./_hardware-configuration.nix ];
      system.stateVersion = "26.05";
    };
  };
}
