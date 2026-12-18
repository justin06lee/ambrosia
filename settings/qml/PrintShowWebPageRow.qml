// macOS 26 Printer Info Show Printer Web Page row (PKPrinterInfo-view-480x35-2).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 35

    property bool isDark: Theme.dark
    property string buttonLabel: "Show Printer Web Page..."
    signal showWebPageClicked()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 20
        y: 0
        width: 440
        height: 0.5
        color: root.isDark ? "#393939" : "#dddddd"
    }

    Rectangle {
        x: 283.5
        y: 9
        width: 176.5
        height: 24
        radius: 6
        color: webMa.pressed
               ? (root.isDark ? "#3c3c3c" : "#d6d6d6")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            color: root.isDark ? "#dfdfdf" : "#232323"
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
