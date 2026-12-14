import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth

// Bluetooth drop-down, loaded through a Loader inside a popup in shell.qml.
// Own file so a Quickshell build without the Bluetooth module only loses this panel.
//   click a device  -> connect / disconnect (unpaired devices are paired + trusted first)
//   right-click     -> forget a paired device
Item {
    id: bp

    property string fontFamily: "PxPlus IBM VGA 8x14"
    property int fontPixelSize: 14

    // same palette as the bar
    // >>> CLAUDE CHANGED (2026-12-13): colours come from Theme.qml (night/paper) >>>
    // claude: was cBase "#1C1917", cText "#D6CFC2", cMuted "#979285" (before that "#7A7568"),
    //         cBorder "#3D3833", cRust "#A84826", cHover "#33D6CFC2" (the night values)
    readonly property color cBase: Theme.base
    readonly property color cText: Theme.ink
    readonly property color cMuted: Theme.muted
    readonly property color cBorder: Theme.lineStrong   // chip frame (line-strong)
    readonly property color cRust: Theme.rust           // frames and fills
    readonly property color cRustText: Theme.rustText   // rust used as text
    readonly property color cOnAccent: Theme.onAccent   // text on a rust fill
    readonly property color cHover: Theme.hover
    // <<< END CLAUDE CHANGED <<<

    readonly property var adapter: Bluetooth.defaultAdapter

    component T: Text {
        color: bp.cText
        font.family: bp.fontFamily
        font.pixelSize: bp.fontPixelSize
        font.kerning: false
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    component Btn: Rectangle {
        id: b
        property string label
        property bool active: false
        property bool flash: false
        signal activated()
        implicitWidth: bl.implicitWidth + 28
        implicitHeight: bl.implicitHeight + 12
        // >>> CLAUDE CHANGED (2026-12-14): solid face with a 3px hard shadow; a press moves
        // the button onto its shadow. claude: was  ... (bm.containsMouse ? bp.cHover : "transparent")
        color: (bm.pressed || b.flash) ? bp.cRust : (bm.containsMouse ? Theme.raised : Theme.surface)
        transform: Translate { x: bm.pressed ? 3 : 0; y: bm.pressed ? 3 : 0 }
        Rectangle { x: 3; y: 3; z: -1; width: parent.width; height: parent.height; color: Theme.shadow; visible: !bm.pressed }
        // <<< END CLAUDE CHANGED <<<
        border.width: 1
        border.color: b.active ? bp.cRust : (bm.containsMouse ? bp.cMuted : bp.cBorder)
        Timer { id: ft; interval: 180; onTriggered: b.flash = false }
        T {
            id: bl
            anchors.centerIn: parent
            text: b.label
            color: (bm.pressed || b.flash) ? bp.cOnAccent : (b.active ? bp.cRustText : bp.cText)   // CLAUDE CHANGED (2026-12-13): was cBase / cRust
        }
        MouseArea {
            id: bm
            anchors.fill: parent
            hoverEnabled: true
            onClicked: { b.flash = true; ft.restart(); b.activated(); }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        T { text: "BLUETOOTH"; color: bp.cRustText }   // CLAUDE CHANGED: was cRust

        // no adapter (no hardware, or hardware.bluetooth.enable is off)
        T {
            visible: bp.adapter === null || bp.adapter === undefined
            text: "НЕТ АДАПТЕРА"
            color: bp.cMuted
        }

        RowLayout {
            visible: bp.adapter !== null && bp.adapter !== undefined
            Layout.fillWidth: true
            spacing: 8

            Btn {
                label: "BT " + (bp.adapter?.enabled ? "ВКЛ" : "ВЫКЛ")
                active: bp.adapter?.enabled ?? false
                onActivated: { if (bp.adapter) bp.adapter.enabled = !bp.adapter.enabled; }
            }
            Btn {
                label: bp.adapter?.discovering ? "СТОП" : "ПОИСК"
                active: bp.adapter?.discovering ?? false
                onActivated: {
                    if (bp.adapter && bp.adapter.enabled)
                        bp.adapter.discovering = !bp.adapter.discovering;
                }
            }
            Item { Layout.fillWidth: true }
            T {
                text: bp.adapter?.discovering ? "ПОИСК..." : ""
                color: bp.cMuted
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Theme.line }   // CLAUDE CHANGED (2026-12-13): separator stays the quiet line; was bp.cBorder

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 2
            model: Bluetooth.devices

            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property var d: modelData
                // paired / connected devices always; nearby unpaired ones only while scanning
                readonly property bool shown: d.connected || d.paired || d.bonded
                                              || (bp.adapter?.discovering ?? false)
                property bool wantConnect: false

                visible: shown
                width: list.width - 2   // CLAUDE CHANGED (2026-12-14): room for the shadow; was list.width
                height: shown ? 34 : 0
                // >>> CLAUDE CHANGED (2026-12-14): hovered or connected row = raised, 2px hard shadow.
                // claude: was  color: rowMa.containsMouse ? bp.cHover : "transparent"
                color: (rowMa.containsMouse || d.connected) ? Theme.raised : "transparent"
                Rectangle { x: 2; y: 2; z: -1; width: parent.width; height: parent.height; color: Theme.shadow; visible: rowMa.containsMouse || d.connected }
                // <<< END CLAUDE CHANGED <<<
                border.width: 1
                border.color: d.connected ? bp.cRust : (rowMa.containsMouse ? bp.cMuted : "transparent")

                // after pairing succeeds, trust it and connect
                Connections {
                    target: row.d
                    function onPairedChanged() {
                        if (row.wantConnect && row.d.paired) {
                            row.d.trusted = true;
                            row.d.connect();
                            row.wantConnect = false;
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 12

                    T {
                        Layout.fillWidth: true
                        text: row.d.name && row.d.name !== "" ? row.d.name : row.d.address
                        elide: Text.ElideRight
                        color: row.d.connected ? bp.cRustText : bp.cText   // CLAUDE CHANGED: was cRust
                    }
                    T {
                        visible: row.d.batteryAvailable
                        text: Math.round(row.d.battery * 100) + "%"
                        color: bp.cMuted
                    }
                    T {
                        text: row.d.connected ? "ПОДКЛ"
                            : (row.d.state === BluetoothDeviceState.Connecting ? "..."
                            : (row.d.paired || row.d.bonded ? "СОПР" : "НОВОЕ"))
                        color: row.d.connected ? bp.cRustText : bp.cMuted   // CLAUDE CHANGED: was cRust
                    }
                }

                MouseArea {
                    id: rowMa
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            if (row.d.paired || row.d.bonded) row.d.forget();
                            return;
                        }
                        if (row.d.connected) {
                            row.d.disconnect();
                        } else if (row.d.paired || row.d.bonded) {
                            row.d.connect();
                        } else {
                            row.wantConnect = true;
                            row.d.pair();
                        }
                    }
                }
            }
        }

        T {
            text: "ЛКМ подключить · ПКМ забыть"
            color: bp.cMuted
        }
    }
}
