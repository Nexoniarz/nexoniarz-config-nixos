{ config, pkgs, ... }:

{
  users.users."nexoniarz".packages = with pkgs; [
    brightnessctl
    ddcutil
    lm_sensors
    networkmanager
    xdg-user-dirs

    blender
    gimp
    inkscape
    krita
    vesktop
    tor-browser
    ffmpeg-full
    vlc
    filezilla
    chromium
    obs-studio
    lmms
    openrgb
    monero-gui
  ];

  environment.systemPackages = with pkgs; [
    # System
    git
    gh
    vim
    fastfetch
    gparted
    efibootmgr
    file
    firejail
    gnupg

    # Archives
    kdePackages.ark
    p7zip
    unzip
    unrar

    # Everyday apps. The KDE ones work fine outside Plasma; Xfce brings
    # Thunar (files) and xfce4-terminal.
    kdePackages.gwenview
    kdePackages.kate
    kdePackages.kcalc
    kdePackages.okular
    kdePackages.elisa
    linphonePackages.linphone-desktop
    libreoffice-qt6
    lmstudio
  ];
}
