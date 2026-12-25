// macOS 27.3 Print Center Find Printer action row (PrinterInfo-view-480x35).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 35

    property bool dark: Theme.dark
    property alias isDark: root.dark
    signal findPrinterClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 12
        y: 0
        width: 456
        height: 0.5
        color: root.dark ? "#353535" : "#dddddd"
    }

    Rectangle {
        x: 366
        y: 9
        width: 94
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: "Find Printer"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.findPrinterClicked()
        }
    }
}
