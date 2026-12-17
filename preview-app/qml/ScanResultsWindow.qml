import QtQuick
import Ambrosia

// ImageKit Scan Results window, pixel-matched to macOS 26
// ImageKit.framework ScanResults.nib (574×186 pt).
Rectangle {
    id: root

    implicitWidth: 574
    implicitHeight: 186
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool canClear: false

    signal clearClicked()

    readonly property color topBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepColor: Theme.dark ? "#393939" : "#e5e5e5"
    readonly property color btnBg: Theme.dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color btnBorder: Theme.dark ? "#292929" : "#e9e9e9"
    readonly property color disInk: Theme.dark ? "#7a7a7a" : "#9c9c9c"

    // Scan results list area (0,0 574×160)
    Rectangle { x: 0; y: 0; width: 574; height: 160; color: root.topBg }
    Rectangle { x: 0; y: 158.5; width: 574; height: 1; color: root.sepColor }

    // Recessed Clear button (4,166 40×16)
    Rectangle {
        x: 4; y: 166; width: 40; height: 16; radius: 4
        color: root.btnBg; border.width: 1; border.color: root.btnBorder
        Text {
            anchors.centerIn: parent; text: "Clear"; color: root.disInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        }
        MouseArea { enabled: root.canClear; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.clearClicked() }
    }
}
