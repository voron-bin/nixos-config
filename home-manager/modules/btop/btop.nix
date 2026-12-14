{ pkgs, ... }:

{
  programs.btop = {
    enable = true;
    settings = {
      color_theme = "voronezh";
      theme_background = true;
      truecolor = true;
      force_tty = false;
      disable_presets = "Off";
      base_10_sizes = false;
      show_battery = false;
      show_battery_watts = true;
      log_level = "WARNING";
      save_config_on_exit = true;
      nvml_measure_pcie_speeds = true;
      rsmi_measure_pcie_speeds = true;
      gpu_mirror_graph = true;
      shown_gpus = "nvidia amd intel";
    };
  };

  # Place the theme file into the correct directory for btop to find it
  # >>> CLAUDE CHANGED (2026-12-13): night/paper switching >>>
  # Both versions are installed; voronezh-theme (voronezh-theme.nix) points
  # themes/voronezh.theme at the current one. btop picks it up on its next start.
  # claude: was  xdg.configFile."btop/themes/voronezh.theme".source = ./voronezh.theme;
  xdg.configFile."btop/themes/voronezh-night.theme".source = ./voronezh.theme;
  xdg.configFile."btop/themes/voronezh-paper.theme".source = ./voronezh-paper.theme;
  # <<< END CLAUDE CHANGED <<<
}
