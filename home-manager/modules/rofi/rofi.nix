{ config, pkgs, ... }:

# >>> CLAUDE ADDED (2026-12-13): palette blocks for night/paper >>>
let
  v = import ../../voronezh.nix;
  # same variable names as the palette block at the top of voronezh.rasi
  rofiPalette = p: ''
    * {
        base-dark:      ${p.hex.base};
        surface:        ${p.hex.surface};
        surface-raised: ${p.hex.surface_raised};
        border-muted:   ${p.hex.border};
        text-primary:   ${p.hex.text};
        text-muted:     ${p.hex.text_secondary};
        rust:           ${p.hex.rust};
        brick:          ${p.hex.brick};
        ochre:          ${p.hex.ochre};
        warning-red:    ${p.hex.warning};
    }
  '';
in
# <<< END CLAUDE ADDED <<<
{
  programs.rofi = {
    enable = true;
    package = pkgs.rofi;
    # >>> CLAUDE CHANGED (2026-12-13): night/paper switching >>>
    # The theme is voronezh.rasi plus, at the end, an import of the current
    # palette, which voronezh-theme links to voronezh-night/paper.rasi below.
    # claude: was  theme = ./voronezh.rasi;
    # Passed as a string (the file's store path): home-manager writes it straight
    # into @theme. A derivation here is taken for an attribute-set theme and fails.
    theme = "${pkgs.writeText "voronezh.rasi" (builtins.readFile ./voronezh.rasi + ''

      @import "${config.xdg.stateHome}/voronezh/rofi.rasi"
    '')}";
    # <<< END CLAUDE CHANGED <<<
    plugins = [ pkgs.rofi-calc ];

    # `terminal` and `extraConfig` were deprecated, everything lives in `settings` now
    settings = {
      terminal = "kitty";

      # modes, switch between them with Shift+Right / Ctrl+Tab
      modi = "drun,window,run";
      display-drun = "ПУСК";
      display-window = "ОКНА";
      display-run = "КОМАНДА";

      # application icons
      show-icons = true;
      icon-theme = "Tela-dark";
      drun-display-format = "{name}";

      # search
      matching = "fuzzy";
      sorting-method = "fzf";

      # hover highlights an entry (like the bar), click launches it
      hover-select = true;
      me-select-entry = "";
      me-accept-entry = "MousePrimary";
    };
  };

  # >>> CLAUDE ADDED (2026-12-13): palettes for the import above >>>
  xdg.configFile."rofi/voronezh-night.rasi".text = rofiPalette v.night;
  xdg.configFile."rofi/voronezh-paper.rasi".text = rofiPalette v.paper;
  # <<< END CLAUDE ADDED <<<

  # icon theme used by show-icons above
  home.packages = [ pkgs.tela-icon-theme ];
}
