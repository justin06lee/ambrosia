// macOS 26 Beats/AirPods Automatically Answer Calls row — pixel-matched to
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

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelColor: dark ? "#e1e1e1" : "#212121"
    readonly property color boxOff: dark ? "#343434" : "#dedede"
    readonly property color boxOn: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkColor: dark ? "#e1e1e1" : "#202020"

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
