import QtQuick
import Ambrosia

// macOS 27.3 Printer Web Page Footer Bar — pixel-matched to PKPrinterInfo-view-480x35-2 (480x35pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string buttonText: "Show Printer Web Page..."
    signal openWebPage()

    width: 480
    height: 35
    implicitWidth: 480
    implicitHeight: 35
    color: dark ? "#242222" : "#ffffff"

    Rectangle {
        x: 12
        y: 0
        width: 456
        height: 0.5
        color: root.dark ? "#3f3d3d" : "#e5e5e5"
    }

    Rectangle {
        id: webBtn
        x: 283.5
        y: 9
        width: 176.5
        height: 24
        radius: 6
        color: webMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            anchors.centerIn: parent
            text: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        MouseArea {
            id: webMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openWebPage()
        }
    }
}
