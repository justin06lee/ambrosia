import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AuthKitUI.framework/AKIDPProvidedSignInViewController.nib (260x204).
Item {
    id: root
    implicitWidth: 260
    implicitHeight: 204
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string promptText: "Continue to [Safari] to complete Apple ID sign in."
    property string cancelText: "Cancel"
    signal cancelRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    onDarkChanged: emblemCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia brushed-silver nectar-droplet account emblem (64x64).
    Canvas {
        id: emblemCanvas
        x: 98; y: 20; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var g = ctx.createLinearGradient(0, 4, 0, 60)
            g.addColorStop(0.0, "#bcbdc2")
            g.addColorStop(1.0, "#838489")
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.roundedRect(4.5, 4.5, 55, 55, 8.5, 8.5)
            ctx.fill()

            // Original Ambrosia stylized nectar-shield mark
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.moveTo(32, 16)
            ctx.bezierCurveTo(42, 23, 45, 34, 41, 43)
            ctx.bezierCurveTo(38, 49, 34, 50, 32, 48.5)
            ctx.bezierCurveTo(30, 50, 26, 49, 23, 43)
            ctx.bezierCurveTo(19, 34, 22, 23, 32, 16)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 18; y: 104; width: 224; height: 34
        text: root.promptText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        horizontalAlignment: Text.AlignHCenter
    }

    Rectangle {
        x: 16; y: 156; width: 228; height: 28; radius: 14
        color: root.btnFill
        Text {
            anchors.fill: parent
            text: root.cancelText
            color: root.inkPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }
}
