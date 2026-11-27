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
    set() { ${pkgs.xfconf}/bin/xfconf-query -c "$1" -p "$2" -n -t "$3" -s "$4"; }

    # XPrism composites the windows itself (ARGB, opacity, VRR, direct
    # scanout for fullscreen games). xfwm4's own compositor would take that
    # over, so it stays off.
    set xfwm4 /general/use_compositing bool false
    set xfwm4 /general/theme string ${theme}

    set xsettings /Net/ThemeName string ${theme}
    set xsettings /Net/IconThemeName string ${icons}
    set xsettings /Gtk/CursorThemeName string ${cursor}
    set xsettings /Gtk/CursorThemeSize int 24

    mkdir -p "$(dirname "$done")" && touch "$done"
  '';
in
{
  services.xserver.desktopManager.xfce.enable = true;
  # Spectacle (below) takes screenshots instead.
  environment.xfce.excludePackages = [ pkgs.xfce4-screenshooter ];

  services.xserver.xkb = {
    layout = "pl";
    variant = "";
  };

  programs.thunar.plugins = with pkgs; [ thunar-archive-plugin thunar-volman ];
  services.tumbler.enable = true;
  services.gvfs.enable = true;

  environment.systemPackages = with pkgs; [
    xfce4-whiskermenu-plugin   # searchable app menu
    xfce4-pulseaudio-plugin    # volume in the panel
    xfce4-clipman-plugin       # clipboard history
    kdePackages.spectacle      # screenshots (KDE's tool, works on X11)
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

  # Qt apps (Kate, Ark, VLC, Krita...) follow the GTK theme.
  qt = {
    enable = true;
    platformTheme = "gtk2";
    style = "gtk2";
  };

  environment.extraInit = ''
    export XDG_DATA_DIRS="$XDG_DATA_DIRS:${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
  '';
}
