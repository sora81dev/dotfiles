// Steam-style low battery toast (bottom-right, slides up from the screen edge).
// Preview: qs -c battery ipc call battery test
// Also shows a "color copied" toast: qs -c battery ipc call color copied '#rrggbb'
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property string batteryPath: "/sys/class/power_supply/BAT0"
    // Notify once per threshold while discharging (reset when plugged in).
    readonly property var thresholds: [20, 10, 5]
    readonly property int criticalLevel: 10
    // Sound files are linked by nixos/home/programs/quickshell (xdg.dataFile).
    readonly property bool soundEnabled: true
    readonly property string soundDir: (Quickshell.env("XDG_DATA_HOME") || Quickshell.env("HOME") + "/.local/share") + "/quickshell-battery/sounds"
    // Muted while this file exists (toggled from waybar/script/battery-sound.sh).
    readonly property string muteFile: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/quickshell-battery/muted"

    property int capacity: 100
    property string status: "Unknown"
    property int lastNotified: 101

    property string toastTitle: ""
    property string toastBody: ""
    property bool toastCritical: false
    property string toastKind: "battery" // "battery" | "color"
    property color toastColor: "#000000"

    function evaluate(output) {
        const lines = output.trim().split("\n");
        if (lines.length < 2)
            return;
        capacity = parseInt(lines[0]);
        status = lines[1].trim();

        if (status !== "Discharging") {
            lastNotified = 101;
            return;
        }

        const hit = thresholds.filter(t => capacity <= t);
        if (hit.length === 0)
            return;
        const level = Math.min(...hit);
        if (level < lastNotified) {
            lastNotified = level;
            show(capacity);
        }
    }

    function show(cap) {
        toastKind = "battery";
        toastCritical = cap <= criticalLevel;
        toastTitle = toastCritical ? "バッテリー残量がわずかです" : "バッテリー残量が少なくなっています";
        toastBody = "残り " + cap + "%  ·  電源に接続してください";
        toast.open();
        if (soundEnabled)
            Quickshell.execDetached(["sh", "-c", '[ -e "$1" ] || exec pw-play "$2"', "sh", muteFile, soundDir + (toastCritical ? "/critical.oga" : "/warning.oga")]);
    }

    function showColor(hex) {
        const h = hex.replace("#", "");
        const r = parseInt(h.slice(0, 2), 16);
        const g = parseInt(h.slice(2, 4), 16);
        const b = parseInt(h.slice(4, 6), 16);
        toastKind = "color";
        toastCritical = false;
        toastColor = "#" + h;
        toastTitle = "カラーをコピーしました";
        toastBody = "#" + h.toUpperCase() + "  ·  rgb(" + r + ", " + g + ", " + b + ")";
        toast.open();
    }

    Process {
        id: poll
        command: ["cat", root.batteryPath + "/capacity", root.batteryPath + "/status"]
        stdout: StdioCollector {
            onStreamFinished: root.evaluate(this.text)
        }
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: poll.running = true
    }

    IpcHandler {
        target: "battery"

        function test(): void {
            root.show(root.capacity);
        }
        function check(): void {
            poll.running = true;
        }
    }

    IpcHandler {
        target: "color"

        function copied(hex: string): void {
            root.showColor(hex);
        }
    }

    PanelWindow {
        id: toast

        property bool shown: false
        readonly property int duration: root.toastKind === "color" ? 3000 : root.toastCritical ? 10000 : 6000

        function open() {
            shown = true;
            hideTimer.restart();
            progress.restart();
        }

        anchors {
            bottom: true
            right: true
        }
        margins.right: 16
        implicitWidth: 360
        implicitHeight: card.height + 16
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "battery-toast"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {
            item: card
        }

        // Keep the surface mapped until the slide-out animation finishes.
        visible: shown || card.y < height

        Timer {
            id: hideTimer
            interval: toast.duration
            onTriggered: toast.shown = false
        }

        Rectangle {
            id: card

            width: parent.width
            height: 84
            y: toast.shown ? 0 : toast.height
            radius: 3
            clip: true
            color: "#f8f8f8"
            border.width: 2
            border.color: root.toastKind === "color" ? "#555555" : root.toastCritical ? "#fc6a62" : "#efd44f"

            Behavior on y {
                NumberAnimation {
                    duration: 320
                    easing.type: Easing.OutCubic
                }
            }

            // Icon tile
            Rectangle {
                id: tile
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 56
                height: 56
                radius: 2
                color: "transparent"
                border.width: 1
                border.color: "#555555"

                // Picked color swatch
                Rectangle {
                    visible: root.toastKind === "color"
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: 1
                    color: root.toastColor
                }

                // Battery glyph
                Item {
                    visible: root.toastKind === "battery"
                    anchors.centerIn: parent
                    width: 34
                    height: 18

                    Rectangle {
                        id: body
                        width: 30
                        height: 18
                        radius: 3
                        color: "transparent"
                        border.width: 2
                        border.color: "#555555"

                        Rectangle {
                            x: 4
                            anchors.verticalCenter: parent.verticalCenter
                            height: parent.height - 8
                            width: Math.max(2, (parent.width - 8) * Math.min(root.capacity, 100) / 100)
                            radius: 1
                            color: "#555555"
                        }
                    }
                    Rectangle {
                        anchors.left: body.right
                        anchors.verticalCenter: body.verticalCenter
                        width: 3
                        height: 8
                        radius: 1
                        color: "#555555"
                    }
                }
            }

            Column {
                anchors.left: tile.right
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Text {
                    width: parent.width
                    text: root.toastTitle
                    color: "#222222"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    text: root.toastBody
                    color: "#555555"
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }

            // Remaining display time
            Rectangle {
                id: bar
                anchors.bottom: parent.bottom
                height: 2
                color: "#555555"
                opacity: 0.5

                NumberAnimation on width {
                    id: progress
                    running: false
                    from: card.width
                    to: 0
                    duration: toast.duration
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: toast.shown = false
                onEntered: {
                    hideTimer.stop();
                    progress.stop();
                    bar.width = card.width;
                }
                onExited: {
                    if (toast.shown)
                        toast.open();
                }
            }
        }
    }
}
