{ ... }:

# Each folder has a default.nix that lists its files.
{
  imports = [
    ./hardware-configuration.nix

    ./system     # boot, network, locale, Nix, security, SSH, user account
    ./hardware   # GPUs, gpu-unlock, audio, Bluetooth and other devices
    ./desktop    # XPrism, Xfce, LightDM, fonts, default apps
    ./apps       # installed programs, Firefox, scripts, games, VMware
    ./pkgs       # things compiled here: XPrism, NexoPass GUI, gpu-unlock
  ];

  # Do not change this value. Read documentation before updating.
  system.stateVersion = "26.05";
}
