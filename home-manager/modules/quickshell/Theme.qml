// >>> CLAUDE ADDED (2026-12-13): Voronezh night/paper theme for the whole shell >>>
// This whole file was written by Claude. Every .qml file in this folder reads its
// colours from here (Theme.ink, Theme.rust, ...), so a switch recolours everything.
//
// Night (dark) from 17:00, paper (light) from 05:00. Clicking the ДЕНЬ/НОЧЬ label in
// the bar switches and locks the mode (shown as [НОЧЬ]); right-click goes back to auto.
// Colour values are the design system tokens (tokens.json, night and paper).
pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io   // CLAUDE ADDED (2026-12-14): FileView for the saved lock

Singleton {
    id: theme

    readonly property int lightHour: 5      // 05:00 -> paper
    readonly property int darkHour: 17      // 17:00 -> night

    function scheduledDark(d) {
        const h = d.getHours();
        return h >= darkHour || h < lightHour;
    }

    property bool dark: scheduledDark(new Date())
    // >>> CLAUDE CHANGED (2026-12-14): fixes a manual choice flipping back within a
    // minute (lastScheduled was bound to `dark`, so a toggle moved it too), and adds a
    // lock. Clicking the bar label switches AND locks the mode; right-click unlocks
    // and returns to the 05:00 / 17:00 schedule. The lock survives restarts
    // ($XDG_STATE_HOME/voronezh/lock holds "night", "paper" or nothing).
    // claude: was  property bool lastScheduled: dark
    // claude: was  function toggle() { dark = !dark; }
    property bool lastScheduled: scheduledDark(new Date())
    property string locked: ""          // "" = follow the schedule
    function toggle() {
        locked = dark ? "paper" : "night";
        dark = locked === "night";
        lockFile.setText(locked + "\n");
    }
    function unlock() {
        locked = "";
        lockFile.setText("");
        lastScheduled = scheduledDark(new Date());
        dark = lastScheduled;
    }
    FileView {
        id: lockFile
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state")
              + "/voronezh/lock"
        printErrors: false
        onLoaded: {
            const t = text().trim();
            if (t === "night" || t === "paper") {
                theme.locked = t;
                theme.dark = t === "night";
            }
        }
    }
    // <<< END CLAUDE CHANGED <<<

    // Tell the rest of the desktop (kitty, nvim, starship, btop, Firefox, Hyprland,
    // hyprlock) through voronezh-theme, see voronezh-theme.nix.
    function applyDesktop() { Quickshell.execDetached(["voronezh-theme", dark ? "night" : "paper"]); }
    onDarkChanged: applyDesktop()
    Component.onCompleted: applyDesktop()
    // a Hyprland config reload puts the night colours back; re-apply after one
    Connections {
        target: Hyprland
        function onRawEvent(event) { if (event.name === "configreloaded") theme.applyDesktop(); }
    }

    SystemClock {
        id: clk
        precision: SystemClock.Minutes
        onDateChanged: {
            const s = theme.scheduledDark(clk.date);
            if (s !== theme.lastScheduled) {    // crossed 05:00 or 17:00
                theme.lastScheduled = s;
                if (theme.locked === "") theme.dark = s;   // CLAUDE CHANGED (2026-12-14): a lock holds; was unconditional
            }
        }
    }

    // ---- tokens: night : paper ----
    readonly property color base:       dark ? "#1C1917" : "#EDE3C8"   // bg-ground
    readonly property color surface:    dark ? "#262320" : "#F5EEDB"   // bg-surface
    readonly property color raised:     dark ? "#2F2B27" : "#FBF7EC"   // bg-raised
    readonly property color sunken:     dark ? "#141210" : "#EDE3C8"   // bg-sunken
    readonly property color line:       dark ? "#3D3833" : "#CDC4B2"   // line
    readonly property color lineStrong: dark ? "#6E757B" : "#6B7278"   // line-strong, frames
    readonly property color ink:        dark ? "#D6CFC2" : "#1C1917"   // text
    readonly property color muted:      dark ? "#979285" : "#696459"   // ink-muted, readable
    readonly property color faint:      dark ? "#7A7568" : "#8A8477"   // ink-faint, decorative only
    readonly property color rust:       "#A84826"                       // fills, rules, frames
    readonly property color rustText:   dark ? "#D97855" : "#A74726"   // rust used as text
    readonly property color warn:       dark ? "#B89650" : "#715B2E"   // ochre(-text)
    readonly property color alert:      "#C8302E"                       // fills, frames
    readonly property color alertText:  dark ? "#DE7270" : "#BD2D2C"   // alert used as text
    readonly property color onAccent:   "#F4EEE4"                       // text on rust / alert fills
    readonly property color shadow:     dark ? "#000000" : "#1C1917"   // shadow-ink
    readonly property color hover:      dark ? "#33D6CFC2" : "#1F1C1917" // ink at 20% / 12%
}
// <<< END CLAUDE ADDED <<<
