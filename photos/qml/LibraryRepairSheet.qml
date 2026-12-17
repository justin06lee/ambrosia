import QtQuick
import QtQuick.Effects
import Ambrosia

// Library Permissions Repair progress sheet, pixel-matched to macOS 26 Photos'
// IPXLibraryRepairProgressController.nib (492×84 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string statusText: "Repairing library permissions…"
    property real progress: 0.0

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color trackFill: Theme.dark ? "#303030" : "#dedede"
    readonly property color trackRim: Theme.dark ? "#383838" : "#cecece"
    readonly property color barFill: activeControls
        ? (Theme.dark ? "#067eff" : "#0078f9")
        : "#aaaaaa"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"

    function open() {
        progress = 0.0;
        visible = true;
    }

    function dismiss() {
        visible = false;
    }

    visible: false
    z: 96

    Rectangle {
        anchors.fill: parent
        color: Theme.dark ? "#66000000" : "#33000000"
        MouseArea { anchors.fill: parent; onClicked: {} }
    }

    MultiEffect {
        source: card
        anchors.fill: card
        shadowEnabled: true
        shadowColor: Theme.dark ? "#b0000000" : "#40000000"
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
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 13pt status label (NSTextField x=18 + 2pt = 20, y=20, w=452, h=16)
        Text {
            x: 20; y: 20; width: 452; height: 16
            text: sheet.statusText
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        // Tahoe 8pt progress bar (x=20, y=50, w=452, h=8, radius=4)
        Rectangle {
            x: 20; y: 50; width: 452; height: 8; radius: 4
            color: sheet.trackFill; border.width: 0.5; border.color: sheet.trackRim
            Item {
                x: 0; y: 0
                width: Math.max(4, Math.round(parent.width * Math.max(0, Math.min(1, sheet.progress))))
                height: parent.height
                clip: true
                Rectangle {
                    width: Math.max(parent.height, parent.width)
                    height: parent.height
                    radius: 4
                    color: sheet.barFill
                }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
