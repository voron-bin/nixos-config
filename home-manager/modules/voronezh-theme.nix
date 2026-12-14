# >>> CLAUDE ADDED THIS WHOLE FILE (2026-12-13): desktop-wide night/paper switch >>>
# Written by Claude (claude.ai, project thread "Voronezh visual scheme").
#
# Quickshell decides the mode (Theme.qml: night from 17:00, paper from 05:00,
# НОЧЬ/ДЕНЬ in the bar to flip it) and runs `voronezh-theme night|paper`.
# This script then:
#   - writes the mode to ~/.local/state/voronezh/mode         (nvim reads it)
#   - (rofi link removed 2026-12-14, rofi is no longer installed)
#   - links ~/.local/state/voronezh/starship.toml to the palette (prompt, next prompt) [2026-12-14]
#   - links ~/.config/btop/themes/voronezh.theme                (btop, next start)
#   - sets the desktop dark/light preference through dconf; the GTK portal passes
#     it on, so kitty and Firefox switch live (see modules/hyprland.nix)
#   - re-runs :colorscheme voronezh in every open nvim
#   - recolours Hyprland's inactive border and window shadow
# `voronezh-theme --files-only <mode>` does only the first three; home-manager
# runs it on every switch so the linked files always exist.
#
# voronezh-lock starts hyprlock with the paper config when the mode is paper.
{ config, lib, pkgs, ... }:

let
  v = import ../voronezh.nix;
  state = "${config.xdg.stateHome}/voronezh";
  cfgDir = config.xdg.configHome;

  voronezh-theme = pkgs.writeShellScriptBin "voronezh-theme" ''
    set -u
    export PATH=${lib.makeBinPath [ pkgs.coreutils pkgs.dconf ]}:$PATH

    files_only=0
    if [ "''${1:-}" = "--files-only" ]; then files_only=1; shift; fi
    mode="''${1:-}"
    case "$mode" in
      night) scheme=prefer-dark;  border=${v.night.c.border}; shadow=${v.night.c.shadow} ;;
      paper) scheme=prefer-light; border=${v.paper.c.border}; shadow=${v.paper.c.shadow} ;;
      *) echo "usage: voronezh-theme [--files-only] night|paper" >&2; exit 2 ;;
    esac

    mkdir -p "${state}" "${cfgDir}/btop/themes"
    printf '%s\n' "$mode" > "${state}/mode"
    # CLAUDE REMOVED (2026-12-14): rofi is gone. claude: was  ln -sfn "${cfgDir}/rofi/voronezh-$mode.rasi" "${state}/rofi.rasi"
    rm -f "${state}/rofi.rasi"   # CLAUDE ADDED (2026-12-14): clear the old link left by the rofi version
    ln -sfn "${cfgDir}/btop/themes/voronezh-$mode.theme" "${cfgDir}/btop/themes/voronezh.theme"
    ln -sfn "${cfgDir}/starship-$mode.toml" "${state}/starship.toml"   # CLAUDE ADDED (2026-12-14): prompt colours
    [ "$files_only" = 1 ] && exit 0

    # desktop preference -> xdg-desktop-portal-gtk -> kitty, Firefox, GTK4 apps
    dconf write /org/gnome/desktop/interface/color-scheme "'$scheme'" || true

    # open nvim instances
    if command -v nvim >/dev/null; then
      for s in "''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"/nvim.*.0; do
        [ -S "$s" ] && nvim --server "$s" --remote-expr 'execute("colorscheme voronezh")' >/dev/null 2>&1
      done
    fi

    # Hyprland (Lua config): only these two colours differ between the themes
    if command -v hyprctl >/dev/null; then
      hyprctl eval "hl.config({ general = { col = { inactive_border = \"rgb($border)\" } }, decoration = { shadow = { color = \"rgb($shadow)\" } } })" >/dev/null 2>&1
    fi
    exit 0
  '';

  voronezh-lock = pkgs.writeShellScriptBin "voronezh-lock" ''
    mode=$(cat "${state}/mode" 2>/dev/null)
    if [ "$mode" = paper ] && [ -e "${cfgDir}/hypr/hyprlock-paper.conf" ]; then
      exec hyprlock -c "${cfgDir}/hypr/hyprlock-paper.conf" "$@"
    fi
    exec hyprlock "$@"
  '';
in
{
  home.packages = [ voronezh-theme voronezh-lock ];

  # keep the linked files in place after every switch (night until Quickshell says otherwise)
  home.activation.voronezhTheme = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    mode=$(cat "${state}/mode" 2>/dev/null || echo night)
    case "$mode" in night|paper) ;; *) mode=night ;; esac
    run ${voronezh-theme}/bin/voronezh-theme --files-only "$mode"
  '';
}
# <<< END CLAUDE ADDED FILE <<<
