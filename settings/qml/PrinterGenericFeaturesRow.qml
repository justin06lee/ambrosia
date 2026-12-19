// macOS 26 Print Center Use Generic Printer Features toggle row (PrinterInfo-view-480x27).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 27

    property bool isDark: Theme.dark
    property bool checked: false
    signal toggled(bool checked)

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

    Text {
        x: 20
        y: 9.5
        text: "Use Generic Printer Features"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 424
        y: 9
        width: 36
        height: 16
        radius: 8
        color: root.checked
            ? "#246ef7"
            : (root.isDark ? "#343434" : "#dedede")

        Rectangle {
            x: root.checked ? 14 : 0.5
            y: 0.5
            width: 22
            height: 15
            radius: 7.5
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
