import QtQuick
import Ambrosia

// Disc Burn Progress sheet, pixel-matched to macOS 26
// DiscRecordingUI.framework SimpleBurnProgress.nib (428×139 pt).
Rectangle {
    id: root

    implicitWidth: 428
    implicitHeight: 139
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string descriptionText: "Burn Description - do not localize"
    property string statusText: "Status Text - do not localize"
    property real progress: 0.0

    signal stopClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color trackFill: Theme.dark ? "#303030" : "#e8e8e8"
    readonly property color trackBorder: Theme.dark ? "#383838" : "#d8d8d8"

    Text {
        x: 101; y: 15; width: 308; height: 16
        text: root.descriptionText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 100; y: 64; width: 308; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5; border.color: root.trackBorder
        clip: true
        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(308, Math.round(308 * root.progress)))
            height: 8; radius: 4; color: "#aaaaaa"
        }
    }

    Text {
        x: 101; y: 101; width: 230; height: 14
        text: root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 338; y: 95; width: 70; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Stop"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.stopClicked() }
    }
}
