import QtQuick
import Ambrosia

// Preview Export as PDF Permissions accessory bar, pixel-matched to macOS 26
// Preview's PVPDFExportPrintingController.nib (387×60 pt).
Rectangle {
    id: root

    implicitWidth: 387
    implicitHeight: 60
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal permissionsClicked()

    Rectangle {
        x: 140; y: 16; width: 107.5; height: 24; radius: 6
        color: Theme.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Permissions…"
            color: Theme.dark ? "#e6e6e6" : "#222222"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.permissionsClicked()
        }
    }
}
