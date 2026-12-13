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
  mapAll = f: builtins.mapAttrs (_: f) c;
in {
  inherit c;
  hex  = mapAll (x: "#${x}");
  rgb  = mapAll (x: "rgb(${x})");
  rgba = mapAll (x: "rgba(${x}FF)");
}
# <<< END CLAUDE ADDED FILE <<<
