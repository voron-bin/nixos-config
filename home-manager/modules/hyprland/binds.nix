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

  # >>> CLAUDE REMOVED (2026-12-14): the rofi helper scripts clipboard, wallpickGrid,
  # wallpick and cheatsheet (SUPER+C / SUPER+W / SUPER+SHIFT+/). The launcher's
  # БУФЕР, ОБОИ and КЛАВИШИ modes (quickshell/launcher/LauncherTools.qml) do these now.
  # The old scripts are in git history (this file, before this commit).
  # <<< END CLAUDE REMOVED <<<

  # >>> CLAUDE ADDED (2026-12-13): open the Quickshell launcher (quickshell/launcher/Launcher.qml) >>>
  # -p must name the same folder the bar runs from, so ipc finds that instance.
  # ../quickshell gives the same store path as ./. in quickshell.nix (checked).
  launcher = mode: "${pkgs.quickshell}/bin/quickshell ipc -p ${../quickshell} call launcher toggle ${mode}";
  # <<< END CLAUDE ADDED <<<

  # Each helper returns one hl.bind(keys, dispatcher[, flags]) call
  # >>> CLAUDE CHANGED (2026-12-14): binds carry a description from `describe` below,
  # so the launcher's КЛАВИШИ list (hyprctl binds -j) can say what each key does.
  # claude: was  bind = keys: action: { _args = [ keys (mk action) ]; };
  # claude: was  bindf = keys: action: flags: { _args = [ keys (mk action) flags ]; };
  withDesc = keys: flags: flags // lib.optionalAttrs (describe ? ${keys}) { description = describe.${keys}; };
  bindf = keys: action: flags:
    let f = withDesc keys flags; in { _args = [ keys (mk action) ] ++ lib.optional (f != { }) f; };
  bind = keys: action: bindf keys action { };

  describe = {
    "SUPER + Q" = "Close window";
    "SUPER + V" = "Float / tile window";
    "SUPER + left" = "Focus left";
    "SUPER + right" = "Focus right";
    "SUPER + up" = "Focus up";
    "SUPER + down" = "Focus down";
    "SUPER + S" = "Show / hide scratch workspace (ВСП)";
    "SUPER + SHIFT + S" = "Move window to scratch workspace";
    "SUPER + mouse_down" = "Next workspace";
    "SUPER + mouse_up" = "Previous workspace";
    "SUPER + P" = "Pseudo-tile window";
    "SUPER + J" = "Toggle split direction";
    "SUPER + T" = "Terminal (kitty)";
    "SUPER + F" = "File manager (ranger)";
    "SUPER + space" = "Launcher: apps";
    "SUPER + B" = "Firefox";
    "SUPER + K" = "Screenshot region, edit in satty";
    "SUPER + SHIFT + K" = "Screenshot window, edit in satty";
    "SUPER + R" = "Start / stop screen recording";
    "ALT + Tab" = "Launcher: windows";
    "SUPER + C" = "Launcher: clipboard";
    "SUPER + W" = "Launcher: wallpapers";
    "SUPER + SHIFT + slash" = "Launcher: this key list";
    "SUPER + equal" = "Launcher: calculator";
    "SUPER + E" = "Log out";
    "SUPER + L" = "Lock screen";
    "SUPER + mouse:272" = "Drag window";
    "SUPER + mouse:273" = "Resize window";
    "XF86AudioRaiseVolume" = "Volume up";
    "XF86AudioLowerVolume" = "Volume down";
    "XF86AudioMute" = "Mute speakers";
    "XF86AudioMicMute" = "Mute microphone";
    "XF86MonBrightnessUp" = "Brightness up";
    "XF86MonBrightnessDown" = "Brightness down";
    "XF86AudioNext" = "Next track";
    "XF86AudioPause" = "Play / pause";
    "XF86AudioPlay" = "Play / pause";
    "XF86AudioPrev" = "Previous track";
  } // lib.listToAttrs (lib.concatMap (n:
    let key = toString (lib.mod n 10); in [
      { name = "SUPER + ${key}"; value = "Workspace ${toString n}"; }
      { name = "SUPER + SHIFT + ${key}"; value = "Move window to workspace ${toString n}"; }
    ]) (lib.range 1 10));
  # <<< END CLAUDE CHANGED <<<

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
      # (rofi and its scripts were removed on 2026-12-14; the "was" lines are kept as a record)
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
