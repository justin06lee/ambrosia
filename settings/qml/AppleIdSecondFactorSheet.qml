import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate AuthKitUI.framework/AKSecondFactorCodeEntry.nib (472x227).
Item {
    id: root
    implicitWidth: 472
    implicitHeight: 227
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Enter the verification code sent to your other devices."
    property string subtitleText: "Your Apple ID can only be used from devices you approve."
    property string helpLinkText: "Didn\u2019t receive a verification code?"
    property string errorText: "CODE ERROR - DNL"
    signal helpClicked()
    signal cancelRequested()
    signal continueRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color inkMuted: dark ? "#d2d2d2" : "#3f3f3f"
    readonly property color inkError: "#ff2600"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    onDarkChanged: iconCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder + shortcut emblem (64x64).
    Canvas {
        id: iconCanvas
        x: 24; y: 16; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = "#48b6ef"
            ctx.beginPath()
            ctx.moveTo(6, 13); ctx.quadraticCurveTo(6, 9, 10, 9)
            ctx.lineTo(22, 9); ctx.quadraticCurveTo(25, 9, 27, 12)
            ctx.lineTo(29, 14); ctx.lineTo(56, 14)
            ctx.quadraticCurveTo(60, 14, 60, 18); ctx.lineTo(60, 26); ctx.lineTo(6, 26); ctx.closePath()
            ctx.fill()

            var grad = ctx.createLinearGradient(0, 18, 0, 56)
            grad.addColorStop(0.0, "#74d0fb")
            grad.addColorStop(1.0, "#47b5ee")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.roundedRect(6, 18, 54, 37, 5, 5)
            ctx.fill()

            ctx.fillStyle = "#e8e8e8"
            ctx.beginPath()
            ctx.arc(13, 52, 8.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillStyle = "#1d1d1f"
            ctx.beginPath()
            ctx.moveTo(10.5, 55.5)
            ctx.quadraticCurveTo(10.5, 50.5, 14.5, 50.5)
            ctx.lineTo(14.5, 48.2); ctx.lineTo(18.0, 51.4); ctx.lineTo(14.5, 54.4)
            ctx.lineTo(14.5, 52.3)
            ctx.quadraticCurveTo(12.2, 52.3, 12.2, 55.5)
            ctx.closePath(); ctx.fill()
        }
    }

    Text {
        x: 96; y: 14; width: 358; height: 16
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 96; y: 36; width: 358; height: 14
        text: root.subtitleText
        color: root.inkPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 98; y: 129; width: 185; height: 14
        Text {
            anchors.fill: parent
            text: root.helpLinkText
            color: root.inkMuted
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Text {
        x: 96; y: 150; width: 140; height: 14
        text: root.errorText
        color: root.inkError
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 296.5; y: 183; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Cancel"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelRequested() }
    }

    Rectangle {
        x: 373.5; y: 183; width: 78.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "Continue"; color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.continueRequested() }
    }
}
