// macOS 27.3 Golden Gate Beats/AirPods Automatically Answer Calls row — pixel-matched to
// AudioOptionsViewMagneticEarbudsControl-view-190x16 in Dark & Light at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 190
    implicitHeight: 16
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool checked: true

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#e5e5e5" : "#262626"
    readonly property color boxOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color boxOn: dark ? "#0d7eff" : "#0078fb"
    readonly property color checkColor: "#ffffff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 0
        y: 0
        width: 16
        height: 16
        radius: 4
        color: root.checked ? root.boxOn : root.boxOff

        Canvas {
            id: ansChk
            anchors.fill: parent
            visible: root.checked
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.checkColor
                ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { ansChk.requestPaint() }
                function onCheckedChanged() { ansChk.requestPaint() }
            }
        }
    }

    Text {
        x: 22
        y: 0
        width: 168
        height: 16
        text: "Automatically Answer Calls"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.checked = !root.checked
    }
}
