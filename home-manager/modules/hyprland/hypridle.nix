{
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch dpms on";
        ignore_dbus_inhibit = false;
        ignore_systemd_inhibit = false;
	# >>> CLAUDE CHANGED (2026-12-13): voronezh-lock picks the night/paper lock screen >>>
	lock_cmd = "pidof hyprlock || voronezh-lock"; # claude: was "pidof hyprlock || hyprlock"
	# <<< END CLAUDE CHANGED <<<
      };

      listener = [
        {
          timeout = 300;
          on-timeout = "notify-send 'You are idle!'";
          on-resume = "notify-send 'Welcome back!'";
        }
        {
          timeout = 600;
          on-timeout = "loginctl lock-session";
        }

        {
          timeout = 1200;
          on-timeout = "systemctl suspend-then-hibernate";
        }
      ];
    };
  };
}
