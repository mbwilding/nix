{ ... }:

{
  flake.modules.nixos.keyhoarder =
    { pkgs, ... }:
    {
      hardware.bluetooth.enable = true;

      services.udev.packages = [
        (pkgs.writeTextFile {
          name = "keyhoarder-udev";
          destination = "/lib/udev/rules.d/70-keyhoarder.rules";
          text = builtins.readFile ./70-keyhoarder.rules;
        })
      ];
    };
}
