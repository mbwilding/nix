{
  config,
  lib,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "thunderbolt"
    "uas"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/mapper/luks-dc6d2aa8-1de7-4e60-a256-810bb2448f93";
    fsType = "ext4";
  };

  boot.initrd.luks.devices."luks-dc6d2aa8-1de7-4e60-a256-810bb2448f93".device =
    "/dev/disk/by-uuid/dc6d2aa8-1de7-4e60-a256-810bb2448f93";

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/EB37-2C23";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
