// >>> CLAUDE ADDED (2026-12-13): the launcher modes that replace rofi's helpers >>>
// This whole file was written by Claude. Launcher.qml shows these as modes:
//   clip  БУФЕР    clipboard history (cliphist), Enter puts the entry back
//   wall  ОБОИ     ~/.wallpapers as a list with previews, Enter sets it (awww)
//   keys  КЛАВИШИ  Hyprland key binds, read live from `hyprctl binds -j`
// Each list is refreshed when its mode is opened. The rofi versions of these
// were removed on 2026-12-14 (git history has them).
// Needs: cliphist, wl-copy, awww, hyprctl in PATH.
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: tools

    property var clipRows: []
    property var wallRows: []
    property var keyRows: []

    function refresh(mode) {
        if (mode === "clip") clipProc.running = true;
        else if (mode === "wall") wallProc.running = true;
        else if (mode === "keys") keysProc.running = true;
    }

    // ---- clipboard: "id<TAB>preview" per line, newest first ----
    Process {
        id: clipProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: tools.clipRows = text.split("\n").filter(l => l !== "").map(l => {
                const tab = l.indexOf("\t");
                return {
                    title: (tab >= 0 ? l.slice(tab + 1) : l).replace(/\s+/g, " ").slice(0, 200),
                    sub: "",
                    run: () => Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | cliphist decode | wl-copy', "sh", l])
                };
            })
        }
    }

    // ---- wallpapers: image files in ~/.wallpapers, sorted by name ----
    Process {
        id: wallProc
        command: ["sh", "-c", 'find -L "$HOME/.wallpapers" -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \\) | sort']
        stdout: StdioCollector {
            onStreamFinished: tools.wallRows = text.split("\n").filter(l => l !== "").map(p => ({
                title: p.slice(p.lastIndexOf("/") + 1),
                sub: "",
                image: "file://" + p,
                run: () => Quickshell.execDetached(["awww", "img", p, "--transition-type", "none"])
            }))
        }
    }

    // ---- key binds: same text as the old rofi cheat sheet ----
    function mods(m) {
        return ((m & 64) ? "SUPER + " : "") + ((m & 8) ? "ALT + " : "")
             + ((m & 4) ? "CTRL + " : "") + ((m & 1) ? "SHIFT + " : "");
    }
    // CLAUDE ADDED (2026-12-14): names people use for the odd ones
    readonly property var keyNames: ({
        "mouse:272": "Left mouse", "mouse:273": "Right mouse", "mouse:274": "Middle mouse",
        "mouse_down": "Wheel down", "mouse_up": "Wheel up",
        "slash": "/", "equal": "=", "minus": "-", "space": "Space", "Tab": "Tab",
        "left": "Left", "right": "Right", "up": "Up", "down": "Down"
    })
    function keyName(k) {
        if (keyNames[k] !== undefined) return keyNames[k];
        if (k.startsWith("XF86")) return k.slice(4).replace(/([a-z])([A-Z])/g, "$1 $2") + " key";
        return k.length === 1 ? k.toUpperCase() : k;
    }
    Process {
        id: keysProc
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                let list = [];
                try { list = JSON.parse(text); } catch (e) { list = []; }
                // CLAUDE CHANGED (2026-12-14): readable key names, and the bind's description
                // (set in hyprland/binds.nix) instead of the raw dispatcher.
                // claude: was  title: mods + b.key, sub: dispatcher + " " + arg
                tools.keyRows = list.map(b => ({
                    title: tools.mods(b.modmask ?? 0) + tools.keyName(b.key ?? ""),
                    sub: b.has_description ? b.description : ((b.dispatcher ?? "") + " " + (b.arg ?? "")).trim(),
                    run: () => {}
                }));
            }
        }
    }
}
// <<< END CLAUDE ADDED <<<
