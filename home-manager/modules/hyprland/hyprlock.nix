# modules-user/hyprlock.nix
{ pkgs, ... }:

let
  # Define your Voronezh Palette once here
  # >>> CLAUDE CHANGED (2026-12-13): values now come from ../../voronezh.nix >>>
  # Same names and the same colours as before; only the source moved.
  v = import ../../voronezh.nix;
  palette = {
    base_dark     = v.rgba.base;        # claude: was "rgba(1C1917FF)"
    surface       = v.rgba.surface;     # claude: was "rgba(262320FF)"
    border_muted  = v.rgba.border;      # claude: was "rgba(3D3833FF)"
    text_primary  = v.rgba.text;        # claude: was "rgba(D6CFC2FF)"
    text_muted    = v.rgba.text_secondary; # claude: was "rgba(7A7568FF)"; now readable #979285 (5.6:1)
    rust          = v.rgba.rust;        # claude: was "rgba(A84826FF)"
    warning_red   = v.rgba.warning;     # claude: was "rgba(C8302EFF)"
    ochre         = v.rgba.ochre;       # Added for check_color   (claude: was "rgba(B89650FF)")
  };
  # <<< END CLAUDE CHANGED <<<
in {

  programs.hyprlock = {
    enable = true;

    settings = {
      general = {
        hide_cursor = true;
        grace = 0;
        disable_loading_bar = true;
      };

      background = [
        { color = palette.base_dark; }
      ];

      label = [
        # Time
        {
          text = "cmd[update:1000] date +%H:%M";
          color = palette.text_primary;
          font_size = 96;
          font_family = "PxPlus IBM VGA 8x14";
          position = "0, 160";
          halign = "center";
          valign = "center";
        }
        # Date in Russian
        {
          text = "cmd[update:60000] LC_TIME=ru_RU.utf8 date '+%A, %d %B'";
          color = palette.text_muted;
          font_size = 32; # CLAUDE CHANGED (2026-12-13): medium, crisp (2 x 16px); was 20
          font_family = "PxPlus IBM VGA 8x14";
          position = "0, 80";
          halign = "center";
          valign = "center";
        }
        # Status label
        {
          text = "БЛОК";
          color = palette.rust;
          font_size = 16;
          font_family = "PxPlus IBM VGA 8x14";
          position = "0, -40";
          halign = "center";
          valign = "center";
        }
        # Keyboard layout indicator
        {
          text = "$LAYOUT[en,ru]";
          font_family = "PxPlus IBM VGA 8x14";
          font_size = 16;
          color = palette.text_muted;
          position = "200, -100";
          halign = "center";
          valign = "center";
        }
      ];

      input-field = [
        {
          size = "320, 44";
          outline_thickness = 1;
          dots_size = 0.2;
          dots_spacing = 0.3;
          dots_center = true;
          outer_color = palette.rust;
          inner_color = palette.surface;
          font_color = palette.text_primary;
          font_family = "PxPlus IBM VGA 8x14";
          check_color = palette.ochre;
          fail_color = palette.warning_red;
          fade_on_empty = false;
          # >>> CLAUDE CHANGED (2026-12-13): placeholder colour #7A7568 -> #979285 (readable) >>>
          placeholder_text = "<span foreground=\"##979285\">введите пароль</span>"; # Note: HTML still uses hex without 'rgba' prefix usually, but Hyprlock accepts rgba strings too. If you want strict palette consistency, use: "<span foreground=\"${builtins.replaceStrings [\"rgba(\" \"FF)\"] [\"\" \"\"] palette.text_muted}\">введите пароль</span>"
          # <<< END CLAUDE CHANGED <<<
          # Simpler approach for placeholder: Just hardcode or extract hex if needed, 
          # but often raw strings work best for HTML spans inside hyprlock. 
          # Let's stick to the palette variable for the main text, and assume the span needs specific formatting.
          
          hide_input = false;
          rounding = 0;
          shadow_passes = 0;
          position = "0, -100";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };
}
