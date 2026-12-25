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
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 12
        y: 0
        width: 456
        height: 0.5
        color: root.dark ? "#393939" : "#dddddd"
    }

    Rectangle {
        x: 283.5
        y: 9
        width: 176.5
        height: 24
        radius: 6
        color: webMa.pressed
               ? (root.dark ? "#3e3e3e" : "#d4d4d4")
               : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: webMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showWebPageClicked()
        }
    }
}
