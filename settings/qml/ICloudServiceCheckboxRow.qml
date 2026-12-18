// macOS 26 iCloud service toggle row (IACastleServiceRow-view-394x36).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 394
    implicitHeight: 36

    property bool isDark: Theme.dark
    property string serviceName: "Service Name"
    property bool checked: false
    signal toggled(bool checked)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        id: box
        x: 9
        y: 10
        width: 16
        height: 16
        radius: 4.5
        color: root.checked
               ? "#0a84ff"
               : (root.isDark ? "#292929" : "#e9e9e9")

        Canvas {
            id: checkCanvas
            anchors.fill: parent
            visible: root.checked
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2)
                ctx.lineTo(6.8, 11.0)
                ctx.lineTo(12.2, 5.0)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 76
        y: 10.5
        width: root.width - 84
        elide: Text.ElideRight
        text: root.serviceName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.isDark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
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
