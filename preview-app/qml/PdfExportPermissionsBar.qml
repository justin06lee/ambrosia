import QtQuick
import Ambrosia

// Preview Export as PDF Permissions accessory bar, pixel-matched to macOS 27.3
// Preview's PVPDFExportPrintingController.nib (387×64 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark

    implicitWidth: 387
    implicitHeight: 64
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    signal permissionsClicked()

    Rectangle {
        x: 140; y: 20; width: 107.5; height: 24; radius: 7
        color: root.dark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Permissions..."
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.permissionsClicked()
        }
    }
}
