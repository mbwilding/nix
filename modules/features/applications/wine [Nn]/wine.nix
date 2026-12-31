{ ... }:

let
  winePackage = pkgs: pkgs.wineWow64Packages.staging;
in
{
  flake.modules.nixos.wine =
    { pkgs, ... }:
    {
      boot.kernelModules = [ "ntsync" ];

      boot.binfmt.registrations.wine = {
        interpreter = "${winePackage pkgs}/bin/wine";
        magicOrExtension = "MZ";
        recognitionType = "magic";
      };
    };

  flake.modules.homeManager.wine =
    { pkgs, ... }:
    let
      exeThumbnailer = pkgs.writeShellScript "exe-thumbnailer" ''
        set -eu
        in="$1"
        out="$2"
        tmp=$(${pkgs.coreutils}/bin/mktemp -d)
        trap '${pkgs.coreutils}/bin/rm -rf "$tmp"' EXIT

        ${pkgs.icoutils}/bin/wrestool -x -t14 -o "$tmp" "$in" 2>/dev/null || true
        ico=$(${pkgs.coreutils}/bin/ls "$tmp"/*.ico 2>/dev/null | ${pkgs.coreutils}/bin/head -n1)
        [ -n "$ico" ] || exit 1

        ${pkgs.icoutils}/bin/icotool -x -o "$tmp" "$ico" 2>/dev/null
        png=$(${pkgs.coreutils}/bin/ls -S "$tmp"/*.png 2>/dev/null | ${pkgs.coreutils}/bin/head -n1)
        [ -n "$png" ] || exit 1

        ${pkgs.coreutils}/bin/cp "$png" "$out"
      '';
    in
    {
      home = {
        packages = [
          (winePackage pkgs)
          pkgs.winetricks
          pkgs.icoutils
        ];
      };

      xdg.dataFile."thumbnailers/exe.thumbnailer".text = ''
        [Thumbnailer Entry]
        TryExec=${exeThumbnailer}
        Exec=${exeThumbnailer} %i %o
        MimeType=application/x-ms-dos-executable;application/vnd.microsoft.portable-executable;application/x-dosexec;
      '';
    };
}
