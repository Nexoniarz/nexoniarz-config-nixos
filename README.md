# nexoniarz-config-nixos

My personal NixOS system configuration.

## Overview

- **OS:** NixOS 26.05 (unstable channel)
- **Display server:** [XPrism](https://github.com/XPrismOrg/xserver), built here from its release
- **Desktop:** Xfce 4.20 on XPrism (XPrism does the compositing), LightDM with Slick Greeter, Gruvbox theme
- **Bootloader:** Limine
- **Terminal:** xfce4-terminal
- **Shell:** Zsh
- **Audio:** PipeWire
- **GPU:** Radeon Vega 8 iGPU for the desktop, NVIDIA RTX 3060 12 GB (open kernel modules) via PRIME offload for games and LLMs, tensor cores unlocked with [gpu-unlock](https://github.com/Zagitta/gpu-unlock)

## Layout

`configuration.nix` only imports the folders below; each folder's `default.nix` lists its files.

| Folder | Contents |
|---|---|
| `system/` | `boot` (Limine, kernel, zram), `networking` (NetworkManager, firewall, DNS-over-TLS, MAC randomization), `remote` (SSH between my machines and ZeroVRAM's ports, home network only; host names `nexo-pc` / `nexo-laptop`), `locale`, `nix-settings`, `security` (sysctl hardening, sudo, firejail, GnuPG, polkit), `users` |
| `hardware/` | `graphics` (Mesa, NVIDIA PRIME offload), `gpu-unlock` (full-rate FP16/BF16/TF32 tensor cores on the RTX 3060, loaded in the initrd before `nvidia`), `audio` (PipeWire), `peripherals` (Bluetooth, tablet, RTL-SDR, I2C, OpenRGB, printing) |
| `desktop/` | `xprism` (XPrism as the X server, input drivers rebuilt for it, modesetting + VRR on the iGPU), `xfce` (Xfce, theme, first-login defaults), `login` (LightDM), `fonts`, `default-apps` (MIME associations) |
| `apps/` | `packages` (everyday apps), `dev`, `sdr` (SDR++ and rtl_433 cut down to RTL-SDR), `games` (Steam on the RTX, Prism Launcher, osu!), `flatpak`, `compat` (nix-ld, AppImages), `firefox`, `fastfetch`, `scripts` (`vault-toggle`, `strip-metadata` in `apps/scripts/`), `vmware` |
| `pkgs/` | Everything compiled here, added to `pkgs` by `pkgs/default.nix`: `xprism`, `xprism-control` (control panel + `xprismctl`), `wx11` (Wayland apps as X11 windows), `nexopass-gui`, and `gpu-unlock` (kernel module and firmware; `src/` is the upstream 2.0.0 source) |
| `configs/` | Plain app config files (Firefox prefs, fastfetch) used by the modules |

## XPrism

`pkgs/xprism` builds XPrism from a release tag of XPrismOrg/xserver with nixpkgs' own xorg-server recipe; `pkgs/xprism-control` and `pkgs/wx11` follow the same release. To update, change `version` and set `hash = lib.fakeHash;`, rebuild, then copy the real hash from the error.

XPrism's driver ABI is newer than stock Xorg's, so `desktop/xprism.nix` rebuilds the libinput and evdev drivers against it and uses modesetting instead of xf86-video-amdgpu. The NVIDIA X driver loads as it is.

Xfce's own compositor is switched off at the first login (`~/.config/xprism/xfce-defaults-done` marks that it ran), so XPrism composites the windows. If XPrism doesn't start, LightDM shows a black screen: use Ctrl+Alt+F3 for a console, or boot the previous generation from Limine.

## NexoPass

`nexopass-gui` is the [NexoPass](https://github.com/Nexoniarz/NexoPass) window (also on Android and Windows), fetched from its GitHub release. It derives site passwords from a master with Argon2id, so no password is ever stored; accounts live in `~/.local/share/nexopass/`.

---

*Made by **Nexoniarz***
