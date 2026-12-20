// macOS 27.3 Printer Info Show Printer Web Page row (PKPrinterInfo-view-480x35-2).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 35

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string buttonLabel: "Show Printer Web Page..."
    signal showWebPageClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 12
        y: 0
        width: 456
        height: 0.5
        color: root.dark ? "#474646" : "#eaeaea"
    }

    Rectangle {
        x: 283.5
        y: 9
        width: 176.5
        height: 24
        radius: 6
        color: webMa.pressed
               ? (root.dark ? "#4c4b4b" : "#dedede")
               : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: webMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showWebPageClicked()
        }
    }
}
