{ config, pkgs, ... }:

# LightDM with Slick Greeter: a centered login box on a full-screen
# background, styled like the desktop. LightDM starts the X server (XPrism,
# see xprism.nix) for the greeter and hands it over to the Xfce session.
{
  services.xserver.displayManager.lightdm = {
    enable = true;
    greeters.slick = {
      enable = true;
      theme = { package = pkgs.gruvbox-gtk-theme; name = "Gruvbox-Dark"; };
      iconTheme = { package = pkgs.gruvbox-plus-icons; name = "Gruvbox-Plus-Dark"; };
      cursorTheme = { package = pkgs.bibata-cursors; name = "Bibata-Modern-Classic"; size = 24; };
      font = { package = pkgs.inter; name = "Inter 11"; };
      extraConfig = ''
        background-color=#282828
        draw-grid=false
        show-hostname=true
        clock-format=%H:%M  %A, %d %B
      '';
    };
  };

  services.displayManager.defaultSession = "xfce";
}
