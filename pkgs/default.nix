# Everything built from source or from a release download, as packages in
# `pkgs`: pkgs.xprism, pkgs.xprism-control, pkgs.wx11, pkgs.nexopass-gui.
# gpu-unlock is a kernel module, so it is built per kernel in
# ../hardware/gpu-unlock.nix instead.
{
  nixpkgs.overlays = [
    (final: prev: {
      xprism = final.callPackage ./xprism { };
      xprism-control = final.callPackage ./xprism-control { };
      wx11 = final.callPackage ./wx11 { };
      nexopass-gui = final.callPackage ./nexopass-gui { };

      # Vesktop from a newer nixpkgs: 1.6.5 (July 2026) crashes in its
      # screen-share picker against today's Discord (React error #130).
      # Drop this once the channel has 1.6.9 or later.
      vesktop =
        (import (builtins.fetchTarball {
          url = "https://releases.nixos.org/nixpkgs/nixpkgs-26.11pre1126808.619c39f6eac5/nixexprs.tar.xz";
          sha256 = "sha256-3Xq+XlDu5l+UJ0cc+Jigs84+tz7Qu92NgXVHgJwC52M=";
        }) {
          inherit (prev.stdenv.hostPlatform) system;
          config.allowUnfree = true;
        }).vesktop;
    })
  ];
}
