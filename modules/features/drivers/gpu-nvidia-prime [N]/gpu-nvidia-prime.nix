{ ... }:

{
  flake.modules.nixos.gpu-nvidia-prime = {
    hardware.nvidia.prime.offload = {
      enable = true;
      enableOffloadCmd = true;
    };
  };
}
