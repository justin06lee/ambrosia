// macOS 27.3 Print Center Use Generic Printer Features toggle row (PrinterInfo-view-480x27).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 27

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property bool checked: false
    signal toggled(bool checked)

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

    Text {
        x: 20
        y: 9.5
        text: "Use Generic Printer Features"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 424
        y: 9
        width: 36
        height: 16
        radius: 8
        color: root.checked
            ? "#017aff"
            : (root.dark ? "#343434" : "#dedede")

        Rectangle {
            x: root.checked ? 13.5 : 1.5
            y: 1.5
            width: 21
            height: 13
            radius: 6.5
            color: "#ffffff"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.checked = !root.checked
                root.toggled(root.checked)
            }
        }
    }
}
