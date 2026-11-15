{ config, lib, pkgs, ... }:

# gpu-unlock: full-rate FP16/BF16/TF32 tensor cores on the RTX 3060.
# The module runs in the initrd, before `nvidia` (loaded later from the root
# filesystem) binds the card. It only touches the cards listed in
# gpu_unlock.targets=. To turn it off for one boot, remove that parameter in
# Limine's edit screen. Check it worked with: journalctl -k -b | grep gpu_unlock
let
  gpuUnlock = config.boot.kernelPackages.callPackage ../pkgs/gpu-unlock { };
in
{
  boot.extraModulePackages = [ gpuUnlock.module ];
  hardware.firmware = [ gpuUnlock.firmware ];

  # In the initrd, together with its firmware (picked up from MODULE_FIRMWARE).
  boot.initrd.kernelModules = [ "gpu_unlock" ];

  # Only the RTX 3060, by its PCI address (lspci -D), not "all".
  boot.kernelParams = [ "gpu_unlock.targets=0000:01:00.0" ];
}
