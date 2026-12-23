import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Wi-Fi Host Security Row — pixel-matched to CWHostAPDialog_SL (450x32pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Security:"
    property var options: ["None", "WPA2 Personal", "WPA3 Personal"]
    property int selectedIndex: -1
    signal securityChanged(int index)

    width: 450
    height: 32
    implicitWidth: 450
    implicitHeight: 32
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 110
        y: 10.5
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fafafa" : "#060606"
    }

    Rectangle {
        x: 172
        y: 4
        width: 258
        height: 24
        radius: 6
        color: secMa.pressed
            ? (root.dark ? "#464444" : "#dcdcdc")
            : (root.dark ? "#353333" : "#ebebeb")

        Text {
            visible: root.selectedIndex >= 0 && root.selectedIndex < root.options.length
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 28
            elide: Text.ElideRight
            text: visible ? root.options[root.selectedIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        Canvas {
            id: chevronCanvas
            x: 240
            y: 6.5
            width: 9
            height: 11
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.0)
                ctx.lineTo(4.5, 1.0)
                ctx.lineTo(7.5, 4.0)
                ctx.moveTo(1.5, 7.0)
                ctx.lineTo(4.5, 10.0)
                ctx.lineTo(7.5, 7.0)
                ctx.stroke()
            }
        }

        MouseArea {
            id: secMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.options.length > 0) {
                    root.selectedIndex = (root.selectedIndex + 1) % root.options.length
                    root.securityChanged(root.selectedIndex)
                }
            }
        }
    }
}
