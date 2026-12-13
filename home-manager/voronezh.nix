# >>> CLAUDE ADDED THIS WHOLE FILE (2026-12-13) >>>
# Voronezh palette: one place for every colour the desktop uses.
# Added by Claude (claude.ai, project thread "Voronezh visual scheme").
# Values are copied unchanged from the existing configs; nothing was re-tinted.
# Matches the "night" theme of the Voronezh design system
# (https://claude.ai/artifact/BTTfZtUkuDFVQ6X1WC8L6h).
#
# Usage in a module:   let v = import ../voronezh.nix; in ... v.hex.rust
#   v.c.<name>      bare hex without '#'   e.g. "A84826"
#   v.hex.<name>    "#A84826"              (kitty, starship, mako, css)
#   v.rgb.<name>    "rgb(A84826)"          (hyprland)
#   v.rgba.<name>   "rgba(A84826FF)"       (hyprlock)
let
  c = {
    # core palette (voronezh-sample sheet)
    base           = "1C1917";
    surface        = "262320";
    surface_raised = "2F2B27";
    border         = "3D3833";
    text           = "D6CFC2";
    text_muted     = "7A7568";
    shadow         = "000000"; # hard offset shadows in dark mode (Boris, 2026-12-13)
    text_on_accent = "F4EEE4"; # text on rust fills: 5.0:1 (design system ink-on-accent)
    text_secondary = "979285"; # readable muted text: 4.5:1 or better on base/surface/raised (design system ink-muted)
    steel          = "6B7278";
    rust           = "A84826";
    brick          = "7A2E1F";
    ochre          = "B89650";
    warning        = "C8302E";
    success        = "7A8066";

    # terminal bright / extra ANSI shades (from kitty.nix)
    success_bright = "9BA285";
    ochre_bright   = "D4B070";
    steel_bright   = "8A9199";
    umber          = "8B5E4A";
    umber_bright   = "AB7866";
    lichen         = "8B9289";
    lichen_bright  = "AAB0A6";
    text_bright    = "E8E1D4";

    # deeper grounds and strong/weak shades (from the former ashell config.toml)
    base_weak      = "141210";
    base_weakest   = "0F0D0C";
    rust_strong    = "C25530";
    warning_strong = "E0413E";
    warning_weak   = "8C2120";
    success_strong = "8F9579";
    success_weak   = "5F6451";
  };
  # Paper (light) theme, added 2026-12-13 for the night/paper switch.
  # Same names as above, tuned for the parchment ground #EDE3C8: every colour
  # used as text reaches 4.5:1 on it (design system "paper" tokens; the extra
  # terminal shades were darkened along their own hue until they passed).
  paper = c // {
    base           = "EDE3C8";
    surface        = "F5EEDB";
    surface_raised = "FBF7EC";
    border         = "CDC4B2";
    text           = "1C1917";
    text_muted     = "8A8477"; # decorative only, as in night
    shadow         = "1C1917";
    text_secondary = "696459"; # 4.6:1
    steel          = "5F656B"; # 4.6:1
    ochre          = "715B2E"; # 5.1:1
    warning        = "BD2D2C"; # 4.6:1
    success        = "626752"; # 4.6:1
    success_bright = "515541";
    ochre_bright   = "694E20";
    steel_bright   = "4E535A";
    umber          = "805644";
    umber_bright   = "704A3D";
    lichen         = "5B615A";
    lichen_bright  = "4F554B";
    text_bright    = "0F0D0C";
    base_weak      = "E6DCC0";
    base_weakest   = "DDD2B4";
    line_strong    = "6B7278";
  };
  # rust (A84826, 4.5:1 on parchment), brick and text_on_accent stay as in night.

  forms = pal: {
    c    = pal;
    hex  = builtins.mapAttrs (_: x: "#${x}") pal;
    rgb  = builtins.mapAttrs (_: x: "rgb(${x})") pal;
    rgba = builtins.mapAttrs (_: x: "rgba(${x}FF)") pal;
  };
  night = forms (c // { line_strong = "6E757B"; });
in
# Top level stays the night palette, so existing `v.hex.rust` uses are unchanged.
# `v.night` and `v.paper` give the same shape for each theme.
forms c // {
  night = night;
  paper = forms paper;
}
# <<< END CLAUDE ADDED FILE <<<
