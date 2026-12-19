// macOS 26 Print Center Find Printer action row (PrinterInfo-view-480x35).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 35

    property bool isDark: Theme.dark
    signal findPrinterClicked()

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
        x: 366
        y: 9
        width: 94
        height: 24
        radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Find Printer"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.findPrinterClicked()
        }
    }
}
