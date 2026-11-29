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

    # X11 tools
    xdotool       # fake keyboard/mouse input, move/focus windows from scripts
    xscreensaver  # xscreensaver-settings, xscreensaver-command (service: desktop/xfce.nix)
    xclip         # clipboard from the terminal
    xsel          # clipboard (some scripts expect this one)
    wmctrl        # list, move, resize and close windows
    xev           # show key codes and X events
    xprop         # window properties (class, title, PID)
    xwininfo      # window geometry and IDs
    xkill         # click a window to kill it
    xrandr        # screens: resolution, refresh rate, layout
    arandr        # GUI for xrandr
    xinput        # mice, touchpads, tablets: list and configure
    xset          # DPMS, screen blanking, key repeat
    xmodmap       # remap keys
    xdpyinfo      # info about the X display
    xhost         # X server access control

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
