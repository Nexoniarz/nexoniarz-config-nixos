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

  # Namespaces beyond the root one: sandboxes, Flatpak apps, etc. Syntax in
  # XPrism's Xext/namespace/ns.conf.example and doc/Xnamespace.md. Empty for
  # now; xprism-control-panel and xprismctl work with just the root one.
  extraNamespaces = "";

  # XPrism's namespaces (X-NAMESPACE, what XPrism Control manages) are only on
  # when the server starts with -namespace <file>. A client whose cookie isn't
  # in that file lands in the anonymous, confined namespace, and LightDM
  # makes a new cookie for every server start, so this wrapper reads it from
  # the -auth file LightDM passes and writes it in as the root namespace's.
  # The session gets the same cookie, so the desktop is unconfined. Without
  # a cookie it starts XPrism without namespaces rather than lock everyone out.
  xprismStart = pkgs.writeShellScript "xprism-start" ''
    auth=""
    display=":0"
    prev=""
    for arg in "$@"; do
      [ "$prev" = "-auth" ] && auth=$arg
      case $arg in :[0-9]*) display=$arg ;; esac
      prev=$arg
    done

    conf=/run/xprism/namespaces-''${display#:}.conf
    ${pkgs.coreutils}/bin/mkdir -p -m 700 /run/xprism
    umask 077
    if [ -n "$auth" ]; then
      ${pkgs.xauth}/bin/xauth -f "$auth" list 2>/dev/null |
        ${pkgs.gawk}/bin/awk '$2 == "MIT-MAGIC-COOKIE-1" { print "auth MIT-MAGIC-COOKIE-1 " $3 }' |
        ${pkgs.coreutils}/bin/sort -u > "$conf"
    else
      : > "$conf"
    fi

    if [ -s "$conf" ]; then
      printf '%s\n' ${lib.escapeShellArg extraNamespaces} >> "$conf"
      exec ${xprism}/bin/X -namespace "$conf" "$@"
    fi
    echo "xprism-start: no session cookie found, starting without namespaces" >&2
    exec ${xprism}/bin/X "$@"
  '';
in
{
  services.xserver.enable = true;

  services.xserver.displayManager.xserverBin = lib.mkForce "${xprismStart}";

  # Replaces the list NixOS builds (stock Xorg's modules, stock input drivers,
  # xf86-video-amdgpu) with XPrism's.
  services.xserver.modules = lib.mkForce ([ xprism ] ++ inputDrivers);

  # Only the iGPU, with modesetting; NVIDIA's own X driver isn't loaded (it
  # bypasses XPrism's namespace checks). The RTX still renders everything:
  # Vulkan and CUDA directly, OpenGL through `nvidia-offload` (NVIDIA's
  # libGLX over XPrism's DRI3 and Present; tested 2026-11-28). AutoAddGPU
  # off keeps the NVIDIA cards from being added as extra modesetting GPU
  # screens.
  services.xserver.drivers = lib.mkForce [
    {
      name = "modesetting";
      display = true;
      modules = [ ];
      deviceSection = ''
        BusID "${prime.amdgpuBusId}"
        # FreeSync on the AOC (tested with XPrism on this monitor).
        Option "VariableRefresh" "true"
        # Test 2026-11-29: video blinks (old/black frames); try the legacy
        # modesetting path instead of atomic. Remove if it doesn't help.
        Option "Atomic" "false"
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
