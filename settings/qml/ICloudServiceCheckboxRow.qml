// macOS 27.3 iCloud service toggle row (AOSUI / IACastleServiceRow.nib, 394x36).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 394
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string serviceName: "Service Name"
    property bool checked: false
    property bool checkboxEnabled: false
    signal toggled(bool checked)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        id: box
        x: 9
        y: 10
        width: 16
        height: 16
        radius: 4.5
        color: root.checked
               ? Theme.accent.bg
               : (root.checkboxEnabled
                  ? (root.dark ? "#343434" : "#dedede")
                  : (root.dark ? "#292929" : "#e9e9e9"))

        Canvas {
            id: checkCanvas
            anchors.fill: parent
            visible: root.checked
            onVisibleChanged: if (visible) requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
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
        x: 76.5
        y: 9.5
        width: root.width - 84
        height: 17
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: root.serviceName
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.letterSpacing: Theme.trackingFor(14)
        font.weight: Font.Normal
        color: root.dark ? "#f5f5f5" : "#0d0d0d"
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
