import QtQuick
import QtQuick.Effects
import Ambrosia
import Photos

// Library Permissions Repair progress sheet, pixel-matched to macOS 27.3 Photos'
// IPXLibraryRepairProgressController.nib (492×84 pt).
Item {
    id: sheet

    implicitWidth: 492
    implicitHeight: 84
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card

    property string statusText: "Repairing library permissions…"
    property real progress: 0.0

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackRim: dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: progress > 0 && activeControls
        ? "#017aff"
        : "#aaaaaa"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"

    function open() {
        statusText = "Repairing library permissions…";
        progress = 0.0;
        if (!matchNib)
            activeControls = true;
        visible = true;
        if (!matchNib) {
            progress = 0.15;
            Library.rescan();
            repairTimer.restart();
        }
    }

    function dismiss() {
        repairTimer.stop();
        closeTimer.stop();
        visible = false;
    }

    Timer {
        id: repairTimer
        interval: 180
        repeat: true
        onTriggered: {
            if (Library.scanning) {
                sheet.statusText = "Rescanning library photos and metadata…";
                sheet.progress = Math.min(0.85, sheet.progress + 0.12);
            } else if (sheet.progress < 0.9) {
                sheet.statusText = "Verifying library albums and thumbnails…";
                sheet.progress = Math.min(0.95, sheet.progress + 0.25);
            } else {
                sheet.statusText = "Library repair complete.";
                sheet.progress = 1.0;
                repairTimer.stop();
                closeTimer.restart();
            }
        }
    }
    Timer {
        id: closeTimer
        interval: 450
        repeat: false
        onTriggered: sheet.dismiss()
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        visible: !sheet.matchNib
        color: sheet.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: sheet.dark ? "#b0000000" : "#40000000"
        shadowBlur: 0.75
        shadowVerticalOffset: 10
        shadowHorizontalOffset: 0
        visible: !sheet.matchNib
    }

    Rectangle {
        id: card
        width: 492
        height: 84
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 13pt status label (NSTextField x=18 + 2pt = 20, y=20.5, w=452, h=16)
        Text {
            x: 20; y: 20.5; width: 452; height: 16
            text: sheet.matchNib ? "Repairing library permissions..." : sheet.statusText
            textFormat: Text.PlainText
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        // 8pt progress bar (x=20, y=50, w=452, h=8, nested 0.5pt rim)
        Rectangle {
            x: 20; y: 50; width: 452; height: 8; radius: 4
            color: sheet.trackRim
            clip: true
            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.trackFill
            }
            Rectangle {
                x: 0; y: 0
                width: Math.max(4, Math.round(parent.width * Math.max(0, Math.min(1, sheet.progress))))
                height: parent.height
                radius: 4
                color: sheet.barFill
            }
        }
    }

    Keys.onEscapePressed: dismiss()
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
