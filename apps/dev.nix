{ pkgs, ... }:

{
  users.users."nexoniarz".packages = with pkgs; [
    glibc
    musl
    cmake
    gnumake
    gcc
    python3
    openjdk25
    go
    claude-code
    codex
  ];

  environment.systemPackages = with pkgs; [
    qemu
    wineWow64Packages.stable

    # Reverse engineering
    ghidra
    jdk
    radare2
    binwalk
  ];
}
