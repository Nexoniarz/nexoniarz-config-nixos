{ config, pkgs, ... }:

let
  theme = "Gruvbox-Dark";
  icons = "Gruvbox-Plus-Dark";
  cursor = "Bibata-Modern-Classic";

  # Xfce keeps its settings in xfconf, per user, so no file here can set
  # them. This runs once, at the first Xfce login, and sets the defaults;
  # after that, change them in Settings as usual. To run it again:
  #   rm ~/.config/xprism/xfce-defaults-done
  xfceDefaults = pkgs.writeShellScript "xfce-defaults" ''
    done=''${XDG_CONFIG_HOME:-$HOME/.config}/xprism/xfce-defaults-done
    [ -e "$done" ] && exit 0
    q=${pkgs.xfconf}/bin/xfconf-query
    set() { $q -c "$1" -p "$2" -n -t "$3" -s "$4"; }

    # XPrism composites the windows itself (ARGB, opacity, VRR, direct
    # scanout for fullscreen games). xfwm4's own compositor would take that
    # over, so it stays off.
    set xfwm4 /general/use_compositing bool false
    set xfwm4 /general/theme string ${theme}

    # Windows, KDE-style: Super+drag moves (Super+right-drag resizes)
    # instead of Alt, so apps keep Alt+drag. Dragging a window to the screen
    # edge tiles it instead of jumping to the next workspace, and
    # Super+scroll / scrolling on a title bar don't zoom or roll up windows.
    set xfwm4 /general/easy_click string Super
    set xfwm4 /general/wrap_windows bool false
    set xfwm4 /general/tile_on_move bool true
    set xfwm4 /general/zoom_desktop bool false
    set xfwm4 /general/mousewheel_rollup bool false

    # The panels go on the main display (XPrism Control Panel: Displays),
    # not on whichever monitor is leftmost (Xfce's default).
    for panel in 1 2; do
      set xfce4-panel /panels/panel-$panel/output-name string Primary
    done

    set xsettings /Net/ThemeName string ${theme}
    set xsettings /Net/IconThemeName string ${icons}
    set xsettings /Gtk/CursorThemeName string ${cursor}
    set xsettings /Gtk/CursorThemeSize int 24

    # Keyboard shortcuts. Xfce uses the "custom" set only once it holds a
    # full copy of the defaults (what Settings does on the first change), so
    # copy them, then change ours.
    for group in commands xfwm4; do
      $q -c xfce4-keyboard-shortcuts -l -v | grep "^/$group/default/" |
        while read -r prop value; do
          case $value in true|false) type=bool ;; *) type=string ;; esac
          set xfce4-keyboard-shortcuts "''${prop/\/default\//\/custom\/}" $type "$value"
        done
      set xfce4-keyboard-shortcuts /$group/custom/override bool true
    done
    key() { set xfce4-keyboard-shortcuts "/$1/custom/$2" string "$3"; }

    key commands Print "spectacle"
    key commands "<Shift>Print" "spectacle -r"
    key commands "<Alt>Print" "spectacle -a"
    key commands "<Shift><Super>s" "spectacle -r"   # region, like Win+Shift+S
    key commands Super_L "xfce4-popup-whiskermenu"
    key commands "<Primary><Alt>t" "xfce4-terminal"
    key xfwm4 "<Super>Left" tile_left_key
    key xfwm4 "<Super>Right" tile_right_key
    key xfwm4 "<Super>Up" maximize_window_key
    key xfwm4 "<Super>Down" hide_window_key
    key xfwm4 "<Super>d" show_desktop_key

    mkdir -p "$(dirname "$done")" && touch "$done"
  '';

  # The panel Xfce creates at first login, with the Whisker menu (search,
  # favourites; opened by the Super key) instead of the plain app menu.
  panelDefaults = pkgs.runCommand "xfce4-panel-default.xml" { } ''
    sed 's/value="applicationsmenu"/value="whiskermenu"/' \
      ${pkgs.xfce4-panel}/etc/xdg/xfce4/panel/default.xml > $out
  '';
in
{
  services.xserver.desktopManager.xfce.enable = true;
  # Spectacle (below) takes screenshots instead.
  environment.xfce.excludePackages = [ pkgs.xfce4-screenshooter ];

  # XScreenSaver instead of xfce4-screensaver (which has hardly any
  # screensavers). Both can't run at once: xscreensaver refuses to start
  # while xfce4-screensaver is up. Settings: xscreensaver-settings.
  # Xfce's lock (xflock4) falls back to xscreensaver-command -lock.
  services.xserver.desktopManager.xfce.enableScreensaver = false;
  services.xscreensaver.enable = true;

  services.xserver.xkb = {
    layout = "pl";
    variant = "";
  };

  programs.thunar.plugins = with pkgs; [ thunar-archive-plugin thunar-volman ];
  environment.etc."xdg/xfce4/panel/default.xml".source = panelDefaults;

  services.tumbler.enable = true;
  services.gvfs.enable = true;

  environment.systemPackages = with pkgs; [
    xfce4-whiskermenu-plugin   # searchable app menu
    xfce4-pulseaudio-plugin    # volume in the panel
    xfce4-clipman-plugin       # clipboard history
    kdePackages.spectacle      # screenshots (KDE's tool, works on X11)
    kdePackages.qqc2-desktop-style   # Qt Quick style for KDE apps (Spectacle)
    xfce4-taskmanager

    gruvbox-gtk-theme
    gruvbox-plus-icons
    bibata-cursors

    (makeAutostartItem {
      name = "xfce-defaults";
      package = makeDesktopItem {
        name = "xfce-defaults";
        desktopName = "Xfce defaults for XPrism";
        exec = "${xfceDefaults}";
        noDisplay = true;
        onlyShowIn = [ "XFCE" ];
      };
    })
  ];

  # Qt apps (Kate, Ark, Spectacle, VLC, Krita...) use KDE's own integration
  # and Breeze, with the colours from ~/.config/kdeglobals (Breeze Dark from
  # Plasma). The "gtk2" style only exists for Qt 5, and Qt Quick apps such as
  # Spectacle crashed looking for it.
  qt = {
    enable = true;
    platformTheme = "kde";
    style = "breeze";
  };

  environment.extraInit = ''
    export XDG_DATA_DIRS="$XDG_DATA_DIRS:${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
  '';
}
