{ inputs, ... }:

{
  flake.modules.nixos.fonts =
    { pkgs, ... }:
    let
      inherit (inputs.neospleen.packages.${pkgs.stdenv.hostPlatform.system}) neospleen neospleen-nerdfont;
      microsoft-fonts = inputs.fonts.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      fonts = {
        packages = with pkgs; [
          neospleen
          neospleen-nerdfont
          microsoft-fonts

          libre-baskerville
          nerd-fonts.jetbrains-mono
          nerd-fonts.iosevka
          nerd-fonts.caskaydia-mono
        ];

        fontDir.enable = true;
        enableGhostscriptFonts = true;
      };
    };
}
