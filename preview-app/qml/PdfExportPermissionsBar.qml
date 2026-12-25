import QtQuick
import Ambrosia

// Preview Export as PDF Permissions accessory bar, pixel-matched to macOS 27.3
// Preview's PVPDFExportPrintingController.nib (387×64 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark

    implicitWidth: 387
    implicitHeight: 60
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    signal permissionsClicked()

    Rectangle {
        x: 140; y: 16; width: 107.5; height: 24; radius: 7
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: "Permissions..."
            color: root.dark ? "#e5e5e5" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.permissionsClicked()
        }
    }
}
