// macOS 26 Wi-Fi Add Profile "Show password" checkbox row (CWAddProfileDialog-view-450x18).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 18

    property bool isDark: Theme.dark
    property bool showPassword: true
    signal toggled(bool checked)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Item {
        x: 173; y: 1; width: 140; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.showPassword
                   ? (root.isDark ? "#3e3e3e" : "#d4d4d4")
                   : (root.isDark ? "#343434" : "#dedede")

            Canvas {
                id: showChk
                anchors.fill: parent
                visible: root.showPassword
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#e1e1e1" : "#202020"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 5.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5; anchors.verticalCenter: parent.verticalCenter
            text: "Show password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.showPassword = !root.showPassword
                root.toggled(root.showPassword)
            }
        }
    }
}
