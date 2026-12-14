{ pkgs, lib, config, ... }:   # CLAUDE CHANGED (2026-12-14): was { pkgs, ... }:

# >>> CLAUDE ADDED (2026-12-13): shared Voronezh palette >>>
let v = import ../voronezh.nix;
# <<< END CLAUDE ADDED <<<
# >>> CLAUDE CHANGED (2026-12-14): the prompt follows night/paper >>>
# forPalette swaps a palette into the settings below. ~/.config/starship.toml stays
# the night version as before; starship-night.toml and starship-paper.toml are
# written beside it, voronezh-theme links the current one to
# ~/.local/state/voronezh/starship.toml, and zsh points STARSHIP_CONFIG there.
# Starship reads the file on every prompt, so a switch shows on the next prompt.
# In paper, text_muted uses the readable #696459 (the decorative #8A8477 is too
# faint on parchment) and `text` is the dark ink.
  forPalette = p: {
    palettes.voronezh = {
      base       = p.hex.base;
      surface    = p.hex.surface;
      text       = p.hex.text;
      text_muted = p.hex.text_muted;
      rust       = p.hex.rust;
      brick      = p.hex.brick;
      ochre      = p.hex.ochre;
      steel      = p.hex.steel;
      warning    = p.hex.warning;
      success    = p.hex.success;
    };
  };
  toml = pkgs.formats.toml { };
  paperPrompt = v.paper // { hex = v.paper.hex // { text_muted = v.paper.hex.text_secondary; }; };
in
# <<< END CLAUDE CHANGED <<<
{
  # >>> CLAUDE ADDED (2026-12-14): night and paper prompt files, and the pointer >>>
  xdg.configFile."starship-night.toml".source =
    toml.generate "starship-night.toml" (config.programs.starship.settings // forPalette v.night);
  xdg.configFile."starship-paper.toml".source =
    toml.generate "starship-paper.toml" (config.programs.starship.settings // forPalette paperPrompt);
  programs.zsh.initContent = lib.mkAfter ''
    # Voronezh night/paper prompt (link kept current by voronezh-theme)
    _vz_starship="''${XDG_STATE_HOME:-$HOME/.local/state}/voronezh/starship.toml"
    [ -e "$_vz_starship" ] && export STARSHIP_CONFIG="$_vz_starship"
    unset _vz_starship
  '';
  # <<< END CLAUDE ADDED <<<

  programs.starship = {
    enable = true;
    settings = {
      format = "[\\[](text_muted)$username[@](text_muted)$hostname[ ](text_muted)$directory[\\]](text_muted)$git_branch$git_status$cmd_duration$character ";
      add_newline = false;
      palette = "voronezh";

      # >>> CLAUDE CHANGED (2026-12-13): colours below read from ../voronezh.nix; old values kept in "was" comments >>>
      palettes.voronezh = {
        base       = v.hex.base; # claude: was "#1C1917"
        surface    = v.hex.surface; # claude: was "#262320"
        text       = v.hex.text; # claude: was "#D6CFC2"
        text_muted = v.hex.text_muted; # claude: was "#7A7568"
        rust       = v.hex.rust; # claude: was "#A84826"
        brick      = v.hex.brick; # claude: was "#7A2E1F"
        ochre      = v.hex.ochre; # claude: was "#B89650"
        steel      = v.hex.steel; # claude: was "#6B7278"
        warning    = v.hex.warning; # claude: was "#C8302E"
        success    = v.hex.success; # claude: was "#7A8066"
      };
      # <<< END CLAUDE CHANGED <<<

      username = {
        show_always = true;
        style_user = "text";
        style_root = "warning bold";
        format = "[$user]($style)";
      };

      hostname = {
        ssh_only = false;
        style = "text";
        format = "[$hostname]($style)";
      };

      directory = {
        style = "ochre";
        format = "[$path]($style)[$read_only]($read_only_style)";
        truncation_length = 3;
        truncation_symbol = "…/";
        home_symbol = "~";
        read_only = " ";
        read_only_style = "warning";
      };

      git_branch = {
        symbol = "";
        style = "rust";
        format = " [on ](text_muted)[$symbol$branch]($style)";
      };

      git_status = {
        style = "ochre";
        format = " [\\[$all_status$ahead_behind\\]]($style)";
      };
    };
  };
}
