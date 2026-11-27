{ config, lib, pkgs, ... }:

# XPrism as the X server for the whole desktop (LightDM's greeter and the Xfce
# session). The package itself is in ../pkgs/xprism.
#
# XPrism's driver ABI is newer than stock Xorg's, so drivers built for stock
# Xorg don't load. The input drivers are rebuilt against XPrism here, and the
# iGPU uses modesetting (built into XPrism) instead of xf86-video-amdgpu.
# NVIDIA's own X driver is accepted as is.
#
# If XPrism ever fails to start, LightDM shows a black screen: switch to a TTY
# with Ctrl+Alt+F3, or pick the previous generation in Limine.
let
  xprism = pkgs.xprism;
  forXPrism = drv: drv.override { xorg-server = xprism; };
  inputDrivers = map forXPrism [ pkgs.xf86-input-libinput pkgs.xf86-input-evdev ];

  prime = config.hardware.nvidia.prime;
in
{
  services.xserver.enable = true;

  services.xserver.displayManager.xserverBin = lib.mkForce "${xprism}/bin/X";

  # Replaces the list NixOS builds (stock Xorg's modules, stock input drivers,
  # xf86-video-amdgpu) with XPrism's, plus the modules of the GPU drivers below
  # (NVIDIA's X driver). XPrism comes first, so its libglx.so wins.
  services.xserver.modules = lib.mkForce (
    [ xprism ]
    ++ inputDrivers
    ++ lib.concatLists (lib.catAttrs "modules" config.services.xserver.drivers)
  );

  # The GPU layout that hardware/graphics.nix sets up through the NVIDIA module
  # (PRIME offload), but with modesetting on the iGPU.
  services.xserver.drivers = lib.mkForce [
    {
      name = "modesetting";
      display = true;
      modules = [ ];
      deviceSection = ''
        BusID "${prime.amdgpuBusId}"
        # FreeSync on the AOC (tested with XPrism on this monitor).
        Option "VariableRefresh" "true"
      '';
    }
    {
      name = "nvidia";
      display = false;   # offload only: no screen of its own
      modules = [ config.hardware.nvidia.package.bin ];
      deviceSection = ''
        Option "SidebandSocketPath" "/run/nvidia-xdriver/"
        BusID "${prime.nvidiaBusId}"
      '';
      screenSection = ''
        Option "RandRRotation" "on"
      '';
    }
  ];

  # `Xorg` and `X` in PATH are XPrism's, not stock Xorg's.
  services.xserver.excludePackages = [ pkgs.xorg-server pkgs.xterm ];

  environment.systemPackages = [
    xprism              # Xorg, Xvfb, xns-listen, xprism-permission-agent
    pkgs.xprism-control # xprism-control-panel (window) and xprismctl
    pkgs.wx11           # Wayland apps as X11 windows
  ];
}
