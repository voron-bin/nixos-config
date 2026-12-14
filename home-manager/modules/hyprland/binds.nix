{ lib, pkgs, ... }:

let
  mk = lib.generators.mkLuaInline;

  # SUPER + R: pick a region and start recording; press again to stop.
  # The bar shows ЗАП while it runs. Files go to ~/Videos.
  record = pkgs.writeShellScript "toggle-record" ''
    export PATH=${lib.makeBinPath [ pkgs.wf-recorder pkgs.slurp pkgs.procps pkgs.libnotify pkgs.coreutils ]}:$PATH
    if pgrep -x wf-recorder >/dev/null; then
      pkill -INT -x wf-recorder
      notify-send "Запись" "Сохранено в ~/Videos"
      exit 0
    fi
    mkdir -p "$HOME/Videos"
    region=$(slurp) || exit 0
    exec wf-recorder -g "$region" -f "$HOME/Videos/rec-$(date +%Y%m%d-%H%M%S).mp4"
  '';

  # SUPER + C: clipboard history (БУФЕР). Pick an entry to put it back on the clipboard.
  clipboard = pkgs.writeShellScript "rofi-clipboard" ''
    export PATH=${lib.makeBinPath [ pkgs.cliphist pkgs.wl-clipboard pkgs.rofi pkgs.coreutils ]}:$PATH
    cliphist list | rofi -dmenu -p "БУФЕР" | cliphist decode | wl-copy
  '';

  # SUPER + W: wallpaper picker (ОБОИ), thumbnail grid of ~/.wallpapers
  wallpickGrid = "window { width: 1000px; } listview { columns: 4; lines: 3; } element { orientation: vertical; padding: 8px; } element-icon { size: 10em; } element-text { horizontal-align: 0.5; }";
  wallpick = pkgs.writeShellScript "rofi-wallpaper" ''
    export PATH=${lib.makeBinPath [ pkgs.rofi pkgs.findutils pkgs.coreutils pkgs.awww ]}:$PATH
    dir="$HOME/.wallpapers"
    choice=$(
      find "$dir" -type f \( -name '*.jpg' -o -name '*.png' \) | sort | while read -r f; do
        printf '%s\0icon\x1f%s\n' "$(basename "$f")" "$f"
      done | rofi -dmenu -show-icons -p "ОБОИ" -theme-str '${wallpickGrid}'
    ) || exit 0
    [ -n "$choice" ] && awww img "$dir/$choice" --transition-type none
  '';

  # SUPER + SHIFT + / : keybind cheat sheet (КЛАВИШИ), read live from Hyprland
  cheatsheet = pkgs.writeShellScript "rofi-keybinds" ''
    export PATH=${lib.makeBinPath [ pkgs.rofi pkgs.jq pkgs.coreutils pkgs.hyprland ]}:$PATH
    hyprctl binds -j | jq -r '.[] |
      ((if ((.modmask / 64 | floor) % 2) == 1 then "SUPER + " else "" end)
      + (if ((.modmask / 8 | floor) % 2) == 1 then "ALT + " else "" end)
      + (if ((.modmask / 4 | floor) % 2) == 1 then "CTRL + " else "" end)
      + (if (.modmask % 2) == 1 then "SHIFT + " else "" end)
      + .key + "   ->   " + .dispatcher + " " + .arg)' \
      | rofi -dmenu -p "КЛАВИШИ" >/dev/null
  '';

  # >>> CLAUDE ADDED (2026-12-13): open the Quickshell launcher (quickshell/launcher/Launcher.qml) >>>
  # -p must name the same folder the bar runs from, so ipc finds that instance.
  # ../quickshell gives the same store path as ./. in quickshell.nix (checked).
  launcher = mode: "${pkgs.quickshell}/bin/quickshell ipc -p ${../quickshell} call launcher toggle ${mode}";
  # <<< END CLAUDE ADDED <<<

  # Each helper returns one hl.bind(keys, dispatcher[, flags]) call
  bind = keys: action: { _args = [ keys (mk action) ]; };
  bindf = keys: action: flags: { _args = [ keys (mk action) flags ]; };

  # Dispatcher builders (return Lua source as a string)
  exec = cmd: ''hl.dsp.exec_cmd("${cmd}")'';
  focusDir = dir: ''hl.dsp.focus({ direction = "${dir}" })'';
  focusWs = ws: ''hl.dsp.focus({ workspace = ${ws} })'';
  moveToWs = ws: ''hl.dsp.window.move({ workspace = ${ws} })'';

  # SUPER + [1-9,0] to switch, SUPER + SHIFT + [1-9,0] to move (key 0 = workspace 10)
  workspaceBinds = lib.concatMap (n:
    let key = toString (lib.mod n 10); in [
      (bind "SUPER + ${key}" (focusWs (toString n)))
      (bind "SUPER + SHIFT + ${key}" (moveToWs (toString n)))
    ]) (lib.range 1 10);

  # volume/brightness keys: work on lockscreen and repeat when held
  fnKey = keys: cmd: bindf keys (exec cmd) { locked = true; repeating = true; };

  # media keys: work on lockscreen
  mediaKey = keys: cmd: bindf keys (exec cmd) { locked = true; };
in
{
  home.packages = [ pkgs.cliphist pkgs.wl-clipboard pkgs.jq ];

  wayland.windowManager.hyprland.settings.bind =
    [
      # ---window control---
      # kill window
      (bind "SUPER + Q" "hl.dsp.window.close()")
      # toggle the floating status of the window
      (bind "SUPER + V" ''hl.dsp.window.float({ action = "toggle" })'')

      # Move focus with SUPER + arrow keys
      (bind "SUPER + left" (focusDir "left"))
      (bind "SUPER + right" (focusDir "right"))
      (bind "SUPER + up" (focusDir "up"))
      (bind "SUPER + down" (focusDir "down"))

      # special workspace
      (bind "SUPER + S" ''hl.dsp.workspace.toggle_special("ВСП")'')
      (bind "SUPER + SHIFT + S" (moveToWs ''"special:ВСП"''))

      # Scroll through existing workspaces with SUPER + scroll
      (bind "SUPER + mouse_down" (focusWs ''"e+1"''))
      (bind "SUPER + mouse_up" (focusWs ''"e-1"''))

      # ---binds for dwindle mode---
      # turns active window into a pseudo tile
      (bind "SUPER + P" "hl.dsp.window.pseudo()")
      # changes the split direction of the active window and active window pair
      (bind "SUPER + J" ''hl.dsp.layout("togglesplit")'')

      # ---program launching---
      (bind "SUPER + T" (exec "kitty"))
      (bind "SUPER + F" (exec "kitty -e sh -c 'ranger'"))
      # >>> CLAUDE CHANGED (2026-12-13): Quickshell launcher instead of rofi >>>
      # claude: was  (bind "SUPER + space" (exec "rofi -show drun"))
      (bind "SUPER + space" (exec (launcher "apps")))
      # <<< END CLAUDE CHANGED <<<
      (bind "SUPER + B" (exec "firefox"))
      # hyprshot to satty
      (bind "SUPER + K" (exec "hyprshot --mode region --raw | satty --filename -"))
      (bind "SUPER + SHIFT + K" (exec "hyprshot --mode window --raw | satty --filename -"))
      # screen recording toggle
      (bind "SUPER + R" (exec "${record}"))

      # ---rofi extras---
      # window switcher
      # >>> CLAUDE CHANGED (2026-12-13): Quickshell launcher, windows mode >>>
      # claude: was  (bind "ALT + Tab" (exec "rofi -show window"))
      (bind "ALT + Tab" (exec (launcher "windows")))
      # <<< END CLAUDE CHANGED <<<
      # >>> CLAUDE CHANGED (2026-12-14): Quickshell launcher modes (quickshell/launcher/) >>>
      # The rofi scripts above (clipboard, wallpick, cheatsheet) are kept as a backup:
      # swap a "claude: was" line back in to return to rofi.
      # clipboard history
      # claude: was  (bind "SUPER + C" (exec "${clipboard}"))
      (bind "SUPER + C" (exec (launcher "clip")))
      # wallpaper picker
      # claude: was  (bind "SUPER + W" (exec "${wallpick}"))
      (bind "SUPER + W" (exec (launcher "wall")))
      # keybind cheat sheet
      # claude: was  (bind "SUPER + SHIFT + slash" (exec "${cheatsheet}"))
      (bind "SUPER + SHIFT + slash" (exec (launcher "keys")))
      # <<< END CLAUDE CHANGED <<<
      # calculator
      # >>> CLAUDE CHANGED (2026-12-13): Quickshell launcher, calc mode (qalc) >>>
      # claude: was  (bind "SUPER + equal" (exec "rofi -show calc -modi calc -no-show-match -no-sort"))
      (bind "SUPER + equal" (exec (launcher "calc")))
      # <<< END CLAUDE CHANGED <<<

      # ---session control---
      # log out of session (go back to display manager)
      (bind "SUPER + E" "hl.dsp.exit()")
      # lock screen
      # >>> CLAUDE CHANGED (2026-12-13): night/paper lock screen >>>
      # claude: was  (bind "SUPER + L" (exec "hyprlock"))
      (bind "SUPER + L" (exec "voronezh-lock"))
      # <<< END CLAUDE CHANGED <<<

      # ---mouse binds---
      # Move/resize windows with SUPER + LMB/RMB and dragging
      (bindf "SUPER + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
      (bindf "SUPER + mouse:273" "hl.dsp.window.resize()" { mouse = true; })

      # ---laptop function keys---
      (fnKey "XF86AudioRaiseVolume" "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+")
      (fnKey "XF86AudioLowerVolume" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
      (fnKey "XF86AudioMute" "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
      (fnKey "XF86AudioMicMute" "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
      (fnKey "XF86MonBrightnessUp" "brightnessctl -e4 -n2 set 5%+")
      (fnKey "XF86MonBrightnessDown" "brightnessctl -e4 -n2 set 5%-")

      # ---hardware media keys -- REQUIRES playerctl---
      (mediaKey "XF86AudioNext" "playerctl next")
      (mediaKey "XF86AudioPause" "playerctl play-pause")
      (mediaKey "XF86AudioPlay" "playerctl play-pause")
      (mediaKey "XF86AudioPrev" "playerctl previous")
    ]
    # ---workspaces---
    ++ workspaceBinds;
}
