{ pkgs, ... }:
{
  services.flatpak.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  # Hyprland session: prefer hyprland portal, keep gtk as fallback (file chooser etc.)
  # Other sessions still default to gtk.
  xdg.portal.config = {
    hyprland.default = [ "hyprland" "gtk" ];
    common.default = [ "gtk" ];
  };
}
