import QtQuick
import QtQuick.Effects
import Ambrosia

// Apply Privileges to Enclosed Items progress sheet, pixel-matched to
// macOS 26 Finder's InfoWindowApplyToWindow.nib (424×60 pt).
Item {
    id: sheet

    property var window: null
    property bool activeControls: true
    property bool matchNib: false
    property alias cardItem: card

    property string folderName: "^0"
    property real progress: 0.0

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color trackFill: Theme.dark ? "#303030" : "#dedede"
    readonly property color trackRim: Theme.dark ? "#383838" : "#cecece"
    readonly property color barFill: activeControls
        ? (Theme.dark ? "#067eff" : "#0078f9")
        : "#aaaaaa"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"

    function open(name) {
        folderName = name || "Folder";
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
        width: 424
        height: 60
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(24, Math.round((parent.height - height) / 2))
        radius: sheet.matchNib ? 0 : 12
        color: sheet.ground
        border.width: sheet.matchNib ? 0 : 1
        border.color: Theme.dark ? "#3b3b3b" : "#d0d0d0"
        clip: true

        // 11pt status text (NSTextField x=55 + 2pt = 57, y=6, w=348, h=14)
        Text {
            x: 57; y: 6; width: 348; height: 14
            text: "Applying privileges to “" + sheet.folderName + "”"
            color: sheet.labelInk
            font.family: Theme.uiFont; font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight
        }

        // Tahoe small 6pt progress bar (x=57, y=33, w=348, h=6, radius=3)
        Rectangle {
            x: 57; y: 33; width: 348; height: 6; radius: 3
            color: sheet.trackFill; border.width: 0.5; border.color: sheet.trackRim
            Item {
                x: 0; y: 0
                width: Math.max(3, Math.round(parent.width * Math.max(0, Math.min(1, sheet.progress))))
                height: parent.height
                clip: true
                Rectangle {
                    width: Math.max(parent.height, parent.width)
                    height: parent.height
                    radius: 3
                    color: sheet.barFill
                }
            }
        }
    }

    Keys.onEscapePressed: dismiss()
}
