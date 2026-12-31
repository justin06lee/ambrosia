// macOS 27.3 Printer Info "Show Printer Web Page..." action row (PrinterInfo-view-480x35-2).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 35

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool embedded: false
    property string buttonLabel: "Show Printer Web Page..."
    signal openPrinterWebPageRequested()

    Rectangle {
        anchors.fill: parent
        color: root.embedded ? "transparent" : (root.dark ? "#1e1e1e" : "#f6f6f6")
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 12
        y: 0
        width: 456
        height: 0.5
        color: root.dark ? "#353535" : "#dddddd"
    }

    Rectangle {
        anchors.left: parent.left; anchors.leftMargin: 283.5
        y: 9
        width: 176.5
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"
        opacity: root.enabled ? 1.0 : 0.42

        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.NativeRendering
        }

        MouseArea {
            objectName: "printerWebPageBtn"
            anchors.fill: parent
            enabled: root.enabled
            cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.openPrinterWebPageRequested()
        }
    }
}
