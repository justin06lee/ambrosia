import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AuthKitUI.framework/AKTrustedDeviceViewItem.nib (156x188).
Item {
    id: root
    implicitWidth: 156
    implicitHeight: 188
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string modelName: "iPhone 6"
    property string deviceName: "Emily's iPhone"
    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"

    onDarkChanged: deviceCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 3; y: 3; width: 150; height: 182; radius: 10
        color: root.cardFill

        // Original Ambrosia brushed-aluminum compact desktop device art (96x96).
        Canvas {
            id: deviceCanvas
            x: 27; y: 16; width: 96; height: 96
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                // Top surface
                var topG = ctx.createLinearGradient(0, 26, 0, 44)
                topG.addColorStop(0.0, "#dcdde0")
                topG.addColorStop(1.0, "#b8b9be")
                ctx.fillStyle = topG
                ctx.beginPath()
                ctx.moveTo(19, 27); ctx.lineTo(77, 27); ctx.quadraticCurveTo(83, 27, 86, 39)
                ctx.lineTo(10, 39); ctx.quadraticCurveTo(13, 27, 19, 27); ctx.closePath()
                ctx.fill()

                // Front brushed body
                var bodyG = ctx.createLinearGradient(10, 0, 86, 0)
                bodyG.addColorStop(0.0, "#b7b8bd")
                bodyG.addColorStop(0.18, "#f0f1f4")
                bodyG.addColorStop(0.5, "#dfe0e4")
                bodyG.addColorStop(0.82, "#f0f1f4")
                bodyG.addColorStop(1.0, "#b5b6bb")
                ctx.fillStyle = bodyG
                ctx.beginPath()
                ctx.roundedRect(10, 36, 76, 32, 6, 6)
                ctx.fill()

                // Ports & power LED
                ctx.fillStyle = "#222224"
                ctx.beginPath()
                ctx.roundedRect(24, 53, 2.6, 6.5, 1.3, 1.3)
                ctx.roundedRect(33, 53, 2.6, 6.5, 1.3, 1.3)
                ctx.fill()
                ctx.beginPath()
                ctx.arc(69, 57, 2.0, 0, Math.PI * 2)
                ctx.fill()
                ctx.fillStyle = "#ffffff"
                ctx.beginPath()
                ctx.arc(61, 57, 1.0, 0, Math.PI * 2)
                ctx.fill()
            }
        }

        Text {
            x: 6; y: 113; width: 138; height: 16
            text: root.modelName
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Text {
            x: 18; y: 133; width: 114; height: 14
            text: root.deviceName
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
    }
}
