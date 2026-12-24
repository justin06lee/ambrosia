// macOS 27.3 Golden Gate AirPods Automatic Ear Detection row — pixel-matched to
// AudioOptionsViewInEarDetection-view-190x21 in Dark & Light at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 190
    implicitHeight: 21
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool activeControls: true
    property bool checked: true

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#e3e3e3" : "#343434"
    readonly property color boxOff: dark ? "#403f3f" : "#ebebeb"
    readonly property color boxOn: activeControls ? "#017aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkColor: activeControls ? "#ffffff" : (dark ? "#e3e2e2" : "#212121")

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 21
        y: 2.5
        width: 16
        height: 16
        radius: 4.5
        color: root.checked ? root.boxOn : root.boxOff

        Canvas {
            id: earChk
            anchors.fill: parent
            visible: root.checked
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.checkColor
                ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8); ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { earChk.requestPaint() }
                function onCheckedChanged() { earChk.requestPaint() }
            }
        }
    }

    Text {
        x: 43
        y: 3
        width: 147
        height: 16
        text: "Automatic Ear Detection"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.checked = !root.checked
    }
}
