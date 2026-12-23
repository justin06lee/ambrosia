import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AuthKitUI.framework/AKiCDPEnrollmentDevicePasscodeView.nib (630x320).
Item {
    id: root
    implicitWidth: 630
    implicitHeight: 320
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string modelName: "iPhone 6"
    property string deviceName: "Emily Parker\u2019s iPhone"
    property string promptText: "Enter the password for the %{value1}@ \u201c%{value2}@\u201d. Your password is encrypted and cannot be read by Apple."
    property string errorText: "Incorrect %@"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkError: "#ff2600"

    onDarkChanged: deviceCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia brushed-aluminum compact desktop device art (96x96).
    Canvas {
        id: deviceCanvas
        x: 267; y: 5; width: 96; height: 96
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var topG = ctx.createLinearGradient(0, 26, 0, 44)
            topG.addColorStop(0.0, "#dcdde0")
            topG.addColorStop(1.0, "#b8b9be")
            ctx.fillStyle = topG
            ctx.beginPath()
            ctx.moveTo(19, 27); ctx.lineTo(77, 27); ctx.quadraticCurveTo(83, 27, 86, 39)
            ctx.lineTo(10, 39); ctx.quadraticCurveTo(13, 27, 19, 27); ctx.closePath()
            ctx.fill()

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
        x: 200; y: 102; width: 230; height: 16
        text: root.modelName
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 200; y: 122; width: 230; height: 14
        text: root.deviceName
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 79; y: 164; width: 472; height: 34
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

    Text {
        x: 200; y: 284; width: 230; height: 16
        text: root.errorText
        color: root.inkError
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
