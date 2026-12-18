import QtQuick
import Ambrosia

// macOS 26 Reminders Custom Repeat Yearly Pane — pixel-matched to TTRMCustomRepeatYearsView-view-201x293 (201x293pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property bool onTheEnabled: false
    signal toggled(bool checked)

    width: 201
    height: 293
    implicitWidth: 201
    implicitHeight: 293
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Item {
        x: 0
        y: 269
        width: 100
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4.5
            color: root.onTheEnabled
                ? (root.dark ? "#3e3e3e" : "#d4d4d4")
                : (root.dark ? "#343434" : "#dedede")

            Canvas {
                id: yrCheck
                anchors.fill: parent
                visible: root.onTheEnabled
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = isDark ? "#dfdfdf" : "#232323"
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: "On the:"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#dfdfdf" : "#232323"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.onTheEnabled = !root.onTheEnabled
                root.toggled(root.onTheEnabled)
            }
        }
    }
}
