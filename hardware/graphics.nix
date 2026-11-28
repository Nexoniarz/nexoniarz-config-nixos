{ config, pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # PRIME offload: the 5700G's Radeon Vega 8 iGPU runs the desktop (monitors
  # plugged into the motherboard), the RTX 3060 only wakes up for games
  # and LLMs. Needs in the BIOS: Integrated Graphics = Forced/Enabled and
  # primary display = IGD/iGPU. amdgpu loads by itself; hardware.graphics
  # provides Mesa (RADV, radeonsi). On the X side, XPrism drives the iGPU
  # with modesetting + glamor (see ../desktop/xprism.nix).
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    prime = {
      offload.enable = true;
      offload.enableOffloadCmd = true;   # `nvidia-offload <app>` runs it on the RTX
      amdgpuBusId = "PCI:8:0:0";   # lspci: 08:00.0 (the 3060 Ti at 04:00.0 shifted it)
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  environment.systemPackages = with pkgs; [
    vulkan-tools   # vulkaninfo --summary: check both GPUs are visible
    amdgpu_top     # usage monitor for the iGPU
  ];

  # Firefox video decoding runs on the iGPU through Mesa's radeonsi VA-API
  # driver, which libva finds on its own: no env vars, and Firefox's decoder
  # (RDD) sandbox stays on. Vega 8 decodes H.264, HEVC and VP9; AV1 falls
  # back to the CPU.
}
