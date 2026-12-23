import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate CoreCDPUI.framework/CDPRecoveryKeyPrintController.nib (746x254).
Item {
    id: root
    implicitWidth: 746
    implicitHeight: 254
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string headerText: "Recovery Key:"
    property string recoveryKeyText: "XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX"
    property string warningTitle: "Keep this printout stored in a safe place."
    property string warningBody: "If you lose your recovery key and forget your password, you will not be able to access your Apple Account. To learn more, visit https://appleid.apple.com/us."

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"

    onDarkChanged: markCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia corner nectar-drop emblem (24x24).
    Canvas {
        id: markCanvas
        x: 18; y: 20; width: 24; height: 24
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.inkPrimary
            ctx.beginPath()
            ctx.moveTo(12, 3)
            ctx.bezierCurveTo(18, 9, 19.5, 16.5, 16.5, 20.5)
            ctx.bezierCurveTo(14.5, 22.8, 9.5, 22.8, 7.5, 20.5)
            ctx.bezierCurveTo(4.5, 16.5, 6, 9, 12, 3)
            ctx.closePath()
            ctx.fill()
        }
    }

    Text {
        x: 200; y: 66; width: 346; height: 16
        text: root.headerText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 128; y: 117; width: 490; height: 16
        text: root.recoveryKeyText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 200; y: 168; width: 346; height: 16
        text: root.warningTitle
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 222.5; y: 192; width: 301.5; height: 44
        text: root.warningBody
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        horizontalAlignment: Text.AlignHCenter
    }
}
