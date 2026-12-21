import QtQuick
import Ambrosia

// QuickTime Player background export/processing jobs window, pixel-matched to
// macOS 27.3 QuickTime Player.app's MGJobProcessingWindow.nib (407×295 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string statusText: "<<Do not localize>>"
    signal clearClicked()

    implicitWidth: 407
    implicitHeight: 295
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color listFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color clearFill: dark ? "#2f2d2d" : "#f2f2f2"
    readonly property color clearPressed: dark ? "#3f3d3d" : "#e2e2e2"
    readonly property color clearInk: dark ? "#9a9999" : "#6c6c6c"
    readonly property color statusInk: dark ? "#fbfbfb" : "#242424"

    // Job list canvas (0, 0, 407×271)
    Rectangle {
        x: 0; y: 0; width: parent.width; height: 271
        color: root.listFill
    }

    // Recessed Clear pill button (8, 278, 60×14, r=5)
    Rectangle {
        x: 8; y: 278; width: 60; height: 14; radius: 5
        color: clrMa.pressed ? root.clearPressed : root.clearFill
        Text {
            anchors.centerIn: parent
            text: "Clear"
            color: root.clearInk
            font.family: Theme.uiFont; font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { id: clrMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.clearClicked() }
    }

    // Centered 11pt status caption (142.5, 278, 122×14)
    Text {
        x: 100; y: 278; width: parent.width - 200; height: 14
        text: root.statusText
        color: root.statusInk
        font.family: Theme.uiFont; font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
}
