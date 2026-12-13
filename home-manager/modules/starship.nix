{ pkgs, ... }:

# >>> CLAUDE ADDED (2026-12-13): shared Voronezh palette >>>
let v = import ../voronezh.nix; in
# <<< END CLAUDE ADDED <<<
{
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
