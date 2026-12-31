{ ... }:

{
  flake.modules.nixos.qemu =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      custom.availableGroups = [
        "kvm"
        "libvirtd"
      ];

      virtualisation.libvirtd = {
        enable = true;
        qemu.vhostUserPackages = with pkgs; [ virtiofsd ];
      };

      boot.extraModprobeConfig = ''
        options kvm ignore_msrs=1 report_ignored_msrs=0
      ''
      + lib.optionalString (builtins.elem "kvm-amd" config.boot.kernelModules) ''
        options kvm_amd nested=1
      ''
      + lib.optionalString (builtins.elem "kvm-intel" config.boot.kernelModules) ''
        options kvm_intel nested=1
      '';

      programs.virt-manager.enable = true;

      environment.systemPackages = with pkgs; [
        dnsmasq
        passt
        qemu
        virt-viewer
        vm-curator
      ];

      networking.firewall.trustedInterfaces = [ "virbr0" ];
    };
}
