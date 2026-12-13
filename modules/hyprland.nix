# >>> CLAUDE CHANGED (2026-12-13): takes pkgs for the portal below; was  {  (no arguments) >>>
{ pkgs, ... }:
# <<< END CLAUDE CHANGED <<<
{
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    # xwayland.enable = false;
  };

  security.pam.services.hyprlock = {};

  # >>> CLAUDE ADDED (2026-12-13): desktop dark/light preference for night/paper >>>
  # voronezh-theme writes org.gnome.desktop.interface color-scheme with dconf.
  # The GTK portal serves that setting to apps (Hyprland's own portal does not),
  # so kitty, Firefox and GTK4 apps follow the switch live. Hyprland's
  # hyprland-portals.conf already lists gtk as the fallback portal.
  programs.dconf.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  # <<< END CLAUDE ADDED <<<
}
