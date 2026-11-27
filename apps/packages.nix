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

    # Everyday apps. GTK 3 where possible, so they follow the Gruvbox theme;
    # Kate and Ark stay (Qt, themed through qt.platformTheme). Xfce brings
    # Thunar (files) and xfce4-terminal.
    kdePackages.kate     # text editor
    atril                # PDF, DjVu, EPUB, comics
    gthumb               # images: viewer and editor
    lollypop             # music
    qalculate-gtk        # calculator
    libreoffice          # GTK build
    linphonePackages.linphone-desktop
    lmstudio
  ];
}
