import QtQuick
import QtQuick.Effects
import Ambrosia
import Photos

// Library Permissions Repair progress sheet, pixel-matched to macOS 27.3 Photos'
// IPXLibraryRepairProgressController.nib (492×84 pt).
Item {
    id: sheet
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 492
    implicitHeight: 84
    property var window: null
    property bool dark: Theme.dark
    property bool activeControls: false
    property bool matchNib: false
    property alias cardItem: card

    property string statusText: qsTr("Rescanning Photos library…")
    property real progress: 0.0
    property bool running: false
    property bool failed: false

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackRim: dark ? "#454444" : "#e5e5e5"
    readonly property color barFill: failed
        ? (dark ? "#ff453a" : "#d70015")
        : (progress > 0 && activeControls ? "#017aff" : "#aaaaaa")
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPressed: dark ? "#4a4949" : "#dfdfdf"

    function open() {
        statusText = qsTr("Rescanning Photos library…");
        progress = 0.0;
        running = false;
        failed = false;
        if (!matchNib)
            activeControls = true;
        visible = true;
        if (!matchNib) {
            running = true;
            progress = 0.2;
            Library.rescan();
        }
    }

    function dismiss() {
        running = false;
        visible = false;
    }

    Connections {
        target: Library
        function onRescanFinished(ok, count, error) {
            if (!sheet.visible || !sheet.running || sheet.matchNib)
                return;
            sheet.running = false;
            sheet.failed = !ok;
            sheet.progress = ok ? 1.0 : 0.0;
            if (ok) {
                sheet.statusText = count === 1
                    ? "Library rescan complete (1 item)."
                    : ("Library rescan complete (" + count + " items).");
            } else {
                sheet.statusText = error && error !== ""
                    ? ("Library rescan failed: " + error)
                    : "Library rescan failed.";
            }
        }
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
        height: (!sheet.matchNib && !sheet.running) ? 116 : 84
        anchors.horizontalCenter: parent.horizontalCenter
        y: sheet.matchNib ? 0 : Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: sheet.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 13pt status label (NSTextField x=18 + 2pt = 20, y=20.5, w=452, h=16)
        Text {
            anchors.left: parent.left; anchors.leftMargin: 20; y: 20.5; width: 452; height: 16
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
            anchors.left: parent.left; anchors.leftMargin: 20; y: 50; width: 452; height: 8; radius: 4
            color: sheet.trackRim
            clip: true
            Rectangle {
                anchors.fill: parent
                anchors.margins: 0.5
                radius: 3.5
                color: sheet.trackFill
            }
            Rectangle {
                anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                width: sheet.progress > 0 ? Math.max(4, Math.round(parent.width * Math.max(0, Math.min(1, sheet.progress)))) : 0
                radius: 4
                color: sheet.barFill
            }
        }

        Rectangle {
            visible: !sheet.matchNib && !sheet.running
            anchors.left: parent.left; anchors.leftMargin: 400; y: 74; width: 72; height: 24; radius: 6
            color: doneMa.pressed ? sheet.btnPressed : sheet.btnFill
            Text {
                anchors.centerIn: parent
                text: qsTr("Done")
                color: sheet.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                id: doneMa
                anchors.fill: parent
                onClicked: sheet.dismiss()
            }
        }
    }

    FocusTrap {
        active: sheet.visible && !sheet.matchNib
        target: card
    }
    Keys.onEscapePressed: (event) => { if ((Window.window && Window.window.activeFocusItem && Window.window.activeFocusItem.inputMethodComposing)) { event.accepted = false; return; } dismiss(); }
    Shortcut {
        sequences: ["Esc", "Ctrl+.", "Meta+."]
        enabled: sheet.visible && !sheet.matchNib
        onActivated: sheet.dismiss()
    }

}
