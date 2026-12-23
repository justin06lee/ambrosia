import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 148
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string deviceName: "iPhone 7"
    property string headingText: matchNib
        ? "<do no loc> Do you want to remove “iPhone 7”?"
        : "Do you want to remove “" + deviceName + "”?"
    property string detailText: "You will have to pair this device again if you want to use it later."

    signal cancelClicked()
    signal removeClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 64x64 blue folder + alias badge emblem (24, 24)
    Canvas {
        id: badgeCanvas
        x: 24
        y: 24
        width: 64
        height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Back tab
            ctx.fillStyle = "#3ba4e8"
            ctx.beginPath()
            ctx.roundedRect(3, 8, 22, 11, 3.5, 3.5)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 41, 5.5, 5.5)
            ctx.fill()
            // Front folder face gradient
            var grad = ctx.createLinearGradient(0, 16, 0, 54)
            grad.addColorStop(0.0, "#7dd4ff")
            grad.addColorStop(0.18, "#5dc0f6")
            grad.addColorStop(1.0, "#3a9de0")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.roundedRect(3, 16, 58, 38, 5, 5)
            ctx.fill()
            // Top lip specular highlight
            ctx.fillStyle = "rgba(255,255,255,0.35)"
            ctx.fillRect(6, 17, 52, 1.2)
            // Circular shortcut arrow badge bottom-left
            ctx.fillStyle = "#e6e8eb"
            ctx.beginPath()
            ctx.arc(10.5, 53.5, 8.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = "#181818"
            ctx.lineWidth = 1.8
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(8.0, 56.8)
            ctx.quadraticCurveTo(8.0, 51.5, 13.5, 50.8)
            ctx.stroke()
            ctx.fillStyle = "#181818"
            ctx.beginPath()
            ctx.moveTo(14.5, 50.6); ctx.lineTo(10.6, 48.2); ctx.lineTo(11.3, 53.2); ctx.closePath()
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { badgeCanvas.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    Text {
        x: 106
        y: 24
        width: 348
        height: 16
        text: root.headingText
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    Text {
        x: 106
        y: 48
        width: 348
        height: 14
        text: root.detailText
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    Rectangle {
        x: 309.5
        y: 104
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 387.5
        y: 104
        width: 72.5
        height: 24
        radius: 6
        color: remMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Remove"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: remMa
            anchors.fill: parent
            onClicked: root.removeClicked()
        }
    }
}
