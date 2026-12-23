import QtQuick
import Ambrosia

// macOS 27.3 Reminders Custom Repeat Yearly Pane — pixel-matched to TTRMCustomRepeatYearsView-view-201x293 (201x293pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property bool onTheEnabled: false
    signal toggled(bool checked)

    width: 201
    height: 293
    implicitWidth: 201
    implicitHeight: 293
    color: dark ? "#242222" : "#ffffff"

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
                ? (root.dark ? "#434141" : "#dbdbdb")
                : (root.dark ? "#393838" : "#e6e6e6")

            Canvas {
                id: yrCheck
                anchors.fill: parent
                visible: root.onTheEnabled
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = isDark ? "#e3e2e2" : "#212121"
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
            color: root.dark ? "#e0e0e0" : "#242424"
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
