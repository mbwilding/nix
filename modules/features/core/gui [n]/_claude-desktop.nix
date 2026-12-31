# Based on github:Souheab/NUR pkgs/claude-desktop
{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  dpkg,
  buildFHSEnv,
  OVMF,
}:

let
  pname = "claude-desktop";
  version = "20.10192.1";

  sources = {
    x86_64-linux = fetchurl {
      url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${version}_amd64.deb";
      hash = "sha256-DJz/qqGj0PjlK5UDUe65M48RCmfr8qLf7bAXrtBaK2E=";
    };
    aarch64-linux = fetchurl {
      url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${version}_arm64.deb";
      hash = "sha256-dCVT/kyLJ0CKVKsC5eA2boo+E1GIlmOW2p5Iz5j0Jz4=";
    };
  };

  src =
    sources.${stdenv.hostPlatform.system}
      or (throw "claude-desktop: unsupported system ${stdenv.hostPlatform.system}");

  meta = {
    description = "Official Claude Desktop application";
    homepage = "https://claude.ai/download";
    license = lib.licenses.unfree;
    mainProgram = pname;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = lib.attrNames sources;
  };

  unwrapped = stdenvNoCC.mkDerivation {
    pname = "${pname}-unwrapped";
    inherit version src meta;

    nativeBuildInputs = [ dpkg ];
    dontUnpack = true;
    dontBuild = true;
    dontFixup = true;

    installPhase = ''
      runHook preInstall

      dpkg --fsys-tarfile "$src" | tar --extract --no-same-permissions
      mkdir -p "$out/lib" "$out/share"
      cp -r usr/lib/claude-desktop "$out/lib/"
      cp -r usr/share/{applications,icons,doc} "$out/share/"

      runHook postInstall
    '';
  };

  firmwarePrefix = if stdenv.hostPlatform.isAarch64 then "AAVMF" else "OVMF";
in
buildFHSEnv {
  inherit pname version meta;

  targetPkgs =
    pkgs: with pkgs; [
      alsa-lib
      at-spi2-core
      bubblewrap
      cairo
      cups
      dbus
      expat
      glib
      gtk3
      libGL
      libayatana-appindicator
      libcap_ng
      libdrm
      libgbm
      libnotify
      libpulseaudio
      libseccomp
      libsecret
      libuuid
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libxkbcommon
      libxrandr
      libxtst
      nspr
      nss
      openssh
      pango
      pipewire
      qemu
      socat
      stdenv.cc.cc.lib
      systemd
      xdg-utils
    ];
  multiPkgs = _: [ ];

  runScript = "${unwrapped}/lib/claude-desktop/claude-desktop";

  extraBuildCommands = ''
    mkdir -p "$out/usr/share/${firmwarePrefix}"
    ln -s ${OVMF.fd}/FV/${firmwarePrefix}_{CODE,VARS}.fd "$out/usr/share/${firmwarePrefix}/"
  '';

  extraInstallCommands = ''
    mkdir -p "$out/share"
    cp -r ${unwrapped}/share/{applications,icons,doc} "$out/share/"
    chmod u+w "$out/share/applications/com.anthropic.Claude.desktop"
    substituteInPlace "$out/share/applications/com.anthropic.Claude.desktop" \
      --replace-fail "Exec=claude-desktop" "Exec=$out/bin/claude-desktop"
  '';

  passthru = { inherit src unwrapped; };
}
