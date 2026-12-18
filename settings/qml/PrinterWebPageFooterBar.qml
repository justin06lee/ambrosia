import QtQuick
import Ambrosia

// macOS 26 Printer Web Page Footer Bar — pixel-matched to PKPrinterInfo-view-480x35-2 (480x35pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string buttonText: "Show Printer Web Page..."
    signal openWebPage()

    width: 480
    height: 35
    implicitWidth: 480
    implicitHeight: 35
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Rectangle {
        x: 20
        y: 0
        width: 440
        height: 0.5
        color: root.dark ? "#393939" : "#dddddd"
    }

    Rectangle {
        id: webBtn
        x: 283.5
        y: 9
        width: 176.5
        height: 24
        radius: 6
        color: webMa.pressed
            ? (root.dark ? "#444444" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            id: webMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.openWebPage()
        }
    }
}
