import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate SystemUIServer.app/EjectFailed.nib (420x131).
Item {
    id: root
    implicitWidth: 420
    implicitHeight: 131
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string messageText: ""
    property string okText: "OK"
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: iconCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder + circular alias arrow emblem
    Canvas {
        id: iconCanvas
        x: 24; y: 16; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var tabGrad = ctx.createLinearGradient(0, 8, 0, 22)
            tabGrad.addColorStop(0, "#50b8f0")
            tabGrad.addColorStop(1, "#3ba5e2")
            ctx.fillStyle = tabGrad
            ctx.beginPath()
            ctx.moveTo(4, 14)
            ctx.quadraticCurveTo(4, 9, 9, 9)
            ctx.lineTo(21, 9)
            ctx.quadraticCurveTo(24.5, 9, 27, 12.5)
            ctx.lineTo(56, 12.5)
            ctx.quadraticCurveTo(60, 12.5, 60, 16.5)
            ctx.lineTo(60, 24)
            ctx.lineTo(4, 24)
            ctx.closePath()
            ctx.fill()

            var bodyGrad = ctx.createLinearGradient(0, 17, 0, 56)
            bodyGrad.addColorStop(0, "#6ccbf7")
            bodyGrad.addColorStop(1, "#3faee9")
            ctx.fillStyle = bodyGrad
            ctx.beginPath()
            ctx.moveTo(4, 21)
            ctx.quadraticCurveTo(4, 17, 8, 17)
            ctx.lineTo(56, 17)
            ctx.quadraticCurveTo(60, 17, 60, 21)
            ctx.lineTo(60, 51)
            ctx.quadraticCurveTo(60, 55, 56, 55)
            ctx.lineTo(8, 55)
            ctx.quadraticCurveTo(4, 55, 4, 51)
            ctx.closePath()
            ctx.fill()

            ctx.fillStyle = "#ececec"
            ctx.beginPath(); ctx.arc(10.5, 53.5, 8.2, 0, Math.PI * 2); ctx.fill()
            ctx.fillStyle = "#222222"
            ctx.beginPath()
            ctx.moveTo(13.8, 49.0)
            ctx.lineTo(13.8, 54.0)
            ctx.lineTo(11.8, 52.3)
            ctx.quadraticCurveTo(8.8, 53.2, 8.2, 57.5)
            ctx.quadraticCurveTo(7.4, 52.2, 10.6, 50.5)
            ctx.lineTo(8.8, 49.0)
            ctx.closePath(); ctx.fill()
        }
    }

    Text {
        x: 106; y: 15; width: 288; height: 56
        visible: root.messageText.length > 0
        text: root.messageText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 322; y: 89.5; width: 78; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.okText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
