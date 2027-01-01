{ ... }:

{
  flake.modules.nixos.steam =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      offload = config.hardware.nvidia.prime.offload.enable or false;
    in
    {
      programs = {
        steam = {
          enable = true;
          remotePlay.openFirewall = true;
          dedicatedServer.openFirewall = true;
          extraCompatPackages = [
            pkgs.proton-ge-bin
          ];
          package = pkgs.steam.override {
            extraEnv = lib.optionalAttrs offload {
              __NV_PRIME_RENDER_OFFLOAD = "1";
              __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
              __GLX_VENDOR_LIBRARY_NAME = "nvidia";
              __VK_LAYER_NV_optimus = "NVIDIA_only";
            };
            extraPkgs =
              pkgs: with pkgs; [
                gamemode
                gamescope
                mangohud
              ];
          };
        };
      };

      environment = {
        systemPackages = with pkgs; [
          gamemode
          gamescope
          mangohud
          steam-run
          vulkan-tools
          yad
        ];
        sessionVariables = {
          PROTON_ENABLE_WAYLAND = "1";
        };
      };
    };

  flake.modules.homeManager.steam =
    {
      pkgs,
      lib,
      config,
      gamescopeDisplay,
      ...
    }:
    let
      gamescope = pkgs.gamescope.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./gamescope-hdr10.patch ];
      });
      profile = {
        nestedWidth = gamescopeDisplay.width;
        nestedHeight = gamescopeDisplay.height;
        unfocusedRefresh = gamescopeDisplay.refresh;
        fullscreen = true;
        preferVkDevice = null;
        exposeWayland = false;
        backend = "wayland";
        inverseToneMapping = true;
        realtime = true;
        gameMode = true;
        extraArgs = [ ];
      }
      // gamescopeDisplay;
      args = lib.cli.toCommandLineGNU { } {
        nested-width = profile.nestedWidth;
        nested-height = profile.nestedHeight;
        output-width = profile.width;
        output-height = profile.height;
        nested-refresh = profile.refresh;
        nested-unfocused-refresh = profile.unfocusedRefresh;
        inherit (profile) fullscreen backend;
        prefer-vk-device = profile.preferVkDevice;
        expose-wayland = profile.exposeWayland;
        hdr-enabled = profile.hdr;
        hdr-itm-enabled = profile.hdr && profile.inverseToneMapping;
        adaptive-sync = profile.vrr;
        rt = profile.realtime;
      };
      command = lib.escapeShellArgs (
        lib.optional profile.gameMode "${pkgs.gamemode}/bin/gamemoderun"
        ++ [ (lib.getExe gamescope) ]
        ++ args
        ++ profile.extraArgs
      );
      wsiPath = lib.makeSearchPath "share/vulkan/implicit_layer.d" [
        pkgs.gamescope-wsi
        pkgs.pkgsi686Linux.gamescope-wsi
      ];
      setFlag = name: enabled: if enabled then "export ${name}=1" else "unset ${name}";
      defaultTool = "GE-Proton Gamescope";
      experimental = "${config.home.homeDirectory}/.local/share/Steam/steamapps/common/Proton - Experimental";
      mkTool =
        name: proton:
        let
          derivationName = lib.replaceStrings [ " " ] [ "-" ] name;
          launcher = pkgs.writeShellScript derivationName ''
            proton=${lib.escapeShellArg "${proton}/proton"}
            case "$1" in
              waitforexitandrun)
                ${setFlag "PROTON_ENABLE_HDR" profile.hdr}
                ${lib.optionalString (profile.hdr && proton == experimental) ''
                  export DXVK_CONFIG="dxgi.enableHDR = True;''${DXVK_CONFIG:-}"
                ''}
                ${setFlag "PROTON_ENABLE_WAYLAND" profile.exposeWayland}
                unset WAYLANDDRV_PRIMARY_MONITOR
                if [[ -n "$VK_IMPLICIT_LAYER_PATH" ]]; then
                  export VK_IMPLICIT_LAYER_PATH="${wsiPath}:$VK_IMPLICIT_LAYER_PATH"
                else
                  export VK_ADD_IMPLICIT_LAYER_PATH="${wsiPath}''${VK_ADD_IMPLICIT_LAYER_PATH:+:$VK_ADD_IMPLICIT_LAYER_PATH}"
                fi
                exec ${command} -- "$proton" "$@"
                ;;
              *) exec "$proton" "$@" ;;
            esac
          '';
        in
        pkgs.runCommand derivationName { } ''
          mkdir "$out"
          substitute ${pkgs.proton-ge-bin.steamcompattool}/compatibilitytool.vdf "$out/compatibilitytool.vdf" \
            --replace-fail '"GE-Proton"' '"${name}"'
          ln -s ${lib.escapeShellArg "${proton}/toolmanifest.vdf"} "$out/"
          ln -s ${launcher} "$out/proton"
        '';
    in
    {
      home.file =
        lib.mapAttrs'
          (
            name: proton:
            lib.nameValuePair ".local/share/Steam/compatibilitytools.d/${name}" {
              source = mkTool name proton;
            }
          )
          {
            "${defaultTool}" = pkgs.proton-ge-bin.steamcompattool;
            "Proton Experimental Gamescope" = experimental;
          };

      home.activation.steamDefaultTool = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        steamConfig="$HOME/.local/share/Steam/config/config.vdf"
        if [ -f "$steamConfig" ] && ! ${pkgs.procps}/bin/pgrep -u "$UID" -x steam >/dev/null; then
          run ${pkgs.gnused}/bin/sed -i '
            /"CompatToolMapping"/,/^[[:space:]]*}/ {
              /^[[:space:]]*"0"$/,/^[[:space:]]*}/ s/\("name"[[:space:]]*\)"[^"]*"/\1"${defaultTool}"/
            }
          ' "$steamConfig"
        fi
      '';
    };
}
