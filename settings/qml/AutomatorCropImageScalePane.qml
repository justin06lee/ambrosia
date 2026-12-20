// macOS 27 Automator Crop Images scale-before-crop tab pane — pixel-matched to
// CropImages main-View_t0i1-441x97 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 441
    implicitHeight: 97
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var scaleModes: ["No Scale", "Scale to Short Side", "Scale to Long Side", "Scale to Width", "Scale to Height"]
    property int scaleModeIndex: 0
    property string widthValue: "480"
    property string heightValue: "480"

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 133.5
        y: 5.5
        text: "Scale before crop:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 236.5
        y: 2
        width: 140
        height: 20
        radius: 5
        color: scMa.pressed ? (root.dk ? "#484747" : "#dfdfdf") : (root.dk ? "#3b3a3a" : "#efefef")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.scaleModes[root.scaleModeIndex] || "No Scale"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#303030"
            renderType: Text.QtRendering
        }

        Canvas {
            id: scChev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#d4d4d4" : "#252525"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.1); ctx.lineTo(5.0, 1.3); ctx.lineTo(7.8, 4.1)
                ctx.moveTo(2.2, 6.9); ctx.lineTo(5.0, 9.7); ctx.lineTo(7.8, 6.9)
                ctx.stroke()
            }
            Connections { target: root; function onDkChanged() { scChev.requestPaint() } }
        }

        MouseArea {
            id: scMa
            anchors.fill: parent
            onClicked: root.scaleModeIndex = (root.scaleModeIndex + 1) % root.scaleModes.length
        }
    }

    Text {
        x: 9.5
        y: 41.5
        text: "Width:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 50.5
        y: 36
        width: 58
        height: 24
        radius: 5.5
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: root.widthValue
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.widthValue = text
        }
    }

    Text {
        x: 6
        y: 69.5
        text: "Height:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 50.5
        y: 64
        width: 58
        height: 24
        radius: 5.5
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            text: root.heightValue
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: root.heightValue = text
        }
    }

    // Original vector before/after crop aspect previews (64x64)
    Canvas {
        id: cropBefore
        x: 144.5; y: 31; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = "#ffffff"
            ctx.fillRect(0, 0, 64, 64)
            var sky = ctx.createLinearGradient(0, 8, 0, 44)
            sky.addColorStop(0, "#5ba2f0"); sky.addColorStop(1, "#cfe8ff")
            ctx.fillStyle = sky
            ctx.fillRect(0, 8, 64, 36)
            ctx.fillStyle = "#487aa8"
            ctx.fillRect(0, 44, 64, 12)
            ctx.fillStyle = "#e8e8e6"
            ctx.beginPath()
            ctx.moveTo(28, 16); ctx.lineTo(36, 16); ctx.lineTo(39, 54); ctx.lineTo(25, 54)
            ctx.closePath(); ctx.fill()
            ctx.fillStyle = "#26333f"
            ctx.fillRect(29, 11, 6, 5)
            ctx.fillStyle = "#6e8a4a"
            ctx.fillRect(0, 52, 64, 4)
        }
    }

    Canvas {
        id: cropAfter
        x: 288.5; y: 31; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.fillStyle = "#ffffff"
            ctx.fillRect(0, 0, 64, 64)
            var sky = ctx.createLinearGradient(0, 0, 0, 46)
            sky.addColorStop(0, "#4c7eb8"); sky.addColorStop(1, "#c8dced")
            ctx.fillStyle = sky
            ctx.fillRect(10, 0, 44, 46)
            ctx.fillStyle = "#6e8a4a"
            ctx.fillRect(10, 46, 44, 18)
            ctx.fillStyle = "#e6e4e0"
            ctx.beginPath()
            ctx.moveTo(26, 14); ctx.lineTo(38, 14); ctx.lineTo(42, 62); ctx.lineTo(22, 62)
            ctx.closePath(); ctx.fill()
            ctx.fillStyle = "#26333f"
            ctx.fillRect(27, 6, 10, 8)
        }
    }
}
