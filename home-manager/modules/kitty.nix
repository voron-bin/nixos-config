{ pkgs, ... }:

# >>> CLAUDE ADDED (2026-12-13): shared Voronezh palette >>>
let
  v = import ../voronezh.nix;
  # (added for night/paper) the same colour slots as `settings` below, for one palette
  kittyColors = p: ''
    background ${p.hex.base}
    foreground ${p.hex.text}
    selection_background ${p.hex.rust}
    selection_foreground ${p.hex.text_on_accent}
    cursor ${p.hex.text}
    color0 ${if p.c.base == "1C1917" then p.hex.base else p.hex.text}
    color8 ${if p.c.base == "1C1917" then p.hex.border else p.hex.text_secondary}
    color1 ${p.hex.rust}
    color9 ${p.hex.warning}
    color2 ${p.hex.success}
    color10 ${p.hex.success_bright}
    color3 ${p.hex.ochre}
    color11 ${p.hex.ochre_bright}
    color4 ${p.hex.steel}
    color12 ${p.hex.steel_bright}
    color5 ${p.hex.umber}
    color13 ${p.hex.umber_bright}
    color6 ${p.hex.lichen}
    color14 ${p.hex.lichen_bright}
    color7 ${if p.c.base == "1C1917" then p.hex.text else "#3D3833"}
    color15 ${if p.c.base == "1C1917" then p.hex.text_bright else p.hex.text}
  '';
in
# <<< END CLAUDE ADDED <<<
{
  programs.kitty = {
    enable = true;

    font = {
      name = "PxPlus IBM VGA 8x14";
      # >>> CLAUDE CHANGED (2026-12-13): crisp pixel size >>>
      # PxPlus IBM VGA 8x14 is drawn on a 16px em: sharp only at 16/32/48px.
      # 12pt = 16px at 96 dpi (small). Use 24.0 (32px, medium) if too small.
      size = 12.0; # claude: was 16.0 (about 21px, off-grid, fuzzy)
      # <<< END CLAUDE CHANGED <<<
    };

    settings = {
      # >>> CLAUDE ADDED (2026-12-14): dim (faint) text readable in both themes >>>
      # Programs such as nh print package names and hosts as "dim" text, which kitty
      # draws at 40% opacity by default: 2.4:1 on parchment (the light grey Boris saw).
      # 0.65 gives 4.9:1 on parchment and 5.5:1 on the night ground.
      dim_opacity = "0.65"; # claude: kitty default 0.4
      # <<< END CLAUDE ADDED <<<
      # >>> CLAUDE CHANGED (2026-12-13): colours below read from ../voronezh.nix; old values kept in "was" comments >>>
      # Base Application Colors
      background = v.hex.base; # claude: was "#1c1917"
      foreground = v.hex.text; # claude: was "#d6cfc2"
      selection_background = v.hex.rust; # claude: was "#a84826"
      selection_foreground = v.hex.text_on_accent; # claude: was "#1c1917" (3.0:1 on rust); now #F4EEE4 (5.0:1)

      # Black
      color0  = v.hex.base; # claude: was "#1c1917"
      color8  = v.hex.border; # claude: was "#3d3833"

      # Red
      color1  = v.hex.rust; # claude: was "#a84826"
      color9  = v.hex.warning; # claude: was "#c8302e"

      # Green
      color2  = v.hex.success; # claude: was "#7a8066"
      color10 = v.hex.success_bright; # claude: was "#9ba285"

      # Yellow
      color3  = v.hex.ochre; # claude: was "#b89650"
      color11 = v.hex.ochre_bright; # claude: was "#d4b070"

      # Blue
      color4  = v.hex.steel; # claude: was "#6b7278"
      color12 = v.hex.steel_bright; # claude: was "#8a9199"

      # Magenta
      color5  = v.hex.umber; # claude: was "#8b5e4a"
      color13 = v.hex.umber_bright; # claude: was "#ab7866"

      # Cyan
      color6  = v.hex.lichen; # claude: was "#8b9289"
      color14 = v.hex.lichen_bright; # claude: was "#aab0a6"

      # White
      color7  = v.hex.text; # claude: was "#d6cfc2"
      color15 = v.hex.text_bright; # claude: was "#e8e1d4"
      # <<< END CLAUDE CHANGED <<<
    };
  };

  # >>> CLAUDE ADDED (2026-12-13): night/paper switching >>>
  # kitty 0.38+ picks these up by itself and swaps them live when the desktop's
  # dark/light preference changes (voronezh-theme sets it, see voronezh-theme.nix).
  # dark = night, light = paper; no preference = night. The colours in `settings`
  # above stay as the fallback.
  xdg.configFile."kitty/dark-theme.auto.conf".text = kittyColors v.night;
  xdg.configFile."kitty/no-preference-theme.auto.conf".text = kittyColors v.night;
  xdg.configFile."kitty/light-theme.auto.conf".text = kittyColors v.paper;
  # <<< END CLAUDE ADDED <<<
}
