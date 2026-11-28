{ config, lib, pkgs, ... }:

# XPrism as the X server for the whole desktop (LightDM's greeter and the Xfce
# session). The package itself is in ../pkgs/xprism.
#
# XPrism's driver ABI is newer than stock Xorg's, so drivers built for stock
# Xorg don't load. The input drivers are rebuilt against XPrism here, and the
# iGPU uses modesetting (built into XPrism) instead of xf86-video-amdgpu.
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
  # xf86-video-amdgpu) with XPrism's.
  services.xserver.modules = lib.mkForce ([ xprism ] ++ inputDrivers);

  # Only the iGPU, with modesetting. NVIDIA's own X driver (595) loads but
  # corrupts XPrism's screen data (XFIXES aborts at startup, 2026-11-28), so
  # it isn't loaded. The RTX still renders through Vulkan (Proton/DXVK) and
  # CUDA; only OpenGL offload needs NVIDIA's X driver. AutoAddGPU off keeps
  # the NVIDIA cards from being added as extra modesetting GPU screens.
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
  ];
  # Still in videoDrivers (hardware/graphics.nix) for the kernel module,
  # Vulkan and CUDA; this tells NixOS not to expect an X driver entry for it.
  services.xserver.externallyConfiguredDrivers = [ "nvidia" ];
  services.xserver.serverFlagsSection = ''
    Option "AutoAddGPU" "false"
  '';

  # `Xorg` and `X` in PATH are XPrism's, not stock Xorg's.
  services.xserver.excludePackages = [ pkgs.xorg-server pkgs.xterm ];

  environment.systemPackages = [
    xprism              # Xorg, Xvfb, xns-listen, xprism-permission-agent
    pkgs.xprism-control # xprism-control-panel (window) and xprismctl
    pkgs.wx11           # Wayland apps as X11 windows
  ];
}
