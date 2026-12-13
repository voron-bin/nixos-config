// >>> CLAUDE ADDED (2026-12-13): Voronezh launcher, replaces rofi for the bound keys >>>
// This whole file was written by Claude. rofi and its config are left installed,
// so going back is a matter of restoring the "was" binds in hyprland/binds.nix.
//
// Opened from Hyprland with:  qs ipc -p <this folder> call launcher open <mode>
// Modes (Tab / Shift+Tab to switch):
//   apps    ПУСК   desktop entries, fuzzy search, most used first
//   windows ОКНА   open windows, Enter focuses one
//   calc    СЧЁТ   qalc evaluates the input, Enter copies the answer
//   ssh     SSH    Host lines from ~/.ssh/config, Enter opens kitty -e ssh <host>
// Keys: Up/Down or Ctrl+K/J move, Enter runs, Esc or a click outside closes.
// Needs: qalc (libqalculate, quickshell.nix) and wl-copy (wl-clipboard, hyprland/binds.nix).
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: lr

    property string fontFamily: "PxPlus IBM VGA 8x14"
    property int fontPixelSize: 16

    // Voronezh tokens from Theme.qml (night/paper)
    readonly property color cBase: Theme.base
    readonly property color cRaised: Theme.raised      // selected row
    readonly property color cText: Theme.ink
    readonly property color cMuted: Theme.muted
    readonly property color cBorder: Theme.line
    readonly property color cRust: Theme.rust
    readonly property color cRustText: Theme.rustText  // rust that has to be read
    readonly property color cShadow: Theme.shadow

    readonly property var modes: ["apps", "windows", "calc", "ssh"]
    readonly property var labels: ({ apps: "ПУСК", windows: "ОКНА", calc: "СЧЁТ", ssh: "SSH" })

    property bool shown: false
    property string mode: "apps"
    property string query: ""
    property int sel: 0
    property var screenObj: Quickshell.screens[0]

    function open(m) {
        mode = modes.includes(m) ? m : "apps";
        query = "";
        sel = 0;
        const mon = Hyprland.focusedMonitor;
        screenObj = Quickshell.screens.find(s => s.name === mon?.name) ?? Quickshell.screens[0];
        shown = true;
    }
    function close() { shown = false; }
    function cycle(d) {
        mode = modes[(modes.indexOf(mode) + d + modes.length) % modes.length];
        sel = 0;
    }

    IpcHandler {
        target: "launcher"
        function open(mode: string): void { lr.open(mode); }
        // same key again closes; another mode's key switches to that mode
        function toggle(mode: string): void { if (lr.shown && lr.mode === mode) lr.close(); else lr.open(mode); }
    }

    // ---- matching: prefix > word start > substring > in-order letters ----
    function score(text, q) {
        if (typeof text !== "string" || text === "") return -1;
        const t = text.toLowerCase();
        const i = t.indexOf(q);
        if (i === 0) return 100;
        if (i > 0) return (/[\s\-_.]/.test(t[i - 1]) ? 80 : 60) - i * 0.1;
        let p = 0, gaps = 0;
        for (const ch of q) {
            const n = t.indexOf(ch, p);
            if (n < 0) return -1;
            gaps += n - p;
            p = n + 1;
        }
        return 30 - gaps * 0.5;
    }
    function rank(items, keys) {
        const q = query.trim().toLowerCase();
        return items.map(it => {
            let s = q === "" ? 0 : -1;
            if (q !== "") for (const [k, w] of keys) {
                const v = it[k];
                // keywords arrive as a Qt string list, not a JS array: copy it with Array.from
                const vals = (v === undefined || v === null) ? [] : (typeof v === "string" ? [v] : Array.from(v));
                for (const x of vals) s = Math.max(s, score(String(x), q) * w);
            }
            return { it: it, s: s };
        }).filter(r => r.s >= 0)                     // no match, no row
          .map(r => ({ it: r.it, s: r.s + (r.it.uses ?? 0) * (q === "" ? 1 : 0.5) }))
          .sort((a, b) => b.s - a.s || a.it.title.localeCompare(b.it.title))
          .map(r => r.it);
    }

    // ---- launch counts, kept outside the Nix store so rebuilds don't reset them ----
    property var uses: ({})
    FileView {
        id: histFile
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state")
              + "/quickshell-launcher.json"
        printErrors: false
        onLoaded: { try { lr.uses = JSON.parse(text()); } catch (e) { lr.uses = {}; } }
    }
    function bump(id) {
        const u = Object.assign({}, uses);
        u[id] = (u[id] ?? 0) + 1;
        uses = u;
        histFile.setText(JSON.stringify(u));
    }

    // ---- SSH hosts ----
    FileView {
        id: sshFile
        path: Quickshell.env("HOME") + "/.ssh/config"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
    }
    readonly property var sshHosts: {
        const out = [];
        for (const line of sshFile.text().split("\n")) {
            const m = line.trim().match(/^host\s+(.+)$/i);
            if (m) for (const h of m[1].split(/\s+/))
                if (!/[*?!]/.test(h)) out.push(h);
        }
        return out;
    }

    // ---- calc ----
    property string calcOut: ""
    Process {
        id: qalc
        command: ["qalc", "-t", lr.query]
        stdout: StdioCollector { onStreamFinished: lr.calcOut = text.trim() }
    }
    Timer {
        id: calcDelay
        interval: 120
        onTriggered: {
            if (qalc.running) restart();              // still busy with the last input
            else if (lr.query.trim() !== "") qalc.running = true;
            else lr.calcOut = "";
        }
    }
    onQueryChanged: { sel = 0; if (mode === "calc") calcDelay.restart(); }
    onModeChanged: if (mode === "calc") calcDelay.restart()

    // ---- the rows for the current mode: { title, sub, run(), id, uses } ----
    readonly property var rows: {
        if (!shown) return [];
        if (mode === "apps") {
            return rank(DesktopEntries.applications.values.map(e => ({
                title: e.name, sub: e.genericName, keywords: e.keywords, id: e.id,
                uses: lr.uses[e.id] ?? 0,
                run: () => {
                    lr.bump(e.id);
                    if (e.runInTerminal)
                        Quickshell.execDetached(["kitty", "-e"].concat(e.command));
                    else
                        Quickshell.execDetached({ command: e.command, workingDirectory: e.workingDirectory });
                }
            })), [["title", 1], ["sub", 0.8], ["keywords", 0.7]]);
        }
        if (mode === "windows") {
            return rank(ToplevelManager.toplevels.values.map(t => ({
                title: t.title || t.appId, sub: t.appId, run: () => t.activate()
            })), [["title", 1], ["sub", 0.9]]);
        }
        if (mode === "ssh") {
            return rank(sshHosts.map(h => ({
                title: h, sub: "ssh", id: "ssh:" + h, uses: lr.uses["ssh:" + h] ?? 0,
                run: () => { lr.bump("ssh:" + h); Quickshell.execDetached(["kitty", "-e", "ssh", h]); }
            })), [["title", 1]]);
        }
        // calc
        if (calcOut === "") return [];
        return [{ title: "= " + calcOut, sub: "Enter: копировать",
                  run: () => Quickshell.execDetached(["wl-copy", "--", lr.calcOut]) }];
    }

    function activate(i) {
        const r = rows[i];
        if (!r) return;
        r.run();
        close();
    }

    component T: Text {
        color: lr.cText
        font.family: lr.fontFamily
        font.pixelSize: lr.fontPixelSize
        font.kerning: false
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    PanelWindow {
        screen: lr.screenObj
        visible: lr.shown
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-launcher"
        WlrLayershell.keyboardFocus: lr.shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        // click outside the box closes
        MouseArea { anchors.fill: parent; onClicked: lr.close() }

        // hard offset shadow (shadow-hard, 4px)
        Rectangle {
            x: box.x + 4; y: box.y + 4
            width: box.width; height: box.height
            color: lr.cShadow
        }

        Rectangle {
            id: box
            width: 720
            height: 512
            anchors.centerIn: parent
            color: lr.cBase
            border.width: 2              // same heavy frame as the bar and popups
            border.color: lr.cRust
            MouseArea { anchors.fill: parent }   // swallow clicks so they don't close

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // mode tabs: the current one in ink with a rust rule under it
                RowLayout {
                    spacing: 24
                    Repeater {
                        model: lr.modes
                        T {
                            required property string modelData
                            text: lr.labels[modelData]
                            color: lr.mode === modelData ? lr.cText : lr.cMuted
                            Rectangle {
                                anchors { left: parent.left; right: parent.right; top: parent.bottom; topMargin: 2 }
                                height: 2
                                color: lr.cRust
                                visible: lr.mode === parent.modelData
                            }
                            MouseArea { anchors.fill: parent; onClicked: { lr.mode = parent.modelData; input.forceActiveFocus(); } }
                        }
                    }
                }

                // input
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 40
                    color: Theme.sunken
                    border.width: 1
                    border.color: lr.cBorder
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 12
                        T { text: ">"; color: lr.cRustText }
                        TextInput {
                            id: input
                            Layout.fillWidth: true
                            onTextChanged: lr.query = text
                            color: lr.cText
                            selectionColor: lr.cRust
                            selectedTextColor: Theme.onAccent
                            font.family: lr.fontFamily
                            font.pixelSize: lr.fontPixelSize
                            renderType: Text.NativeRendering
                            focus: true
                            Connections {
                                target: lr
                                function onShownChanged() { if (lr.shown) input.forceActiveFocus(); }
                                function onQueryChanged() { if (input.text !== lr.query) input.text = lr.query; }
                            }
                            Keys.onPressed: e => {
                                const ctrl = e.modifiers & Qt.ControlModifier;
                                if (e.key === Qt.Key_Escape) lr.close();
                                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) lr.activate(lr.sel);
                                else if (e.key === Qt.Key_Down || (ctrl && e.key === Qt.Key_J))
                                    lr.sel = Math.min(lr.sel + 1, lr.rows.length - 1);
                                else if (e.key === Qt.Key_Up || (ctrl && e.key === Qt.Key_K))
                                    lr.sel = Math.max(lr.sel - 1, 0);
                                else if (e.key === Qt.Key_Tab) lr.cycle(1);
                                else if (e.key === Qt.Key_Backtab) lr.cycle(-1);
                                else return;
                                e.accepted = true;
                            }
                        }
                    }
                }

                // results
                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    model: lr.rows
                    currentIndex: lr.sel
                    onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
                    boundsBehavior: Flickable.StopAtBounds
                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        width: list.width
                        height: 40
                        color: index === lr.sel ? lr.cRaised : "transparent"
                        // selected row: 3px rust rule on the left (design system ListItem)
                        Rectangle { width: 3; height: parent.height; color: lr.cRust; visible: index === lr.sel }
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            anchors.rightMargin: 12
                            spacing: 16
                            T { text: modelData.title; Layout.fillWidth: true }
                            T { text: modelData.sub ?? ""; color: lr.cMuted; Layout.maximumWidth: 260 }
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: lr.sel = index
                            onClicked: lr.activate(index)
                        }
                    }
                }

                T {
                    visible: lr.rows.length === 0
                    text: lr.mode === "calc" ? "введите выражение"
                        : lr.mode === "ssh" && lr.sshHosts.length === 0 ? "нет Host в ~/.ssh/config"
                        : "ничего не найдено"
                    color: lr.cMuted
                }
            }
        }
    }
}
// <<< END CLAUDE ADDED <<<
