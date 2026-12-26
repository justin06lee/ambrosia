import QtQuick
import Ambrosia

// ImageKit Scan Results window, pixel-matched to macOS 27.3
// ImageKit.framework ScanResults.nib (574×186 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 574
    implicitHeight: 186
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool canClear: false

    signal clearClicked()

    readonly property color topBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color sepColor: dark ? "#404040" : "#e8e8e8"
    readonly property color btnBg: dark ? "#242222" : "#ffffff"
    readonly property color btnBorder: dark ? "#2f2d2d" : "#f2f2f2"
    readonly property color disInk: dark ? "#919191" : "#a0a0a0"

    // Scan results list area (0,0 574×160)
    Rectangle { x: 0; y: 0; width: 574; height: 160; color: root.topBg }
    Rectangle { x: 0; y: 158.5; width: 574; height: 1; color: root.sepColor }

    // Recessed Clear button (4,166 40×16)
    Rectangle {
        x: 4; y: 166; width: 40; height: 16; radius: 4
        color: root.btnBg; border.width: 1; border.color: root.btnBorder
        Text {
            anchors.centerIn: parent; text: "Clear"; color: root.disInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        }
        MouseArea { enabled: root.canClear; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.clearClicked() }
    }
}
