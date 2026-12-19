// macOS 26 CoreWLAN manual join Show password toggle row (CWManualJoinDialog_SL-view-450x18).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 18

    property bool isDark: Theme.dark
    property bool showPassword: true
    signal showPasswordToggled(bool visible)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 173; y: 1; width: 16; height: 16; radius: 4
        color: root.showPassword
            ? (root.isDark ? "#3e3e3e" : "#d4d4d4")
            : (root.isDark ? "#343434" : "#dedede")

        Canvas {
            id: chkCanvas
            anchors.fill: parent
            visible: root.showPassword
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e1e1e1" : "#202020"
                ctx.lineWidth = 1.75
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 195.5
        anchors.verticalCenter: parent.verticalCenter
        text: "Show password"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#dddddd" : "#262626"
        renderType: Text.QtRendering
    }

    MouseArea {
        x: 170; y: 0; width: 130; height: parent.height
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.showPassword = !root.showPassword
            root.showPasswordToggled(root.showPassword)
        }
    }
}
